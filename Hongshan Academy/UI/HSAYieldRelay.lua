-- 山河为墨：可继承地块加成里，奇观（以及万神殿等）给地块的加成只有界面端读得到。
-- 游戏核心的 Plot:GetYield 只返回地形 / 地貌 / 资源的基础值（2026-12-03 实测：
-- 沼泽格界面 3 粮 2 锤 2 科，游戏端只读到 3 粮）。所以本地玩家每回合开始、以及
-- 自己的世界奇观完工后，这里把本地玩家所有空地格的六种产出回传（EXECUTE_SCRIPT →
-- GameEvents.HSA_PlotYields），游戏端写进 HSA_PY_<yield>，记空地快照时取较大值。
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

local lastTurn = nil

local function SendPlotYields(force)
    local pid = Game.GetLocalPlayer()
    if pid == nil or pid < 0 or not IsSi(pid) then return end
    local player = Players[pid]
    if player == nil then return end
    -- 每回合至少一次；奇观完工时强制再来一次
    local turn = Game.GetCurrentGameTurn()
    if not force and lastTurn == turn then return end
    lastTurn = turn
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
    print("HSAYieldRelay: " .. #parts .. " plot(s), turn " .. tostring(turn))
    UI.RequestPlayerOperation(pid, PlayerOperations.EXECUTE_SCRIPT, {
        OnStart = "HSA_PlotYields",
        Turn = Game.GetCurrentGameTurn(),
        Data = table.concat(parts, ";"),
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
if Events ~= nil and Events.GameCoreEventPlaybackComplete ~= nil then
    Events.GameCoreEventPlaybackComplete.Add(function()
        if not wonderPending then return end
        wonderPending = false
        SendPlotYields(true)
    end)
end
-- 游戏端也会主动请求（Scripts/Hongshan_Gameplay.lua 的 RequestPlotYields）
if LuaEvents ~= nil and LuaEvents.HSA_RequestPlotYields ~= nil then
    LuaEvents.HSA_RequestPlotYields.Add(function() SendPlotYields(true) end)
end
-- 载入标记：Lua.log 里有这一行，说明这个界面 Context 加载了（之后每次回传另打 "N plot(s)" 行）
print("HSAYieldRelay: loaded relay-2 (WonderCompleted)")
