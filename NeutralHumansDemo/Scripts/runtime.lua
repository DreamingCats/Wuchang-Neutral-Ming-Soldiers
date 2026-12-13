-- Manage selected soldiers as their AI instances become available.
local M = {}

local controllerPath = "/Game/DynamicCombatSystem/Blueprints/AI/BP_BaseAIController.BP_BaseAIController_C"
local damageHook = controllerPath .. ":AfterTakeDamage"
local configHook = controllerPath .. ":LoadGlobalConfig"
local initHook = "/Game/DynamicCombatSystem/Blueprints/AI/BP_BaseAI.BP_BaseAI_C:InitGlobalTeamInfo"
local playerClass = "BP_CombatCharacter_Player_Final_C"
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

local function onDamage(controller)
    if not valid(controller) then return end
    local record = records[controller:GetAddress()]
    if not record or record.retaliating then return end
    local actor = controller.PossesedAI
    if not valid(actor) or record.id ~= actorKey(actor) then return end
    record.retaliating = true
    policy.retaliate(controller, record)
    log("retaliation " .. actor:GetFullName())
end

local function dispatch(callback, context)
    callback(context:get())
end

local function guarded(callback)
    return function(context)
        if not onGameThread() then return end
        local ok, err = pcall(dispatch, callback, context)
        if not ok then log("ERROR " .. tostring(err)) end
    end
end

local function register(path, callback)
    if hooks[path] or not valid(StaticFindObject(path)) then return end
    -- A Blueprint UFunction can be visible before UE4SS can hook it.
    local ok = pcall(RegisterHook, path, guarded(callback))
    if ok then hooks[path] = true end
end

local function readCamp()
    local pawn = FindFirstOf(playerClass)
    if not valid(pawn) then return end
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
        if not previous then log("managed gated=" .. tostring(record.gated) .. " " .. full) end
    end
    records[address] = record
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
    register(initHook, processActor)
    register(configHook, function(controller)
        if valid(controller) then processActor(controller.PossesedAI) end
    end)
    return hooks[damageHook] and hooks[initHook] and hooks[configHook]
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
    log("v1.0.0 automatic startup enabled")
    local ok, err = pcall(installReload)
    if not ok then log("optional console unavailable: " .. tostring(err)) end
end

return M
