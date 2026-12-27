-- Relay the engine-scaled project cost when it is available only in the UI.
local project = GameInfo.Projects["PROJECT_HONGSHAN_FIREWORKS"]
local hasPendingCredits = true

local function SendCredits()
    if not hasPendingCredits or not project then return end
    local pid = Game.GetLocalPlayer()
    local sender = Players[pid]
    if not sender or not sender:IsTurnActive() then return end

    hasPendingCredits = false
    for _, owner in ipairs(PlayerManager.GetAliveMajors()) do
        local ownerID = owner:GetID()
        local config = PlayerConfigurations[ownerID]
        if config and config:GetCivilizationTypeName() == "CIVILIZATION_HONGSHAN_ACADEMY"
            and (ownerID == pid or not owner:IsHuman()) then
            for _, city in owner:GetCities():Members() do
                local completed = city:GetProperty("HSA_FW_COMPLETED") or 0
                local credited = city:GetProperty("HSA_FW_CREDITED") or 0
                if completed > credited then
                    local cost = city:GetBuildQueue():GetProjectCost(project.Index)
                    if type(cost) == "number" and cost > 0 then
                        for completion = credited + 1, completed do
                            UI.RequestPlayerOperation(pid, PlayerOperations.EXECUTE_SCRIPT, {
                                OnStart = "HSA_CreditFireworksPoints", Owner = ownerID, CityID = city:GetID(),
                                Completion = completion, Cost = cost,
                            })
                        end
                    end
                end
            end
        end
    end
end
Events.CityProjectCompleted.Add(function(_, _, projectID, _, _, _, cancelled)
    local row = projectID and GameInfo.Projects[projectID]
    if project and row and row.Index == project.Index and cancelled ~= true and cancelled ~= 1 then
        hasPendingCredits = true
    end
end)
Events.GameCoreEventPlaybackComplete.Add(SendCredits)
Events.LocalPlayerTurnBegin.Add(function()
    hasPendingCredits = true
    SendCredits()
end)
