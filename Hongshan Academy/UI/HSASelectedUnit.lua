-- Highlight 涤尘's 1-tile aura around the selected Moliang, matching Great Generals.
if RealizeGreatPersonLens == nil then pcall(include, "DL_SelectedUnit") end
if RealizeGreatPersonLens == nil then pcall(include, "SelectedUnit_Expansion2") end
if RealizeGreatPersonLens == nil then include("SelectedUnit") end

local lensLayer = m_HexColoringGreatPeople or UILens.CreateLensLayerHash("Hex_Coloring_Great_People")
local moliangRow = GameInfo.Units and GameInfo.Units["UNIT_HONGSHAN_MOLIANG"]
local dichenRow = GameInfo.UnitPromotions and GameInfo.UnitPromotions["PROMOTION_HSA_DICHEN"]

local function HasDichenMoliang(unit)
	if not unit or not moliangRow or not dichenRow then return false end
	if unit:GetUnitType() ~= moliangRow.Index then return false end
	local exp = unit:GetExperience()
	return exp ~= nil and exp:HasPromotion(dichenRow.Index)
end

local function AdjacentAuraPlots(unit)
	local plots = {}
	local seen = {}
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

local baseRealizeGreatPersonLens = RealizeGreatPersonLens
function RealizeGreatPersonLens(kUnit)
	if baseRealizeGreatPersonLens then
		baseRealizeGreatPersonLens(kUnit)
	end
	if kUnit ~= nil and not UI.IsGameCoreBusy() and kUnit:GetOwner() == Game.GetLocalPlayer()
		and HasDichenMoliang(kUnit) then
		local areaPlots = AdjacentAuraPlots(kUnit)
		if #areaPlots > 0 then
			UILens.SetLayerHexesArea(lensLayer, kUnit:GetOwner(), areaPlots, {})
			UILens.ToggleLayerOn(lensLayer)
		end
	end
end

if Events.UnitPromoted then
	Events.UnitPromoted.Add(function(playerID, unitID)
		if playerID == Game.GetLocalPlayer() then
			local selected = UI.GetHeadSelectedUnit()
			if selected ~= nil and selected:GetOwner() == playerID and selected:GetID() == unitID then
				RealizeGreatPersonLens(selected)
			end
		end
	end)
end
