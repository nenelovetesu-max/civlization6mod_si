-- 宏山科学院 · 祀 (Hongshan Academy - Si) v0.4.5
-- One requirement set per world wonder: "this city has wonder X" (used by the next files)

INSERT INTO RequirementSets (RequirementSetId, RequirementSetType)
	SELECT 'HSA_RS_CITY_HAS_' || BuildingType, 'REQUIREMENTSET_TEST_ALL' FROM Buildings WHERE IsWonder = 1;
INSERT INTO Requirements (RequirementId, RequirementType)
	SELECT 'HSA_REQ_CITY_HAS_' || BuildingType, 'REQUIREMENT_CITY_HAS_BUILDING' FROM Buildings WHERE IsWonder = 1;
INSERT INTO RequirementArguments (RequirementId, Name, Value)
	SELECT 'HSA_REQ_CITY_HAS_' || BuildingType, 'BuildingType', BuildingType FROM Buildings WHERE IsWonder = 1;
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId)
	SELECT 'HSA_RS_CITY_HAS_' || BuildingType, 'HSA_REQ_CITY_HAS_' || BuildingType FROM Buildings WHERE IsWonder = 1;
