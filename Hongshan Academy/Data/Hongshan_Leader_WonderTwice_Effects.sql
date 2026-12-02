-- 宏山科学院 · 祀 (Hongshan Academy - Si) v0.6.29
-- 山河为墨: every wonder's own abilities count twice, except Era Score (v0.6.29: no
-- wonder-related Era Score is doubled any more).
-- Each BuildingModifiers row of a wonder gets a copy 'HSA_W2C_<id>' (children too, the
-- arguments that point to them are rewritten), and a trait modifier
-- 'HSA_W2AT_<wonder>_<id>' attaches the copy to each of our cities that has that wonder
-- (so captured wonders count as well, and a city we lose stops counting at once).
-- Temp tables copy whole rows (SELECT *), so every column of the game's tables is kept.

INSERT INTO Types (Type, Kind) VALUES
	('MODIFIER_HSA_PLAYER_CITIES_ATTACH_MODIFIER', 'KIND_MODIFIER');
INSERT INTO DynamicModifiers (ModifierType, CollectionType, EffectType) VALUES
	('MODIFIER_HSA_PLAYER_CITIES_ATTACH_MODIFIER', 'COLLECTION_PLAYER_CITIES', 'EFFECT_ATTACH_MODIFIER');

CREATE TEMPORARY TABLE HSA_W2Pairs AS
	SELECT bm.BuildingType AS BuildingType, bm.ModifierId AS ModifierId
	FROM BuildingModifiers bm JOIN Buildings b ON b.BuildingType = bm.BuildingType
	WHERE b.IsWonder = 1
	  AND EXISTS (SELECT 1 FROM Modifiers m WHERE m.ModifierId = bm.ModifierId)
	  AND EXISTS (SELECT 1 FROM RequirementSets r WHERE r.RequirementSetId = 'HSA_RS_CITY_HAS_' || bm.BuildingType);
-- Era Score is not doubled: a wonder modifier that gives Era Score (its type or effect names
-- era score or moments), itself or through a modifier it attaches, is not copied
CREATE TEMPORARY TABLE HSA_W2EraScore (ModifierId TEXT PRIMARY KEY);
INSERT OR IGNORE INTO HSA_W2EraScore
	SELECT m.ModifierId FROM Modifiers m LEFT JOIN DynamicModifiers d ON d.ModifierType = m.ModifierType
	WHERE m.ModifierType LIKE '%ERA%SCORE%' OR m.ModifierType LIKE '%MOMENT%'
	   OR d.EffectType LIKE '%ERA%SCORE%' OR d.EffectType LIKE '%MOMENT%';
INSERT OR IGNORE INTO HSA_W2EraScore
	SELECT a.ModifierId FROM ModifierArguments a
	WHERE a.Name IN ('ModifierId', 'ModifierID') AND a.Value IN (SELECT ModifierId FROM HSA_W2EraScore);
INSERT OR IGNORE INTO HSA_W2EraScore
	SELECT a.ModifierId FROM ModifierArguments a
	WHERE a.Name IN ('ModifierId', 'ModifierID') AND a.Value IN (SELECT ModifierId FROM HSA_W2EraScore);
INSERT OR IGNORE INTO HSA_W2EraScore
	SELECT a.ModifierId FROM ModifierArguments a
	WHERE a.Name IN ('ModifierId', 'ModifierID') AND a.Value IN (SELECT ModifierId FROM HSA_W2EraScore);
DELETE FROM HSA_W2Pairs WHERE ModifierId IN (SELECT ModifierId FROM HSA_W2EraScore);
DROP TABLE HSA_W2EraScore;

CREATE TEMPORARY TABLE HSA_W2Ids (ModifierId TEXT PRIMARY KEY);
INSERT OR IGNORE INTO HSA_W2Ids SELECT ModifierId FROM HSA_W2Pairs;
INSERT OR IGNORE INTO HSA_W2Ids
	SELECT a.Value FROM ModifierArguments a
	WHERE a.Name IN ('ModifierId', 'ModifierID') AND a.ModifierId IN (SELECT ModifierId FROM HSA_W2Ids)
	  AND EXISTS (SELECT 1 FROM Modifiers m WHERE m.ModifierId = a.Value);
INSERT OR IGNORE INTO HSA_W2Ids
	SELECT a.Value FROM ModifierArguments a
	WHERE a.Name IN ('ModifierId', 'ModifierID') AND a.ModifierId IN (SELECT ModifierId FROM HSA_W2Ids)
	  AND EXISTS (SELECT 1 FROM Modifiers m WHERE m.ModifierId = a.Value);
INSERT OR IGNORE INTO HSA_W2Ids
	SELECT a.Value FROM ModifierArguments a
	WHERE a.Name IN ('ModifierId', 'ModifierID') AND a.ModifierId IN (SELECT ModifierId FROM HSA_W2Ids)
	  AND EXISTS (SELECT 1 FROM Modifiers m WHERE m.ModifierId = a.Value);

CREATE TEMPORARY TABLE HSA_W2Mods AS
	SELECT * FROM Modifiers WHERE ModifierId IN (SELECT ModifierId FROM HSA_W2Ids);
UPDATE HSA_W2Mods SET ModifierId = 'HSA_W2C_' || ModifierId;
INSERT INTO Modifiers SELECT * FROM HSA_W2Mods;

CREATE TEMPORARY TABLE HSA_W2Args AS
	SELECT * FROM ModifierArguments WHERE ModifierId IN (SELECT ModifierId FROM HSA_W2Ids);
UPDATE HSA_W2Args SET Value = 'HSA_W2C_' || Value
	WHERE Name IN ('ModifierId', 'ModifierID') AND Value IN (SELECT ModifierId FROM HSA_W2Ids);
UPDATE HSA_W2Args SET ModifierId = 'HSA_W2C_' || ModifierId;
INSERT INTO ModifierArguments SELECT * FROM HSA_W2Args;

CREATE TEMPORARY TABLE HSA_W2Strings AS
	SELECT * FROM ModifierStrings WHERE ModifierId IN (SELECT ModifierId FROM HSA_W2Ids);
UPDATE HSA_W2Strings SET ModifierId = 'HSA_W2C_' || ModifierId;
INSERT INTO ModifierStrings SELECT * FROM HSA_W2Strings;

INSERT INTO Modifiers (ModifierId, ModifierType, SubjectRequirementSetId)
	SELECT 'HSA_W2AT_' || BuildingType || '_' || ModifierId,
		COALESCE((SELECT Type FROM Types WHERE Type = 'MODIFIER_PLAYER_CITIES_ATTACH_MODIFIER'),
		         'MODIFIER_HSA_PLAYER_CITIES_ATTACH_MODIFIER'),
		'HSA_RS_CITY_HAS_' || BuildingType
	FROM HSA_W2Pairs;
INSERT INTO ModifierArguments (ModifierId, Name, Value)
	SELECT 'HSA_W2AT_' || BuildingType || '_' || ModifierId, 'ModifierId', 'HSA_W2C_' || ModifierId FROM HSA_W2Pairs;
INSERT INTO TraitModifiers (TraitType, ModifierId)
	SELECT 'TRAIT_LEADER_HONGSHAN_SI', 'HSA_W2AT_' || BuildingType || '_' || ModifierId FROM HSA_W2Pairs;

DROP TABLE HSA_W2Strings;
DROP TABLE HSA_W2Args;
DROP TABLE HSA_W2Mods;
DROP TABLE HSA_W2Ids;
DROP TABLE HSA_W2Pairs;
