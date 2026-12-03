-- Balance mods can overwrite unique Neighborhoods after they are registered.
-- Keep the earlier unlock and set the base cost to 90% of the final Neighborhood's (rounded),
-- while preserving any ruleset changes to district cost progression.
UPDATE Districts
SET PrereqTech = CASE WHEN EXISTS (SELECT 1 FROM Civics WHERE CivicType = 'CIVIC_FEUDALISM')
                      THEN NULL ELSE PrereqTech END,
    PrereqCivic = COALESCE((SELECT CivicType FROM Civics WHERE CivicType = 'CIVIC_FEUDALISM'), PrereqCivic),
    Cost = (SELECT CAST(ROUND(Cost * 0.9) AS INTEGER) FROM Districts WHERE DistrictType = 'DISTRICT_NEIGHBORHOOD')
WHERE DistrictType = 'DISTRICT_HONGSHAN_YUANYUAN'
  AND EXISTS (SELECT 1 FROM Districts WHERE DistrictType = 'DISTRICT_NEIGHBORHOOD');

-- Read the same template as Hongshan_Project.sql after balance mods have set its cost.
WITH Template AS (
    SELECT Cost, CostProgressionModel, CostProgressionParam1
    FROM Projects
    WHERE ProjectType IN ('PROJECT_ENHANCE_DISTRICT_THEATER', 'PROJECT_ENHANCE_DISTRICT_CAMPUS',
                          'PROJECT_ENHANCE_DISTRICT_HOLY_SITE', 'PROJECT_ENHANCE_DISTRICT_COMMERCIAL_HUB')
    ORDER BY (ProjectType = 'PROJECT_ENHANCE_DISTRICT_THEATER') DESC, ProjectType
    LIMIT 1
)
UPDATE Projects
SET Cost = (SELECT Cost * 2 FROM Template),
    CostProgressionModel = (SELECT CostProgressionModel FROM Template),
    CostProgressionParam1 = (SELECT CostProgressionParam1 FROM Template)
WHERE ProjectType = 'PROJECT_HONGSHAN_FIREWORKS' AND EXISTS (SELECT 1 FROM Template);

-- Read the same template as Hongshan_Project_Rewards.sql after balance mods have adjusted Great Person points.
WITH GPPTemplate AS (
    SELECT Points, PointProgressionModel, PointProgressionParam1
    FROM Project_GreatPersonPoints
    WHERE ProjectType IN ('PROJECT_ENHANCE_DISTRICT_THEATER', 'PROJECT_ENHANCE_DISTRICT_CAMPUS',
                          'PROJECT_ENHANCE_DISTRICT_HOLY_SITE', 'PROJECT_ENHANCE_DISTRICT_COMMERCIAL_HUB')
    ORDER BY (ProjectType = 'PROJECT_ENHANCE_DISTRICT_THEATER') DESC, ProjectType
    LIMIT 1
)
UPDATE Project_GreatPersonPoints
SET Points = (SELECT MAX(1, CAST(ROUND(Points * 2.0 / 3) AS INTEGER)) FROM GPPTemplate),
    PointProgressionModel = (SELECT PointProgressionModel FROM GPPTemplate),
    PointProgressionParam1 = (SELECT PointProgressionParam1 FROM GPPTemplate)
WHERE ProjectType = 'PROJECT_HONGSHAN_FIREWORKS'
  AND GreatPersonClassType IN ('GREAT_PERSON_CLASS_SCIENTIST', 'GREAT_PERSON_CLASS_ENGINEER')
  AND EXISTS (SELECT 1 FROM GPPTemplate);

-- 墨魉's numbers (Hongshan_Unit.sql), set again in case a balance mod rewrote the unit table:
-- cost 200, +60 for every 墨魉 trained or bought, maintenance 5, melee 25, ranged 15, range 1.
UPDATE Units
SET Cost = 200,
    CostProgressionModel = 'COST_PROGRESSION_PREVIOUS_COPIES',
    CostProgressionParam1 = 60,
    Maintenance = 5,
    Combat = 25,
    RangedCombat = 15,
    Range = 1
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
