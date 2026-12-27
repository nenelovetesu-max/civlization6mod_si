-- 宏山科学院 · 祀 (Hongshan Academy - Si) v0.6.29
-- 墨魉 promotion tree (PROMOTION_CLASS_HSA_MOLIANG).
-- Left: 自在 (+5 strength, +1 charge), 逍遥 (+1 move, +1 charge, ignores ZOC and
-- can move after attacking), 涤尘 (+1 charge; a stacking strength, movement and healing aura).
-- Right: 研墨 (+3 charges), 起笔 (+1 move, +3 charges and a damage floor), 写意
-- (+3 charges, +2 sight, sees through terrain and features, spawns a Moliang in the capital).
-- 点睛: +1 range, attacks while movement remains, bonus damage, +3 charges per era
-- including Ancient, and respawn after death. Gameplay.lua settles damage and healing.
-- (Ignoring terrain is the unit's own ability now, Hongshan_Unit.sql.)
-- Build charges, the 点睛 era bonuses and 写意's new 墨魉 are done by
-- Scripts/Hongshan_Gameplay.lua (it checks which promotions a unit has).
-- Kinds are copied from the base game's own rows; the unit is switched to this
-- class only at the very end, after the class row exists.

INSERT INTO Types (Type, Kind)
	SELECT 'PROMOTION_CLASS_HSA_MOLIANG', Kind FROM Types WHERE Type = 'PROMOTION_CLASS_MELEE';
INSERT INTO Types (Type, Kind)
	SELECT 'PROMOTION_HSA_ZIZAI', Kind FROM Types WHERE Type = 'PROMOTION_BATTLECRY';
INSERT INTO Types (Type, Kind)
	SELECT 'PROMOTION_HSA_DICHEN', Kind FROM Types WHERE Type = 'PROMOTION_BATTLECRY';
INSERT INTO Types (Type, Kind)
	SELECT 'PROMOTION_HSA_XIAOYAO', Kind FROM Types WHERE Type = 'PROMOTION_BATTLECRY';
INSERT INTO Types (Type, Kind)
	SELECT 'PROMOTION_HSA_YANMO', Kind FROM Types WHERE Type = 'PROMOTION_BATTLECRY';
INSERT INTO Types (Type, Kind)
	SELECT 'PROMOTION_HSA_QIBI', Kind FROM Types WHERE Type = 'PROMOTION_BATTLECRY';
INSERT INTO Types (Type, Kind)
	SELECT 'PROMOTION_HSA_BAIMIAO', Kind FROM Types WHERE Type = 'PROMOTION_BATTLECRY';
INSERT INTO Types (Type, Kind)
	SELECT 'PROMOTION_HSA_DIANJING', Kind FROM Types WHERE Type = 'PROMOTION_BATTLECRY';

CREATE TEMPORARY TABLE HSA_TmpPromoClass AS
	SELECT * FROM UnitPromotionClasses WHERE PromotionClassType = 'PROMOTION_CLASS_MELEE';
UPDATE HSA_TmpPromoClass SET
	PromotionClassType = 'PROMOTION_CLASS_HSA_MOLIANG',
	Name               = 'LOC_PROMOTION_CLASS_HSA_MOLIANG_NAME';
INSERT INTO UnitPromotionClasses SELECT * FROM HSA_TmpPromoClass
	WHERE EXISTS (SELECT 1 FROM Types WHERE Type = 'PROMOTION_CLASS_HSA_MOLIANG');
DROP TABLE HSA_TmpPromoClass;

CREATE TEMPORARY TABLE HSA_TmpPromo AS
	SELECT * FROM UnitPromotions WHERE UnitPromotionType = 'PROMOTION_BATTLECRY';
UPDATE HSA_TmpPromo SET
	UnitPromotionType = 'PROMOTION_HSA_ZIZAI',
	Name              = 'LOC_PROMOTION_HSA_ZIZAI_NAME',
	Description       = 'LOC_PROMOTION_HSA_ZIZAI_DESCRIPTION',
	Level             = 1,
	"Column"          = 1,
	PromotionClass    = 'PROMOTION_CLASS_HSA_MOLIANG';
INSERT INTO UnitPromotions SELECT * FROM HSA_TmpPromo
	WHERE EXISTS (SELECT 1 FROM Types WHERE Type = 'PROMOTION_HSA_ZIZAI')
	  AND EXISTS (SELECT 1 FROM UnitPromotionClasses WHERE PromotionClassType = 'PROMOTION_CLASS_HSA_MOLIANG');
DROP TABLE HSA_TmpPromo;

CREATE TEMPORARY TABLE HSA_TmpPromo AS
	SELECT * FROM UnitPromotions WHERE UnitPromotionType = 'PROMOTION_BATTLECRY';
UPDATE HSA_TmpPromo SET
	UnitPromotionType = 'PROMOTION_HSA_DICHEN',
	Name              = 'LOC_PROMOTION_HSA_DICHEN_NAME',
	Description       = 'LOC_PROMOTION_HSA_DICHEN_DESCRIPTION',
	Level             = 3,
	"Column"          = 1,
	PromotionClass    = 'PROMOTION_CLASS_HSA_MOLIANG';
INSERT INTO UnitPromotions SELECT * FROM HSA_TmpPromo
	WHERE EXISTS (SELECT 1 FROM Types WHERE Type = 'PROMOTION_HSA_DICHEN')
	  AND EXISTS (SELECT 1 FROM UnitPromotionClasses WHERE PromotionClassType = 'PROMOTION_CLASS_HSA_MOLIANG');
DROP TABLE HSA_TmpPromo;

CREATE TEMPORARY TABLE HSA_TmpPromo AS
	SELECT * FROM UnitPromotions WHERE UnitPromotionType = 'PROMOTION_BATTLECRY';
UPDATE HSA_TmpPromo SET
	UnitPromotionType = 'PROMOTION_HSA_XIAOYAO',
	Name              = 'LOC_PROMOTION_HSA_XIAOYAO_NAME',
	Description       = 'LOC_PROMOTION_HSA_XIAOYAO_DESCRIPTION',
	Level             = 2,
	"Column"          = 1,
	PromotionClass    = 'PROMOTION_CLASS_HSA_MOLIANG';
INSERT INTO UnitPromotions SELECT * FROM HSA_TmpPromo
	WHERE EXISTS (SELECT 1 FROM Types WHERE Type = 'PROMOTION_HSA_XIAOYAO')
	  AND EXISTS (SELECT 1 FROM UnitPromotionClasses WHERE PromotionClassType = 'PROMOTION_CLASS_HSA_MOLIANG');
DROP TABLE HSA_TmpPromo;

CREATE TEMPORARY TABLE HSA_TmpPromo AS
	SELECT * FROM UnitPromotions WHERE UnitPromotionType = 'PROMOTION_BATTLECRY';
UPDATE HSA_TmpPromo SET
	UnitPromotionType = 'PROMOTION_HSA_YANMO',
	Name              = 'LOC_PROMOTION_HSA_YANMO_NAME',
	Description       = 'LOC_PROMOTION_HSA_YANMO_DESCRIPTION',
	Level             = 1,
	"Column"          = 3,
	PromotionClass    = 'PROMOTION_CLASS_HSA_MOLIANG';
INSERT INTO UnitPromotions SELECT * FROM HSA_TmpPromo
	WHERE EXISTS (SELECT 1 FROM Types WHERE Type = 'PROMOTION_HSA_YANMO')
	  AND EXISTS (SELECT 1 FROM UnitPromotionClasses WHERE PromotionClassType = 'PROMOTION_CLASS_HSA_MOLIANG');
DROP TABLE HSA_TmpPromo;

CREATE TEMPORARY TABLE HSA_TmpPromo AS
	SELECT * FROM UnitPromotions WHERE UnitPromotionType = 'PROMOTION_BATTLECRY';
UPDATE HSA_TmpPromo SET
	UnitPromotionType = 'PROMOTION_HSA_QIBI',
	Name              = 'LOC_PROMOTION_HSA_QIBI_NAME',
	Description       = 'LOC_PROMOTION_HSA_QIBI_DESCRIPTION',
	Level             = 2,
	"Column"          = 3,
	PromotionClass    = 'PROMOTION_CLASS_HSA_MOLIANG';
INSERT INTO UnitPromotions SELECT * FROM HSA_TmpPromo
	WHERE EXISTS (SELECT 1 FROM Types WHERE Type = 'PROMOTION_HSA_QIBI')
	  AND EXISTS (SELECT 1 FROM UnitPromotionClasses WHERE PromotionClassType = 'PROMOTION_CLASS_HSA_MOLIANG');
DROP TABLE HSA_TmpPromo;

CREATE TEMPORARY TABLE HSA_TmpPromo AS
	SELECT * FROM UnitPromotions WHERE UnitPromotionType = 'PROMOTION_BATTLECRY';
UPDATE HSA_TmpPromo SET
	UnitPromotionType = 'PROMOTION_HSA_BAIMIAO',
	Name              = 'LOC_PROMOTION_HSA_BAIMIAO_NAME',
	Description       = 'LOC_PROMOTION_HSA_BAIMIAO_DESCRIPTION',
	Level             = 3,
	"Column"          = 3,
	PromotionClass    = 'PROMOTION_CLASS_HSA_MOLIANG';
INSERT INTO UnitPromotions SELECT * FROM HSA_TmpPromo
	WHERE EXISTS (SELECT 1 FROM Types WHERE Type = 'PROMOTION_HSA_BAIMIAO')
	  AND EXISTS (SELECT 1 FROM UnitPromotionClasses WHERE PromotionClassType = 'PROMOTION_CLASS_HSA_MOLIANG');
DROP TABLE HSA_TmpPromo;

CREATE TEMPORARY TABLE HSA_TmpPromo AS
	SELECT * FROM UnitPromotions WHERE UnitPromotionType = 'PROMOTION_BATTLECRY';
UPDATE HSA_TmpPromo SET
	UnitPromotionType = 'PROMOTION_HSA_DIANJING',
	Name              = 'LOC_PROMOTION_HSA_DIANJING_NAME',
	Description       = 'LOC_PROMOTION_HSA_DIANJING_DESCRIPTION',
	Level             = 4,
	"Column"          = 2,
	PromotionClass    = 'PROMOTION_CLASS_HSA_MOLIANG';
INSERT INTO UnitPromotions SELECT * FROM HSA_TmpPromo
	WHERE EXISTS (SELECT 1 FROM Types WHERE Type = 'PROMOTION_HSA_DIANJING')
	  AND EXISTS (SELECT 1 FROM UnitPromotionClasses WHERE PromotionClassType = 'PROMOTION_CLASS_HSA_MOLIANG');
DROP TABLE HSA_TmpPromo;

-- Prerequisites stay in each column. The final promotion accepts either column's last promotion.
CREATE TEMP TABLE HSA_PromoLinks (Promotion TEXT, Prereq TEXT);
INSERT INTO HSA_PromoLinks VALUES
	('PROMOTION_HSA_XIAOYAO', 'PROMOTION_HSA_ZIZAI'),
	('PROMOTION_HSA_QIBI', 'PROMOTION_HSA_YANMO'),
	('PROMOTION_HSA_DICHEN', 'PROMOTION_HSA_XIAOYAO'),
	('PROMOTION_HSA_BAIMIAO', 'PROMOTION_HSA_QIBI'),
	('PROMOTION_HSA_DIANJING', 'PROMOTION_HSA_DICHEN'),
	('PROMOTION_HSA_DIANJING', 'PROMOTION_HSA_BAIMIAO');
INSERT INTO UnitPromotionPrereqs (UnitPromotion, PrereqUnitPromotion)
	SELECT Promotion, Prereq FROM HSA_PromoLinks
	WHERE EXISTS (SELECT 1 FROM UnitPromotions WHERE UnitPromotionType = Promotion)
	  AND EXISTS (SELECT 1 FROM UnitPromotions WHERE UnitPromotionType = Prereq);
DROP TABLE HSA_PromoLinks;

INSERT INTO Types (Type, Kind) VALUES
	('MODIFIER_HSA_UNIT_ADJUST_MOVEMENT', 'KIND_MODIFIER');
INSERT INTO DynamicModifiers (ModifierType, CollectionType, EffectType) VALUES
	('MODIFIER_HSA_UNIT_ADJUST_MOVEMENT', 'COLLECTION_OWNER', 'EFFECT_ADJUST_UNIT_MOVEMENT');
-- "the unit stands next to the 墨魉 that owns this modifier"
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES
	('HSA_RS_NEXT_TO_MOLIANG', 'REQUIREMENTSET_TEST_ALL');
INSERT INTO Requirements (RequirementId, RequirementType)
	VALUES ('HSA_REQ_NEXT_TO_MOLIANG','REQUIREMENT_PLOT_ADJACENT_TO_OWNER'),
	       ('HSA_REQ_DUST_RECIPIENT','REQUIREMENT_UNIT_TAG_MATCHES');
INSERT INTO RequirementArguments (RequirementId, Name, Value) VALUES
	('HSA_REQ_NEXT_TO_MOLIANG', 'MinDistance', 1),
	('HSA_REQ_NEXT_TO_MOLIANG', 'MaxDistance', 1),
	('HSA_REQ_DUST_RECIPIENT', 'Tag', 'CLASS_HSA_DUST_RECIPIENT');
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES
	('HSA_RS_NEXT_TO_MOLIANG', 'HSA_REQ_NEXT_TO_MOLIANG'),
	('HSA_RS_NEXT_TO_MOLIANG', 'HSA_REQ_DUST_RECIPIENT');

-- Like HOLD_THE_LINE_BONUS, attach the combat modifier from each promoted unit.
INSERT INTO Modifiers (ModifierId, ModifierType, SubjectRequirementSetId) VALUES
	('HSA_PROMO_ZIZAI_CS', 'MODIFIER_UNIT_ADJUST_COMBAT_STRENGTH', NULL),
	('HSA_PROMO_DICHEN_MOVE', 'MODIFIER_HSA_UNIT_ADJUST_MOVEMENT', NULL),
	('HSA_PROMO_QIBI_MOVE', 'MODIFIER_HSA_UNIT_ADJUST_MOVEMENT', NULL),
	('HSA_PROMO_DIANJING_MOVE', 'MODIFIER_HSA_UNIT_ADJUST_MOVEMENT', NULL),
	('HSA_PROMO_XIAOYAO_MOVE', 'MODIFIER_HSA_UNIT_ADJUST_MOVEMENT', NULL),
	('HSA_PROMO_DICHEN_AURA', 'MODIFIER_PLAYER_UNITS_ATTACH_MODIFIER', 'HSA_RS_NEXT_TO_MOLIANG'),
	('HSA_DUST_STRENGTH', 'MODIFIER_UNIT_ADJUST_COMBAT_STRENGTH', NULL);
INSERT INTO ModifierArguments (ModifierId, Name, Value) VALUES
	('HSA_PROMO_ZIZAI_CS', 'Amount', 5),
	('HSA_PROMO_DICHEN_MOVE', 'Amount', 0),   -- retired (modinfo 82): saved instances resolve to zero
	('HSA_PROMO_QIBI_MOVE', 'Amount', 1),
	('HSA_PROMO_DIANJING_MOVE', 'Amount', 1),
	('HSA_PROMO_XIAOYAO_MOVE', 'Amount', 2),   -- +1 in modinfo 94-96, +2 again since modinfo 97
	('HSA_PROMO_DICHEN_AURA', 'ModifierId', 'HSA_DUST_STRENGTH'),
	('HSA_DUST_STRENGTH', 'Amount', 2);
INSERT INTO ModifierStrings (ModifierId, Context, Text) VALUES
	('HSA_PROMO_ZIZAI_CS', 'Preview', 'LOC_HSA_PROMO_ZIZAI_PREVIEW'),
	('HSA_PROMO_DICHEN_AURA', 'Preview', 'LOC_HSA_PROMO_DICHEN_AURA_PREVIEW'),
	('HSA_DUST_STRENGTH', 'Preview', 'LOC_HSA_PROMO_DICHEN_AURA_PREVIEW');

INSERT INTO UnitPromotionModifiers (UnitPromotionType, ModifierId)
	SELECT 'PROMOTION_HSA_ZIZAI', 'HSA_PROMO_ZIZAI_CS' WHERE EXISTS (SELECT 1 FROM UnitPromotions WHERE UnitPromotionType = 'PROMOTION_HSA_ZIZAI');
INSERT INTO UnitPromotionModifiers (UnitPromotionType, ModifierId)
	SELECT 'PROMOTION_HSA_QIBI', 'HSA_PROMO_QIBI_MOVE' WHERE EXISTS (SELECT 1 FROM UnitPromotions WHERE UnitPromotionType = 'PROMOTION_HSA_QIBI');
-- 逍遥: +2 movement and move after attacking; its charge comes from the Lua script.
INSERT INTO UnitPromotionModifiers (UnitPromotionType, ModifierId)
	SELECT 'PROMOTION_HSA_XIAOYAO', 'HSA_PROMO_XIAOYAO_MOVE' WHERE EXISTS (SELECT 1 FROM UnitPromotions WHERE UnitPromotionType = 'PROMOTION_HSA_XIAOYAO');
INSERT INTO UnitPromotionModifiers (UnitPromotionType, ModifierId)
	SELECT 'PROMOTION_HSA_XIAOYAO', ModifierId FROM Modifiers WHERE ModifierId = 'COSSACK_MOVE_AND_ATTACK'
	AND EXISTS (SELECT 1 FROM UnitPromotions WHERE UnitPromotionType = 'PROMOTION_HSA_XIAOYAO');

-- 点睛 is also reachable through 写意, without 逍遥's permission to act after attacking.
INSERT INTO UnitPromotionModifiers (UnitPromotionType, ModifierId)
	SELECT 'PROMOTION_HSA_DIANJING', ModifierId FROM Modifiers WHERE ModifierId = 'COSSACK_MOVE_AND_ATTACK'
	AND EXISTS (SELECT 1 FROM UnitPromotions WHERE UnitPromotionType = 'PROMOTION_HSA_DIANJING');

-- Keep the old ability so stored instances can be switched off on load.
INSERT INTO Types (Type, Kind) VALUES
	('ABILITY_HSA_DIANJING_AFTER_ATTACK_ZOC', 'KIND_ABILITY'),
	('ABILITY_HSA_XIAOYAO_IGNORE_ZOC', 'KIND_ABILITY'),
	('ABILITY_HSA_MOLIANG_PROMOTE_FREE', 'KIND_ABILITY'),
	('MODIFIER_HSA_UNIT_PROMOTE_NO_FINISH_MOVES', 'KIND_MODIFIER');
INSERT INTO TypeTags (Type, Tag) VALUES
	('ABILITY_HSA_DIANJING_AFTER_ATTACK_ZOC', 'CLASS_HONGSHAN_MOLIANG'),
	('ABILITY_HSA_XIAOYAO_IGNORE_ZOC', 'CLASS_HONGSHAN_MOLIANG'),
	('ABILITY_HSA_MOLIANG_PROMOTE_FREE', 'CLASS_HONGSHAN_MOLIANG');
INSERT INTO UnitAbilities (UnitAbilityType, Inactive) VALUES
	('ABILITY_HSA_DIANJING_AFTER_ATTACK_ZOC', 1),
	('ABILITY_HSA_XIAOYAO_IGNORE_ZOC', 1),
	('ABILITY_HSA_MOLIANG_PROMOTE_FREE', 1);
INSERT INTO UnitAbilityModifiers (UnitAbilityType, ModifierId)
	SELECT 'ABILITY_HSA_XIAOYAO_IGNORE_ZOC', ModifierId FROM Modifiers WHERE ModifierId = 'IGNOREZOC_IGNORE_ZOC';

-- Match the stock Gran Colombia effect's player-units collection, filtered to Moliang.
-- Keep the old ability ID for saved units; the Lua refresh attaches this player modifier.
INSERT INTO Types (Type, Kind) VALUES
    ('MODIFIER_HSA_MOLIANG_PROMOTION_CONTINUITY', 'KIND_MODIFIER');
INSERT INTO DynamicModifiers (ModifierType, CollectionType, EffectType) VALUES
    ('MODIFIER_HSA_MOLIANG_PROMOTION_CONTINUITY', 'COLLECTION_PLAYER_UNITS', 'EFFECT_ADJUST_UNIT_PROMOTE_NO_FINISH_MOVES');
INSERT INTO Requirements (RequirementId, RequirementType) VALUES
    ('HSA_REQ_PROMOTE_MOLIANG', 'REQUIREMENT_UNIT_TYPE_MATCHES');
INSERT INTO RequirementArguments (RequirementId, Name, Value) VALUES
    ('HSA_REQ_PROMOTE_MOLIANG', 'UnitType', 'UNIT_HONGSHAN_MOLIANG');
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES
    ('HSA_RS_PROMOTE_MOLIANG', 'REQUIREMENTSET_TEST_ALL');
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES
    ('HSA_RS_PROMOTE_MOLIANG', 'HSA_REQ_PROMOTE_MOLIANG');
-- Keep the legacy effect definition available to the saved instance until its ability is removed.
INSERT INTO DynamicModifiers (ModifierType, CollectionType, EffectType) VALUES
    ('MODIFIER_HSA_UNIT_PROMOTE_NO_FINISH_MOVES', 'COLLECTION_OWNER', 'EFFECT_ADJUST_UNIT_PROMOTE_NO_FINISH_MOVES');
INSERT INTO Modifiers (ModifierId, ModifierType, SubjectRequirementSetId) VALUES
    ('HSA_MOLIANG_PROMOTE_FREE', 'MODIFIER_HSA_UNIT_PROMOTE_NO_FINISH_MOVES', NULL),
    ('HSA_ATT_MOLIANG_PROMOTE_FREE', 'MODIFIER_HSA_MOLIANG_PROMOTION_CONTINUITY', 'HSA_RS_PROMOTE_MOLIANG');
INSERT INTO ModifierArguments (ModifierId, Name, Value) VALUES
    ('HSA_MOLIANG_PROMOTE_FREE', 'NoFinishMoves', 1),
    ('HSA_ATT_MOLIANG_PROMOTE_FREE', 'NoFinishMoves', 1);
INSERT INTO UnitAbilityModifiers (UnitAbilityType, ModifierId) VALUES
    ('ABILITY_HSA_MOLIANG_PROMOTE_FREE', 'HSA_MOLIANG_PROMOTE_FREE');

INSERT OR REPLACE INTO GlobalParameters (Name, Value) VALUES ('HSA_MOLIANG_PRACTICE_STEP', 15);

-- Forbid ranged orders at zero movement even when the engine still allows extra attacks.
INSERT INTO Types (Type, Kind) VALUES
	('ABILITY_HSA_MOLIANG_NO_RANGED_MOVES', 'KIND_ABILITY'),
	('MODIFIER_HSA_UNIT_DISABLE_OPERATION', 'KIND_MODIFIER');
INSERT INTO TypeTags (Type, Tag) VALUES ('ABILITY_HSA_MOLIANG_NO_RANGED_MOVES', 'CLASS_HONGSHAN_MOLIANG');
INSERT INTO UnitAbilities (UnitAbilityType, Inactive) VALUES ('ABILITY_HSA_MOLIANG_NO_RANGED_MOVES', 1);
INSERT INTO DynamicModifiers (ModifierType, CollectionType, EffectType) VALUES
	('MODIFIER_HSA_UNIT_DISABLE_OPERATION', 'COLLECTION_OWNER', 'EFFECT_CHANGE_UNIT_OPERATION_AVAILABILITY');
INSERT INTO Modifiers (ModifierId, ModifierType) VALUES
	('HSA_MOLIANG_DISABLE_RANGED', 'MODIFIER_HSA_UNIT_DISABLE_OPERATION');
INSERT INTO ModifierArguments (ModifierId, Name, Value) VALUES
	('HSA_MOLIANG_DISABLE_RANGED', 'OperationType', 'UNITOPERATION_RANGE_ATTACK');
INSERT INTO UnitAbilityModifiers (UnitAbilityType, ModifierId) VALUES
	('ABILITY_HSA_MOLIANG_NO_RANGED_MOVES', 'HSA_MOLIANG_DISABLE_RANGED');

-- One base attack plus two extras. The script shares that limit with custom air strikes and old saves.
INSERT INTO Modifiers (ModifierId,ModifierType) VALUES
 ('HSA_DIANJING_EXTRA_ATTACKS','MODIFIER_UNIT_ADJUST_NUM_ATTACKS');
INSERT INTO ModifierArguments (ModifierId,Name,Value) VALUES ('HSA_DIANJING_EXTRA_ATTACKS','Amount',2);
INSERT INTO UnitPromotionModifiers VALUES ('PROMOTION_HSA_DIANJING','HSA_DIANJING_EXTRA_ATTACKS');

-- Use the engine's melee combat requirement without an attacker/defender requirement.
-- Give this via a synced ability so already-promoted units also receive it on load.
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES
 ('HSA_XIAOYAO_MELEE_REQUIREMENTS', 'REQUIREMENTSET_TEST_ALL');
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES
 ('HSA_XIAOYAO_MELEE_REQUIREMENTS', 'MELEE_COMBAT_REQUIREMENTS');
INSERT INTO Types (Type, Kind) VALUES
 ('ABILITY_HSA_XIAOYAO_MELEE', 'KIND_ABILITY'),
 ('ABILITY_HSA_MOLIANG_ATTACK_LIMIT', 'KIND_ABILITY');
INSERT INTO TypeTags (Type, Tag) VALUES
 ('ABILITY_HSA_XIAOYAO_MELEE', 'CLASS_HONGSHAN_MOLIANG'),
 ('ABILITY_HSA_MOLIANG_ATTACK_LIMIT', 'CLASS_HONGSHAN_MOLIANG');
INSERT INTO UnitAbilities (UnitAbilityType, Inactive) VALUES
 ('ABILITY_HSA_XIAOYAO_MELEE', 1),
 ('ABILITY_HSA_MOLIANG_ATTACK_LIMIT', 1);
INSERT INTO Modifiers (ModifierId, ModifierType, SubjectRequirementSetId) VALUES
 ('HSA_XIAOYAO_MELEE_STRENGTH', 'MODIFIER_UNIT_ADJUST_COMBAT_STRENGTH', 'HSA_XIAOYAO_MELEE_REQUIREMENTS'),
 ('HSA_MOLIANG_ATTACK_LIMIT', 'MODIFIER_PLAYER_UNIT_ADJUST_CANNOT_ATTACK', NULL);
INSERT INTO ModifierArguments (ModifierId, Name, Value) VALUES
 ('HSA_XIAOYAO_MELEE_STRENGTH', 'Amount', 10),
 ('HSA_MOLIANG_ATTACK_LIMIT', 'Disable', 'true');
INSERT INTO ModifierStrings (ModifierId, Context, Text) VALUES
 ('HSA_XIAOYAO_MELEE_STRENGTH', 'Preview', 'LOC_HSA_PROMO_XIAOYAO_MELEE_PREVIEW');
INSERT INTO UnitAbilityModifiers (UnitAbilityType, ModifierId) VALUES
 ('ABILITY_HSA_XIAOYAO_MELEE', 'HSA_XIAOYAO_MELEE_STRENGTH'),
 ('ABILITY_HSA_MOLIANG_ATTACK_LIMIT', 'HSA_MOLIANG_ATTACK_LIMIT');

-- 点睛 and 写意 (modinfo 97): +1 range each. Retire the 逍遥 range modifier for saved instances.
-- Use the base "adjust attack range" modifier (the Siege promotion Forward Observers uses it).
INSERT INTO Types (Type, Kind) VALUES
	('MODIFIER_HSA_UNIT_ADJUST_ATTACK_RANGE', 'KIND_MODIFIER');
INSERT INTO DynamicModifiers (ModifierType, CollectionType, EffectType)
	SELECT 'MODIFIER_HSA_UNIT_ADJUST_ATTACK_RANGE', 'COLLECTION_OWNER', COALESCE(
		(SELECT EffectType FROM DynamicModifiers WHERE ModifierType = 'MODIFIER_UNIT_ADJUST_ATTACK_RANGE'),
		'EFFECT_ADJUST_UNIT_ATTACK_RANGE');
INSERT INTO Modifiers (ModifierId, ModifierType) VALUES
	('HSA_PROMO_XIAOYAO_RANGE', 'MODIFIER_HSA_UNIT_ADJUST_ATTACK_RANGE'),
	('HSA_PROMO_DIANJING_RANGE', 'MODIFIER_HSA_UNIT_ADJUST_ATTACK_RANGE'),
	('HSA_PROMO_BAIMIAO_RANGE', 'MODIFIER_HSA_UNIT_ADJUST_ATTACK_RANGE');
INSERT INTO ModifierArguments (ModifierId, Name, Value) VALUES
	('HSA_PROMO_XIAOYAO_RANGE', 'Amount', 0),
	('HSA_PROMO_DIANJING_RANGE', 'Amount', 1),
	('HSA_PROMO_BAIMIAO_RANGE', 'Amount', 1);
-- The script turns these abilities on for units with the promotion (SyncMoliang).
INSERT INTO Types (Type, Kind) VALUES
	('ABILITY_HSA_DIANJING_RANGE', 'KIND_ABILITY'),
	('ABILITY_HSA_BAIMIAO_RANGE', 'KIND_ABILITY');
INSERT INTO TypeTags (Type, Tag) VALUES
	('ABILITY_HSA_DIANJING_RANGE', 'CLASS_HONGSHAN_MOLIANG'),
	('ABILITY_HSA_BAIMIAO_RANGE', 'CLASS_HONGSHAN_MOLIANG');
INSERT INTO UnitAbilities (UnitAbilityType, Inactive) VALUES
	('ABILITY_HSA_DIANJING_RANGE', 1),
	('ABILITY_HSA_BAIMIAO_RANGE', 1);
INSERT INTO UnitAbilityModifiers (UnitAbilityType, ModifierId) VALUES
	('ABILITY_HSA_DIANJING_RANGE', 'HSA_PROMO_DIANJING_RANGE'),
	('ABILITY_HSA_BAIMIAO_RANGE', 'HSA_PROMO_BAIMIAO_RANGE');

-- Cancel the saved copy of the retired 逍遥 modifier only when it still grants range.
INSERT INTO Types (Type, Kind) VALUES ('ABILITY_HSA_MOLIANG_LEGACY_XIAOYAO_RANGE', 'KIND_ABILITY');
INSERT INTO TypeTags (Type, Tag) VALUES ('ABILITY_HSA_MOLIANG_LEGACY_XIAOYAO_RANGE', 'CLASS_HONGSHAN_MOLIANG');
INSERT INTO UnitAbilities (UnitAbilityType, Inactive) VALUES ('ABILITY_HSA_MOLIANG_LEGACY_XIAOYAO_RANGE', 1);
INSERT INTO Modifiers (ModifierId, ModifierType)
VALUES ('HSA_MOLIANG_LEGACY_XIAOYAO_RANGE', 'MODIFIER_HSA_UNIT_ADJUST_ATTACK_RANGE');
INSERT INTO ModifierArguments (ModifierId, Name, Value)
VALUES ('HSA_MOLIANG_LEGACY_XIAOYAO_RANGE', 'Amount', -1);
INSERT INTO UnitAbilityModifiers (UnitAbilityType, ModifierId)
VALUES ('ABILITY_HSA_MOLIANG_LEGACY_XIAOYAO_RANGE', 'HSA_MOLIANG_LEGACY_XIAOYAO_RANGE');

-- Existing units can retain a base range of 1 in saves made before the range change.
INSERT INTO Types (Type, Kind) VALUES
	('ABILITY_HSA_MOLIANG_LEGACY_RANGE', 'KIND_ABILITY');
INSERT INTO TypeTags (Type, Tag) VALUES
	('ABILITY_HSA_MOLIANG_LEGACY_RANGE', 'CLASS_HONGSHAN_MOLIANG');
INSERT INTO UnitAbilities (UnitAbilityType, Inactive) VALUES
	('ABILITY_HSA_MOLIANG_LEGACY_RANGE', 1);
INSERT INTO Modifiers (ModifierId, ModifierType) VALUES
	('HSA_MOLIANG_LEGACY_RANGE', 'MODIFIER_HSA_UNIT_ADJUST_ATTACK_RANGE');
INSERT INTO ModifierArguments (ModifierId, Name, Value) VALUES
	('HSA_MOLIANG_LEGACY_RANGE', 'Amount', 1);
INSERT INTO UnitAbilityModifiers (UnitAbilityType, ModifierId) VALUES
	('ABILITY_HSA_MOLIANG_LEGACY_RANGE', 'HSA_MOLIANG_LEGACY_RANGE');

-- Units promoted to 涤尘 before modinfo 82 still hold the retired +1 movement in the save,
-- while UpdateDustAura also gives them +1 from the aura itself. SyncMoliang switches this on
-- for those legacy units so they lose the extra baked point.
INSERT INTO Types (Type, Kind) VALUES
	('ABILITY_HSA_MOLIANG_LEGACY_DICHEN_MOVE', 'KIND_ABILITY');
INSERT INTO TypeTags (Type, Tag) VALUES
	('ABILITY_HSA_MOLIANG_LEGACY_DICHEN_MOVE', 'CLASS_HONGSHAN_MOLIANG');
INSERT INTO UnitAbilities (UnitAbilityType, Inactive) VALUES
	('ABILITY_HSA_MOLIANG_LEGACY_DICHEN_MOVE', 1);
INSERT INTO Modifiers (ModifierId, ModifierType) VALUES
	('HSA_MOLIANG_LEGACY_DICHEN_MOVE', 'MODIFIER_HSA_UNIT_ADJUST_MOVEMENT');
INSERT INTO ModifierArguments (ModifierId, Name, Value) VALUES
	('HSA_MOLIANG_LEGACY_DICHEN_MOVE', 'Amount', -1);
INSERT INTO UnitAbilityModifiers (UnitAbilityType, ModifierId) VALUES
	('ABILITY_HSA_MOLIANG_LEGACY_DICHEN_MOVE', 'HSA_MOLIANG_LEGACY_DICHEN_MOVE');

-- Keep the old migration ability defined for existing saves. SyncMoliang turns it off.
INSERT INTO Types (Type, Kind) VALUES
	('ABILITY_HSA_MOLIANG_LEGACY_DIANJING_ATTACKS', 'KIND_ABILITY');
INSERT INTO TypeTags (Type, Tag) VALUES
	('ABILITY_HSA_MOLIANG_LEGACY_DIANJING_ATTACKS', 'CLASS_HONGSHAN_MOLIANG');
INSERT INTO UnitAbilities (UnitAbilityType, Inactive) VALUES
	('ABILITY_HSA_MOLIANG_LEGACY_DIANJING_ATTACKS', 1);
INSERT INTO Modifiers (ModifierId, ModifierType) VALUES
	('HSA_MOLIANG_LEGACY_DIANJING_ATTACKS', 'MODIFIER_UNIT_ADJUST_NUM_ATTACKS');
INSERT INTO ModifierArguments (ModifierId, Name, Value) VALUES
	('HSA_MOLIANG_LEGACY_DIANJING_ATTACKS', 'Amount', 0);
INSERT INTO UnitAbilityModifiers (UnitAbilityType, ModifierId) VALUES
	('ABILITY_HSA_MOLIANG_LEGACY_DIANJING_ATTACKS', 'HSA_MOLIANG_LEGACY_DIANJING_ATTACKS');

-- 写意 (BAIMIAO) sees through woods and rainforest: the Recon promotion Sentry's effects, copied
INSERT INTO UnitPromotionModifiers (UnitPromotionType, ModifierId)
	SELECT 'PROMOTION_HSA_BAIMIAO', ModifierId FROM UnitPromotionModifiers WHERE UnitPromotionType = 'PROMOTION_SENTRY'
	AND EXISTS (SELECT 1 FROM UnitPromotions WHERE UnitPromotionType = 'PROMOTION_HSA_BAIMIAO');

-- last: switch 墨魉 to its own tree (only if the class row made it in)
UPDATE Units SET PromotionClass = 'PROMOTION_CLASS_HSA_MOLIANG'
	WHERE UnitType = 'UNIT_HONGSHAN_MOLIANG'
	  AND EXISTS (SELECT 1 FROM UnitPromotionClasses WHERE PromotionClassType = 'PROMOTION_CLASS_HSA_MOLIANG');

-- Freehand Brushwork alone gains +1 sight from Spyglass. A balance mod may have
-- already added this modifier to Sentry, in which case the copy above attached it.
INSERT INTO UnitPromotionModifiers (UnitPromotionType, ModifierId)
    SELECT p.UnitPromotionType, m.ModifierId FROM UnitPromotions p CROSS JOIN Modifiers m
    WHERE p.UnitPromotionType = 'PROMOTION_HSA_BAIMIAO'
      AND m.ModifierId = 'SPYGLASS_BONUS_SIGHT'
      AND NOT EXISTS (
          SELECT 1 FROM UnitPromotionModifiers AS bound
          WHERE bound.UnitPromotionType = p.UnitPromotionType AND bound.ModifierId = m.ModifierId
      );

INSERT INTO Modifiers (ModifierId, ModifierType) VALUES
    ('HSA_PROMO_QIBI_CS', 'MODIFIER_UNIT_ADJUST_COMBAT_STRENGTH');
INSERT INTO ModifierArguments (ModifierId, Name, Value) VALUES
    ('HSA_PROMO_QIBI_CS', 'Amount', 0); -- retire the old bonus in saved instances
INSERT INTO ModifierStrings (ModifierId, Context, Text) VALUES
    ('HSA_PROMO_QIBI_CS', 'Preview', 'LOC_HSA_PROMO_QIBI_PREVIEW');

CREATE TEMP TABLE HSA_CombatAbilities (Suffix TEXT, ModID TEXT, Label TEXT);
INSERT INTO HSA_CombatAbilities VALUES
 ('ZIZAI','HSA_PROMO_ZIZAI_CS','LOC_PROMOTION_HSA_ZIZAI_NAME'),
 ('QIBI','HSA_PROMO_QIBI_CS','LOC_PROMOTION_HSA_QIBI_NAME');
INSERT INTO Types(Type,Kind) SELECT 'ABILITY_HSA_'||Suffix,'KIND_ABILITY' FROM HSA_CombatAbilities;
INSERT INTO UnitAbilities(UnitAbilityType,Name,Description,Inactive)
 SELECT 'ABILITY_HSA_'||Suffix,Label,Label,1 FROM HSA_CombatAbilities;
INSERT INTO TypeTags(Type,Tag) SELECT 'ABILITY_HSA_'||Suffix,'CLASS_HONGSHAN_MOLIANG' FROM HSA_CombatAbilities;
INSERT INTO UnitAbilityModifiers(UnitAbilityType,ModifierId) SELECT 'ABILITY_HSA_'||Suffix,ModID FROM HSA_CombatAbilities;
DELETE FROM UnitPromotionModifiers WHERE ModifierId IN ('HSA_PROMO_ZIZAI_CS','HSA_PROMO_QIBI_CS');
DROP TABLE HSA_CombatAbilities;

-- 写意 (modinfo 82): +2 sight in all, and sight passes through every tile (mountains and other
-- terrain, woods and every other feature), like an aircraft's unobstructed view. The promotion
-- keeps the Spyglass / Sentry effects above (+1 sight, through woods and rainforest); this ability
-- adds the second point of sight and the rest. Switched on by SyncMoliang, so units promoted in
-- older saves get it too.
INSERT INTO Types (Type, Kind) VALUES ('ABILITY_HSA_BAIMIAO_VIEW', 'KIND_ABILITY');
INSERT INTO TypeTags (Type, Tag) VALUES ('ABILITY_HSA_BAIMIAO_VIEW', 'CLASS_HONGSHAN_MOLIANG');
INSERT INTO UnitAbilities (UnitAbilityType, Name, Description, Inactive) VALUES
    ('ABILITY_HSA_BAIMIAO_VIEW', NULL, NULL, 1);
INSERT INTO Modifiers (ModifierId, ModifierType) VALUES
    ('HSA_BAIMIAO_SIGHT', 'MODIFIER_PLAYER_UNIT_ADJUST_SIGHT'),
    ('HSA_BAIMIAO_SEE_FEATURES', 'MODIFIER_PLAYER_UNIT_ADJUST_SEE_THROUGH_FEATURES'),
    ('HSA_BAIMIAO_SEE_TERRAIN', 'MODIFIER_PLAYER_UNIT_ADJUST_SEE_THROUGH_TERRAIN');
INSERT INTO ModifierArguments (ModifierId, Name, Value) VALUES
    ('HSA_BAIMIAO_SIGHT', 'Amount', 1),
    ('HSA_BAIMIAO_SEE_FEATURES', 'CanSee', 1),
    ('HSA_BAIMIAO_SEE_TERRAIN', 'CanSee', 1);
INSERT INTO UnitAbilityModifiers (UnitAbilityType, ModifierId) VALUES
    ('ABILITY_HSA_BAIMIAO_VIEW', 'HSA_BAIMIAO_SIGHT'),
    ('ABILITY_HSA_BAIMIAO_VIEW', 'HSA_BAIMIAO_SEE_FEATURES'),
    ('ABILITY_HSA_BAIMIAO_VIEW', 'HSA_BAIMIAO_SEE_TERRAIN');
