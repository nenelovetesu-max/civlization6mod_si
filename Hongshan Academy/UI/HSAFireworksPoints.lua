-- Shared UI/gameplay rules for the points earned by Fireworks of Fate.
HSAFireworksPoints = {}
local poolKey = "HSA_FIREWORKS_GPP"
function HSAFireworksPoints.Balance(player)
    return player:GetProperty(poolKey) or 0
end

function HSAFireworksPoints.Deposit(player, cost)
    local reward = math.floor(cost / 2)
    player:SetProperty(poolKey, HSAFireworksPoints.Balance(player) + reward)
    return reward, cost
end

function HSAFireworksPoints.Offers(player)
    local offers = {}
    local balance = HSAFireworksPoints.Balance(player)
    if balance <= 0 then return offers end
    local greatPeople = Game.GetGreatPeople()
    local points = player:GetGreatPeoplePoints()
    if not greatPeople or not points then return offers end
    for _, entry in ipairs(greatPeople:GetTimeline() or {}) do
        if entry.Claimant == nil and entry.Individual ~= nil and entry.Class ~= nil
            and type(entry.Cost) == "number" and entry.Cost > 0 then
            local current = points:GetPointsTotal(entry.Class)
            local conditions = greatPeople.GetEarnConditionsText and greatPeople:GetEarnConditionsText(player:GetID(), entry.Individual)
            if type(current) == "number" and current < entry.Cost and (conditions == nil or conditions == "") then
                local missing = math.ceil(entry.Cost - current)
                offers[#offers + 1] = {
                    individual = entry.Individual, class = entry.Class,
                    missing = missing, amount = math.min(balance, missing),
                }
            end
        end
    end
    return offers
end

function HSAFireworksPoints.Spend(player, offer)
    local balance = HSAFireworksPoints.Balance(player)
    if offer.amount <= 0 or offer.amount > balance then return end
    local points = player:GetGreatPeoplePoints()
    local before = points:GetPointsTotal(offer.class)
    points:ChangePointsTotal(offer.class, offer.amount)
    local gained = points:GetPointsTotal(offer.class) - before
    if gained <= 0 then return end
    player:SetProperty(poolKey, balance - offer.amount)
    return offer.amount
end
