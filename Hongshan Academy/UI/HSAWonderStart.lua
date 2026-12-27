-- Check the generated start before the first-turn warrior swap. The original start
-- and the map script's mountain/river preferences apply to both standard maps and YnAMP.
HSAWonderStart = {}

local RADIUS = 8
HSAWonderStart.Radius = RADIUS

local function Distance(a, b)
    return Map.GetPlotDistance(a:GetX(), a:GetY(), b:GetX(), b:GetY())
end

local function Flag(value)
    return value == true or value == 1
end

local function SafeSite(plot, distance, starts)
    if distance == 0 or distance > RADIUS or plot:GetOwner() >= 0 or plot:GetUnitCount() > 0
        or plot:GetResourceType() >= 0 then
        return false
    end
    for _, start in ipairs(starts) do
        if Distance(plot, start) < 2 then return false end
    end
    return true
end

-- TerrainBuilder updates the gameplay feature data but does not always rebuild
-- the plot art at runtime. Re-apply the feature through the map manager so the
-- wonder model appears without requiring a save/reload.
local function RefreshWonderArt(plot, featureIndex)
    if not plot or not WorldBuilder or not WorldBuilder.MapManager then return end
    pcall(function()
        WorldBuilder.MapManager():SetFeatureType(plot, featureIndex)
    end)
end

-- The map generator's CustomSetFeatureType finishes a natural wonder by
-- flattening hills/mountains and setting coastal cliffs. Runtime placement
-- needs the same steps, otherwise some wonders (e.g. Paititi) have no model.
local FLAT_WONDER_TERRAIN = {
    TERRAIN_SNOW_HILLS = "TERRAIN_SNOW", TERRAIN_SNOW_MOUNTAIN = "TERRAIN_SNOW",
    TERRAIN_DESERT_HILLS = "TERRAIN_DESERT", TERRAIN_DESERT_MOUNTAIN = "TERRAIN_DESERT",
    TERRAIN_PLAINS_HILLS = "TERRAIN_PLAINS", TERRAIN_PLAINS_MOUNTAIN = "TERRAIN_PLAINS",
    TERRAIN_GRASS_HILLS = "TERRAIN_GRASS", TERRAIN_GRASS_MOUNTAIN = "TERRAIN_GRASS",
    TERRAIN_TUNDRA_HILLS = "TERRAIN_TUNDRA", TERRAIN_TUNDRA_MOUNTAIN = "TERRAIN_TUNDRA",
}

local function ResetWonderTerrain(plot)
    local row = GameInfo.Terrains[plot:GetTerrainType()]
    local flat = row and FLAT_WONDER_TERRAIN[row.TerrainType]
    local target = flat and GameInfo.Terrains[flat]
    if target then
        pcall(TerrainBuilder.SetTerrainType, plot, target.Index)
    end
end

local function SetNaturalCliff(plot)
    local x, y = plot:GetX(), plot:GetY()
    for direction = 0, DirectionTypes.NUM_DIRECTION_TYPES - 1 do
        local adjacent = Map.GetAdjacentPlot(x, y, direction)
        if adjacent and adjacent:IsWater() then
            if direction == DirectionTypes.DIRECTION_NORTHEAST then
                pcall(TerrainBuilder.SetNEOfCliff, adjacent, true)
            elseif direction == DirectionTypes.DIRECTION_EAST then
                pcall(TerrainBuilder.SetWOfCliff, plot, true)
            elseif direction == DirectionTypes.DIRECTION_SOUTHEAST then
                pcall(TerrainBuilder.SetNWOfCliff, plot, true)
            elseif direction == DirectionTypes.DIRECTION_SOUTHWEST then
                pcall(TerrainBuilder.SetNEOfCliff, plot, true)
            elseif direction == DirectionTypes.DIRECTION_WEST then
                pcall(TerrainBuilder.SetWOfCliff, adjacent, true)
            elseif direction == DirectionTypes.DIRECTION_NORTHWEST then
                pcall(TerrainBuilder.SetNWOfCliff, adjacent, true)
            end
        end
    end
end

local function SetWonder(plot, featureIndex, refreshArt)
    local ok = pcall(TerrainBuilder.SetFeatureType, plot, featureIndex)
    if (not ok or plot:GetFeatureType() ~= featureIndex) and refreshArt ~= false then
        pcall(function() WorldBuilder.MapManager():SetFeatureType(plot, featureIndex) end)
    end
    local placed = plot:GetFeatureType() == featureIndex and plot:IsNaturalWonder()
    if placed then
        ResetWonderTerrain(plot)
        if refreshArt ~= false then
            RefreshWonderArt(plot, featureIndex)
        end
    end
    return placed
end

local function FindSites(origin)
    local starts = {}
    for _, playerID in ipairs(PlayerManager.GetWasEverAliveMajorIDs()) do
        local start = Players[playerID]:GetStartingPlot()
        if start and start:GetIndex() ~= origin:GetIndex() then starts[#starts + 1] = start end
    end
    for _, playerID in ipairs(PlayerManager.GetAliveMinorIDs()) do
        local start = Players[playerID]:GetStartingPlot()
        if start then starts[#starts + 1] = start end
    end

    local sites, wonders, used, byIndex = {}, {}, {}, {}
    local nearest, nearestDistance
    for index = 0, Map.GetPlotCount() - 1 do
        local plot = Map.GetPlotByIndex(index)
        local distance = Distance(origin, plot)
        if plot:IsNaturalWonder() then
            if nearestDistance == nil or distance < nearestDistance then
                nearest, nearestDistance = plot, distance
            end
            wonders[#wonders + 1] = plot
            used[plot:GetFeatureType()] = true
        elseif SafeSite(plot, distance, starts) then
            local site = { plot = plot, distance = distance, spacing = math.huge }
            sites[#sites + 1] = site
            byIndex[plot:GetIndex()] = site
        end
    end
    if nearestDistance and nearestDistance <= RADIUS then
        local feature = GameInfo.Features[nearest:GetFeatureType()]
        return nearestDistance, feature and feature.FeatureType
    end
    for _, site in ipairs(sites) do
        for _, wonder in ipairs(wonders) do
            site.spacing = math.min(site.spacing, Distance(site.plot, wonder))
        end
    end
    table.sort(sites, function(a, b)
        -- Leave the immediate capital surroundings alone if a farther tile works.
        local aClear, bClear = a.plot:GetFeatureType() < 0, b.plot:GetFeatureType() < 0
        if aClear ~= bClear then return aClear end
        if a.distance ~= b.distance then return a.distance > b.distance end
        return a.plot:GetIndex() < b.plot:GetIndex()
    end)
    return nil, sites, used, byIndex, nearestDistance
end

-- These wonders use the same three-hex shapes as the Gathering Storm generator.
local PREFERRED_WONDERS = { "FEATURE_PAITITI", "FEATURE_ZHANGYE_DANXIA" }

local function Adjacent(plot, direction)
    return Map.GetAdjacentPlot(plot:GetX(), plot:GetY(), direction)
end

local function FitsMultiTileWonder(site, feature)
    return site and site.plot:GetFeatureType() < 0
        and site.spacing >= (feature.MinDistanceNW or 0)
        and TerrainBuilder.CanHaveFeature(site.plot, feature.Index, true)
end

-- Only called with clear plots already checked against the feature rules and start radius.
local function TryFootprint(sites, feature, refreshArt)
    local ids, nearest = {}, math.huge
    for _, site in ipairs(sites) do
        ids[#ids + 1] = site.plot:GetIndex()
        nearest = math.min(nearest, site.distance)
    end

    pcall(TerrainBuilder.SetMultiPlotFeatureType, ids, feature.Index)
    local placed = 0
    for _, site in ipairs(sites) do
        local plot = site.plot
        if plot:GetFeatureType() == feature.Index and plot:IsNaturalWonder() then placed = placed + 1 end
    end
    if placed == #sites then
        for _, site in ipairs(sites) do
            SetNaturalCliff(site.plot)
            ResetWonderTerrain(site.plot)
            if refreshArt ~= false then
                RefreshWonderArt(site.plot, feature.Index)
            end
        end
        return nearest
    end

    -- The engine can accept only part of a footprint. Undo it before trying the next one.
    for _, site in ipairs(sites) do
        local plot = site.plot
        if plot:GetFeatureType() >= 0 then
            local ok = pcall(TerrainBuilder.SetFeatureType, plot, -1)
            if (not ok or plot:GetFeatureType() >= 0) and refreshArt ~= false then
                pcall(function() WorldBuilder.MapManager():SetFeatureType(plot, -1) end)
            end
            assert(plot:GetFeatureType() < 0, "could not clear an incomplete natural wonder")
        end
    end
end

local function TryThreeTileWonder(anchor, second, third, feature, byIndex, refreshArt)
    if not second or not third then return end
    local a, b, c = anchor.plot:GetIndex(), second:GetIndex(), third:GetIndex()
    if a == b or a == c or b == c then return end
    local secondSite, thirdSite = byIndex[b], byIndex[c]
    if FitsMultiTileWonder(secondSite, feature) and FitsMultiTileWonder(thirdSite, feature) then
        return TryFootprint({ anchor, secondSite, thirdSite }, feature, refreshArt)
    end
end

local function ConfiguredWonderSet(values)
    local result = {}
    if type(values) ~= "string" then return result end
    for featureType in string.gmatch(values, "[^,]+") do
        result[featureType] = true
    end
    return result
end

local function PlacePreferredWonder(sites, allowed, byIndex, names, refreshArt)
    if not TerrainBuilder.SetMultiPlotFeatureType then return end
    local candidates = {}
    for _, name in ipairs(names or PREFERRED_WONDERS) do
        local row = GameInfo.Features[name]
        if row and allowed[name] and tonumber(row.Tiles) == 3 then
            candidates[#candidates + 1] = row
        end
    end

    for _, site in ipairs(sites) do
        for _, feature in ipairs(candidates) do
            if FitsMultiTileWonder(site, feature) then
                if feature.FeatureType == "FEATURE_PAITITI" then
                    local second = Adjacent(site.plot, DirectionTypes.DIRECTION_SOUTHEAST)
                    local third = Adjacent(site.plot, DirectionTypes.DIRECTION_SOUTHWEST)
                    local distance = TryThreeTileWonder(site, second, third, feature, byIndex, refreshArt)
                    if distance then return distance, feature.FeatureType, "preferred" end
                else
                    for direction = 0, DirectionTypes.NUM_DIRECTION_TYPES - 1 do
                        local second = Adjacent(site.plot, direction)
                        local third = second and Adjacent(second, direction)
                        local distance = TryThreeTileWonder(site, second, third, feature, byIndex, refreshArt)
                        if distance then return distance, feature.FeatureType, "preferred" end
                    end
                end
            end
        end
    end
end

-- Torres del Paine's native footprint is east-west. The other two have no fixed
-- orientation, but both adjacent tiles still have to meet their engine rules.
local TWO_TILE_WONDERS = { "FEATURE_TORRES_DEL_PAINE", "FEATURE_PAMUKKALE", "FEATURE_HA_LONG_BAY" }

local function PlaceTwoTileWonder(sites, allowed, byIndex, names, refreshArt)
    if not TerrainBuilder.SetMultiPlotFeatureType then return end
    local candidates = {}
    for _, name in ipairs(names or TWO_TILE_WONDERS) do
        local row = GameInfo.Features[name]
        if row and allowed[name] and tonumber(row.Tiles) == 2 then
            candidates[#candidates + 1] = row
        end
    end
    for _, site in ipairs(sites) do
        for _, feature in ipairs(candidates) do
            if FitsMultiTileWonder(site, feature) then
                for direction = 0, DirectionTypes.NUM_DIRECTION_TYPES - 1 do
                    if feature.FeatureType ~= "FEATURE_TORRES_DEL_PAINE" or direction == DirectionTypes.DIRECTION_EAST then
                        local plot = Adjacent(site.plot, direction)
                        local second = plot and byIndex[plot:GetIndex()]
                        if second ~= site and FitsMultiTileWonder(second, feature) then
                            local distance = TryFootprint({ site, second }, feature, refreshArt)
                            if distance then return distance, feature.FeatureType, "placed two-tile wonder" end
                        end
                    end
                end
            end
        end
    end
end

-- Remaining four-tile wonders, tried after the two- and three-tile groups.
-- Roraima uses the generator's native shape (three in a line plus one beside
-- the anchor); the other four-tile wonders get a straight four-plot line.
local function PlaceFourTileWonder(sites, allowed, byIndex, names, refreshArt)
    if not TerrainBuilder.SetMultiPlotFeatureType then return end
    for _, site in ipairs(sites) do
        for _, name in ipairs(names or {}) do
            local row = GameInfo.Features[name]
            if row and allowed[name] and tonumber(row.Tiles) == 4 and FitsMultiTileWonder(site, row) then
                for direction = 0, DirectionTypes.NUM_DIRECTION_TYPES - 1 do
                    local first = Adjacent(site.plot, direction)
                    local second = first and Adjacent(first, direction)
                    local third
                    if row.FeatureType == "FEATURE_RORAIMA" then
                        third = Adjacent(site.plot, (direction + DirectionTypes.NUM_DIRECTION_TYPES - 1) % DirectionTypes.NUM_DIRECTION_TYPES)
                    else
                        third = second and Adjacent(second, direction)
                    end
                    local s1 = first and byIndex[first:GetIndex()]
                    local s2 = second and byIndex[second:GetIndex()]
                    local s3 = third and byIndex[third:GetIndex()]
                    if s1 and s2 and s3 and s1 ~= site and s2 ~= site and s3 ~= site
                        and FitsMultiTileWonder(s1, row) and FitsMultiTileWonder(s2, row) and FitsMultiTileWonder(s3, row) then
                        local distance = TryFootprint({ site, s1, s2, s3 }, row, refreshArt)
                        if distance then return distance, row.FeatureType, "placed four-tile wonder" end
                    end
                end
            end
        end
    end
end

local function PlaceWonder(sites, features, refreshArt)
    for _, site in ipairs(sites) do
        local plot = site.plot
        if plot:GetFeatureType() < 0 then
            for _, feature in ipairs(features) do
                if site.spacing >= (feature.MinDistanceNW or 0)
                    and TerrainBuilder.CanHaveFeature(plot, feature.Index, false)
                    and SetWonder(plot, feature.Index, refreshArt) then
                    return site.distance, feature.FeatureType, "placed"
                end
            end
        end
    end
end

local function PlaceFallback(sites, features, refreshArt)
    local byTerrain = {}
    local eligible = {}
    for _, feature in ipairs(features) do
        eligible[feature.FeatureType] = feature
    end
    for row in GameInfo.Feature_ValidTerrains() do
        local feature, terrain = eligible[row.FeatureType], GameInfo.Terrains[row.TerrainType]
        if feature and terrain then
            local list = byTerrain[terrain.Index] or {}
            list[#list + 1] = feature
            byTerrain[terrain.Index] = list
        end
    end
    for _, site in ipairs(sites) do
        local plot = site.plot
        local existing = plot:GetFeatureType()
        local current = GameInfo.Features[existing]
        -- Use a compatible terrain even if the generator's coast, river or spacing rules reject it.
        -- Preserve floodplains, marsh and any specialized map features.
        if existing < 0 or (current and (current.FeatureType == "FEATURE_FOREST" or current.FeatureType == "FEATURE_JUNGLE")) then
            for _, feature in ipairs(byTerrain[plot:GetTerrainType()] or {}) do
                if SetWonder(plot, feature.Index, refreshArt) then
                    return site.distance, feature.FeatureType, "fallback"
                end
                if plot:GetFeatureType() ~= existing then
                    TerrainBuilder.SetFeatureType(plot, existing)
                end
            end
        end
    end

    -- For starts such as a small island or tundra peninsula, the last attempt can
    -- adapt one clear, empty tile to a compatible terrain on the same side of the coast.
    for _, site in ipairs(sites) do
        local plot = site.plot
        if plot:GetFeatureType() < 0 then
            local original = plot:GetTerrainType()
            for terrain in GameInfo.Terrains() do
                local compatible = byTerrain[terrain.Index]
                local water = terrain.TerrainType == "TERRAIN_COAST" or terrain.TerrainType == "TERRAIN_OCEAN"
                if compatible and water == plot:IsWater() and terrain.Index ~= original then
                    TerrainBuilder.SetTerrainType(plot, terrain.Index)
                    if plot:GetTerrainType() == terrain.Index then
                        for _, feature in ipairs(compatible) do
                            if SetWonder(plot, feature.Index, refreshArt) then
                                return site.distance, feature.FeatureType, "terrain fallback"
                            end
                            if plot:GetFeatureType() >= 0 then TerrainBuilder.SetFeatureType(plot, -1) end
                        end
                    end
                    TerrainBuilder.SetTerrainType(plot, original)
                end
            end
        end
    end
end

function HSAWonderStart.Selection(key)
    local value = GameConfiguration.GetValue(key)
    return type(value) == "table" and table.concat(value, ",") or ""
end

function HSAWonderStart.Origin(player)
    if not player then return nil end
    local units = player.GetUnits and player:GetUnits()
    if units and units.Members then
        for _, unit in units:Members() do
            local row = GameInfo.Units[unit:GetType()]
            if row and Flag(row.FoundCity) then
                local plot = Map.GetPlot(unit:GetX(), unit:GetY())
                if plot then return plot end
            end
        end
    end
    return player.GetStartingPlot and player:GetStartingPlot() or nil
end

local function LogStartTerrain(origin)
    local x, y = origin:GetX(), origin:GetY()
    local mountain, desert, floodplains, desertFloodplains, stone = 4, 4, 4, 4, 4
    local stoneIndex = GameInfo.Resources["RESOURCE_STONE"].Index
    for dx = -3, 3 do
        for dy = -3, 3 do
            local plot = Map.GetPlotXYWithRangeCheck(x, y, dx, dy, 3)
            if plot then
                local distance = Distance(origin, plot)
                local terrain = GameInfo.Terrains[plot:GetTerrainType()].TerrainType
                local feature = GameInfo.Features[plot:GetFeatureType()]
                if plot:IsMountain() then mountain = math.min(mountain, distance) end
                if terrain == "TERRAIN_DESERT" or terrain == "TERRAIN_DESERT_HILLS" then
                    desert = math.min(desert, distance)
                end
                if feature and string.find(feature.FeatureType, "FEATURE_FLOODPLAINS", 1, true) == 1 then
                    floodplains = math.min(floodplains, distance)
                    if feature.FeatureType == "FEATURE_FLOODPLAINS" then
                        desertFloodplains = math.min(desertFloodplains, distance)
                    end
                end
                if plot:GetResourceType() == stoneIndex then stone = math.min(stone, distance) end
            end
        end
    end
    print(string.format("HSA start bias: origin=%d,%d hills=%s riverside=%s mountain=%d desert=%d floodplains=%d desertFloodplains=%d stone=%d (4 means beyond 3)",
        x, y, tostring(origin:IsHills()), tostring(origin:IsRiver()), mountain, desert, floodplains, desertFloodplains, stone))
end


function HSAWonderStart.Ensure(player, excludedValues, selectedValues, origin, options)
    if not player then return end
    local cities = player.GetCities and player:GetCities()
    if cities and cities.GetCount and cities:GetCount() > 0 then return end
    origin = origin or HSAWonderStart.Origin(player)
    if origin == nil then return end
    local refreshArt = not (options and options.refreshArt == false)

    local logged, err = pcall(LogStartTerrain, origin)
    if not logged then print("HSA start bias diagnostic failed: " .. tostring(err)) end
    local distance, sites, used, byIndex, nearestDistance = FindSites(origin)
    if distance then return distance, sites, "existing" end

    -- Follow the explicit Start Wonders list, including its precedence over the
    -- standard exclusion list. Without a selection, use the vanilla picker rules.
    local excluded = ConfiguredWonderSet(excludedValues)
    local selected = ConfiguredWonderSet(selectedValues)
    local hasSelection = next(selected) ~= nil
    local allowed, features = {}, {}
    for row in GameInfo.Features() do
        local name = row.FeatureType
        local permitted = selected[name] or (not hasSelection and not excluded[name])
        if Flag(row.NaturalWonder) and not used[row.Index] and permitted then
            allowed[name] = true
            if (row.Tiles or 1) == 1 and not row.CustomPlacement and not Flag(row.Lake) and not Flag(row.Volcano) then
                features[#features + 1] = row
            end
        end
    end

    local everest = GameInfo.Features["FEATURE_EVEREST"]
    if everest and allowed["FEATURE_EVEREST"] and not used[everest.Index] and not everest.CustomPlacement then
        features[#features + 1] = everest
    end

    local preferredDistance, preferred, preferredMethod = PlacePreferredWonder(sites, allowed, byIndex, nil, refreshArt)
    if preferredDistance then return preferredDistance, preferred, preferredMethod end

    -- Single-tile wonders (Everest included, as the original game places it on
    -- one plot) come before the remaining multi-tile wonders.
    if #features > 0 then
        local added, feature, method = PlaceWonder(sites, features, refreshArt)
        if added then return added, feature, method end
    end

    local twoTile, threeTile, fourTile, preferredSet = {}, {}, {}, {}
    for _, name in ipairs(PREFERRED_WONDERS) do preferredSet[name] = true end
    for row in GameInfo.Features() do
        if Flag(row.NaturalWonder) and not used[row.Index] and allowed[row.FeatureType] then
            local tiles = tonumber(row.Tiles)
            if tiles == 2 then
                twoTile[#twoTile + 1] = row.FeatureType
            elseif tiles == 3 and row.FeatureType ~= "FEATURE_EVEREST" and not preferredSet[row.FeatureType] then
                threeTile[#threeTile + 1] = row.FeatureType
            elseif tiles == 4 then
                fourTile[#fourTile + 1] = row.FeatureType
            end
        end
    end
    local pairDistance, pair, pairMethod = PlaceTwoTileWonder(sites, allowed, byIndex, twoTile, refreshArt)
    if pairDistance then return pairDistance, pair, pairMethod end
    local thirdDistance, third, thirdMethod = PlacePreferredWonder(sites, allowed, byIndex, threeTile, refreshArt)
    if thirdDistance then return thirdDistance, third, thirdMethod end
    local fourthDistance, fourth, fourthMethod = PlaceFourTileWonder(sites, allowed, byIndex, fourTile, refreshArt)
    if fourthDistance then return fourthDistance, fourth, fourthMethod end

    local fallbackDistance, fallback, fallbackMethod = PlaceFallback(sites, features, refreshArt)
    return fallbackDistance, fallback, fallbackMethod, nearestDistance
end

local HONGSHAN_CIV_TYPE = "CIVILIZATION_HONGSHAN_ACADEMY"

local function SafeGetProperty(player, key)
    if not player or not player.GetProperty then return nil end
    local ok, value = pcall(function() return player:GetProperty(key) end)
    if ok then return value end
    return nil
end

local function SafeSetProperty(player, key, value)
    if not player or not player.SetProperty then return false end
    local ok = pcall(function() player:SetProperty(key, value) end)
    return ok
end

local function IsHongshanPlayer(playerID)
    if type(playerID) ~= "number" or playerID < 0 or not PlayerConfigurations then return false end
    local cfg = PlayerConfigurations[playerID]
    if not cfg or not cfg.GetCivilizationTypeName then return false end
    local ok, civType = pcall(function() return cfg:GetCivilizationTypeName() end)
    return ok and civType == HONGSHAN_CIV_TYPE
end

-- Only narrow the candidate list supplied by the map. With no match, leave
-- all choices available for the next bias. Keep sparse keys for the map script.
local function PreferNearby(asp, playerIndex, cacheKey, radius, matches)
    if not asp.majorList or not IsHongshanPlayer(asp.majorList[playerIndex]) then return end
    local choices = asp.playerStarts and asp.playerStarts[playerIndex]
    if not choices or not Map.GetPlotXYWithRangeCheck or not asp.__StartBiasPlotRemoval then return end

    -- HD can revisit the same player once per matching feature row.
    asp[cacheKey] = asp[cacheKey] or {}
    if asp[cacheKey][playerIndex] == choices then return end
    asp[cacheKey][playerIndex] = choices
    local first = next(choices)
    if not first or not next(choices, first) then return end

    local function nearby(origin)
        local x, y = origin:GetX(), origin:GetY()
        for dx = -radius, radius do
            for dy = -radius, radius do
                local p = Map.GetPlotXYWithRangeCheck(x, y, dx, dy, radius)
                if p and matches(p) then return true end
            end
        end
        return false
    end

    local near, count, last = {}, 0, nil
    for key, plot in pairs(choices) do
        if nearby(plot) then
            near[key], count, last = true, count + 1, plot
        end
    end
    if count == 0 then return end
    for key in pairs(choices) do
        if not near[key] then choices[key] = nil end
    end
    if count == 1 then asp:__StartBiasPlotRemoval(last, false, playerIndex) end
end

-- In Gathering Storm the unsuffixed feature is the desert variant only.
function HSAWonderStart.PreferDesertFloodplains(asp, playerIndex)
    local row = GameInfo.Features["FEATURE_FLOODPLAINS"]
    if not row or row.Index == nil then return end
    local index = row.Index
    PreferNearby(asp, playerIndex, "hsaFloodplainsBiasChecked", 3, function(p)
        return p:GetFeatureType() == index
    end)
end

-- Some maps exclude starts farther from wonders than their feature search sees.
function HSAWonderStart.PreferExistingWonder(asp, playerIndex)
    PreferNearby(asp, playerIndex, "hsaWonderBiasChecked", RADIUS, function(p)
        return p:IsNaturalWonder()
    end)
end

local function SafeSelection(key)
    if not GameConfiguration or not GameConfiguration.GetValue then return nil end
    local ok, value = pcall(HSAWonderStart.Selection, key)
    if ok then return value end
    return nil
end

function HSAWonderStart.EnsureAstrologyBoost(player, playerID)
    if not player then return false end
    playerID = playerID or (player.GetID and player:GetID())
    local visibility = playerID ~= nil and PlayersVisibility and PlayersVisibility[playerID]
    if not visibility or not visibility.IsRevealed then return false end

    local discovered = false
    for index = 0, Map.GetPlotCount() - 1 do
        local plot = Map.GetPlotByIndex(index)
        if plot and plot:IsNaturalWonder() and visibility:IsRevealed(plot:GetX(), plot:GetY()) then
            discovered = true
            break
        end
    end
    if not discovered then return false end

    local astrology = GameInfo and GameInfo.Technologies and GameInfo.Technologies["TECH_ASTROLOGY"]
    if not astrology then return false end
    local techs = player.GetTechs and player:GetTechs()
    if not techs then return false end
    if (techs.HasTech and techs:HasTech(astrology.Index))
        or (techs.HasBoostBeenTriggered and techs:HasBoostBeenTriggered(astrology.Index)) then
        return false
    end
    if techs.CanTriggerBoost and not techs:CanTriggerBoost(astrology.Index) then
        return false
    end
    if not techs.TriggerBoost then return false end
    techs:TriggerBoost(astrology.Index, 1)
    return true
end

function HSAWonderStart.EnsureAllPlayers(requireFresh, options)
    if not Players then return false end
    options = options or {}
    local selected = options.selected
    if selected == nil then selected = SafeSelection("START_NATURAL_WONDERS") end
    local excluded = options.excluded
    if excluded == nil then excluded = SafeSelection("EXCLUDE_NATURAL_WONDERS") end
    if selected == nil or excluded == nil then return false end

    local logFn = options.log or print
    local sourcePrefix = options.source and ("[" .. tostring(options.source) .. "] ") or ""
    local refreshArt = options.refreshArt
    if refreshArt == nil and (options.source == "AssignStartingPlots.Create" or options.source == "AddGoodies") then
        refreshArt = false
    end
    local ensureOptions = { refreshArt = refreshArt }
    local placedAny = false

    for playerID = 0, 63 do
        local player = Players[playerID]
        if player and IsHongshanPlayer(playerID)
            and (not player.IsAlive or player:IsAlive())
            and not SafeGetProperty(player, "HSA_NW_START_CHECKED")
            and (not requireFresh or not SafeGetProperty(player, "HSA_START_SWAP")) then
            local cities = player.GetCities and player:GetCities()
            if not cities or not cities.GetCount or cities:GetCount() == 0 then
                local origin = HSAWonderStart.Origin(player)
                if origin then
                    local ok, distance, feature, method, nearest =
                        pcall(HSAWonderStart.Ensure, player, excluded, selected, origin, ensureOptions)
                    SafeSetProperty(player, "HSA_NW_START_CHECKED", 1)
                    local at = "player " .. playerID .. " at " .. origin:GetX() .. "," .. origin:GetY()
                    if ok and distance then
                        logFn(sourcePrefix .. "natural wonder within starting radius " .. RADIUS .. ": " .. at .. ", "
                            .. distance .. " tiles (" .. tostring(method) .. ", " .. tostring(feature) .. ")")
                        if method ~= "existing" then
                            placedAny = true
                            if options.onPlaced then
                                pcall(options.onPlaced, playerID, player, distance, feature, method)
                            end
                        end
                    else
                        logFn(sourcePrefix .. "starting radius " .. RADIUS .. " was not satisfied: " .. at .. ", "
                            .. (ok and ("no eligible wonder site; previous nearest: " .. tostring(nearest)) or tostring(distance)))
                    end
                end
            end
        end
    end

    return placedAny
end
