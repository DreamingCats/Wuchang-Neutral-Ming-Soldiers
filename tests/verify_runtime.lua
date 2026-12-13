-- Exercise the runtime with stubbed UE4SS callbacks and objects.
local scripts = assert(arg[1], "pass Scripts directory")
package.path = scripts .. "/?.lua;" .. package.path

local beginPlay, availablePlayer
local timers, hooks = {}, {}
local objectsByPath = {}
local firstRegistration = true
local scanCount = 0
local preexisting = {}
local gameThread = true

function RegisterBeginPlayPostHook(callback) beginPlay = callback end
function RegisterEndPlayPostHook() error("unexpected EndPlay hook") end
function IsInGameThread() return gameThread end
function ExecuteWithDelay(_, callback) timers[#timers + 1] = callback end
function ExecuteInGameThread(callback) callback() end
function ExecuteInGameThreadWithDelay() error("unexpected additional timer API") end
function NotifyOnNewObject() error("do not intercept asynchronous object construction") end
function FindAllOf(class)
    assert(class == "BP_BaseAI_C")
    scanCount = scanCount + 1
    assert(scanCount <= 2, "unexpected extra lookup")
    return preexisting
end
function FindFirstOf(class)
    assert(class == "BP_CombatCharacter_Player_Final_C")
    return availablePlayer
end
function LoopAsync() error("unexpected permanent timer") end
function StaticFindObject(path)
    if path:find("/Game/DynamicCombatSystem/", 1, true) == 1 then
        return {IsValid = function() return true end}
    end
    return objectsByPath[path]
end
function RegisterHook(path, callback)
    assert(path:find("/Game/", 1, true), "unexpected native hook")
    if firstRegistration then
        firstRegistration = false
        error("Blueprint function is not ready")
    end
    assert(not hooks[path], "hook registered twice")
    hooks[path] = callback
end

local function dispatch(callback, object)
    callback({get = function() return object end})
end

local address = 0
local function object(name, path)
    address = address + 1
    local id = address
    local instance = {
        IsValid = function() return true end,
        GetAddress = function() return id end,
        GetFullName = function() return name end,
    }
    if path then objectsByPath[path] = instance end
    return instance
end

local targetClass = object(next(dofile(scripts .. "/ming_chapter2.lua")))
local paths = {}
for path in pairs(dofile(scripts .. "/ming_instances_chapter2.lua")) do paths[#paths+1] = path end
local function camp(value)
    return {ToString = function() return value end}
end

local function soldier(number, relation)
    local behavior = object("behavior")
    behavior.Camp = camp("200")
    behavior.CheckRelation = function(_, playerCamp, out)
        assert(playerCamp == "100")
        out.Result = relation
    end
    local path = paths[number] or "Test:PersistentLevel.Other"
    local actor = object("Soldier_C " .. path, path)
    actor.GetClass = function() return targetClass end
    actor.GetMyBehavior = function(_, out) out.BehaviorComp = behavior end
    local controller = object("controller")
    controller.PossesedAI = actor
    controller.DisableSight = false
    controller.DisableHearing = true
    controller.ClearAllTargets = function(self) self.cleared = true end
    controller.IsInCombat = true
    controller.UpdateTargets = true
    controller.AC_AITargetQuery = object("query")
    controller.AC_AITargetQuery.EnableQuery = true
    controller.SetIsInCombat = function(self, inCombat)
        assert(not inCombat and self.cleared)
        self.IsInCombat = inCombat
    end
    controller.ChangeAlertStatu = function(self, alert)
        self.AlertStatu = alert
        self.AC_AITargetQuery.EnableQuery = true
    end
    actor.IsBoss, actor.IsSpecialMonster, controller.IsBoss = false, false, false
    actor.BaseAIController = controller
    return actor, controller
end

local reload
function RegisterConsoleCommandHandler(name, callback)
    assert(name == "ming_neutral_reload" and not reload)
    reload = callback
end
local function report(command)
    local result, oldPrint = nil, print
    local writes = 0
    print = function(msg) result = msg; oldPrint(msg) end
    assert(reload(command, {}, {Log = function() writes = writes + 1 end}))
    print = oldPrint
    assert(writes == 0, "FOutputDevice unavailable on WinGDK")
    return result
end
dofile(scripts .. "/main.lua")
assert(reload and not beginPlay and #timers == 1)
local function tick() table.remove(timers, 1)() end
tick()
assert(scanCount == 0)
availablePlayer = object("player")
availablePlayer.BehaviorComponent = object("player behavior")
availablePlayer.BehaviorComponent.Camp = camp("100")
local actor, ctrl = soldier(1, -1)
local friend, friendly = soldier(2, 1)
local boss, excluded = soldier(3, -1)
boss.IsBoss = true
local elite, special = soldier(4, -1)
elite.IsSpecialMonster = true
local other, outside = soldier(99, -1)
preexisting = {actor, friend, boss, elite, other}
tick()
assert(scanCount == 0 and not ctrl.cleared)
tick()
assert(scanCount == 1 and #timers == 0 and ctrl.cleared and not ctrl.IsInCombat)
assert(not ctrl.UpdateTargets and not ctrl.AC_AITargetQuery.EnableQuery)
assert(not friendly.cleared and not excluded.cleared and not special.cleared and not outside.cleared)
assert(package.loaded.ming_chapter2 and not package.loaded.targets and not package.loaded.ming_instances)
for _, suffix in ipairs({"1","3","4","dlc"}) do
    assert(not package.loaded["ming_chapter"..suffix] and not package.loaded["ming_instances_chapter"..suffix])
end
local function fire(name, obj)
    for path, callback in pairs(hooks) do
        if path:find(":"..name, 1, true) then return dispatch(callback, obj) end
    end
    error("missing hook "..name)
end
local late, later = soldier(5, -1)
fire("InitGlobalTeamInfo", late)
assert(later.cleared)
fire("AfterTakeDamage", ctrl)
assert(ctrl.UpdateTargets and ctrl.AC_AITargetQuery.EnableQuery and not ctrl.DisableSight)
friendly.cleared = false
local added, fresh = soldier(6, -1)
preexisting[#preexisting+1] = added
assert(report("ming_neutral_reload"):find("policy reloaded"))
assert(scanCount == 2 and fresh.cleared and ctrl.UpdateTargets and not friendly.cleared and #timers == 0)
print("PASS: automatic startup, chapter 2 isolation, exclusions, spawn, retaliation and policy reload")
