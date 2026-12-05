-- Lysefjord grants enough XP to reach the next promotion. Store the second
-- promotion separately so it is still available after the unit spends the first.
local lysefjord = GameInfo.Features["FEATURE_LYSEFJORDEN"]
if lysefjord == nil or GameInfo.GlobalParameters["HSA_NW_LYSEFJORDEN_EXTRA_PROMOTION"] == nil then return end

local promotionProperty = "HSA_LYSEFJORDEN_EXTRA_PROMOTION"
local checkedPlayers = {}

local function IsSi(playerID)
    local config = PlayerConfigurations[playerID]
    return config ~= nil and config:GetLeaderTypeName() == "LEADER_HONGSHAN_SI"
end

local function GrantIfAdjacent(unit)
    local row = unit and GameInfo.Units[unit:GetType()]
    if row == nil or row.Domain ~= "DOMAIN_SEA" or unit:GetProperty(promotionProperty) == 1 then return end

    local x, y = unit:GetX(), unit:GetY()
    if x < 0 or y < 0 then return end
    for direction = 0, 5 do
        local plot = Map.GetAdjacentPlot(x, y, direction)
        if plot ~= nil and plot:GetFeatureType() == lysefjord.Index then
            local experience = unit:GetExperience()
            if experience == nil then return end
            local ok, err = pcall(function() experience:ChangeStoredPromotions(1) end)
            if ok then
                unit:SetProperty(promotionProperty, 1)
                print("Hongshan: Lysefjord extra promotion for unit " .. unit:GetID())
            else
                print("Hongshan: Lysefjord extra promotion failed: " .. tostring(err))
            end
            return
        end
    end
end

local function OnUnitAtPlot(playerID, unitID)
    if IsSi(playerID) then
        GrantIfAdjacent(UnitManager.GetUnit(playerID, unitID))
    end
end

local function OnPlayerTurnActivated(playerID)
    if checkedPlayers[playerID] or not IsSi(playerID) then return end
    local player = Players[playerID]
    if player == nil then return end
    checkedPlayers[playerID] = true
    for _, unit in player:GetUnits():Members() do GrantIfAdjacent(unit) end
end

Events.UnitMoveComplete.Add(OnUnitAtPlot)
Events.UnitAddedToMap.Add(OnUnitAtPlot)
Events.PlayerTurnActivated.Add(OnPlayerTurnActivated)
