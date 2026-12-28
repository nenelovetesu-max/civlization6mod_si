-- Balance mods can overwrite unique Neighborhoods after they are registered.
-- Keep the earlier unlock and set the base cost to the final Neighborhood's (modinfo 82; 90% of it
-- before), while preserving any ruleset changes to district cost progression.
UPDATE Districts
SET PrereqTech = CASE WHEN EXISTS (SELECT 1 FROM Civics WHERE CivicType = 'CIVIC_FEUDALISM')
                      THEN NULL ELSE PrereqTech END,
    PrereqCivic = COALESCE((SELECT CivicType FROM Civics WHERE CivicType = 'CIVIC_FEUDALISM'), PrereqCivic),
    Cost = (SELECT Cost FROM Districts WHERE DistrictType = 'DISTRICT_NEIGHBORHOOD')
WHERE DistrictType = 'DISTRICT_HONGSHAN_YUANYUAN'
  AND EXISTS (SELECT 1 FROM Districts WHERE DistrictType = 'DISTRICT_NEIGHBORHOOD');

-- Reapply the shared Fireworks price after balance mods update the project table.
UPDATE Projects
SET Cost = 50,
    CostProgressionModel = 'COST_PROGRESSION_GAME_PROGRESS',
    CostProgressionParam1 = 1500
WHERE ProjectType = 'PROJECT_HONGSHAN_FIREWORKS';

-- The gameplay script grants shared points instead of fixed points by class.
DELETE FROM Project_GreatPersonPoints WHERE ProjectType = 'PROJECT_HONGSHAN_FIREWORKS';

-- 墨魉's numbers (Hongshan_Unit.sql), set again in case a balance mod rewrote the unit table:
-- cost 50, +20 for every 墨魉 trained or bought (modinfo 123; 60 / +20 in 122, 60 / +30 in 121,
-- 60 / +60 in 93-120), maintenance 5,
-- melee 25, ranged 15, range 2.
UPDATE Units
SET Cost = 50,
    CostProgressionModel = 'COST_PROGRESSION_PREVIOUS_COPIES',
    CostProgressionParam1 = 20,
    Maintenance = 5,
    Combat = 25,
    RangedCombat = 15,
    Range = 2
WHERE UnitType = 'UNIT_HONGSHAN_MOLIANG';

INSERT OR IGNORE INTO UnitAiInfos(UnitType,AiType)
SELECT 'UNIT_HONGSHAN_MOLIANG',AiType FROM UnitAiInfos WHERE UnitType='UNIT_SLINGER' AND AiType='UNITAI_RANGED';

-- A late-built recipient class includes unique units and additional unit eras.
INSERT OR IGNORE INTO Tags(Tag,Vocabulary) VALUES ('CLASS_HSA_DUST_RECIPIENT','ABILITY_CLASS');
INSERT OR IGNORE INTO TypeTags(Type,Tag) SELECT UnitType,'CLASS_HSA_DUST_RECIPIENT' FROM Units
 WHERE Combat>0 OR RangedCombat>0 OR Bombard>0 OR AntiAirCombat>0;
-- Attach move-after-attack to 逍遥 after balance mods (remove any stray innate copy if present).
DELETE FROM UnitAbilityModifiers WHERE UnitAbilityType='ABILITY_HONGSHAN_MOLIANG_TERRAIN' AND ModifierId='COSSACK_MOVE_AND_ATTACK';
INSERT OR IGNORE INTO UnitPromotionModifiers(UnitPromotionType,ModifierId)
 SELECT 'PROMOTION_HSA_XIAOYAO',ModifierId FROM Modifiers WHERE ModifierId='COSSACK_MOVE_AND_ATTACK'
 AND EXISTS (SELECT 1 FROM UnitPromotions WHERE UnitPromotionType='PROMOTION_HSA_XIAOYAO');

-- Distinct owner-only strength modifiers for the bits of the adjacent source count.
CREATE TEMP TABLE HSA_DustBits AS
WITH RECURSIVE Bits(n) AS (VALUES(1) UNION ALL SELECT n*2 FROM Bits WHERE n<128)
SELECT n, 'ABILITY_HSA_DUST_' || n AS ability, 'HSA_DUST_CS_' || n AS modifier FROM Bits;
INSERT INTO Types(Type,Kind) SELECT ability,'KIND_ABILITY' FROM HSA_DustBits;
INSERT INTO UnitAbilities(UnitAbilityType,Name,Description,Inactive)
 SELECT ability,'LOC_PROMOTION_HSA_DICHEN_NAME',NULL,1 FROM HSA_DustBits;
INSERT INTO TypeTags(Type,Tag) SELECT ability,'CLASS_HSA_DUST_RECIPIENT' FROM HSA_DustBits;
INSERT INTO Modifiers(ModifierId,ModifierType) SELECT modifier,'MODIFIER_UNIT_ADJUST_COMBAT_STRENGTH' FROM HSA_DustBits;
INSERT INTO ModifierArguments(ModifierId,Name,Value) SELECT modifier,'Amount',n*2 FROM HSA_DustBits;
INSERT INTO ModifierStrings(ModifierId,Context,Text) SELECT modifier,'Preview','LOC_HSA_PROMO_DICHEN_AURA_PREVIEW' FROM HSA_DustBits;
INSERT INTO UnitAbilityModifiers(UnitAbilityType,ModifierId) SELECT ability,modifier FROM HSA_DustBits;
DROP TABLE HSA_DustBits;

-- 涤尘 (modinfo 82): the aura also gives +1 movement per source, encoded with the same bits.
CREATE TEMP TABLE HSA_DustMoveBits AS
WITH RECURSIVE Bits(n) AS (VALUES(1) UNION ALL SELECT n*2 FROM Bits WHERE n<128)
SELECT n, 'ABILITY_HSA_DUST_MOVE_' || n AS ability, 'HSA_DUST_MOVE_' || n AS modifier FROM Bits;
INSERT INTO Types(Type,Kind) SELECT ability,'KIND_ABILITY' FROM HSA_DustMoveBits;
INSERT INTO UnitAbilities(UnitAbilityType,Name,Description,Inactive)
 SELECT ability,'LOC_PROMOTION_HSA_DICHEN_NAME',NULL,1 FROM HSA_DustMoveBits;
INSERT INTO TypeTags(Type,Tag) SELECT ability,'CLASS_HSA_DUST_RECIPIENT' FROM HSA_DustMoveBits;
INSERT INTO Modifiers(ModifierId,ModifierType) SELECT modifier,'MODIFIER_HSA_UNIT_ADJUST_MOVEMENT' FROM HSA_DustMoveBits;
INSERT INTO ModifierArguments(ModifierId,Name,Value) SELECT modifier,'Amount',n FROM HSA_DustMoveBits;
INSERT INTO UnitAbilityModifiers(UnitAbilityType,ModifierId) SELECT ability,modifier FROM HSA_DustMoveBits;
DROP TABLE HSA_DustMoveBits;
