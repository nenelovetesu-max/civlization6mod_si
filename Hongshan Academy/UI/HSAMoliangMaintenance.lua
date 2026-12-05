-- Shared by turn settlement and the gold per turn forecast.
HSAMoliangMaintenance = {}

local function GetNumber(read)
	local ok, value = pcall(read)
	if ok and type(value) == "number" then return value end
end

function HSAMoliangMaintenance.MilitaryFormation(unit)
	local f = GetNumber(function() return unit:GetMilitaryFormation() end)
	if MilitaryFormationTypes then
		if f ~= nil and (f == MilitaryFormationTypes.ARMY_FORMATION or f == MilitaryFormationTypes.ARMY_MILITARY_FORMATION) then return 2 end
		if f ~= nil and (f == MilitaryFormationTypes.CORPS_FORMATION or f == MilitaryFormationTypes.CORPS_MILITARY_FORMATION) then return 1 end
	end
	return f == 2 and 2 or (f == 1 and 1 or 0)
end

local function UnitMaintenance(unit, row)
	-- Calculate from the unit row so both Lua contexts use the same cost.
	local base = tonumber(row.Maintenance) or 0
	local formation = HSAMoliangMaintenance.MilitaryFormation(unit)
	if formation == 2 then base = base * 2 end
	if formation == 1 then base = math.ceil(base * 1.5) end
	return base
end

function HSAMoliangMaintenance.GetRefund(player, turn)
	local row = GameInfo.Units["UNIT_HONGSHAN_MOLIANG"]
	local units = player:GetUnits()
	if row == nil or units == nil then return 0, 0 end

	local total, count = 0, 0
	for _, unit in units:Members() do
		if unit:GetType() == row.Index and unit:GetProperty("HSA_FREE") == 1
			and (unit:GetProperty("HSA_FREE_TURN") or 0) < turn then
			total = total + UnitMaintenance(unit, row)
			count = count + 1
		end
	end
	return total, count
end
