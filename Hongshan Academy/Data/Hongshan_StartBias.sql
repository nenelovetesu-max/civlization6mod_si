-- Lower tiers are applied first. MapEnums checks desert floodplains before other T1 biases.
--   T1 desert floodplains first, then mountains + rivers + stone + all natural wonders
--   T2 desert (flat and hills) + grassland/plains floodplains + marsh
--   T3 non-desert hills
--   T5 camp resources
-- Camp resources are the land resources the Camp improvement can improve; the sea
-- resource Crabs (added to Camp by Harmony in Diversity) is excluded.

DELETE FROM StartBiasTerrains  WHERE CivilizationType = 'CIVILIZATION_HONGSHAN_ACADEMY';
DELETE FROM StartBiasFeatures  WHERE CivilizationType = 'CIVILIZATION_HONGSHAN_ACADEMY';
DELETE FROM StartBiasRivers    WHERE CivilizationType = 'CIVILIZATION_HONGSHAN_ACADEMY';
DELETE FROM StartBiasResources WHERE CivilizationType = 'CIVILIZATION_HONGSHAN_ACADEMY';

-- T1: mountains
INSERT INTO StartBiasTerrains (CivilizationType, TerrainType, Tier)
SELECT 'CIVILIZATION_HONGSHAN_ACADEMY', TerrainType, 1
FROM Terrains
WHERE TerrainType GLOB '*_MOUNTAIN';

-- T1: rivers
INSERT INTO StartBiasRivers (CivilizationType, Tier)
VALUES ('CIVILIZATION_HONGSHAN_ACADEMY', 1);

-- T1: bonus stone
INSERT INTO StartBiasResources (CivilizationType, ResourceType, Tier)
SELECT 'CIVILIZATION_HONGSHAN_ACADEMY', ResourceType, 1
FROM Resources
WHERE ResourceType = 'RESOURCE_STONE' AND ResourceClassType = 'RESOURCECLASS_BONUS';

-- T1: natural wonders and desert floodplains
INSERT INTO StartBiasFeatures (CivilizationType, FeatureType, Tier)
SELECT 'CIVILIZATION_HONGSHAN_ACADEMY', FeatureType, 1
FROM Features
WHERE NaturalWonder = 1 OR FeatureType = 'FEATURE_FLOODPLAINS';

-- T2: desert
INSERT INTO StartBiasTerrains (CivilizationType, TerrainType, Tier)
SELECT 'CIVILIZATION_HONGSHAN_ACADEMY', TerrainType, 2
FROM Terrains
WHERE TerrainType IN ('TERRAIN_DESERT', 'TERRAIN_DESERT_HILLS');

-- T2: grassland and plains floodplains, plus marsh
INSERT INTO StartBiasFeatures (CivilizationType, FeatureType, Tier)
SELECT 'CIVILIZATION_HONGSHAN_ACADEMY', FeatureType, 2
FROM Features
WHERE FeatureType IN (
    'FEATURE_FLOODPLAINS_GRASSLAND', 'FEATURE_FLOODPLAINS_PLAINS', 'FEATURE_MARSH');

-- T3: non-desert hills
INSERT INTO StartBiasTerrains (CivilizationType, TerrainType, Tier)
SELECT 'CIVILIZATION_HONGSHAN_ACADEMY', TerrainType, 3
FROM Terrains
WHERE TerrainType GLOB '*_HILLS' AND TerrainType <> 'TERRAIN_DESERT_HILLS';

-- T5: camp resources (land only)
INSERT INTO StartBiasResources (CivilizationType, ResourceType, Tier)
SELECT 'CIVILIZATION_HONGSHAN_ACADEMY', r.ResourceType, 5
FROM Improvement_ValidResources v
JOIN Resources r ON r.ResourceType = v.ResourceType
WHERE v.ImprovementType = 'IMPROVEMENT_CAMP'
  AND COALESCE(r.SeaFrequency, 0) = 0;
