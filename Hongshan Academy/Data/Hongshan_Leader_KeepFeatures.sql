-- 宏山科学院 · 祀 (Hongshan Academy - Si) v0.6.32-fix39 (2026-12-03)
-- 山河为墨, hidden part (no text anywhere, by the author's wish): once we have a world wonder
-- that boosts tiles with a removable feature (Chichen Itza: rainforest, Etemenanki: marsh, ...),
-- our districts and world wonders placed on such a tile keep the feature, the way Vietnam's
-- districts do (the game's MODIFIER_PLAYER_CITIES_ADJUST_VALID_FEATURES_DISTRICTS /
-- _WONDERS). The tile's yields still carry over through 可继承地块加成 in the Lua script
-- (a tile that had extra yields while empty).
--
-- A wonder boosts a feature when one of its modifiers, or a modifier it attaches (up to three
-- levels), has the requirement "plot has feature X" or "plot is next to feature X", directly
-- or through one nested requirement set. When that modifier reaches the whole empire (its
-- collection is COLLECTION_PLAYER_* or COLLECTION_ALL_*), the feature is kept in all our
-- cities; otherwise only in the wonder's city. Features that cannot be removed (floodplains,
-- volcanic soil, reefs ...) are left out: making them valid would let districts be built on
-- tiles that normally refuse them.
-- Runs after Hongshan_Leader_WonderReqs.sql (HSA_RS_CITY_HAS_<wonder>).

CREATE TEMPORARY TABLE HSA_KFMods (BuildingType TEXT, ModifierId TEXT, PRIMARY KEY (BuildingType, ModifierId));
INSERT OR IGNORE INTO HSA_KFMods
	SELECT bm.BuildingType, bm.ModifierId
	FROM BuildingModifiers bm JOIN Buildings b ON b.BuildingType = bm.BuildingType
	WHERE b.IsWonder = 1
	  AND EXISTS (SELECT 1 FROM RequirementSets r WHERE r.RequirementSetId = 'HSA_RS_CITY_HAS_' || bm.BuildingType);
INSERT OR IGNORE INTO HSA_KFMods
	SELECT k.BuildingType, a.Value FROM HSA_KFMods k
	JOIN ModifierArguments a ON a.ModifierId = k.ModifierId AND a.Name IN ('ModifierId', 'ModifierID')
	WHERE EXISTS (SELECT 1 FROM Modifiers m WHERE m.ModifierId = a.Value);
INSERT OR IGNORE INTO HSA_KFMods
	SELECT k.BuildingType, a.Value FROM HSA_KFMods k
	JOIN ModifierArguments a ON a.ModifierId = k.ModifierId AND a.Name IN ('ModifierId', 'ModifierID')
	WHERE EXISTS (SELECT 1 FROM Modifiers m WHERE m.ModifierId = a.Value);
INSERT OR IGNORE INTO HSA_KFMods
	SELECT k.BuildingType, a.Value FROM HSA_KFMods k
	JOIN ModifierArguments a ON a.ModifierId = k.ModifierId AND a.Name IN ('ModifierId', 'ModifierID')
	WHERE EXISTS (SELECT 1 FROM Modifiers m WHERE m.ModifierId = a.Value);

-- the subject requirement set of each of those modifiers, and the sets it asks for in turn
CREATE TEMPORARY TABLE HSA_KFSets (BuildingType TEXT, ModifierId TEXT, RequirementSetId TEXT,
	PRIMARY KEY (BuildingType, ModifierId, RequirementSetId));
INSERT OR IGNORE INTO HSA_KFSets
	SELECT k.BuildingType, k.ModifierId, m.SubjectRequirementSetId
	FROM HSA_KFMods k JOIN Modifiers m ON m.ModifierId = k.ModifierId
	WHERE m.SubjectRequirementSetId IS NOT NULL;
INSERT OR IGNORE INTO HSA_KFSets
	SELECT s.BuildingType, s.ModifierId, ra.Value
	FROM HSA_KFSets s
	JOIN RequirementSetRequirements rsr ON rsr.RequirementSetId = s.RequirementSetId
	JOIN Requirements r ON r.RequirementId = rsr.RequirementId
		AND r.RequirementType = 'REQUIREMENT_REQUIREMENTSET_IS_MET'
		AND COALESCE(r.Inverse, 0) IN (0, '0', 'false')
	JOIN RequirementArguments ra ON ra.RequirementId = r.RequirementId AND ra.Name = 'RequirementSetId';

-- (wonder, feature it boosts, 1 when the boost reaches the whole empire)
CREATE TEMPORARY TABLE HSA_KFPairs (BuildingType TEXT, FeatureType TEXT, PlayerWide INTEGER,
	PRIMARY KEY (BuildingType, FeatureType));
INSERT OR IGNORE INTO HSA_KFPairs
	SELECT s.BuildingType, ra.Value,
		MAX(CASE WHEN d.CollectionType LIKE 'COLLECTION_PLAYER%' OR d.CollectionType LIKE 'COLLECTION_ALL%' THEN 1 ELSE 0 END)
	FROM HSA_KFSets s
	JOIN Modifiers m ON m.ModifierId = s.ModifierId
	LEFT JOIN DynamicModifiers d ON d.ModifierType = m.ModifierType
	JOIN RequirementSetRequirements rsr ON rsr.RequirementSetId = s.RequirementSetId
	JOIN Requirements r ON r.RequirementId = rsr.RequirementId
		AND r.RequirementType IN ('REQUIREMENT_PLOT_FEATURE_TYPE_MATCHES', 'REQUIREMENT_PLOT_ADJACENT_FEATURE_TYPE_MATCHES')
		AND COALESCE(r.Inverse, 0) IN (0, '0', 'false')
	JOIN RequirementArguments ra ON ra.RequirementId = r.RequirementId AND ra.Name = 'FeatureType'
	JOIN Features f ON f.FeatureType = ra.Value
		AND f.Removable IN (1, '1', 'true') AND COALESCE(f.NaturalWonder, 0) IN (0, '0', 'false')
	GROUP BY s.BuildingType, ra.Value;

-- the district types we can place: generic ones and our own 缘缘庄
CREATE TEMPORARY TABLE HSA_KFDistricts AS
	SELECT DistrictType FROM Districts
	WHERE DistrictType NOT IN ('DISTRICT_CITY_CENTER', 'DISTRICT_WONDER')
	  AND COALESCE(InternalOnly, 0) IN (0, '0', 'false')
	  AND (TraitType IS NULL OR DistrictType = 'DISTRICT_HONGSHAN_YUANYUAN');

-- A player-wide effect must belong to Si's player. Its owner requirement checks for
-- the wonder before the effect targets that player's cities.
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType)
	SELECT DISTINCT 'HSA_KF_RS_PLAYER_' || BuildingType, 'REQUIREMENTSET_TEST_ALL'
	FROM HSA_KFPairs WHERE PlayerWide = 1;
INSERT INTO Requirements (RequirementId, RequirementType)
	SELECT DISTINCT 'HSA_KF_REQ_PLAYER_' || BuildingType, 'REQUIREMENT_PLAYER_HAS_BUILDING'
	FROM HSA_KFPairs WHERE PlayerWide = 1;
INSERT INTO RequirementArguments (RequirementId, Name, Value)
	SELECT DISTINCT 'HSA_KF_REQ_PLAYER_' || BuildingType, 'BuildingType', BuildingType
	FROM HSA_KFPairs WHERE PlayerWide = 1;
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId)
	SELECT DISTINCT 'HSA_KF_RS_PLAYER_' || BuildingType, 'HSA_KF_REQ_PLAYER_' || BuildingType
	FROM HSA_KFPairs WHERE PlayerWide = 1;

INSERT INTO Modifiers (ModifierId, ModifierType, OwnerRequirementSetId)
	SELECT 'HSA_KFA_' || p.BuildingType || '_' || p.FeatureType || '_' || d.DistrictType,
		'MODIFIER_PLAYER_CITIES_ADJUST_VALID_FEATURES_DISTRICTS', 'HSA_KF_RS_PLAYER_' || p.BuildingType
	FROM HSA_KFPairs p, HSA_KFDistricts d WHERE p.PlayerWide = 1;
INSERT INTO ModifierArguments (ModifierId, Name, Value)
	SELECT 'HSA_KFA_' || p.BuildingType || '_' || p.FeatureType || '_' || d.DistrictType, 'DistrictType', d.DistrictType
	FROM HSA_KFPairs p, HSA_KFDistricts d WHERE p.PlayerWide = 1;
INSERT INTO ModifierArguments (ModifierId, Name, Value)
	SELECT 'HSA_KFA_' || p.BuildingType || '_' || p.FeatureType || '_' || d.DistrictType, 'FeatureType', p.FeatureType
	FROM HSA_KFPairs p, HSA_KFDistricts d WHERE p.PlayerWide = 1;
INSERT INTO TraitModifiers (TraitType, ModifierId)
	SELECT 'TRAIT_LEADER_HONGSHAN_SI', 'HSA_KFA_' || p.BuildingType || '_' || p.FeatureType || '_' || d.DistrictType
	FROM HSA_KFPairs p, HSA_KFDistricts d WHERE p.PlayerWide = 1;
INSERT INTO Modifiers (ModifierId, ModifierType, OwnerRequirementSetId)
	SELECT 'HSA_KFWA_' || BuildingType || '_' || FeatureType,
		'MODIFIER_PLAYER_CITIES_ADJUST_VALID_FEATURES_WONDERS', 'HSA_KF_RS_PLAYER_' || BuildingType
	FROM HSA_KFPairs WHERE PlayerWide = 1;
INSERT INTO ModifierArguments (ModifierId, Name, Value)
	SELECT 'HSA_KFWA_' || BuildingType || '_' || FeatureType, 'FeatureType', FeatureType
	FROM HSA_KFPairs WHERE PlayerWide = 1;
INSERT INTO TraitModifiers (TraitType, ModifierId)
	SELECT 'TRAIT_LEADER_HONGSHAN_SI', 'HSA_KFWA_' || BuildingType || '_' || FeatureType
	FROM HSA_KFPairs WHERE PlayerWide = 1;

-- The wonder's city only: the effect goes straight to our cities that have the wonder.
INSERT INTO Modifiers (ModifierId, ModifierType, SubjectRequirementSetId)
	SELECT 'HSA_KFC_' || p.BuildingType || '_' || p.FeatureType || '_' || d.DistrictType,
		'MODIFIER_PLAYER_CITIES_ADJUST_VALID_FEATURES_DISTRICTS', 'HSA_RS_CITY_HAS_' || p.BuildingType
	FROM HSA_KFPairs p, HSA_KFDistricts d WHERE p.PlayerWide = 0;
INSERT INTO ModifierArguments (ModifierId, Name, Value)
	SELECT 'HSA_KFC_' || p.BuildingType || '_' || p.FeatureType || '_' || d.DistrictType, 'DistrictType', d.DistrictType
	FROM HSA_KFPairs p, HSA_KFDistricts d WHERE p.PlayerWide = 0;
INSERT INTO ModifierArguments (ModifierId, Name, Value)
	SELECT 'HSA_KFC_' || p.BuildingType || '_' || p.FeatureType || '_' || d.DistrictType, 'FeatureType', p.FeatureType
	FROM HSA_KFPairs p, HSA_KFDistricts d WHERE p.PlayerWide = 0;
INSERT INTO TraitModifiers (TraitType, ModifierId)
	SELECT 'TRAIT_LEADER_HONGSHAN_SI', 'HSA_KFC_' || p.BuildingType || '_' || p.FeatureType || '_' || d.DistrictType
	FROM HSA_KFPairs p, HSA_KFDistricts d WHERE p.PlayerWide = 0;
INSERT INTO Modifiers (ModifierId, ModifierType, SubjectRequirementSetId)
	SELECT 'HSA_KFWC_' || BuildingType || '_' || FeatureType,
		'MODIFIER_PLAYER_CITIES_ADJUST_VALID_FEATURES_WONDERS', 'HSA_RS_CITY_HAS_' || BuildingType
	FROM HSA_KFPairs WHERE PlayerWide = 0;
INSERT INTO ModifierArguments (ModifierId, Name, Value)
	SELECT 'HSA_KFWC_' || BuildingType || '_' || FeatureType, 'FeatureType', FeatureType
	FROM HSA_KFPairs WHERE PlayerWide = 0;
INSERT INTO TraitModifiers (TraitType, ModifierId)
	SELECT 'TRAIT_LEADER_HONGSHAN_SI', 'HSA_KFWC_' || BuildingType || '_' || FeatureType
	FROM HSA_KFPairs WHERE PlayerWide = 0;

-- Share the exact discovery and scope rules with the tile-yield code.
INSERT INTO GlobalParameters (Name, Value)
	SELECT 'HSA_KF_SOURCE_' || FeatureType, group_concat(BuildingType || ':' || PlayerWide)
	FROM HSA_KFPairs GROUP BY FeatureType;

DROP TABLE HSA_KFDistricts;
DROP TABLE HSA_KFPairs;
DROP TABLE HSA_KFSets;
DROP TABLE HSA_KFMods;
