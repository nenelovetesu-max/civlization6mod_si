-- Great Generals grant their stock passive abilities directly to nearby Moliang across all eras.
-- Using the stock abilities also shares the engine's normal non-stacking behaviour.
INSERT INTO Requirements(RequirementId,RequirementType) VALUES
 ('HSA_GG_TARGET','REQUIREMENT_UNIT_TYPE_MATCHES'),('HSA_GG_DISTANCE','REQUIREMENT_PLOT_ADJACENT_TO_OWNER');
INSERT INTO RequirementArguments(RequirementId,Name,Value) VALUES
 ('HSA_GG_TARGET','UnitType','UNIT_HONGSHAN_MOLIANG'),('HSA_GG_DISTANCE','MinDistance',0),('HSA_GG_DISTANCE','MaxDistance',2);
INSERT INTO RequirementSets VALUES ('HSA_GG_NEAR_MOLIANG','REQUIREMENTSET_TEST_ALL');
INSERT INTO RequirementSetRequirements VALUES ('HSA_GG_NEAR_MOLIANG','HSA_GG_TARGET'),('HSA_GG_NEAR_MOLIANG','HSA_GG_DISTANCE');
-- Open every era's Great General birth-aura set (Classical..Information, plus mods) directly to Moliang,
-- keeping PromotionClass = 'PROMOTION_CLASS_HSA_MOLIANG' so Melee production policy cards do not apply.
-- Great Admirals use AOE_*_SEA_REQUIREMENTS which still enforce DOMAIN_SEA, so land Moliang stays excluded.
INSERT OR IGNORE INTO RequirementSetRequirements(RequirementSetId,RequirementId)
 SELECT DISTINCT rsr.RequirementSetId,'HSA_GG_TARGET'
 FROM RequirementSetRequirements rsr
 JOIN Requirements r ON r.RequirementId=rsr.RequirementId
 JOIN RequirementSets rs ON rs.RequirementSetId=rsr.RequirementSetId
 WHERE r.RequirementType='REQUIREMENT_UNIT_ERA_TYPE_MATCHES'
   AND rs.RequirementSetType='REQUIREMENTSET_TEST_ANY'
   AND rsr.RequirementSetId LIKE 'AOE_%_REQUIREMENTS';
INSERT INTO Modifiers(ModifierId,ModifierType,SubjectRequirementSetId)
 SELECT 'HSA_GRANT_'||UnitAbilityType,'MODIFIER_PLAYER_UNITS_GRANT_ABILITY','HSA_GG_NEAR_MOLIANG'
 FROM UnitAbilities WHERE UnitAbilityType IN ('ABILITY_GREAT_GENERAL_STRENGTH','ABILITY_GREAT_GENERAL_MOVEMENT');
-- Tag Moliang's class on stock, active, DLC and mod Great General abilities alongside its CLASS_MELEE tag.
INSERT OR IGNORE INTO TypeTags(Type,Tag)
 SELECT UnitAbilityType,'CLASS_HONGSHAN_MOLIANG' FROM UnitAbilities WHERE UnitAbilityType IN (
  'ABILITY_GREAT_GENERAL_STRENGTH',
  'ABILITY_GREAT_GENERAL_MOVEMENT',
  'ABILITY_TIMUR_BONUS_EXPERIENCE',
  'ABILITY_JOHN_MONASH_BONUS_EXPERIENCE',
  'ABILITY_GEORGY_ZHUKOV_FLANKING_BONUS',
  'ABILITY_VIJAYA_WIMALARATNE_BONUS_EXPERIENCE',
  'ABILITY_COMANDANTE_AOE_STRENGTH',
  'ABILITY_COMANDANTE_AOE_MOVEMENT',
  'ABILITY_COMMANDANTE_MELEE_ANTICAV_BUFF',
  'ABILITY_GENERAL_GUARD_STRENGTH',
  'ABILITY_KEQING_AOE_STRENGTH',
  'ABILITY_KEQING_AOE_MOVEMENT',
  'ABILITY_REVOLUTIONIST_AOE_STRENGTH'
 );
INSERT INTO ModifierArguments(ModifierId,Name,Value)
 SELECT ModifierId,'AbilityType',substr(ModifierId,11) FROM Modifiers WHERE SubjectRequirementSetId='HSA_GG_NEAR_MOLIANG';
-- Anchor both effects on the general's map unit as well (synced for old saves in Hongshan_Gameplay.lua).
INSERT INTO Tags(Tag,Vocabulary) VALUES ('CLASS_HSA_GENERAL_SOURCE','ABILITY_CLASS');
INSERT INTO Types(Type,Kind) VALUES ('ABILITY_HSA_GENERAL_SOURCE','KIND_ABILITY');
INSERT INTO UnitAbilities(UnitAbilityType,Name,Description,Inactive) VALUES
 ('ABILITY_HSA_GENERAL_SOURCE','LOC_GREAT_PERSON_CLASS_GENERAL_NAME','LOC_HSA_GG_SOURCE',0);
INSERT INTO TypeTags(Type,Tag) VALUES ('ABILITY_HSA_GENERAL_SOURCE','CLASS_HSA_GENERAL_SOURCE');
INSERT OR IGNORE INTO TypeTags(Type,Tag)
 SELECT UnitType,'CLASS_HSA_GENERAL_SOURCE' FROM Units
 WHERE UnitType='UNIT_GREAT_GENERAL'
    OR UnitType IN (SELECT Type FROM TypeTags WHERE Tag='CLASS_GREAT_GENERAL')
    OR UnitType IN (SELECT UnitType FROM GreatPersonClasses WHERE GreatPersonClassType='GREAT_PERSON_CLASS_GENERAL');
INSERT INTO UnitAbilityModifiers(UnitAbilityType,ModifierId)
 SELECT 'ABILITY_HSA_GENERAL_SOURCE',ModifierId FROM Modifiers WHERE SubjectRequirementSetId='HSA_GG_NEAR_MOLIANG';
INSERT OR REPLACE INTO GlobalParameters(Name,Value)
 SELECT 'HSA_GG_AURA_SETS',
  (SELECT COUNT(*) FROM Modifiers WHERE SubjectRequirementSetId='HSA_GG_NEAR_MOLIANG')
  + (SELECT COUNT(*) FROM RequirementSetRequirements WHERE RequirementId='HSA_GG_TARGET' AND RequirementSetId LIKE 'AOE_%_REQUIREMENTS');
