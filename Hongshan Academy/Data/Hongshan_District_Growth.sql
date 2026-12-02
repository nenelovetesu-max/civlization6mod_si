-- 宏山科学院 · 祀 (Hongshan Academy - Si) v0.4.5
-- 缘缘庄 after Urbanization: +5% growth per improved resource type in the city
-- (x2 in the capital). The Lua script writes the count as 5 bit properties
-- HSA_GROW_B0 .. _B4 on the city-centre plot; bit b gives 5 x 2^b %.
-- Growth modifier: the base type when the game has it, otherwise our own with the
-- same effect (the one Fertility Rites and the Hanging Gardens use).

INSERT INTO Types (Type, Kind) VALUES
	('MODIFIER_HSA_PLAYER_CITIES_ADJUST_CITY_GROWTH', 'KIND_MODIFIER');
INSERT INTO DynamicModifiers (ModifierType, CollectionType, EffectType) VALUES
	('MODIFIER_HSA_PLAYER_CITIES_ADJUST_CITY_GROWTH', 'COLLECTION_PLAYER_CITIES', 'EFFECT_ADJUST_CITY_GROWTH');

INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES
	('HSA_RS_HSA_GROW_B0', 'REQUIREMENTSET_TEST_ALL');
INSERT INTO Requirements (RequirementId, RequirementType) VALUES
	('HSA_REQ_HSA_GROW_B0', 'REQUIREMENT_PLOT_PROPERTY_MATCHES');
INSERT INTO RequirementArguments (RequirementId, Name, Value) VALUES
	('HSA_REQ_HSA_GROW_B0', 'PropertyName', 'HSA_GROW_B0'),
	('HSA_REQ_HSA_GROW_B0', 'PropertyMinimum', 1);
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES
	('HSA_RS_HSA_GROW_B0', 'HSA_REQ_HSA_GROW_B0');
INSERT INTO Modifiers (ModifierId, ModifierType, SubjectRequirementSetId)
	SELECT 'HSA_MOD_HSA_GROW_B0', COALESCE(
		(SELECT Type FROM Types WHERE Type = 'MODIFIER_PLAYER_CITIES_ADJUST_CITY_GROWTH'),
		'MODIFIER_HSA_PLAYER_CITIES_ADJUST_CITY_GROWTH'), 'HSA_RS_HSA_GROW_B0';
INSERT INTO ModifierArguments (ModifierId, Name, Value) VALUES
	('HSA_MOD_HSA_GROW_B0', 'Amount', 5);
INSERT INTO TraitModifiers (TraitType, ModifierId) VALUES
	('TRAIT_CIVILIZATION_DISTRICT_HONGSHAN_YUANYUAN', 'HSA_MOD_HSA_GROW_B0');

INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES
	('HSA_RS_HSA_GROW_B1', 'REQUIREMENTSET_TEST_ALL');
INSERT INTO Requirements (RequirementId, RequirementType) VALUES
	('HSA_REQ_HSA_GROW_B1', 'REQUIREMENT_PLOT_PROPERTY_MATCHES');
INSERT INTO RequirementArguments (RequirementId, Name, Value) VALUES
	('HSA_REQ_HSA_GROW_B1', 'PropertyName', 'HSA_GROW_B1'),
	('HSA_REQ_HSA_GROW_B1', 'PropertyMinimum', 1);
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES
	('HSA_RS_HSA_GROW_B1', 'HSA_REQ_HSA_GROW_B1');
INSERT INTO Modifiers (ModifierId, ModifierType, SubjectRequirementSetId)
	SELECT 'HSA_MOD_HSA_GROW_B1', COALESCE(
		(SELECT Type FROM Types WHERE Type = 'MODIFIER_PLAYER_CITIES_ADJUST_CITY_GROWTH'),
		'MODIFIER_HSA_PLAYER_CITIES_ADJUST_CITY_GROWTH'), 'HSA_RS_HSA_GROW_B1';
INSERT INTO ModifierArguments (ModifierId, Name, Value) VALUES
	('HSA_MOD_HSA_GROW_B1', 'Amount', 10);
INSERT INTO TraitModifiers (TraitType, ModifierId) VALUES
	('TRAIT_CIVILIZATION_DISTRICT_HONGSHAN_YUANYUAN', 'HSA_MOD_HSA_GROW_B1');

INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES
	('HSA_RS_HSA_GROW_B2', 'REQUIREMENTSET_TEST_ALL');
INSERT INTO Requirements (RequirementId, RequirementType) VALUES
	('HSA_REQ_HSA_GROW_B2', 'REQUIREMENT_PLOT_PROPERTY_MATCHES');
INSERT INTO RequirementArguments (RequirementId, Name, Value) VALUES
	('HSA_REQ_HSA_GROW_B2', 'PropertyName', 'HSA_GROW_B2'),
	('HSA_REQ_HSA_GROW_B2', 'PropertyMinimum', 1);
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES
	('HSA_RS_HSA_GROW_B2', 'HSA_REQ_HSA_GROW_B2');
INSERT INTO Modifiers (ModifierId, ModifierType, SubjectRequirementSetId)
	SELECT 'HSA_MOD_HSA_GROW_B2', COALESCE(
		(SELECT Type FROM Types WHERE Type = 'MODIFIER_PLAYER_CITIES_ADJUST_CITY_GROWTH'),
		'MODIFIER_HSA_PLAYER_CITIES_ADJUST_CITY_GROWTH'), 'HSA_RS_HSA_GROW_B2';
INSERT INTO ModifierArguments (ModifierId, Name, Value) VALUES
	('HSA_MOD_HSA_GROW_B2', 'Amount', 20);
INSERT INTO TraitModifiers (TraitType, ModifierId) VALUES
	('TRAIT_CIVILIZATION_DISTRICT_HONGSHAN_YUANYUAN', 'HSA_MOD_HSA_GROW_B2');

INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES
	('HSA_RS_HSA_GROW_B3', 'REQUIREMENTSET_TEST_ALL');
INSERT INTO Requirements (RequirementId, RequirementType) VALUES
	('HSA_REQ_HSA_GROW_B3', 'REQUIREMENT_PLOT_PROPERTY_MATCHES');
INSERT INTO RequirementArguments (RequirementId, Name, Value) VALUES
	('HSA_REQ_HSA_GROW_B3', 'PropertyName', 'HSA_GROW_B3'),
	('HSA_REQ_HSA_GROW_B3', 'PropertyMinimum', 1);
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES
	('HSA_RS_HSA_GROW_B3', 'HSA_REQ_HSA_GROW_B3');
INSERT INTO Modifiers (ModifierId, ModifierType, SubjectRequirementSetId)
	SELECT 'HSA_MOD_HSA_GROW_B3', COALESCE(
		(SELECT Type FROM Types WHERE Type = 'MODIFIER_PLAYER_CITIES_ADJUST_CITY_GROWTH'),
		'MODIFIER_HSA_PLAYER_CITIES_ADJUST_CITY_GROWTH'), 'HSA_RS_HSA_GROW_B3';
INSERT INTO ModifierArguments (ModifierId, Name, Value) VALUES
	('HSA_MOD_HSA_GROW_B3', 'Amount', 40);
INSERT INTO TraitModifiers (TraitType, ModifierId) VALUES
	('TRAIT_CIVILIZATION_DISTRICT_HONGSHAN_YUANYUAN', 'HSA_MOD_HSA_GROW_B3');

INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES
	('HSA_RS_HSA_GROW_B4', 'REQUIREMENTSET_TEST_ALL');
INSERT INTO Requirements (RequirementId, RequirementType) VALUES
	('HSA_REQ_HSA_GROW_B4', 'REQUIREMENT_PLOT_PROPERTY_MATCHES');
INSERT INTO RequirementArguments (RequirementId, Name, Value) VALUES
	('HSA_REQ_HSA_GROW_B4', 'PropertyName', 'HSA_GROW_B4'),
	('HSA_REQ_HSA_GROW_B4', 'PropertyMinimum', 1);
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES
	('HSA_RS_HSA_GROW_B4', 'HSA_REQ_HSA_GROW_B4');
INSERT INTO Modifiers (ModifierId, ModifierType, SubjectRequirementSetId)
	SELECT 'HSA_MOD_HSA_GROW_B4', COALESCE(
		(SELECT Type FROM Types WHERE Type = 'MODIFIER_PLAYER_CITIES_ADJUST_CITY_GROWTH'),
		'MODIFIER_HSA_PLAYER_CITIES_ADJUST_CITY_GROWTH'), 'HSA_RS_HSA_GROW_B4';
INSERT INTO ModifierArguments (ModifierId, Name, Value) VALUES
	('HSA_MOD_HSA_GROW_B4', 'Amount', 80);
INSERT INTO TraitModifiers (TraitType, ModifierId) VALUES
	('TRAIT_CIVILIZATION_DISTRICT_HONGSHAN_YUANYUAN', 'HSA_MOD_HSA_GROW_B4');
