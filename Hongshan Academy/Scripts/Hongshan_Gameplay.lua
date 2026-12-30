-- =====================================================================
-- 宏山科学院 · 祀 (Hongshan Academy - Si) v0.6.29 — gameplay script
--
-- The SQL files set up modifiers; this script feeds them and does the
-- parts that need Lua:
--   1. City yields, worked out every turn and written as binary "bit"
--      properties on the city-centre plot (Hongshan_Civ_LuaYields.sql turns
--      them into real yields):
--        山河为墨  world wonders next to a natural wonder, or on a tile that had
--                  extra yields, also give what the tile gave when it was empty
--                  (plot properties HSA_S_* / HSA_SB_*, recorded every turn on our
--                  empty tiles); 落款 rewards on the wonder tile; the old
--                  natural-wonder appeal bits (HSA_NWAPPEAL) are kept at zero;
--        缘缘庄    production = 25% of the Manor's own housing (appeal + adjacent
--                  mountains, wonders and river), minimum 1 per completed 缘缘庄 (the
--                  same amount of food, gold and tourism: HSA_YYZ_Y_* bits on its tile);
--        烟火生缘  while it runs: food = 50% of the city's production.
--   2. 山河为墨  first world wonder discount; one free Technology and one free Civic per
--                finished wonder (may include boosted items, wonder's own era first);
--                壤流不息 (civilization, since modinfo 82): one Eureka and one Inspiration
--                per finished wonder (stacks with Si's leader trait), and the HSA_ATT_*
--                modifiers attached once per player; +3 era score the first
--                time each natural wonder joins our territory. Wonder era score is not
--                doubled (v0.6.29). (The wonder's own effects are doubled by
--                Hongshan_Leader_WonderTwice_*.sql; wonders cost 25% less (95% for the first) through a
--                one-time construction credit.)
--   3. 墨魉      the starting Warrior becomes a 墨魉; starting promotion; build
--                charges: 1 of its own (+2 while we own the Pyramids), then 研墨 3, 起笔 3,
--                写意 3, 自在 / 涤尘 / 逍遥 1 each, 点睛 3 charges per era (unit property
--                HSA_CHARGES); 写意 makes a new 墨魉 in the capital; hidden inherent
--                era growth (+2 per era after Ancient), 点睛 bonus damage and death
--                respawn, 写意's view (abilities); Qin-style wonder speed-up (5% per charge) and 落款
--                (10% per charge, independent overflow rewards), on the wonder's tile or next to
--                it (WonderSitePlot; Mountains since modinfo 83, every wonder since 87): the
--                unit-panel buttons in UI/Hongshan_UnitPanel.lua send HSA_MoliangRush /
--                HSA_MoliangSignoff; AI players spend up to 4 charges per unit at turn
--                start (AIRush) but keep 2 per unit for 落款. A corps / army keeps the
--                charges of both units (the units are cached, see ReconcileFormations).
--                墨魉 the player did not train (the starting one, the natural wonder
--                gift, 写意) carry HSA_FREE and get their gold maintenance back every turn.
--                Crossing a river costs 墨魉 no extra movement (ABILITY_HSA_MOLIANG_RIVERS, modinfo 88).
--   4. 缘缘庄    +1 housing per adjacent mountain or wonder tile and +1 on a river. An active
--                Manor adds 0.2 shared points per citizen per developed luxury type, rounded across cities.
--      山河为墨  districts: the inherited tile yields (as for wonders above), on
--                the district itself (HSA_DT_* bits on the district's plot); the
--                +1 per wonder tile is native adjacency (SQL).
--   5. 烟火生缘  creates a luxury resource on completion and credits the shared point pool.
--
-- Everything is idempotent (guarded by player / plot / unit properties),
-- so events that fire twice or on load do no harm.
-- Log lines start with "Hongshan:" in Lua.log.
--
-- Civ6's Lua refuses to load a function that needs 200 registers ("Function or expression
-- requires too many registers"), and then none of this file runs. Every top-level local keeps
-- a register until the end of the file, so most of section 3 sits in a do-block and only the
-- names it declares in front of the block outlive it. Put new helpers inside a block too
-- (2026-12-03: one more top-level constant took the main chunk to 200).
-- =====================================================================

local function Log(msg)
	print("Hongshan: " .. tostring(msg))
end

include("HSAWonderYields")
include("HSAFireworksPoints")
include("HSAMoliangAir")
include("HSAMoliangMaintenance")
include("HSAWonderStart")

local CIV_TYPE = "CIVILIZATION_HONGSHAN_ACADEMY"

-- tunables (bit counts must match the SQL files) -----------------------
local Y_BITS             = 20   -- Hongshan_Civ_LuaYields.sql
local HOUSE_BITS         = 6    -- Hongshan_District_Housing.sql
local GROW_BITS          = 5    -- clear retired resource-growth properties from older saves
local DT_BITS            = 5    -- Hongshan_Leader_NWDistrictTiles.sql
local NWAPP_BITS         = 2    -- Hongshan_Leader_NWAppeal.sql
local RETIRED_ERA_LEVELS = 9    -- Retained for clearing legacy 点睛 strength.
local MAX_GROWTH_LEVEL   = 8    -- ABILITY_HONGSHAN_MOLIANG_GROWTH_1..8
-- one 加速 charge = 5% of the wonder's original cost (before our discount). A mod's own GlobalParameters row is read
-- from GameInfo: the GlobalParameters.NAME shortcut only holds the base game's values.
local function ModParameter(name, default)
	local value
	pcall(function()
		local row = GameInfo.GlobalParameters[name]
		if row ~= nil then value = tonumber(row.Value) end
	end)
	if value == nil then
		pcall(function() value = tonumber(GlobalParameters[name]) end)
	end
	return value or default
end
local RUSH_PCT           = ModParameter("HSA_MOLIANG_RUSH_PERCENT", 5)
local PYRAMID_CHARGES    = 2    -- the Pyramids' +1 Builder charge, doubled by 山河为墨
local PROJECT_FOOD_PCT   = 50   -- 烟火生缘: food per turn = 50% of the city's production (40% until modinfo 81)
-- 墨魉 build charges: every unit has BASE_CHARGES; each promotion adds its own amount
-- once; 点睛 adds CHARGES_PER_ERA per era since the Ancient era (eras already passed too)
local BASE_CHARGES       = 1
local PROMO_CHARGES      = { YANMO = 3, QIBI = 3, BAIMIAO = 3, ZIZAI = 1, DICHEN = 1, XIAOYAO = 1, DIANJING = 0 }
local CHARGES_PER_ERA    = 3
local AI_CHARGES_PER_TURN = 4   -- AI: charges each 墨魉 may spend at the start of its turn
local AI_IDLE_SIGNOFF_TURNS = 3 -- AI: turn starts in a row with no world wonder under construction (at peace) before idle 墨魉 sign off
local AI_SIGNOFF_RESERVE = 2    -- AI: charges each 墨魉 keeps for 落款
-- 落款: progress per charge and refund per overflow charge (both % of the wonder's cost).
-- Each overflow charge adds a random standard yield: +1 a turn on a wonder still being
-- built, or +0.5 a turn on a wonder that already stands. Keep the
-- stored half-point and tenth-point units so old rewards retain their original amounts.
-- v0.6.32-fix16: Sign Off no longer grants Great Person points.
local SIGNOFF_PCT        = ModParameter("HSA_MOLIANG_SIGNOFF_PERCENT", 10)
local SIGNOFF_REFUND_PCT = 1
local SIGNOFF_GP_BITS    = 24   -- twentieth-point bits in Hongshan_Leader_WonderTwice_GreatPeople.sql
local FINISHED_TENTHS    = 5    -- new rewards only; saved rewards are stored as earned

local LUA_YIELDS = {             -- yield, property prefix
	{ "YIELD_FOOD",       "HSA_Y_FOOD"  },
	{ "YIELD_PRODUCTION", "HSA_Y_PROD"  },
	{ "YIELD_GOLD",       "HSA_Y_GOLD"  },
	{ "YIELD_SCIENCE",    "HSA_Y_SCI"   },
	{ "YIELD_CULTURE",    "HSA_Y_CULT"  },
	{ "YIELD_FAITH",      "HSA_Y_FAITH" },
}

-- database lookups -----------------------------------------------------
local function RowIndex(tableName, typeName)
	local t = GameInfo[tableName]
	if t == nil then return nil end
	local row = t[typeName]
	if row == nil then return nil end
	return row.Index
end

local UNIT_MOLIANG  = RowIndex("Units", "UNIT_HONGSHAN_MOLIANG")
local UNIT_WARRIOR  = RowIndex("Units", "UNIT_WARRIOR")
local PYRAMIDS      = RowIndex("Buildings", "BUILDING_PYRAMIDS")
local DISTRICT_YYZ  = RowIndex("Districts", "DISTRICT_HONGSHAN_YUANYUAN")
local CITY_CENTER   = RowIndex("Districts", "DISTRICT_CITY_CENTER")
local WONDER_DIST   = RowIndex("Districts", "DISTRICT_WONDER")
local YIELD_CULTURE = RowIndex("Yields", "YIELD_CULTURE")
local PROJECT_FW    = RowIndex("Projects", "PROJECT_HONGSHAN_FIREWORKS")
local YIELD_SCIENCE = RowIndex("Yields", "YIELD_SCIENCE")
local YIELD_FOOD    = RowIndex("Yields", "YIELD_FOOD")
local YIELD_GOLD    = RowIndex("Yields", "YIELD_GOLD")
local YIELD_PROD    = RowIndex("Yields", "YIELD_PRODUCTION")

local YIELD_LIST = {}            -- { index, prefix }
for _, y in ipairs(LUA_YIELDS) do
	local idx = RowIndex("Yields", y[1])
	if idx ~= nil then
		table.insert(YIELD_LIST, { idx, y[2] })
	end
end

-- The classes whose Sign Off Great Person bits older saves may carry; they are cleared
-- (v0.6.32-fix16). Great Prophets were never included.
local SIGNOFF_GP_CLASSES = {}
for _, key in ipairs({"ADMIRAL", "ARTIST", "ENGINEER", "GENERAL", "MERCHANT", "MUSICIAN", "SCIENTIST", "WRITER"}) do
	local class = "GREAT_PERSON_CLASS_" .. key
	if GameInfo.GreatPersonClasses and GameInfo.GreatPersonClasses[class] then table.insert(SIGNOFF_GP_CLASSES, class) end
end

local DT_LIST = {}               -- { index, prefix } for the district-tile bits
for _, y in ipairs({ { "YIELD_FOOD", "HSA_DT_FOOD" }, { "YIELD_PRODUCTION", "HSA_DT_PROD" }, { "YIELD_GOLD", "HSA_DT_GOLD" },
		{ "YIELD_SCIENCE", "HSA_DT_SCI" }, { "YIELD_CULTURE", "HSA_DT_CULT" }, { "YIELD_FAITH", "HSA_DT_FAITH" } }) do
	local idx = RowIndex("Yields", y[1])
	if idx ~= nil then
		table.insert(DT_LIST, { idx, y[2] })
	end
end

local PROMO = {}
for _, key in ipairs({ "YANMO", "QIBI", "BAIMIAO", "ZIZAI", "DICHEN", "XIAOYAO", "DIANJING" }) do
	PROMO[key] = RowIndex("UnitPromotions", "PROMOTION_HSA_" .. key)
end

local function IsWorldWonder(row)
	return row ~= nil and (row.IsWonder == true or row.IsWonder == 1)
end

local WONDERS = {}
for row in GameInfo.Buildings() do
	if IsWorldWonder(row) then
		table.insert(WONDERS, row.Index)
	end
end

-- base tile yields (terrain + feature + resource), to tell what an improvement adds
local TERRAIN_YIELD, FEATURE_YIELD, RESOURCE_YIELD = {}, {}, {}
local function AddYieldRow(tbl, key, yieldType, amount)
	local y = GameInfo.Yields[yieldType]
	if key == nil or y == nil or amount == nil then return end
	if tbl[key] == nil then tbl[key] = {} end
	tbl[key][y.Index] = (tbl[key][y.Index] or 0) + amount
end
for row in GameInfo.Terrain_YieldChanges() do
	AddYieldRow(TERRAIN_YIELD, RowIndex("Terrains", row.TerrainType), row.YieldType, row.YieldChange)
end
for row in GameInfo.Feature_YieldChanges() do
	AddYieldRow(FEATURE_YIELD, RowIndex("Features", row.FeatureType), row.YieldType, row.YieldChange)
end
for row in GameInfo.Resource_YieldChanges() do
	AddYieldRow(RESOURCE_YIELD, RowIndex("Resources", row.ResourceType), row.YieldType, row.YieldChange)
end

-- small helpers ----------------------------------------------------------
local function IsHongshan(playerID)
	if type(playerID) ~= "number" or playerID < 0 then return false end
	local cfg = PlayerConfigurations[playerID]
	return cfg ~= nil and cfg:GetCivilizationTypeName() == CIV_TYPE
end

local function HasSiAbility(playerID)
    local cfg = PlayerConfigurations[playerID]
    return cfg ~= nil and cfg:GetLeaderTypeName() == "LEADER_HONGSHAN_SI"
end

local function SafeCall(fn, fallback)
	local ok, result = pcall(fn)
	if ok and result ~= nil then return result end
	return fallback
end

local function RandomIndex(n, reason)
    local roll = SafeCall(function() return TerrainBuilder.GetRandomNumber(n, reason) end, nil)
    if type(roll) ~= "number" then roll = math.random(0, n - 1) end
    return math.floor(roll) % n + 1
end

local function IsMoliang(pUnit)
	return pUnit ~= nil and UNIT_MOLIANG ~= nil and SafeCall(function() return pUnit:GetType() end) == UNIT_MOLIANG
end

local function CityPlot(pCity)
	return Map.GetPlot(pCity:GetX(), pCity:GetY())
end

local function SetProp(obj, key, value)
	if obj:GetProperty(key) ~= value then
		obj:SetProperty(key, value)
	end
end

local function NumericProperty(obj, key)
	local value = obj:GetProperty(key)
	return tonumber(value) or 0
end

-- store a whole number as bits: <prefix>_B0 .. <prefix>_B(n-1), each 0/1
local function SetBits(plot, prefix, value, nbits)
	local maxValue = 2 ^ nbits - 1
	value = math.floor(value or 0)
	if value < 0 then value = 0 end
	if value > maxValue then value = maxValue end
	for b = 0, nbits - 1 do
		SetProp(plot, prefix .. "_B" .. b, math.floor(value / 2 ^ b) % 2)
	end
end

local function FindUnit(playerID, unitID)
	if type(playerID) ~= "number" or type(unitID) ~= "number" then return nil, nil end
	if playerID < 0 or unitID < 0 or playerID % 1 ~= 0 or unitID % 1 ~= 0 then return nil, nil end
	local player = Players[playerID]
	local units = player and SafeCall(function() return player:GetUnits() end)
	if not units then return player, nil end
	return player, SafeCall(function() return units:FindID(unitID) end)
end

local function CurrentEra()
	local e = SafeCall(function() return Game.GetEras():GetCurrentEra() end, 0)
	if e < 0 then return 0 end
	return e
end

local function OwnedPlots(pCity)
	local list = {}
	local ok, plots = pcall(function() return pCity:GetOwnedPlots() end)
	if ok and type(plots) == "table" then
		for _, p in pairs(plots) do
			if type(p) == "number" then p = Map.GetPlotByIndex(p) end
			if p ~= nil then table.insert(list, p) end
		end
		if #list > 0 then return list end
	end
	ok, plots = pcall(function() return Map.GetCityPlots():GetPurchasedPlots(pCity) end)
	if ok and type(plots) == "table" then
		for _, idx in pairs(plots) do
			local p = Map.GetPlotByIndex(idx)
			if p ~= nil then table.insert(list, p) end
		end
	end
	return list
end

local function IsDistrictComplete(pDistrict)
	local done = SafeCall(function() return pDistrict:IsComplete() end, false)
	return done == true or done == 1
end

-- A city's districts as a list. With some mod sets the city's own district collection cannot be
-- walked (和而不同 v2.2: "function expected instead of nil" on CityDistricts:Members()), so fall back
-- to the player's districts on this city's tiles, and last to the district instance on each owned tile.
local function DistrictsOf(pCity)
	local list = {}
	if pcall(function()
		for _, d in pCity:GetDistricts():Members() do table.insert(list, d) end
	end) then return list end
	list = {}
	local cityID = SafeCall(function() return pCity:GetID() end, nil)
	local pPlayer = Players[SafeCall(function() return pCity:GetOwner() end, -1)]
	if pPlayer ~= nil and cityID ~= nil and pcall(function()
		for _, d in pPlayer:GetDistricts():Members() do
			local c = Cities.GetPlotPurchaseCity(Map.GetPlot(d:GetX(), d:GetY()))
			if c ~= nil and c:GetID() == cityID then table.insert(list, d) end
		end
	end) then return list end
	list = {}
	for _, p in ipairs(OwnedPlots(pCity)) do
		if SafeCall(function() return p:GetDistrictType() end, -1) >= 0 then
			local district = SafeCall(function() return CityManager.GetDistrictAt(p) end, nil)
			if district ~= nil then table.insert(list, district) end
		end
	end
	return list
end

local function FloatText(x, y, amount)
	pcall(function()
		Game.AddWorldViewText(0, Locale.Lookup("LOC_HSA_FLOAT_RUSH", amount), x, y, 0)
	end)
end

-- 1. 壤流不息 / 缘缘庄: extra city yields ----------------------------------
local function BaseTileYield(plot, y)
	local v = 0
	local t = TERRAIN_YIELD[plot:GetTerrainType()]
	if t ~= nil then v = v + (t[y] or 0) end
	local f = plot:GetFeatureType()
	if f ~= nil and f >= 0 and FEATURE_YIELD[f] ~= nil then v = v + (FEATURE_YIELD[f][y] or 0) end
	local r = plot:GetResourceType()
	if r ~= nil and r >= 0 and RESOURCE_YIELD[r] ~= nil then v = v + (RESOURCE_YIELD[r][y] or 0) end
	return math.max(0, v)
end

local function IsDistrictPillaged(pDistrict)
	local ok, p = pcall(function() return pDistrict:IsPillaged() end)
	return ok and (p == true or p == 1)
end

local function AddTo(extra, y, v)
	if y ~= nil and extra[y] ~= nil and v ~= nil then extra[y] = extra[y] + v end
end

local NaturalWonderNeighbours = HSAWonderYields.NaturalWonderNeighbours

-- The plot a placed building was given, as a plot index, or nil when unknown.
-- GetBuildingLocation hands back x and y; a single plot index is accepted too.
local function BuildingSiteIndex(city, buildingIndex)
    local ok, a, b = pcall(function() return city:GetBuildings():GetBuildingLocation(buildingIndex) end)
    if not ok or type(a) ~= "number" then return nil end
    if type(b) == "number" then
        if a < 0 or b < 0 then return nil end
        local site = Map.GetPlot(a, b)
        if site == nil then return nil end
        return site:GetIndex()
    end
    if a < 0 then return nil end
    return a
end

local function IsCompletedWonder(plot, wonder, city)
	if wonder == nil or wonder < 0 then return false end
	local complete = SafeCall(function() return plot:IsWonderComplete() end, false)
	if complete == true or complete == 1 or plot:GetProperty("HSA_FINISHED_WONDER") == wonder then return true end
	city = city or SafeCall(function() return Cities.GetPlotPurchaseCity(plot) end, nil)
	return city ~= nil and SafeCall(function() return city:GetBuildings():HasBuilding(wonder) end, false) == true
end

-- the world wonders a city has, by the tile each one stands on (plot index -> wonder index)
local function CityWonderSites(city)
	local sites = {}
	local buildings = city ~= nil and SafeCall(function() return city:GetBuildings() end, nil) or nil
	if buildings == nil then return sites end
	for _, w in ipairs(WONDERS) do
		if SafeCall(function() return buildings:HasBuilding(w) end, false) == true then
			local site = BuildingSiteIndex(city, w)
			if site ~= nil then sites[site] = w end
		end
	end
	return sites
end

-- The world wonder on a tile, finished or under construction, or nil (v0.6.29). With some mod
-- sets the tile's own wonder marker is missing for a finished wonder (和而不同 lists it only
-- among the tile's buildings), so the buildings on the tile and the places of the city's
-- wonders are asked too. sites: CityWonderSites(city), when the caller already has it.
local function WonderOnPlot(plot, city, sites)
	if plot == nil then return nil end
	local marker = SafeCall(function() return plot:GetWonderType() end, -1)
	local row = marker and GameInfo.Buildings[marker]
	if IsWorldWonder(row) then return row.Index end
	local stored = plot:GetProperty("HSA_FINISHED_WONDER")
	if stored ~= nil and IsWorldWonder(GameInfo.Buildings[stored]) then return stored end
		city = city or SafeCall(function() return Cities.GetPlotPurchaseCity(plot) end, nil)
	if city == nil then return nil end
	local listed = SafeCall(function() return city:GetBuildings():GetBuildingsAtLocation(plot:GetIndex()) end, nil)
	if type(listed) == "table" then
		for _, b in pairs(listed) do
			local row = GameInfo.Buildings[b]
			if IsWorldWonder(row) and IsCompletedWonder(plot, row.Index, city) then return row.Index end
		end
	end
	sites = sites or CityWonderSites(city)
	if sites[plot:GetIndex()] ~= nil then return sites[plot:GetIndex()] end
	local construction = SafeCall(function() return city:GetBuildQueue():GetConstructionsAtLocation(plot:GetIndex()) end, nil)
	if type(construction) == "table" then
		for _, b in pairs(construction) do
			local row = GameInfo.Buildings[b]
			if IsWorldWonder(row) then return row.Index end
		end
	end
end

-- 可继承地块加成: what a tile gave the last time it was empty (no district, no wonder),
-- recorded every turn as plot properties HSA_S_<yield> (everything it gave) and
-- HSA_SB_<yield> (its terrain / feature / resource alone). An improved tile records only
-- the latter plus the doubled natural-wonder bonus: the improvement's share of its yields
-- cannot be told apart from other bonuses.
local function RecordEmptyTile(p, city, sites, sources)
	if p:IsNaturalWonder() then return end
	if WonderOnPlot(p, city, sites) ~= nil then return end
	local nwYields, nwTiles = NaturalWonderNeighbours(p)
	local world = HSAWonderYields.TileWonderBonus(p, sources or HSAWonderYields.TileWonderSources(city))
	local affected = nwTiles > 0 or next(world) ~= nil
	local imp = p:GetImprovementType()
	local improved = imp ~= nil and imp >= 0
	for _, y in ipairs(YIELD_LIST) do
		local base = BaseTileYield(p, y[1])
		local total = base + (nwYields[y[1]] or 0)
		if not improved then
			-- 界面端回传的完整产出（HSA_PY_*，见 UI/HSAYieldRelay.lua）：游戏核心的
			-- Plot:GetYield 只有地形 / 地貌 / 资源基础值，奇观给的加成读不到。
			local relayed = p:GetProperty("HSA_PY_" .. y[1])
			local managed = world[y[1]] or 0
			if type(relayed) == "number" then total = math.max(total, relayed - managed) end
			total = math.max(total, SafeCall(function() return p:GetYield(y[1]) end, 0) - managed)
		end
		affected = affected or total > base
		SetProp(p, "HSA_S_" .. y[1], total)
		SetProp(p, "HSA_SB_" .. y[1], base)
	end
	local resource, feature = p:GetResourceType() or -1, p:GetFeatureType()
	SetProp(p, "HSA_S_RESOURCE", resource)
	SetProp(p, "HSA_S_FEATURE", feature)
	SetProp(p, "HSA_S_DYNAMIC_WONDERS", 1)
	local protectFeature = feature ~= nil and feature >= 0 and HSAWonderYields.KeepsWonderFeature(p, city, feature)
	local protectResource = resource >= 0 and (affected or protectFeature) and HasSiAbility(city:GetOwner())
	local amount = protectResource and SafeCall(function() return p:GetResourceCount() end, 1)
	local protectsContents = protectFeature or protectResource
	SetProp(p, "HSA_KF_FEATURE", protectFeature and feature or nil)
	SetProp(p, "HSA_KR_RESOURCE", protectResource and resource or nil)
	SetProp(p, "HSA_KR_AMOUNT", protectResource and math.max(1, tonumber(amount) or 1) or nil)
	SetProp(p, "HSA_KF_PLAYER", protectsContents and city:GetOwner() or nil)
	SetProp(p, "HSA_KF_CITY", protectsContents and city:GetID() or nil)
	SetProp(p, "HSA_KF_BUILD", nil)
	SetProp(p, "HSA_SNAP", 1)
end

local function RecordEmptyTiles(pCity)
	local taken = {}
	for _, pDistrict in ipairs(DistrictsOf(pCity)) do
		local dp = Map.GetPlot(pDistrict:GetX(), pDistrict:GetY())
		if dp ~= nil then taken[dp:GetIndex()] = true end
	end
	local sites = CityWonderSites(pCity)
	local sources = HSAWonderYields.TileWonderSources(pCity)
	for _, p in ipairs(OwnedPlots(pCity)) do
		local d = SafeCall(function() return p:GetDistrictType() end, -1)
		if not taken[p:GetIndex()] and (d == nil or d < 0) then RecordEmptyTile(p, pCity, sites, sources) end
	end
end

-- Apply only to the recorded construction in the same city. Empty-tile snapshots and
-- removal events prevent manually harvested resources from being recreated.
local function RestoreConstructionContents(plot, city, construction, complete, firstEvent)
	if plot == nil or plot:GetOwner() ~= city:GetOwner() or not HasSiAbility(city:GetOwner()) then return end
	local feature = plot:GetProperty("HSA_KF_FEATURE")
	local resource = plot:GetProperty("HSA_KR_RESOURCE")
	if (feature == nil and resource == nil) or plot:GetProperty("HSA_KF_PLAYER") ~= city:GetOwner()
		or plot:GetProperty("HSA_KF_CITY") ~= city:GetID() then return end
	local recordedConstruction = plot:GetProperty("HSA_KF_BUILD")
	if recordedConstruction ~= construction then
		if not firstEvent or recordedConstruction ~= nil then return end
		SetProp(plot, "HSA_KF_BUILD", construction)
	end

	local currentFeature = plot:GetFeatureType()
	if feature ~= nil and (currentFeature == nil or currentFeature < 0)
		and HSAWonderYields.KeepsWonderFeature(plot, city, feature) then
		SafeCall(function() TerrainBuilder.SetFeatureType(plot, feature) end)
		if plot:GetFeatureType() ~= feature then
			SafeCall(function() WorldBuilder.MapManager():SetFeatureType(plot, feature) end)
		end
		if plot:GetFeatureType() ~= feature then
			Log("could not restore construction feature on plot " .. plot:GetIndex())
		end
	end

	if resource ~= nil then
		if (plot:GetResourceType() or -1) < 0 then
			local count = plot:GetProperty("HSA_KR_AMOUNT") or 1
			SafeCall(function() ResourceBuilder.SetResourceType(plot, resource, count) end)
			if plot:GetResourceType() ~= resource then
				SafeCall(function() WorldBuilder.MapManager():SetResourceType(plot, resource, count) end)
			end
			if plot:GetResourceType() ~= resource then
				Log("could not restore construction resource on plot " .. plot:GetIndex())
				return -- keep the associated record for a later construction refresh
			end
		end
		if complete then
			SetProp(plot, "HSA_KR_RESOURCE", nil)
			SetProp(plot, "HSA_KR_AMOUNT", nil)
		end
	end
	if complete then SetProp(plot, "HSA_KF_BUILD", nil) end
end

-- 请界面端回传本地玩家各地块的完整产出（奇观加成只有界面端读得到）。
-- 界面端处理后会调 GameEvents.HSA_PlotYields，见下面的挂载。
local function RequestPlotYields(playerID)
	-- 界面端只服务本地玩家；AI 的回合不发请求
	local localPlayer = SafeCall(function() return Game.GetLocalPlayer() end, playerID)
	if playerID ~= nil and localPlayer ~= playerID then return end
	if type(LuaEvents) ~= "table" then return end
	local fire = LuaEvents.HSA_RequestPlotYields
	if fire ~= nil then pcall(fire) end
end

local function BuildingFireworks(pCity)
	if PROJECT_FW == nil then return false end
	local pQueue = pCity:GetBuildQueue()
	if pQueue == nil then return false end
	local cur = SafeCall(function() return pQueue:CurrentlyBuilding() end, nil)
	if type(cur) == "string" then return cur == "PROJECT_HONGSHAN_FIREWORKS" end
	local h = SafeCall(function() return pQueue:GetCurrentProductionTypeHash() end, 0)
	if h ~= 0 then
		local row = GameInfo.Projects[h]
		return row ~= nil and row.ProjectType == "PROJECT_HONGSHAN_FIREWORKS"
	end
	return false
end

-- The four Manor yields scale with the appeal-derived base housing.
local function YuanyuanYield(plot)
	local appeal = SafeCall(function() return plot:GetAppeal() end, 0)
	return HSAWonderYields.YuanyuanBaseYield(HSAWonderYields.YuanyuanAppealHousing(appeal))
end

-- City luxury income activates with the first operational Manor and is shared by the city.
local function YuanyuanProduction(city)
	local production, hasManor = 0, false
	if DISTRICT_YYZ == nil then return production, hasManor end
	for _, district in ipairs(DistrictsOf(city)) do
		if district:GetType() == DISTRICT_YYZ and IsDistrictComplete(district) and not IsDistrictPillaged(district) then
			hasManor = true
			local plot = Map.GetPlot(district:GetX(), district:GetY())
			if plot then production = production + YuanyuanYield(plot) end
		end
	end
	return production, hasManor
end

local function CityDevelopedLuxuries(player, city, plots)
	local resources = SafeCall(function() return player:GetResources() end)
	local seen, count = {}, 0
	for _, plot in ipairs(plots) do
		local index = plot:GetResourceType()
		local row = index and index >= 0 and GameInfo.Resources[index]
		if row and row.ResourceClassType == "RESOURCECLASS_LUXURY" and not seen[index]
			and plot:GetOwner() == city:GetOwner()
			and plot:GetImprovementType() >= 0 and not plot:IsImprovementPillaged() then
			local extracted = SafeCall(function() return resources:IsResourceExtractableAt(plot) end)
			if extracted == nil then
				local improvement = GameInfo.Improvements[plot:GetImprovementType()]
				if improvement and SafeCall(function() return resources:IsResourceVisible(row.Hash) end, true) then
					for valid in GameInfo.Improvement_ValidResources() do
						if valid.ImprovementType == improvement.ImprovementType and valid.ResourceType == row.ResourceType then
							extracted = true
							break
						end
					end
				end
			end
			if extracted == true or extracted == 1 then
				seen[index] = true
				count = count + 1
			end
		end
	end
	return count
end

local function UpdateCityYields(pPlayer, pCity, readManorLuxuries)
	if not pPlayer or not pCity then return end
	local plot = CityPlot(pCity)
	if plot == nil then return end
	-- Sign Off rewards are stored in half points (施工中) and tenths (已完工). Fractions of a point are
	-- pooled per city and paid as whole points every turn (modinfo 97; before, they were paid in turns).
	local extra, halves, tenths = {}, {}, {}
	for _, y in ipairs(YIELD_LIST) do extra[y[1]] = 0 end

	-- 壤流不息 no longer turns 10% of the city's science into food, gold and production
	-- (modinfo 82): clear what older saves keep for the self-test
	if plot:GetProperty("HSA_CONV_PART") ~= nil then plot:SetProperty("HSA_CONV_PART", nil) end

	local sites = CityWonderSites(pCity)
	local sources = HSAWonderYields.TileWonderSources(pCity)
	local owned = OwnedPlots(pCity)
	for _, p in ipairs(owned) do
		local w = WonderOnPlot(p, pCity, sites)
		-- finished: the tile says so or the city has the wonder (the tile flag alone is not reliable)
		local completedWonder = IsCompletedWonder(p, w, pCity)
		-- 可继承地块加成 of a wonder site, once per tile however many wonder tiles touch it. The
		-- amounts are kept on the tile (HSA_WRET_<yield>) for the wonder tooltip; the city
		-- receives them once the wonder is finished.
		if w ~= nil then
			local construction = "wonder:" .. w
			RestoreConstructionContents(p, pCity, construction, completedWonder, not completedWonder)
			local retained = HSAWonderYields.TileRetained(p, pCity, sources, "WONDER") or {}
			for _, y in ipairs(YIELD_LIST) do
				local kept = retained[y[1]] or 0
				SetProp(p, "HSA_WRET_" .. y[1], kept)
				if completedWonder then AddTo(extra, y[1], kept) end
			end
		end
		if completedWonder then
			if p:GetProperty("HSA_SIGNOFF_WONDER") == w then
				local randomYield = p:GetProperty("HSA_SIGNOFF_BONUS_YIELD")
				if randomYield ~= nil then
					AddTo(extra, randomYield, p:GetProperty("HSA_SIGNOFF_BONUS_AMOUNT") or 0)
				end
				-- Read stored amounts in half points for construction and tenths for finished wonders.
				-- Great Person rolls of older saves no longer pay (v0.6.32-fix16).
				for _, y in ipairs(YIELD_LIST) do
					tenths[y[1]] = (tenths[y[1]] or 0) + NumericProperty(p, "HSA_FINISHED_TY_" .. y[1])
					halves[y[1]] = (halves[y[1]] or 0) + NumericProperty(p, "HSA_SIGNOFF_HY_" .. y[1])
				end
			end
		end
	end

	SetBits(plot, "HSA_GROW", 0, GROW_BITS)

	-- 山河为墨: the natural-wonder appeal bonus was removed (2026-11-29). Write zero so
	-- saves from older versions lose the bits they already carry.
	SetBits(plot, "HSA_NWAPPEAL", 0, NWAPP_BITS)

	-- 烟火生缘: food while it runs
	if BuildingFireworks(pCity) and YIELD_PROD ~= nil then
		local prod = SafeCall(function() return pCity:GetYield(YIELD_PROD) end, 0)
		AddTo(extra, YIELD_FOOD, prod * PROJECT_FOOD_PCT / 100)
	end

	local manorProduction, hasManor = YuanyuanProduction(pCity)
	if YIELD_PROD ~= nil then AddTo(extra, YIELD_PROD, manorProduction) end
	-- The Manor's population bonus comes from its native per-population modifiers.
	-- The engine pays the scripted flat city yield modifiers in whole points only: a fractional Amount counts as 0
	-- (measured in game for modinfo 97). So each yield gets its whole points every turn, and the
	-- fractions of all six (in tenths) are added up, rounded half up and paid as whole points to the
	-- yields with the largest fractions (YIELD_LIST order on ties). The city's total stays within half
	-- a point of the exact amount and is the same every turn. <prefix>_X keeps the exact tenths.
	local whole, rest, order, pool = {}, {}, {}, 0
	for i, y in ipairs(YIELD_LIST) do
		local total = math.floor(extra[y[1]] * 10 + 0.5) + 5 * (halves[y[1]] or 0) + (tenths[y[1]] or 0)
		if total < 0 then total = 0 end
		SetProp(plot, y[2] .. "_X", total)
		whole[i], rest[i], order[i] = math.floor(total / 10), total % 10, i
		pool = pool + total % 10
	end
	table.sort(order, function(a, b) if rest[a] ~= rest[b] then return rest[a] > rest[b] end return a < b end)
	for n = 1, math.floor((pool + 5) / 10) do whole[order[n]] = whole[order[n]] + 1 end
	for i, y in ipairs(YIELD_LIST) do SetBits(plot, y[2], whole[i], Y_BITS) end
	-- Sign Off grants no Great Person points: clear the bits older saves carry
	for _, class in ipairs(SIGNOFF_GP_CLASSES) do
		SetBits(plot, "HSA_SIGNOFF_GP_20_" .. class, 0, SIGNOFF_GP_BITS)
	end
	if readManorLuxuries and hasManor then
		return pCity:GetPopulation() * CityDevelopedLuxuries(pPlayer, pCity, owned)
	end
end

-- 2. 山河为墨 ------------------------------------------------------------
local function FirstWonderDone(pPlayer)
	return pPlayer:GetProperty("HSA_FIRST_WONDER_DONE") == 1
end

-- the era of a building (from its prerequisite tech or civic), or nil
local function ItemEra(row)
	local eraType = row.EraType
	if eraType ~= nil and GameInfo.Eras[eraType] ~= nil then return GameInfo.Eras[eraType].Index end
	if row.PrereqTech ~= nil and GameInfo.Technologies[row.PrereqTech] ~= nil then
		eraType = GameInfo.Technologies[row.PrereqTech].EraType
	elseif row.PrereqCivic ~= nil and GameInfo.Civics[row.PrereqCivic] ~= nil then
		eraType = GameInfo.Civics[row.PrereqCivic].EraType
	end
	if eraType == nil or GameInfo.Eras[eraType] == nil then return nil end
	return GameInfo.Eras[eraType].Index
end

-- Pick a tech (isTech) or civic to grant. The wonder's own era first (v0.6.29; before, the
-- current world era came first), then the current world era, then the era of what is being
-- researched; within an era the thing being researched is preferred, otherwise the cheapest.
-- Last resort: the earliest era that still has one, so the reward is never lost.
local function PickWonderTechOrCivic(pPlayer, isTech, wonderEra)
	local pTree, tbl
	if isTech then
		pTree, tbl = pPlayer:GetTechs(), GameInfo.Technologies
	else
		pTree, tbl = pPlayer:GetCulture(), GameInfo.Civics
	end

	local function finished(index)
		if isTech then return pTree:HasTech(index) end
		return pTree:HasCivic(index)
	end

	local current = -1
	local okCur, cur = pcall(function()
		if isTech then return pTree:GetResearchingTech() end
		return pTree:GetProgressingCivic()
	end)
	if okCur and cur ~= nil then current = cur end

	local function candidates(eraType)
		local list = {}
		if eraType == nil then return list end
		for row in tbl() do
			if row.EraType == eraType and not finished(row.Index) then
				table.insert(list, row)
			end
		end
		return list
	end

	local function choose(list)
		if #list == 0 then return nil end
		for _, row in ipairs(list) do
			if row.Index == current then return row.Index end
		end
		table.sort(list, function(a, b)
			if a.Cost ~= b.Cost then return a.Cost < b.Cost end
			return a.Index < b.Index
		end)
		return list[1].Index
	end

	local pick, tried = nil, {}
	local function tryEra(eraIndex)
		local eraRow = eraIndex ~= nil and GameInfo.Eras[eraIndex] or nil
		if pick ~= nil or eraRow == nil or tried[eraRow.EraType] then return end
		tried[eraRow.EraType] = true
		pick = choose(candidates(eraRow.EraType))
	end
	tryEra(wonderEra)
	tryEra(CurrentEra())
	if current >= 0 then
		local row = tbl[current]
		local eraRow = row ~= nil and GameInfo.Eras[row.EraType] or nil
		if eraRow ~= nil then tryEra(eraRow.Index) end
	end
	for e in GameInfo.Eras() do
		if pick ~= nil then break end
		tryEra(e.Index)
	end
	return pick
end

-- Grant both reward types independently, so exhausting one tree does not block the other.
-- Uses progress completion rather than SetCivic/SetTech to avoid stalling AI civic queues.
local function GrantWonderTechsAndCivics(pPlayer, wonderEra)
	for _, isTech in ipairs({ true, false }) do
		local pick = PickWonderTechOrCivic(pPlayer, isTech, wonderEra)
		if pick ~= nil then
			local pTree = isTech and pPlayer:GetTechs() or pPlayer:GetCulture()
			local okCost, cost = pcall(function()
				if isTech then return pTree:GetResearchCost(pick) end
				return pTree:GetCultureCost(pick)
			end)
			local ok = false
			if okCost and type(cost) == "number" and cost > 0 then
				if isTech then
					ok = pcall(function() pTree:SetResearchProgress(pick, cost) end)
				else
					ok = pcall(function() pTree:SetCulturalProgress(pick, cost) end)
				end
			end
			local okHas, has = pcall(function()
				if isTech then return pTree:HasTech(pick) end
				return pTree:HasCivic(pick)
			end)
			if isTech then
				Log("wonder Tech: " .. GameInfo.Technologies[pick].TechnologyType
					.. " (cost=" .. tostring(cost) .. ", has=" .. tostring(okHas and has or nil) .. ")"
					.. (ok and "" or " (failed)"))
			else
				Log("wonder Civic: " .. GameInfo.Civics[pick].CivicType
					.. " (cost=" .. tostring(cost) .. ", has=" .. tostring(okHas and has or nil) .. ")"
					.. (ok and "" or " (failed)"))
			end
		end
	end
end

-- Civ trait (壤流不息): grant one Eureka and one Inspiration independently.
local GrantWonderBoosts
do
	local TECH_HAS_BOOST = {}
	local CIVIC_HAS_BOOST = {}
	for row in GameInfo.Boosts() do
		if row.TechnologyType ~= nil then
			local t = GameInfo.Technologies[row.TechnologyType]
			if t ~= nil then TECH_HAS_BOOST[t.Index] = true end
		end
		if row.CivicType ~= nil then
			local c = GameInfo.Civics[row.CivicType]
			if c ~= nil then CIVIC_HAS_BOOST[c.Index] = true end
		end
	end

	local function PickBoost(pPlayer, isTech, wonderEra)
		local pTree, tbl, hasBoost
		if isTech then
			pTree, tbl, hasBoost = pPlayer:GetTechs(), GameInfo.Technologies, TECH_HAS_BOOST
		else
			pTree, tbl, hasBoost = pPlayer:GetCulture(), GameInfo.Civics, CIVIC_HAS_BOOST
		end

		local function finished(index)
			if isTech then return pTree:HasTech(index) end
			return pTree:HasCivic(index)
		end

		local current = -1
		local okCur, cur = pcall(function()
			if isTech then return pTree:GetResearchingTech() end
			return pTree:GetProgressingCivic()
		end)
		if okCur and cur ~= nil then current = cur end

		local function candidates(eraType)
			local list = {}
			if eraType == nil then return list end
			for row in tbl() do
				if row.EraType == eraType and hasBoost[row.Index]
					and not finished(row.Index)
					and not pTree:HasBoostBeenTriggered(row.Index) then
					table.insert(list, row)
				end
			end
			return list
		end

		local function choose(list)
			if #list == 0 then return nil end
			for _, row in ipairs(list) do
				if row.Index == current then return row.Index end
			end
			table.sort(list, function(a, b)
				if a.Cost ~= b.Cost then return a.Cost < b.Cost end
				return a.Index < b.Index
			end)
			return list[1].Index
		end

		local pick, tried = nil, {}
		local function tryEra(eraIndex)
			local eraRow = eraIndex ~= nil and GameInfo.Eras[eraIndex] or nil
			if pick ~= nil or eraRow == nil or tried[eraRow.EraType] then return end
			tried[eraRow.EraType] = true
			pick = choose(candidates(eraRow.EraType))
		end
		tryEra(wonderEra)
		tryEra(CurrentEra())
		if current >= 0 then
			local row = tbl[current]
			local eraRow = row ~= nil and GameInfo.Eras[row.EraType] or nil
			if eraRow ~= nil then tryEra(eraRow.Index) end
		end
		for e in GameInfo.Eras() do
			if pick ~= nil then break end
			tryEra(e.Index)
		end
		return pick
	end

	GrantWonderBoosts = function(pPlayer, wonderEra)
		for _, isTech in ipairs({ true, false }) do
			local pick = PickBoost(pPlayer, isTech, wonderEra)
			if pick ~= nil then
				local ok
				if isTech then
					ok = pcall(function() pPlayer:GetTechs():TriggerBoost(pick) end)
					Log("wonder Eureka: " .. GameInfo.Technologies[pick].TechnologyType .. (ok and "" or " (failed)"))
				else
					ok = pcall(function() pPlayer:GetCulture():TriggerBoost(pick) end)
					Log("wonder Inspiration: " .. GameInfo.Civics[pick].CivicType .. (ok and "" or " (failed)"))
				end
			end
		end
	end
end

-- A finished wonder: leader trait grants one Tech and one Civic (wonder era first, may include
-- already-boosted items), then civ trait grants one Eureka and one Inspiration (stacking).
-- Running the leader grant first keeps the civ boost from landing on the just-completed item.
local function OnWonderBuilt(pPlayer, wonderIndex, isCiv, isLeader)
	local key = "HSA_W_" .. wonderIndex
	if pPlayer:GetProperty(key) == 1 then return end
	pPlayer:SetProperty(key, 1)
	local row = GameInfo.Buildings[wonderIndex]
	local era = row ~= nil and ItemEra(row) or nil
	local eraRow = era ~= nil and GameInfo.Eras[era] or nil
	Log("wonder finished: " .. (row ~= nil and row.BuildingType or tostring(wonderIndex))
		.. " (era " .. (eraRow ~= nil and eraRow.EraType or "?") .. ")")
	if isLeader then GrantWonderTechsAndCivics(pPlayer, era) end
	if isCiv then GrantWonderBoosts(pPlayer, era) end
	if not FirstWonderDone(pPlayer) then
		pPlayer:SetProperty("HSA_FIRST_WONDER_DONE", 1)
	end
end

-- Construction provenance comes from GameCore. The city may have been
-- captured before its current owner constructed the wonder.
local function OnWorldWonderConstructed(playerID, cityID, buildingID, plotID, originalConstruction)
	-- the flag may come as a boolean or as 0 / 1; only an explicit "no" is a captured wonder
	if originalConstruction == false or originalConstruction == 0 then return end
	local isCiv, isLeader = IsHongshan(playerID), HasSiAbility(playerID)
	if not isCiv and not isLeader then return end
	local row = GameInfo.Buildings[buildingID]
	if not IsWorldWonder(row) then return end
	local player = Players[playerID]
	if player == nil then return end
	local city = player:GetCities():FindID(cityID)
	if city == nil or city:GetOwner() ~= playerID then return end
	local tile = type(plotID) == "number" and Map.GetPlotByIndex(plotID) or nil
	if tile and tile:GetOwner() == playerID then
		RestoreConstructionContents(tile, city, "wonder:" .. row.Index, true, true)
		tile:SetProperty("HSA_FINISHED_WONDER", row.Index)
	end
	OnWonderBuilt(player, row.Index, isCiv, isLeader)
end

local ownedNaturalWonders = {}

-- Track territorial natural wonders for their unit bonuses.
local function UpdateOwnedNaturalWonders(playerID, pPlayer)
	local owned = {}
	ownedNaturalWonders[playerID] = owned
	for _, pCity in pPlayer:GetCities():Members() do
		for _, p in ipairs(OwnedPlots(pCity)) do
			if p:IsNaturalWonder() then
				local feature = p:GetFeatureType()
				owned[feature] = true
			end
		end
	end
end

-- 3. 墨魉 ----------------------------------------------------------------
local function HasPromo(pUnit, key)
	local idx = PROMO[key]
	if idx == nil then return false end
	local pExp = pUnit and SafeCall(function() return pUnit:GetExperience() end)
	if pExp == nil then return false end
	return SafeCall(function() return pExp:HasPromotion(idx) end, false)
end

local function SetAbility(pUnit, abilityType, on)
	local pAbility = pUnit and SafeCall(function() return pUnit:GetAbility() end)
	if pAbility == nil then return end
	local ok, have = pcall(function() return pAbility:GetAbilityCount(abilityType) end)
	if not ok then return end
	have = have or 0
	if type(have) ~= "number" then return end
	local want = 0
	if on then want = 1 end
	if have ~= want then
		if pcall(function() pAbility:ChangeAbilityCount(abilityType, want - have) end) then return true end
		return nil
	end
	return false
end

-- 山河为墨: natural wonders that give units an ability. Hongshan_Leader_NWCombat.sql copies the
-- numerical part of each such ability as HSA_<ability> and lists the pairs in HSA_NWAbilities
-- (abilities granted next to a natural wonder, found in the database, other mods included).
-- The Matterhorn and the Giant's Causeway are known even without that table.
local naturalWonderAbilities = {}          -- source ability type -> { feature index, ... }
local function AddNaturalWonderAbility(featureType, source)
	local f = RowIndex("Features", featureType)
	if f == nil or source == nil or GameInfo.UnitAbilities == nil or GameInfo.UnitAbilities["HSA_" .. source] == nil then
		return
	end
	local list = naturalWonderAbilities[source]
	if list == nil then list = {}; naturalWonderAbilities[source] = list end
	for _, known in ipairs(list) do if known == f then return end end
	table.insert(list, f)
end
-- the SQL lists the wonders of each copied ability in GlobalParameters HSA_NWABILITY_<ability>
pcall(function()
	for row in GameInfo.UnitAbilities() do
		local t = row.UnitAbilityType
		if type(t) == "string" and string.sub(t, 1, 4) == "HSA_" then
			local source = string.sub(t, 5)
			local p = GameInfo.GlobalParameters["HSA_NWABILITY_" .. source]
			if p ~= nil and type(p.Value) == "string" then
				for f in string.gmatch(p.Value, "[^,]+") do AddNaturalWonderAbility(f, source) end
			end
		end
	end
end)
AddNaturalWonderAbility("FEATURE_MATTERHORN", "ABILITY_ALPINE_TRAINING")
AddNaturalWonderAbility("FEATURE_GIANTS_CAUSEWAY", "ABILITY_SPEAR_OF_FIONN")
do
	local known = {}
	for source, features in pairs(naturalWonderAbilities) do
		for _, f in ipairs(features) do
			local row = GameInfo.Features[f]
			table.insert(known, (row and row.FeatureType or tostring(f)) .. " -> " .. source)
		end
	end
	table.sort(known)
	Log("natural wonder unit abilities doubled: " .. (#known > 0 and table.concat(known, ", ") or "none"))
end

-- A unit that earned the wonder's own ability gets the copy while a natural wonder that gives
-- it is in our territory, and loses the copy when none is.
local function SyncNaturalWonderCombat(playerID, unit)
	local owned = ownedNaturalWonders[playerID]
	if not HasSiAbility(playerID) or owned == nil or unit == nil then return end
	local ability = SafeCall(function() return unit:GetAbility() end, nil)
	if ability == nil then return end
	for source, features in pairs(naturalWonderAbilities) do
		local ownsOne = false
		for _, f in ipairs(features) do
			if owned[f] then ownsOne = true; break end
		end
		local earned = ownsOne and (SafeCall(function() return ability:GetAbilityCount(source) end, 0) or 0) > 0
		if SetAbility(unit, "HSA_" .. source, earned) then
			Log("natural wonder ability copy " .. source .. (earned and " on" or " off") .. " for unit " .. tostring(unit:GetID()))
		end
	end
end

-- "初始可升级一次": give just enough experience for the first promotion
local function GiveStartingPromotion(pUnit)
	local pExp = pUnit:GetExperience()
	if pExp == nil then return end
	local ok, err = pcall(function()
		local need = pExp:GetExperienceForNextLevel() - pExp:GetExperiencePoints()
		if need > 0 then pExp:ChangeExperience(need) end
	end)
	if not ok then
		Log("starting promotion (experience) failed: " .. tostring(err))
		pcall(function() pExp:ChangeStoredPromotions(1) end)
	end
end

-- 墨魉 corps and armies (v0.6.29). The game merges two units into one, and the build charges of
-- the unit taken in were lost with it. Every 墨魉 is cached here (player -> unit ID -> snapshot
-- of its charges and credits). When a 墨魉's formation grows (corps, army) and a cached 墨魉
-- next to it is gone, the gone unit's charges are added to the one that grew. It works
-- whichever of the two the game reports first; anything left is settled at the start of the
-- player's next turn.
local CHARGE_KEYS = { "BASE", "YANMO", "QIBI", "BAIMIAO", "ZIZAI", "DICHEN", "XIAOYAO", "DIANJING",
	"PYRAMIDS", "ERAS", "ERA_CHARGES" }
local PROMO_KEYS = { "YANMO", "QIBI", "BAIMIAO", "ZIZAI", "DICHEN", "XIAOYAO", "DIANJING" }
local moliangCache = {}           -- player -> unit ID -> snapshot
local formationGone = {}          -- player -> { { id = unitID, snap = snapshot, seq = n }, ... }
local reconciling = {}
local goneSeq = 0
local ReconcileFormations         -- defined after SyncMoliang

local MilitaryFormation = HSAMoliangMaintenance.MilitaryFormation

local function IsGoneUnit(unit)
	return unit == nil or not IsMoliang(unit) or SafeCall(function() return unit:IsDelayedDeath() end, false) == true
end

local function UnitPlot(x, y)
	if type(x) ~= "number" or type(y) ~= "number" or x < 0 or y < 0 then return nil end
	local plot = SafeCall(function() return Map.GetPlot(x, y) end)
	if plot and plot:GetX() == x and plot:GetY() == y then return plot end
end

local function Snapshot(unit, formation, previous)
	local x, y = unit:GetX(), unit:GetY()
	-- The engine can invalidate a unit's coordinates before reporting its death.
	if not UnitPlot(x, y) and previous then x, y = previous.x, previous.y end
	local credits, promos = {}, {}
	for _, key in ipairs(CHARGE_KEYS) do credits[key] = unit:GetProperty("HSA_G_" .. key) end
	for _, key in ipairs(PROMO_KEYS) do promos[key] = HasPromo(unit, key) end
	return {
		charges = unit:GetProperty("HSA_CHARGES") or 0, credits = credits, promos = promos,
		free = unit:GetProperty("HSA_FREE") == 1, freeTurn = unit:GetProperty("HSA_FREE_TURN"), formation = formation,
		x = x, y = y, maxDamage = SafeCall(function() return unit:GetMaxDamage() end),
		signedOff = unit:GetProperty("HSA_SIGNOFF_USED") == 1,
		practiceXP = NumericProperty(unit, "HSA_PRACTICE_XP"),
		practiceRank = NumericProperty(unit, "HSA_PRACTICE_RANK"),
		respawnSpent = unit:GetProperty("HSA_DIANJING_RESPAWN_SPENT") == 1,
		attacksUsed = HSAMoliangAir.AttacksUsed(unit, Game.GetCurrentGameTurn()),
		attackTurn = Game.GetCurrentGameTurn(),
	}
end

-- Remember a 墨魉's charges. settled: take its formation as it is (load, turn start). Otherwise
-- a formation that grew keeps the old value until the unit it took in is found.
local function CacheMoliang(unit, settled)
	if IsGoneUnit(unit) then return end
	local playerID = unit:GetOwner()
	local cache = moliangCache[playerID]
	if cache == nil then cache = {}; moliangCache[playerID] = cache end
	local old = cache[unit:GetID()]
	local formation = MilitaryFormation(unit)
	if not settled then
		if old == nil then
			-- a new unit that is already a corps / army may be the merge itself
			if formation > 0 then formation = -1 end
		elseif old.formation < formation then
			formation = old.formation
		end
	end
	cache[unit:GetID()] = Snapshot(unit, formation, old)
end

-- the unit is a corps / army not yet matched with the unit(s) it took in
local function FormationUnsettled(unit)
	local cache = moliangCache[unit:GetOwner()]
	local snap = cache and cache[unit:GetID()]
	return snap ~= nil and snap.formation < MilitaryFormation(unit)
end

-- The production cost of the player's next 墨魉, or nil. The engine stores every
-- player's unit prices in the save and only works a price out again when a copy is trained or bought, so
-- a save made under other numbers keeps asking the old price. This call works it out from the
-- current numbers and the copies trained or bought so far (fix98, see OnLoadScreenClose).
local function MoliangCost(pPlayer)
	if UNIT_MOLIANG == nil then return nil end
	return SafeCall(function() return pPlayer:GetUnits():RecomputeCost(UNIT_MOLIANG) end, nil)
end

local function MoliangIDs(pPlayer)
	local ids = {}
	for _, pUnit in pPlayer:GetUnits():Members() do
		if IsMoliang(pUnit) then ids[pUnit:GetID()] = true end
	end
	return ids
end

-- Make a free 墨魉 (the starting one, the natural wonder gift, 写意) at (x, y) or, if that fails,
-- on a free tile next to it. It carries HSA_FREE: its maintenance is paid back every turn
-- (RefundFreeMaintenance). The game's cost for the next 墨魉 counts only 墨魉 the player trained
-- or bought; the log shows it before and after. Returns the new unit, or nil.
local function PlotHasUnit(x, y)
	local plot = Map.GetPlot(x, y)
	if plot == nil then return true end
	local ok, units = pcall(function() return Map.GetUnitsAt(plot) end)
	if ok and units ~= nil then
		for u in units:Units() do
			if u ~= nil and SafeCall(function() return u:IsDelayedDeath() end, false) ~= true then return true end
		end
	end
	local list = SafeCall(function() return Units.GetUnitsInPlot(plot) end, nil)
	if type(list) == "table" then
		for _, u in ipairs(list) do
			if u ~= nil and SafeCall(function() return u:IsDelayedDeath() end, false) ~= true then return true end
		end
	end
	return false
end

local function CreateMoliang(pPlayer, x, y, reason, preferExact)
	if UNIT_MOLIANG == nil then return nil end
	local playerID = pPlayer:GetID()
	local before = MoliangIDs(pPlayer)
	local costBefore = MoliangCost(pPlayer)
	local plot = UnitPlot(x, y)
	if plot == nil then return nil end
	local canExact = preferExact and not plot:IsWater() and not plot:IsMountain()
		and not plot:IsNaturalWonder() and not PlotHasUnit(x, y)
	local function InitExact() UnitManager.InitUnit(playerID, "UNIT_HONGSHAN_MOLIANG", x, y) end
	local function InitNearby() UnitManager.InitUnitValidAdjacentHex(playerID, "UNIT_HONGSHAN_MOLIANG", x, y, 1) end
	local function CreateExact() pPlayer:GetUnits():Create(UNIT_MOLIANG, x, y) end
	local tries = { InitNearby, InitExact, CreateExact }
	if preferExact then
		-- A melee attacker can occupy the tile where a defending 墨魉 died.
		tries = canExact and { InitExact, CreateExact, InitNearby } or { InitNearby }
	end
	for _, fn in ipairs(tries) do
		pcall(fn)
		for _, pUnit in pPlayer:GetUnits():Members() do
			if IsMoliang(pUnit) and not before[pUnit:GetID()] then
				pUnit:SetProperty("HSA_FREE", 1)
				pUnit:SetProperty("HSA_FREE_TURN", Game.GetCurrentGameTurn())
				CacheMoliang(pUnit)
				Log("free Moliang " .. pUnit:GetID() .. " (" .. tostring(reason) .. "), no maintenance; next Moliang cost "
					.. tostring(costBefore) .. " -> " .. tostring(MoliangCost(pPlayer)))
				return pUnit
			end
		end
	end
	return nil
end

-- 写意 (promotion key BAIMIAO): a new 墨魉 in the capital's city centre
local function SpawnInCapital(pPlayer)
	local pCap = SafeCall(function() return pPlayer:GetCities():GetCapitalCity() end, nil)
	if pCap == nil then
		Log("写意: no capital, no new Moliang")
		return
	end
	local unit = CreateMoliang(pPlayer, pCap:GetX(), pCap:GetY(), "写意")
	Log("写意: new Moliang in the capital" .. (unit ~= nil and "" or " (failed)"))
end

local discoveryTiles
local checkingDiscovery = {}
local function CheckDiscoveryGift(playerID)
    if not HasSiAbility(playerID) or checkingDiscovery[playerID] then return end
    local player = Players[playerID]
    local visibility = PlayersVisibility and PlayersVisibility[playerID]
    if not player or not visibility then return end
    local capital = SafeCall(function() return player:GetCities():GetCapitalCity() end)
    if not capital then return end

    if not discoveryTiles then
        discoveryTiles = {}
        for index = 0, Map.GetPlotCount() - 1 do
            local plot = Map.GetPlotByIndex(index)
            if plot and plot:IsNaturalWonder() then discoveryTiles[#discoveryTiles + 1] = plot end
        end
    end
    local total = player:GetProperty("HSA_DISCOVERY_MOLIANG") or 0
    local legacyGift = total == 1 and player:GetProperty("HSA_DISCOVERY_PER_WONDER") ~= 1
    checkingDiscovery[playerID] = true
    for _, plot in ipairs(discoveryTiles) do
        local feature = GameInfo.Features[plot:GetFeatureType()]
        if feature and visibility:IsRevealed(plot:GetX(), plot:GetY()) then
            -- Every tile belonging to a multi-tile wonder shares its feature type.
            local key = "HSA_DISCOVERY_GIFT_" .. feature.FeatureType
            if player:GetProperty(key) ~= 1 then
                if legacyGift then
                    -- Old saves record a single gift but do not identify its wonder.
                    legacyGift = false
                    player:SetProperty(key, 1)
                    player:SetProperty("HSA_DISCOVERY_PER_WONDER", 1)
                else
                    local unit = CreateMoliang(player, capital:GetX(), capital:GetY(), "natural wonder discovered " .. feature.FeatureType)
                    if unit then
                        total = total + 1
                        player:SetProperty(key, 1)
                        player:SetProperty("HSA_DISCOVERY_MOLIANG", total)
                        player:SetProperty("HSA_DISCOVERY_PER_WONDER", 1)
                    end
                end
            end
        end
    end
    checkingDiscovery[playerID] = nil
end

-- the Pyramids' extra Builder charges, for every 墨魉 (0 without the Pyramids in our territory)
local function PyramidsBonus(pPlayer)
	if PYRAMIDS == nil or pPlayer == nil then return 0 end
	for _, pCity in pPlayer:GetCities():Members() do
		if SafeCall(function() return pCity:GetBuildings():HasBuilding(PYRAMIDS) end, false) == true then
			return PYRAMID_CHARGES
		end
	end
	return 0
end

-- charges: BASE_CHARGES of its own and each promotion's PROMO_CHARGES once (the credits
-- HSA_G_<key> hold what was given), the Pyramids bonus (once they are there), and for
-- 点睛 CHARGES_PER_ERA per era passed since the Ancient era (eras already passed at once);
-- 写意 also makes a new 墨魉 in the capital
local function RecordMoliangAttack(unit, native)
	local turn = Game.GetCurrentGameTurn()
	local used = HSAMoliangAir.AttacksUsed(unit, turn) + 1
	-- Native attacks can be refilled independently of our scripted air strikes.
	-- Only remember attacks actually spent with 点睛, never inherited formation costs.
	local spent = used > 1 and NumericProperty(unit, "HSA_NATIVE_SPENT") or 0
	if native and HasPromo(unit, "DIANJING") then
		spent = spent + 1
		if unit:GetProperty("HSA_NATIVE_TOPUP_TURN") == turn then unit:SetProperty("HSA_NATIVE_TOPUP_TURN", nil) end
	end
	unit:SetProperty("HSA_NATIVE_SPENT", spent)
	unit:SetProperty("HSA_ATTACK_TURN", turn)
	unit:SetProperty("HSA_ATTACKS_USED", used)
	if used >= HSAMoliangAir.AttackLimit and GameInfo.UnitAbilities["ABILITY_HSA_MOLIANG_ATTACK_LIMIT"] then
		SetAbility(unit, "ABILITY_HSA_MOLIANG_ATTACK_LIMIT", true)
	end
end

-- A pre-94 save may contain a live 逍遥 modifier, or just its cached point
-- of range. Index the actual recipients, including player-wide and aura effects.
-- Do this once per load, never for every unit in the turn loop.
local function ReadRangeSources()
	local sources = {}
	if not GameEffects or not GameEffects.GetModifiers or not GameEffects.GetModifierActive then return sources end
	sources.canIdentify = GameEffects.GetObjectString ~= nil
	local function record(handle, retired, amount)
		if handle == nil then return end
		local description = GameEffects.GetObjectString and GameEffects.GetObjectString(handle) or ""
		local id = tonumber(description:match("Unit[:%s%(]+(%d+)"))
		local player = tonumber(description:match("Owner:%s*(%d+)"))
		if id and not player then player = GameEffects.GetObjectsPlayerId(handle) end
		local entries, key
		if id and player then
			sources[player] = sources[player] or {}
			entries, key = sources[player], id
		else
			sources.unmatched = sources.unmatched or {}
			entries, key = sources.unmatched, handle
		end
		local entry = entries[key] or { extra = 0 }
		entries[key] = entry
		if retired then
			entry.retired = amount == 1 or entry.retired
		elseif amount then
			entry.extra = entry.extra + amount
		else
			entry.unknown = true
		end
	end
	for _, instance in ipairs(GameEffects.GetModifiers() or {}) do
		local def = GameEffects.GetModifierDefinition(instance)
		local id = def and def.Id
		local retired = id == "HSA_PROMO_XIAOYAO_RANGE"
		local row = id and GameInfo.Modifiers and GameInfo.Modifiers[id]
		local kind = row and row.ModifierType or (def and def.Type)
		local dynamic = kind and GameInfo.DynamicModifiers and GameInfo.DynamicModifiers[kind]
		local external = type(id) == "string" and id:sub(1, 4) ~= "HSA_" and dynamic
			and dynamic.EffectType == "EFFECT_ADJUST_UNIT_ATTACK_RANGE"
		if (retired or external) and GameEffects.GetModifierActive(instance) then
			local amount = tonumber(def.Arguments and def.Arguments.Amount)
			if amount == nil and GameEffects.GetModifierArgumentString then
				amount = tonumber(SafeCall(function() return GameEffects.GetModifierArgumentString(instance, "Amount") end))
			end
			local subjects = GameEffects.GetModifierSubjects and GameEffects.GetModifierSubjects(instance)
			if subjects and next(subjects) then
				for _, handle in pairs(subjects) do record(handle, retired, amount) end
			elseif retired or (dynamic.CollectionType == "COLLECTION_OWNER" and not (row and row.SubjectRequirementSetId)) then
				record(GameEffects.GetModifierOwner(instance), retired, amount)
			end
		end
	end
	return sources
end

local function SavedRangeSources()
	local ok, sources = pcall(ReadRangeSources)
	if ok then return sources end
	Log("range source lookup unavailable: " .. tostring(sources))
	return {}
end

-- Older contexts can expose only opaque handles. Match the newly enabled
-- correction to its owner, as in 104, without relying on translated names.
local function RangeByHandle(unit, unmatched, decrease, lowered)
	if lowered then SetAbility(unit, decrease, false) end
	local function active(inst)
		local def = GameEffects.GetModifierDefinition(inst)
		return def and def.Id == "HSA_MOLIANG_LEGACY_XIAOYAO_RANGE" and GameEffects.GetModifierActive(inst)
	end
	local previous = {}
	for _, inst in ipairs(GameEffects.GetModifiers() or {}) do
		if active(inst) then previous[inst] = true end
	end
	if not SetAbility(unit, decrease, true) then return end
	for _, inst in ipairs(GameEffects.GetModifiers() or {}) do
		if not previous[inst] and active(inst) then return unmatched[GameEffects.GetModifierOwner(inst)] end
	end
end

local function SyncMoliangRange(unit, sources)
	local increase = "ABILITY_HSA_MOLIANG_LEGACY_RANGE"
	local decrease = "ABILITY_HSA_MOLIANG_LEGACY_XIAOYAO_RANGE"
	if not GameInfo.UnitAbilities[increase] then return end
	local ability = unit:GetAbility()
	if not ability then return end
	local function has(name)
		return GameInfo.UnitAbilities[name] and (ability:GetAbilityCount(name) or 0) > 0
	end
	local before = SafeCall(function() return unit:GetRange() end)
	if type(before) ~= "number" or before <= 0 then return end
	local expected = GameInfo.Units[UNIT_MOLIANG].Range
		+ (has("ABILITY_HSA_DIANJING_RANGE") and 1 or 0) + (has("ABILITY_HSA_BAIMIAO_RANGE") and 1 or 0)
	local raised = has(increase)
	local player = sources[unit:GetOwner()]
	local entry = player and player[unit:GetID()]
	local lowered = has(decrease)
	if not entry and sources.unmatched and GameInfo.UnitAbilities[decrease] then
		entry = RangeByHandle(unit, sources.unmatched, decrease, lowered)
	end
	entry = entry or {}
	local extra = entry.extra or 0
	-- Remove both prior adjustments from the calculation, not from the unit.
	-- Repeated loads must not stack them or mistake a stale base-1 fix for 逍遥.
	local raw = before - (raised and 1 or 0) + (lowered and 1 or 0)
	local legacy = HasPromo(unit, "XIAOYAO") or HasPromo(unit, "DIANJING") or lowered
	local cancel = entry.retired or (sources.canIdentify and legacy and not entry.unknown and raw > expected + extra)
	local restore = raw - (cancel and 1 or 0) < expected + (entry.unknown and 0 or extra)
	if GameInfo.UnitAbilities[decrease] then SetAbility(unit, decrease, cancel) end
	SetAbility(unit, increase, restore)
	return "range check unit=" .. unit:GetID() .. " formation=" .. MilitaryFormation(unit)
		.. " before=" .. before .. " expectedBeforePromotions=" .. expected .. " external=" .. extra
		.. " retired=" .. tostring(entry.retired == true) .. " baseFix=" .. tostring(restore)
		.. " minusOne=" .. tostring(cancel == true)
end

local function SyncMoliang(pUnit, sources)
	if IsGoneUnit(pUnit) then return end
	-- A new promotion can take effect after its event. Compare the range and
	-- ability counts as they stood together before changing either promotion.
	local audit = sources and SyncMoliangRange(pUnit, sources)
	for name, enabled in pairs({
		ABILITY_HSA_DIANJING_RANGE = HasPromo(pUnit, "DIANJING"),
		ABILITY_HSA_BAIMIAO_RANGE = HasPromo(pUnit, "BAIMIAO"),
		ABILITY_HSA_XIAOYAO_IGNORE_ZOC = HasPromo(pUnit, "XIAOYAO"),
		ABILITY_HSA_XIAOYAO_MELEE = HasPromo(pUnit, "XIAOYAO"),
		ABILITY_HSA_MOLIANG_ATTACK_LIMIT = HSAMoliangAir.AttacksUsed(pUnit, Game.GetCurrentGameTurn()) >= HSAMoliangAir.AttackLimit,
		ABILITY_HSA_MOLIANG_PROMOTE_FREE = false,
		ABILITY_HSA_DIANJING_AFTER_ATTACK_ZOC = false,
		ABILITY_HSA_MOLIANG_LEGACY_DIANJING_ATTACKS = false,
	}) do
		if GameInfo.UnitAbilities[name] then SetAbility(pUnit, name, enabled) end
	end
	if audit then Log(audit .. " after=" .. tostring(SafeCall(function() return pUnit:GetRange() end))) end
	-- Units promoted after modinfo 83 are marked before taking 涤尘 / 点睛 so pre-82
	-- saves still get the retired -1 move adjustment and the legacy attack correction.
	if not HasPromo(pUnit, "DICHEN") then
		if pUnit:GetProperty("HSA_NEW_DICHEN") ~= 1 then pUnit:SetProperty("HSA_NEW_DICHEN", 1) end
	elseif pUnit:GetProperty("HSA_NEW_DICHEN") ~= 1 and pUnit:GetProperty("HSA_LEGACY_DICHEN_CHECKED") ~= 1 then
		local legacyMove = "ABILITY_HSA_MOLIANG_LEGACY_DICHEN_MOVE"
		local maxMoves = SafeCall(function() return pUnit:GetMaxMoves() end)
		-- modinfo 86: on water the unit moves at the embarked rate, so it is judged back on land
		local onWater = SafeCall(function() return Map.GetPlot(pUnit:GetX(), pUnit:GetY()):IsWater() end, false)
		if GameInfo.UnitAbilities[legacyMove] and type(maxMoves) == "number" and not onWater then
			local ability = pUnit:GetAbility()
			local count = ability and SafeCall(function() return ability:GetAbilityCount(legacyMove) end, 0) or 0
			local dustMoves = 0
			if ability then
				for _, b in ipairs({ 1, 2, 4, 8, 16, 32, 64, 128 }) do
					if SafeCall(function() return ability:GetAbilityCount("ABILITY_HSA_DUST_MOVE_" .. b) end, 0) > 0 then
						dustMoves = dustMoves + b
					end
				end
				-- modinfo 86: a Great General within 2 tiles lends +1 through the stock ability
				-- (Hongshan_Unit_GeneralAura.sql). Left out, a unit promoted under modinfo 82/83 standing
				-- next to one looked like a legacy unit and lost a move for good.
				if SafeCall(function() return ability:GetAbilityCount("ABILITY_GREAT_GENERAL_MOVEMENT") end, 0) > 0 then
					dustMoves = dustMoves + 1
				end
			end
			local expected = (GameInfo.Units[UNIT_MOLIANG].BaseMoves or 3)
				+ (HasPromo(pUnit, "QIBI") and 1 or 0)
				+ (HasPromo(pUnit, "XIAOYAO") and 2 or 0)
				+ dustMoves
			if count == 0 and maxMoves > expected then
				if SetAbility(pUnit, legacyMove, true) then
					pUnit:SetProperty("HSA_LEGACY_DICHEN_CHECKED", 1)
					Log("Moliang " .. pUnit:GetID() .. " legacy Dichen +1 move cleared (" .. maxMoves .. " -> " .. (maxMoves - 1) .. ")")
				end
			else
				pUnit:SetProperty("HSA_LEGACY_DICHEN_CHECKED", 1)
			end
		end
	end
	if GameInfo.UnitAbilities["ABILITY_HONGSHAN_MOLIANG_EXPERIENCE"] then
		SetAbility(pUnit, "ABILITY_HONGSHAN_MOLIANG_EXPERIENCE", true)
	end
	-- modinfo 88: crossing a river costs no extra movement (Hongshan_Unit.sql), for saved units too
	if GameInfo.UnitAbilities["ABILITY_HSA_MOLIANG_RIVERS"] then
		SetAbility(pUnit, "ABILITY_HSA_MOLIANG_RIVERS", true)
	end
	local pPlayer = Players[pUnit:GetOwner()]
	local cache = moliangCache[pUnit:GetOwner()]
	if cache == nil or cache[pUnit:GetID()] == nil then CacheMoliang(pUnit) end
	-- a corps / army not yet matched with the unit it took in gets nothing now: the
	-- promotions it has may already be paid for in that unit's charges
	if FormationUnsettled(pUnit) then
		ReconcileFormations(pUnit:GetOwner())
		if FormationUnsettled(pUnit) then
			CacheMoliang(pUnit)
			return
		end
	end
	if pUnit:GetProperty("HSA_INIT") ~= 1 then
		pUnit:SetProperty("HSA_INIT", 1)
		GiveStartingPromotion(pUnit)
	end
	local charges = pUnit:GetProperty("HSA_CHARGES") or 0
	local gained = 0
	local spawn = false
	-- the unit's own charge
	local base = pUnit:GetProperty("HSA_G_BASE") or 0
	if base < BASE_CHARGES then
		gained = gained + (BASE_CHARGES - base)
		pUnit:SetProperty("HSA_G_BASE", BASE_CHARGES)
	end
	-- each promotion once. The credit holds the charges already given, so units from
	-- v0.5.7 or earlier (credit 1 for 研墨 / 写意 / 点睛) receive only the difference.
	for _, key in ipairs({ "YANMO", "QIBI", "BAIMIAO", "ZIZAI", "DICHEN", "XIAOYAO", "DIANJING" }) do
		if HasPromo(pUnit, key) then
			local flag = "HSA_G_" .. key
			local had = pUnit:GetProperty(flag) or 0
			local want = PROMO_CHARGES[key]
			if want > had then
				gained = gained + (want - had)
				pUnit:SetProperty(flag, want)
				if key == "BAIMIAO" and had == 0 then spawn = true end
			end
		end
	end
	-- the Pyramids bonus: every 墨魉, like its own charge (v0.6.32-fix38; before, only with
	-- 研墨). The credit is the same property, so a unit already paid is not paid again.
	do
		local bonus = PyramidsBonus(pPlayer)
		local had = pUnit:GetProperty("HSA_G_PYRAMIDS") or 0
		if bonus > had then
			gained = gained + (bonus - had)
			pUnit:SetProperty("HSA_G_PYRAMIDS", bonus)
		end
	end
	local eraIndex = CurrentEra()
	local era = eraIndex + 1
	local growthLevel = math.min(eraIndex, MAX_GROWTH_LEVEL)
	if HasPromo(pUnit, "DIANJING") then
		-- charges given for eras so far; v0.5.7 and earlier gave 1 per era (HSA_G_ERAS)
		local had = pUnit:GetProperty("HSA_G_ERA_CHARGES")
		if had == nil then had = pUnit:GetProperty("HSA_G_ERAS") or 0 end
		local want = era * CHARGES_PER_ERA
		if want > had then
			gained = gained + (want - had)
			pUnit:SetProperty("HSA_G_ERA_CHARGES", want)
		end
		if era > (pUnit:GetProperty("HSA_G_ERAS") or 0) then pUnit:SetProperty("HSA_G_ERAS", era) end
	end
	if gained > 0 then
		pUnit:SetProperty("HSA_CHARGES", charges + gained)
		Log("Moliang " .. pUnit:GetID() .. ": +" .. gained .. " build charge(s), now " .. (charges + gained))
	end
	for k = 1, MAX_GROWTH_LEVEL do
		SetAbility(pUnit, "ABILITY_HONGSHAN_MOLIANG_GROWTH_" .. k, k == growthLevel)
	end
	for k = 1, RETIRED_ERA_LEVELS do
		SetAbility(pUnit, "ABILITY_HONGSHAN_MOLIANG_ERA_" .. k, false)
	end
	-- Every 墨魉 can hurry wonders. The ability supplies the unit tooltip.
	SetAbility(pUnit, "ABILITY_HONGSHAN_MOLIANG_WONDER", true)
	SetAbility(pUnit, "ABILITY_HSA_ZIZAI", HasPromo(pUnit,"ZIZAI"))
	SetAbility(pUnit, "ABILITY_HSA_QIBI", false)
	-- modinfo 83: the mountain ability of modinfo 82 is switched off again. The engine keeps
	-- Mountains impassable for land units whatever their valid terrain, so a wonder on a Mountain
	-- is served from an adjacent tile instead (WonderSitePlot). 写意 sees through every tile.
	SetAbility(pUnit, "ABILITY_HSA_MOLIANG_MOUNTAIN", false)
	SetAbility(pUnit, "ABILITY_HSA_BAIMIAO_VIEW", HasPromo(pUnit,"BAIMIAO"))
	CacheMoliang(pUnit)
	if spawn and pPlayer ~= nil then SpawnInCapital(pPlayer) end
end

-- the starting Warrior(s) become 墨魉, once, on the first turn of the game
local function SwapStartingWarriors(pPlayer)
	if pPlayer:GetProperty("HSA_START_SWAP") == 1 then return end
	pPlayer:SetProperty("HSA_START_SWAP", 1)
	if UNIT_WARRIOR == nil or UNIT_MOLIANG == nil then return end
	local startTurn = SafeCall(function() return GameConfiguration.GetStartTurn() end, 1)
	if Game.GetCurrentGameTurn() > startTurn then return end      -- not a new game
	local warriors = {}
	for _, pUnit in pPlayer:GetUnits():Members() do
		if pUnit:GetType() == UNIT_WARRIOR then table.insert(warriors, pUnit) end
	end
	local playerID = pPlayer:GetID()
	for _, pUnit in ipairs(warriors) do
		local x, y = pUnit:GetX(), pUnit:GetY()
		local killed = pcall(function() UnitManager.Kill(pUnit, false) end)
		if not killed then killed = pcall(function() pPlayer:GetUnits():Destroy(pUnit) end) end
		if killed then
			if CreateMoliang(pPlayer, x, y, "starting unit") then
				Log("starting Warrior replaced by a Moliang at " .. x .. "," .. y)
			else
				pcall(function() UnitManager.InitUnit(playerID, "UNIT_WARRIOR", x, y) end)
				Log("could not make a Moliang; the Warrior was put back")
			end
		else
			Log("could not remove the starting Warrior")
		end
	end
end

-- From here to section 4 the code runs in one do-block (not indented), so its other locals give
-- their registers back at the end of it (see the header). These are the names used after it.
local RefundFreeMaintenance, ReservedFirstWonder, ReleaseFirstWonder, ApplyWonderDiscount
local OnWonderOrderChanged, OnRushRequest, OnSignoffRequest, ApplySignoffProduction
local AIRush, AISignoffToFinish, AISignoffIdle
do
local function PlotDistance(x1, y1, x2, y2)
	return SafeCall(function() return Map.GetPlotDistance(x1, y1, x2, y2) end, 99)
end

-- The gone 墨魉 a grown one took in: the most recent one within 2 tiles of where the grown unit
-- is or was cached. If none is that close and only one is gone, that one (not for a unit that
-- came into being as a corps / army: it needs one close by).
local function PickDonor(gone, unit, snap)
	local best, bestIndex, distance
	for i, g in ipairs(gone) do
		local d = math.min(PlotDistance(g.snap.x, g.snap.y, unit:GetX(), unit:GetY()),
			PlotDistance(g.snap.x, g.snap.y, snap.x, snap.y))
		if d <= 2 and (best == nil or d < distance or (d == distance and g.seq > best.seq)) then
			best, bestIndex, distance = g, i, d
		end
	end
	
	return best, bestIndex
end

-- the credits that come with a promotion taken over from the other unit
local CREDIT_GROUP = { DIANJING = { "DIANJING", "ERAS", "ERA_CHARGES" } }

local function MergeInto(unit, donor, firstDonor)
	local before = unit:GetProperty("HSA_CHARGES") or 0
	unit:SetProperty("HSA_CHARGES", before + (donor.charges or 0))
	if donor.respawnSpent then unit:SetProperty("HSA_DIANJING_RESPAWN_SPENT", 1) end
	local turn = Game.GetCurrentGameTurn()
	unit:SetProperty("HSA_NATIVE_SPENT", 0)
	if donor.attackTurn == turn and donor.attacksUsed > HSAMoliangAir.AttacksUsed(unit, turn) then
		unit:SetProperty("HSA_ATTACK_TURN", turn)
		unit:SetProperty("HSA_ATTACKS_USED", donor.attacksUsed)
	end
	if (donor.practiceXP or 0) > 0 then
		unit:SetProperty("HSA_PRACTICE_XP", NumericProperty(unit, "HSA_PRACTICE_XP") + donor.practiceXP)
	end
	if (donor.practiceRank or 0) > NumericProperty(unit, "HSA_PRACTICE_RANK") then
		unit:SetProperty("HSA_PRACTICE_RANK", donor.practiceRank)
	end
	-- A promotion the unit has but was never credited for came with the other unit, whose
	-- charges already include it: take over that credit so it is not paid twice.
	for _, key in ipairs(PROMO_KEYS) do
		if donor.promos[key] and HasPromo(unit, key) and (unit:GetProperty("HSA_G_" .. key) or 0) == 0 then
			for _, credit in ipairs(CREDIT_GROUP[key] or { key }) do
				local v = donor.credits[credit]
				if v ~= nil and v > (unit:GetProperty("HSA_G_" .. credit) or 0) then
					unit:SetProperty("HSA_G_" .. credit, v)
				end
			end
		end
	end
	-- a unit the game made for the merge starts with what the merged units had: their own
	-- charge and the Pyramids bonus are already in the charges added above
	if unit:GetProperty("HSA_INIT") ~= 1 then
		unit:SetProperty("HSA_INIT", 1)
		unit:SetProperty("HSA_G_BASE", BASE_CHARGES)
		local pyramids = donor.credits and donor.credits.PYRAMIDS
		if pyramids ~= nil and pyramids > (unit:GetProperty("HSA_G_PYRAMIDS") or 0) then
			unit:SetProperty("HSA_G_PYRAMIDS", pyramids)
		end
	end
	-- free of maintenance only when both units were
	if firstDonor then
		unit:SetProperty("HSA_FREE", donor.free and 1 or 0)
		if donor.freeTurn ~= nil then unit:SetProperty("HSA_FREE_TURN", donor.freeTurn) end
	elseif unit:GetProperty("HSA_FREE") == 1 and not donor.free then
		unit:SetProperty("HSA_FREE", 0)
	end
	Log("Moliang " .. unit:GetID() .. " took in a Moliang with " .. (donor.charges or 0) .. " charge(s): "
		.. before .. " -> " .. (unit:GetProperty("HSA_CHARGES") or 0))
end

-- Match the 墨魉 that grew with the cached ones that are gone. settleAll (turn start): growth
-- still unmatched is accepted as it is, and the list of gone units is cleared.
ReconcileFormations = function(playerID, settleAll)
	local cache = moliangCache[playerID]
	local pPlayer = Players[playerID]
	if cache == nil or pPlayer == nil or reconciling[playerID] then return end
	reconciling[playerID] = true
	local merged = {}
	local ok, err = pcall(function()
		local units = pPlayer:GetUnits()
		if not units then return end
		local gone = formationGone[playerID] or {}
		formationGone[playerID] = gone
		for _, unit in units:Members() do
			if IsMoliang(unit) and cache[unit:GetID()] == nil then CacheMoliang(unit) end
		end
		for id, snap in pairs(cache) do
			if IsGoneUnit(units:FindID(id)) then
				cache[id] = nil
				goneSeq = goneSeq + 1
				table.insert(gone, { id = id, snap = snap, seq = goneSeq })
			end
		end
		for id, snap in pairs(cache) do
			local unit = units:FindID(id)
			if unit ~= nil then
				local now = MilitaryFormation(unit)
				while snap.formation < now and #gone > 0 do
					local donor, index = PickDonor(gone, unit, snap)
					if donor == nil then break end
					table.remove(gone, index)
					MergeInto(unit, donor.snap, snap.formation == -1 and unit:GetProperty("HSA_INIT") ~= 1)
					snap.formation = math.min(now, snap.formation + math.max(0, donor.snap.formation or 0) + 1)
					merged[id] = true
				end
				if snap.formation < now and settleAll then
					Log("Moliang " .. id .. " is a corps / army now, but the Moliang it took in was not found")
					snap.formation = now
				end
				if merged[id] then cache[id] = Snapshot(unit, snap.formation, snap) end
			end
		end
		if settleAll then formationGone[playerID] = {} end
	end)
	reconciling[playerID] = nil
	if not ok then Log("corps / army check failed: " .. tostring(err)) end
	local savedRanges = next(merged) and SavedRangeSources()
	for id in pairs(merged) do
		local _, unit = FindUnit(playerID, id)
		if unit ~= nil then SyncMoliang(unit, savedRanges) end
	end
end

-- Refund the engine's charge for free Moliang starting on the turn after they appear.
function RefundFreeMaintenance(pPlayer)
	local total, count = HSAMoliangMaintenance.GetRefund(pPlayer, Game.GetCurrentGameTurn())
	if total <= 0 then return end
	local ok, err = pcall(function() pPlayer:GetTreasury():ChangeGoldBalance(total) end)
	Log("free Moliang maintenance paid back: +" .. total .. " gold for " .. count .. " unit(s) (Units.Maintenance)"
		.. (ok and "" or (" (failed: " .. tostring(err) .. ")")))
end

local function BuildingPlaced(queue, buildingIndex)
    return SafeCall(function() return queue:HasBuildingBeenPlaced(buildingIndex) end, false) == true
end

-- A wonder site with no marker on the map: the recorded location must be this plot. An
-- unfinished wonder has no recorded location, so the city's other tiles are asked (marker,
-- buildings, construction: WonderOnPlot): when one of them carries this wonder, the clicked tile
-- is not its site. Only when no tile shows it is the unit panel's GetConstructionPlot taken on
-- trust, as long as the queue still has the wonder placed. fix86: before, that fallback came
-- straight away, so a 墨魉 anywhere in the city could hurry or sign off the wonder by naming its
-- own tile (in game: a request from another tile of the city added 5% to the Alhambra).
local function UnmarkedSiteMatches(city, queue, buildingIndex, plotIndex)
    local site = BuildingSiteIndex(city, buildingIndex)
    if site ~= nil then return site == plotIndex end
    local sites = CityWonderSites(city)
    for _, p in ipairs(OwnedPlots(city)) do
        if p:GetIndex() ~= plotIndex and WonderOnPlot(p, city, sites) == buildingIndex then return false end
    end
    local placed = BuildingPlaced(queue, buildingIndex)
    if placed then
        local row = GameInfo.Buildings[buildingIndex]
        Log("no tile of the city shows " .. tostring(row and row.BuildingType) .. "; trusting the unit panel's tile " .. tostring(plotIndex))
    end
    return placed
end

local SPEED_MULT = 1
pcall(function()
	local row = GameInfo.GameSpeeds[GameConfiguration.GetGameSpeedType()]
	if row ~= nil and tonumber(row.CostMultiplier) ~= nil then SPEED_MULT = tonumber(row.CostMultiplier) / 100 end
end)

local function WonderBaseCost(queue, row)
    local engineCost = SafeCall(function() return queue:GetBuildingCost(row.Index) end, nil)
    if type(engineCost) == "number" and engineCost > 0 then return engineCost end
    return math.floor((row.Cost or 0) * SPEED_MULT)
end

-- The wonder type holding the first-wonder discount (v0.6.22 saves hold "<city>:<wonder>").
function ReservedFirstWonder(player)
    local reserved = player:GetProperty("HSA_FIRST_WONDER_PROJECT")
    if type(reserved) ~= "string" or reserved == "" then return nil end
    return reserved:match(":(.+)$") or reserved
end

function ReleaseFirstWonder(player, buildingType)
    player:SetProperty("HSA_FIRST_WONDER_PROJECT", "")
    Log("first wonder " .. tostring(buildingType) .. " was completed elsewhere; the extra discount goes to the next wonder")
end

-- another player has completed this world wonder
local function WonderBuiltByOther(playerID, buildingType)
    local row = GameInfo.Buildings[buildingType]
    if row == nil then return false end
    for id = 0, 63 do
        local other = Players[id]
        if id ~= playerID and other ~= nil and SafeCall(function() return other:IsAlive() end, false) == true then
            for _, c in other:GetCities():Members() do
                if SafeCall(function() return c:GetBuildings():HasBuilding(row.Index) end, false) == true then return true end
            end
        end
    end
    return false
end

local function WonderDiscountKey(row)
    return "HSA_WONDER_DISCOUNT_" .. row.BuildingType
end

function ApplyWonderDiscount(city)
    local owner = city:GetOwner()
    if not HasSiAbility(owner) then return end
    local player = Players[owner]
    local queue = city:GetBuildQueue()
    local current = queue and queue:CurrentlyBuilding()
    local row = current and GameInfo.Buildings[current]
    if not player or not IsWorldWonder(row) or city:GetBuildings():HasBuilding(row.Index) then return end
    local base = WonderBaseCost(queue, row)
    if base <= 0 then return end

    local key = WonderDiscountKey(row)
    local paid = city:GetProperty(key)
    -- The extra 70% belongs to the first wonder that receives a discount, in whichever city it
    -- is built (v0.6.22 saves hold "<city>:<wonder>").
    local project = row.BuildingType
    local firstKey = "HSA_FIRST_WONDER_PROJECT"
    local reserved = player:GetProperty(firstKey)
    local reservedWonder = ReservedFirstWonder(player)
    -- the reserved first wonder was finished by someone else: the extra 70% moves on
    if reservedWonder ~= nil and reservedWonder ~= project and not FirstWonderDone(player)
        and WonderBuiltByOther(owner, reservedWonder) then
        ReleaseFirstWonder(player, reservedWonder)
        reservedWonder = nil
        reserved = nil
    end
    local first = not FirstWonderDone(player) and (reservedWonder == nil or reservedWonder == project)
    local percent = 25 + (first and 70 or 0)
    local discount = math.min(base - 1, math.floor(base * percent / 100 + 0.5))
    if paid ~= nil and paid >= discount then return end

    if first then player:SetProperty(firstKey, project) end
    city:SetProperty(key, discount)
    local credit = discount - (paid or 0)
    if credit > 0 then
        local ok = pcall(function() queue:AddProgress(credit) end)
        if not ok then
            city:SetProperty(key, paid)
            if first then player:SetProperty(firstKey, reserved) end
            return
        end
    end
    city:SetProperty("HSA_RUSH_REVISION", (city:GetProperty("HSA_RUSH_REVISION") or 0) + 1)
end

function OnWonderOrderChanged(playerID, cityID)
    if not HasSiAbility(playerID) then return end
    local city = Players[playerID]:GetCities():FindID(cityID)
    if city then
        for _, plot in ipairs(OwnedPlots(city)) do
            if plot:GetProperty("HSA_KF_FEATURE") ~= nil or plot:GetProperty("HSA_KR_RESOURCE") ~= nil then
                local wonder = WonderOnPlot(plot, city, {})
                if wonder and not IsCompletedWonder(plot, wonder, city) then
                    RestoreConstructionContents(plot, city, "wonder:" .. wonder, false, true)
                end
            end
        end
        ApplyWonderDiscount(city)
    end
end

-- The wonder tile a 墨魉 works on with 加速 / 落款: the tile it stands on or any of the six tiles
-- around it. Modinfo 83 allowed an adjacent Mountain (no land unit can enter one); from modinfo 87
-- every adjacent tile counts, and the unit panel lets the player pick when several wonders are in
-- reach. Nil for any other tile. (UI/HSAWonderYields.lua WonderSites lists the same tiles.)
function WonderSitePlot(unit, plotID)
    if type(plotID) ~= "number" then return nil end
    local site = Map.GetPlotByIndex(plotID)
    if not site then return nil end
    local x, y = unit:GetX(), unit:GetY()
    if site:GetX() == x and site:GetY() == y then return site end
    if Map.GetPlotDistance(x, y, site:GetX(), site:GetY()) == 1 then return site end
    return nil
end

-- The UI has the construction plot, effective cost and current progress. Match
-- that snapshot to the live production order and unit before changing either.
function OnRushRequest(playerID, params)
    if type(params) ~= "table" or params.Turn ~= Game.GetCurrentGameTurn() then return end
    local player = Players[playerID]
    if player == nil or not player:IsTurnActive() or type(params.UnitID) ~= "number" then return end
    ReconcileFormations(playerID)
    local unit = player:GetUnits():FindID(params.UnitID)
    if not IsMoliang(unit) or unit:GetProperty("HSA_SIGNOFF_USED") == 1 then return end
    local charges = unit:GetProperty("HSA_CHARGES") or 0
    if charges <= 0 or charges ~= params.Charges then return end

    local plot = WonderSitePlot(unit, params.PlotID)
    if not plot or plot:GetOwner() ~= playerID then return end
    local city = Cities.GetPlotPurchaseCity(plot)
    if not city or city:GetOwner() ~= playerID or city:GetID() ~= params.CityID then return end
    local queue = city:GetBuildQueue()
    local current = queue:CurrentlyBuilding()
    local row = current and GameInfo.Buildings[current]
    if not IsWorldWonder(row) or row.Index ~= params.WonderID then return end
    local buildings = city:GetBuildings()
    if buildings:HasBuilding(row.Index) then return end
    -- Some unfinished sites are visible only in the construction queue. In that
    -- case the click carries its GetConstructionPlot result, and the live queue
    -- must still have this wonder placed. Reject any conflicting map marker.
    local plotWonder = WonderOnPlot(plot, city)
    if plotWonder ~= nil then
        if plotWonder ~= row.Index or IsCompletedWonder(plot, plotWonder, city) then return end
    elseif not UnmarkedSiteMatches(city, queue, row.Index, params.PlotID) then
        return
    end
    local revision = city:GetProperty("HSA_RUSH_REVISION") or 0
    if revision ~= params.Revision then return end
    local cost, progress = params.Cost, params.Progress
    if type(cost) ~= "number" or type(progress) ~= "number" or progress < 0 or progress >= cost then return end
    local amount = math.min(math.floor(cost * RUSH_PCT / 100 + 0.5), cost - progress)
    if amount <= 0 then return end

    local ok, err = pcall(function() queue:AddProgress(amount) end)
    if not ok then
        Log("Wonder construction failed: " .. tostring(err))
        return
    end
    -- Completing the Pyramids can award charges during AddProgress.
    unit:SetProperty("HSA_CHARGES", (unit:GetProperty("HSA_CHARGES") or 0) - 1)
    CacheMoliang(unit)
    city:SetProperty("HSA_RUSH_REVISION", revision + 1)
    FloatText(plot:GetX(), plot:GetY(), amount)
    Log("Moliang " .. params.UnitID .. ": +" .. amount .. " Production toward " .. row.BuildingType)
end


-- AI players have no unit panel. At the start of an AI turn, every 墨魉 with charges
-- left that stands anywhere in its own territory spends up to AI_CHARGES_PER_TURN of
-- them on world wonders its cities are building: the wonder furthest from completion
-- first, never one that finishes this turn anyway. One charge = RUSH_PCT% of the
-- wonder's cost (base cost x game speed). The gameplay context cannot read build
-- progress, so the AI's last charge may overshoot.
-- turns the current build still needs (nil when the game does not say)
local function TurnsLeft(queue, row)
	local n = SafeCall(function() return queue:GetTurnsLeft(row.Hash) end, nil)
	if type(n) ~= "number" then n = SafeCall(function() return queue:GetTurnsLeft() end, nil) end
	if type(n) ~= "number" then return nil end
	return n
end

local function FinishesThisTurn(turns)
	return turns ~= nil and turns >= 0 and turns <= 1
end

-- the AI's cities building a world wonder that still needs help, furthest from done first
local function AIWonderTargets(pPlayer)
	local list = {}
	for _, city in pPlayer:GetCities():Members() do
		local queue = city:GetBuildQueue()
		local current = queue and SafeCall(function() return queue:CurrentlyBuilding() end, nil)
		local row = current and GameInfo.Buildings[current]
		if IsWorldWonder(row) and not city:GetBuildings():HasBuilding(row.Index) then
			local turns = TurnsLeft(queue, row)
			if not FinishesThisTurn(turns) then
				table.insert(list, { city = city, queue = queue, row = row, turns = turns })
			end
		end
	end
	return list
end

local function SortAIWonderTargets(list)
	table.sort(list, function(a, b)
		local ta = (a.turns == nil or a.turns < 0) and math.huge or a.turns
		local tb = (b.turns == nil or b.turns < 0) and math.huge or b.turns
		if ta ~= tb then return ta > tb end
		return a.city:GetID() < b.city:GetID()
	end)
end

-- Only the charges above AI_SIGNOFF_RESERVE go to 加速: the rest wait until a wonder is close
-- enough to finish with 落款 (AISignoffToFinish), or for AISignoffIdle.
function AIRush(playerID, pPlayer)
	if SafeCall(function() return pPlayer:IsHuman() end, true) then return end
	local targets = AIWonderTargets(pPlayer)
	if #targets == 0 then return end
	SortAIWonderTargets(targets)
	local units = {}
	for _, unit in pPlayer:GetUnits():Members() do table.insert(units, unit) end
	for _, unit in ipairs(units) do
		if #targets == 0 then break end
		local here = Map.GetPlot(unit:GetX(), unit:GetY())
		if IsMoliang(unit) and unit:GetProperty("HSA_SIGNOFF_USED") ~= 1 and here ~= nil and here:GetOwner() == playerID then
			local spent = 0
			while spent < AI_CHARGES_PER_TURN and #targets > 0 and (unit:GetProperty("HSA_CHARGES") or 0) > AI_SIGNOFF_RESERVE do
				local t = targets[1]
				local amount = math.floor(WonderBaseCost(t.queue, t.row) * RUSH_PCT / 100 + 0.5)
				local ok, err = false, "no cost"
				if amount > 0 then ok, err = pcall(function() t.queue:AddProgress(amount) end) end
				if ok then
					spent = spent + 1
					pPlayer:SetProperty("HSA_AI_RUSH_CHARGES", NumericProperty(pPlayer, "HSA_AI_RUSH_CHARGES") + 1)   -- for the self-test
					-- completing the Pyramids can award charges during AddProgress
					unit:SetProperty("HSA_CHARGES", (unit:GetProperty("HSA_CHARGES") or 0) - 1)
					CacheMoliang(unit)
					t.city:SetProperty("HSA_RUSH_REVISION", (t.city:GetProperty("HSA_RUSH_REVISION") or 0) + 1)
					Log("AI Moliang " .. unit:GetID() .. ": +" .. amount .. " Production toward " .. t.row.BuildingType)
					t.turns = TurnsLeft(t.queue, t.row)
					local done = SafeCall(function() return t.city:GetBuildings():HasBuilding(t.row.Index) end, false) == true
					if done or FinishesThisTurn(t.turns) then table.remove(targets, 1) end
					SortAIWonderTargets(targets)
				else
					Log("AI wonder construction failed: " .. tostring(err))
					table.remove(targets, 1)
				end
			end
		end
	end
end

-- Bank exact Production for the next active build. Clear the credit before
-- applying it because completion can synchronously fire other game events.
function ApplySignoffProduction(city)
    local credit = city:GetProperty("HSA_SIGNOFF_PRODUCTION") or 0
    if credit <= 0 then return end
    local queue = city:GetBuildQueue()
    local current = queue:CurrentlyBuilding()
    if not current or current == "" then return end
    city:SetProperty("HSA_SIGNOFF_PRODUCTION", 0)
    local ok = pcall(function() queue:AddProgress(credit) end)
    if not ok then city:SetProperty("HSA_SIGNOFF_PRODUCTION", credit); return end
    -- for the self-test (2026-12-01): its own turn-start look at the queue may come after this,
    -- when the credit has already finished the item and the queue is empty
    city:SetProperty("HSA_SIGNOFF_APPLIED_TURN", Game.GetCurrentGameTurn())
    city:SetProperty("HSA_SIGNOFF_APPLIED_AMOUNT", credit)
    Log("Sign Off refund: +" .. credit .. " Production toward " .. tostring(current) .. " in city " .. city:GetID())
end

-- The rest of a Sign Off once its Production is in, shared by the unit panel request and the
-- AI: each of s.overflow charges rolls a reward on the tile and banks SIGNOFF_REFUND_PCT% of
-- the original cost. With at least one overflow, add s.credit as well. Then the unit retires.
local function SettleSignoff(s)
    local plot, city, row, unit = s.plot, s.city, s.row, s.unit
    local rolls = s.overflow
    local function RandomYield()
        return YIELD_LIST[RandomIndex(#YIELD_LIST, "Hongshan Sign Off yield")][1]
    end
    if s.finished then
        local count = NumericProperty(plot, "HSA_FINISHED_ROLLS")
        for _ = 1, rolls do
            local key = "HSA_FINISHED_TY_" .. RandomYield()
            plot:SetProperty(key, NumericProperty(plot, key) + FINISHED_TENTHS)
        end
        plot:SetProperty("HSA_FINISHED_ROLLS", count + rolls)
    else
        for _ = 1, rolls do
            local key = "HSA_SIGNOFF_HY_" .. RandomYield()
            plot:SetProperty(key, NumericProperty(plot, key) + 2) -- two half-points
        end
    end
    -- The last charge's excess is refunded only when a whole charge overflows.
    local credit = rolls > 0 and (s.credit + math.floor(s.cost * rolls * SIGNOFF_REFUND_PCT / 100 + 0.5)) or 0

    plot:SetProperty("HSA_SIGNOFF_WONDER", row.Index)
    city:SetProperty("HSA_RUSH_REVISION", s.revision + 1)
    if credit > 0 then
        city:SetProperty("HSA_SIGNOFF_PRODUCTION", (city:GetProperty("HSA_SIGNOFF_PRODUCTION") or 0) + credit)
    end

    if s.showText and (s.completedNow or rolls > 0) then
        SafeCall(function()
            local lines = HSAWonderYields.Totals(plot, row, true)
            Game.AddWorldViewText(0, Locale.Lookup("LOC_HSA_SIGNOFF_RESULT", table.concat(lines, "[NEWLINE]")),
                plot:GetX(), plot:GetY(), 0)
        end)
    end
    Log(s.who .. " signed off on " .. row.BuildingType .. ": " .. s.charges .. " charge(s), "
        .. rolls .. " reward roll(s), banked " .. credit)

    unit:SetProperty("HSA_SIGNOFF_USED", 1)
    unit:SetProperty("HSA_CHARGES", 0)
    -- the unit leaves nothing behind for a corps / army next to it
    if moliangCache[s.playerID] ~= nil then moliangCache[s.playerID][unit:GetID()] = nil end
    UnitManager.Kill(unit, false)
    if s.completedNow or rolls > 0 then UpdateCityYields(s.player, city) end
    return rolls, credit
end

-- 落款: the unit retires on our world wonder and spends all of its charges. On a wonder
-- under construction each charge adds SIGNOFF_PCT% of the cost, as many as are needed.
-- Charges left after the wonder is complete (all of them on a finished wonder) overflow:
-- each adds +1 a turn to a random standard yield, or +0.5 (FINISHED_TENTHS) on a
-- wonder that already stood before the Sign Off, and each banks SIGNOFF_REFUND_PCT% of the
-- cost as Production. No Great Person points (v0.6.32-fix16).
function OnSignoffRequest(playerID, params)
    if type(params) ~= "table" or type(playerID) ~= "number" or not IsHongshan(playerID) then return end
    local function Reject(reason)
        Log("Sign Off request rejected: " .. reason)
    end
    if params.Turn ~= Game.GetCurrentGameTurn() then return Reject("sent on another turn") end
    local player = Players[playerID]
    if not player or not SafeCall(function() return player:IsTurnActive() end, false) or type(params.UnitID) ~= "number" then return Reject("not this player's turn") end
    if #YIELD_LIST == 0 then return Reject("no standard yield rows") end
    ReconcileFormations(playerID)
    local _, unit = FindUnit(playerID, params.UnitID)
    if not IsMoliang(unit) then return Reject("no such Moliang") end
    local charges = NumericProperty(unit, "HSA_CHARGES")
    if charges <= 0 or unit:GetProperty("HSA_SIGNOFF_USED") == 1 then
        return Reject("charges " .. charges .. ", the panel had " .. tostring(params.Charges))
    end
    local plot = SafeCall(function() return WonderSitePlot(unit, params.PlotID) end)
    if not plot or plot:GetOwner() ~= playerID then return Reject("the unit is neither on that tile nor next to it") end
    local city = SafeCall(function() return Cities.GetPlotPurchaseCity(plot) end)
    if not city or city:GetOwner() ~= playerID or city:GetID() ~= params.CityID then return Reject("not the tile's city") end
    local revision = NumericProperty(city, "HSA_RUSH_REVISION")
    local row = params.WonderID and GameInfo.Buildings and GameInfo.Buildings[params.WonderID]
    if not row or not IsWorldWonder(row) or row.Index == nil or not row.BuildingType then return Reject("not a world wonder") end
    -- v0.6.29: the wonder on the tile is found as the unit panel finds it (the tile's own
    -- marker is missing for finished wonders with some mod sets, so every request on a
    -- finished wonder failed). A finished wonder: every charge overflows.
    local here = WonderOnPlot(plot, city)
    local finished = here == row.Index and IsCompletedWonder(plot, row.Index, city)
    if params.Finished == 1 and not finished then return Reject(row.BuildingType .. " is not finished on this tile") end
    if not finished and (revision ~= params.Revision or charges ~= params.Charges) then return Reject("the city changed since the panel was drawn") end
    local queue = city:GetBuildQueue()
    local cost = WonderBaseCost(queue, row)
    if not cost or cost <= 0 then return Reject("no cost") end
    local per = cost * SIGNOFF_PCT / 100
    local credit, completedNow, overflow = 0, false, 0
    if finished then
        overflow = charges
    else
        local buildings = city:GetBuildings()
        if not queue or not buildings or queue:CurrentlyBuilding() ~= row.BuildingType or buildings:HasBuilding(row.Index) then
            return Reject("the city is not building " .. row.BuildingType)
        end
        if here ~= row.Index then
            if here ~= nil then return Reject("another wonder stands here") end
            if not UnmarkedSiteMatches(city, queue, row.Index, plot:GetIndex()) then return Reject("not the construction site") end
        end
        local progress = params.Progress
        if type(progress) ~= "number" or not (progress >= 0) then return Reject("no progress") end
        if progress >= cost then
            -- already paid in full, the game finishes it when the turn ends: every charge overflows
            overflow = charges
        else
            local remaining = cost - progress
            local needed = math.max(1, math.ceil((remaining - 0.5) / per - 1e-9))
            local spent = math.min(charges, needed)
            local amount = math.floor(per * spent + 0.5)
            unit:SetProperty("HSA_SIGNOFF_USED", 1)
            local ok = pcall(function() queue:AddProgress(math.min(amount, remaining)) end)
            if not ok then unit:SetProperty("HSA_SIGNOFF_USED", 0); return Reject("adding production failed") end
            local function Built()
                return SafeCall(function() return city:GetBuildings():HasBuilding(row.Index) end, false)
                    or SafeCall(function() return plot:IsWonderComplete() end, false) == true
            end
            local fills = amount >= remaining
            if fills and not Built() and queue:CurrentlyBuilding() == row.BuildingType then
                SafeCall(function() queue:FinishProgress() end)
            end
            -- The construction is paid in full even if the game only finishes the wonder when the
            -- turn ends: settle the overflow now, as the unit panel's preview said. The rewards on
            -- the tile count from the turn the wonder stands.
            if fills or Built() then
                completedNow = true
                credit = math.max(0, amount - remaining)
                overflow = charges - spent
            end
        end
    end

    SettleSignoff({ playerID = playerID, player = player, unit = unit, plot = plot, city = city, row = row,
        cost = cost, revision = revision, charges = charges, finished = finished, completedNow = completedNow,
        overflow = overflow, credit = credit, who = "Moliang " .. params.UnitID, showText = true })
end

-- AI 落款 (2026-12-01). AI players have no unit panel. At the start of an AI turn, a 墨魉 with
-- charges left that stands anywhere in its own territory (as for AIRush, it does not go to the
-- wonder) may sign off:
--  1. AISignoffToFinish, before AIRush: on a world wonder under construction when its charges
--     are enough to finish it. When the build queue does not give the progress here, the Production still
--     needed is estimated as turns left x the city's Production, which leaves out Production
--     bonuses toward wonders: the unit must then have one charge to spare. The wonder that
--     needs the fewest charges is served first, by the unit with the fewest charges that suffice.
--  2. AISignoffIdle, after AIRush: once AI_IDLE_SIGNOFF_TURNS turn starts in a row found no
--     world wonder under construction (current or set aside) and no war with a civilization or
--     city-state, every such 墨魉 signs off on a finished world wonder: all charges overflow.
-- AIRush in between leaves AI_SIGNOFF_RESERVE charges on every unit (2026-12-03): before that the
-- AI spent every charge on 加速 long before a wonder came close, and never signed off.
-- Counts for the self-test: player properties HSA_AI_SIGNOFFS_FINISH, HSA_AI_SIGNOFFS_IDLE and
-- HSA_AI_IDLE_TURNS (HSA_AI_RUSH_CHARGES comes from AIRush).

-- an AI player's 墨魉 that may act now: Sign Off unused, charges left, in its own territory
local function AIReadyMoliang(playerID, pPlayer)
	local list = {}
	for _, unit in pPlayer:GetUnits():Members() do
		if IsMoliang(unit) and unit:GetProperty("HSA_SIGNOFF_USED") ~= 1 and NumericProperty(unit, "HSA_CHARGES") > 0 then
			local here = Map.GetPlot(unit:GetX(), unit:GetY())
			if here ~= nil and here:GetOwner() == playerID then table.insert(list, unit) end
		end
	end
	return list
end

-- the tile of the world wonder a city is building, or nil when it cannot be found
local function AIWonderSite(city, queue, row)
	local sites = CityWonderSites(city)
	for _, p in ipairs(OwnedPlots(city)) do
		if WonderOnPlot(p, city, sites) == row.Index and not IsCompletedWonder(p, row.Index, city) then return p end
	end
	-- no tile shows it: the place the city has on record for the placed wonder
	local site = BuildingSiteIndex(city, row.Index)
	local plot = site ~= nil and Map.GetPlotByIndex(site) or nil
	if plot == nil or WonderOnPlot(plot, city, sites) ~= nil or not BuildingPlaced(queue, row.Index) then return nil end
	if plot:GetX() == city:GetX() and plot:GetY() == city:GetY() then return nil end
	local owner = SafeCall(function() return Cities.GetPlotPurchaseCity(plot) end, nil)
	if owner == nil or owner:GetOwner() ~= city:GetOwner() or owner:GetID() ~= city:GetID() then return nil end
	return plot
end

-- Production a wonder under construction still needs, whether that is exact, and how it was
-- found (for the log). nil when the game gives neither the progress nor the turns left.
local function AIWonderRemaining(city, queue, row, cost)
	local progress = SafeCall(function() return queue:GetBuildingProgress(row.Index) end, nil)
	if type(progress) == "number" and progress >= 0 then
		return math.max(0, cost - progress), true, "progress " .. progress .. " of " .. cost
	end
	local turns = TurnsLeft(queue, row)
	local prod = YIELD_PROD ~= nil and SafeCall(function() return city:GetYield(YIELD_PROD) end, nil) or nil
	if turns == nil or turns < 0 or type(prod) ~= "number" or prod <= 0 then return nil end
	return math.min(cost, turns * prod), false, "estimated, " .. turns .. " turn(s) left x " .. prod .. " Production"
end

-- Sign Off on a wonder under construction (t from AISignoffToFinish): one charge at a time
-- until the wonder is paid for (exact) or finishes this turn (estimated); once it is done the
-- rest overflow, as on the unit panel. Returns true when the unit signed off.
local function AISignoffOnBuild(playerID, pPlayer, unit, t)
	local city, queue, row, plot, per = t.city, t.queue, t.row, t.plot, t.per
	local charges = NumericProperty(unit, "HSA_CHARGES")
	local revision = NumericProperty(city, "HSA_RUSH_REVISION")
	local function Built()
		return SafeCall(function() return city:GetBuildings():HasBuilding(row.Index) end, false) == true
			or SafeCall(function() return plot:IsWonderComplete() end, false) == true
	end
	unit:SetProperty("HSA_SIGNOFF_USED", 1)
	local spent, added, done = 0, 0, false
	while spent < charges and not done do
		local amount = math.floor(per * (spent + 1) + 0.5) - added
		if t.exact then amount = math.min(amount, t.remaining - added) end
		if amount <= 0 then break end
		local ok, accepted = pcall(function() return queue:AddProgress(amount) end)
		if not ok or accepted == false then break end
		spent, added = spent + 1, added + amount
		if t.exact then
			done = added >= t.remaining or Built()
		else
			done = Built() or FinishesThisTurn(TurnsLeft(queue, row))
		end
	end
	if not done then
		-- A failed or insufficient push is a regular rush. Keep the unit and account for what it spent.
		unit:SetProperty("HSA_SIGNOFF_USED", 0)
		if spent > 0 then
			unit:SetProperty("HSA_CHARGES", charges - spent)
			CacheMoliang(unit)
			city:SetProperty("HSA_RUSH_REVISION", revision + 1)
		end
		Log("AI Moliang " .. unit:GetID() .. ": Sign Off on " .. row.BuildingType .. " stopped after " .. spent .. " charge(s)")
		return false
	end
	-- paid in full, or finishing this turn anyway: the wonder stands now, as on the unit panel
	if done and not Built() and SafeCall(function() return queue:CurrentlyBuilding() end, nil) == row.BuildingType then
		SafeCall(function() queue:FinishProgress() end)
	end
	-- Calculate any excess from the last construction charge for SettleSignoff.
	local credit = (done and t.exact) and math.max(0, math.floor(per * spent + 0.5) - t.remaining) or 0
	SettleSignoff({ playerID = playerID, player = pPlayer, unit = unit, plot = plot, city = city, row = row,
		cost = t.cost, revision = revision, charges = charges, finished = false, completedNow = done,
		overflow = done and (charges - spent) or 0, credit = credit, who = "AI Moliang " .. unit:GetID() })
	return true
end

function AISignoffToFinish(playerID, pPlayer)
	if SafeCall(function() return pPlayer:IsHuman() end, true) or #YIELD_LIST == 0 then return end
	local units = AIReadyMoliang(playerID, pPlayer)
	if #units == 0 then return end
	local targets = {}
	for _, city in pPlayer:GetCities():Members() do
		local queue = city:GetBuildQueue()
		local current = queue and SafeCall(function() return queue:CurrentlyBuilding() end, nil)
		local row = current and GameInfo.Buildings[current]
		if IsWorldWonder(row) and not city:GetBuildings():HasBuilding(row.Index) then
			local cost = WonderBaseCost(queue, row)
			local remaining, exact, how = nil, false, nil
			if cost > 0 then remaining, exact, how = AIWonderRemaining(city, queue, row, cost) end
			if remaining ~= nil and remaining > 0 then
				local per = cost * SIGNOFF_PCT / 100
				table.insert(targets, { city = city, queue = queue, row = row, cost = cost, per = per,
					remaining = remaining, exact = exact, how = how, spare = exact and 0 or 1,
					needed = math.max(1, math.ceil((remaining - 0.5) / per - 1e-9)) })
			end
		end
	end
	table.sort(targets, function(a, b)
		if a.needed ~= b.needed then return a.needed < b.needed end
		return a.city:GetID() < b.city:GetID()
	end)
	for _, t in ipairs(targets) do
		if #units == 0 then break end
		local pick, at, have = nil, nil, nil
		for i, unit in ipairs(units) do
			local c = NumericProperty(unit, "HSA_CHARGES")
			if c >= t.needed + t.spare and (have == nil or c < have) then pick, at, have = unit, i, c end
		end
		if pick ~= nil then
			t.plot = AIWonderSite(t.city, t.queue, t.row)
			if t.plot == nil then
				Log("AI Sign Off skipped: no construction site found for " .. t.row.BuildingType)
			else
				Log("AI Moliang " .. pick:GetID() .. " (" .. have .. " charge(s)): Sign Off to finish " .. t.row.BuildingType
					.. ", " .. t.needed .. " charge(s) needed" .. (t.spare > 0 and " + 1 spare" or "")
					.. " for " .. math.floor(t.remaining + 0.5) .. " Production (" .. t.how .. ")")
				if AISignoffOnBuild(playerID, pPlayer, pick, t) then
					table.remove(units, at)
					pPlayer:SetProperty("HSA_AI_SIGNOFFS_FINISH", NumericProperty(pPlayer, "HSA_AI_SIGNOFFS_FINISH") + 1)
				end
			end
		end
	end
end

-- at war with a civilization or a city-state (barbarians and Free Cities do not count);
-- nil when the game does not tell here
local function AIAtWar(playerID, pPlayer)
	local diplo = SafeCall(function() return pPlayer:GetDiplomacy() end, nil)
	if diplo == nil then return nil end
	for id = 0, 63 do
		local other = Players[id]
		if id ~= playerID and other ~= nil and SafeCall(function() return other:IsAlive() end, false) == true
			and SafeCall(function() return other:IsBarbarian() end, false) ~= true
			and SafeCall(function() return PlayerConfigurations[id]:GetCivilizationLevelTypeName() end, "") ~= "CIVILIZATION_LEVEL_FREE_CITIES" then
			local ok, war = pcall(function() return diplo:IsAtWarWith(id) end)
			if not ok then return nil end
			if war == true then return true end
		end
	end
	return false
end

-- a city of the player is building a world wonder, or has one placed and set aside
local function AIWonderUnderConstruction(pPlayer)
	for _, city in pPlayer:GetCities():Members() do
		local queue = city:GetBuildQueue()
		local buildings = city:GetBuildings()
		local current = queue and SafeCall(function() return queue:CurrentlyBuilding() end, nil)
		local row = current and GameInfo.Buildings[current]
		if IsWorldWonder(row) and not buildings:HasBuilding(row.Index) then return true end
		if queue then
			for _, w in ipairs(WONDERS) do
				if BuildingPlaced(queue, w) and SafeCall(function() return buildings:HasBuilding(w) end, false) ~= true then return true end
			end
		end
	end
	return false
end

local warUnknownLogged = false
function AISignoffIdle(playerID, pPlayer)
	if SafeCall(function() return pPlayer:IsHuman() end, true) or #YIELD_LIST == 0 then return end
	local war = AIAtWar(playerID, pPlayer)
	if war == nil and not warUnknownLogged then
		warUnknownLogged = true
		Log("AI idle Sign Off is off: the war state cannot be read here")
	end
	local idle = war == false and not AIWonderUnderConstruction(pPlayer)
	local turns = idle and NumericProperty(pPlayer, "HSA_AI_IDLE_TURNS") + 1 or 0
	SetProp(pPlayer, "HSA_AI_IDLE_TURNS", turns)
	if turns < AI_IDLE_SIGNOFF_TURNS then return end
	local units = AIReadyMoliang(playerID, pPlayer)
	if #units == 0 then return end
	local wonders = {}
	for _, city in pPlayer:GetCities():Members() do
		local sites = CityWonderSites(city)
		for _, p in ipairs(OwnedPlots(city)) do
			local w = WonderOnPlot(p, city, sites)
			local row = w ~= nil and GameInfo.Buildings[w] or nil
			if row ~= nil and IsCompletedWonder(p, w, city) then
				local cost = WonderBaseCost(city:GetBuildQueue(), row)
				if cost > 0 then table.insert(wonders, { city = city, plot = p, row = row, cost = cost }) end
			end
		end
	end
	if #wonders == 0 then return end
	for _, unit in ipairs(units) do
		-- the finished wonder with the fewest overflow rolls so far
		table.sort(wonders, function(a, b)
			local ra, rb = NumericProperty(a.plot, "HSA_FINISHED_ROLLS"), NumericProperty(b.plot, "HSA_FINISHED_ROLLS")
			if ra ~= rb then return ra < rb end
			return a.plot:GetIndex() < b.plot:GetIndex()
		end)
		local w = wonders[1]
		local charges = NumericProperty(unit, "HSA_CHARGES")
		Log("AI Moliang " .. unit:GetID() .. ": Sign Off on the finished " .. w.row.BuildingType
			.. " (no world wonder under construction and no war for " .. turns .. " turn(s))")
		unit:SetProperty("HSA_SIGNOFF_USED", 1)
		SettleSignoff({ playerID = playerID, player = pPlayer, unit = unit, plot = w.plot, city = w.city, row = w.row,
			cost = w.cost, revision = NumericProperty(w.city, "HSA_RUSH_REVISION"), charges = charges, finished = true,
			completedNow = false, overflow = charges, credit = 0, who = "AI Moliang " .. unit:GetID() })
		pPlayer:SetProperty("HSA_AI_SIGNOFFS_IDLE", NumericProperty(pPlayer, "HSA_AI_SIGNOFFS_IDLE") + 1)
	end
end

end -- of the do-block that starts in front of PlotDistance

-- 4. 缘缘庄 housing --------------------------------------------------------
-- Retain the yield of this district site once, including natural wonder yields.
local function UpdateDistrictTiles(pCity)
	if not IsHongshan(pCity:GetOwner()) then return end
	local sources = HSAWonderYields.TileWonderSources(pCity)
	for _, pDistrict in ipairs(DistrictsOf(pCity)) do
		local d = pDistrict:GetType()
		if d ~= CITY_CENTER and d ~= WONDER_DIST then
			local dp = Map.GetPlot(pDistrict:GetX(), pDistrict:GetY())
			if dp ~= nil then
				local vals = {}
				if IsDistrictComplete(pDistrict) then
					local construction = "district:" .. pDistrict:GetID()
					RestoreConstructionContents(dp, pCity, construction, true, false)
					vals = HSAWonderYields.TileRetained(dp, pCity, sources, "DISTRICT") or {}
				end
				for _, y in ipairs(DT_LIST) do
					SetBits(dp, y[2], math.floor((vals[y[1]] or 0) + 0.5), DT_BITS)
				end
			end
		end
	end
end

local function UpdateHousing(pCity)
	local plot = CityPlot(pCity)
	if plot == nil then return end
	local n, amenities = 0, 0
	if DISTRICT_YYZ ~= nil then
		for _, pDistrict in ipairs(DistrictsOf(pCity)) do
			if pDistrict:GetType() == DISTRICT_YYZ then
				local site = Map.GetPlot(pDistrict:GetX(), pDistrict:GetY())
				local manorYield = 0
				if IsDistrictComplete(pDistrict) then
					amenities = amenities + 1
					local mountains, wonders, river = HSAWonderYields.YuanyuanAdjacentHousing(site)
					n = n + mountains + wonders + river
					if site and not IsDistrictPillaged(pDistrict) then manorYield = YuanyuanYield(site) end
				end
				-- food, gold and tourism of this Manor (Hongshan_District_AppealYields.sql)
				if site then SetBits(site, "HSA_YYZ_Y", manorYield, HOUSE_BITS) end
			end
		end
	end
	SetBits(plot, "HSA_HOUSE", n, HOUSE_BITS)
	SetBits(plot, "HSA_YYZ_AMENITY", amenities, HOUSE_BITS)
end

-- 5. 烟火生缘 ------------------------------------------------------------
local function CreditFireworksCompletion(owner, city, completion, cost)
	if type(cost) ~= "number" or cost ~= math.floor(cost) or cost < 1 or cost > 1000000 then return end
	local credited = city:GetProperty("HSA_FW_CREDITED") or 0
	if completion ~= credited + 1 or completion > (city:GetProperty("HSA_FW_COMPLETED") or 0) then return end
	city:SetProperty("HSA_FW_CREDITED", completion)
	local reward = math.floor(cost / 2)
	HSAFireworksPoints.Deposit(owner, reward)
	Log("fireworks shared points +" .. reward .. " (project cost " .. cost .. ", city " .. city:GetID() .. ")")
end

local function OnCreditFireworksPoints(playerID, params)
	local sender = Players[playerID]
	if not sender or not sender:IsHuman() or type(params) ~= "table"
		or type(params.Owner) ~= "number" or type(params.CityID) ~= "number"
		or type(params.Completion) ~= "number" then return end
	local owner = Players[params.Owner]
	if not owner or not IsHongshan(params.Owner) or (params.Owner ~= playerID and owner:IsHuman()) then return end
	local city = owner:GetCities():FindID(params.CityID)
	if not city then return end
	CreditFireworksCompletion(owner, city, params.Completion, params.Cost)
end

local OnProjectCompleted, RetryFireworksLuxury
do
	local function IsEmptyForLuxury(plot)
		return plot:GetResourceType() < 0 and plot:GetImprovementType() < 0 and plot:GetDistrictType() < 0
			and not plot:IsNaturalWonder() and not plot:IsImpassable() and WonderOnPlot(plot) == nil
	end

	local function LuxuryPlots(player, city)
		local owner = player:GetID()
		local center = CityPlot(city)
		if not center then return {} end
		local origins, candidates, seen = {}, {}, {}
		for _, district in ipairs(DistrictsOf(city)) do
			if district:GetType() == DISTRICT_YYZ and IsDistrictComplete(district) and not IsDistrictPillaged(district) then
				local plot = Map.GetPlot(district:GetX(), district:GetY())
				if plot then origins[#origins + 1] = plot end
			end
		end
		if #origins == 0 then origins[1] = center end

		local function Distance(plot)
			local distance = math.huge
			for _, origin in ipairs(origins) do
				distance = math.min(distance, Map.GetPlotDistance(origin:GetX(), origin:GetY(), plot:GetX(), plot:GetY()))
			end
			return distance
		end
		local function Consider(plot, tier)
			local index, plotOwner = plot:GetIndex(), plot:GetOwner()
			if not seen[index] and (plotOwner == owner or (tier > 1 and plotOwner == -1))
				and index ~= center:GetIndex() and IsEmptyForLuxury(plot) then
				seen[index] = true
				candidates[#candidates + 1] = {plot = plot, tier = tier, distance = Distance(plot), own = plotOwner == owner}
			end
		end
		local function Nearby(origin, tier)
			local x, y = origin:GetX(), origin:GetY()
			for dx = -3, 3 do
				for dy = -3, 3 do
					local plot = Map.GetPlotXYWithRangeCheck(x, y, dx, dy, 3)
					if plot then Consider(plot, tier) end
				end
			end
		end

		for _, plot in ipairs(OwnedPlots(city)) do Consider(plot, 1) end
		for _, origin in ipairs(origins) do Nearby(origin, 2) end
		for _, other in player:GetCities():Members() do
			local otherCenter = other:GetID() ~= city:GetID() and CityPlot(other)
			if otherCenter and Distance(otherCenter) <= 6 then Nearby(otherCenter, 3) end
		end
		table.sort(candidates, function(a, b)
			if a.tier ~= b.tier then return a.tier < b.tier end
			if a.distance ~= b.distance then return a.distance < b.distance end
			if a.own ~= b.own then return a.own end
			return a.plot:GetIndex() < b.plot:GetIndex()
		end)
		return candidates
	end

	local function PlaceFireworksLuxury(player, city)
		if not ResourceBuilder then return end
		local luxuries = {}
		for row in GameInfo.Resources() do
			-- Exclude synthetic luxuries from merchants, city-states and other mods.
			if row.ResourceClassType == "RESOURCECLASS_LUXURY"
				and ((row.Frequency or 0) > 0 or (row.SeaFrequency or 0) > 0) then
				luxuries[#luxuries + 1] = row
			end
		end
		if #luxuries == 0 then return end
		for _, candidate in ipairs(LuxuryPlots(player, city)) do
			local plot, legal = candidate.plot, {}
			for _, row in ipairs(luxuries) do
				if ResourceBuilder.CanHaveResource(plot, row.Index) then legal[#legal + 1] = row end
			end
			while #legal > 0 do
				local row = table.remove(legal, RandomIndex(#legal, "Hongshan Fireworks luxury"))
				pcall(ResourceBuilder.SetResourceType, plot, row.Index, 1)
				if plot:GetResourceType() == row.Index then return row, plot end
				if plot:GetResourceType() >= 0 then break end
			end
		end
	end

	RetryFireworksLuxury = function(player, city)
		local pending = NumericProperty(city, "HSA_FW_LUX_PENDING")
		if pending <= 0 or city:GetProperty("HSA_FW_LUX_OWNER") ~= player:GetID() then return end
		city:SetProperty("HSA_FW_LUX_PENDING", pending - 1)
		local ok, luxury, plot = pcall(PlaceFireworksLuxury, player, city)
		if not ok or not luxury then
			city:SetProperty("HSA_FW_LUX_PENDING", pending)
			Log("fireworks luxury pending in city " .. city:GetID() .. (ok and ": no site" or (": " .. tostring(luxury))))
			return
		end
		Log("fireworks placed " .. luxury.ResourceType .. " at " .. plot:GetIndex() .. " for city " .. city:GetID())
		if SafeCall(function() return Game.GetLocalPlayer() end, -1) == player:GetID() then
			SafeCall(function()
				Game.AddWorldViewText(0, Locale.Lookup("LOC_HSA_FIREWORKS_LUXURY_CREATED", Locale.Lookup(luxury.Name)),
					plot:GetX(), plot:GetY(), 0)
			end)
		end
	end

	OnProjectCompleted = function(playerID, cityID, projectID, buildingIndex, x, y, cancelled)
		if cancelled == true or cancelled == 1 then return end
		local projectRow = GameInfo.Projects[projectID]          -- index or hash
		if projectRow == nil or projectRow.ProjectType ~= "PROJECT_HONGSHAN_FIREWORKS" then return end
		if not IsHongshan(playerID) then return end
		local pPlayer = Players[playerID]
		if pPlayer == nil then return end
		local pCity = pPlayer:GetCities():FindID(cityID)
		if pCity == nil then return end
		local plot = CityPlot(pCity)
		local turn = Game.GetCurrentGameTurn()
		if plot ~= nil then
			if plot:GetProperty("HSA_FW_TURN") == turn then return end   -- same event twice
			plot:SetProperty("HSA_FW_TURN", turn)
		end
		local completion = (pCity:GetProperty("HSA_FW_COMPLETED") or 0) + 1
		pCity:SetProperty("HSA_FW_COMPLETED", completion)
		-- Use the engine's effective cost if this gameplay context exposes it.
		-- The InGame credit relay supplies the price asynchronously on builds with a UI-only method.
		local cost = SafeCall(function() return pCity:GetBuildQueue():GetProjectCost(projectRow.Index) end)
		CreditFireworksCompletion(pPlayer, pCity, completion, cost)
		local pending = pCity:GetProperty("HSA_FW_LUX_OWNER") == playerID and NumericProperty(pCity, "HSA_FW_LUX_PENDING") or 0
		pCity:SetProperty("HSA_FW_LUX_OWNER", playerID)
		pCity:SetProperty("HSA_FW_LUX_PENDING", pending + 1)
		RetryFireworksLuxury(pPlayer, pCity)
	end
end

-- turn / load / event wiring -------------------------------------------
-- Modifiers named HSA_ATT_* (modinfo 82: the new 壤流不息 and the 缘缘庄 yields) have no
-- TraitModifiers row. They are attached here, once per player and modifier (player property
-- HSA_ATTACHED_<id>), so new games and saves from older versions both get exactly one copy.
do
	local ids
	function AttachScriptModifiers(pPlayer)
		if ids == nil then
			ids = {}
			for row in GameInfo.Modifiers() do
				if string.sub(row.ModifierId, 1, 8) == "HSA_ATT_" then table.insert(ids, row.ModifierId) end
			end
		end
		local added = 0
		for _, id in ipairs(ids) do
			local key = "HSA_ATTACHED_" .. id
			if pPlayer:GetProperty(key) ~= 1 then
				if pcall(function() pPlayer:AttachModifierByID(id) end) then
					pPlayer:SetProperty(key, 1)
					added = added + 1
				else
					Log("could not attach " .. id)
				end
			end
		end
		if added > 0 then Log("attached " .. added .. " of " .. #ids .. " script modifiers") end
	end
end

local function RefreshPlayer(playerID, pPlayer, creditManor)
	AttachScriptModifiers(pPlayer)
	local luxuryPopulation = 0
	for _, pCity in pPlayer:GetCities():Members() do
		RecordEmptyTiles(pCity)

		UpdateHousing(pCity)
		UpdateDistrictTiles(pCity)
		luxuryPopulation = luxuryPopulation + (UpdateCityYields(pPlayer, pCity, true) or 0)
	end
	-- Round once after all cities contribute, so two fractional awards can add up.
	local points = math.floor(luxuryPopulation / 5 + 0.5)
	pPlayer:SetProperty("HSA_YYZ_GP_RATE", points)
	if creditManor and points > 0 then
		HSAFireworksPoints.Deposit(pPlayer, points)
	else
		HSAFireworksPoints.Flush(pPlayer)
	end
	UpdateOwnedNaturalWonders(playerID, pPlayer)
	for _, unit in pPlayer:GetUnits():Members() do SyncNaturalWonderCombat(playerID, unit) end
end

local pendingDianjingRespawn = {}
local handledDianjingDeath = {}
local dianjingCombat = {}

local function DianjingUnitKey(playerID, unitID)
	return tostring(playerID) .. ":" .. tostring(unitID)
end

local function FlushDianjingRespawn(key)
	local entry = pendingDianjingRespawn[key]
	if entry == nil then return end
	local _, live = FindUnit(entry.playerID, entry.unitID)
	if live and UnitPlot(SafeCall(function() return live:GetX() end), SafeCall(function() return live:GetY() end)) then return end
	pendingDianjingRespawn[key] = nil
	local pPlayer = Players[entry.playerID]
	if pPlayer == nil or SafeCall(function() return pPlayer:IsAlive() end, false) ~= true then return end
	local spawned = CreateMoliang(pPlayer, entry.x, entry.y, "点睛死亡重生", true)
	if spawned then
		spawned:SetProperty("HSA_DIANJING_RESPAWN_SPENT", 1)
		CacheMoliang(spawned)
	end
	Log("点睛重生: player=" .. tostring(entry.playerID) .. " deadUnit=" .. tostring(entry.unitID)
		.. " at " .. tostring(entry.x) .. "," .. tostring(entry.y)
		.. (spawned ~= nil and (" -> unit " .. spawned:GetID() .. " at " .. spawned:GetX() .. "," .. spawned:GetY()) or " (failed)"))
end

local function QueueDianjingRespawn(playerID, unitID, unit, warParticipant, reason)
	local key = DianjingUnitKey(playerID, unitID)
	if handledDianjingDeath[key] then return end
	local unitType = unit and SafeCall(function() return unit:GetType() end)
	if unitType ~= nil and unitType ~= UNIT_MOLIANG then return end
	if unit and SafeCall(function() return unit:GetProperty("HSA_SIGNOFF_USED") end) == 1 then return end
	local cache, gone = moliangCache[playerID], formationGone[playerID]
	local snap = cache and cache[unitID]
	local goneIndex
	-- A removed unit can still be returned by FindID after its experience and plot become unreadable.
	for i = #(gone or {}), 1, -1 do
		if gone[i].id == unitID then
			snap, goneIndex = snap or gone[i].snap, i
			break
		end
	end
	if (unit and unit:GetProperty("HSA_DIANJING_RESPAWN_SPENT") == 1)
		or (snap and (snap.signedOff or snap.respawnSpent)) then return end
	if not (warParticipant or HasPromo(unit, "DIANJING")
		or (snap and snap.promos.DIANJING)) then return end
	local x = unit and SafeCall(function() return unit:GetX() end)
	local y = unit and SafeCall(function() return unit:GetY() end)
	if not UnitPlot(x, y) and warParticipant then x, y = warParticipant.x, warParticipant.y end
	if not UnitPlot(x, y) and snap then x, y = snap.x, snap.y end
	if not UnitPlot(x, y) then
		Log("点睛重生: no last map tile for player " .. playerID .. " unit " .. unitID)
		return
	end
	handledDianjingDeath[key] = true
	if unit then pcall(function() unit:SetProperty("HSA_DIANJING_DEAD", 1) end) end
	if cache then cache[unitID] = nil end
	if goneIndex then table.remove(gone, goneIndex) end
	dianjingCombat[key] = nil
	pendingDianjingRespawn[key] = { playerID = playerID, unitID = unitID, x = x, y = y }
	Log("点睛重生: queued player=" .. playerID .. " unit=" .. unitID .. " via " .. reason)
	-- Wait for removal or playback so the original unit no longer occupies the tile.
end

local function FlushAllDianjingRespawns()
	-- Some combat effects remove a participant without emitting UnitKilledInCombat.
	-- Discard surviving participants at the end of playback so later disbanding cannot respawn them.
	for key, entry in pairs(dianjingCombat) do
		local _, unit = FindUnit(entry.playerID, entry.unitID)
		if unit == nil or SafeCall(function() return unit:IsDelayedDeath() end, false)
			or SafeCall(function() return unit:IsDead() end, false) then
			QueueDianjingRespawn(entry.playerID, entry.unitID, unit, entry, "combat playback")
		end
		dianjingCombat[key] = nil
	end
	local keys = {}
	for key in pairs(pendingDianjingRespawn) do table.insert(keys, key) end
	for _, key in ipairs(keys) do FlushDianjingRespawn(key) end
end

local function AdvanceMoliangPractice(unit, rank)
	local progress = NumericProperty(unit, "HSA_PRACTICE_XP")
	local currentRank = NumericProperty(unit, "HSA_PRACTICE_RANK")
	local cost = (5 + currentRank) * ModParameter("HSA_MOLIANG_PRACTICE_STEP", 15)
	if rank ~= currentRank or progress < cost or not HasPromo(unit, "DIANJING") then return false end
	unit:SetProperty("HSA_PRACTICE_RANK", currentRank + 1)
	unit:SetProperty("HSA_PRACTICE_XP", progress - cost)
	unit:SetProperty("HSA_CHARGES", NumericProperty(unit, "HSA_CHARGES") + 1)
	CacheMoliang(unit)
	Log("Moliang " .. unit:GetID() .. " practice " .. (currentRank + 1) .. " at " .. cost .. " XP, +1 build charge")
	return true
end

local function MoliangUnitDamage(target, amount)
	local remaining = target:GetMaxDamage() - target:GetDamage()
	if remaining <= 0 then return false end
	target:ChangeDamage(math.min(remaining, amount))
	return remaining > amount
end

local function MoliangDamageBonuses(qibi, dianjing, baseDamage)
	local floor = qibi and type(baseDamage) == "number" and math.max(0, 15 - baseDamage) or 0
	return floor, dianjing and 5 or 0
end

-- Session-only relay. Events.Combat belongs to gameplay and can be absent in UI.
-- Keep the last 32 impacts, including repeated attacks on the same plot.
local function QueueMoliangImpact(x, y, ranged, owner)
    local q = ExposedMembers and ExposedMembers.HSA_MoliangImpacts
    if not q or type(x) ~= "number" or type(y) ~= "number" then return end
    local seq = q.serial + 1
    q[(seq-1)%32+1] = {x=x, y=y, ranged=ranged == true, owner=owner}
    q.serial = seq
    Log("Moliang FX queued " .. seq .. (ranged and " combo" or " execution"))
end
if ExposedMembers then ExposedMembers.HSA_MoliangImpacts = {serial=0} end


local OnMoliangCombat
do
	local function ApplyAttackDamage(result, keys)
		local attacker = result[keys.ATTACKER]
		local defender = result[keys.DEFENDER]
		local from = attacker and attacker[keys.ID]
		local to = defender and defender[keys.ID]
		local baseDamage = defender and keys.DAMAGE_TO and defender[keys.DAMAGE_TO]
		if not from or not to or not ComponentType or (from.type and from.type ~= ComponentType.UNIT)
			or from.player == to.player then return end

		local _, unit = FindUnit(from.player, from.id)
		if IsMoliang(unit) then RecordMoliangAttack(unit, true) end
		local cached = moliangCache[from.player]
		local snapshot = cached and cached[from.id]
		if (unit and not IsMoliang(unit)) or (not unit and not snapshot) then return end
		local isUnit = to.type == nil or to.type == ComponentType.UNIT
		local pos = keys.LOCATION and (result[keys.LOCATION] or defender[keys.LOCATION])
		local kind = result[keys.COMBAT_TYPE]
		local ranged = kind == 784649805 or (kind ~= nil and CombatTypes and
			(kind == CombatTypes.RANGED or kind == CombatTypes.BOMBARD))
		if pos and type(pos.x) == "number" and type(pos.y) == "number" then
			if kind == nil and unit then
				ranged = Map.GetPlotDistance(unit:GetX(),unit:GetY(),pos.x,pos.y) > 1
			end
			QueueMoliangImpact(pos.x, pos.y, ranged, from.player)
		elseif isUnit then
			local _, victim = FindUnit(to.player,to.id)
			if victim then QueueMoliangImpact(victim:GetX(),victim:GetY(),ranged,from.player) end
		end
		local qibi = isUnit and (HasPromo(unit, "QIBI") or (snapshot and snapshot.promos.QIBI))
		local dianjing = HasPromo(unit, "DIANJING") or (snapshot and snapshot.promos.DIANJING)
		local shortfall, extra = MoliangDamageBonuses(qibi, dianjing, baseDamage)
		if shortfall == 0 and extra == 0 then return end

		local changeDamage
		if isUnit then
			-- Any unit can be the target. IsGoneUnit also rejects every unit that is not a 墨魉, so fix82
			-- skipped both bonuses against barbarian, city-state and civ units (measured in game, modinfo 100).
			local _, target = FindUnit(to.player, to.id)
			if not target or SafeCall(function() return target:IsDelayedDeath() end, false) == true then return end
			changeDamage = function(amount) return MoliangUnitDamage(target, amount) end
		elseif to.type == ComponentType.DISTRICT or to.type == ComponentType.CITY then
			local player = Players[to.player]
			if not player or not DefenseTypes then return end
			local districtID = to.id
			if to.type == ComponentType.CITY then
				local city = player:GetCities():FindID(to.id)
				if not city then return end
				districtID = city:GetDistrictID()
			end
			local district = player:GetDistricts():FindID(districtID)
			if not district then return end
			local garrison = DefenseTypes.DISTRICT_GARRISON
			changeDamage = function(amount)
				local remaining = district:GetMaxDamage(garrison) - district:GetDamage(garrison)
				if remaining <= 0 then return false end
				district:ChangeDamage(garrison, math.min(remaining, amount))
				return remaining > amount
			end
		end
		if not changeDamage then return end
		if shortfall > 0 then
			local survived = changeDamage(shortfall)
			Log("Moliang " .. from.id .. " First Stroke added up to " .. shortfall .. " damage")
			if not survived then return end
		end
		if extra > 0 then
			changeDamage(extra)
			Log("Moliang " .. from.id .. " Dotting the Eyes added up to " .. extra .. " damage")
		end
	end

	OnMoliangCombat = function(result)
		if not result or not CombatResultParameters then return end
		local keys = CombatResultParameters
		local ok, err = pcall(ApplyAttackDamage, result, keys)
		if not ok then Log("Moliang attack damage failed: " .. tostring(err)) end
		for _, paramKey in ipairs({ keys.ATTACKER, keys.DEFENDER }) do
			local side = result[paramKey]
			local info = side and side[keys.ID]
			if info and (not ComponentType or not info.type or info.type == ComponentType.UNIT)
				and type(info.player) == "number" and type(info.id) == "number" then
				local _, unit = FindUnit(info.player, info.id)
				local finalDmg = side[keys.FINAL_DAMAGE_TO]
				local maxDmg = side[keys.MAX_HIT_POINTS] or (unit and SafeCall(function() return unit:GetMaxDamage() end))
				local dead = (type(finalDmg) == "number" and type(maxDmg) == "number" and maxDmg > 0 and finalDmg >= maxDmg)
					or (unit and SafeCall(function() return unit:IsDead() end, false))
					or (unit and SafeCall(function() return unit:IsDelayedDeath() end, false))
				local key = DianjingUnitKey(info.player, info.id)
				if dead then
					QueueDianjingRespawn(info.player, info.id, unit, dianjingCombat[key], "combat result")
				elseif IsMoliang(unit) then
					if HasPromo(unit, "DIANJING") and unit:GetProperty("HSA_SIGNOFF_USED") ~= 1
						and unit:GetProperty("HSA_DIANJING_RESPAWN_SPENT") ~= 1 then
						dianjingCombat[key] = { playerID = info.player, unitID = info.id, x = unit:GetX(), y = unit:GetY() }
					end
					local earned = keys.EXPERIENCE_CHANGE and tonumber(side[keys.EXPERIENCE_CHANGE]) or 0
					local cap = ModParameter("EXPERIENCE_BARB_SOFT_CAP", 1)
					if earned > 0 and earned == cap then
						local otherSide = result[paramKey == keys.ATTACKER and keys.DEFENDER or keys.ATTACKER]
						local otherInfo = otherSide and otherSide[keys.ID]
						local otherPlayer = otherInfo and Players[otherInfo.player]
						local exp = unit:GetExperience()
						if otherPlayer and otherPlayer:IsBarbarian() and exp then
							-- GetLevel is UI-only in the installed game. The gameplay API exposes
							-- the triangular next-level threshold instead.
							local capLevel = ModParameter("EXPERIENCE_MAX_BARB_LEVEL", 2)
							local needed = SafeCall(function() return exp:GetExperienceForNextLevel() end, 0)
							local multiplier = ModParameter("EXPERIENCE_NEEDED_FOR_NEXT_LEVEL_MULTIPLIER", 5)
							if needed >= 3 * multiplier * capLevel * (capLevel + 1) / 2 then
								exp:ChangeExperience(earned)
								earned = earned * 2
							end
						end
					end
					if HasPromo(unit, "DIANJING") and unit:GetProperty("HSA_SIGNOFF_USED") ~= 1 then
						-- Native XP stops at a pending promotion. A survived fight is still
						-- worth at least one point toward the repeatable promotion.
						unit:SetProperty("HSA_PRACTICE_XP", NumericProperty(unit, "HSA_PRACTICE_XP") + math.max(1, earned))
						local owner = Players[info.player]
						if owner and not owner:IsHuman() then
							AdvanceMoliangPractice(unit, NumericProperty(unit, "HSA_PRACTICE_RANK"))
						end
						CacheMoliang(unit)
					end
				end
			end
		end
	end
end

local function OnUnitKilledInCombatRespawn(killedPlayerID, killedUnitID)
	if type(killedPlayerID) ~= "number" or type(killedUnitID) ~= "number" then return end
	local _, unit = FindUnit(killedPlayerID, killedUnitID)
	local entry = dianjingCombat[DianjingUnitKey(killedPlayerID, killedUnitID)]
	QueueDianjingRespawn(killedPlayerID, killedUnitID, unit, entry, "combat kill")
end

local SyncGeneralSource
do
	local generalUnitTypes
	local function IsGeneralSourceUnit(pUnit)
		if pUnit == nil or GameInfo.UnitAbilities["ABILITY_HSA_GENERAL_SOURCE"] == nil then return false end
		if generalUnitTypes == nil then
			generalUnitTypes = {}
			local function addType(t)
				local idx = t and RowIndex("Units", t)
				if idx ~= nil then generalUnitTypes[idx] = true end
			end
			addType("UNIT_GREAT_GENERAL")
			if GameInfo.GreatPersonClasses then
				for row in GameInfo.GreatPersonClasses() do
					if row.GreatPersonClassType == "GREAT_PERSON_CLASS_GENERAL" then addType(row.UnitType) end
				end
			end
			if GameInfo.TypeTags then
				for row in GameInfo.TypeTags() do
					if row.Tag == "CLASS_GREAT_GENERAL" or row.Tag == "CLASS_HSA_GENERAL_SOURCE" then addType(row.Type) end
				end
			end
		end
		local utype = SafeCall(function() return pUnit:GetType() end)
		return utype ~= nil and generalUnitTypes[utype] == true
	end
	SyncGeneralSource = function(pUnit)
		if IsGeneralSourceUnit(pUnit) then
			SetAbility(pUnit, "ABILITY_HSA_GENERAL_SOURCE", true)
		end
	end
end

local function SyncAllMoliang()
	for playerID = 0, 63 do
		local pPlayer = Players[playerID]
		local units = pPlayer and SafeCall(function() return pPlayer:IsAlive() end, false) and SafeCall(function() return pPlayer:GetUnits() end)
		if units then
			for _, pUnit in units:Members() do
				if IsMoliang(pUnit) then SyncMoliang(pUnit) end
			end
		end
	end
end

local function OnTurnStart(playerID)
	if not IsHongshan(playerID) then return end
	local pPlayer = Players[playerID]
	if not pPlayer or not SafeCall(function() return pPlayer:IsAlive() end, false) then return end
	local units = SafeCall(function() return pPlayer:GetUnits() end)
	if not units then return end
	local turn = Game.GetCurrentGameTurn()
	if pPlayer:GetProperty("HSA_LAST_TURN") == turn then return end
	pPlayer:SetProperty("HSA_LAST_TURN", turn)
	FlushAllDianjingRespawns()
	-- corps / armies still unmatched are settled, then every 墨魉 is cached as it is now
	ReconcileFormations(playerID, true)
	for _, pUnit in units:Members() do
		if IsMoliang(pUnit) then CacheMoliang(pUnit, true) end
	end
	RefundFreeMaintenance(pPlayer)

	for _, city in pPlayer:GetCities():Members() do
        ApplyWonderDiscount(city)
        ApplySignoffProduction(city)
        RetryFireworksLuxury(pPlayer, city)
    end
	SwapStartingWarriors(pPlayer)
	units = SafeCall(function() return pPlayer:GetUnits() end)
	if not units then return end
	for _, pUnit in units:Members() do
		if IsMoliang(pUnit) then SyncMoliang(pUnit) else SyncGeneralSource(pUnit) end
	end
	CheckDiscoveryGift(playerID)
	-- AI 落款 (2026-12-01): an error there must not keep the yields below from refreshing
	local ok, err = pcall(AISignoffToFinish, playerID, pPlayer)
	if not ok then Log("AI Sign Off (finish) failed: " .. tostring(err)) end
	AIRush(playerID, pPlayer)
	ok, err = pcall(AISignoffIdle, playerID, pPlayer)
	if not ok then Log("AI Sign Off (idle) failed: " .. tostring(err)) end
	HSAFireworksPoints.PassSettle(pPlayer)
	RefreshPlayer(playerID, pPlayer, true)
	if not pPlayer:IsHuman() then HSAFireworksPoints.RecruitAI(pPlayer) end
	-- 上一回合由界面端回传的完整产出已写进 HSA_PY_*；再请界面端刷新一次，
	-- 收到回传后会自动再记一遍空地快照（见 HSA_PlotYields）。
	RequestPlotYields(playerID)
end

local function OnPlayerTurnActivated(playerID, isFirstTime)
	OnTurnStart(playerID)
end

local function OnUnitAdded(playerID, unitID)
	local _, pUnit = FindUnit(playerID, unitID)
	local key = DianjingUnitKey(playerID, unitID)
	if pendingDianjingRespawn[key] == nil and pUnit ~= nil and pUnit:GetProperty("HSA_DIANJING_DEAD") ~= 1 then
		handledDianjingDeath[key] = nil
	end
	if IsMoliang(pUnit) then
		CacheMoliang(pUnit)
		ReconcileFormations(playerID)
		SyncMoliang(pUnit)
	else
		SyncGeneralSource(pUnit)
	end
end

local function OnUnitPromoted(playerID, unitID)
	local _, pUnit = FindUnit(playerID, unitID)
	if IsMoliang(pUnit) then SyncMoliang(pUnit) end
end

local function OnCityAddedToMap(playerID, cityID, x, y)
	if not IsHongshan(playerID) then return end
	local pPlayer = Players[playerID]
	if pPlayer == nil then return end
	local pCity = pPlayer:GetCities():FindID(cityID)
	if pCity == nil then return end
	RecordEmptyTiles(pCity)

	UpdateHousing(pCity)
	UpdateDistrictTiles(pCity)
	UpdateCityYields(pPlayer, pCity)
end

local function CheckNewGameWonderStart(excluded, selected, requireFresh)
    return HSAWonderStart.EnsureAllPlayers(requireFresh, {
        excluded = excluded,
        selected = selected,
        log = Log,
        onPlaced = function(playerID, player)
            discoveryTiles = nil
            HSAWonderStart.EnsureAstrologyBoost(player, playerID)
        end,
    })
end

-- A save retains the native trait modifier instances from its original ruleset.
-- Restore continuous HSA trait effects added since then, keeping every live instance once.
local function RestoreMissingTraitModifiers()
	if not GameEffects or not GameEffects.GetModifiers then return end
	local players = {}
	for playerID = 0, 63 do
		local player = Players[playerID]
		if player and player:IsAlive() then
			local civilization, leader = IsHongshan(playerID), HasSiAbility(playerID)
			if civilization or leader then
				players[playerID] = { player = player, civilization = civilization, leader = leader, present = {} }
			end
		end
	end
	if next(players) == nil then return end

	local traitByID = {}
	for row in GameInfo.TraitModifiers() do
		if row.ModifierId:sub(1, 4) == "HSA_" then
			if row.TraitType == "TRAIT_CIVILIZATION_HONGSHAN_ACADEMY" then
				traitByID[row.ModifierId] = "civilization"
			elseif row.TraitType == "TRAIT_LEADER_HONGSHAN_SI" then
				traitByID[row.ModifierId] = "leader"
			end
		end
	end
	local instances = GameEffects.GetModifiers()
	if not instances then return end
	for _, instance in ipairs(instances) do
		local definition = GameEffects.GetModifierDefinition(instance)
		if definition and traitByID[definition.Id] then
			local owner = GameEffects.GetModifierOwner(instance)
			local entry = owner and players[GameEffects.GetObjectsPlayerId(owner)]
			if entry then entry.present[definition.Id] = true end
		end
	end
	for _, entry in pairs(players) do
		local added = 0
		for id, trait in pairs(traitByID) do
			local modifier = GameInfo.Modifiers[id]
			if entry[trait] and not entry.present[id] and modifier
				and modifier.RunOnce ~= true and modifier.RunOnce ~= 1
				and modifier.Permanent ~= true and modifier.Permanent ~= 1 then
				local instance = SafeCall(function() return entry.player:AttachModifierByID(id) end)
				if type(instance) == "number" and instance >= 0 then
					added = added + 1
				else
					Log("could not restore trait modifier " .. id)
				end
			end
		end
		if added > 0 then
			Log("restored " .. added .. " trait modifiers on load for player " .. entry.player:GetID())
		end
	end
end

local function OnLoadScreenClose()
	RestoreMissingTraitModifiers()
	local savedRanges
    local turn = tonumber(SafeCall(function() return GameConfiguration.GetStartTurn() end, 1))
    local isSave = SafeCall(function() return GameConfiguration.IsSavedGame() end)
    if turn == Game.GetCurrentGameTurn() and isSave ~= true and isSave ~= 1 then
        local selected = SafeCall(function() return HSAWonderStart.Selection("START_NATURAL_WONDERS") end)
        local excluded = SafeCall(function() return HSAWonderStart.Selection("EXCLUDE_NATURAL_WONDERS") end)
        -- Some gameplay contexts cannot read IsSavedGame. The opening-unit marker
        -- persists on first-turn saves and is set immediately after this check.
        if selected ~= nil and excluded ~= nil then CheckNewGameWonderStart(excluded, selected, true) end
    end
	for playerID = 0, 63 do
		local pPlayer = Players[playerID]
		local units
		if pPlayer and SafeCall(function() return pPlayer:IsAlive() end, false) and IsHongshan(playerID)
			and SafeCall(function() return pPlayer:GetUnits() end) then
			SwapStartingWarriors(pPlayer)
			units = SafeCall(function() return pPlayer:GetUnits() end)
		end
		if units then
			-- fix98: an old save kept asking its old price (T48: 220 = 160 + 60) until this
			Log("player " .. playerID .. ": the next Moliang costs " .. tostring(MoliangCost(pPlayer)) .. " after loading")
			for _, pUnit in units:Members() do
				if IsMoliang(pUnit) then
					savedRanges = savedRanges or SavedRangeSources()
					CacheMoliang(pUnit, true)
					SyncMoliang(pUnit, savedRanges)
				else
					SyncGeneralSource(pUnit)
				end
			end
			CheckDiscoveryGift(playerID)
			for _, city in pPlayer:GetCities():Members() do ApplyWonderDiscount(city) end
			HSAFireworksPoints.PassSettle(pPlayer)
			RefreshPlayer(playerID, pPlayer)
		end
	end
end

local function AddHandler(event, name, fn)
	if event ~= nil and event[name] ~= nil then
		event[name].Add(fn)
	else
		Log("event " .. name .. " not available")
	end
end

AddHandler(Events, "UnitMoveComplete", function(playerID, unitID)
    CheckDiscoveryGift(playerID)
    local _, unit = FindUnit(playerID, unitID)
    if IsMoliang(unit) then
        if FormationUnsettled(unit) then ReconcileFormations(playerID) end
        CacheMoliang(unit)
    end
    if HasSiAbility(playerID) then SyncNaturalWonderCombat(playerID, unit) end
end)
-- fix85: a teleport (转移到另一座城市, UnitManager.PlaceUnit) raises UnitTeleported, not
-- UnitMoveComplete. The cache kept the tile the 墨魉 left, and a 点睛 墨魉 that died before its
-- next move came back there (in-game self-test, turn 4: died at 59,43, came back at 58,37).
AddHandler(Events, "UnitTeleported", function(playerID, unitID)
    local _, unit = FindUnit(playerID, unitID)
    if IsMoliang(unit) then CacheMoliang(unit) end
end)
-- A tile changing hands can bring a natural wonder in or take one away: refresh the copied unit abilities at once instead of at the next turn.
AddHandler(Events, "CityTileOwnershipChanged", function()
	for playerID = 0, 63 do
		local pPlayer = Players[playerID]
		if pPlayer ~= nil and IsHongshan(playerID) and SafeCall(function() return pPlayer:IsAlive() end, false) == true then
			UpdateOwnedNaturalWonders(playerID, pPlayer)
			for _, unit in pPlayer:GetUnits():Members() do SyncNaturalWonderCombat(playerID, unit) end
		end
	end
end)
AddHandler(Events, "CityAddedToMap", CheckDiscoveryGift)
AddHandler(Events, "UnitAddedToMap", CheckDiscoveryGift)
AddHandler(Events, "CityProductionChanged", OnWonderOrderChanged)
AddHandler(GameEvents, "CityProductionChanged", OnWonderOrderChanged)
AddHandler(Events, "CityProductionUpdated", OnWonderOrderChanged)
AddHandler(Events, "PlayerTurnActivated", OnPlayerTurnActivated)
AddHandler(GameEvents, "PlayerTurnStarted", OnTurnStart)
AddHandler(GameEvents, "HSA_MoliangRush", OnRushRequest)
AddHandler(GameEvents, "HSA_MoliangSignoff", OnSignoffRequest)
AddHandler(GameEvents, "HSA_MoliangAirStrike", function(playerID, params)
	if type(params) ~= "table" or params.Turn ~= Game.GetCurrentGameTurn() then return end
	local player, unit = FindUnit(playerID, params.UnitID)
	if not player or not player:IsTurnActive() or not IsMoliang(unit) or IsGoneUnit(unit)
		or unit:GetProperty("HSA_SIGNOFF_USED") == 1 or not HSAMoliangAir.CanFire(unit) then return end
	local moves = unit:GetMovesRemaining()
	local revision = NumericProperty(unit, "HSA_AIR_STRIKE_REV")
	if params.Moves ~= moves or params.Revision ~= revision then return end
	local _, target = FindUnit(params.TargetOwner, params.TargetID)
	local visibility = PlayersVisibility and PlayersVisibility[playerID]
	if not target or not visibility then return end
	local plot = HSAMoliangAir.TargetPlot(unit, target, player:GetDiplomacy(), visibility)
	if not plot or params.PlotID ~= plot:GetIndex() then return end

	-- Use the stock ranged forecast when it can evaluate the explicit aircraft target.
	local baseDamage = SafeCall(function()
		local ranged = CombatTypes and CombatTypes.RANGED or 784649805
		local result = CombatManager.SimulateAttackVersus(unit:GetComponentID(), target:GetComponentID(), ranged)
		local defender = result and result[CombatResultParameters.DEFENDER]
		local info = defender and defender[CombatResultParameters.ID]
		if info and (info.id ~= target:GetID() or info.player ~= target:GetOwner()) then return end
		return defender and defender[CombatResultParameters.DAMAGE_TO]
	end)
	if type(baseDamage) ~= "number" or baseDamage < 1 then
		local delta = math.max(-120, math.min(120, unit:GetRangedCombat() - target:GetCombat()))
		baseDamage = math.max(1, math.floor(30 * math.exp(delta * 0.04) + 0.5))
	end
	local dianjing = HasPromo(unit, "DIANJING")
	local floor, extra = MoliangDamageBonuses(HasPromo(unit, "QIBI"), dianjing, baseDamage)
	local left = dianjing and math.max(0, moves - 1) or 0
	if not pcall(UnitManager.ChangeMovesRemaining, unit, left - moves) or unit:GetMovesRemaining() >= moves then return end
	RecordMoliangAttack(unit)
	SetProp(unit, "HSA_AIR_IMPACT", plot:GetIndex())
	unit:SetProperty("HSA_AIR_STRIKE_REV", revision + 1)
	QueueMoliangImpact(plot:GetX(), plot:GetY(), true, playerID)
	if MoliangUnitDamage(target, baseDamage + floor) and extra > 0 then MoliangUnitDamage(target, extra) end
	if dianjing then
		unit:SetProperty("HSA_PRACTICE_XP", NumericProperty(unit, "HSA_PRACTICE_XP") + 1)
		CacheMoliang(unit)
	end
	Log("Moliang " .. unit:GetID() .. " air strike: " .. baseDamage .. " +" .. floor .. " +" .. extra)
end)
AddHandler(GameEvents, "HSA_MoliangPractice", function(playerID, params)
	if type(params) ~= "table" or params.Turn ~= Game.GetCurrentGameTurn() then return end
	local player, unit = FindUnit(playerID, params.UnitID)
	if not player or not player:IsTurnActive() or not IsMoliang(unit) or IsGoneUnit(unit)
		or unit:GetProperty("HSA_SIGNOFF_USED") == 1 or FormationUnsettled(unit) then return end
	AdvanceMoliangPractice(unit, params.Rank)
end)
-- corps / army: match a 墨魉 that grew with the one it took in (see ReconcileFormations).
-- GameEvents.UnitCommandStarted, used up to v0.6.28, is not a game event: GameEvents takes any
-- name without complaint and such an event never fires, so the charges were never merged.
local function OnMoliangFormationEvent(playerID, unitID)
	if type(playerID) == "number" and type(unitID) == "number" then
		FlushDianjingRespawn(DianjingUnitKey(playerID, unitID))
	end
	if type(playerID) == "number" and moliangCache[playerID] ~= nil then ReconcileFormations(playerID) end
end
AddHandler(Events, "Combat", OnMoliangCombat)
AddHandler(Events, "UnitKilledInCombat", OnUnitKilledInCombatRespawn)
AddHandler(Events, "UnitDamageChanged", function(playerID, unitID, damage)
	if type(damage) ~= "number" or damage <= 0 then return end
	local cache = moliangCache[playerID]
	local snap = cache and cache[unitID]
	if not snap or not snap.promos.DIANJING then return end
	local _, unit = FindUnit(playerID, unitID)
	local maxDamage = unit and SafeCall(function() return unit:GetMaxDamage() end) or snap.maxDamage
	if maxDamage and damage >= maxDamage then
		QueueDianjingRespawn(playerID, unitID, unit, nil, "lethal damage")
	end
end)
AddHandler(Events, "GameEraChanged", SyncAllMoliang)
for _, name in ipairs({ "UnitRemovedFromMap", "UnitFormCorps", "UnitFormArmy", "UnitFormationChanged", "UnitOperationSegmentComplete" }) do
	AddHandler(Events, name, OnMoliangFormationEvent)
	if name ~= "UnitOperationSegmentComplete" then AddHandler(GameEvents, name, OnMoliangFormationEvent) end
end
do
	local changedPlots = {}
	local function TrackChangedPlot(x, y)
		local plot = Map.GetPlot(x, y)
		if plot and HasSiAbility(plot:GetOwner()) then changedPlots[plot:GetIndex()] = plot end
	end
	AddHandler(Events, "FeatureRemovedFromMap", TrackChangedPlot)
	AddHandler(Events, "ResourceRemovedFromMap", TrackChangedPlot)
	AddHandler(Events, "ResourceAddedToMap", TrackChangedPlot)
	AddHandler(Events, "GameCoreEventPlaybackComplete", function()
		local changed = changedPlots
		changedPlots = {}
		for _, plot in pairs(changed) do
			local city = Cities.GetPlotPurchaseCity(plot)
			if city then
				local wonder = WonderOnPlot(plot, city)
				local district = plot:GetDistrictType()
				if wonder then
					RestoreConstructionContents(plot, city, "wonder:" .. wonder, IsCompletedWonder(plot, wonder, city), false)
				elseif district == nil or district < 0 then
					RecordEmptyTile(plot, city)
				elseif district ~= CITY_CENTER and district ~= WONDER_DIST then
					local site = SafeCall(function() return CityManager.GetDistrictAt(plot) end)
					if site then
						RestoreConstructionContents(plot, city, "district:" .. site:GetID(), IsDistrictComplete(site), false)
					end
				end
			end
		end
	end)
end
AddHandler(Events, "GameCoreEventPlaybackComplete", function()
	FlushAllDianjingRespawns()
	for playerID in pairs(moliangCache) do ReconcileFormations(playerID) end
end)
AddHandler(GameEvents, "BuildingConstructed", OnWorldWonderConstructed)
-- Another player finished the wonder holding a Si player's first-wonder discount: release it.
AddHandler(GameEvents, "BuildingConstructed", function(playerID, cityID, buildingID)
	local row = GameInfo.Buildings[buildingID]
	if not IsWorldWonder(row) then return end
	for id = 0, 63 do
		local player = Players[id]
		if id ~= playerID and player ~= nil and HasSiAbility(id) and not FirstWonderDone(player)
			and ReservedFirstWonder(player) == row.BuildingType then
			ReleaseFirstWonder(player, row.BuildingType)
		end
	end
end)
-- Award the Pyramids bonus as soon as construction completes. Unit creation,
-- promotion, turn start and load still reconcile units that qualify later.
AddHandler(GameEvents, "BuildingConstructed", function(playerID, cityID, buildingID)
	if PYRAMIDS == nil or buildingID ~= PYRAMIDS or not IsHongshan(playerID) then return end
	local player = Players[playerID]
	if player == nil then return end
	for _, unit in player:GetUnits():Members() do
		if IsMoliang(unit) then SyncMoliang(unit) end
	end
end)
-- Refresh eligible empty tiles for construction placed on the same turn as the wonder finishes.
AddHandler(GameEvents, "BuildingConstructed", function(playerID, cityID, buildingID)
	if not IsHongshan(playerID) or not IsWorldWonder(GameInfo.Buildings[buildingID]) then return end
	local player = Players[playerID]
	if player == nil then return end
	for _, city in player:GetCities():Members() do
		RecordEmptyTiles(city)
		UpdateHousing(city)
		UpdateDistrictTiles(city)
		UpdateCityYields(player, city)
	end
	-- 奇观给地块的加成只有界面端读得到：请界面端回传，稍后再刷一遍快照
	RequestPlotYields(playerID)
end)
AddHandler(GameEvents, "HSA_CheckNewGameWonderStart", function(requester, params)
    local sender = Players[requester]
    local turn = Game.GetCurrentGameTurn()
    local isSave = SafeCall(function() return GameConfiguration.IsSavedGame() end)
    if not sender or not sender:IsHuman() or type(params) ~= "table"
        or tonumber(params.StartTurn) ~= turn
        or turn ~= tonumber(SafeCall(function() return GameConfiguration.GetStartTurn() end, turn))
        or isSave == true or isSave == 1 then return end
    CheckNewGameWonderStart(params.Excluded, params.Selected)
end)

AddHandler(GameEvents, "HSA_PlotYields", function(playerID, params)
	if type(params) ~= "table" or not IsHongshan(playerID) then return end
	local data = params.Data
	if type(data) ~= "string" then return end
	for part in string.gmatch(data, "[^;]+") do
		local index, values = part:match("^(%d+):(.*)$")
		local plot = index and Map.GetPlotByIndex(tonumber(index))
		-- 只收回传玩家自己的地块
		if plot ~= nil and plot:GetOwner() == playerID then
			local n = 1
			for v in string.gmatch(values, "[^,]+") do
				local entry = YIELD_LIST[n]
				if entry ~= nil then SetProp(plot, "HSA_PY_" .. entry[1], tonumber(v) or 0) end
				n = n + 1
			end
		end
	end
	local pPlayer = Players[playerID]
	if pPlayer ~= nil then RefreshPlayer(playerID, pPlayer) end
end)
AddHandler(Events, "DistrictAddedToMap", function(playerID, districtID, cityID, x, y, districtType)
	if not HasSiAbility(playerID) or districtType == CITY_CENTER or districtType == WONDER_DIST then return end
	local city = Players[playerID]:GetCities():FindID(cityID)
	if city then
		local plot = Map.GetPlot(x, y)
		RestoreConstructionContents(plot, city, "district:" .. districtID, false, true)
	end
end)
AddHandler(Events, "DistrictBuildProgressChanged", function(playerID, _, cityID, _, _, districtType, _, _, progress)
	if progress ~= 100 or districtType == CITY_CENTER or districtType == WONDER_DIST then return end
	OnCityAddedToMap(playerID, cityID)
end)
AddHandler(Events, "CityProjectCompleted", OnProjectCompleted)
AddHandler(GameEvents, "HSA_CreditFireworksPoints", OnCreditFireworksPoints)
AddHandler(GameEvents, "HSA_RecruitWithSharedPoints", function(playerID, params)
	local player = Players[playerID]
	if not player or not IsHongshan(playerID) or not player:IsTurnActive() or type(params) ~= "table" then return end
	local individual = params.Individual
	if type(individual) ~= "number" or individual < 0 or individual % 1 ~= 0 then return end
	HSAFireworksPoints.Recruit(player, individual)
end)
-- 放弃 spends the shared points first: the Great People screen sends HSA_PassPrepare, the engine's
-- REJECT_GREAT_PERSON and HSA_PassSettle together (HSAFireworksPoints.RequestPass).
AddHandler(GameEvents, "HSA_PassPrepare", function(playerID, params)
	local player = Players[playerID]
	if not player or not IsHongshan(playerID) or not player:IsTurnActive() or type(params) ~= "table" then return end
	local individual = params.Individual
	if type(individual) ~= "number" or individual < 0 or individual % 1 ~= 0 then return end
	HSAFireworksPoints.PassPrepare(player, individual)
end)
AddHandler(GameEvents, "HSA_PassSettle", function(playerID)
	local player = Players[playerID]
	if player and IsHongshan(playerID) then HSAFireworksPoints.PassSettle(player) end
end)
AddHandler(Events, "UnitAddedToMap", OnUnitAdded)
AddHandler(Events, "UnitPromoted", OnUnitPromoted)
AddHandler(Events, "CityAddedToMap", OnCityAddedToMap)
if LuaEvents then
	AddHandler(LuaEvents, "NewGameInitialized", function()
		local selected = SafeCall(function() return HSAWonderStart.Selection("START_NATURAL_WONDERS") end)
		local excluded = SafeCall(function() return HSAWonderStart.Selection("EXCLUDE_NATURAL_WONDERS") end)
		if selected ~= nil and excluded ~= nil then CheckNewGameWonderStart(excluded, selected, false) end
	end)
end
AddHandler(Events, "LoadScreenClose", OnLoadScreenClose)

-- Count sources by tile, then encode the count with distinct combat modifiers: +2 strength
-- (ABILITY_HSA_DUST_<bit>) and, since modinfo 82, +1 movement (ABILITY_HSA_DUST_MOVE_<bit>) per
-- source. Each source also heals 5 at turn start, including a 涤尘 unit's own aura.
do
    local eligible = {}
    if GameInfo.TypeTags and GameInfo.Units then
        for tag in GameInfo.TypeTags() do
            if tag.Tag == "CLASS_HSA_DUST_RECIPIENT" and tag.Type then
                local index = RowIndex("Units", tag.Type)
                if index ~= nil then eligible[index] = true end
            end
        end
    end
    local abilities = {}
    for _, prefix in ipairs({"ABILITY_HSA_DUST_", "ABILITY_HSA_DUST_MOVE_"}) do
        for _, weight in ipairs({1,2,4,8,16,32,64,128}) do
            local name = prefix .. weight
            if GameInfo.UnitAbilities and GameInfo.UnitAbilities[name] then
                table.insert(abilities, {weight = weight, name = name})
            end
        end
    end

    local function countSources(units, counts, recipients)
        for _, unit in units:Members() do
            local kind = unit and unit:GetType()
            local source = kind ~= nil and kind == UNIT_MOLIANG and HasPromo(unit, "DICHEN")
            if source or eligible[kind] then
                local x, y = unit:GetX(), unit:GetY()
                if type(x) == "number" and type(y) == "number" and x >= 0 and y >= 0 then
                    if source then
                        for direction = 0, 5 do
                            local tile = Map.GetAdjacentPlot(x, y, direction)
                            local index = tile and tile:GetIndex()
                            if index ~= nil then counts[index] = (counts[index] or 0) + 1 end
                        end
                    end
                    if eligible[kind] then
                        local tile = Map.GetPlot(x, y)
                        local index = tile and tile:GetIndex()
                        if index ~= nil then
                            table.insert(recipients, {unit = unit, index = index, own = source and 1 or 0})
                        end
                    end
                end
            end
        end
    end

    local function applyCount(unit, n)
        if n == 0 and not unit:GetProperty("HSA_DUST_COUNT") then return end
        local complete = true
        for _, ability in ipairs(abilities) do
            local on = math.floor(n / ability.weight) % 2 == 1
            if SetAbility(unit, ability.name, on) == nil then complete = false end
        end
        -- Keep the cleanup marker if a component disappeared partway through removal.
        if n > 0 or complete then
            unit:SetProperty("HSA_DUST_COUNT", n > 0 and n or nil)
        end
    end

    local function refresh(owner, heal)
        if type(owner) ~= "number" or owner < 0 or owner > 63 or owner % 1 ~= 0 then return end
        local player = Players[owner]
        if not player or not SafeCall(function() return player:IsAlive() end, false) then return end
        local units = SafeCall(function() return player:GetUnits() end)
        if not units then return end
        local counts, recipients = {}, {}
        -- If enumeration fails, never apply a partial source count.
        if not pcall(countSources, units, counts, recipients) then return end
        for _, recipient in ipairs(recipients) do
            local unit = recipient.unit
            local n = (counts[recipient.index] or 0) + recipient.own
            pcall(applyCount, unit, n)
            if heal and n > 0 then
                local turn = Game.GetCurrentGameTurn()
                if unit:GetProperty("HSA_DUST_HEAL_TURN") ~= turn then
                    local damage = unit:GetDamage()
                    if damage > 0 then unit:ChangeDamage(-math.min(damage, 5 * n)) end
                    unit:SetProperty("HSA_DUST_HEAL_TURN", turn)
                end
            end
        end
    end
    AddHandler(Events, "UnitMoveComplete", function(playerID, unitID, x, y) refresh(playerID) end)
    AddHandler(Events, "UnitAddedToMap", function(playerID, unitID, x, y) refresh(playerID) end)
    AddHandler(Events, "UnitRemovedFromMap", function(playerID, unitID) refresh(playerID) end)
    AddHandler(Events, "UnitPromoted", function(playerID, unitID, promotion) refresh(playerID) end)
    AddHandler(Events, "UnitFormationChanged", function(playerID1, unitID1, playerID2, unitID2)
        refresh(playerID1)
    end)
    AddHandler(Events, "UnitFormCorps", function(playerID, unitID) refresh(playerID) end)
    AddHandler(Events, "UnitFormArmy", function(playerID, unitID) refresh(playerID) end)
    AddHandler(Events, "PlayerTurnActivated", function(playerID) refresh(playerID) end)
    AddHandler(GameEvents, "PlayerTurnStarted", function(playerID) refresh(playerID, true) end)
    AddHandler(Events, "LoadScreenClose", function()
        for owner = 0, 63 do refresh(owner) end
    end)
end

-- Charge confirmed ranged combat immediately. A queued or cancelled order costs nothing.
do
    local operations = {}
    local lastMoves = {}
    local lastPlot = {}      -- the tile where lastMoves was taken (2026-12-01)
    local meleeTarget = {}   -- moves a 点睛 melee attack should leave, watched for a late fraction (2026-12-01)
    local rangeRow = GameInfo.UnitOperations and GameInfo.UnitOperations["UNITOPERATION_RANGE_ATTACK"]
    local noRangedMoves = "ABILITY_HSA_MOLIANG_NO_RANGED_MOVES"
    local function key(owner,id) return tostring(owner) .. ":" .. tostring(id) end
    local function trace(event, owner, id, detail)
        print("[HSA fix11] " .. event .. " player=" .. tostring(owner) .. " unit=" .. tostring(id) .. " " .. detail)
    end
    local function movesRemaining(unit)
        local moves = SafeCall(function() return unit:GetMovesRemaining() end)
        if type(moves) == "number" then return moves end
    end
    local function syncRangedAvailability(unit, moves)
        if moves ~= nil and GameInfo.UnitAbilities[noRangedMoves] then
            SetAbility(unit, noRangedMoves, moves <= 0)
        end
    end
    local function plotIndex(unit)
        return SafeCall(function() return Map.GetPlot(unit:GetX(), unit:GetY()):GetIndex() end)
    end
    local function changeMoves(unit, delta)
        return delta == 0 or pcall(function() UnitManager.ChangeMovesRemaining(unit, delta) end)
    end
    -- A 2026-12-01 test read 4 -> 0.25 for a 点睛 melee attack from the next tile: by Combat the
    -- baseline had already dropped to the moves left after the game took the attack's Movement,
    -- most likely through UnitMoveComplete on the attacker's own tile. Such an event keeps the
    -- baseline; a move to another tile, a new unit or a promotion still takes a new one.
    local function recordMoves(owner, id, event)
        local _, unit = FindUnit(owner, id)
        local k = key(owner, id)
        if IsGoneUnit(unit) then lastMoves[k] = nil; lastPlot[k] = nil; return end
        if not IsMoliang(unit) then return end
        local moves, plot = movesRemaining(unit), plotIndex(unit)
        syncRangedAvailability(unit, moves)
        if event == "UnitMoveComplete" and plot ~= nil and plot == lastPlot[k] and lastMoves[k] ~= nil then
            if moves ~= lastMoves[k] then
                trace("MoveComplete", owner, id, "same tile, baseline " .. tostring(lastMoves[k]) .. " kept, moves=" .. tostring(moves))
            end
            return
        end
        lastMoves[k], lastPlot[k] = moves, plot
    end
    -- A mid-turn promotion can leave the engine at the old one-attack budget.
    -- Restore only an undersized native pool. The authoritative shared tally
    -- still includes everything already spent this turn, even before promotion.
    local pendingChecks = {}
    local function checkAttacks(owner, id, event)
        local player, unit = FindUnit(owner, id)
        if not player or not player:IsTurnActive() or not IsMoliang(unit) or IsGoneUnit(unit)
            or not HasPromo(unit, "DIANJING") then return end
        local turn = Game.GetCurrentGameTurn()
        local used = HSAMoliangAir.AttacksUsed(unit, turn)
        local moves = movesRemaining(unit)
        local remaining = SafeCall(function() return unit:GetAttacksRemaining() end)
        local needed = HSAMoliangAir.AttackLimit - used
        if event ~= "Playback" then
            trace("Attacks", owner, id, event .. " native=" .. tostring(remaining)
                .. " used=" .. used .. " moves=" .. tostring(moves))
        end
        if not moves or moves <= 0 or needed <= 0 or type(remaining) ~= "number"
            or remaining < 0 or remaining >= needed or not UnitManager.RestoreUnitAttacks then return end
        if event == "Combat" and used == 0 then return end
        if SafeCall(function() return unit:IsEmbarked() end, false) then return end
        local ok = pcall(UnitManager.RestoreUnitAttacks, unit)
        local after = SafeCall(function() return unit:GetAttacksRemaining() end)
        if ok and used > 0 and after == HSAMoliangAir.AttackLimit then
            -- Our own refill must not be mistaken for an external full reset.
            unit:SetProperty("HSA_NATIVE_TOPUP_TURN", turn)
        end
        trace("TopUp", owner, id, event .. " native=" .. remaining .. "->" .. tostring(after) .. " used=" .. used)
    end
    local function verifyAttacks(owner, id, event)
        pendingChecks[key(owner,id)] = {owner, id, Game.GetCurrentGameTurn()}
        checkAttacks(owner, id, event)
    end
    -- Promotion modifiers and the engine's attack debit can settle after the event.
    AddHandler(Events, "GameCoreEventPlaybackComplete", function()
        if not next(pendingChecks) then return end
        local checks = pendingChecks
        pendingChecks = {}
        for _, entry in pairs(checks) do
            if entry[3] == Game.GetCurrentGameTurn() then checkAttacks(entry[1], entry[2], "Playback") end
        end
    end)
    -- RestoreMovement and RestoreUnitAttacks may run in separate calls. Inspect the
    -- final engine state after playback. Never grant movement or native attacks here.
    AddHandler(GameEvents, "HSA_MoliangRestored", function(owner, params)
        local turn = Game.GetCurrentGameTurn()
        if type(params) ~= "table" or params.Turn ~= turn then return end
        local id = params.UnitID
        local player, unit = FindUnit(owner, id)
        if not player or not player:IsTurnActive() or not IsMoliang(unit) or IsGoneUnit(unit) then return end
        local moves = movesRemaining(unit)
        local used = HSAMoliangAir.AttacksUsed(unit, turn)
        if not moves or moves <= 0 or moves ~= params.Moves or used ~= params.Used then return end
        local k = key(owner, id)
        operations[k], meleeTarget[k] = nil, nil
        recordMoves(owner, id, "Restored")
        if used == 0 or not HasPromo(unit, "DIANJING") then return end
        local remaining = SafeCall(function() return unit:GetAttacksRemaining() end)
        if remaining ~= HSAMoliangAir.AttackLimit or unit:GetProperty("HSA_NATIVE_TOPUP_TURN") == turn then return end
        local spent = unit:GetProperty("HSA_NATIVE_SPENT")
        -- A pre-113 counter above the cap can only come from repeated native attacks.
        if spent == nil and used > HSAMoliangAir.AttackLimit then spent = used end
        if not spent or spent <= 0 then return end
        local left = math.max(0, used - spent)
        unit:SetProperty("HSA_NATIVE_SPENT", 0)
        unit:SetProperty("HSA_ATTACKS_USED", left)
        SetAbility(unit, "ABILITY_HSA_MOLIANG_ATTACK_LIMIT", left >= HSAMoliangAir.AttackLimit)
        CacheMoliang(unit)
        trace("Restored", owner, id, "moves=" .. moves .. " native=" .. remaining .. " used=" .. used .. "->" .. left)
    end)
    -- After a 逍遥 or 点睛 melee attack the game may still hand back a fraction of the attack's Movement
    -- (the 0.25 above). Only such a fraction is taken back: this never adds Movement, and moves a
    -- whole point or more above the target (a restore) are left alone and end the watch.
    local function settleMelee(owner, id, event)
        local k = key(owner, id)
        local target = meleeTarget[k]
        if target == nil then return end
        local _, unit = FindUnit(owner, id)
        if IsGoneUnit(unit) or not IsMoliang(unit) then meleeTarget[k] = nil; return end
        local current = movesRemaining(unit)
        if current == nil or current <= target then return end
        meleeTarget[k] = nil
        if current >= target + 1 then return end
        if changeMoves(unit, target - current) then
            lastMoves[k] = movesRemaining(unit)
            trace("MeleeSettle", owner, id, event .. " moves " .. tostring(current) .. " -> " .. tostring(lastMoves[k]))
        end
    end
    local function refreshMoves(owner, loading)
        if type(owner) ~= "number" or owner < 0 or owner > 63 or owner % 1 ~= 0 then return end
        local player = Players[owner]
        local units = player and SafeCall(function() return player:IsAlive() end, false) and SafeCall(function() return player:GetUnits() end)
        if not units then return end
        for _, unit in units:Members() do
            if IsMoliang(unit) then
                local k = key(owner, unit:GetID())
                local moves = movesRemaining(unit)
                lastMoves[k], lastPlot[k], meleeTarget[k] = moves, plotIndex(unit), nil
                syncRangedAvailability(unit, moves)
                if loading and HasPromo(unit, "DIANJING") then checkAttacks(owner, unit:GetID(), "Load") end
            end
        end
    end
    AddHandler(Events, "UnitOperationStarted", function(owner,id,operationID)
        local _, unit = FindUnit(owner,id)
        local k = key(owner,id)
        if not IsMoliang(unit) then operations[k] = nil; return end
        CacheMoliang(unit)
        local before = movesRemaining(unit)
        if before == nil then operations[k] = nil; return end
        local ranged = operationID ~= nil and (
            (rangeRow and (operationID == rangeRow.Index or operationID == rangeRow.Hash))
            or (UnitOperationTypes and operationID == UnitOperationTypes.RANGE_ATTACK))
        operations[k] = { before = before, ranged = ranged }
        lastMoves[k], lastPlot[k] = before, plotIndex(unit)
        trace("Started", owner, id, "op=" .. tostring(operationID) .. " ranged=" .. tostring(ranged) .. " moves=" .. before)
    end)
    local function attackerIDs(result)
        local attacker = result[CombatResultParameters.ATTACKER]
        local info = attacker and attacker[CombatResultParameters.ID]
        if not info or (ComponentType and info.type and info.type ~= ComponentType.UNIT) then return end
        return info.player, info.id, result[CombatResultParameters.COMBAT_TYPE]
    end
    AddHandler(Events, "Combat", function(result)
        if not result or not CombatResultParameters then return end
        local ok, owner, id, kind = pcall(attackerIDs, result)
        if not ok or type(owner) ~= "number" or type(id) ~= "number" then return end
        local _, unit = FindUnit(owner,id)
        if not IsMoliang(unit) or IsGoneUnit(unit) then return end
        local k = key(owner,id)
        meleeTarget[k] = nil   -- a new attack ends the watch on the last one
        local dianjing = HasPromo(unit, "DIANJING")
        local op = operations[k]
        local before = (op and op.before) or lastMoves[k]
        local ranged = kind == 784649805 or (op and op.ranged) or (kind ~= nil and CombatTypes and
            (kind == CombatTypes.RANGED or kind == CombatTypes.BOMBARD))
        local current = movesRemaining(unit)
        if current == nil then return end
        trace("Combat", owner, id, "kind=" .. tostring(kind) .. " types=" .. type(CombatTypes) .. " baseline=" .. tostring(before) .. " moves=" .. current)
        if ranged then
            -- Some ranged attacks reach Combat without a UnitOperationStarted event.
            -- The engine can already have spent all movement, so use the cached pre-attack value.
            local rangedBefore = (op and op.ranged and op.before) or lastMoves[k]
            if rangedBefore == nil or rangedBefore <= 0 then rangedBefore = current end
            local target = math.max(0, rangedBefore - 1)
            -- Units without 点睛 keep higher movement costs charged by the engine.
            if not dianjing then target = math.min(current, target) end
            if not changeMoves(unit, target - current) then return end
            local after = movesRemaining(unit)
            lastMoves[k], lastPlot[k] = after, plotIndex(unit)
            trace("Ranged", owner, id, "target=" .. target .. " after=" .. tostring(after))
            if op then op.before = target; op.attackTarget = target end
        elseif before ~= nil and before > 0 and (dianjing or HasPromo(unit, "XIAOYAO")) then
            local target = math.max(0, before - 1)
            if not changeMoves(unit, target - current) then return end
            local after = movesRemaining(unit)
            lastMoves[k], lastPlot[k] = after, plotIndex(unit)
            meleeTarget[k] = target
            trace("Melee", owner, id, "target=" .. target .. " after=" .. tostring(after))
            if op then op.before = after; op.attackTarget = target end
        else
            lastMoves[k], lastPlot[k] = current, plotIndex(unit)
        end
        syncRangedAvailability(unit, lastMoves[k])
        if dianjing then verifyAttacks(owner, id, "Combat") end
    end)
    local function settle(owner,id,finished)
        settleMelee(owner, id, finished and "UnitOperationDeactivated" or "UnitOperationSegmentComplete")
        local k = key(owner,id)
        local op = operations[k]
        if not op then return end
        local _, unit = FindUnit(owner,id)
        if not IsMoliang(unit) then operations[k] = nil; return end
        local current = movesRemaining(unit)
        if current ~= nil and op.attackTarget ~= nil then
            local delta = op.attackTarget - current
            if changeMoves(unit, delta) then
                op.attackTarget = nil
                if delta ~= 0 then current = movesRemaining(unit) end
            end
        end
        if current ~= nil then lastMoves[k], lastPlot[k] = current, plotIndex(unit) end
        syncRangedAvailability(unit, current)
        trace(finished and "Deactivated" or "SegmentComplete", owner, id, "moves=" .. tostring(current))
        if finished then operations[k] = nil elseif current ~= nil then op.before = current end
    end
    AddHandler(Events, "UnitOperationSegmentComplete", function(owner,id) settle(owner,id,false) end)
    AddHandler(Events, "UnitOperationDeactivated", function(owner,id) settle(owner,id,true) end)
    AddHandler(Events, "UnitMoveComplete", function(owner,id)
        settleMelee(owner, id, "UnitMoveComplete")
        recordMoves(owner, id, "UnitMoveComplete")
    end)
    for _, event in ipairs({ "UnitMovementPointsChanged", "UnitMovementPointsCleared", "UnitMovementPointsRestored" }) do
        AddHandler(Events, event, function(owner,id)
            settleMelee(owner, id, event)
            local _, unit = FindUnit(owner,id)
            if IsMoliang(unit) and not IsGoneUnit(unit) then syncRangedAvailability(unit, movesRemaining(unit)) end
        end)
    end
    AddHandler(Events, "UnitAddedToMap", function(owner,id) recordMoves(owner, id, "UnitAddedToMap") end)
    AddHandler(Events, "UnitPromoted", function(owner,id)
        recordMoves(owner, id, "UnitPromoted")
        local _, unit = FindUnit(owner, id)
        if IsMoliang(unit) then verifyAttacks(owner, id, "Promotion") end
    end)
    AddHandler(Events, "UnitRemovedFromMap", function(owner,id)
        local k = key(owner,id)
        operations[k], pendingChecks[k] = nil, nil
        lastMoves[k], lastPlot[k], meleeTarget[k] = nil, nil, nil
    end)
    AddHandler(Events, "PlayerTurnActivated", function(owner) refreshMoves(owner) end)
    AddHandler(Events, "LoadScreenClose", function()
        for owner = 0, 63 do refreshMoves(owner, true) end
    end)
end

local nPromos = 0
for _, v in pairs(PROMO) do
	if v ~= nil then nPromos = nPromos + 1 end
end
-- Hongshan_Unit_GeneralAura.sql counts the Great General requirement sets it opened to 墨魉
local ggAuraSets = ModParameter("HSA_GG_AURA_SETS", 0)
Log("loaded v0.6.32-fix117 (wonders " .. #WONDERS .. ", promotions " .. nPromos .. "/7"
	.. ", unit " .. tostring(UNIT_MOLIANG) .. ", district " .. tostring(DISTRICT_YYZ)
	.. ", project " .. tostring(PROJECT_FW) .. ", Great General aura sets " .. tostring(ggAuraSets) .. ")")
if ggAuraSets == 0 then
	Log("warning: no Great General era requirement was found, so only the game's own era rules reach Moliang")
end
-- HSA SelfTest looks for this once the loading screen closes: if it is missing, this file failed
-- to load or stopped before its end (2026-12-03).
if ExposedMembers then ExposedMembers.HSA_GAMEPLAY_LOADED = "v0.6.32-fix117" end
