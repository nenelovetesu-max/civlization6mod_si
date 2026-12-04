-- 壤流不息: base city Science and Production +10% each, plus +1% Science and +1% Production per completed
-- building in the City Center and Government Plaza (v0.6.32-fix45; before: Production +5%, and only Science got
-- the +1% per building).
INSERT INTO Modifiers (ModifierId, ModifierType)
VALUES ('HSA_CIV_SCIENCE', 'MODIFIER_PLAYER_CITIES_ADJUST_CITY_YIELD_MODIFIER'),
       ('HSA_CIV_PRODUCTION', 'MODIFIER_PLAYER_CITIES_ADJUST_CITY_YIELD_MODIFIER');
INSERT INTO ModifierArguments (ModifierId, Name, Value)
VALUES ('HSA_CIV_SCIENCE', 'YieldType', 'YIELD_SCIENCE'), ('HSA_CIV_SCIENCE', 'Amount', 10),
       ('HSA_CIV_PRODUCTION', 'YieldType', 'YIELD_PRODUCTION'), ('HSA_CIV_PRODUCTION', 'Amount', 10);
INSERT INTO TraitModifiers (TraitType, ModifierId)
VALUES ('TRAIT_CIVILIZATION_HONGSHAN_ACADEMY', 'HSA_CIV_SCIENCE'),
       ('TRAIT_CIVILIZATION_HONGSHAN_ACADEMY', 'HSA_CIV_PRODUCTION');

CREATE TEMP TABLE HSA_CivicScienceBuildings AS
SELECT BuildingType FROM Buildings
WHERE (PrereqDistrict IN ('DISTRICT_CITY_CENTER', 'DISTRICT_GOVERNMENT')
       OR PrereqDistrict IN (SELECT CivUniqueDistrictType FROM DistrictReplaces
                            WHERE ReplacesDistrictType = 'DISTRICT_GOVERNMENT'))
  AND BuildingType NOT IN ('BUILDING_PALACE','BUILDING_WALLS','BUILDING_CASTLE','BUILDING_STAR_FORT','BUILDING_TSIKHE')
  AND COALESCE(OuterDefenseHitPoints, 0) = 0
  AND COALESCE(InternalOnly, 0) = 0 AND Cost > 0
  AND COALESCE(IsWonder, 0) = 0;

INSERT INTO RequirementSets (RequirementSetId, RequirementSetType)
SELECT 'HSA_SCI_SET_' || BuildingType, 'REQUIREMENTSET_TEST_ALL' FROM HSA_CivicScienceBuildings;
INSERT INTO Requirements (RequirementId, RequirementType)
SELECT 'HSA_SCI_REQ_' || BuildingType, 'REQUIREMENT_CITY_HAS_BUILDING' FROM HSA_CivicScienceBuildings;
INSERT INTO RequirementArguments (RequirementId, Name, Value)
SELECT 'HSA_SCI_REQ_' || BuildingType, 'BuildingType', BuildingType FROM HSA_CivicScienceBuildings;
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId)
SELECT 'HSA_SCI_SET_' || BuildingType, 'HSA_SCI_REQ_' || BuildingType FROM HSA_CivicScienceBuildings;
INSERT INTO Modifiers (ModifierId, ModifierType, SubjectRequirementSetId)
SELECT 'HSA_SCI_MOD_' || BuildingType, 'MODIFIER_PLAYER_CITIES_ADJUST_CITY_YIELD_MODIFIER', 'HSA_SCI_SET_' || BuildingType
FROM HSA_CivicScienceBuildings;
INSERT INTO ModifierArguments (ModifierId, Name, Value)
SELECT 'HSA_SCI_MOD_' || BuildingType, 'YieldType', 'YIELD_SCIENCE' FROM HSA_CivicScienceBuildings
UNION ALL
SELECT 'HSA_SCI_MOD_' || BuildingType, 'Amount', 1 FROM HSA_CivicScienceBuildings;
INSERT INTO TraitModifiers (TraitType, ModifierId)
SELECT 'TRAIT_CIVILIZATION_HONGSHAN_ACADEMY', 'HSA_SCI_MOD_' || BuildingType FROM HSA_CivicScienceBuildings;

-- the same buildings, same requirement set, +1% Production each
INSERT INTO Modifiers (ModifierId, ModifierType, SubjectRequirementSetId)
SELECT 'HSA_PRD_MOD_' || BuildingType, 'MODIFIER_PLAYER_CITIES_ADJUST_CITY_YIELD_MODIFIER', 'HSA_SCI_SET_' || BuildingType
FROM HSA_CivicScienceBuildings;
INSERT INTO ModifierArguments (ModifierId, Name, Value)
SELECT 'HSA_PRD_MOD_' || BuildingType, 'YieldType', 'YIELD_PRODUCTION' FROM HSA_CivicScienceBuildings
UNION ALL
SELECT 'HSA_PRD_MOD_' || BuildingType, 'Amount', 1 FROM HSA_CivicScienceBuildings;
INSERT INTO TraitModifiers (TraitType, ModifierId)
SELECT 'TRAIT_CIVILIZATION_HONGSHAN_ACADEMY', 'HSA_PRD_MOD_' || BuildingType FROM HSA_CivicScienceBuildings;
DROP TABLE HSA_CivicScienceBuildings;
