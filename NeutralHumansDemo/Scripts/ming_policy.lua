-- Stateless rules. The runtime owns hooks and per-soldier records.
local P = {}
local function valid(object)
    return object and object.IsValid and object:IsValid()
end

local function setSenses(controller, sight, hearing)
    controller.DisableSight = sight
    controller.DisableHearing = hearing
    controller:ChangeAlertStatu(controller.AlertStatu, true)
end

-- BP_BaseAIController gates Update Alert and Targets with UpdateTargets.
-- ChangeAlertStatu can re-enable AC_AITargetQuery, so gate it afterwards.
local function suppress(controller, query, record)
    if record.updateTargets == nil then
        record.updateTargets = controller.UpdateTargets
        record.enableQuery = query.EnableQuery
    end
    controller.UpdateTargets = false
    controller.DisableSight = true
    controller.DisableHearing = true
    -- ForcedOutCambat uses alert value 1, but also schedules a 5s reset.
    -- Use just the alert transition, without its timer or perception unbinding.
    controller:ChangeAlertStatu(1, true)
    query.EnableQuery = false
    controller.UpdateTargets = false
    controller:ClearAllTargets()
    controller:SetIsInCombat(false)
    record.gated = controller.UpdateTargets == false and query.EnableQuery == false
        and controller.IsInCombat == false
end

function P.apply(actor, controller, playerCamp, existing)
    -- Older running hosts also load this file directly on a console reload.
    if actor.IsBoss ~= false or actor.IsSpecialMonster ~= false or controller.IsBoss ~= false then
        return true, existing
    end
    local name = actor:GetClass():GetFullName():lower()
    if name:find("_high", 1, true) or name:find("special", 1, true)
        or name:find("elite", 1, true) or name:find("boss", 1, true) then return true, existing end
    local controllerAddress = controller:GetAddress()
    if existing and existing.controllerAddress ~= controllerAddress then existing = nil end
    if existing and existing.retaliating then return true, existing end
    local query = controller.AC_AITargetQuery
    if not valid(query) or controller.UpdateTargets == nil
        or query.EnableQuery == nil then return false, existing end
    if existing then
        if not existing.gated or controller.UpdateTargets or query.EnableQuery
            or controller.IsInCombat or not controller.DisableSight or not controller.DisableHearing then
            suppress(controller, query, existing)
        end
        return true, existing
    end

    local behaviorOut = {}
    actor:GetMyBehavior(behaviorOut)
    local behavior = behaviorOut.BehaviorComp
    if not valid(behavior) or behavior.Camp:ToString() == "" then return false end

    local relationOut = {}
    behavior:CheckRelation(playerCamp, relationOut)
    if relationOut.Result ~= -1 then return true end

    local sight, hearing = controller.DisableSight, controller.DisableHearing
    local record = {controllerAddress = controllerAddress, sight = sight, hearing = hearing, retaliating = false}
    suppress(controller, query, record)
    return true, record
end

function P.retaliate(controller, record)
    setSenses(controller, record.sight, record.hearing)
    if record.updateTargets ~= nil then
        controller.UpdateTargets = record.updateTargets
        local query = controller.AC_AITargetQuery
        if valid(query) then query.EnableQuery = record.enableQuery end
    end
end

return P
