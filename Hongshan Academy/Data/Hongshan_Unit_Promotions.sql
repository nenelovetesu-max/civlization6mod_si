-- 宏山科学院 · 祀 (Hongshan Academy - Si) v0.6.29
-- 墨魉 promotion tree (PROMOTION_CLASS_HSA_MOLIANG).
--   left : 自在 (+7 strength) -> 涤尘 (+1 move, adjacent friendly units +1 strength)
--          -> 逍遥 (+1 move, it can move after attacking, +1 charge)
--   right: 研墨 (wonder speed-up + 1 charge, Pyramids bonus) -> 起笔 (+1 move, +2 strength)
--          -> 写意 (key BAIMIAO: +1 charge, a new 墨魉 appears in the capital, +1 sight and
--             sees through woods and rainforest: the Spyglass / Sentry effects, copied)
--   final: 点睛 (needs 逍遥 or 写意): +1 move, +1 range, +1 build charge on promotion,
--          attacks cost 1 movement even in enemy ZOC; moving still follows normal ZOC rules,
--          while movement is left it can attack again (up to 2 extra attacks, moved here
--          from 逍遥 in v0.6.29), +3 strength and +2 charges per era (including the Ancient and current eras)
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
	Level             = 2,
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
	Level             = 3,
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

-- prerequisites (two rows for 点睛 = either one is enough)
INSERT INTO UnitPromotionPrereqs (UnitPromotion, PrereqUnitPromotion)
	SELECT 'PROMOTION_HSA_DICHEN', 'PROMOTION_HSA_ZIZAI'
	WHERE EXISTS (SELECT 1 FROM UnitPromotions WHERE UnitPromotionType = 'PROMOTION_HSA_DICHEN') AND EXISTS (SELECT 1 FROM UnitPromotions WHERE UnitPromotionType = 'PROMOTION_HSA_ZIZAI');
INSERT INTO UnitPromotionPrereqs (UnitPromotion, PrereqUnitPromotion)
	SELECT 'PROMOTION_HSA_XIAOYAO', 'PROMOTION_HSA_DICHEN'
	WHERE EXISTS (SELECT 1 FROM UnitPromotions WHERE UnitPromotionType = 'PROMOTION_HSA_XIAOYAO') AND EXISTS (SELECT 1 FROM UnitPromotions WHERE UnitPromotionType = 'PROMOTION_HSA_DICHEN');
INSERT INTO UnitPromotionPrereqs (UnitPromotion, PrereqUnitPromotion)
	SELECT 'PROMOTION_HSA_QIBI', 'PROMOTION_HSA_YANMO'
	WHERE EXISTS (SELECT 1 FROM UnitPromotions WHERE UnitPromotionType = 'PROMOTION_HSA_QIBI') AND EXISTS (SELECT 1 FROM UnitPromotions WHERE UnitPromotionType = 'PROMOTION_HSA_YANMO');
INSERT INTO UnitPromotionPrereqs (UnitPromotion, PrereqUnitPromotion)
	SELECT 'PROMOTION_HSA_BAIMIAO', 'PROMOTION_HSA_QIBI'
	WHERE EXISTS (SELECT 1 FROM UnitPromotions WHERE UnitPromotionType = 'PROMOTION_HSA_BAIMIAO') AND EXISTS (SELECT 1 FROM UnitPromotions WHERE UnitPromotionType = 'PROMOTION_HSA_QIBI');
INSERT INTO UnitPromotionPrereqs (UnitPromotion, PrereqUnitPromotion)
	SELECT 'PROMOTION_HSA_DIANJING', 'PROMOTION_HSA_XIAOYAO'
	WHERE EXISTS (SELECT 1 FROM UnitPromotions WHERE UnitPromotionType = 'PROMOTION_HSA_DIANJING') AND EXISTS (SELECT 1 FROM UnitPromotions WHERE UnitPromotionType = 'PROMOTION_HSA_XIAOYAO');
INSERT INTO UnitPromotionPrereqs (UnitPromotion, PrereqUnitPromotion)
	SELECT 'PROMOTION_HSA_DIANJING', 'PROMOTION_HSA_BAIMIAO'
	WHERE EXISTS (SELECT 1 FROM UnitPromotions WHERE UnitPromotionType = 'PROMOTION_HSA_DIANJING') AND EXISTS (SELECT 1 FROM UnitPromotions WHERE UnitPromotionType = 'PROMOTION_HSA_BAIMIAO');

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
	('HSA_PROMO_DICHEN_MOVE', 'Amount', 1),
	('HSA_PROMO_QIBI_MOVE', 'Amount', 1),
	('HSA_PROMO_DIANJING_MOVE', 'Amount', 1),
	('HSA_PROMO_XIAOYAO_MOVE', 'Amount', 1),
	('HSA_PROMO_DICHEN_AURA', 'ModifierId', 'HSA_DUST_STRENGTH'),
	('HSA_DUST_STRENGTH', 'Amount', 1);
INSERT INTO ModifierStrings (ModifierId, Context, Text) VALUES
	('HSA_PROMO_ZIZAI_CS', 'Preview', 'LOC_HSA_PROMO_ZIZAI_PREVIEW'),
	('HSA_PROMO_DICHEN_AURA', 'Preview', 'LOC_HSA_PROMO_DICHEN_AURA_PREVIEW'),
	('HSA_DUST_STRENGTH', 'Preview', 'LOC_HSA_PROMO_DICHEN_AURA_PREVIEW');

INSERT INTO UnitPromotionModifiers (UnitPromotionType, ModifierId)
	SELECT 'PROMOTION_HSA_ZIZAI', 'HSA_PROMO_ZIZAI_CS' WHERE EXISTS (SELECT 1 FROM UnitPromotions WHERE UnitPromotionType = 'PROMOTION_HSA_ZIZAI');
INSERT INTO UnitPromotionModifiers (UnitPromotionType, ModifierId)
	SELECT 'PROMOTION_HSA_DICHEN', 'HSA_PROMO_DICHEN_MOVE' WHERE EXISTS (SELECT 1 FROM UnitPromotions WHERE UnitPromotionType = 'PROMOTION_HSA_DICHEN');
INSERT INTO UnitPromotionModifiers (UnitPromotionType, ModifierId)
	SELECT 'PROMOTION_HSA_QIBI', 'HSA_PROMO_QIBI_MOVE' WHERE EXISTS (SELECT 1 FROM UnitPromotions WHERE UnitPromotionType = 'PROMOTION_HSA_QIBI');
INSERT INTO UnitPromotionModifiers (UnitPromotionType, ModifierId)
	SELECT 'PROMOTION_HSA_DIANJING', 'HSA_PROMO_DIANJING_MOVE' WHERE EXISTS (SELECT 1 FROM UnitPromotions WHERE UnitPromotionType = 'PROMOTION_HSA_DIANJING');

-- 逍遥: +1 movement, and (below) it can move after attacking. Its extra attacks moved to
-- 点睛 in v0.6.29; its charge comes from the Lua script.
INSERT INTO UnitPromotionModifiers (UnitPromotionType, ModifierId)
	SELECT 'PROMOTION_HSA_XIAOYAO', 'HSA_PROMO_XIAOYAO_MOVE' WHERE EXISTS (SELECT 1 FROM UnitPromotions WHERE UnitPromotionType = 'PROMOTION_HSA_XIAOYAO');

-- Extra attacks use the engine's movement and attack counter.
INSERT INTO Modifiers (ModifierId,ModifierType) VALUES
 ('HSA_DIANJING_EXTRA_ATTACKS','MODIFIER_UNIT_ADJUST_NUM_ATTACKS');
INSERT INTO ModifierArguments (ModifierId,Name,Value) VALUES ('HSA_DIANJING_EXTRA_ATTACKS','Amount',2);
INSERT INTO UnitPromotionModifiers VALUES ('PROMOTION_HSA_DIANJING','HSA_DIANJING_EXTRA_ATTACKS');

-- 点睛: +1 range (for the ranged attack). Our own type, with the effect of the base
-- "adjust attack range" modifier (the Siege promotion Forward Observers uses it).
INSERT INTO Types (Type, Kind) VALUES
	('MODIFIER_HSA_UNIT_ADJUST_ATTACK_RANGE', 'KIND_MODIFIER');
INSERT INTO DynamicModifiers (ModifierType, CollectionType, EffectType)
	SELECT 'MODIFIER_HSA_UNIT_ADJUST_ATTACK_RANGE', 'COLLECTION_OWNER', COALESCE(
		(SELECT EffectType FROM DynamicModifiers WHERE ModifierType = 'MODIFIER_UNIT_ADJUST_ATTACK_RANGE'),
		'EFFECT_ADJUST_UNIT_ATTACK_RANGE');
INSERT INTO Modifiers (ModifierId, ModifierType) VALUES
	('HSA_PROMO_DIANJING_RANGE', 'MODIFIER_HSA_UNIT_ADJUST_ATTACK_RANGE');
INSERT INTO ModifierArguments (ModifierId, Name, Value) VALUES
	('HSA_PROMO_DIANJING_RANGE', 'Amount', 1);
INSERT INTO UnitPromotionModifiers (UnitPromotionType, ModifierId)
	SELECT 'PROMOTION_HSA_DIANJING', 'HSA_PROMO_DIANJING_RANGE' WHERE EXISTS (SELECT 1 FROM UnitPromotions WHERE UnitPromotionType = 'PROMOTION_HSA_DIANJING');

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
    ('HSA_PROMO_QIBI_CS', 'Amount', 2);
INSERT INTO UnitPromotionModifiers (UnitPromotionType, ModifierId)
    SELECT 'PROMOTION_HSA_QIBI', 'HSA_PROMO_QIBI_CS'
    WHERE EXISTS (SELECT 1 FROM UnitPromotions WHERE UnitPromotionType = 'PROMOTION_HSA_QIBI');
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
