-- 山河为墨: repeat the intrinsic effects that do not come from the two feature yield tables.
-- Use the final definitions, including any changes made by Harmony in Diversity.
CREATE TEMP TABLE HSA_NWEffectScopes (SourceCollection TEXT PRIMARY KEY, TargetCollection TEXT);
INSERT INTO HSA_NWEffectScopes VALUES
    ('COLLECTION_ALL_CITIES', 'COLLECTION_PLAYER_CITIES'),
    ('COLLECTION_ALL_DISTRICTS', 'COLLECTION_PLAYER_DISTRICTS'),
    ('COLLECTION_ALL_PLAYERS', 'COLLECTION_OWNER'),
    ('COLLECTION_ALL_PLOT_YIELDS', 'COLLECTION_PLAYER_PLOT_YIELDS');

-- These game modifiers are the wonders' own effects. Other sources such as beliefs,
-- agendas, improvements and preserves can reference the same feature independently.
CREATE TEMP TABLE HSA_NWEffectRoots AS
SELECT m.ModifierId, m.ModifierType, s.TargetCollection, d.EffectType
FROM GameModifiers g
JOIN Modifiers m USING (ModifierId)
JOIN DynamicModifiers d USING (ModifierType)
JOIN HSA_NWEffectScopes s ON s.SourceCollection = d.CollectionType
WHERE m.ModifierId IN (
    'IKKIL_PRODUCTION_WONDER', 'IKKIL_PRODUCTION_DISTRICT',
    'PAITITI_GOLD_FROM_INTERNATIONAL_TRADE_ROUTES',
    'PAMUKKALE_AMENITY', 'PAMUKKALE_AMENITY_ENTERTAINMENT_COMPLEX',
    'GREAT_GENERAL_ZHANGYE', 'GREAT_MERCHANT_ZHANGYE',
    'EYESAHARA_PRODUCTION_ATOMIC', 'EYESAHARA_SCIENCE_ATOMIC',
    'SUK_GREATBLUEHOLE_CAMPUS_SCIENCE', 'SUK_GREATBLUEHOLE_FISHINGBOAT_CULTURE'
)
OR (m.ModifierId GLOB 'SUK_FUJI_*' AND d.EffectType = 'EFFECT_ADJUST_DISTRICT_GREAT_PERSON_POINTS')
OR (m.ModifierId GLOB 'SUK_NGORONGORO_CRATER_*' AND d.EffectType = 'EFFECT_ADJUST_PLOT_YIELD')
OR (m.ModifierId GLOB 'SUK_GRANDCANYON_INDUSTRIAL_*' AND d.EffectType = 'EFFECT_ATTACH_MODIFIER');

INSERT INTO Types (Type, Kind)
SELECT DISTINCT 'HSA_NW_' || ModifierType, 'KIND_MODIFIER' FROM HSA_NWEffectRoots;
INSERT INTO DynamicModifiers (ModifierType, CollectionType, EffectType)
SELECT DISTINCT 'HSA_NW_' || ModifierType, TargetCollection, EffectType FROM HSA_NWEffectRoots;

-- Each nested modifier keeps its own collection and requirement sets. In particular, a
-- Grand Canyon city still applies its tourism modifier to the same city districts.
CREATE TEMP TABLE HSA_NWEffectIds AS
WITH RECURSIVE Chain (ModifierId) AS (
    SELECT ModifierId FROM HSA_NWEffectRoots
    UNION
    SELECT child.ModifierId FROM Chain parent
    JOIN ModifierArguments a ON a.ModifierId = parent.ModifierId AND a.Name IN ('ModifierId', 'ModifierID')
    JOIN Modifiers child ON child.ModifierId = a.Value
)
SELECT ModifierId FROM Chain;

CREATE TEMP TABLE HSA_NWEffectCopies AS
SELECT * FROM Modifiers WHERE ModifierId IN (SELECT ModifierId FROM HSA_NWEffectIds);
UPDATE HSA_NWEffectCopies SET ModifierType = 'HSA_NW_' || ModifierType
WHERE ModifierId IN (SELECT ModifierId FROM HSA_NWEffectRoots);
UPDATE HSA_NWEffectCopies SET ModifierId = 'HSA_NW_EFFECT_' || ModifierId;
INSERT INTO Modifiers SELECT * FROM HSA_NWEffectCopies;

CREATE TEMP TABLE HSA_NWEffectArgs AS
SELECT * FROM ModifierArguments WHERE ModifierId IN (SELECT ModifierId FROM HSA_NWEffectIds);
UPDATE HSA_NWEffectArgs SET Value = 'HSA_NW_EFFECT_' || Value
WHERE Name IN ('ModifierId', 'ModifierID') AND Value IN (SELECT ModifierId FROM HSA_NWEffectIds);
UPDATE HSA_NWEffectArgs SET ModifierId = 'HSA_NW_EFFECT_' || ModifierId;
INSERT INTO ModifierArguments SELECT * FROM HSA_NWEffectArgs;

CREATE TEMP TABLE HSA_NWEffectStrings AS
SELECT * FROM ModifierStrings WHERE ModifierId IN (SELECT ModifierId FROM HSA_NWEffectIds);
UPDATE HSA_NWEffectStrings SET ModifierId = 'HSA_NW_EFFECT_' || ModifierId;
INSERT INTO ModifierStrings SELECT * FROM HSA_NWEffectStrings;

INSERT INTO TraitModifiers (TraitType, ModifierId)
SELECT 'TRAIT_LEADER_HONGSHAN_SI', 'HSA_NW_EFFECT_' || ModifierId FROM HSA_NWEffectRoots;

DROP TABLE HSA_NWEffectStrings;
DROP TABLE HSA_NWEffectArgs;
DROP TABLE HSA_NWEffectCopies;
DROP TABLE HSA_NWEffectIds;
DROP TABLE HSA_NWEffectRoots;
DROP TABLE HSA_NWEffectScopes;

-- Feature-specific adjacency, such as a Campus next to the Great Barrier Reef, is
-- separate from Si's existing +1 for each adjacent natural wonder tile.
CREATE TEMP TABLE HSA_NWSpecificAdjacency AS
SELECT a.* FROM Adjacency_YieldChanges a
JOIN Features f ON f.FeatureType = a.AdjacentFeature AND f.NaturalWonder = 1
WHERE a.YieldChange <> 0;
UPDATE HSA_NWSpecificAdjacency SET ID = 'HSA_NW_X2_' || ID, YieldChange = 2 * YieldChange;
INSERT INTO Adjacency_YieldChanges SELECT * FROM HSA_NWSpecificAdjacency;
INSERT INTO District_Adjacencies (DistrictType, YieldChangeId)
SELECT d.DistrictType, a.ID FROM HSA_NWSpecificAdjacency a
JOIN District_Adjacencies d ON a.ID = 'HSA_NW_X2_' || d.YieldChangeId;
INSERT OR IGNORE INTO ExcludedAdjacencies (TraitType, YieldChangeId)
SELECT x.TraitType, a.ID FROM HSA_NWSpecificAdjacency a
JOIN ExcludedAdjacencies x ON a.ID = 'HSA_NW_X2_' || x.YieldChangeId;
INSERT OR IGNORE INTO ExcludedAdjacencies (TraitType, YieldChangeId)
SELECT 'TRAIT_HSA_EXCLUDE_WONDER_ADJACENCY', ID FROM HSA_NWSpecificAdjacency
UNION ALL
SELECT 'TRAIT_HSA_SI_WONDER_ADJACENCY', substr(ID, length('HSA_NW_X2_') + 1) FROM HSA_NWSpecificAdjacency;
DROP TABLE HSA_NWSpecificAdjacency;

-- The feature's base Appeal is a contribution to adjacent plots, like rainforest
-- Appeal. Keep the existing separate city-wide Appeal per natural wonder.
INSERT INTO Modifiers (ModifierId, ModifierType)
SELECT 'HSA_NW_FEATURE_APPEAL_' || FeatureType, 'MODIFIER_PLAYER_CITIES_ADJUST_FEATURE_APPEAL_MODIFIER'
FROM Features WHERE NaturalWonder = 1 AND Appeal <> 0;
INSERT INTO ModifierArguments (ModifierId, Name, Value)
SELECT 'HSA_NW_FEATURE_APPEAL_' || FeatureType, 'FeatureType', FeatureType
FROM Features WHERE NaturalWonder = 1 AND Appeal <> 0
UNION ALL
SELECT 'HSA_NW_FEATURE_APPEAL_' || FeatureType, 'Amount', Appeal
FROM Features WHERE NaturalWonder = 1 AND Appeal <> 0;
INSERT INTO TraitModifiers (TraitType, ModifierId)
SELECT 'TRAIT_LEADER_HONGSHAN_SI', 'HSA_NW_FEATURE_APPEAL_' || FeatureType
FROM Features WHERE NaturalWonder = 1 AND Appeal <> 0;

-- Intrinsic terrain defense is applied only on the wonder tile and only while defending.
CREATE TEMP TABLE HSA_NWDefense AS
SELECT FeatureType, DefenseModifier FROM Features WHERE NaturalWonder = 1 AND DefenseModifier <> 0;
INSERT INTO Requirements (RequirementId, RequirementType, Inverse)
VALUES ('HSA_NW_IS_DEFENDING', 'REQUIREMENT_PLAYER_IS_ATTACKING', 1);
INSERT INTO Requirements (RequirementId, RequirementType)
SELECT 'HSA_NW_ON_' || FeatureType, 'REQUIREMENT_PLOT_FEATURE_TYPE_MATCHES' FROM HSA_NWDefense;
INSERT INTO RequirementArguments (RequirementId, Name, Value)
SELECT 'HSA_NW_ON_' || FeatureType, 'FeatureType', FeatureType FROM HSA_NWDefense;
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType)
SELECT 'HSA_NW_DEFEND_' || FeatureType, 'REQUIREMENTSET_TEST_ALL' FROM HSA_NWDefense;
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId)
SELECT 'HSA_NW_DEFEND_' || FeatureType, 'HSA_NW_ON_' || FeatureType FROM HSA_NWDefense
UNION ALL SELECT 'HSA_NW_DEFEND_' || FeatureType, 'HSA_NW_IS_DEFENDING' FROM HSA_NWDefense;
INSERT INTO Modifiers (ModifierId, ModifierType, SubjectRequirementSetId)
SELECT 'HSA_NW_DEFENSE_' || FeatureType, 'MODIFIER_PLAYER_UNITS_ADJUST_COMBAT_STRENGTH', 'HSA_NW_DEFEND_' || FeatureType
FROM HSA_NWDefense;
INSERT INTO ModifierArguments (ModifierId, Name, Value)
SELECT 'HSA_NW_DEFENSE_' || FeatureType, 'Amount', DefenseModifier FROM HSA_NWDefense;
INSERT INTO ModifierStrings (ModifierId, Context, Text)
SELECT 'HSA_NW_DEFENSE_' || FeatureType, 'Preview', 'LOC_HSA_NW_COMBAT_NAME' FROM HSA_NWDefense;
INSERT INTO TraitModifiers (TraitType, ModifierId)
SELECT 'TRAIT_LEADER_HONGSHAN_SI', 'HSA_NW_DEFENSE_' || FeatureType FROM HSA_NWDefense;
DROP TABLE HSA_NWDefense;

-- Lysefjord's Amount=-1 grants the XP needed for the next promotion. The gameplay
-- script grants an additional stored promotion so two grants can coexist.
INSERT INTO GlobalParameters (Name, Value)
SELECT 'HSA_NW_LYSEFJORDEN_EXTRA_PROMOTION', 1
FROM GameModifiers g JOIN ModifierArguments a USING (ModifierId)
WHERE g.ModifierId = 'LYSEFJORDEN_GRANT_NAVAL_UNIT_EXPERIENCE' AND a.Name = 'Amount' AND a.Value = '-1';
