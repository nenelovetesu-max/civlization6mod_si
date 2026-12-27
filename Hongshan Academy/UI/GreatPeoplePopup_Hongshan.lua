-- Loaded by the native GreatPeoplePopup_ wildcard include.
include("HSAFireworksPoints")

local function SharedBalance(player)
    return player and HSAFireworksPoints.Balance(player) or 0
end

local StockRecruit = OnRecruitButtonClick

function OnRecruitButtonClick(individual)
    local id = Game.GetLocalPlayer()
    local player = Players[id]
    if not player or SharedBalance(player) <= 0 then
        return StockRecruit(individual)
    end
    UI.RequestPlayerOperation(id, PlayerOperations.EXECUTE_SCRIPT, {
        OnStart = "HSA_RecruitWithSharedPoints", Individual = individual,
    })
    Close()
end

-- 放弃 spends the shared points first (HSAFireworksPoints.PassPrepare and PassSettle). The engine
-- offers a pass only when the class's own points cover it, so a person the player can recruit only
-- with shared points gets the button here; the cost shown says how much of it is shared.
local StockPopulate = PopulateData

function PopulateData(data, isPast)
    StockPopulate(data, isPast)
    local id = Game.GetLocalPlayer()
    local player = Players[id]
    if isPast or not player or type(data) ~= "table"
        or (GetDisplayPlayerID and GetDisplayPlayerID() ~= id) then return end
    local unposted = HSAFireworksPoints.UnpostedProgress(player)
    local rate = HSAFireworksPoints.ManorRate(player)
    if unposted ~= 0 or rate > 0 then
        for _, pointsByPlayer in pairs(data.PointsByClass or {}) do
            for _, row in ipairs(pointsByPlayer) do
                if row.PlayerID == id then
                    row.PointsTotal = row.PointsTotal + unposted
                    row.PointsPerTurn = row.PointsPerTurn + rate
                end
            end
        end
    end
    local balance = SharedBalance(player)
    if balance <= 0 or type(data.Timeline) ~= "table" then return end
    local people = Game.GetGreatPeople()
    for _, person in ipairs(data.Timeline) do
        local claimant = person.ClaimantID
        local canOfferPass = claimant == nil or claimant < 0 or (claimant == id and person.CanReject)
        if person.IndividualID ~= nil and person.ClassID ~= nil and canOfferPass then
            local cost = person.RejectCost
            if not person.CanReject and person.CanRecruit then
                local ok, value = pcall(function() return people:GetRejectCost(id, person.IndividualID) end)
                if ok and type(value) == "number" and value > 0 then
                    cost = value
                    person.CanReject = true
                end
            end
            if person.CanReject and type(cost) == "number" and cost > 0 then
                person.RejectCost = Locale.Lookup("LOC_HSA_GREAT_PEOPLE_PASS_COST", cost, math.min(balance, cost))
            end
        end
    end
end

local StockReject = OnRejectButtonClick

function OnRejectButtonClick(individual)
    local id = Game.GetLocalPlayer()
    if SharedBalance(Players[id]) <= 0 then
        return StockReject(individual)
    end
    HSAFireworksPoints.RequestPass(id, individual)
    Close()
end
