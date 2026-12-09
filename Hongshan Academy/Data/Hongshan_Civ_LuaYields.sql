-- 宏山科学院 · 祀 (Hongshan Academy - Si) v0.6.23
-- City yields worked out by Scripts/Hongshan_Gameplay.lua every turn and written as
-- 20 bit properties per yield (<prefix>_B0 .. _B19, bits 10-19 at the end of this file) on
-- the city-centre plot; bit b gives 2^b of that yield. They add up:
--   山河为墨  world wonders next to a natural wonder, or on a tile that had extra yields:
--             what the tile gave when it was empty (districts get theirs as district
--             yields, Hongshan_Leader_NWDistrictTiles.sql); 落款 rewards
--   缘缘庄    +1 of each yield per citizen, +1 more per citizen per distinct developed luxury, in a city with
--             a completed, unpillaged Manor; production = 25% of each Manor's own housing
--             (appeal + adjacent mountains, wonders and river; modinfo 82)
--   烟火生缘  while it runs: food = 50% of the city's production (modinfo 82; gold comes from
--             Project_YieldConversions)
-- 壤流不息 no longer converts 10% of science into food and production (modinfo 82).

-- YIELD_FOOD
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES
	('HSA_RS_HSA_Y_FOOD_B0', 'REQUIREMENTSET_TEST_ALL');
INSERT INTO Requirements (RequirementId, RequirementType) VALUES
	('HSA_REQ_HSA_Y_FOOD_B0', 'REQUIREMENT_PLOT_PROPERTY_MATCHES');
INSERT INTO RequirementArguments (RequirementId, Name, Value) VALUES
	('HSA_REQ_HSA_Y_FOOD_B0', 'PropertyName', 'HSA_Y_FOOD_B0'),
	('HSA_REQ_HSA_Y_FOOD_B0', 'PropertyMinimum', 1);
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES
	('HSA_RS_HSA_Y_FOOD_B0', 'HSA_REQ_HSA_Y_FOOD_B0');
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES
	('HSA_RS_HSA_Y_FOOD_B1', 'REQUIREMENTSET_TEST_ALL');
INSERT INTO Requirements (RequirementId, RequirementType) VALUES
	('HSA_REQ_HSA_Y_FOOD_B1', 'REQUIREMENT_PLOT_PROPERTY_MATCHES');
INSERT INTO RequirementArguments (RequirementId, Name, Value) VALUES
	('HSA_REQ_HSA_Y_FOOD_B1', 'PropertyName', 'HSA_Y_FOOD_B1'),
	('HSA_REQ_HSA_Y_FOOD_B1', 'PropertyMinimum', 1);
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES
	('HSA_RS_HSA_Y_FOOD_B1', 'HSA_REQ_HSA_Y_FOOD_B1');
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES
	('HSA_RS_HSA_Y_FOOD_B2', 'REQUIREMENTSET_TEST_ALL');
INSERT INTO Requirements (RequirementId, RequirementType) VALUES
	('HSA_REQ_HSA_Y_FOOD_B2', 'REQUIREMENT_PLOT_PROPERTY_MATCHES');
INSERT INTO RequirementArguments (RequirementId, Name, Value) VALUES
	('HSA_REQ_HSA_Y_FOOD_B2', 'PropertyName', 'HSA_Y_FOOD_B2'),
	('HSA_REQ_HSA_Y_FOOD_B2', 'PropertyMinimum', 1);
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES
	('HSA_RS_HSA_Y_FOOD_B2', 'HSA_REQ_HSA_Y_FOOD_B2');
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES
	('HSA_RS_HSA_Y_FOOD_B3', 'REQUIREMENTSET_TEST_ALL');
INSERT INTO Requirements (RequirementId, RequirementType) VALUES
	('HSA_REQ_HSA_Y_FOOD_B3', 'REQUIREMENT_PLOT_PROPERTY_MATCHES');
INSERT INTO RequirementArguments (RequirementId, Name, Value) VALUES
	('HSA_REQ_HSA_Y_FOOD_B3', 'PropertyName', 'HSA_Y_FOOD_B3'),
	('HSA_REQ_HSA_Y_FOOD_B3', 'PropertyMinimum', 1);
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES
	('HSA_RS_HSA_Y_FOOD_B3', 'HSA_REQ_HSA_Y_FOOD_B3');
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES
	('HSA_RS_HSA_Y_FOOD_B4', 'REQUIREMENTSET_TEST_ALL');
INSERT INTO Requirements (RequirementId, RequirementType) VALUES
	('HSA_REQ_HSA_Y_FOOD_B4', 'REQUIREMENT_PLOT_PROPERTY_MATCHES');
INSERT INTO RequirementArguments (RequirementId, Name, Value) VALUES
	('HSA_REQ_HSA_Y_FOOD_B4', 'PropertyName', 'HSA_Y_FOOD_B4'),
	('HSA_REQ_HSA_Y_FOOD_B4', 'PropertyMinimum', 1);
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES
	('HSA_RS_HSA_Y_FOOD_B4', 'HSA_REQ_HSA_Y_FOOD_B4');
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES
	('HSA_RS_HSA_Y_FOOD_B5', 'REQUIREMENTSET_TEST_ALL');
INSERT INTO Requirements (RequirementId, RequirementType) VALUES
	('HSA_REQ_HSA_Y_FOOD_B5', 'REQUIREMENT_PLOT_PROPERTY_MATCHES');
INSERT INTO RequirementArguments (RequirementId, Name, Value) VALUES
	('HSA_REQ_HSA_Y_FOOD_B5', 'PropertyName', 'HSA_Y_FOOD_B5'),
	('HSA_REQ_HSA_Y_FOOD_B5', 'PropertyMinimum', 1);
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES
	('HSA_RS_HSA_Y_FOOD_B5', 'HSA_REQ_HSA_Y_FOOD_B5');
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES
	('HSA_RS_HSA_Y_FOOD_B6', 'REQUIREMENTSET_TEST_ALL');
INSERT INTO Requirements (RequirementId, RequirementType) VALUES
	('HSA_REQ_HSA_Y_FOOD_B6', 'REQUIREMENT_PLOT_PROPERTY_MATCHES');
INSERT INTO RequirementArguments (RequirementId, Name, Value) VALUES
	('HSA_REQ_HSA_Y_FOOD_B6', 'PropertyName', 'HSA_Y_FOOD_B6'),
	('HSA_REQ_HSA_Y_FOOD_B6', 'PropertyMinimum', 1);
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES
	('HSA_RS_HSA_Y_FOOD_B6', 'HSA_REQ_HSA_Y_FOOD_B6');
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES
	('HSA_RS_HSA_Y_FOOD_B7', 'REQUIREMENTSET_TEST_ALL');
INSERT INTO Requirements (RequirementId, RequirementType) VALUES
	('HSA_REQ_HSA_Y_FOOD_B7', 'REQUIREMENT_PLOT_PROPERTY_MATCHES');
INSERT INTO RequirementArguments (RequirementId, Name, Value) VALUES
	('HSA_REQ_HSA_Y_FOOD_B7', 'PropertyName', 'HSA_Y_FOOD_B7'),
	('HSA_REQ_HSA_Y_FOOD_B7', 'PropertyMinimum', 1);
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES
	('HSA_RS_HSA_Y_FOOD_B7', 'HSA_REQ_HSA_Y_FOOD_B7');
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES
	('HSA_RS_HSA_Y_FOOD_B8', 'REQUIREMENTSET_TEST_ALL');
INSERT INTO Requirements (RequirementId, RequirementType) VALUES
	('HSA_REQ_HSA_Y_FOOD_B8', 'REQUIREMENT_PLOT_PROPERTY_MATCHES');
INSERT INTO RequirementArguments (RequirementId, Name, Value) VALUES
	('HSA_REQ_HSA_Y_FOOD_B8', 'PropertyName', 'HSA_Y_FOOD_B8'),
	('HSA_REQ_HSA_Y_FOOD_B8', 'PropertyMinimum', 1);
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES
	('HSA_RS_HSA_Y_FOOD_B8', 'HSA_REQ_HSA_Y_FOOD_B8');
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES
	('HSA_RS_HSA_Y_FOOD_B9', 'REQUIREMENTSET_TEST_ALL');
INSERT INTO Requirements (RequirementId, RequirementType) VALUES
	('HSA_REQ_HSA_Y_FOOD_B9', 'REQUIREMENT_PLOT_PROPERTY_MATCHES');
INSERT INTO RequirementArguments (RequirementId, Name, Value) VALUES
	('HSA_REQ_HSA_Y_FOOD_B9', 'PropertyName', 'HSA_Y_FOOD_B9'),
	('HSA_REQ_HSA_Y_FOOD_B9', 'PropertyMinimum', 1);
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES
	('HSA_RS_HSA_Y_FOOD_B9', 'HSA_REQ_HSA_Y_FOOD_B9');

INSERT INTO Modifiers (ModifierId, ModifierType, SubjectRequirementSetId) VALUES
	('HSA_MOD_HSA_Y_FOOD_B0', 'MODIFIER_PLAYER_CITIES_ADJUST_CITY_YIELD_CHANGE', 'HSA_RS_HSA_Y_FOOD_B0'),
	('HSA_MOD_HSA_Y_FOOD_B1', 'MODIFIER_PLAYER_CITIES_ADJUST_CITY_YIELD_CHANGE', 'HSA_RS_HSA_Y_FOOD_B1'),
	('HSA_MOD_HSA_Y_FOOD_B2', 'MODIFIER_PLAYER_CITIES_ADJUST_CITY_YIELD_CHANGE', 'HSA_RS_HSA_Y_FOOD_B2'),
	('HSA_MOD_HSA_Y_FOOD_B3', 'MODIFIER_PLAYER_CITIES_ADJUST_CITY_YIELD_CHANGE', 'HSA_RS_HSA_Y_FOOD_B3'),
	('HSA_MOD_HSA_Y_FOOD_B4', 'MODIFIER_PLAYER_CITIES_ADJUST_CITY_YIELD_CHANGE', 'HSA_RS_HSA_Y_FOOD_B4'),
	('HSA_MOD_HSA_Y_FOOD_B5', 'MODIFIER_PLAYER_CITIES_ADJUST_CITY_YIELD_CHANGE', 'HSA_RS_HSA_Y_FOOD_B5'),
	('HSA_MOD_HSA_Y_FOOD_B6', 'MODIFIER_PLAYER_CITIES_ADJUST_CITY_YIELD_CHANGE', 'HSA_RS_HSA_Y_FOOD_B6'),
	('HSA_MOD_HSA_Y_FOOD_B7', 'MODIFIER_PLAYER_CITIES_ADJUST_CITY_YIELD_CHANGE', 'HSA_RS_HSA_Y_FOOD_B7'),
	('HSA_MOD_HSA_Y_FOOD_B8', 'MODIFIER_PLAYER_CITIES_ADJUST_CITY_YIELD_CHANGE', 'HSA_RS_HSA_Y_FOOD_B8'),
	('HSA_MOD_HSA_Y_FOOD_B9', 'MODIFIER_PLAYER_CITIES_ADJUST_CITY_YIELD_CHANGE', 'HSA_RS_HSA_Y_FOOD_B9');
INSERT INTO ModifierArguments (ModifierId, Name, Value) VALUES
	('HSA_MOD_HSA_Y_FOOD_B0', 'YieldType', 'YIELD_FOOD'),
	('HSA_MOD_HSA_Y_FOOD_B0', 'Amount', 1),
	('HSA_MOD_HSA_Y_FOOD_B1', 'YieldType', 'YIELD_FOOD'),
	('HSA_MOD_HSA_Y_FOOD_B1', 'Amount', 2),
	('HSA_MOD_HSA_Y_FOOD_B2', 'YieldType', 'YIELD_FOOD'),
	('HSA_MOD_HSA_Y_FOOD_B2', 'Amount', 4),
	('HSA_MOD_HSA_Y_FOOD_B3', 'YieldType', 'YIELD_FOOD'),
	('HSA_MOD_HSA_Y_FOOD_B3', 'Amount', 8),
	('HSA_MOD_HSA_Y_FOOD_B4', 'YieldType', 'YIELD_FOOD'),
	('HSA_MOD_HSA_Y_FOOD_B4', 'Amount', 16),
	('HSA_MOD_HSA_Y_FOOD_B5', 'YieldType', 'YIELD_FOOD'),
	('HSA_MOD_HSA_Y_FOOD_B5', 'Amount', 32),
	('HSA_MOD_HSA_Y_FOOD_B6', 'YieldType', 'YIELD_FOOD'),
	('HSA_MOD_HSA_Y_FOOD_B6', 'Amount', 64),
	('HSA_MOD_HSA_Y_FOOD_B7', 'YieldType', 'YIELD_FOOD'),
	('HSA_MOD_HSA_Y_FOOD_B7', 'Amount', 128),
	('HSA_MOD_HSA_Y_FOOD_B8', 'YieldType', 'YIELD_FOOD'),
	('HSA_MOD_HSA_Y_FOOD_B8', 'Amount', 256),
	('HSA_MOD_HSA_Y_FOOD_B9', 'YieldType', 'YIELD_FOOD'),
	('HSA_MOD_HSA_Y_FOOD_B9', 'Amount', 512);
INSERT INTO TraitModifiers (TraitType, ModifierId) VALUES
	('TRAIT_CIVILIZATION_HONGSHAN_ACADEMY', 'HSA_MOD_HSA_Y_FOOD_B0'),
	('TRAIT_CIVILIZATION_HONGSHAN_ACADEMY', 'HSA_MOD_HSA_Y_FOOD_B1'),
	('TRAIT_CIVILIZATION_HONGSHAN_ACADEMY', 'HSA_MOD_HSA_Y_FOOD_B2'),
	('TRAIT_CIVILIZATION_HONGSHAN_ACADEMY', 'HSA_MOD_HSA_Y_FOOD_B3'),
	('TRAIT_CIVILIZATION_HONGSHAN_ACADEMY', 'HSA_MOD_HSA_Y_FOOD_B4'),
	('TRAIT_CIVILIZATION_HONGSHAN_ACADEMY', 'HSA_MOD_HSA_Y_FOOD_B5'),
	('TRAIT_CIVILIZATION_HONGSHAN_ACADEMY', 'HSA_MOD_HSA_Y_FOOD_B6'),
	('TRAIT_CIVILIZATION_HONGSHAN_ACADEMY', 'HSA_MOD_HSA_Y_FOOD_B7'),
	('TRAIT_CIVILIZATION_HONGSHAN_ACADEMY', 'HSA_MOD_HSA_Y_FOOD_B8'),
	('TRAIT_CIVILIZATION_HONGSHAN_ACADEMY', 'HSA_MOD_HSA_Y_FOOD_B9');

-- YIELD_PRODUCTION
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES
	('HSA_RS_HSA_Y_PROD_B0', 'REQUIREMENTSET_TEST_ALL');
INSERT INTO Requirements (RequirementId, RequirementType) VALUES
	('HSA_REQ_HSA_Y_PROD_B0', 'REQUIREMENT_PLOT_PROPERTY_MATCHES');
INSERT INTO RequirementArguments (RequirementId, Name, Value) VALUES
	('HSA_REQ_HSA_Y_PROD_B0', 'PropertyName', 'HSA_Y_PROD_B0'),
	('HSA_REQ_HSA_Y_PROD_B0', 'PropertyMinimum', 1);
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES
	('HSA_RS_HSA_Y_PROD_B0', 'HSA_REQ_HSA_Y_PROD_B0');
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES
	('HSA_RS_HSA_Y_PROD_B1', 'REQUIREMENTSET_TEST_ALL');
INSERT INTO Requirements (RequirementId, RequirementType) VALUES
	('HSA_REQ_HSA_Y_PROD_B1', 'REQUIREMENT_PLOT_PROPERTY_MATCHES');
INSERT INTO RequirementArguments (RequirementId, Name, Value) VALUES
	('HSA_REQ_HSA_Y_PROD_B1', 'PropertyName', 'HSA_Y_PROD_B1'),
	('HSA_REQ_HSA_Y_PROD_B1', 'PropertyMinimum', 1);
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES
	('HSA_RS_HSA_Y_PROD_B1', 'HSA_REQ_HSA_Y_PROD_B1');
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES
	('HSA_RS_HSA_Y_PROD_B2', 'REQUIREMENTSET_TEST_ALL');
INSERT INTO Requirements (RequirementId, RequirementType) VALUES
	('HSA_REQ_HSA_Y_PROD_B2', 'REQUIREMENT_PLOT_PROPERTY_MATCHES');
INSERT INTO RequirementArguments (RequirementId, Name, Value) VALUES
	('HSA_REQ_HSA_Y_PROD_B2', 'PropertyName', 'HSA_Y_PROD_B2'),
	('HSA_REQ_HSA_Y_PROD_B2', 'PropertyMinimum', 1);
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES
	('HSA_RS_HSA_Y_PROD_B2', 'HSA_REQ_HSA_Y_PROD_B2');
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES
	('HSA_RS_HSA_Y_PROD_B3', 'REQUIREMENTSET_TEST_ALL');
INSERT INTO Requirements (RequirementId, RequirementType) VALUES
	('HSA_REQ_HSA_Y_PROD_B3', 'REQUIREMENT_PLOT_PROPERTY_MATCHES');
INSERT INTO RequirementArguments (RequirementId, Name, Value) VALUES
	('HSA_REQ_HSA_Y_PROD_B3', 'PropertyName', 'HSA_Y_PROD_B3'),
	('HSA_REQ_HSA_Y_PROD_B3', 'PropertyMinimum', 1);
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES
	('HSA_RS_HSA_Y_PROD_B3', 'HSA_REQ_HSA_Y_PROD_B3');
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES
	('HSA_RS_HSA_Y_PROD_B4', 'REQUIREMENTSET_TEST_ALL');
INSERT INTO Requirements (RequirementId, RequirementType) VALUES
	('HSA_REQ_HSA_Y_PROD_B4', 'REQUIREMENT_PLOT_PROPERTY_MATCHES');
INSERT INTO RequirementArguments (RequirementId, Name, Value) VALUES
	('HSA_REQ_HSA_Y_PROD_B4', 'PropertyName', 'HSA_Y_PROD_B4'),
	('HSA_REQ_HSA_Y_PROD_B4', 'PropertyMinimum', 1);
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES
	('HSA_RS_HSA_Y_PROD_B4', 'HSA_REQ_HSA_Y_PROD_B4');
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES
	('HSA_RS_HSA_Y_PROD_B5', 'REQUIREMENTSET_TEST_ALL');
INSERT INTO Requirements (RequirementId, RequirementType) VALUES
	('HSA_REQ_HSA_Y_PROD_B5', 'REQUIREMENT_PLOT_PROPERTY_MATCHES');
INSERT INTO RequirementArguments (RequirementId, Name, Value) VALUES
	('HSA_REQ_HSA_Y_PROD_B5', 'PropertyName', 'HSA_Y_PROD_B5'),
	('HSA_REQ_HSA_Y_PROD_B5', 'PropertyMinimum', 1);
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES
	('HSA_RS_HSA_Y_PROD_B5', 'HSA_REQ_HSA_Y_PROD_B5');
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES
	('HSA_RS_HSA_Y_PROD_B6', 'REQUIREMENTSET_TEST_ALL');
INSERT INTO Requirements (RequirementId, RequirementType) VALUES
	('HSA_REQ_HSA_Y_PROD_B6', 'REQUIREMENT_PLOT_PROPERTY_MATCHES');
INSERT INTO RequirementArguments (RequirementId, Name, Value) VALUES
	('HSA_REQ_HSA_Y_PROD_B6', 'PropertyName', 'HSA_Y_PROD_B6'),
	('HSA_REQ_HSA_Y_PROD_B6', 'PropertyMinimum', 1);
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES
	('HSA_RS_HSA_Y_PROD_B6', 'HSA_REQ_HSA_Y_PROD_B6');
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES
	('HSA_RS_HSA_Y_PROD_B7', 'REQUIREMENTSET_TEST_ALL');
INSERT INTO Requirements (RequirementId, RequirementType) VALUES
	('HSA_REQ_HSA_Y_PROD_B7', 'REQUIREMENT_PLOT_PROPERTY_MATCHES');
INSERT INTO RequirementArguments (RequirementId, Name, Value) VALUES
	('HSA_REQ_HSA_Y_PROD_B7', 'PropertyName', 'HSA_Y_PROD_B7'),
	('HSA_REQ_HSA_Y_PROD_B7', 'PropertyMinimum', 1);
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES
	('HSA_RS_HSA_Y_PROD_B7', 'HSA_REQ_HSA_Y_PROD_B7');
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES
	('HSA_RS_HSA_Y_PROD_B8', 'REQUIREMENTSET_TEST_ALL');
INSERT INTO Requirements (RequirementId, RequirementType) VALUES
	('HSA_REQ_HSA_Y_PROD_B8', 'REQUIREMENT_PLOT_PROPERTY_MATCHES');
INSERT INTO RequirementArguments (RequirementId, Name, Value) VALUES
	('HSA_REQ_HSA_Y_PROD_B8', 'PropertyName', 'HSA_Y_PROD_B8'),
	('HSA_REQ_HSA_Y_PROD_B8', 'PropertyMinimum', 1);
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES
	('HSA_RS_HSA_Y_PROD_B8', 'HSA_REQ_HSA_Y_PROD_B8');
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES
	('HSA_RS_HSA_Y_PROD_B9', 'REQUIREMENTSET_TEST_ALL');
INSERT INTO Requirements (RequirementId, RequirementType) VALUES
	('HSA_REQ_HSA_Y_PROD_B9', 'REQUIREMENT_PLOT_PROPERTY_MATCHES');
INSERT INTO RequirementArguments (RequirementId, Name, Value) VALUES
	('HSA_REQ_HSA_Y_PROD_B9', 'PropertyName', 'HSA_Y_PROD_B9'),
	('HSA_REQ_HSA_Y_PROD_B9', 'PropertyMinimum', 1);
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES
	('HSA_RS_HSA_Y_PROD_B9', 'HSA_REQ_HSA_Y_PROD_B9');

INSERT INTO Modifiers (ModifierId, ModifierType, SubjectRequirementSetId) VALUES
	('HSA_MOD_HSA_Y_PROD_B0', 'MODIFIER_PLAYER_CITIES_ADJUST_CITY_YIELD_CHANGE', 'HSA_RS_HSA_Y_PROD_B0'),
	('HSA_MOD_HSA_Y_PROD_B1', 'MODIFIER_PLAYER_CITIES_ADJUST_CITY_YIELD_CHANGE', 'HSA_RS_HSA_Y_PROD_B1'),
	('HSA_MOD_HSA_Y_PROD_B2', 'MODIFIER_PLAYER_CITIES_ADJUST_CITY_YIELD_CHANGE', 'HSA_RS_HSA_Y_PROD_B2'),
	('HSA_MOD_HSA_Y_PROD_B3', 'MODIFIER_PLAYER_CITIES_ADJUST_CITY_YIELD_CHANGE', 'HSA_RS_HSA_Y_PROD_B3'),
	('HSA_MOD_HSA_Y_PROD_B4', 'MODIFIER_PLAYER_CITIES_ADJUST_CITY_YIELD_CHANGE', 'HSA_RS_HSA_Y_PROD_B4'),
	('HSA_MOD_HSA_Y_PROD_B5', 'MODIFIER_PLAYER_CITIES_ADJUST_CITY_YIELD_CHANGE', 'HSA_RS_HSA_Y_PROD_B5'),
	('HSA_MOD_HSA_Y_PROD_B6', 'MODIFIER_PLAYER_CITIES_ADJUST_CITY_YIELD_CHANGE', 'HSA_RS_HSA_Y_PROD_B6'),
	('HSA_MOD_HSA_Y_PROD_B7', 'MODIFIER_PLAYER_CITIES_ADJUST_CITY_YIELD_CHANGE', 'HSA_RS_HSA_Y_PROD_B7'),
	('HSA_MOD_HSA_Y_PROD_B8', 'MODIFIER_PLAYER_CITIES_ADJUST_CITY_YIELD_CHANGE', 'HSA_RS_HSA_Y_PROD_B8'),
	('HSA_MOD_HSA_Y_PROD_B9', 'MODIFIER_PLAYER_CITIES_ADJUST_CITY_YIELD_CHANGE', 'HSA_RS_HSA_Y_PROD_B9');
INSERT INTO ModifierArguments (ModifierId, Name, Value) VALUES
	('HSA_MOD_HSA_Y_PROD_B0', 'YieldType', 'YIELD_PRODUCTION'),
	('HSA_MOD_HSA_Y_PROD_B0', 'Amount', 1),
	('HSA_MOD_HSA_Y_PROD_B1', 'YieldType', 'YIELD_PRODUCTION'),
	('HSA_MOD_HSA_Y_PROD_B1', 'Amount', 2),
	('HSA_MOD_HSA_Y_PROD_B2', 'YieldType', 'YIELD_PRODUCTION'),
	('HSA_MOD_HSA_Y_PROD_B2', 'Amount', 4),
	('HSA_MOD_HSA_Y_PROD_B3', 'YieldType', 'YIELD_PRODUCTION'),
	('HSA_MOD_HSA_Y_PROD_B3', 'Amount', 8),
	('HSA_MOD_HSA_Y_PROD_B4', 'YieldType', 'YIELD_PRODUCTION'),
	('HSA_MOD_HSA_Y_PROD_B4', 'Amount', 16),
	('HSA_MOD_HSA_Y_PROD_B5', 'YieldType', 'YIELD_PRODUCTION'),
	('HSA_MOD_HSA_Y_PROD_B5', 'Amount', 32),
	('HSA_MOD_HSA_Y_PROD_B6', 'YieldType', 'YIELD_PRODUCTION'),
	('HSA_MOD_HSA_Y_PROD_B6', 'Amount', 64),
	('HSA_MOD_HSA_Y_PROD_B7', 'YieldType', 'YIELD_PRODUCTION'),
	('HSA_MOD_HSA_Y_PROD_B7', 'Amount', 128),
	('HSA_MOD_HSA_Y_PROD_B8', 'YieldType', 'YIELD_PRODUCTION'),
	('HSA_MOD_HSA_Y_PROD_B8', 'Amount', 256),
	('HSA_MOD_HSA_Y_PROD_B9', 'YieldType', 'YIELD_PRODUCTION'),
	('HSA_MOD_HSA_Y_PROD_B9', 'Amount', 512);
INSERT INTO TraitModifiers (TraitType, ModifierId) VALUES
	('TRAIT_CIVILIZATION_HONGSHAN_ACADEMY', 'HSA_MOD_HSA_Y_PROD_B0'),
	('TRAIT_CIVILIZATION_HONGSHAN_ACADEMY', 'HSA_MOD_HSA_Y_PROD_B1'),
	('TRAIT_CIVILIZATION_HONGSHAN_ACADEMY', 'HSA_MOD_HSA_Y_PROD_B2'),
	('TRAIT_CIVILIZATION_HONGSHAN_ACADEMY', 'HSA_MOD_HSA_Y_PROD_B3'),
	('TRAIT_CIVILIZATION_HONGSHAN_ACADEMY', 'HSA_MOD_HSA_Y_PROD_B4'),
	('TRAIT_CIVILIZATION_HONGSHAN_ACADEMY', 'HSA_MOD_HSA_Y_PROD_B5'),
	('TRAIT_CIVILIZATION_HONGSHAN_ACADEMY', 'HSA_MOD_HSA_Y_PROD_B6'),
	('TRAIT_CIVILIZATION_HONGSHAN_ACADEMY', 'HSA_MOD_HSA_Y_PROD_B7'),
	('TRAIT_CIVILIZATION_HONGSHAN_ACADEMY', 'HSA_MOD_HSA_Y_PROD_B8'),
	('TRAIT_CIVILIZATION_HONGSHAN_ACADEMY', 'HSA_MOD_HSA_Y_PROD_B9');

-- YIELD_GOLD
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES
	('HSA_RS_HSA_Y_GOLD_B0', 'REQUIREMENTSET_TEST_ALL');
INSERT INTO Requirements (RequirementId, RequirementType) VALUES
	('HSA_REQ_HSA_Y_GOLD_B0', 'REQUIREMENT_PLOT_PROPERTY_MATCHES');
INSERT INTO RequirementArguments (RequirementId, Name, Value) VALUES
	('HSA_REQ_HSA_Y_GOLD_B0', 'PropertyName', 'HSA_Y_GOLD_B0'),
	('HSA_REQ_HSA_Y_GOLD_B0', 'PropertyMinimum', 1);
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES
	('HSA_RS_HSA_Y_GOLD_B0', 'HSA_REQ_HSA_Y_GOLD_B0');
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES
	('HSA_RS_HSA_Y_GOLD_B1', 'REQUIREMENTSET_TEST_ALL');
INSERT INTO Requirements (RequirementId, RequirementType) VALUES
	('HSA_REQ_HSA_Y_GOLD_B1', 'REQUIREMENT_PLOT_PROPERTY_MATCHES');
INSERT INTO RequirementArguments (RequirementId, Name, Value) VALUES
	('HSA_REQ_HSA_Y_GOLD_B1', 'PropertyName', 'HSA_Y_GOLD_B1'),
	('HSA_REQ_HSA_Y_GOLD_B1', 'PropertyMinimum', 1);
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES
	('HSA_RS_HSA_Y_GOLD_B1', 'HSA_REQ_HSA_Y_GOLD_B1');
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES
	('HSA_RS_HSA_Y_GOLD_B2', 'REQUIREMENTSET_TEST_ALL');
INSERT INTO Requirements (RequirementId, RequirementType) VALUES
	('HSA_REQ_HSA_Y_GOLD_B2', 'REQUIREMENT_PLOT_PROPERTY_MATCHES');
INSERT INTO RequirementArguments (RequirementId, Name, Value) VALUES
	('HSA_REQ_HSA_Y_GOLD_B2', 'PropertyName', 'HSA_Y_GOLD_B2'),
	('HSA_REQ_HSA_Y_GOLD_B2', 'PropertyMinimum', 1);
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES
	('HSA_RS_HSA_Y_GOLD_B2', 'HSA_REQ_HSA_Y_GOLD_B2');
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES
	('HSA_RS_HSA_Y_GOLD_B3', 'REQUIREMENTSET_TEST_ALL');
INSERT INTO Requirements (RequirementId, RequirementType) VALUES
	('HSA_REQ_HSA_Y_GOLD_B3', 'REQUIREMENT_PLOT_PROPERTY_MATCHES');
INSERT INTO RequirementArguments (RequirementId, Name, Value) VALUES
	('HSA_REQ_HSA_Y_GOLD_B3', 'PropertyName', 'HSA_Y_GOLD_B3'),
	('HSA_REQ_HSA_Y_GOLD_B3', 'PropertyMinimum', 1);
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES
	('HSA_RS_HSA_Y_GOLD_B3', 'HSA_REQ_HSA_Y_GOLD_B3');
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES
	('HSA_RS_HSA_Y_GOLD_B4', 'REQUIREMENTSET_TEST_ALL');
INSERT INTO Requirements (RequirementId, RequirementType) VALUES
	('HSA_REQ_HSA_Y_GOLD_B4', 'REQUIREMENT_PLOT_PROPERTY_MATCHES');
INSERT INTO RequirementArguments (RequirementId, Name, Value) VALUES
	('HSA_REQ_HSA_Y_GOLD_B4', 'PropertyName', 'HSA_Y_GOLD_B4'),
	('HSA_REQ_HSA_Y_GOLD_B4', 'PropertyMinimum', 1);
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES
	('HSA_RS_HSA_Y_GOLD_B4', 'HSA_REQ_HSA_Y_GOLD_B4');
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES
	('HSA_RS_HSA_Y_GOLD_B5', 'REQUIREMENTSET_TEST_ALL');
INSERT INTO Requirements (RequirementId, RequirementType) VALUES
	('HSA_REQ_HSA_Y_GOLD_B5', 'REQUIREMENT_PLOT_PROPERTY_MATCHES');
INSERT INTO RequirementArguments (RequirementId, Name, Value) VALUES
	('HSA_REQ_HSA_Y_GOLD_B5', 'PropertyName', 'HSA_Y_GOLD_B5'),
	('HSA_REQ_HSA_Y_GOLD_B5', 'PropertyMinimum', 1);
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES
	('HSA_RS_HSA_Y_GOLD_B5', 'HSA_REQ_HSA_Y_GOLD_B5');
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES
	('HSA_RS_HSA_Y_GOLD_B6', 'REQUIREMENTSET_TEST_ALL');
INSERT INTO Requirements (RequirementId, RequirementType) VALUES
	('HSA_REQ_HSA_Y_GOLD_B6', 'REQUIREMENT_PLOT_PROPERTY_MATCHES');
INSERT INTO RequirementArguments (RequirementId, Name, Value) VALUES
	('HSA_REQ_HSA_Y_GOLD_B6', 'PropertyName', 'HSA_Y_GOLD_B6'),
	('HSA_REQ_HSA_Y_GOLD_B6', 'PropertyMinimum', 1);
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES
	('HSA_RS_HSA_Y_GOLD_B6', 'HSA_REQ_HSA_Y_GOLD_B6');
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES
	('HSA_RS_HSA_Y_GOLD_B7', 'REQUIREMENTSET_TEST_ALL');
INSERT INTO Requirements (RequirementId, RequirementType) VALUES
	('HSA_REQ_HSA_Y_GOLD_B7', 'REQUIREMENT_PLOT_PROPERTY_MATCHES');
INSERT INTO RequirementArguments (RequirementId, Name, Value) VALUES
	('HSA_REQ_HSA_Y_GOLD_B7', 'PropertyName', 'HSA_Y_GOLD_B7'),
	('HSA_REQ_HSA_Y_GOLD_B7', 'PropertyMinimum', 1);
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES
	('HSA_RS_HSA_Y_GOLD_B7', 'HSA_REQ_HSA_Y_GOLD_B7');
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES
	('HSA_RS_HSA_Y_GOLD_B8', 'REQUIREMENTSET_TEST_ALL');
INSERT INTO Requirements (RequirementId, RequirementType) VALUES
	('HSA_REQ_HSA_Y_GOLD_B8', 'REQUIREMENT_PLOT_PROPERTY_MATCHES');
INSERT INTO RequirementArguments (RequirementId, Name, Value) VALUES
	('HSA_REQ_HSA_Y_GOLD_B8', 'PropertyName', 'HSA_Y_GOLD_B8'),
	('HSA_REQ_HSA_Y_GOLD_B8', 'PropertyMinimum', 1);
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES
	('HSA_RS_HSA_Y_GOLD_B8', 'HSA_REQ_HSA_Y_GOLD_B8');
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES
	('HSA_RS_HSA_Y_GOLD_B9', 'REQUIREMENTSET_TEST_ALL');
INSERT INTO Requirements (RequirementId, RequirementType) VALUES
	('HSA_REQ_HSA_Y_GOLD_B9', 'REQUIREMENT_PLOT_PROPERTY_MATCHES');
INSERT INTO RequirementArguments (RequirementId, Name, Value) VALUES
	('HSA_REQ_HSA_Y_GOLD_B9', 'PropertyName', 'HSA_Y_GOLD_B9'),
	('HSA_REQ_HSA_Y_GOLD_B9', 'PropertyMinimum', 1);
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES
	('HSA_RS_HSA_Y_GOLD_B9', 'HSA_REQ_HSA_Y_GOLD_B9');

INSERT INTO Modifiers (ModifierId, ModifierType, SubjectRequirementSetId) VALUES
	('HSA_MOD_HSA_Y_GOLD_B0', 'MODIFIER_PLAYER_CITIES_ADJUST_CITY_YIELD_CHANGE', 'HSA_RS_HSA_Y_GOLD_B0'),
	('HSA_MOD_HSA_Y_GOLD_B1', 'MODIFIER_PLAYER_CITIES_ADJUST_CITY_YIELD_CHANGE', 'HSA_RS_HSA_Y_GOLD_B1'),
	('HSA_MOD_HSA_Y_GOLD_B2', 'MODIFIER_PLAYER_CITIES_ADJUST_CITY_YIELD_CHANGE', 'HSA_RS_HSA_Y_GOLD_B2'),
	('HSA_MOD_HSA_Y_GOLD_B3', 'MODIFIER_PLAYER_CITIES_ADJUST_CITY_YIELD_CHANGE', 'HSA_RS_HSA_Y_GOLD_B3'),
	('HSA_MOD_HSA_Y_GOLD_B4', 'MODIFIER_PLAYER_CITIES_ADJUST_CITY_YIELD_CHANGE', 'HSA_RS_HSA_Y_GOLD_B4'),
	('HSA_MOD_HSA_Y_GOLD_B5', 'MODIFIER_PLAYER_CITIES_ADJUST_CITY_YIELD_CHANGE', 'HSA_RS_HSA_Y_GOLD_B5'),
	('HSA_MOD_HSA_Y_GOLD_B6', 'MODIFIER_PLAYER_CITIES_ADJUST_CITY_YIELD_CHANGE', 'HSA_RS_HSA_Y_GOLD_B6'),
	('HSA_MOD_HSA_Y_GOLD_B7', 'MODIFIER_PLAYER_CITIES_ADJUST_CITY_YIELD_CHANGE', 'HSA_RS_HSA_Y_GOLD_B7'),
	('HSA_MOD_HSA_Y_GOLD_B8', 'MODIFIER_PLAYER_CITIES_ADJUST_CITY_YIELD_CHANGE', 'HSA_RS_HSA_Y_GOLD_B8'),
	('HSA_MOD_HSA_Y_GOLD_B9', 'MODIFIER_PLAYER_CITIES_ADJUST_CITY_YIELD_CHANGE', 'HSA_RS_HSA_Y_GOLD_B9');
INSERT INTO ModifierArguments (ModifierId, Name, Value) VALUES
	('HSA_MOD_HSA_Y_GOLD_B0', 'YieldType', 'YIELD_GOLD'),
	('HSA_MOD_HSA_Y_GOLD_B0', 'Amount', 1),
	('HSA_MOD_HSA_Y_GOLD_B1', 'YieldType', 'YIELD_GOLD'),
	('HSA_MOD_HSA_Y_GOLD_B1', 'Amount', 2),
	('HSA_MOD_HSA_Y_GOLD_B2', 'YieldType', 'YIELD_GOLD'),
	('HSA_MOD_HSA_Y_GOLD_B2', 'Amount', 4),
	('HSA_MOD_HSA_Y_GOLD_B3', 'YieldType', 'YIELD_GOLD'),
	('HSA_MOD_HSA_Y_GOLD_B3', 'Amount', 8),
	('HSA_MOD_HSA_Y_GOLD_B4', 'YieldType', 'YIELD_GOLD'),
	('HSA_MOD_HSA_Y_GOLD_B4', 'Amount', 16),
	('HSA_MOD_HSA_Y_GOLD_B5', 'YieldType', 'YIELD_GOLD'),
	('HSA_MOD_HSA_Y_GOLD_B5', 'Amount', 32),
	('HSA_MOD_HSA_Y_GOLD_B6', 'YieldType', 'YIELD_GOLD'),
	('HSA_MOD_HSA_Y_GOLD_B6', 'Amount', 64),
	('HSA_MOD_HSA_Y_GOLD_B7', 'YieldType', 'YIELD_GOLD'),
	('HSA_MOD_HSA_Y_GOLD_B7', 'Amount', 128),
	('HSA_MOD_HSA_Y_GOLD_B8', 'YieldType', 'YIELD_GOLD'),
	('HSA_MOD_HSA_Y_GOLD_B8', 'Amount', 256),
	('HSA_MOD_HSA_Y_GOLD_B9', 'YieldType', 'YIELD_GOLD'),
	('HSA_MOD_HSA_Y_GOLD_B9', 'Amount', 512);
INSERT INTO TraitModifiers (TraitType, ModifierId) VALUES
	('TRAIT_CIVILIZATION_HONGSHAN_ACADEMY', 'HSA_MOD_HSA_Y_GOLD_B0'),
	('TRAIT_CIVILIZATION_HONGSHAN_ACADEMY', 'HSA_MOD_HSA_Y_GOLD_B1'),
	('TRAIT_CIVILIZATION_HONGSHAN_ACADEMY', 'HSA_MOD_HSA_Y_GOLD_B2'),
	('TRAIT_CIVILIZATION_HONGSHAN_ACADEMY', 'HSA_MOD_HSA_Y_GOLD_B3'),
	('TRAIT_CIVILIZATION_HONGSHAN_ACADEMY', 'HSA_MOD_HSA_Y_GOLD_B4'),
	('TRAIT_CIVILIZATION_HONGSHAN_ACADEMY', 'HSA_MOD_HSA_Y_GOLD_B5'),
	('TRAIT_CIVILIZATION_HONGSHAN_ACADEMY', 'HSA_MOD_HSA_Y_GOLD_B6'),
	('TRAIT_CIVILIZATION_HONGSHAN_ACADEMY', 'HSA_MOD_HSA_Y_GOLD_B7'),
	('TRAIT_CIVILIZATION_HONGSHAN_ACADEMY', 'HSA_MOD_HSA_Y_GOLD_B8'),
	('TRAIT_CIVILIZATION_HONGSHAN_ACADEMY', 'HSA_MOD_HSA_Y_GOLD_B9');

-- YIELD_SCIENCE
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES
	('HSA_RS_HSA_Y_SCI_B0', 'REQUIREMENTSET_TEST_ALL');
INSERT INTO Requirements (RequirementId, RequirementType) VALUES
	('HSA_REQ_HSA_Y_SCI_B0', 'REQUIREMENT_PLOT_PROPERTY_MATCHES');
INSERT INTO RequirementArguments (RequirementId, Name, Value) VALUES
	('HSA_REQ_HSA_Y_SCI_B0', 'PropertyName', 'HSA_Y_SCI_B0'),
	('HSA_REQ_HSA_Y_SCI_B0', 'PropertyMinimum', 1);
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES
	('HSA_RS_HSA_Y_SCI_B0', 'HSA_REQ_HSA_Y_SCI_B0');
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES
	('HSA_RS_HSA_Y_SCI_B1', 'REQUIREMENTSET_TEST_ALL');
INSERT INTO Requirements (RequirementId, RequirementType) VALUES
	('HSA_REQ_HSA_Y_SCI_B1', 'REQUIREMENT_PLOT_PROPERTY_MATCHES');
INSERT INTO RequirementArguments (RequirementId, Name, Value) VALUES
	('HSA_REQ_HSA_Y_SCI_B1', 'PropertyName', 'HSA_Y_SCI_B1'),
	('HSA_REQ_HSA_Y_SCI_B1', 'PropertyMinimum', 1);
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES
	('HSA_RS_HSA_Y_SCI_B1', 'HSA_REQ_HSA_Y_SCI_B1');
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES
	('HSA_RS_HSA_Y_SCI_B2', 'REQUIREMENTSET_TEST_ALL');
INSERT INTO Requirements (RequirementId, RequirementType) VALUES
	('HSA_REQ_HSA_Y_SCI_B2', 'REQUIREMENT_PLOT_PROPERTY_MATCHES');
INSERT INTO RequirementArguments (RequirementId, Name, Value) VALUES
	('HSA_REQ_HSA_Y_SCI_B2', 'PropertyName', 'HSA_Y_SCI_B2'),
	('HSA_REQ_HSA_Y_SCI_B2', 'PropertyMinimum', 1);
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES
	('HSA_RS_HSA_Y_SCI_B2', 'HSA_REQ_HSA_Y_SCI_B2');
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES
	('HSA_RS_HSA_Y_SCI_B3', 'REQUIREMENTSET_TEST_ALL');
INSERT INTO Requirements (RequirementId, RequirementType) VALUES
	('HSA_REQ_HSA_Y_SCI_B3', 'REQUIREMENT_PLOT_PROPERTY_MATCHES');
INSERT INTO RequirementArguments (RequirementId, Name, Value) VALUES
	('HSA_REQ_HSA_Y_SCI_B3', 'PropertyName', 'HSA_Y_SCI_B3'),
	('HSA_REQ_HSA_Y_SCI_B3', 'PropertyMinimum', 1);
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES
	('HSA_RS_HSA_Y_SCI_B3', 'HSA_REQ_HSA_Y_SCI_B3');
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES
	('HSA_RS_HSA_Y_SCI_B4', 'REQUIREMENTSET_TEST_ALL');
INSERT INTO Requirements (RequirementId, RequirementType) VALUES
	('HSA_REQ_HSA_Y_SCI_B4', 'REQUIREMENT_PLOT_PROPERTY_MATCHES');
INSERT INTO RequirementArguments (RequirementId, Name, Value) VALUES
	('HSA_REQ_HSA_Y_SCI_B4', 'PropertyName', 'HSA_Y_SCI_B4'),
	('HSA_REQ_HSA_Y_SCI_B4', 'PropertyMinimum', 1);
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES
	('HSA_RS_HSA_Y_SCI_B4', 'HSA_REQ_HSA_Y_SCI_B4');
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES
	('HSA_RS_HSA_Y_SCI_B5', 'REQUIREMENTSET_TEST_ALL');
INSERT INTO Requirements (RequirementId, RequirementType) VALUES
	('HSA_REQ_HSA_Y_SCI_B5', 'REQUIREMENT_PLOT_PROPERTY_MATCHES');
INSERT INTO RequirementArguments (RequirementId, Name, Value) VALUES
	('HSA_REQ_HSA_Y_SCI_B5', 'PropertyName', 'HSA_Y_SCI_B5'),
	('HSA_REQ_HSA_Y_SCI_B5', 'PropertyMinimum', 1);
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES
	('HSA_RS_HSA_Y_SCI_B5', 'HSA_REQ_HSA_Y_SCI_B5');
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES
	('HSA_RS_HSA_Y_SCI_B6', 'REQUIREMENTSET_TEST_ALL');
INSERT INTO Requirements (RequirementId, RequirementType) VALUES
	('HSA_REQ_HSA_Y_SCI_B6', 'REQUIREMENT_PLOT_PROPERTY_MATCHES');
INSERT INTO RequirementArguments (RequirementId, Name, Value) VALUES
	('HSA_REQ_HSA_Y_SCI_B6', 'PropertyName', 'HSA_Y_SCI_B6'),
	('HSA_REQ_HSA_Y_SCI_B6', 'PropertyMinimum', 1);
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES
	('HSA_RS_HSA_Y_SCI_B6', 'HSA_REQ_HSA_Y_SCI_B6');
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES
	('HSA_RS_HSA_Y_SCI_B7', 'REQUIREMENTSET_TEST_ALL');
INSERT INTO Requirements (RequirementId, RequirementType) VALUES
	('HSA_REQ_HSA_Y_SCI_B7', 'REQUIREMENT_PLOT_PROPERTY_MATCHES');
INSERT INTO RequirementArguments (RequirementId, Name, Value) VALUES
	('HSA_REQ_HSA_Y_SCI_B7', 'PropertyName', 'HSA_Y_SCI_B7'),
	('HSA_REQ_HSA_Y_SCI_B7', 'PropertyMinimum', 1);
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES
	('HSA_RS_HSA_Y_SCI_B7', 'HSA_REQ_HSA_Y_SCI_B7');
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES
	('HSA_RS_HSA_Y_SCI_B8', 'REQUIREMENTSET_TEST_ALL');
INSERT INTO Requirements (RequirementId, RequirementType) VALUES
	('HSA_REQ_HSA_Y_SCI_B8', 'REQUIREMENT_PLOT_PROPERTY_MATCHES');
INSERT INTO RequirementArguments (RequirementId, Name, Value) VALUES
	('HSA_REQ_HSA_Y_SCI_B8', 'PropertyName', 'HSA_Y_SCI_B8'),
	('HSA_REQ_HSA_Y_SCI_B8', 'PropertyMinimum', 1);
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES
	('HSA_RS_HSA_Y_SCI_B8', 'HSA_REQ_HSA_Y_SCI_B8');
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES
	('HSA_RS_HSA_Y_SCI_B9', 'REQUIREMENTSET_TEST_ALL');
INSERT INTO Requirements (RequirementId, RequirementType) VALUES
	('HSA_REQ_HSA_Y_SCI_B9', 'REQUIREMENT_PLOT_PROPERTY_MATCHES');
INSERT INTO RequirementArguments (RequirementId, Name, Value) VALUES
	('HSA_REQ_HSA_Y_SCI_B9', 'PropertyName', 'HSA_Y_SCI_B9'),
	('HSA_REQ_HSA_Y_SCI_B9', 'PropertyMinimum', 1);
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES
	('HSA_RS_HSA_Y_SCI_B9', 'HSA_REQ_HSA_Y_SCI_B9');

INSERT INTO Modifiers (ModifierId, ModifierType, SubjectRequirementSetId) VALUES
	('HSA_MOD_HSA_Y_SCI_B0', 'MODIFIER_PLAYER_CITIES_ADJUST_CITY_YIELD_CHANGE', 'HSA_RS_HSA_Y_SCI_B0'),
	('HSA_MOD_HSA_Y_SCI_B1', 'MODIFIER_PLAYER_CITIES_ADJUST_CITY_YIELD_CHANGE', 'HSA_RS_HSA_Y_SCI_B1'),
	('HSA_MOD_HSA_Y_SCI_B2', 'MODIFIER_PLAYER_CITIES_ADJUST_CITY_YIELD_CHANGE', 'HSA_RS_HSA_Y_SCI_B2'),
	('HSA_MOD_HSA_Y_SCI_B3', 'MODIFIER_PLAYER_CITIES_ADJUST_CITY_YIELD_CHANGE', 'HSA_RS_HSA_Y_SCI_B3'),
	('HSA_MOD_HSA_Y_SCI_B4', 'MODIFIER_PLAYER_CITIES_ADJUST_CITY_YIELD_CHANGE', 'HSA_RS_HSA_Y_SCI_B4'),
	('HSA_MOD_HSA_Y_SCI_B5', 'MODIFIER_PLAYER_CITIES_ADJUST_CITY_YIELD_CHANGE', 'HSA_RS_HSA_Y_SCI_B5'),
	('HSA_MOD_HSA_Y_SCI_B6', 'MODIFIER_PLAYER_CITIES_ADJUST_CITY_YIELD_CHANGE', 'HSA_RS_HSA_Y_SCI_B6'),
	('HSA_MOD_HSA_Y_SCI_B7', 'MODIFIER_PLAYER_CITIES_ADJUST_CITY_YIELD_CHANGE', 'HSA_RS_HSA_Y_SCI_B7'),
	('HSA_MOD_HSA_Y_SCI_B8', 'MODIFIER_PLAYER_CITIES_ADJUST_CITY_YIELD_CHANGE', 'HSA_RS_HSA_Y_SCI_B8'),
	('HSA_MOD_HSA_Y_SCI_B9', 'MODIFIER_PLAYER_CITIES_ADJUST_CITY_YIELD_CHANGE', 'HSA_RS_HSA_Y_SCI_B9');
INSERT INTO ModifierArguments (ModifierId, Name, Value) VALUES
	('HSA_MOD_HSA_Y_SCI_B0', 'YieldType', 'YIELD_SCIENCE'),
	('HSA_MOD_HSA_Y_SCI_B0', 'Amount', 1),
	('HSA_MOD_HSA_Y_SCI_B1', 'YieldType', 'YIELD_SCIENCE'),
	('HSA_MOD_HSA_Y_SCI_B1', 'Amount', 2),
	('HSA_MOD_HSA_Y_SCI_B2', 'YieldType', 'YIELD_SCIENCE'),
	('HSA_MOD_HSA_Y_SCI_B2', 'Amount', 4),
	('HSA_MOD_HSA_Y_SCI_B3', 'YieldType', 'YIELD_SCIENCE'),
	('HSA_MOD_HSA_Y_SCI_B3', 'Amount', 8),
	('HSA_MOD_HSA_Y_SCI_B4', 'YieldType', 'YIELD_SCIENCE'),
	('HSA_MOD_HSA_Y_SCI_B4', 'Amount', 16),
	('HSA_MOD_HSA_Y_SCI_B5', 'YieldType', 'YIELD_SCIENCE'),
	('HSA_MOD_HSA_Y_SCI_B5', 'Amount', 32),
	('HSA_MOD_HSA_Y_SCI_B6', 'YieldType', 'YIELD_SCIENCE'),
	('HSA_MOD_HSA_Y_SCI_B6', 'Amount', 64),
	('HSA_MOD_HSA_Y_SCI_B7', 'YieldType', 'YIELD_SCIENCE'),
	('HSA_MOD_HSA_Y_SCI_B7', 'Amount', 128),
	('HSA_MOD_HSA_Y_SCI_B8', 'YieldType', 'YIELD_SCIENCE'),
	('HSA_MOD_HSA_Y_SCI_B8', 'Amount', 256),
	('HSA_MOD_HSA_Y_SCI_B9', 'YieldType', 'YIELD_SCIENCE'),
	('HSA_MOD_HSA_Y_SCI_B9', 'Amount', 512);
INSERT INTO TraitModifiers (TraitType, ModifierId) VALUES
	('TRAIT_CIVILIZATION_HONGSHAN_ACADEMY', 'HSA_MOD_HSA_Y_SCI_B0'),
	('TRAIT_CIVILIZATION_HONGSHAN_ACADEMY', 'HSA_MOD_HSA_Y_SCI_B1'),
	('TRAIT_CIVILIZATION_HONGSHAN_ACADEMY', 'HSA_MOD_HSA_Y_SCI_B2'),
	('TRAIT_CIVILIZATION_HONGSHAN_ACADEMY', 'HSA_MOD_HSA_Y_SCI_B3'),
	('TRAIT_CIVILIZATION_HONGSHAN_ACADEMY', 'HSA_MOD_HSA_Y_SCI_B4'),
	('TRAIT_CIVILIZATION_HONGSHAN_ACADEMY', 'HSA_MOD_HSA_Y_SCI_B5'),
	('TRAIT_CIVILIZATION_HONGSHAN_ACADEMY', 'HSA_MOD_HSA_Y_SCI_B6'),
	('TRAIT_CIVILIZATION_HONGSHAN_ACADEMY', 'HSA_MOD_HSA_Y_SCI_B7'),
	('TRAIT_CIVILIZATION_HONGSHAN_ACADEMY', 'HSA_MOD_HSA_Y_SCI_B8'),
	('TRAIT_CIVILIZATION_HONGSHAN_ACADEMY', 'HSA_MOD_HSA_Y_SCI_B9');

-- YIELD_CULTURE
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES
	('HSA_RS_HSA_Y_CULT_B0', 'REQUIREMENTSET_TEST_ALL');
INSERT INTO Requirements (RequirementId, RequirementType) VALUES
	('HSA_REQ_HSA_Y_CULT_B0', 'REQUIREMENT_PLOT_PROPERTY_MATCHES');
INSERT INTO RequirementArguments (RequirementId, Name, Value) VALUES
	('HSA_REQ_HSA_Y_CULT_B0', 'PropertyName', 'HSA_Y_CULT_B0'),
	('HSA_REQ_HSA_Y_CULT_B0', 'PropertyMinimum', 1);
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES
	('HSA_RS_HSA_Y_CULT_B0', 'HSA_REQ_HSA_Y_CULT_B0');
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES
	('HSA_RS_HSA_Y_CULT_B1', 'REQUIREMENTSET_TEST_ALL');
INSERT INTO Requirements (RequirementId, RequirementType) VALUES
	('HSA_REQ_HSA_Y_CULT_B1', 'REQUIREMENT_PLOT_PROPERTY_MATCHES');
INSERT INTO RequirementArguments (RequirementId, Name, Value) VALUES
	('HSA_REQ_HSA_Y_CULT_B1', 'PropertyName', 'HSA_Y_CULT_B1'),
	('HSA_REQ_HSA_Y_CULT_B1', 'PropertyMinimum', 1);
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES
	('HSA_RS_HSA_Y_CULT_B1', 'HSA_REQ_HSA_Y_CULT_B1');
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES
	('HSA_RS_HSA_Y_CULT_B2', 'REQUIREMENTSET_TEST_ALL');
INSERT INTO Requirements (RequirementId, RequirementType) VALUES
	('HSA_REQ_HSA_Y_CULT_B2', 'REQUIREMENT_PLOT_PROPERTY_MATCHES');
INSERT INTO RequirementArguments (RequirementId, Name, Value) VALUES
	('HSA_REQ_HSA_Y_CULT_B2', 'PropertyName', 'HSA_Y_CULT_B2'),
	('HSA_REQ_HSA_Y_CULT_B2', 'PropertyMinimum', 1);
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES
	('HSA_RS_HSA_Y_CULT_B2', 'HSA_REQ_HSA_Y_CULT_B2');
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES
	('HSA_RS_HSA_Y_CULT_B3', 'REQUIREMENTSET_TEST_ALL');
INSERT INTO Requirements (RequirementId, RequirementType) VALUES
	('HSA_REQ_HSA_Y_CULT_B3', 'REQUIREMENT_PLOT_PROPERTY_MATCHES');
INSERT INTO RequirementArguments (RequirementId, Name, Value) VALUES
	('HSA_REQ_HSA_Y_CULT_B3', 'PropertyName', 'HSA_Y_CULT_B3'),
	('HSA_REQ_HSA_Y_CULT_B3', 'PropertyMinimum', 1);
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES
	('HSA_RS_HSA_Y_CULT_B3', 'HSA_REQ_HSA_Y_CULT_B3');
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES
	('HSA_RS_HSA_Y_CULT_B4', 'REQUIREMENTSET_TEST_ALL');
INSERT INTO Requirements (RequirementId, RequirementType) VALUES
	('HSA_REQ_HSA_Y_CULT_B4', 'REQUIREMENT_PLOT_PROPERTY_MATCHES');
INSERT INTO RequirementArguments (RequirementId, Name, Value) VALUES
	('HSA_REQ_HSA_Y_CULT_B4', 'PropertyName', 'HSA_Y_CULT_B4'),
	('HSA_REQ_HSA_Y_CULT_B4', 'PropertyMinimum', 1);
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES
	('HSA_RS_HSA_Y_CULT_B4', 'HSA_REQ_HSA_Y_CULT_B4');
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES
	('HSA_RS_HSA_Y_CULT_B5', 'REQUIREMENTSET_TEST_ALL');
INSERT INTO Requirements (RequirementId, RequirementType) VALUES
	('HSA_REQ_HSA_Y_CULT_B5', 'REQUIREMENT_PLOT_PROPERTY_MATCHES');
INSERT INTO RequirementArguments (RequirementId, Name, Value) VALUES
	('HSA_REQ_HSA_Y_CULT_B5', 'PropertyName', 'HSA_Y_CULT_B5'),
	('HSA_REQ_HSA_Y_CULT_B5', 'PropertyMinimum', 1);
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES
	('HSA_RS_HSA_Y_CULT_B5', 'HSA_REQ_HSA_Y_CULT_B5');
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES
	('HSA_RS_HSA_Y_CULT_B6', 'REQUIREMENTSET_TEST_ALL');
INSERT INTO Requirements (RequirementId, RequirementType) VALUES
	('HSA_REQ_HSA_Y_CULT_B6', 'REQUIREMENT_PLOT_PROPERTY_MATCHES');
INSERT INTO RequirementArguments (RequirementId, Name, Value) VALUES
	('HSA_REQ_HSA_Y_CULT_B6', 'PropertyName', 'HSA_Y_CULT_B6'),
	('HSA_REQ_HSA_Y_CULT_B6', 'PropertyMinimum', 1);
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES
	('HSA_RS_HSA_Y_CULT_B6', 'HSA_REQ_HSA_Y_CULT_B6');
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES
	('HSA_RS_HSA_Y_CULT_B7', 'REQUIREMENTSET_TEST_ALL');
INSERT INTO Requirements (RequirementId, RequirementType) VALUES
	('HSA_REQ_HSA_Y_CULT_B7', 'REQUIREMENT_PLOT_PROPERTY_MATCHES');
INSERT INTO RequirementArguments (RequirementId, Name, Value) VALUES
	('HSA_REQ_HSA_Y_CULT_B7', 'PropertyName', 'HSA_Y_CULT_B7'),
	('HSA_REQ_HSA_Y_CULT_B7', 'PropertyMinimum', 1);
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES
	('HSA_RS_HSA_Y_CULT_B7', 'HSA_REQ_HSA_Y_CULT_B7');
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES
	('HSA_RS_HSA_Y_CULT_B8', 'REQUIREMENTSET_TEST_ALL');
INSERT INTO Requirements (RequirementId, RequirementType) VALUES
	('HSA_REQ_HSA_Y_CULT_B8', 'REQUIREMENT_PLOT_PROPERTY_MATCHES');
INSERT INTO RequirementArguments (RequirementId, Name, Value) VALUES
	('HSA_REQ_HSA_Y_CULT_B8', 'PropertyName', 'HSA_Y_CULT_B8'),
	('HSA_REQ_HSA_Y_CULT_B8', 'PropertyMinimum', 1);
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES
	('HSA_RS_HSA_Y_CULT_B8', 'HSA_REQ_HSA_Y_CULT_B8');
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES
	('HSA_RS_HSA_Y_CULT_B9', 'REQUIREMENTSET_TEST_ALL');
INSERT INTO Requirements (RequirementId, RequirementType) VALUES
	('HSA_REQ_HSA_Y_CULT_B9', 'REQUIREMENT_PLOT_PROPERTY_MATCHES');
INSERT INTO RequirementArguments (RequirementId, Name, Value) VALUES
	('HSA_REQ_HSA_Y_CULT_B9', 'PropertyName', 'HSA_Y_CULT_B9'),
	('HSA_REQ_HSA_Y_CULT_B9', 'PropertyMinimum', 1);
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES
	('HSA_RS_HSA_Y_CULT_B9', 'HSA_REQ_HSA_Y_CULT_B9');

INSERT INTO Modifiers (ModifierId, ModifierType, SubjectRequirementSetId) VALUES
	('HSA_MOD_HSA_Y_CULT_B0', 'MODIFIER_PLAYER_CITIES_ADJUST_CITY_YIELD_CHANGE', 'HSA_RS_HSA_Y_CULT_B0'),
	('HSA_MOD_HSA_Y_CULT_B1', 'MODIFIER_PLAYER_CITIES_ADJUST_CITY_YIELD_CHANGE', 'HSA_RS_HSA_Y_CULT_B1'),
	('HSA_MOD_HSA_Y_CULT_B2', 'MODIFIER_PLAYER_CITIES_ADJUST_CITY_YIELD_CHANGE', 'HSA_RS_HSA_Y_CULT_B2'),
	('HSA_MOD_HSA_Y_CULT_B3', 'MODIFIER_PLAYER_CITIES_ADJUST_CITY_YIELD_CHANGE', 'HSA_RS_HSA_Y_CULT_B3'),
	('HSA_MOD_HSA_Y_CULT_B4', 'MODIFIER_PLAYER_CITIES_ADJUST_CITY_YIELD_CHANGE', 'HSA_RS_HSA_Y_CULT_B4'),
	('HSA_MOD_HSA_Y_CULT_B5', 'MODIFIER_PLAYER_CITIES_ADJUST_CITY_YIELD_CHANGE', 'HSA_RS_HSA_Y_CULT_B5'),
	('HSA_MOD_HSA_Y_CULT_B6', 'MODIFIER_PLAYER_CITIES_ADJUST_CITY_YIELD_CHANGE', 'HSA_RS_HSA_Y_CULT_B6'),
	('HSA_MOD_HSA_Y_CULT_B7', 'MODIFIER_PLAYER_CITIES_ADJUST_CITY_YIELD_CHANGE', 'HSA_RS_HSA_Y_CULT_B7'),
	('HSA_MOD_HSA_Y_CULT_B8', 'MODIFIER_PLAYER_CITIES_ADJUST_CITY_YIELD_CHANGE', 'HSA_RS_HSA_Y_CULT_B8'),
	('HSA_MOD_HSA_Y_CULT_B9', 'MODIFIER_PLAYER_CITIES_ADJUST_CITY_YIELD_CHANGE', 'HSA_RS_HSA_Y_CULT_B9');
INSERT INTO ModifierArguments (ModifierId, Name, Value) VALUES
	('HSA_MOD_HSA_Y_CULT_B0', 'YieldType', 'YIELD_CULTURE'),
	('HSA_MOD_HSA_Y_CULT_B0', 'Amount', 1),
	('HSA_MOD_HSA_Y_CULT_B1', 'YieldType', 'YIELD_CULTURE'),
	('HSA_MOD_HSA_Y_CULT_B1', 'Amount', 2),
	('HSA_MOD_HSA_Y_CULT_B2', 'YieldType', 'YIELD_CULTURE'),
	('HSA_MOD_HSA_Y_CULT_B2', 'Amount', 4),
	('HSA_MOD_HSA_Y_CULT_B3', 'YieldType', 'YIELD_CULTURE'),
	('HSA_MOD_HSA_Y_CULT_B3', 'Amount', 8),
	('HSA_MOD_HSA_Y_CULT_B4', 'YieldType', 'YIELD_CULTURE'),
	('HSA_MOD_HSA_Y_CULT_B4', 'Amount', 16),
	('HSA_MOD_HSA_Y_CULT_B5', 'YieldType', 'YIELD_CULTURE'),
	('HSA_MOD_HSA_Y_CULT_B5', 'Amount', 32),
	('HSA_MOD_HSA_Y_CULT_B6', 'YieldType', 'YIELD_CULTURE'),
	('HSA_MOD_HSA_Y_CULT_B6', 'Amount', 64),
	('HSA_MOD_HSA_Y_CULT_B7', 'YieldType', 'YIELD_CULTURE'),
	('HSA_MOD_HSA_Y_CULT_B7', 'Amount', 128),
	('HSA_MOD_HSA_Y_CULT_B8', 'YieldType', 'YIELD_CULTURE'),
	('HSA_MOD_HSA_Y_CULT_B8', 'Amount', 256),
	('HSA_MOD_HSA_Y_CULT_B9', 'YieldType', 'YIELD_CULTURE'),
	('HSA_MOD_HSA_Y_CULT_B9', 'Amount', 512);
INSERT INTO TraitModifiers (TraitType, ModifierId) VALUES
	('TRAIT_CIVILIZATION_HONGSHAN_ACADEMY', 'HSA_MOD_HSA_Y_CULT_B0'),
	('TRAIT_CIVILIZATION_HONGSHAN_ACADEMY', 'HSA_MOD_HSA_Y_CULT_B1'),
	('TRAIT_CIVILIZATION_HONGSHAN_ACADEMY', 'HSA_MOD_HSA_Y_CULT_B2'),
	('TRAIT_CIVILIZATION_HONGSHAN_ACADEMY', 'HSA_MOD_HSA_Y_CULT_B3'),
	('TRAIT_CIVILIZATION_HONGSHAN_ACADEMY', 'HSA_MOD_HSA_Y_CULT_B4'),
	('TRAIT_CIVILIZATION_HONGSHAN_ACADEMY', 'HSA_MOD_HSA_Y_CULT_B5'),
	('TRAIT_CIVILIZATION_HONGSHAN_ACADEMY', 'HSA_MOD_HSA_Y_CULT_B6'),
	('TRAIT_CIVILIZATION_HONGSHAN_ACADEMY', 'HSA_MOD_HSA_Y_CULT_B7'),
	('TRAIT_CIVILIZATION_HONGSHAN_ACADEMY', 'HSA_MOD_HSA_Y_CULT_B8'),
	('TRAIT_CIVILIZATION_HONGSHAN_ACADEMY', 'HSA_MOD_HSA_Y_CULT_B9');

-- YIELD_FAITH
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES
	('HSA_RS_HSA_Y_FAITH_B0', 'REQUIREMENTSET_TEST_ALL');
INSERT INTO Requirements (RequirementId, RequirementType) VALUES
	('HSA_REQ_HSA_Y_FAITH_B0', 'REQUIREMENT_PLOT_PROPERTY_MATCHES');
INSERT INTO RequirementArguments (RequirementId, Name, Value) VALUES
	('HSA_REQ_HSA_Y_FAITH_B0', 'PropertyName', 'HSA_Y_FAITH_B0'),
	('HSA_REQ_HSA_Y_FAITH_B0', 'PropertyMinimum', 1);
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES
	('HSA_RS_HSA_Y_FAITH_B0', 'HSA_REQ_HSA_Y_FAITH_B0');
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES
	('HSA_RS_HSA_Y_FAITH_B1', 'REQUIREMENTSET_TEST_ALL');
INSERT INTO Requirements (RequirementId, RequirementType) VALUES
	('HSA_REQ_HSA_Y_FAITH_B1', 'REQUIREMENT_PLOT_PROPERTY_MATCHES');
INSERT INTO RequirementArguments (RequirementId, Name, Value) VALUES
	('HSA_REQ_HSA_Y_FAITH_B1', 'PropertyName', 'HSA_Y_FAITH_B1'),
	('HSA_REQ_HSA_Y_FAITH_B1', 'PropertyMinimum', 1);
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES
	('HSA_RS_HSA_Y_FAITH_B1', 'HSA_REQ_HSA_Y_FAITH_B1');
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES
	('HSA_RS_HSA_Y_FAITH_B2', 'REQUIREMENTSET_TEST_ALL');
INSERT INTO Requirements (RequirementId, RequirementType) VALUES
	('HSA_REQ_HSA_Y_FAITH_B2', 'REQUIREMENT_PLOT_PROPERTY_MATCHES');
INSERT INTO RequirementArguments (RequirementId, Name, Value) VALUES
	('HSA_REQ_HSA_Y_FAITH_B2', 'PropertyName', 'HSA_Y_FAITH_B2'),
	('HSA_REQ_HSA_Y_FAITH_B2', 'PropertyMinimum', 1);
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES
	('HSA_RS_HSA_Y_FAITH_B2', 'HSA_REQ_HSA_Y_FAITH_B2');
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES
	('HSA_RS_HSA_Y_FAITH_B3', 'REQUIREMENTSET_TEST_ALL');
INSERT INTO Requirements (RequirementId, RequirementType) VALUES
	('HSA_REQ_HSA_Y_FAITH_B3', 'REQUIREMENT_PLOT_PROPERTY_MATCHES');
INSERT INTO RequirementArguments (RequirementId, Name, Value) VALUES
	('HSA_REQ_HSA_Y_FAITH_B3', 'PropertyName', 'HSA_Y_FAITH_B3'),
	('HSA_REQ_HSA_Y_FAITH_B3', 'PropertyMinimum', 1);
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES
	('HSA_RS_HSA_Y_FAITH_B3', 'HSA_REQ_HSA_Y_FAITH_B3');
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES
	('HSA_RS_HSA_Y_FAITH_B4', 'REQUIREMENTSET_TEST_ALL');
INSERT INTO Requirements (RequirementId, RequirementType) VALUES
	('HSA_REQ_HSA_Y_FAITH_B4', 'REQUIREMENT_PLOT_PROPERTY_MATCHES');
INSERT INTO RequirementArguments (RequirementId, Name, Value) VALUES
	('HSA_REQ_HSA_Y_FAITH_B4', 'PropertyName', 'HSA_Y_FAITH_B4'),
	('HSA_REQ_HSA_Y_FAITH_B4', 'PropertyMinimum', 1);
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES
	('HSA_RS_HSA_Y_FAITH_B4', 'HSA_REQ_HSA_Y_FAITH_B4');
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES
	('HSA_RS_HSA_Y_FAITH_B5', 'REQUIREMENTSET_TEST_ALL');
INSERT INTO Requirements (RequirementId, RequirementType) VALUES
	('HSA_REQ_HSA_Y_FAITH_B5', 'REQUIREMENT_PLOT_PROPERTY_MATCHES');
INSERT INTO RequirementArguments (RequirementId, Name, Value) VALUES
	('HSA_REQ_HSA_Y_FAITH_B5', 'PropertyName', 'HSA_Y_FAITH_B5'),
	('HSA_REQ_HSA_Y_FAITH_B5', 'PropertyMinimum', 1);
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES
	('HSA_RS_HSA_Y_FAITH_B5', 'HSA_REQ_HSA_Y_FAITH_B5');
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES
	('HSA_RS_HSA_Y_FAITH_B6', 'REQUIREMENTSET_TEST_ALL');
INSERT INTO Requirements (RequirementId, RequirementType) VALUES
	('HSA_REQ_HSA_Y_FAITH_B6', 'REQUIREMENT_PLOT_PROPERTY_MATCHES');
INSERT INTO RequirementArguments (RequirementId, Name, Value) VALUES
	('HSA_REQ_HSA_Y_FAITH_B6', 'PropertyName', 'HSA_Y_FAITH_B6'),
	('HSA_REQ_HSA_Y_FAITH_B6', 'PropertyMinimum', 1);
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES
	('HSA_RS_HSA_Y_FAITH_B6', 'HSA_REQ_HSA_Y_FAITH_B6');
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES
	('HSA_RS_HSA_Y_FAITH_B7', 'REQUIREMENTSET_TEST_ALL');
INSERT INTO Requirements (RequirementId, RequirementType) VALUES
	('HSA_REQ_HSA_Y_FAITH_B7', 'REQUIREMENT_PLOT_PROPERTY_MATCHES');
INSERT INTO RequirementArguments (RequirementId, Name, Value) VALUES
	('HSA_REQ_HSA_Y_FAITH_B7', 'PropertyName', 'HSA_Y_FAITH_B7'),
	('HSA_REQ_HSA_Y_FAITH_B7', 'PropertyMinimum', 1);
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES
	('HSA_RS_HSA_Y_FAITH_B7', 'HSA_REQ_HSA_Y_FAITH_B7');
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES
	('HSA_RS_HSA_Y_FAITH_B8', 'REQUIREMENTSET_TEST_ALL');
INSERT INTO Requirements (RequirementId, RequirementType) VALUES
	('HSA_REQ_HSA_Y_FAITH_B8', 'REQUIREMENT_PLOT_PROPERTY_MATCHES');
INSERT INTO RequirementArguments (RequirementId, Name, Value) VALUES
	('HSA_REQ_HSA_Y_FAITH_B8', 'PropertyName', 'HSA_Y_FAITH_B8'),
	('HSA_REQ_HSA_Y_FAITH_B8', 'PropertyMinimum', 1);
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES
	('HSA_RS_HSA_Y_FAITH_B8', 'HSA_REQ_HSA_Y_FAITH_B8');
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES
	('HSA_RS_HSA_Y_FAITH_B9', 'REQUIREMENTSET_TEST_ALL');
INSERT INTO Requirements (RequirementId, RequirementType) VALUES
	('HSA_REQ_HSA_Y_FAITH_B9', 'REQUIREMENT_PLOT_PROPERTY_MATCHES');
INSERT INTO RequirementArguments (RequirementId, Name, Value) VALUES
	('HSA_REQ_HSA_Y_FAITH_B9', 'PropertyName', 'HSA_Y_FAITH_B9'),
	('HSA_REQ_HSA_Y_FAITH_B9', 'PropertyMinimum', 1);
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES
	('HSA_RS_HSA_Y_FAITH_B9', 'HSA_REQ_HSA_Y_FAITH_B9');

INSERT INTO Modifiers (ModifierId, ModifierType, SubjectRequirementSetId) VALUES
	('HSA_MOD_HSA_Y_FAITH_B0', 'MODIFIER_PLAYER_CITIES_ADJUST_CITY_YIELD_CHANGE', 'HSA_RS_HSA_Y_FAITH_B0'),
	('HSA_MOD_HSA_Y_FAITH_B1', 'MODIFIER_PLAYER_CITIES_ADJUST_CITY_YIELD_CHANGE', 'HSA_RS_HSA_Y_FAITH_B1'),
	('HSA_MOD_HSA_Y_FAITH_B2', 'MODIFIER_PLAYER_CITIES_ADJUST_CITY_YIELD_CHANGE', 'HSA_RS_HSA_Y_FAITH_B2'),
	('HSA_MOD_HSA_Y_FAITH_B3', 'MODIFIER_PLAYER_CITIES_ADJUST_CITY_YIELD_CHANGE', 'HSA_RS_HSA_Y_FAITH_B3'),
	('HSA_MOD_HSA_Y_FAITH_B4', 'MODIFIER_PLAYER_CITIES_ADJUST_CITY_YIELD_CHANGE', 'HSA_RS_HSA_Y_FAITH_B4'),
	('HSA_MOD_HSA_Y_FAITH_B5', 'MODIFIER_PLAYER_CITIES_ADJUST_CITY_YIELD_CHANGE', 'HSA_RS_HSA_Y_FAITH_B5'),
	('HSA_MOD_HSA_Y_FAITH_B6', 'MODIFIER_PLAYER_CITIES_ADJUST_CITY_YIELD_CHANGE', 'HSA_RS_HSA_Y_FAITH_B6'),
	('HSA_MOD_HSA_Y_FAITH_B7', 'MODIFIER_PLAYER_CITIES_ADJUST_CITY_YIELD_CHANGE', 'HSA_RS_HSA_Y_FAITH_B7'),
	('HSA_MOD_HSA_Y_FAITH_B8', 'MODIFIER_PLAYER_CITIES_ADJUST_CITY_YIELD_CHANGE', 'HSA_RS_HSA_Y_FAITH_B8'),
	('HSA_MOD_HSA_Y_FAITH_B9', 'MODIFIER_PLAYER_CITIES_ADJUST_CITY_YIELD_CHANGE', 'HSA_RS_HSA_Y_FAITH_B9');
INSERT INTO ModifierArguments (ModifierId, Name, Value) VALUES
	('HSA_MOD_HSA_Y_FAITH_B0', 'YieldType', 'YIELD_FAITH'),
	('HSA_MOD_HSA_Y_FAITH_B0', 'Amount', 1),
	('HSA_MOD_HSA_Y_FAITH_B1', 'YieldType', 'YIELD_FAITH'),
	('HSA_MOD_HSA_Y_FAITH_B1', 'Amount', 2),
	('HSA_MOD_HSA_Y_FAITH_B2', 'YieldType', 'YIELD_FAITH'),
	('HSA_MOD_HSA_Y_FAITH_B2', 'Amount', 4),
	('HSA_MOD_HSA_Y_FAITH_B3', 'YieldType', 'YIELD_FAITH'),
	('HSA_MOD_HSA_Y_FAITH_B3', 'Amount', 8),
	('HSA_MOD_HSA_Y_FAITH_B4', 'YieldType', 'YIELD_FAITH'),
	('HSA_MOD_HSA_Y_FAITH_B4', 'Amount', 16),
	('HSA_MOD_HSA_Y_FAITH_B5', 'YieldType', 'YIELD_FAITH'),
	('HSA_MOD_HSA_Y_FAITH_B5', 'Amount', 32),
	('HSA_MOD_HSA_Y_FAITH_B6', 'YieldType', 'YIELD_FAITH'),
	('HSA_MOD_HSA_Y_FAITH_B6', 'Amount', 64),
	('HSA_MOD_HSA_Y_FAITH_B7', 'YieldType', 'YIELD_FAITH'),
	('HSA_MOD_HSA_Y_FAITH_B7', 'Amount', 128),
	('HSA_MOD_HSA_Y_FAITH_B8', 'YieldType', 'YIELD_FAITH'),
	('HSA_MOD_HSA_Y_FAITH_B8', 'Amount', 256),
	('HSA_MOD_HSA_Y_FAITH_B9', 'YieldType', 'YIELD_FAITH'),
	('HSA_MOD_HSA_Y_FAITH_B9', 'Amount', 512);
INSERT INTO TraitModifiers (TraitType, ModifierId) VALUES
	('TRAIT_CIVILIZATION_HONGSHAN_ACADEMY', 'HSA_MOD_HSA_Y_FAITH_B0'),
	('TRAIT_CIVILIZATION_HONGSHAN_ACADEMY', 'HSA_MOD_HSA_Y_FAITH_B1'),
	('TRAIT_CIVILIZATION_HONGSHAN_ACADEMY', 'HSA_MOD_HSA_Y_FAITH_B2'),
	('TRAIT_CIVILIZATION_HONGSHAN_ACADEMY', 'HSA_MOD_HSA_Y_FAITH_B3'),
	('TRAIT_CIVILIZATION_HONGSHAN_ACADEMY', 'HSA_MOD_HSA_Y_FAITH_B4'),
	('TRAIT_CIVILIZATION_HONGSHAN_ACADEMY', 'HSA_MOD_HSA_Y_FAITH_B5'),
	('TRAIT_CIVILIZATION_HONGSHAN_ACADEMY', 'HSA_MOD_HSA_Y_FAITH_B6'),
	('TRAIT_CIVILIZATION_HONGSHAN_ACADEMY', 'HSA_MOD_HSA_Y_FAITH_B7'),
	('TRAIT_CIVILIZATION_HONGSHAN_ACADEMY', 'HSA_MOD_HSA_Y_FAITH_B8'),
	('TRAIT_CIVILIZATION_HONGSHAN_ACADEMY', 'HSA_MOD_HSA_Y_FAITH_B9');

-- Upper bits allow concentrated Sign Off bonuses well beyond ordinary city yields.
CREATE TEMPORARY TABLE HSA_UpperYieldBits AS
WITH RECURSIVE Bits(Bit, Amount) AS (VALUES(10, 1024) UNION ALL SELECT Bit+1, Amount*2 FROM Bits WHERE Bit<19)
SELECT substr(r.RequirementSetId,8,length(r.RequirementSetId)-10) || '_B' || b.Bit AS Id,
       m.Value AS YieldType, b.Amount AS Amount
FROM RequirementSets r JOIN ModifierArguments m ON m.ModifierId='HSA_MOD_' || substr(r.RequirementSetId,8)
CROSS JOIN Bits b WHERE r.RequirementSetId GLOB 'HSA_RS_HSA_Y_*_B0' AND m.Name='YieldType';
INSERT INTO RequirementSets (RequirementSetId,RequirementSetType) SELECT 'HSA_RS_'||Id, 'REQUIREMENTSET_TEST_ALL' FROM HSA_UpperYieldBits;
INSERT INTO Requirements (RequirementId,RequirementType) SELECT 'HSA_REQ_'||Id,'REQUIREMENT_PLOT_PROPERTY_MATCHES' FROM HSA_UpperYieldBits;
INSERT INTO RequirementArguments (RequirementId,Name,Value) SELECT 'HSA_REQ_'||Id,'PropertyName',Id FROM HSA_UpperYieldBits
UNION ALL SELECT 'HSA_REQ_'||Id,'PropertyMinimum',1 FROM HSA_UpperYieldBits;
INSERT INTO RequirementSetRequirements (RequirementSetId,RequirementId) SELECT 'HSA_RS_'||Id,'HSA_REQ_'||Id FROM HSA_UpperYieldBits;
INSERT INTO Modifiers (ModifierId,ModifierType,SubjectRequirementSetId) SELECT 'HSA_MOD_'||Id,'MODIFIER_PLAYER_CITIES_ADJUST_CITY_YIELD_CHANGE','HSA_RS_'||Id FROM HSA_UpperYieldBits;
INSERT INTO ModifierArguments (ModifierId,Name,Value) SELECT 'HSA_MOD_'||Id,'YieldType',YieldType FROM HSA_UpperYieldBits
UNION ALL SELECT 'HSA_MOD_'||Id,'Amount',Amount FROM HSA_UpperYieldBits;
INSERT INTO TraitModifiers (TraitType,ModifierId) SELECT 'TRAIT_CIVILIZATION_HONGSHAN_ACADEMY','HSA_MOD_'||Id FROM HSA_UpperYieldBits;
DROP TABLE HSA_UpperYieldBits;
