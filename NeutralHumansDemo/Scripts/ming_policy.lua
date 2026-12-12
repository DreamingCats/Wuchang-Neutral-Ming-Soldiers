-- Stateless rules. The runtime owns hooks, queues and per-soldier records.
local P = {}
local function valid(object)
    return object and object.IsValid and object:IsValid()
end

local function setSenses(controller, sight, hearing)
    controller.DisableSight = sight
    controller.DisableHearing = hearing
    controller:ChangeAlertStatu(controller.AlertStatu, true)
end

local function suppress(controller)
    -- Close perception before clearing any target acquired during the alert refresh.
    setSenses(controller, true, true)
    controller:ClearAllTargets()
    controller:SetIsInCombat(false)
end

function P.apply(actor, controller, playerCamp, existing)
    local controllerAddress = controller:GetAddress()
    if existing and existing.controllerAddress == controllerAddress then
        if not existing.retaliating and (not controller.DisableSight or not controller.DisableHearing) then
            suppress(controller)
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
    suppress(controller)
    return true, {controllerAddress = controllerAddress, sight = sight, hearing = hearing, retaliating = false}
end

function P.retaliate(controller, record)
    setSenses(controller, record.sight, record.hearing)
end

return P
