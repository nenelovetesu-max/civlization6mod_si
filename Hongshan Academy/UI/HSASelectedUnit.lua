-- Highlight 涤尘's 1-tile aura and rushable wonder tiles for the selected Moliang.
if RealizeGreatPersonLens == nil then pcall(include, "DL_SelectedUnit") end
if RealizeGreatPersonLens == nil then pcall(include, "SelectedUnit_Expansion2") end
if RealizeGreatPersonLens == nil then include("SelectedUnit") end

local lensLayer = m_HexColoringGreatPeople or UILens.CreateLensLayerHash("Hex_Coloring_Great_People")
local moliangRow = GameInfo.Units and GameInfo.Units["UNIT_HONGSHAN_MOLIANG"]
local dichenRow = GameInfo.UnitPromotions and GameInfo.UnitPromotions["PROMOTION_HSA_DICHEN"]

local function IsMoliang(unit)
	return unit ~= nil and moliangRow ~= nil and unit:GetUnitType() == moliangRow.Index
end

local function HasDichenMoliang(unit)
	if not IsMoliang(unit) or not dichenRow then return false end
	local exp = unit:GetExperience()
	return exp ~= nil and exp:HasPromotion(dichenRow.Index)
end

local function CanRushMoliang(unit)
	if not IsMoliang(unit) then return false end
	local charges = unit:GetProperty("HSA_CHARGES") or 0
	return charges > 0 and unit:GetProperty("HSA_SIGNOFF_USED") ~= 1
end

local function AdjacentAuraPlots(unit)
	local plots, seen = {}, {}
	local x, y = unit:GetX(), unit:GetY()
	local center = Map.GetPlot(x, y)
	if center then
		local idx = center:GetIndex()
		seen[idx] = true
		plots[#plots + 1] = idx
	end
	for dir = 0, 5 do
		local adj = Map.GetAdjacentPlot(x, y, dir)
		if adj then
			local idx = adj:GetIndex()
			if not seen[idx] then
				seen[idx] = true
				plots[#plots + 1] = idx
			end
		end
	end
	return plots
end

local function ConstructionSite(queue, row)
	for _, key in ipairs({ row.Index, row.Hash }) do
		local ok, site = pcall(function() return queue:GetConstructionPlot(key) end)
		if ok and site ~= nil then
			if type(site) ~= "number" then
				local okIndex, index = pcall(function() return site:GetIndex() end)
				site = okIndex and index or nil
			end
			if type(site) == "number" and site >= 0 then return site end
		end
	end
	return nil
end

local function FindWonderSiteInCity(city, buildingIndex)
	if not HSAWonderYields then pcall(include, "HSAWonderYields") end
	if not HSAWonderYields or not HSAWonderYields.WonderAt then return nil end
	local cityPlots = {}
	local ok, owned = pcall(function() return city:GetOwnedPlots() end)
	if ok and type(owned) == "table" then
		for _, p in pairs(owned) do
			if type(p) == "number" then p = Map.GetPlotByIndex(p) end
			if p then cityPlots[#cityPlots + 1] = p end
		end
	end
	if #cityPlots == 0 then
		pcall(function()
			for _, idx in ipairs(Map.GetCityPlots():GetPurchasedPlots(city)) do
				local p = Map.GetPlotByIndex(idx)
				if p then cityPlots[#cityPlots + 1] = p end
			end
		end)
	end
	for _, plot in ipairs(cityPlots) do
		if HSAWonderYields.WonderAt(plot, city) == buildingIndex then return plot end
	end
	return nil
end

local function RushableWonderPlots(playerID)
	local player = Players and Players[playerID]
	if not player or not player.GetCities then return {} end
	local activationPlots, seen = {}, {}
	for _, city in player:GetCities():Members() do
		local queue = city:GetBuildQueue()
		local hash = queue and queue:GetCurrentProductionTypeHash()
		local row = hash and GameInfo.Buildings and GameInfo.Buildings[hash]
		if row and (row.IsWonder == true or row.IsWonder == 1) and not city:GetBuildings():HasBuilding(row.Index) then
			local cost, progress = queue:GetBuildingCost(row.Index), queue:GetBuildingProgress(row.Index)
			if cost and progress and cost > progress and progress >= 0 then
				local site = ConstructionSite(queue, row)
				local plot = site and Map.GetPlotByIndex(site) or FindWonderSiteInCity(city, row.Index)
				if plot and plot:GetOwner() == playerID then
					local purchaseCity = Cities and Cities.GetPlotPurchaseCity and Cities.GetPlotPurchaseCity(plot)
					if purchaseCity == nil or purchaseCity:GetID() == city:GetID() then
						local idx = plot:GetIndex()
						if not seen[idx] then
							seen[idx] = true
							activationPlots[#activationPlots + 1] = { "Great_People", idx }
						end
					end
				end
			end
		end
	end
	return activationPlots
end

local baseRealizeGreatPersonLens = RealizeGreatPersonLens
function RealizeGreatPersonLens(kUnit)
	if baseRealizeGreatPersonLens then
		baseRealizeGreatPersonLens(kUnit)
	else
		UILens.ClearLayerHexes(lensLayer)
		UILens.ToggleLayerOff(lensLayer)
	end
	if kUnit == nil or UI.IsGameCoreBusy() or kUnit:GetOwner() ~= Game.GetLocalPlayer() then return end
	local areaPlots = HasDichenMoliang(kUnit) and AdjacentAuraPlots(kUnit) or {}
	local activationPlots = CanRushMoliang(kUnit) and RushableWonderPlots(kUnit:GetOwner()) or {}
	if #areaPlots > 0 or #activationPlots > 0 then
		UILens.SetLayerHexesArea(lensLayer, kUnit:GetOwner(), areaPlots, activationPlots)
		UILens.ToggleLayerOn(lensLayer)
	end
end

local function RefreshSelectedMoliang(expectedPlayerID, expectedUnitID)
	if not moliangRow or UI.IsGameCoreBusy() then return end
	local localPlayer = Game.GetLocalPlayer()
	if expectedPlayerID ~= nil and expectedPlayerID ~= localPlayer then return end
	local selected = UI.GetHeadSelectedUnit()
	if IsMoliang(selected) and selected:GetOwner() == localPlayer
		and (expectedUnitID == nil or selected:GetID() == expectedUnitID) then
		RealizeGreatPersonLens(selected)
	end
end

if Events.UnitPromoted then
	Events.UnitPromoted.Add(function(playerID, unitID) RefreshSelectedMoliang(playerID, unitID) end)
end
if Events.UnitPropertyChanged then
	Events.UnitPropertyChanged.Add(function(playerID, unitID, name)
		if name == nil or name == "HSA_CHARGES" or name == "HSA_SIGNOFF_USED" then
			RefreshSelectedMoliang(playerID, unitID)
		end
	end)
end
for _, eventName in ipairs({
	"CityProductionChanged", "CityProductionUpdated", "CityProductionCompleted",
	"BuildingAddedToMap", "LocalPlayerTurnBegin",
}) do
	if Events[eventName] then
		Events[eventName].Add(function() RefreshSelectedMoliang() end)
	end
end
