-- Start bias. Tiers run 1..N and lower tiers are applied first, so Tier 1 has
-- the highest priority. Within one tier the engine checks biases in a fixed
-- order: resources, features, terrains, then rivers.
--   T1 mountains + rivers
--   T2 bonus stone + desert floodplains + desert terrain
--   T3 floodplains/marsh + hills
--   T4 all natural wonders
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

-- T2: desert
INSERT INTO StartBiasTerrains (CivilizationType, TerrainType, Tier)
SELECT 'CIVILIZATION_HONGSHAN_ACADEMY', TerrainType, 2
FROM Terrains
WHERE TerrainType IN ('TERRAIN_DESERT', 'TERRAIN_DESERT_HILLS');

-- T2: bonus stone
INSERT INTO StartBiasResources (CivilizationType, ResourceType, Tier)
SELECT 'CIVILIZATION_HONGSHAN_ACADEMY', ResourceType, 2
FROM Resources
WHERE ResourceType = 'RESOURCE_STONE' AND ResourceClassType = 'RESOURCECLASS_BONUS';

-- T2: desert floodplains (FEATURE_FLOODPLAINS is valid on TERRAIN_DESERT)
INSERT INTO StartBiasFeatures (CivilizationType, FeatureType, Tier)
SELECT 'CIVILIZATION_HONGSHAN_ACADEMY', FeatureType, 2
FROM Features
WHERE FeatureType = 'FEATURE_FLOODPLAINS';

-- T3: floodplains and marsh (grass/plains; desert floodplains is in T2)
INSERT INTO StartBiasFeatures (CivilizationType, FeatureType, Tier)
SELECT 'CIVILIZATION_HONGSHAN_ACADEMY', FeatureType, 3
FROM Features
WHERE FeatureType IN (
    'FEATURE_FLOODPLAINS_GRASSLAND', 'FEATURE_FLOODPLAINS_PLAINS', 'FEATURE_MARSH');

-- T3: hills (desert hills are in T2). Features are checked before terrains,
-- so the floodplains/marsh above come before these hills within T3.
INSERT INTO StartBiasTerrains (CivilizationType, TerrainType, Tier)
SELECT 'CIVILIZATION_HONGSHAN_ACADEMY', TerrainType, 3
FROM Terrains
WHERE TerrainType GLOB '*_HILLS' AND TerrainType <> 'TERRAIN_DESERT_HILLS';

-- T4: natural wonders
INSERT INTO StartBiasFeatures (CivilizationType, FeatureType, Tier)
SELECT 'CIVILIZATION_HONGSHAN_ACADEMY', FeatureType, 4
FROM Features
WHERE NaturalWonder = 1;

-- T5: camp resources (land only)
INSERT INTO StartBiasResources (CivilizationType, ResourceType, Tier)
SELECT 'CIVILIZATION_HONGSHAN_ACADEMY', r.ResourceType, 5
FROM Improvement_ValidResources v
JOIN Resources r ON r.ResourceType = v.ResourceType
WHERE v.ImprovementType = 'IMPROVEMENT_CAMP'
  AND COALESCE(r.SeaFrequency, 0) = 0;
