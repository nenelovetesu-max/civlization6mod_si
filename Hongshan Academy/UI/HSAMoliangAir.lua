-- Shared target validation for the unit panel and the synchronized strike.
HSAMoliangAir = {}

-- Gameplay and UI unit objects do not offer the same methods. GetType works in both (the gameplay
-- script identifies 墨魉 with it); GetAttacksRemaining and IsCannotAttack were never confirmed in
-- gameplay scripts, so those checks are skipped where the method is missing. The unit panel, which
-- shows the button, still applies them.
local function Optional(object, method, fallback)
    local ok, fn = pcall(function() return object[method] end)
    if not ok or type(fn) ~= "function" then return fallback end
    return fn(object)
end

HSAMoliangAir.AttackLimit = 3

function HSAMoliangAir.AttacksUsed(unit, turn)
    if unit:GetProperty("HSA_ATTACK_TURN") ~= turn then return 0 end
    return tonumber(unit:GetProperty("HSA_ATTACKS_USED")) or 0
end

function HSAMoliangAir.CanFire(unit)
    return unit:GetMovesRemaining() > 0 and Optional(unit, "GetAttacksRemaining", 1) > 0
        and HSAMoliangAir.AttacksUsed(unit, Game.GetCurrentGameTurn()) < HSAMoliangAir.AttackLimit
        and not Optional(unit, "IsEmbarked", false) and not Optional(unit, "IsCannotAttack", false)
end

function HSAMoliangAir.TargetPlot(unit, target, diplomacy, visibility)
    local row = GameInfo.Units[target:GetType()]
    if not row or row.Domain ~= "DOMAIN_AIR" or target:IsDead() or target:IsDelayedDeath()
        or not diplomacy:IsAtWarWith(target:GetOwner()) then return end
    local x, y = target:GetX(), target:GetY()
    local plot = Map.GetPlot(x, y)
    if not plot or Map.GetPlotDistance(unit:GetX(), unit:GetY(), x, y) > unit:GetRange()
        or not visibility:IsVisible(x, y) then return end
    if visibility.IsUnitVisible and not visibility:IsUnitVisible(target) then return end
    return plot
end
