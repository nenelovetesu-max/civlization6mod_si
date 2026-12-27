-- The stock free-point modifier makes the balance visible in the native popup.
-- The game uses it as a permanent bonus, so point recruitment settles our share explicitly.
HSAFireworksPoints = {}
local pendingKey = "HSA_FIREWORKS_GPP"
local balanceKey = "HSA_FIREWORKS_GPP_NATIVE"
local manorRateKey = "HSA_YYZ_GP_RATE"
local highestBit = 22

function HSAFireworksPoints.Balance(player)
    return player:GetProperty(balanceKey) or 0
end

-- The stock free-point effects use whole amounts. The exact balance includes the
-- saved half-point remainder, which is posted alongside the next half-point deposit.
function HSAFireworksPoints.UnpostedProgress(player)
    local pending = player:GetProperty(pendingKey) or 0
    if pending < 0 then return pending end
    return pending % 1
end

function HSAFireworksPoints.ManorRate(player)
    return player:GetProperty(manorRateKey) or 0
end

function HSAFireworksPoints.Flush(player)
    local pending = player:GetProperty(pendingKey) or 0
    -- Floor the signed difference so a debit keeps any saved fraction on the ledger.
    local whole = math.floor(pending)
    if whole == 0 then return end

    local direction = whole < 0 and -1 or 1
    local prefix = whole < 0 and "HSA_SPENT_GPP_" or "HSA_FREE_GPP_"
    local remaining = math.abs(whole)
    for bit = highestBit, 0, -1 do
        local amount = 2 ^ bit
        if remaining >= amount then
            local ok, instance = pcall(function() return player:AttachModifierByID(prefix .. bit) end)
            if not ok or type(instance) ~= "number" or instance < 0 then
                print("Hongshan: native great person points pending " .. remaining * direction .. " for player " .. player:GetID())
                return
            end
            remaining = remaining - amount
            pending = pending - amount * direction
            player:SetProperty(balanceKey, HSAFireworksPoints.Balance(player) + amount * direction)
            player:SetProperty(pendingKey, pending)
        end
    end
end

function HSAFireworksPoints.Deposit(player, reward)
    if reward <= 0 then return end
    player:SetProperty(pendingKey, (player:GetProperty(pendingKey) or 0) + reward)
    HSAFireworksPoints.Flush(player)
end

function HSAFireworksPoints.Recruit(player, individual)
    HSAFireworksPoints.Flush(player)
    local people = Game.GetGreatPeople()
    local points = player:GetGreatPeoplePoints()
    local id = player:GetID()
    if not people or not points or not people:CanRecruitPerson(id, individual) then return end
    local entry
    for _, candidate in ipairs(people:GetTimeline()) do
        if candidate.Individual == individual then entry = candidate; break end
    end
    if not entry or not entry.Class or type(entry.Cost) ~= "number" or entry.Cost <= 0 then return end

    local balance = HSAFireworksPoints.Balance(player)
    local pending = player:GetProperty(pendingKey) or 0
    local total = points:GetPointsTotal(entry.Class)
    if total + math.min(0, pending) < entry.Cost then return end
    local spent = math.min(balance, math.max(0, math.ceil(entry.Cost - (total - balance))))
    people:RecruitPerson(id, individual)
    for _, candidate in ipairs(people:GetTimeline()) do
        if candidate.Individual == individual then return end
    end
    if spent > 0 then
        player:SetProperty(pendingKey, pending - spent)
        HSAFireworksPoints.Flush(player)
        print("Hongshan: native great person " .. individual .. " for player " .. id .. ", shared points used " .. spent)
    end
    return true
end

-- 放弃 (pass) spends the shared balance first. The engine checks and charges a pass against the
-- class's own points only, while the shared balance sits in the stock free points, which it counts
-- for recruiting but not for passing. So PassPrepare lends the class what it lacks to recruit (only
-- when the shared balance covers that), the engine's REJECT_GREAT_PERSON runs next, and PassSettle
-- takes the loan back and moves the part of the engine's actual charge that the balance can pay
-- from the class to the balance. RequestPass sends the three requests together from the UI.
local passKey = "HSA_FIREWORKS_PASS"

function HSAFireworksPoints.PassPrepare(player, individual)
    HSAFireworksPoints.PassSettle(player)
    HSAFireworksPoints.Flush(player)
    local people = Game.GetGreatPeople()
    local points = player:GetGreatPeoplePoints()
    local balance = HSAFireworksPoints.Balance(player)
    local pending = player:GetProperty(pendingKey) or 0
    if not people or not points or balance <= 0 or pending < 0 or pending >= 1 then return end
    local entry
    for _, candidate in ipairs(people:GetTimeline()) do
        if candidate.Individual == individual then entry = candidate; break end
    end
    if not entry or not entry.Class or type(entry.Cost) ~= "number" or entry.Cost <= 0 then return end
    -- An eligible candidate may already list this player as claimant before recruitment.
    if type(entry.Claimant) == "number" and entry.Claimant >= 0
        and (entry.Claimant ~= player:GetID() or not people:CanRejectPerson(player:GetID(), individual)) then return end
    local native = points:GetPointsTotal(entry.Class) - balance
    local loan = 0
    if native + balance >= entry.Cost then loan = math.max(0, math.ceil(entry.Cost - native)) end
    if loan > 0 then points:ChangePointsTotal(entry.Class, loan) end
    player:SetProperty(passKey, string.format("%d,%d,%d,%s", individual, entry.Class, loan, tostring(native + loan)))
end

-- Also run at load and at the start of each turn, when no pass is under way: a loan left by a lost
-- request is taken back, and a charge whose settlement was lost is still moved to the balance.
function HSAFireworksPoints.PassSettle(player)
    local saved = player:GetProperty(passKey)
    if saved == nil then return end
    player:SetProperty(passKey, nil)
    local individual, class, loan, expected = tostring(saved):match("^(%-?%d+),(%-?%d+),(%-?%d+),(.+)$")
    individual, class, loan, expected = tonumber(individual), tonumber(class), tonumber(loan), tonumber(expected)
    local points = player:GetGreatPeoplePoints()
    if not points or not class or not loan or not expected then return end
    local balance = HSAFireworksPoints.Balance(player)
    local charged = expected - (points:GetPointsTotal(class) - balance)
    if charged <= 1e-6 then
        if loan ~= 0 then points:ChangePointsTotal(class, -loan) end
        print("Hongshan: pass of great person " .. tostring(individual) .. " not made for player " .. player:GetID())
        return
    end
    local shared = math.min(balance, math.floor(charged + 1e-6))
    if shared - loan ~= 0 then points:ChangePointsTotal(class, shared - loan) end
    if shared > 0 then
        player:SetProperty(pendingKey, (player:GetProperty(pendingKey) or 0) - shared)
        HSAFireworksPoints.Flush(player)
    end
    print("Hongshan: passed great person " .. tostring(individual) .. " for player " .. player:GetID()
        .. ", cost " .. charged .. ", shared points used " .. shared)
end

-- UI side: the pass with its preparation and settlement, in this order.
function HSAFireworksPoints.RequestPass(playerID, individual)
    UI.RequestPlayerOperation(playerID, PlayerOperations.EXECUTE_SCRIPT, { OnStart = "HSA_PassPrepare", Individual = individual })
    local params = {}
    params[PlayerOperations.PARAM_GREAT_PERSON_INDIVIDUAL_TYPE] = individual
    UI.RequestPlayerOperation(playerID, PlayerOperations.REJECT_GREAT_PERSON, params)
    UI.RequestPlayerOperation(playerID, PlayerOperations.EXECUTE_SCRIPT, { OnStart = "HSA_PassSettle", Individual = individual })
end

function HSAFireworksPoints.RecruitAI(player)
    if HSAFireworksPoints.Balance(player) <= 0 then return end
    local people = Game.GetGreatPeople()
    local points = player:GetGreatPeoplePoints()
    if not people or not points then return end
    for _, entry in ipairs(people:GetTimeline()) do
        if entry.Class and type(entry.Cost) == "number"
            and points:GetPointsTotal(entry.Class) - HSAFireworksPoints.Balance(player) < entry.Cost then
            HSAFireworksPoints.Recruit(player, entry.Individual)
        end
    end
end
