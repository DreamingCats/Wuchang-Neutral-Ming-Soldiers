-- Manage selected soldiers as their AI instances become available.
local M = {}
local targets = require("targets")
local controllerPath = "/Game/DynamicCombatSystem/Blueprints/AI/BP_BaseAIController.BP_BaseAIController_C"
local damageHook = controllerPath .. ":AfterTakeDamage"
local configHook = controllerPath .. ":LoadGlobalConfig"
local initHook = "/Game/DynamicCombatSystem/Blueprints/AI/BP_BaseAI.BP_BaseAI_C:InitGlobalTeamInfo"
local playerClass = "BP_CombatCharacter_Player_Final_C"
local playerClassSuffix = "." .. playerClass
local batchDelayMs, batchLimit, maxAttempts = 50, 4, 12

local records, pending, queue, hooks = {}, {}, {}, {}
local first, last = 1, 0
local playerIdentity, playerKey, scheduled, installed
local playerWaits = 0
local applied, slowestBatchMs = 0, 0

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

local function identify(actor, fullName)
    return {path = fullName:match("^%S+ (.+)$"), address = actor:GetAddress()}
end

local function resolve(identity)
    if not identity or not identity.path then return end
    local object = StaticFindObject(identity.path)
    if valid(object) and object:GetAddress() == identity.address then return object end
end

local policy = require("ming_policy")

local function onGameThread()
    return not IsInGameThread or IsInGameThread()
end

local function apply(item, playerCamp)
    local actor = resolve(item.identity)
    if not actor then records[item.id] = nil; return true end

    local controller = actor.BaseAIController
    if not valid(controller) then return false end
    local previous = records[item.id]
    local done, record = policy.apply(actor, controller, playerCamp, previous)
    records[item.id] = record
    if record and record ~= previous then
        record.identity = item.identity
        applied = applied + 1
    end
    return done
end

local function onDamage(controller)
    local actor = valid(controller) and controller.PossesedAI
    if not valid(actor) then return end
    local record = records[actorKey(actor)]
    if record and not record.retaliating and record.controllerAddress == controller:GetAddress() then
        policy.retaliate(controller, record)
        record.retaliating = true
        log("retaliation " .. actor:GetFullName())
    end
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

local function push(item)
    last = last + 1
    queue[last] = item
end

local scheduleBatch

local function queueIdentity(id, identity)
    if pending[id] then return end
    local item = {id = id, identity = identity, attempts = 0}
    pending[id] = item
    push(item)
    scheduleBatch()
end

local function enqueue(actor, name)
    name = name or className(actor)
    if not name or not targets[name:lower()] then return end
    local fullName = actor:GetFullName()
    if not fullName:find(":PersistentLevel.", 1, true) then return end
    local identity = identify(actor, fullName)
    if not identity.path then return end
    local id = tostring(identity.address) .. fullName
    queueIdentity(id, identity)
end

local function readPlayerCamp(pawn)
    if not valid(pawn) then return end
    local behavior = pawn.BehaviorComponent
    if not valid(behavior) then return end
    local camp = behavior.Camp:ToString()
    if camp ~= "" then return camp end
end

-- Crash-isolation mode. No startup lookups, timers, BeginPlay or config hooks.
-- Resolve only named map instances during the console call, never from a timer.
local function applyManual(candidate)
    assert(onGameThread(), "manual pass requires the game thread")
    local camp = assert(readPlayerCamp(FindFirstOf(playerClass)), "player not ready")
    local list = require("ming_instances")
    local count, skipped, active, failed = 0, 0, 0, 0
    local function visit(path)
        local actor = StaticFindObject(path)
        if not valid(actor) then return end
        local name = className(actor)
        if not name or not targets[name:lower()] then return end
        local full = actor:GetFullName()
        if full:match("^%S+ (.+)$") ~= path then return end
        local controller = actor.BaseAIController
        if not valid(controller) then skipped = skipped + 1; return end
        local id = actorKey(actor)
        local previous = records[id]
        if previous and previous.controllerAddress == controller:GetAddress() and previous.retaliating then
            return
        end
        local done, record = candidate.apply(actor, controller, camp, previous)
        records[id] = record
        if not done then skipped = skipped + 1 end
        if record then
            active = active + 1
            if record ~= previous then
                count = count + 1
                log("managed " .. full)
            end
        end
    end
    register(damageHook, onDamage)
    assert(hooks[damageHook], "damage hook unavailable; no AI changed")
    policy = candidate
    for _, path in ipairs(list) do
        local ok, err = pcall(visit, path)
        if not ok then
            failed = failed + 1
            if failed <= 3 then log("manual error " .. path .. " " .. tostring(err)) end
        end
    end
    return string.format("policy reloaded, manual pass: managed=%d new=%d unready=%d errors=%d", active, count, skipped, failed)
end

-- Optional local development command. Never restart UE4SS or clear package.loaded.
local function installReload(manualOnly)
    local source = debug.getinfo(installReload, "S").source
    local directory = source:match("^@(.+[/\\])runtime%.lua$")
    local path = directory and directory .. "ming_policy.lua"
        or assert(package.searchpath("ming_policy", package.path))
    local function reload(_, args, ar)
        local ok, result = pcall(function()
            assert(#args == 0, "this command takes no arguments")
            local candidate = assert(loadfile(path, "t", {}))()
            assert(type(candidate) == "table" and type(candidate.apply) == "function"
                and type(candidate.retaliate) == "function", "invalid policy")
            if manualOnly then return applyManual(candidate) end
            ExecuteInGameThread(function()
                policy = candidate
                local count = 0
                for id, record in pairs(records) do
                    if not record.retaliating then
                        queueIdentity(id, record.identity)
                        count = count + 1
                    end
                end
                log("policy reloaded, queued " .. count .. " managed soldier(s)")
            end)
        end)
        local message = ok and (result or "policy reload scheduled") or "reload rejected: " .. tostring(result)
        log(message)
        if ar then ar:Log("[NeutralHumansDemo] " .. message) end
        return true
    end
    RegisterConsoleCommandHandler("ming_neutral_reload", reload)
    log("test command ready: ming_neutral_reload")
end

local function ensureHooks()
    register(damageHook, onDamage)
    register(initHook, enqueue)
    register(configHook, function(controller)
        if valid(controller) then enqueue(controller.PossesedAI) end
    end)
    return hooks[damageHook] and hooks[initHook] and hooks[configHook]
end

local function onPlayerReady(pawn)
    local camp = readPlayerCamp(pawn)
    if not camp then return end
    local fullName = pawn:GetFullName()
    local identity = identify(pawn, fullName)
    if not identity.path then return end
    local id = tostring(identity.address) .. fullName
    if playerKey == id then return camp end
    playerKey = id
    playerIdentity = identity
    ensureHooks()
    -- Catch up once for this player. Subsequent soldiers arrive through AI events.
    for _, actor in ipairs(FindAllOf("BP_BaseAI_C") or {}) do
        enqueue(actor)
    end
    log("player bootstrap complete")
    return camp
end

local function waitForPlayer()
    ExecuteWithDelay(2000, function()
        ExecuteInGameThread(function()
            if playerKey then return end
            local pawn = FindFirstOf(playerClass)
            if valid(pawn) then
                local ok, err = pcall(onPlayerReady, pawn)
                if not ok then log("ERROR " .. tostring(err)) end
            end
            if not playerKey then waitForPlayer() end
        end)
    end)
end

local function processBatch()
    scheduled = false
    if first > last then return end
    local pausedAt = os.clock()
    local playerCamp = readPlayerCamp(resolve(playerIdentity))
    if not playerCamp then
        playerCamp = onPlayerReady(FindFirstOf(playerClass))
        if not playerCamp then
            playerWaits = playerWaits + 1
            if playerWaits < 16 then
                scheduleBatch(500)
            else
                log("player unavailable; deferred " .. (last - first + 1) .. " AI event(s)")
                pending, queue = {}, {}
                first, last, playerWaits = 1, 0, 0
            end
            return
        end
    end
    playerWaits = 0
    local ready = ensureHooks()
    local stop = math.min(last, first + batchLimit - 1)
    while first <= stop do
        local item = queue[first]
        queue[first] = nil
        first = first + 1
        if pending[item.id] == item then
            item.attempts = item.attempts + 1
            local ok, done = true, false
            if ready then ok, done = pcall(apply, item, playerCamp) end
            if not ok then log("ERROR " .. tostring(done)) end
            if not ok or done or item.attempts >= maxAttempts then
                pending[item.id] = nil
                if ok and not done then log("initialization timed out for " .. item.id) end
            else
                push(item)
            end
        end
        if os.clock() - pausedAt >= 0.002 then break end
    end
    slowestBatchMs = math.max(slowestBatchMs, (os.clock() - pausedAt) * 1000)
    if first <= last then
        scheduleBatch()
    else
        first, last = 1, 0
        if applied > 0 then
            log(string.format("initialized %d soldier(s), slowest batch %.1f ms on Lua clock", applied, slowestBatchMs))
        end
        applied, slowestBatchMs = 0, 0
    end
end

scheduleBatch = function(delay)
    if scheduled then return end
    scheduled = true
    ExecuteWithDelay(delay or batchDelayMs, function()
        ExecuteInGameThread(function()
            local ok, err = pcall(processBatch)
            if not ok then
                pending, queue = {}, {}
                first, last = 1, 0
                log("batch stopped after Lua error: " .. tostring(err))
            end
        end)
    end)
end

function M.install(testReload, manualOnly)
    if installed then return end
    installed = true
    if manualOnly then
        assert(testReload, "manual mode needs the console command")
        installReload(true)
        log("ready: manual only, no startup AI or timers")
        return
    end
    RegisterBeginPlayPostHook(guarded(function(actor)
        local name = className(actor)
        if not name then return end
        if name:sub(-#playerClassSuffix) == playerClassSuffix then
            local identity = identify(actor, actor:GetFullName())
            ExecuteInGameThread(function()
                local ok, err = pcall(function() onPlayerReady(resolve(identity)) end)
                if not ok then log("ERROR " .. tostring(err)) end
            end)
        else
            enqueue(actor, name)
        end
    end))
    if testReload then
        local ok, err = pcall(installReload)
        if not ok then log("test command unavailable: " .. tostring(err)) end
    end
    waitForPlayer()
    log("ready: player recovery with fresh object lookup; no periodic AI scan")
end

return M
