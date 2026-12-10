-- Hovering over one of our world wonders shows what it yields per turn: its own yields
-- twice (山河为墨), +1 to each of the six yields, the tile yields the site keeps (next to a
-- natural wonder, or a tile that gave extra yields) and the Sign Off rewards the gameplay
-- script records on the tile. A wonder still under construction shows what it will yield once
-- built. Placing a district or a world wonder previews the tile yields the site will keep.
-- 缘缘庄 tiles (and placing one) show housing and yields.
-- Shared by UI/HSAPlotToolTip.lua, UI/HSAWonderHover.lua and UI/Hongshan_UnitPanel.lua.
local YIELDS = {
    {"YIELD_FOOD", "[ICON_Food]"}, {"YIELD_PRODUCTION", "[ICON_Production]"},
    {"YIELD_GOLD", "[ICON_Gold]"}, {"YIELD_SCIENCE", "[ICON_Science]"},
    {"YIELD_CULTURE", "[ICON_Culture]"}, {"YIELD_FAITH", "[ICON_Faith]"},
}
local function IsWorldWonder(row)
    return row ~= nil and (row.IsWonder == true or row.IsWonder == 1)
end

-- each wonder's own yields, the amounts 山河为墨 counts twice
local BASE_YIELDS = {}
for row in GameInfo.Building_YieldChanges() do
    if (row.YieldChange or 0) ~= 0 and IsWorldWonder(GameInfo.Buildings[row.BuildingType]) then
        local t = BASE_YIELDS[row.BuildingType] or {}
        t[row.YieldType] = (t[row.YieldType] or 0) + row.YieldChange
        BASE_YIELDS[row.BuildingType] = t
    end
end
local function IsSi(player)
    local ok, leader = pcall(function() return PlayerConfigurations[player]:GetLeaderTypeName() end)
    return ok and leader == "LEADER_HONGSHAN_SI"
end

local function AppendAmount(list, icon, amount, label)
    if amount ~= 0 then
        table.insert(list, string.format("%g", amount) .. " " .. icon .. " " .. Locale.Lookup(label))
    end
end

-- Sign Off rewards recorded on the wonder tile, including legacy save properties.
local function SignoffYield(plot, row)
    local amount = (plot:GetProperty("HSA_SIGNOFF_HY_" .. row.Index) or 0) / 2
    local tenths = plot:GetProperty("HSA_FINISHED_TY_" .. row.Index)
    amount = amount + (tonumber(tenths) or 0) / 10
    if plot:GetProperty("HSA_SIGNOFF_BONUS_YIELD") == row.Index then
        amount = amount + (plot:GetProperty("HSA_SIGNOFF_BONUS_AMOUNT") or 0)
    end
    return amount
end
local function PlotCity(plot)
    local ok, city = pcall(function() return Cities.GetPlotPurchaseCity(plot) end)
    if ok then return city end
end

local WONDER_LIST = {}
for row in GameInfo.Buildings() do
    if IsWorldWonder(row) then table.insert(WONDER_LIST, row.Index) end
end
local WONDER_DISTRICT = GameInfo.Districts and GameInfo.Districts["DISTRICT_WONDER"]

-- the tile a city's building stands on, as a plot index, or nil
local function BuildingSite(city, building)
    local ok, a, b = pcall(function() return city:GetBuildings():GetBuildingLocation(building) end)
    if not ok or type(a) ~= "number" then return nil end
    if type(b) == "number" then
        if a < 0 or b < 0 then return nil end
        local site = Map.GetPlot(a, b)
        return site and site:GetIndex() or nil
    end
    if a < 0 then return nil end
    return a
end

-- The world wonder on a tile, finished or under construction, or nil (v0.6.29). With some mod
-- sets the tile's own wonder marker is missing for a finished wonder (和而不同 lists it among
-- the tile's buildings only), so those buildings and the places of the city's wonders count too.
local function WonderAt(plot, city)
    if not plot then return nil end
    local ok, marker = pcall(function() return plot:GetWonderType() end)
    local row = ok and marker ~= nil and GameInfo.Buildings[marker] or nil
    if IsWorldWonder(row) then return row.Index end
    local stored = plot:GetProperty("HSA_FINISHED_WONDER")
    if stored ~= nil and IsWorldWonder(GameInfo.Buildings[stored]) then return stored end
    city = city or PlotCity(plot)
    if not city then return nil end
    local okList, listed = pcall(function() return city:GetBuildings():GetBuildingsAtLocation(plot:GetIndex()) end)
    if okList and type(listed) == "table" then
        for _, b in pairs(listed) do
            local row = GameInfo.Buildings[b]
            if IsWorldWonder(row) then return row.Index end
        end
    end
    local index = plot:GetIndex()
    for _, w in ipairs(WONDER_LIST) do
        local okHas, has = pcall(function() return city:GetBuildings():HasBuilding(w) end)
        if okHas and has == true and BuildingSite(city, w) == index then return w end
    end
    local okQueue, construction = pcall(function() return city:GetBuildQueue():GetConstructionsAtLocation(index) end)
    if okQueue and type(construction) == "table" then
        for _, b in pairs(construction) do
            local building = GameInfo.Buildings[b]
            if IsWorldWonder(building) then return building.Index end
        end
    end
end

local function IsCompletedWonder(plot, wonder, city)
    if wonder == nil or wonder < 0 then return false end
    local ok, complete = pcall(function() return plot:IsWonderComplete() end)
    if (ok and (complete == true or complete == 1)) or plot:GetProperty("HSA_FINISHED_WONDER") == wonder then return true end
    city = city or PlotCity(plot)
    if not city then return false end
    ok, complete = pcall(function() return city:GetBuildings():HasBuilding(wonder) end)
    return ok and complete == true
end

-- 可继承地块加成, worked out as Scripts/Hongshan_Gameplay.lua does: a site next to a natural
-- wonder, or one that gave more than its terrain / feature / resource when it was empty,
-- keeps what it gave then (HSA_S_* / HSA_SB_*), with the doubled natural wonder bonus counted
-- once per wonder. Without a record: terrain, feature and resource plus that bonus.
local TERRAIN_YIELD, FEATURE_YIELD, RESOURCE_YIELD, NW_ADJ_YIELD = {}, {}, {}, {}
local function AddYieldRow(target, tableName, typeName, yieldType, amount)
    local keyRow = GameInfo[tableName] and GameInfo[tableName][typeName]
    local yieldRow = GameInfo.Yields[yieldType]
    if not keyRow or not yieldRow or not amount or amount == 0 then return end
    local t = target[keyRow.Index] or {}
    t[yieldRow.Index] = (t[yieldRow.Index] or 0) + amount
    target[keyRow.Index] = t
end
pcall(function() for row in GameInfo.Terrain_YieldChanges() do
    AddYieldRow(TERRAIN_YIELD, "Terrains", row.TerrainType, row.YieldType, row.YieldChange) end end)
pcall(function() for row in GameInfo.Feature_YieldChanges() do
    AddYieldRow(FEATURE_YIELD, "Features", row.FeatureType, row.YieldType, row.YieldChange) end end)
pcall(function() for row in GameInfo.Resource_YieldChanges() do
    AddYieldRow(RESOURCE_YIELD, "Resources", row.ResourceType, row.YieldType, row.YieldChange) end end)
pcall(function() for row in GameInfo.Feature_AdjacentYields() do
    AddYieldRow(NW_ADJ_YIELD, "Features", row.FeatureType, row.YieldType, row.YieldChange) end end)

local function KeepsWonderFeature(plot, city, featureIndex)
    local feature = GameInfo.Features[featureIndex or plot:GetFeatureType()]
    local rule = feature and GameInfo.GlobalParameters["HSA_KF_SOURCE_" .. feature.FeatureType]
    if rule == nil or type(rule.Value) ~= "string" then return false end
    city = city or PlotCity(plot)
    if city == nil then return false end
    local owner = city:GetOwner()
    if not IsSi(owner) then return false end

    local function HasWonder(candidate, index)
        local buildings = candidate:GetBuildings()
        return buildings ~= nil and buildings:HasBuilding(index) == true
    end

    for building, empire in string.gmatch(rule.Value, "([^,:]+):([01])") do
        local wonder = GameInfo.Buildings[building]
        if wonder then
            if HasWonder(city, wonder.Index) then return true end
            local player = empire == "1" and Players[owner] or nil
            if player then
                for _, other in player:GetCities():Members() do
                    if HasWonder(other, wonder.Index) then return true end
                end
            end
        end
    end
    return false
end

-- Construction may clear a bonus resource on a protected feature. Exclude its yield
-- from the preconstruction snapshot if the resource has since been cleared.
local function RemovedResourceYield(plot, yieldIndex)
    local saved = plot:GetProperty("HSA_S_RESOURCE")
    local current = plot:GetResourceType()
    local yields = saved ~= current and RESOURCE_YIELD[saved] or nil
    return yields and (yields[yieldIndex] or 0) or 0
end

-- Compile plot-yield modifiers from the current ruleset. The same wonder can have
-- different scope, conditions and yields in the base game and in a balance mod.
local function BuildTileWonderRules()
    local rules = {}
    if not GameInfo.Requirements or not GameInfo.RequirementSets
        or not GameInfo.RequirementSetRequirements or not GameInfo.RequirementArguments
        or not GameInfo.DynamicModifiers or not GameInfo.ModifierArguments or not GameInfo.BuildingModifiers then
        return rules
    end

    local function Arguments(rows, key)
        local groups = {}
        for row in rows() do
            local id = row[key]
            local args = groups[id] or {}
            args[row.Name] = row.Value
            groups[id] = args
        end
        return groups
    end
    local modArgs = Arguments(GameInfo.ModifierArguments, "ModifierId")
    local reqArgs = Arguments(GameInfo.RequirementArguments, "RequirementId")
    local setMembers = {}
    for link in GameInfo.RequirementSetRequirements() do
        local members = setMembers[link.RequirementSetId] or {}
        members[#members + 1] = link.RequirementId
        setMembers[link.RequirementSetId] = members
    end

    local function NeighbourMatches(plot, predicate)
        for direction = 0, 5 do
            local adjacent = Map.GetAdjacentPlot(plot:GetX(), plot:GetY(), direction)
            if adjacent and predicate(adjacent) then return true end
        end
        return false
    end

    local terrainClasses = {}
    if GameInfo.TerrainClass_Terrains then
        for row in GameInfo.TerrainClass_Terrains() do
            local members = terrainClasses[row.TerrainClassType] or {}
            local terrain = GameInfo.Terrains[row.TerrainType]
            if terrain then members[terrain.Index] = true end
            terrainClasses[row.TerrainClassType] = members
        end
    end
    local predicates = {
        REQUIREMENT_PLOT_TERRAIN_TYPE_MATCHES = function(p, a)
            local row = GameInfo.Terrains[a.TerrainType]
            return row ~= nil and p:GetTerrainType() == row.Index
        end,
        REQUIREMENT_PLOT_TERRAIN_CLASS_MATCHES = function(p, a)
            local members = terrainClasses[a.TerrainClass]
            return members ~= nil and members[p:GetTerrainType()] == true
        end,
        REQUIREMENT_PLOT_FEATURE_TYPE_MATCHES = function(_, a, _, feature)
            local row = GameInfo.Features[a.FeatureType]
            return row ~= nil and feature == row.Index
        end,
        REQUIREMENT_PLOT_ADJACENT_FEATURE_TYPE_MATCHES = function(p, a)
            local row = GameInfo.Features[a.FeatureType]
            return row ~= nil and NeighbourMatches(p, function(adj) return adj:GetFeatureType() == row.Index end)
        end,
        REQUIREMENT_PLOT_IS_LAKE = function(p) return p:IsLake() end,
        REQUIREMENT_PLOT_ADJACENT_TO_LAKE = function(p)
            return NeighbourMatches(p, function(adj) return adj:IsLake() end)
        end,
        REQUIREMENT_PLOT_IS_COAST = function(p)
            return p:GetTerrainType() == GameInfo.Terrains["TERRAIN_COAST"].Index and not p:IsLake()
        end,
        REQUIREMENT_PLOT_IS_RIVER = function(p) return p:IsRiver() end,
        REQUIREMENT_PLOT_IS_HILLS = function(p) return p:IsHills() end,
        REQUIREMENT_PLOT_ADJACENT_TO_OWNER = function(p, a, origin)
            if not origin then return false end
            local distance = Map.GetPlotDistance(p:GetX(), p:GetY(), origin:GetX(), origin:GetY())
            return distance >= (tonumber(a.MinDistance) or 0) and distance <= (tonumber(a.MaxDistance) or 1)
        end,
        -- The inherited yield is that of the empty tile. A farm, quarry, etc. is not part of it.
        REQUIREMENT_PLOT_HAS_ANY_IMPROVEMENT = function() return false end,
        REQUIREMENT_PLOT_IMPROVEMENT_TYPE_MATCHES = function() return false end,
    }

    local hueyNative = {}
    for link in GameInfo.BuildingModifiers() do
        if link.BuildingType == "BUILDING_HUEY_TEOCALLI" then
            local root, kind = link.ModifierId:match("^(HUEY_%u+_HD)_(%u+)$")
            local modifier = root and GameInfo.Modifiers[link.ModifierId]
            local effect = modifier and GameInfo.DynamicModifiers[modifier.ModifierType]
            local args = modArgs[link.ModifierId]
            local y = args and GameInfo.Yields[args.YieldType]
            if effect and effect.EffectType == "EFFECT_ADJUST_DISTRICT_YIELD_CHANGE"
                and y and args.Amount and (kind == "DISTRICT" or kind == "WONDER") then
                local doubled = GameInfo.Modifiers["HSA_W2AT_" .. link.BuildingType .. "_" .. link.ModifierId] ~= nil
                hueyNative[root] = hueyNative[root] or {}
                hueyNative[root][kind] = { [y.Index] = (tonumber(args.Amount) or 0) * (doubled and 2 or 1) }
            end
        end
    end

    local compiled = {}
    local function CompileSet(id)
        if not id or id == "" then return function() return true end end
        if compiled[id] ~= nil then return compiled[id] or nil end
        compiled[id] = false
        local set = GameInfo.RequirementSets[id]
        local entries = setMembers[id]
        if not set or not entries then return nil end
        local checks = {}
        for _, requirement in ipairs(entries) do
            local row = GameInfo.Requirements[requirement]
            if not row then return nil end
            local args = reqArgs[requirement] or {}
            local inverse = row.Inverse == true or tonumber(row.Inverse) == 1
            if row.RequirementType == "REQUIREMENT_REQUIREMENTSET_IS_MET" then
                local nested = CompileSet(args.RequirementSetId)
                if not nested then return nil end
                checks[#checks + 1] = function(p, origin, feature)
                    return nested(p, origin, feature) ~= inverse
                end
            else
                local test = predicates[row.RequirementType]
                if not test then return nil end
                checks[#checks + 1] = function(p, origin, feature)
                    local result = test(p, args, origin, feature)
                    return (result == true or result == 1) ~= inverse
                end
            end
        end
        local any = set.RequirementSetType == "REQUIREMENTSET_TEST_ANY"
        compiled[id] = function(p, origin, feature)
            for _, test in ipairs(checks) do
                if test(p, origin, feature) == any then return any end
            end
            return not any
        end
        return compiled[id]
    end

    -- These base-game attachments use city requirements to choose either
    -- the wonder's city or all of its owner's cities.
    local attachedCityScope = {
        CHICHEN_ITZA_JUNGLE_CULTURE = "COLLECTION_CITY_PLOT_YIELDS",
        CHICHEN_ITZA_JUNGLE_PRODUCTION = "COLLECTION_CITY_PLOT_YIELDS",
        STBASILS_ADDFOOD = "COLLECTION_CITY_PLOT_YIELDS",
        STBASILS_ADDPRODUCTION = "COLLECTION_CITY_PLOT_YIELDS",
        STBASILS_ADDCULTURE = "COLLECTION_CITY_PLOT_YIELDS",
        HUEY_LAKE_FOOD = "COLLECTION_PLAYER_PLOT_YIELDS",
        HUEY_LAKE_PRODUCTION = "COLLECTION_PLAYER_PLOT_YIELDS",
    }
    for link in GameInfo.BuildingModifiers() do
        local building = GameInfo.Buildings[link.BuildingType]
        if IsWorldWonder(building) then
            local root = link.ModifierId
            local args = modArgs[root] or {}
            local attached = attachedCityScope[root]
            local id = attached and (args.ModifierId or args.ModifierID) or root
            local modifier = id and GameInfo.Modifiers[id]
            local dynamic = modifier and GameInfo.DynamicModifiers[modifier.ModifierType]
            local scope = dynamic and (attached or dynamic.CollectionType)
            if dynamic and dynamic.EffectType == "EFFECT_ADJUST_PLOT_YIELD"
                and (scope == "COLLECTION_CITY_PLOT_YIELDS" or scope == "COLLECTION_PLAYER_PLOT_YIELDS") then
                local subject = CompileSet(modifier.SubjectRequirementSetId)
                local owner = CompileSet(modifier.OwnerRequirementSetId)
                local needsOwnerPlot = modifier.OwnerRequirementSetId ~= nil and modifier.OwnerRequirementSetId ~= ""
                local yields = {}
                args = modArgs[id] or {}
                local amounts = {}
                for amount in string.gmatch(args.Amount or "", "[^,]+") do amounts[#amounts + 1] = tonumber(amount) or 0 end
                local i = 0
                for yieldType in string.gmatch(args.YieldType or "", "[^,]+") do
                    i = i + 1
                    local row = GameInfo.Yields[yieldType]
                    if row and amounts[i] and amounts[i] ~= 0 then yields[row.Index] = amounts[i] end
                end
                if subject and owner and next(yields) then
                    local doubled = GameInfo.Modifiers["HSA_W2AT_" .. link.BuildingType .. "_" .. root] ~= nil
                    rules[#rules + 1] = { wonder = building.Index, empire = scope == "COLLECTION_PLAYER_PLOT_YIELDS",
                        subject = subject, owner = owner, needsOwnerPlot = needsOwnerPlot,
                        yields = yields, multiplier = doubled and 2 or 1, native = hueyNative[root] }
                end
            end
        end
    end
    return rules
end

local TILE_WONDER_RULES = BuildTileWonderRules()

local function TileWonderSources(city)
    local sources = {}
    if not city or not IsSi(city:GetOwner()) or #TILE_WONDER_RULES == 0 then return sources end
    local otherCities = {}
    local player = Players[city:GetOwner()]
    if player then
        for _, other in player:GetCities():Members() do
            if other:GetID() ~= city:GetID() then otherCities[#otherCities + 1] = other end
        end
    end
    local function OwnedIn(candidate, rule)
        local buildings = candidate:GetBuildings()
        if not buildings or not buildings:HasBuilding(rule.wonder) then return false end
        local index = BuildingSite(candidate, rule.wonder)
        sources[#sources + 1] = { rule = rule, plot = index and Map.GetPlotByIndex(index) or nil }
        return true
    end
    for _, rule in ipairs(TILE_WONDER_RULES) do
        if not OwnedIn(city, rule) and rule.empire then
            for _, other in ipairs(otherCities) do
                if OwnedIn(other, rule) then break end
            end
        end
    end
    return sources
end

local function TileWonderBonus(plot, sources, occupiedKind)
    local yields, native = {}, {}
    local feature = plot:GetFeatureType()
    for _, source in ipairs(sources) do
        local rule, origin = source.rule, source.plot
        if rule.subject(plot, origin, feature)
            and (not rule.needsOwnerPlot or (origin and rule.owner(origin, origin, origin:GetFeatureType()))) then
            for y, value in pairs(rule.yields) do yields[y] = (yields[y] or 0) + value * rule.multiplier end
            -- HD Huey already pays these to the completed district or wonder.
            for y, value in pairs(rule.native and rule.native[occupiedKind] or {}) do
                native[y] = (native[y] or 0) + value
            end
        end
    end
    return yields, native
end

local function BaseTileYield(plot, y)
    local v = 0
    local t = TERRAIN_YIELD[plot:GetTerrainType()]
    if t then v = v + (t[y] or 0) end
    local f = plot:GetFeatureType()
    if f and f >= 0 and FEATURE_YIELD[f] then v = v + (FEATURE_YIELD[f][y] or 0) end
    local r = plot:GetResourceType()
    if r and r >= 0 and RESOURCE_YIELD[r] then v = v + (RESOURCE_YIELD[r][y] or 0) end
    return math.max(0, v)
end

local function NaturalWonderNeighbours(plot)
    local yields, seen, tiles, paine = {}, {}, 0, false
    for dir = 0, 5 do
        local adj = Map.GetAdjacentPlot(plot:GetX(), plot:GetY(), dir)
        if adj and adj:IsNaturalWonder() then
            tiles = tiles + 1
            local f = adj:GetFeatureType()
            if f and f >= 0 and not seen[f] then
                seen[f] = true
                local feature = GameInfo.Features[f]
                if feature and feature.FeatureType == "FEATURE_TORRES_DEL_PAINE"
                    and (feature.DoubleAdjacentTerrainYield == true or feature.DoubleAdjacentTerrainYield == 1) then
                    paine = true
                end
                for y, v in pairs(NW_ADJ_YIELD[f] or {}) do yields[y] = (yields[y] or 0) + 2 * v end
            end
        end
    end
    if paine then
        -- BaseTileYield already includes one copy; add the native copy and Si's two copies.
        for y, value in pairs(TERRAIN_YIELD[plot:GetTerrainType()] or {}) do
            yields[y] = (yields[y] or 0) + 3 * value
        end
    end
    return yields, tiles, paine
end

-- Re-evaluate active wonders even for sites occupied before the wonder or before
-- this version. A legacy snapshot may already include the bonus, so use it as a
-- floor. New snapshots store other yields separately from the active bonuses.
local function TileRetained(plot, city, sources, occupiedKind)
    local nw, tiles = NaturalWonderNeighbours(plot)
    local recordedFeature = plot:GetProperty("HSA_S_FEATURE") or plot:GetProperty("HSA_KF_FEATURE")
    -- A changed feature invalidates the old totals, which can include the feature's own
    -- yields and (in older saves) bonuses from wonders that required that feature.
    local snap = occupiedKind and plot:GetProperty("HSA_SNAP") == 1
        and (recordedFeature == nil or recordedFeature == plot:GetFeatureType())
    local separate = snap and plot:GetProperty("HSA_S_DYNAMIC_WONDERS") == 1
    city = city or PlotCity(plot)
    local bonus, native = TileWonderBonus(plot, sources or TileWonderSources(city), occupiedKind)
    local inherits = tiles > 0 or KeepsWonderFeature(plot, city) or next(bonus) ~= nil
    local result = {}
    for _, entry in ipairs(YIELDS) do
        local row = GameInfo.Yields[entry[1]]
        if row then
            local y = row.Index
            local savedBase = snap and plot:GetProperty("HSA_SB_" .. y) or nil
            local removed = snap and RemovedResourceYield(plot, y) or 0
            local base = savedBase and (savedBase - removed) or BaseTileYield(plot, y)
            local saved = snap and ((plot:GetProperty("HSA_S_" .. y) or 0) - removed) or base
            local world = bonus[y] or 0
            inherits = inherits or saved > base
            local known = base + (nw[y] or 0)
            if separate then
                result[y] = math.max(saved, known) + world
            else
                result[y] = math.max(saved, known + world)
            end
            result[y] = math.max(0, result[y] - (native[y] or 0))
            if not occupiedKind then
                local improved = plot:GetImprovementType()
                if improved == nil or improved < 0 then
                    local observed = plot:GetProperty("HSA_PY_" .. y)
                    if type(observed) == "number" then result[y] = math.max(result[y], observed) end
                    inherits = inherits or result[y] > base
                end
            end
        end
    end
    return inherits and result or nil
end

-- the amounts the gameplay script settled for a wonder site, else the same rule worked out here
local function WonderRetained(plot)
    local stored, any = {}, false
    for _, entry in ipairs(YIELDS) do
        local row = GameInfo.Yields[entry[1]]
        local v = row and row.Index ~= nil and plot:GetProperty("HSA_WRET_" .. row.Index)
        if type(v) == "number" then stored[row.Index] = v; any = true end
    end
    if any then return stored end
    return TileRetained(plot, nil, nil, "WONDER")
end

-- one line listing the kept yields; districts keep at most 31 of each (5 bits)
local function RetainedLine(kept, district)
    if not kept then return nil end
    local parts = {}
    for _, entry in ipairs(YIELDS) do
        local row = GameInfo.Yields[entry[1]]
        if row then
            local v = math.max(0, math.floor((kept[row.Index] or 0) + 0.5))
            if district then v = math.min(31, v) end
            AppendAmount(parts, entry[2], v, row.Name or ("LOC_" .. entry[1] .. "_NAME"))
        end
    end
    if #parts > 0 then return Locale.Lookup("LOC_HSA_RETAINED_SITE_YIELDS", table.concat(parts, "[NEWLINE]")) end
end

-- Shared by the wonder tooltip, the unit panel and Sign Off world text.
local function WonderTotals(plot, wonder, signed, proposed)
    if not plot or not wonder or not wonder.BuildingType then return {} end
    local base = BASE_YIELDS[wonder.BuildingType] or {}
    local kept = proposed and TileRetained(plot) or WonderRetained(plot)
    local lines = {}
    for _, entry in ipairs(YIELDS) do
        local row = GameInfo.Yields[entry[1]]
        if row and row.Index ~= nil then
            local amount = base[entry[1]] or 0
            local fromSignoff = signed and SignoffYield(plot, row) or 0
            local fromSite = kept and (kept[row.Index] or 0) or 0
            local label = row.Name or ("LOC_" .. entry[1] .. "_NAME")
            -- no +1 of each yield from 山河为墨 any more (modinfo 82, Data/Hongshan_Leader_WonderYields.sql)
            local total = 2 * amount + fromSignoff + fromSite
            AppendAmount(lines, entry[2], total, label)
        end
    end
    return lines
end

-- Yield rows are shared by the plot and unit tooltips. Only Si viewing her
-- own wonder gets the breakdown, including previews before completion.
local function WonderDetails(plot, nativeComplete, wonderID, proposed)
    local player = Game.GetLocalPlayer()
    if not plot or not IsSi(player) or plot:GetOwner() ~= player then return nil end
    wonderID = wonderID or WonderAt(plot)
    if wonderID == nil or wonderID < 0 then return nil end
    local wonder = GameInfo.Buildings[wonderID]
    if not IsWorldWonder(wonder) then return nil end
    local complete = nativeComplete == true or IsCompletedWonder(plot, wonderID)
    local signed = complete and not proposed and plot:GetProperty("HSA_SIGNOFF_WONDER") == wonderID
    return WonderTotals(plot, wonder, signed, proposed)
end

-- Some tooltip variants put completed wonders in the building list.
local function PlotWonder(plot, data)
    if data then
        local row = data.WonderType ~= nil and GameInfo.Buildings[data.WonderType] or nil
        if IsWorldWonder(row) then
            return row.Index, data.WonderComplete == true or data.WonderComplete == 1
        end
        for _, id in pairs(data.BuildingTypes or {}) do
            row = GameInfo.Buildings[id]
            if IsWorldWonder(row) then return row.Index, true end
        end
    end
    return WonderAt(plot, data and data.OwnerCity), false
end

-- 缘缘庄: appeal housing plus adjacent mountains, wonders, and a river.
local YYZ = GameInfo.Districts and GameInfo.Districts["DISTRICT_HONGSHAN_YUANYUAN"]
local HOUSE_PER_MOUNTAIN, HOUSE_PER_WONDER, HOUSE_PER_RIVER = 1, 2, 1

-- Appeal housing shared by gameplay and UI.
local YYZ_APPEAL_HOUSING = {}
local manorHousing = tonumber(YYZ and YYZ.Housing) or 0
pcall(function()
    for row in GameInfo.AppealHousingChanges() do
        if row.DistrictType == "DISTRICT_HONGSHAN_YUANYUAN" then
            local minimum = tonumber(row.MinimumValue)
            local amount = tonumber(row.AppealChange or row.AppealHousingChange or row.HousingChange)
            if minimum and amount then
                table.insert(YYZ_APPEAL_HOUSING, { minimum, manorHousing + amount })
            end
        end
    end
end)

table.sort(YYZ_APPEAL_HOUSING, function(a, b) return a[1] > b[1] end)
local function YuanyuanAppealHousing(appeal)
    appeal = tonumber(appeal) or 0
    for _, band in ipairs(YYZ_APPEAL_HOUSING) do
        if appeal >= band[1] then return band[2] end
    end
    if #YYZ_APPEAL_HOUSING > 0 then return manorHousing end
    local base = 2
    for _, threshold in ipairs({ -3, -1, 2, 4 }) do
        if appeal >= threshold then base = base + 1 end
    end
    return base
end

-- 25% of a Manor's own housing, minimum 1. The gameplay script uses it for the Manor's
-- Food, Gold, Tourism and Production (HSA_YYZ_Y_* bits, Data/Hongshan_District_AppealYields.sql).
local function YuanyuanBaseYield(housing, ratio)
    return math.max(1, math.floor(housing * (ratio or 0.25) + 0.5))
end

-- a title and the lines for a 缘缘庄 on this tile (existing, or being placed), or nil
local function YuanyuanDetails(plot, existing, data)
    if not YYZ then return nil end
    local okAppeal, appeal = pcall(function() return plot:GetAppeal() end)
    if not okAppeal or type(appeal) ~= "number" then return nil end
    local base = YuanyuanAppealHousing(appeal)
    local mountains, wonders = 0, 0
    for dir = 0, 5 do
        local adj = Map.GetAdjacentPlot(plot:GetX(), plot:GetY(), dir)
        if adj then
            if adj:IsMountain() then mountains = mountains + 1 end
            if adj:IsNaturalWonder() then
                wonders = wonders + 1
            else
                local w = WonderAt(adj)
                if w and IsCompletedWonder(adj, w) then wonders = wonders + 1 end
            end
        end
    end
    local okRiver, river = pcall(function() return plot:IsRiver() end)
    local fromMountains = mountains * HOUSE_PER_MOUNTAIN
    local fromWonders = wonders * HOUSE_PER_WONDER
    local fromRiver = (okRiver and river == true) and HOUSE_PER_RIVER or 0
    local extra = fromMountains + fromWonders + fromRiver
    local total = base + extra
    local lines = {}
    table.insert(lines, string.format("%g",total) .. " [ICON_Housing] " .. Locale.Lookup("LOC_HSA_STAT_HOUSING"))
    if not existing then
        for _, part in ipairs({{"APPEAL",base},{"MOUNTAINS",fromMountains},{"WONDERS",fromWonders},{"RIVER",fromRiver}}) do
            if part[1] == "APPEAL" or part[2] ~= 0 then table.insert(lines,Locale.Lookup("LOC_HSA_HOUSE_FROM_" .. part[1],part[2])) end
        end
    end
    -- appeal housing plus the adjacency housing (modinfo 82; appeal housing alone before)
    local baseYield = YuanyuanBaseYield(total)
    for _, entry in ipairs(YIELDS) do
        local id = entry[1]
        local native = existing and data and data.DistrictYields and data.DistrictYields[id]
        local amount = native or ((id == "YIELD_FOOD" or id == "YIELD_GOLD") and baseYield or 0)
        if id == "YIELD_PRODUCTION" then
            amount = amount + baseYield
        end
        local tileYield = existing and data and data.Yields and data.Yields[id] or 0
        AppendAmount(lines, entry[2], amount + tileYield, "LOC_" .. id .. "_NAME")
    end
    AppendAmount(lines, "[ICON_Tourism]", baseYield, "LOC_HSA_STAT_TOURISM")
    AppendAmount(lines, "[ICON_Amenities]", 1, "LOC_HSA_STAT_AMENITIES")
    local title = existing and "LOC_HSA_YYZ_SITE_TITLE" or "LOC_HSA_YYZ_PREVIEW_TITLE"
    return Locale.Lookup(title, Locale.Lookup(YYZ.Name)), lines, total, base
end

-- the district being placed, or nil
local function PlacementDistrict()
    local ok, district = pcall(function()
        if UI.GetInterfaceMode() == InterfaceModeTypes.DISTRICT_PLACEMENT then
            local hash = UI.GetInterfaceModeParameter(CityOperationTypes.PARAM_DISTRICT_TYPE)
            return GameInfo.Districts[hash]
        end
    end)
    if ok then return district end
end

-- the world wonder being placed, or nil
local function PlacementWonder()
    local ok, building = pcall(function()
        if UI.GetInterfaceMode() == InterfaceModeTypes.BUILDING_PLACEMENT then
            local hash = UI.GetInterfaceModeParameter(CityOperationTypes.PARAM_BUILDING_TYPE)
            return GameInfo.Buildings[hash]
        end
    end)
    if ok and IsWorldWonder(building) then return building end
end

-- What the tile adds to the tooltip: 缘缘庄 housing and production (an existing one, or placing
-- one here), and for Si the tile yields a district or world wonder placed here keeps. Returns
-- a title and a list of lines, or nil.
local function PlotSupplement(plot, player, data)
    if not plot or player == nil or player < 0 then return nil end
    local title, lines
    local owner = plot:GetOwner()
    local district = plot:GetDistrictType() or -1
    local placing = PlacementDistrict()
    if placing and YYZ and placing.Index == YYZ.Index and owner == player and district < 0 then
        title, lines = YuanyuanDetails(plot, false)
    elseif YYZ and district == YYZ.Index and owner ~= nil and owner >= 0 then
        local city = PlotCity(plot)
        local ok, built = pcall(function() return city:GetDistricts():IsComplete(district, plot:GetIndex()) end)
        if data and data.DistrictPillaged then return nil end
        title, lines = YuanyuanDetails(plot, (data and data.DistrictComplete) or (ok and built) or false, data)
    end
    if placing and owner == player and IsSi(player) and district < 0 and WonderAt(plot) == nil
        and placing.DistrictType ~= "DISTRICT_CITY_CENTER" and placing.DistrictType ~= "DISTRICT_WONDER" then
        local retained = RetainedLine(TileRetained(plot), true)
        if retained then
            title = title or Locale.Lookup(placing.Name)
            lines = lines or {}
            table.insert(lines, retained)
        end
    end
    -- placing a world wonder: what the site keeps for the city once the wonder stands
    local placingWonder = not placing and PlacementWonder() or nil
    if placingWonder and owner == player and IsSi(player) and district < 0 and WonderAt(plot) == nil then
        local breakdown = WonderDetails(plot, false, placingWonder.Index, true)
        if breakdown then
            title = Locale.Lookup("LOC_HSA_HOVER_PLANNED_TITLE", Locale.Lookup(placingWonder.Name))
            lines = breakdown
        end
    end
    if title then return title, lines or {} end
end

HSAWonderYields = {
    Details = WonderDetails,
    Totals = WonderTotals,
    PlotWonder = PlotWonder,
    IsWorldWonder = IsWorldWonder,
    IsCompletedWonder = IsCompletedWonder,
    IsSi = IsSi,
    KeepsWonderFeature = KeepsWonderFeature,
    RemovedResourceYield = RemovedResourceYield,
    TileRetained = TileRetained,
    TileWonderSources = TileWonderSources,
    TileWonderBonus = TileWonderBonus,
    NaturalWonderNeighbours = NaturalWonderNeighbours,
    RetainedLine = RetainedLine,
    WonderAt = WonderAt,
    YuanyuanDetails = YuanyuanDetails,
    YuanyuanAppealHousing = YuanyuanAppealHousing,
    YuanyuanBaseYield = YuanyuanBaseYield,
    PlacementDistrict = PlacementDistrict,
    PlacementWonder = PlacementWonder,
    PlotSupplement = PlotSupplement,
    -- The tiles a 墨魉 can serve with 加速 / 落款: its own tile first, then (modinfo 83) every
    -- adjacent Mountain. No land unit can enter a Mountain (the engine keeps them impassable), so
    -- a wonder on one is served from next to it. Same rule as WonderSitePlot in the gameplay script.
    WonderSites = function(unit)
        local x, y = unit:GetX(), unit:GetY()
        local list = { Map.GetPlot(x, y) }
        for dir = 0, 5 do
            local adj = Map.GetAdjacentPlot(x, y, dir)
            if adj and adj:IsMountain() then list[#list + 1] = adj end
        end
        return list
    end,
}
