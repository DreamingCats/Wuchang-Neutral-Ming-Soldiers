-- Stateless rules. The runtime owns hooks and per-soldier records.
local P = {}
local function valid(object)
    return object and object.IsValid and object:IsValid()
end

function P.apply(actor, controller, playerCamp, existing)
    if actor.IsBoss ~= false or actor.IsSpecialMonster ~= false or controller.IsBoss ~= false then
        return true, existing
    end
    local name = actor:GetClass():GetFullName():lower()
    if name:find("_high", 1, true) or name:find("special", 1, true)
        or name:find("elite", 1, true) or name:find("boss", 1, true) then return true, existing end
    local controllerAddress = controller:GetAddress()
    if existing and existing.controllerAddress ~= controllerAddress then existing = nil end
    if existing then return true, existing end
    local behaviorOut = {}
    actor:GetMyBehavior(behaviorOut)
    local behavior = behaviorOut.BehaviorComp
    if not valid(behavior) or behavior.Camp:ToString() == "" then return false end

    local relationOut = {}
    behavior:CheckRelation(playerCamp, relationOut)
    if relationOut.Result ~= -1 then return true end

    return true, {controllerAddress=controllerAddress, retaliating=false}
end

-- Only a positively attributed hit changes this one soldier's disposition.
function P.retaliate(controller, record, playerHit)
    if playerHit and controller:GetAddress() == record.controllerAddress then
        record.retaliating = true
    end
    return record.retaliating
end

return P
