-- 宏山科学院 · 祀: 出生点偏好
-- 优先级链（Tier 越小越优先，逐层收窄候选地块）：
--   T1 山脉 + 河流 + 所有自然奇观 —— 缘缘庄相邻住房、沿河铺城、奇观产出、「首次发现自然奇观送墨魉」
--   T2 沙漠                    —— 沙漠含沙漠泛滥平原
--   T4 平地                    —— 铺城与建造空间
-- 某层找不到候选时会保留上一层结果，不会把地块筛空。

DELETE FROM StartBiasTerrains  WHERE CivilizationType = 'CIVILIZATION_HONGSHAN_ACADEMY';
DELETE FROM StartBiasFeatures   WHERE CivilizationType = 'CIVILIZATION_HONGSHAN_ACADEMY';
DELETE FROM StartBiasRivers     WHERE CivilizationType = 'CIVILIZATION_HONGSHAN_ACADEMY';

-- T1: 山脉（基本盘：缘缘庄相邻住房）
INSERT INTO StartBiasTerrains (CivilizationType, TerrainType, Tier)
SELECT 'CIVILIZATION_HONGSHAN_ACADEMY', TerrainType, 1
FROM Terrains
WHERE TerrainType GLOB '*_MOUNTAIN';

-- T1: 河流
INSERT INTO StartBiasRivers (CivilizationType, Tier) VALUES
	('CIVILIZATION_HONGSHAN_ACADEMY', 1);

-- T1: 所有自然奇观（与山脉、河流同一档）
INSERT INTO StartBiasFeatures (CivilizationType, FeatureType, Tier)
SELECT 'CIVILIZATION_HONGSHAN_ACADEMY', FeatureType, 1
FROM Features
WHERE NaturalWonder = 1;

-- T2: 沙漠（沙漠泛滥平原在沙漠地形上）
INSERT INTO StartBiasTerrains (CivilizationType, TerrainType, Tier) VALUES
	('CIVILIZATION_HONGSHAN_ACADEMY', 'TERRAIN_DESERT', 2);

-- T4: 平地（铺城与建造空间）
INSERT INTO StartBiasTerrains (CivilizationType, TerrainType, Tier)
SELECT 'CIVILIZATION_HONGSHAN_ACADEMY', TerrainType, 4
FROM Terrains
WHERE TerrainType IN (
	'TERRAIN_PLAINS', 'TERRAIN_PLAINS_HILLS',
	'TERRAIN_GRASS',  'TERRAIN_GRASS_HILLS');
