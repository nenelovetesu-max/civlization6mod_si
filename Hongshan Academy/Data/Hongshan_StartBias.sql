-- 宏山科学院 · 祀: 出生点偏好
-- 优先级链（Tier 越小越优先，逐层收窄候选地块）：
--   T1 所有自然奇观 + 山脉 + 河流 —— 奇观产出、「首次发现自然奇观送墨魉」、缘缘庄相邻住房、沿河铺城
--   T2 沙漠                    —— 沙漠含沙漠泛滥平原
--   T4 平地                    —— 铺城与建造空间
-- 某层找不到候选时会保留上一层结果，不会把地块筛空。
-- 同一档内，游戏（风云变幻 AssignStartingPlots.lua 的 __InitStartBias）按 资源 → 地貌 → 地形 → 河流
-- 的固定顺序依次筛：先看约 3 格内有没有自然奇观，再看山脉，最后看河流（先看相邻，没有再放宽到 3 格）。
-- 所以同为 T1 时自然奇观最先、略优于山脉和河流；山脉与河流做不到完全同等，山脉先于河流。
-- 这只是偏好，不保证出生在奇观旁边：2026-12-04 用户决定不强制挪出生点
-- （Codex 的 Scripts/Hongshan_WonderStart.lua 已撤掉，备份在 .handoff/reverted-wonder-start/）。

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

-- T1: 所有自然奇观（与山脉、河流同一档；同档内游戏先查地貌，所以奇观最先看）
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
