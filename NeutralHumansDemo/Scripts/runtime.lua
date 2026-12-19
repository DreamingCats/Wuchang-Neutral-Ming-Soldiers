-- Manage selected soldiers as their AI instances become available.
local M = {}

local controllerPath = "/Game/DynamicCombatSystem/Blueprints/AI/BP_BaseAIController.BP_BaseAIController_C"
local damageHook = controllerPath .. ":AfterTakeDamage"
local configHook = controllerPath .. ":LoadGlobalConfig"
local initHook = "/Game/DynamicCombatSystem/Blueprints/AI/BP_BaseAI.BP_BaseAI_C:InitGlobalTeamInfo"
local ui = require("UEHelpers")
local targetHook = controllerPath .. ":SetCurrentTarget"
local managerPath = "/Game/DynamicCombatSystem/Blueprints/Components/AITargetManager.AITargetManager_C"
local managers = {}
local subtitle = require("ming_subtitle")
local policy = require("ming_policy")
local hooks, records = {}, {}
local installed, playerCamp, busy
local supported = {chapter1=true, chapter2=true, chapter3=true, chapter4=true, chapterdlc=true}
local function chapterOf(path)
    local folder, level = path:match("^/Game/Maps/(Chapter%w+)_logic/(Chapter%w+)_")
    if folder and folder == level then return folder:lower() end
end

local function log(message)
    print("[NeutralHumansDemo] " .. message .. "\n")
end

local function valid(object)
    return object and object.IsValid and object:IsValid()
end

local function className(actor)
    if not valid(actor) or not actor.GetClass then return end
    local class = actor:GetClass()
    if valid(class) then return class:GetFullName() end
end

local function actorKey(actor)
    return tostring(actor:GetAddress()) .. actor:GetFullName()
end

local function onGameThread()
    return not IsInGameThread or IsInGameThread()
end

local function same(a, b)
    return valid(a) and valid(b) and a:GetAddress() == b:GetAddress()
end

-- Avoid FindAllOf(PlayerController) on every target change.
local playerID
local function asPlayer(candidate)
    if not valid(candidate) then return end
    if playerID and candidate:GetAddress() == playerID and candidate:IsPlayerControlled() then
        return candidate
    end
    if candidate.IsPlayerControlled and candidate:IsPlayerControlled() and same(candidate, ui.GetPlayer()) then
        playerID = candidate:GetAddress()
        return candidate
    end
end

local function neutral(controller)
    if not valid(controller) then return end
    local record = records[controller:GetAddress()]
    if not record or record.retaliating or record.filtering then return end
    local actor = controller.PossesedAI
    if valid(actor) and record.id == actorKey(actor) then return record end
end

local function announce(record, hostile)
    if not hostile and record.announced then return end
    record.announced = true
    local ok, err = pcall(subtitle.show, hostile)
    if not ok then log("subtitle unavailable " .. tostring(err)) end
end

-- Blueprint callbacks run after the function. Remove only the local pawn.
-- ClearAllTargets would also erase the soldier's ongoing fight with NPCs.
local function filter(controller, record, player)
    if not valid(player) or record.filtering or record.retaliating then return end
    record.filtering = true
    local ok, err = pcall(function()
        local manager = controller.AITargetManager
        if valid(manager) then
            manager:RemoveHateTarget(player)
            manager:RemovePermanetTarget(player)
            if same(manager.WarnnedPlayer, player) then manager.WarnnedPlayer = CreateInvalidObject() end
        end
        if same(controller.WarnTarget, player) then controller.WarnTarget = CreateInvalidObject() end
        if same(controller.Target, player) then
            -- Match the empty-target call in the game's ClearAllTargets.
            controller:SetCurrentTarget(CreateInvalidObject(), "e")
            if same(controller.Target, player) then error("player target retained") end
            if not valid(controller.Target) then controller:SetIsInCombat(false) end
        end
        if same(controller.LastTarget, player) then controller.LastTarget = CreateInvalidObject() end
    end)
    record.filtering = false
    if not ok then
        if not record.failed then log("filter error " .. record.path .. " " .. tostring(err)) end
        record.failed = true
        return
    end
    if not record.announced then log("filtered player " .. record.path) end
    announce(record, false)
end

local function onTarget(controller)
    local record = neutral(controller)
    if not record or not valid(controller.Target) then return end
    local player = asPlayer(controller.Target)
    if player then filter(controller, record, player) end
end

local function onHate(manager, target)
    if not valid(manager) or not target then return end
    local record = managers[manager:GetAddress()]
    if not record or record.retaliating or record.filtering then return end
    local candidate = target:get()
    if not valid(candidate) then return end
    local player = asPlayer(candidate)
    if not player then return end
    local actor = StaticFindObject(record.path)
    if not valid(actor) then return end
    local controller = actor.BaseAIController
    if neutral(controller) == record and same(controller.AITargetManager, manager) then
        filter(controller, record, player)
    end
end

-- Cooked F_HitData member, not the controller's current combat target.
local causerKey = "DamageCauser_15_DAE0C2F84D70A3AA978C488D0BC41B87"
local function damageSource(param)
    local hit = param and param:get()
    if not hit then return end
    return hit[causerKey] or hit.DamageCauser
end

local function onDamage(controller, param)
    local record = neutral(controller)
    if not record then return end
    local player = ui.GetPlayer()
    local ok, source = pcall(damageSource, param)
    if not ok then source = nil end
    if not valid(player) then
        log("neutral hit " .. record.path .. " player unavailable")
        return
    end
    local direct = same(source, player)
    local attributed = direct
    if not direct and valid(source) then
        -- Projectiles may be the causer. Never infer ownership from faction.
        local found, instigator = pcall(function() return source.Instigator or source:GetInstigator() end)
        attributed = found and same(instigator, player)
    end
    local name = valid(source) and source:GetFullName() or "unknown"
    if policy.retaliate(controller, record, attributed) then
        log("retaliation " .. record.path .. " source=" .. name)
        -- A nested target hook may have filtered the attacker before this post-hook.
        if not valid(controller.Target) then controller:SetCurrentTarget(player, "MingRetaliate") end
        announce(record, true)
    else
        log("neutral hit " .. record.path .. " source=" .. name)
        if same(controller.Target, player) or same(controller.WarnTarget, player) then
            filter(controller, record, player)
        else
            announce(record, false)
        end
    end
end

local function dispatch(callback, context, ...)
    callback(context:get(), ...)
end

local function guarded(callback)
    return function(context, ...)
        if not onGameThread() then return end
        local ok, err = pcall(dispatch, callback, context, ...)
        if not ok then log("ERROR " .. tostring(err)) end
    end
end

local function register(path, callback)
    if hooks[path] or not valid(StaticFindObject(path)) then return end
    -- A Blueprint UFunction can be visible before UE4SS can hook it.
    local ok = pcall(RegisterHook, path, guarded(callback))
    if ok then hooks[path] = true else log("hook pending " .. path) end
end

local function readCamp()
    local pawn = ui.GetPlayer()
    if not valid(pawn) then return end
    playerID = pawn:GetAddress()
    local behavior = pawn.BehaviorComponent
    if not valid(behavior) then return end
    local camp = behavior.Camp:ToString()
    if camp ~= "" and camp ~= "None" then return camp end
end

-- Do not retain engine objects across callbacks.
local function visit(actor)
    if not valid(actor) or not playerCamp then return end
    local full = actor:GetFullName()
    local path = full:match("^%S+ (.+:PersistentLevel%..+)$")
    local chapter = path and chapterOf(path)
    if not supported[chapter] then return end
    if not require("ming_instances_" .. chapter)[path] then return end
    local targets = require("ming_" .. chapter)
    local name = className(actor)
    if not name or not targets[name:lower()] then return end
    local controller = actor.BaseAIController
    if not valid(controller) then return end
    local address = controller:GetAddress()
    local id = tostring(actor:GetAddress()) .. full
    local previous = records[address]
    if previous and previous.id ~= id then previous = nil end
    if previous and previous.retaliating then return end
    local _, record = policy.apply(actor, controller, playerCamp, previous)
    if record then
        record.id = id
        record.path = path
        local manager = controller.AITargetManager
        if valid(manager) then managers[manager:GetAddress()] = record end
        if not previous then log("managed selective " .. full) end
    end
    records[address] = record
    if record then
        local pawn = asPlayer(controller.Target) or asPlayer(controller.WarnTarget)
        if pawn then
            filter(controller, record, pawn)
        end
    end
    return record ~= nil
end

local function processActor(actor)
    if busy then return end
    busy = true
    local ok, result = pcall(visit, actor)
    busy = false
    if not ok then log("actor skipped: " .. tostring(result)) end
    return ok and result
end

local function ensureHooks()
    register(damageHook, onDamage)
    register(targetHook, onTarget)
    for _, method in ipairs({"AddHateTarget","AddPermanetTarget","SetWarnedTarget"}) do
        local path = managerPath .. ":" .. method
        register(path, onHate)
        if not hooks[path] then log("optional hook unavailable " .. path) end
    end
    register(initHook, processActor)
    register(configHook, function(controller)
        if valid(controller) then processActor(controller.PossesedAI) end
    end)
    return hooks[targetHook] and hooks[damageHook] and hooks[initHook] and hooks[configHook]
end

local function catchUp(reason)
    local managed = 0
    for _, actor in ipairs(FindAllOf("BP_BaseAI_C") or {}) do
        if processActor(actor) then managed = managed + 1 end
    end
    log(reason .. " managed=" .. managed)
end

-- Only check readiness while waiting for gameplay and the Blueprint hooks.
local function bootstrap()
    if playerCamp or not onGameThread() then return end
    local camp = readCamp()
    if not camp or not ensureHooks() then return end
    playerCamp = camp
    catchUp("automatic")
end

local function waitForPlayer()
    ExecuteWithDelay(2000, function()
        ExecuteInGameThread(function()
            local ok, err = pcall(bootstrap)
            if not ok then log("startup error: " .. tostring(err)) end
            if not playerCamp then waitForPlayer() end
        end)
    end)
end

local function installReload()
    local source = debug.getinfo(installReload, "S").source
    local directory = source:match("^@(.+[/\\])runtime%.lua$")
    local path = directory and directory .. "ming_policy.lua"
        or assert(package.searchpath("ming_policy", package.path))
    local function reload(_, args)
        local ok, result = pcall(function()
            assert(#args == 0, "this command takes no arguments")
            local candidate = assert(loadfile(path, "t", {}))()
            assert(type(candidate) == "table" and type(candidate.apply) == "function"
                and type(candidate.retaliate) == "function", "invalid policy")
            assert(onGameThread() and playerCamp, "player not ready")
            local camp = assert(readCamp(), "player unavailable")
            playerCamp, policy = camp, candidate
            catchUp("policy reloaded")
        end)
        if not ok then log("reload rejected: " .. tostring(result)) end
        return true
    end
    RegisterConsoleCommandHandler("ming_neutral_reload", reload)
end

function M.install()
    if installed then return end
    installed = true
    waitForPlayer()
    log("v1.1.0 automatic startup enabled")
    local ok, err = pcall(installReload)
    if not ok then log("optional console unavailable: " .. tostring(err)) end
end

return M
