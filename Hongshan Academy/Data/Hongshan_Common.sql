-- 宏山科学院 · 祀 (Hongshan Academy - Si) v0.4.5
-- Shared requirement set: the city is the capital (has the Palace)

INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES
	('HSA_RS_CITY_IS_CAPITAL', 'REQUIREMENTSET_TEST_ALL');
INSERT INTO Requirements (RequirementId, RequirementType) VALUES
	('HSA_REQ_CITY_HAS_PALACE', 'REQUIREMENT_CITY_HAS_BUILDING');
INSERT INTO RequirementArguments (RequirementId, Name, Value) VALUES
	('HSA_REQ_CITY_HAS_PALACE', 'BuildingType', 'BUILDING_PALACE');
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES
	('HSA_RS_CITY_IS_CAPITAL', 'HSA_REQ_CITY_HAS_PALACE');
