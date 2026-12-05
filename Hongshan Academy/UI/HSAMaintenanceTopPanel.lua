include("TopPanel_Expansion2")
include("HSAMoliangMaintenance")

local DefaultGoldTooltip = GetGoldTooltip
local ButtonManager = m_YieldButtonDoubleManager
local AllocateButton = ButtonManager.GetInstance
local lastAllocatedButton
local goldButton
local shownRefund, shownFreeCount = 0, 0

-- The base panel asks for the gold tooltip immediately after it allocates the gold button.
-- Stop watching allocations once we have that control.
function ButtonManager:GetInstance(...)
	lastAllocatedButton = AllocateButton(self, ...)
	return lastAllocatedButton
end
local UNIT_COST_LINE = "LOC_PLAYER_YIELD_GOLD_MAINTENANCE_FROM_UNITS"
local NEWLINE = "[NEWLINE]"

local function NetGoldTooltip(treasury, refund, unitMaintenance, covered)
	local income = treasury:GetGoldYield()
	local excess = refund - covered
	local maintenance = treasury:GetTotalMaintenance() - covered
	local incomeDetails = treasury:GetGoldYieldToolTip()
	local expenseDetails = treasury:GetTotalMaintenanceToolTip()

	local tooltip = Locale.Lookup("LOC_TOP_PANEL_GOLD_YIELD") .. NEWLINE .. NEWLINE
		.. Locale.Lookup("LOC_TOP_PANEL_GOLD_INCOME", income + excess)
	if #incomeDetails > 0 then tooltip = tooltip .. NEWLINE .. incomeDetails end
	if excess > 0 then
		tooltip = tooltip .. NEWLINE .. Locale.Lookup("LOC_HSA_GOLD_MAINTENANCE_EXCESS", excess)
	end

	local expense = maintenance == 0 and Locale.Lookup("LOC_HSA_GOLD_MAINTENANCE_ZERO")
		or Locale.Lookup("LOC_TOP_PANEL_GOLD_EXPENSE", -maintenance)
	tooltip = tooltip .. NEWLINE .. NEWLINE .. expense .. NEWLINE
		.. Locale.Lookup("LOC_HSA_GOLD_MAINTENANCE_FREE")
	if covered > 0 then
		local original = Locale.Lookup(UNIT_COST_LINE, unitMaintenance)
		local first, last = expenseDetails:find(original, 1, true)
		if first then
			local adjusted = Locale.Lookup(UNIT_COST_LINE, unitMaintenance - covered)
			expenseDetails = expenseDetails:sub(1, first - 1) .. adjusted .. expenseDetails:sub(last + 1)
		elseif #expenseDetails > 0 then
			expenseDetails = Locale.Lookup("LOC_HSA_GOLD_MAINTENANCE_ORIGINAL") .. NEWLINE .. expenseDetails
		end
	end
	if #expenseDetails > 0 then tooltip = tooltip .. NEWLINE .. expenseDetails end
	return tooltip
end

local function GetLocalRefund()
	local playerID = Game.GetLocalPlayer()
	if playerID < 0 then return nil, 0, 0 end
	local config = PlayerConfigurations[playerID]
	local player = Players[playerID]
	if player == nil or config == nil or config:GetCivilizationTypeName() ~= "CIVILIZATION_HONGSHAN_ACADEMY" then
		return nil, 0, 0
	end
	-- The label forecasts the next settlement, including free units granted this turn.
	local refund, count = HSAMoliangMaintenance.GetRefund(player, Game.GetCurrentGameTurn() + 1)
	return player, refund, count
end

function GetGoldTooltip()
	if goldButton == nil and lastAllocatedButton ~= nil then
		goldButton = lastAllocatedButton
		lastAllocatedButton = nil
		ButtonManager.GetInstance = AllocateButton
		print("HSA gold: fix53 connected to the gold button")
	end

	local player, refund, freeCount = GetLocalRefund()
	if refund ~= shownRefund or freeCount ~= shownFreeCount then
		print("HSA gold: turn " .. Game.GetCurrentGameTurn() .. ", free Moliang " .. freeCount .. ", expected refund " .. refund)
	end
	shownRefund, shownFreeCount = refund, freeCount
	if goldButton == nil or player == nil or freeCount == 0 then return DefaultGoldTooltip() end

	local treasury = player:GetTreasury()
	local unitMaintenance = treasury:GetUnitMaintenance()
	local covered = math.min(refund, unitMaintenance)
	local net = treasury:GetGoldYield() - treasury:GetTotalMaintenance() + refund
	goldButton.YieldPerTurn:SetText(FormatValuePerTurn(net))
	return NetGoldTooltip(treasury, refund, unitMaintenance, covered)
end

-- UnitAddedToMap can refresh the UI before gameplay has marked a gift as free.
Events.GameCoreEventPlaybackComplete.Add(function()
	local _, refund, count = GetLocalRefund()
	if refund ~= shownRefund or count ~= shownFreeCount then OnRefreshYields() end
end)
