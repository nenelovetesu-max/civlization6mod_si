-- Great Generals grant their stock passive abilities directly to nearby Moliang.
-- Using the stock abilities also shares the engine's normal non-stacking behaviour.
INSERT INTO Requirements(RequirementId,RequirementType) VALUES
 ('HSA_GG_TARGET','REQUIREMENT_UNIT_TYPE_MATCHES'),('HSA_GG_DISTANCE','REQUIREMENT_PLOT_ADJACENT_TO_OWNER');
INSERT INTO RequirementArguments(RequirementId,Name,Value) VALUES
 ('HSA_GG_TARGET','UnitType','UNIT_HONGSHAN_MOLIANG'),('HSA_GG_DISTANCE','MinDistance',0),('HSA_GG_DISTANCE','MaxDistance',2);
INSERT INTO RequirementSets VALUES ('HSA_GG_NEAR_MOLIANG','REQUIREMENTSET_TEST_ALL');
INSERT INTO RequirementSetRequirements VALUES ('HSA_GG_NEAR_MOLIANG','HSA_GG_TARGET'),('HSA_GG_NEAR_MOLIANG','HSA_GG_DISTANCE');
INSERT INTO Modifiers(ModifierId,ModifierType,SubjectRequirementSetId)
 SELECT 'HSA_GRANT_'||UnitAbilityType,'MODIFIER_PLAYER_UNITS_GRANT_ABILITY','HSA_GG_NEAR_MOLIANG'
 FROM UnitAbilities WHERE UnitAbilityType IN ('ABILITY_GREAT_GENERAL_STRENGTH','ABILITY_GREAT_GENERAL_MOVEMENT');
INSERT OR IGNORE INTO TypeTags(Type,Tag)
 SELECT UnitAbilityType,'CLASS_HONGSHAN_MOLIANG' FROM UnitAbilities WHERE UnitAbilityType IN ('ABILITY_GREAT_GENERAL_STRENGTH','ABILITY_GREAT_GENERAL_MOVEMENT');
INSERT INTO ModifierArguments(ModifierId,Name,Value)
 SELECT ModifierId,'AbilityType',substr(ModifierId,11) FROM Modifiers WHERE SubjectRequirementSetId='HSA_GG_NEAR_MOLIANG';
-- Anchor both effects on the general's map unit (including generals in existing saves).
INSERT INTO Tags(Tag,Vocabulary) VALUES ('CLASS_HSA_GENERAL_SOURCE','ABILITY_CLASS');
INSERT INTO Types(Type,Kind) VALUES ('ABILITY_HSA_GENERAL_SOURCE','KIND_ABILITY');
INSERT INTO UnitAbilities(UnitAbilityType,Name,Description,Inactive) VALUES
 ('ABILITY_HSA_GENERAL_SOURCE','LOC_GREAT_PERSON_CLASS_GENERAL_NAME','LOC_HSA_GG_SOURCE',0);
INSERT INTO TypeTags(Type,Tag) VALUES ('ABILITY_HSA_GENERAL_SOURCE','CLASS_HSA_GENERAL_SOURCE');
INSERT OR IGNORE INTO TypeTags(Type,Tag) SELECT UnitType,'CLASS_HSA_GENERAL_SOURCE' FROM Units WHERE UnitType='UNIT_GREAT_GENERAL' OR UnitType IN (SELECT Type FROM TypeTags WHERE Tag='CLASS_GREAT_GENERAL');
INSERT INTO UnitAbilityModifiers(UnitAbilityType,ModifierId)
 SELECT 'ABILITY_HSA_GENERAL_SOURCE',ModifierId FROM Modifiers WHERE SubjectRequirementSetId='HSA_GG_NEAR_MOLIANG';
INSERT OR REPLACE INTO GlobalParameters(Name,Value) SELECT 'HSA_GG_AURA_SETS',COUNT(*) FROM Modifiers WHERE SubjectRequirementSetId='HSA_GG_NEAR_MOLIANG';
