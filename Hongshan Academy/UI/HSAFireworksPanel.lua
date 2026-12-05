include("HSAFireworksPoints")

local open = false
local offers = {}
local pending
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
                        UI.RequestPlayerOperation(pid, PlayerOperations.EXECUTE_SCRIPT, {
                            OnStart = "HSA_CreditFireworksPoints", Owner = ownerID, CityID = city:GetID(),
                            Completion = credited + 1, Cost = cost,
                        })
                    end
                end
            end
        end
    end
end
local function Refresh()
    local player = Players[Game.GetLocalPlayer()]
    local balance = player and HSAFireworksPoints.Balance(player) or 0
    local title = Locale.Lookup("LOC_HSA_FIREWORKS_POOL_TITLE", balance)
    Controls.Open:SetText(title)
    Controls.Open:SetHide(balance == 0)
    Controls.Panel:SetHide(not open)
    if not open then return end

    Controls.Title:SetText(title)
    offers = player and HSAFireworksPoints.Offers(player) or {}
    table.sort(offers, function(a, b) return a.class < b.class end)
    Controls.Empty:SetHide(#offers > 0)
    for i = 1, 9 do
        local offer = offers[i]
        local button = Controls["Offer" .. i]
        button:SetHide(offer == nil)
        if offer then
            local class = GameInfo.GreatPersonClasses[offer.class]
            local person = GameInfo.GreatPersonIndividuals[offer.individual]
            button:SetText(Locale.Lookup("LOC_HSA_FIREWORKS_POOL_OFFER", Locale.Lookup(class.Name), offer.amount))
            button:SetToolTipString(Locale.Lookup("LOC_HSA_FIREWORKS_POOL_OFFER_TT", Locale.Lookup(person.Name), offer.missing, offer.amount))
            button:SetDisabled(pending ~= nil or not player:IsTurnActive())
        end
    end
end

Controls.Open:RegisterCallback(Mouse.eLClick, function()
    open = not open
    Refresh()
end)
Controls.Close:RegisterCallback(Mouse.eLClick, function()
    open = false
    Refresh()
end)
for i = 1, 9 do
    local slot = i
    Controls["Offer" .. slot]:RegisterCallback(Mouse.eLClick, function()
        local pid = Game.GetLocalPlayer()
        local player = Players[pid]
        local offer = offers[slot]
        if not player or not offer or pending then return end
        pending = HSAFireworksPoints.Balance(player)
        UI.RequestPlayerOperation(pid, PlayerOperations.EXECUTE_SCRIPT, {
            OnStart = "HSA_SpendFireworksPoints", Individual = offer.individual,
            Amount = offer.amount, Balance = pending, Turn = Game.GetCurrentGameTurn(),
        })
        Refresh()
    end)
end
Events.CityProjectCompleted.Add(function(_, _, projectID, _, _, _, cancelled)
    local row = projectID and GameInfo.Projects[projectID]
    if project and row and row.Index == project.Index and cancelled ~= true and cancelled ~= 1 then
        hasPendingCredits = true
    end
end)
-- Playback completion follows the synchronized operation and refreshes the saved balance.
Events.GameCoreEventPlaybackComplete.Add(function()
    pending = nil
    SendCredits()
    Refresh()
end)
Events.LocalPlayerTurnBegin.Add(function()
    hasPendingCredits = true
    SendCredits()
    Refresh()
end)
Events.LocalPlayerTurnEnd.Add(function()
    open = false
    pending = nil
    Refresh()
end)
Refresh()
