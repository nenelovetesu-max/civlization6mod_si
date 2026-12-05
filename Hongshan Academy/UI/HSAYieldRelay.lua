-- 山河为墨：可继承地块加成里，奇观（以及万神殿等）给地块的加成只有界面端读得到。
-- 游戏核心的 Plot:GetYield 只返回地形 / 地貌 / 资源的基础值（2026-12-03 实测：
-- 沼泽格界面 3 粮 2 锤 2 科，游戏端只读到 3 粮）。所以这里把本地玩家所有空地格的六种
-- 产出回传（EXECUTE_SCRIPT → GameEvents.HSA_PlotYields），游戏端写进 HSA_PY_<yield>，
-- 记空地快照时取较大值。回传时机：每回合开始；自己的世界奇观完工后；新城建立、城市拿到
-- 新地块、自己的空地产出变化后（这些地块当回合就可能放区域）。
-- 游戏端发来的 LuaEvents.HSA_RequestPlotYields 也接，但 LuaEvents 能否从游戏端传到
-- 界面端没有实测过，不能只靠它。
-- 顺序必须与 Scripts/Hongshan_Gameplay.lua 的 YIELD_LIST 一致。
local YIELDS = {}
for _, name in ipairs({ "YIELD_FOOD", "YIELD_PRODUCTION", "YIELD_GOLD", "YIELD_SCIENCE", "YIELD_CULTURE", "YIELD_FAITH" }) do
    local row = GameInfo.Yields[name]
    if row then YIELDS[#YIELDS + 1] = row.Index end
end

local function IsSi(pid)
    local cfg = PlayerConfigurations[pid]
    return cfg ~= nil and cfg:GetLeaderTypeName() == "LEADER_HONGSHAN_SI"
end

-- 城市地块（界面端的取法；GetPurchasedPlots 返回地块序号）
local function CityPlots(city)
    local list = {}
    local ok, plots = pcall(function() return Map.GetCityPlots():GetPurchasedPlots(city) end)
    if ok and type(plots) == "table" then
        for _, id in pairs(plots) do
            local p = Map.GetPlotByIndex(id)
            if p ~= nil then list[#list + 1] = p end
        end
    end
    if #list == 0 then
        local owned
        ok, owned = pcall(function() return city:GetOwnedPlots() end)
        if ok and type(owned) == "table" then
            for _, p in pairs(owned) do
                if type(p) == "number" then p = Map.GetPlotByIndex(p) end
                if p ~= nil then list[#list + 1] = p end
            end
        end
    end
    return list
end

local lastTurn, lastData = nil, nil

-- why：nil = 回合开始，每回合一次；"wonder" = 奇观完工，总是发；
-- "change" = 新城、新地块、空地产出变化，内容和上次发的一样就不发。
local function SendPlotYields(why)
    local pid = Game.GetLocalPlayer()
    if pid == nil or pid < 0 or not IsSi(pid) then return end
    local player = Players[pid]
    if player == nil then return end
    local turn = Game.GetCurrentGameTurn()
    if why == nil then
        if lastTurn == turn then return end
        lastTurn = turn
    end
    local parts, seen = {}, {}
    for _, city in player:GetCities():Members() do
        for _, plot in ipairs(CityPlots(city)) do
            local index = plot:GetIndex()
            local district = plot:GetDistrictType()
            if not seen[index] and (district == nil or district < 0) then
                seen[index] = true
                local vals = {}
                for i = 1, #YIELDS do
                    local v = tonumber(plot:GetYield(YIELDS[i])) or 0
                    vals[#vals + 1] = tostring(math.floor(v + 0.5))
                end
                parts[#parts + 1] = index .. ":" .. table.concat(vals, ",")
            end
        end
    end
    if #parts == 0 then return end
    local data = table.concat(parts, ";")
    if why == "change" and data == lastData then return end
    lastData = data
    print("HSAYieldRelay: " .. #parts .. " plot(s), turn " .. tostring(turn) .. (why and (" (" .. why .. ")") or ""))
    UI.RequestPlayerOperation(pid, PlayerOperations.EXECUTE_SCRIPT, {
        OnStart = "HSA_PlotYields",
        Turn = turn,
        Data = data,
    })
end

-- 每回合开始回传一次；世界奇观完工后再强制回传一次（新加的奇观会改地块产出）。
local function TurnBegin(pid)
    if pid == Game.GetLocalPlayer() then SendPlotYields() end
end
if Events ~= nil and Events.PlayerTurnActivated ~= nil then
    Events.PlayerTurnActivated.Add(TurnBegin)
elseif GameEvents ~= nil and GameEvents.PlayerTurnStarted ~= nil then
    GameEvents.PlayerTurnStarted.Add(TurnBegin)
end
-- 界面端拿不到 GameEvents（基础游戏 DLC/Expansion2/UI/Loaders/TutorialLoader_Expansion2.lua：
-- "GameEvents is no longer accessible via UI threads"），所以听界面事件 Events.WonderCompleted
-- （参数同基础游戏 WonderBuiltPopup.lua）。奇观加成要等这一批事件回放完才反映到界面端的
-- 地块产出，所以先记下，到 GameCoreEventPlaybackComplete 再回传。
local wonderPending = false
if Events ~= nil and Events.WonderCompleted ~= nil then
    Events.WonderCompleted.Add(function(x, y, buildingIndex, playerIndex, cityId, percent)
        if playerIndex ~= Game.GetLocalPlayer() then return end
        if type(percent) == "number" and percent < 100 then return end
        wonderPending = true
    end)
end
-- 新城建立、城市拿到新地块、自己的空地产出变化后也补发：新城当回合就能放区域，回合开始
-- 那次回传里还没有这些地块（2026-12-04 实测：第 6 回合新建的听雨窟当回合在沼泽上放学院，
-- 那格 PY 全 0，快照只有 3 粮，奇观给的锤和科都丢了）。区域格不算，同一批事件只发一次。
local changePending = false
local function MarkChanged(owner)
    if owner ~= nil and owner == Game.GetLocalPlayer() then changePending = true end
end
if Events ~= nil and Events.CityAddedToMap ~= nil then
    Events.CityAddedToMap.Add(function(playerID) MarkChanged(playerID) end)
end
if Events ~= nil and Events.CityTileOwnershipChanged ~= nil then
    Events.CityTileOwnershipChanged.Add(function(owner) MarkChanged(owner) end)
end
-- 参数同基础游戏 WorldView/PlotInfo.lua 的 OnPlotYieldChanged(x, y)
if Events ~= nil and Events.PlotYieldChanged ~= nil then
    Events.PlotYieldChanged.Add(function(x, y)
        if changePending then return end
        local plot = Map.GetPlot(x, y)
        if plot == nil then return end
        local district = plot:GetDistrictType()
        if district ~= nil and district >= 0 then return end
        MarkChanged(plot:GetOwner())
    end)
end
if Events ~= nil and Events.GameCoreEventPlaybackComplete ~= nil then
    Events.GameCoreEventPlaybackComplete.Add(function()
        if wonderPending then
            wonderPending, changePending = false, false
            SendPlotYields("wonder")
        elseif changePending then
            -- 别人的回合里（如回合交替时的边界扩张）先不发，留到自己回合里的下一批事件；
            -- 回合开始那次回传通常已经带上了，到时内容相同就不再发
            local player = Players[Game.GetLocalPlayer()]
            if player == nil or not player:IsTurnActive() then return end
            changePending = false
            SendPlotYields("change")
        end
    end)
end
-- 游戏端也会主动请求（Scripts/Hongshan_Gameplay.lua 的 RequestPlotYields）
if LuaEvents ~= nil and LuaEvents.HSA_RequestPlotYields ~= nil then
    LuaEvents.HSA_RequestPlotYields.Add(function() SendPlotYields("wonder") end)
end
-- 载入标记：Lua.log 里有这一行，说明这个界面 Context 加载了（之后每次回传另打 "N plot(s)" 行，
-- 奇观完工后的那行带 "(wonder)"，新城 / 新地块 / 产出变化后的那行带 "(change)"）
print("HSAYieldRelay: loaded relay-3 (WonderCompleted + changes)")

-- Send the opening request after the player can issue operations. A short retry
-- covers the loading-to-playback transition, and the gameplay handler is one-shot.
if Events and Events.LoadScreenClose then
    Events.LoadScreenClose.Add(function()
        local turn = GameConfiguration.GetStartTurn()
        if Game.GetCurrentGameTurn() ~= turn then return end
        local ok, isSave = pcall(function() return GameConfiguration.IsSavedGame() end)
        if not ok or isSave ~= false then
            print("HSA Wonder Start: skipped first-turn check (" .. (ok and "loaded save" or "save status unavailable") .. ")")
            return
        end
        local function selection(key)
            local value = GameConfiguration.GetValue(key)
            return type(value) == "table" and table.concat(value, ",") or ""
        end
        local params = {
            OnStart = "HSA_CheckNewGameWonderStart",
            StartTurn = turn,
            Excluded = selection("EXCLUDE_NATURAL_WONDERS"),
            Selected = selection("START_NATURAL_WONDERS"),
        }
        local elapsed, attempts = 0, 0
        ContextPtr:SetUpdate(function(dt)
            if Game.GetCurrentGameTurn() ~= turn then
                ContextPtr:ClearUpdate()
                return
            end
            elapsed = elapsed + dt
            local playerID = Game.GetLocalPlayer()
            local player = Players[playerID]
            if player == nil or not player:IsTurnActive() or elapsed < 0.4 then return end
            if player:GetProperty("HSA_NW_START_CHECKED") or attempts >= 5 then
                ContextPtr:ClearUpdate()
                return
            end
            elapsed, attempts = 0, attempts + 1
            if attempts == 1 then
                print("HSA Wonder Start: sending turn " .. turn .. " check, selected=" .. params.Selected
                    .. ", excluded=" .. params.Excluded)
            end
            UI.RequestPlayerOperation(playerID, PlayerOperations.EXECUTE_SCRIPT, params)
        end)
    end)
end
