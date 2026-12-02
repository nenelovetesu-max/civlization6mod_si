-- 宏山科学院 · 祀 (Hongshan Academy - Si) v0.4.5
-- 山河为墨, inherited tile yields, worked out by the Lua script and shown on the district
-- itself: a district next to a natural wonder, or on a tile that had more than its terrain /
-- feature / resource yields, also gives what the tile gave the last time it was empty
-- (including the site’s natural wonder yields, counted once).
-- Written as 5 bit properties HSA_DT_<yield>_B0 .. _B4 on the district's plot.

-- YIELD_FOOD
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES
	('HSA_RS_HSA_DT_FOOD_B0', 'REQUIREMENTSET_TEST_ALL');
INSERT INTO Requirements (RequirementId, RequirementType) VALUES
	('HSA_REQ_HSA_DT_FOOD_B0', 'REQUIREMENT_PLOT_PROPERTY_MATCHES');
INSERT INTO RequirementArguments (RequirementId, Name, Value) VALUES
	('HSA_REQ_HSA_DT_FOOD_B0', 'PropertyName', 'HSA_DT_FOOD_B0'),
	('HSA_REQ_HSA_DT_FOOD_B0', 'PropertyMinimum', 1);
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES
	('HSA_RS_HSA_DT_FOOD_B0', 'HSA_REQ_HSA_DT_FOOD_B0');
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES
	('HSA_RS_HSA_DT_FOOD_B1', 'REQUIREMENTSET_TEST_ALL');
INSERT INTO Requirements (RequirementId, RequirementType) VALUES
	('HSA_REQ_HSA_DT_FOOD_B1', 'REQUIREMENT_PLOT_PROPERTY_MATCHES');
INSERT INTO RequirementArguments (RequirementId, Name, Value) VALUES
	('HSA_REQ_HSA_DT_FOOD_B1', 'PropertyName', 'HSA_DT_FOOD_B1'),
	('HSA_REQ_HSA_DT_FOOD_B1', 'PropertyMinimum', 1);
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES
	('HSA_RS_HSA_DT_FOOD_B1', 'HSA_REQ_HSA_DT_FOOD_B1');
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES
	('HSA_RS_HSA_DT_FOOD_B2', 'REQUIREMENTSET_TEST_ALL');
INSERT INTO Requirements (RequirementId, RequirementType) VALUES
	('HSA_REQ_HSA_DT_FOOD_B2', 'REQUIREMENT_PLOT_PROPERTY_MATCHES');
INSERT INTO RequirementArguments (RequirementId, Name, Value) VALUES
	('HSA_REQ_HSA_DT_FOOD_B2', 'PropertyName', 'HSA_DT_FOOD_B2'),
	('HSA_REQ_HSA_DT_FOOD_B2', 'PropertyMinimum', 1);
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES
	('HSA_RS_HSA_DT_FOOD_B2', 'HSA_REQ_HSA_DT_FOOD_B2');
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES
	('HSA_RS_HSA_DT_FOOD_B3', 'REQUIREMENTSET_TEST_ALL');
INSERT INTO Requirements (RequirementId, RequirementType) VALUES
	('HSA_REQ_HSA_DT_FOOD_B3', 'REQUIREMENT_PLOT_PROPERTY_MATCHES');
INSERT INTO RequirementArguments (RequirementId, Name, Value) VALUES
	('HSA_REQ_HSA_DT_FOOD_B3', 'PropertyName', 'HSA_DT_FOOD_B3'),
	('HSA_REQ_HSA_DT_FOOD_B3', 'PropertyMinimum', 1);
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES
	('HSA_RS_HSA_DT_FOOD_B3', 'HSA_REQ_HSA_DT_FOOD_B3');
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES
	('HSA_RS_HSA_DT_FOOD_B4', 'REQUIREMENTSET_TEST_ALL');
INSERT INTO Requirements (RequirementId, RequirementType) VALUES
	('HSA_REQ_HSA_DT_FOOD_B4', 'REQUIREMENT_PLOT_PROPERTY_MATCHES');
INSERT INTO RequirementArguments (RequirementId, Name, Value) VALUES
	('HSA_REQ_HSA_DT_FOOD_B4', 'PropertyName', 'HSA_DT_FOOD_B4'),
	('HSA_REQ_HSA_DT_FOOD_B4', 'PropertyMinimum', 1);
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES
	('HSA_RS_HSA_DT_FOOD_B4', 'HSA_REQ_HSA_DT_FOOD_B4');

INSERT INTO Modifiers (ModifierId, ModifierType, SubjectRequirementSetId) VALUES
	('HSA_MOD_HSA_DT_FOOD_B0', 'MODIFIER_PLAYER_DISTRICTS_ADJUST_YIELD_CHANGE', 'HSA_RS_HSA_DT_FOOD_B0'),
	('HSA_MOD_HSA_DT_FOOD_B1', 'MODIFIER_PLAYER_DISTRICTS_ADJUST_YIELD_CHANGE', 'HSA_RS_HSA_DT_FOOD_B1'),
	('HSA_MOD_HSA_DT_FOOD_B2', 'MODIFIER_PLAYER_DISTRICTS_ADJUST_YIELD_CHANGE', 'HSA_RS_HSA_DT_FOOD_B2'),
	('HSA_MOD_HSA_DT_FOOD_B3', 'MODIFIER_PLAYER_DISTRICTS_ADJUST_YIELD_CHANGE', 'HSA_RS_HSA_DT_FOOD_B3'),
	('HSA_MOD_HSA_DT_FOOD_B4', 'MODIFIER_PLAYER_DISTRICTS_ADJUST_YIELD_CHANGE', 'HSA_RS_HSA_DT_FOOD_B4');
INSERT INTO ModifierArguments (ModifierId, Name, Value) VALUES
	('HSA_MOD_HSA_DT_FOOD_B0', 'YieldType', 'YIELD_FOOD'),
	('HSA_MOD_HSA_DT_FOOD_B0', 'Amount', 1),
	('HSA_MOD_HSA_DT_FOOD_B1', 'YieldType', 'YIELD_FOOD'),
	('HSA_MOD_HSA_DT_FOOD_B1', 'Amount', 2),
	('HSA_MOD_HSA_DT_FOOD_B2', 'YieldType', 'YIELD_FOOD'),
	('HSA_MOD_HSA_DT_FOOD_B2', 'Amount', 4),
	('HSA_MOD_HSA_DT_FOOD_B3', 'YieldType', 'YIELD_FOOD'),
	('HSA_MOD_HSA_DT_FOOD_B3', 'Amount', 8),
	('HSA_MOD_HSA_DT_FOOD_B4', 'YieldType', 'YIELD_FOOD'),
	('HSA_MOD_HSA_DT_FOOD_B4', 'Amount', 16);
INSERT INTO TraitModifiers (TraitType, ModifierId) VALUES
	('TRAIT_LEADER_HONGSHAN_SI', 'HSA_MOD_HSA_DT_FOOD_B0'),
	('TRAIT_LEADER_HONGSHAN_SI', 'HSA_MOD_HSA_DT_FOOD_B1'),
	('TRAIT_LEADER_HONGSHAN_SI', 'HSA_MOD_HSA_DT_FOOD_B2'),
	('TRAIT_LEADER_HONGSHAN_SI', 'HSA_MOD_HSA_DT_FOOD_B3'),
	('TRAIT_LEADER_HONGSHAN_SI', 'HSA_MOD_HSA_DT_FOOD_B4');

-- YIELD_PRODUCTION
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES
	('HSA_RS_HSA_DT_PROD_B0', 'REQUIREMENTSET_TEST_ALL');
INSERT INTO Requirements (RequirementId, RequirementType) VALUES
	('HSA_REQ_HSA_DT_PROD_B0', 'REQUIREMENT_PLOT_PROPERTY_MATCHES');
INSERT INTO RequirementArguments (RequirementId, Name, Value) VALUES
	('HSA_REQ_HSA_DT_PROD_B0', 'PropertyName', 'HSA_DT_PROD_B0'),
	('HSA_REQ_HSA_DT_PROD_B0', 'PropertyMinimum', 1);
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES
	('HSA_RS_HSA_DT_PROD_B0', 'HSA_REQ_HSA_DT_PROD_B0');
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES
	('HSA_RS_HSA_DT_PROD_B1', 'REQUIREMENTSET_TEST_ALL');
INSERT INTO Requirements (RequirementId, RequirementType) VALUES
	('HSA_REQ_HSA_DT_PROD_B1', 'REQUIREMENT_PLOT_PROPERTY_MATCHES');
INSERT INTO RequirementArguments (RequirementId, Name, Value) VALUES
	('HSA_REQ_HSA_DT_PROD_B1', 'PropertyName', 'HSA_DT_PROD_B1'),
	('HSA_REQ_HSA_DT_PROD_B1', 'PropertyMinimum', 1);
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES
	('HSA_RS_HSA_DT_PROD_B1', 'HSA_REQ_HSA_DT_PROD_B1');
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES
	('HSA_RS_HSA_DT_PROD_B2', 'REQUIREMENTSET_TEST_ALL');
INSERT INTO Requirements (RequirementId, RequirementType) VALUES
	('HSA_REQ_HSA_DT_PROD_B2', 'REQUIREMENT_PLOT_PROPERTY_MATCHES');
INSERT INTO RequirementArguments (RequirementId, Name, Value) VALUES
	('HSA_REQ_HSA_DT_PROD_B2', 'PropertyName', 'HSA_DT_PROD_B2'),
	('HSA_REQ_HSA_DT_PROD_B2', 'PropertyMinimum', 1);
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES
	('HSA_RS_HSA_DT_PROD_B2', 'HSA_REQ_HSA_DT_PROD_B2');
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES
	('HSA_RS_HSA_DT_PROD_B3', 'REQUIREMENTSET_TEST_ALL');
INSERT INTO Requirements (RequirementId, RequirementType) VALUES
	('HSA_REQ_HSA_DT_PROD_B3', 'REQUIREMENT_PLOT_PROPERTY_MATCHES');
INSERT INTO RequirementArguments (RequirementId, Name, Value) VALUES
	('HSA_REQ_HSA_DT_PROD_B3', 'PropertyName', 'HSA_DT_PROD_B3'),
	('HSA_REQ_HSA_DT_PROD_B3', 'PropertyMinimum', 1);
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES
	('HSA_RS_HSA_DT_PROD_B3', 'HSA_REQ_HSA_DT_PROD_B3');
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES
	('HSA_RS_HSA_DT_PROD_B4', 'REQUIREMENTSET_TEST_ALL');
INSERT INTO Requirements (RequirementId, RequirementType) VALUES
	('HSA_REQ_HSA_DT_PROD_B4', 'REQUIREMENT_PLOT_PROPERTY_MATCHES');
INSERT INTO RequirementArguments (RequirementId, Name, Value) VALUES
	('HSA_REQ_HSA_DT_PROD_B4', 'PropertyName', 'HSA_DT_PROD_B4'),
	('HSA_REQ_HSA_DT_PROD_B4', 'PropertyMinimum', 1);
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES
	('HSA_RS_HSA_DT_PROD_B4', 'HSA_REQ_HSA_DT_PROD_B4');

INSERT INTO Modifiers (ModifierId, ModifierType, SubjectRequirementSetId) VALUES
	('HSA_MOD_HSA_DT_PROD_B0', 'MODIFIER_PLAYER_DISTRICTS_ADJUST_YIELD_CHANGE', 'HSA_RS_HSA_DT_PROD_B0'),
	('HSA_MOD_HSA_DT_PROD_B1', 'MODIFIER_PLAYER_DISTRICTS_ADJUST_YIELD_CHANGE', 'HSA_RS_HSA_DT_PROD_B1'),
	('HSA_MOD_HSA_DT_PROD_B2', 'MODIFIER_PLAYER_DISTRICTS_ADJUST_YIELD_CHANGE', 'HSA_RS_HSA_DT_PROD_B2'),
	('HSA_MOD_HSA_DT_PROD_B3', 'MODIFIER_PLAYER_DISTRICTS_ADJUST_YIELD_CHANGE', 'HSA_RS_HSA_DT_PROD_B3'),
	('HSA_MOD_HSA_DT_PROD_B4', 'MODIFIER_PLAYER_DISTRICTS_ADJUST_YIELD_CHANGE', 'HSA_RS_HSA_DT_PROD_B4');
INSERT INTO ModifierArguments (ModifierId, Name, Value) VALUES
	('HSA_MOD_HSA_DT_PROD_B0', 'YieldType', 'YIELD_PRODUCTION'),
	('HSA_MOD_HSA_DT_PROD_B0', 'Amount', 1),
	('HSA_MOD_HSA_DT_PROD_B1', 'YieldType', 'YIELD_PRODUCTION'),
	('HSA_MOD_HSA_DT_PROD_B1', 'Amount', 2),
	('HSA_MOD_HSA_DT_PROD_B2', 'YieldType', 'YIELD_PRODUCTION'),
	('HSA_MOD_HSA_DT_PROD_B2', 'Amount', 4),
	('HSA_MOD_HSA_DT_PROD_B3', 'YieldType', 'YIELD_PRODUCTION'),
	('HSA_MOD_HSA_DT_PROD_B3', 'Amount', 8),
	('HSA_MOD_HSA_DT_PROD_B4', 'YieldType', 'YIELD_PRODUCTION'),
	('HSA_MOD_HSA_DT_PROD_B4', 'Amount', 16);
INSERT INTO TraitModifiers (TraitType, ModifierId) VALUES
	('TRAIT_LEADER_HONGSHAN_SI', 'HSA_MOD_HSA_DT_PROD_B0'),
	('TRAIT_LEADER_HONGSHAN_SI', 'HSA_MOD_HSA_DT_PROD_B1'),
	('TRAIT_LEADER_HONGSHAN_SI', 'HSA_MOD_HSA_DT_PROD_B2'),
	('TRAIT_LEADER_HONGSHAN_SI', 'HSA_MOD_HSA_DT_PROD_B3'),
	('TRAIT_LEADER_HONGSHAN_SI', 'HSA_MOD_HSA_DT_PROD_B4');

-- YIELD_GOLD
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES
	('HSA_RS_HSA_DT_GOLD_B0', 'REQUIREMENTSET_TEST_ALL');
INSERT INTO Requirements (RequirementId, RequirementType) VALUES
	('HSA_REQ_HSA_DT_GOLD_B0', 'REQUIREMENT_PLOT_PROPERTY_MATCHES');
INSERT INTO RequirementArguments (RequirementId, Name, Value) VALUES
	('HSA_REQ_HSA_DT_GOLD_B0', 'PropertyName', 'HSA_DT_GOLD_B0'),
	('HSA_REQ_HSA_DT_GOLD_B0', 'PropertyMinimum', 1);
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES
	('HSA_RS_HSA_DT_GOLD_B0', 'HSA_REQ_HSA_DT_GOLD_B0');
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES
	('HSA_RS_HSA_DT_GOLD_B1', 'REQUIREMENTSET_TEST_ALL');
INSERT INTO Requirements (RequirementId, RequirementType) VALUES
	('HSA_REQ_HSA_DT_GOLD_B1', 'REQUIREMENT_PLOT_PROPERTY_MATCHES');
INSERT INTO RequirementArguments (RequirementId, Name, Value) VALUES
	('HSA_REQ_HSA_DT_GOLD_B1', 'PropertyName', 'HSA_DT_GOLD_B1'),
	('HSA_REQ_HSA_DT_GOLD_B1', 'PropertyMinimum', 1);
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES
	('HSA_RS_HSA_DT_GOLD_B1', 'HSA_REQ_HSA_DT_GOLD_B1');
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES
	('HSA_RS_HSA_DT_GOLD_B2', 'REQUIREMENTSET_TEST_ALL');
INSERT INTO Requirements (RequirementId, RequirementType) VALUES
	('HSA_REQ_HSA_DT_GOLD_B2', 'REQUIREMENT_PLOT_PROPERTY_MATCHES');
INSERT INTO RequirementArguments (RequirementId, Name, Value) VALUES
	('HSA_REQ_HSA_DT_GOLD_B2', 'PropertyName', 'HSA_DT_GOLD_B2'),
	('HSA_REQ_HSA_DT_GOLD_B2', 'PropertyMinimum', 1);
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES
	('HSA_RS_HSA_DT_GOLD_B2', 'HSA_REQ_HSA_DT_GOLD_B2');
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES
	('HSA_RS_HSA_DT_GOLD_B3', 'REQUIREMENTSET_TEST_ALL');
INSERT INTO Requirements (RequirementId, RequirementType) VALUES
	('HSA_REQ_HSA_DT_GOLD_B3', 'REQUIREMENT_PLOT_PROPERTY_MATCHES');
INSERT INTO RequirementArguments (RequirementId, Name, Value) VALUES
	('HSA_REQ_HSA_DT_GOLD_B3', 'PropertyName', 'HSA_DT_GOLD_B3'),
	('HSA_REQ_HSA_DT_GOLD_B3', 'PropertyMinimum', 1);
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES
	('HSA_RS_HSA_DT_GOLD_B3', 'HSA_REQ_HSA_DT_GOLD_B3');
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES
	('HSA_RS_HSA_DT_GOLD_B4', 'REQUIREMENTSET_TEST_ALL');
INSERT INTO Requirements (RequirementId, RequirementType) VALUES
	('HSA_REQ_HSA_DT_GOLD_B4', 'REQUIREMENT_PLOT_PROPERTY_MATCHES');
INSERT INTO RequirementArguments (RequirementId, Name, Value) VALUES
	('HSA_REQ_HSA_DT_GOLD_B4', 'PropertyName', 'HSA_DT_GOLD_B4'),
	('HSA_REQ_HSA_DT_GOLD_B4', 'PropertyMinimum', 1);
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES
	('HSA_RS_HSA_DT_GOLD_B4', 'HSA_REQ_HSA_DT_GOLD_B4');

INSERT INTO Modifiers (ModifierId, ModifierType, SubjectRequirementSetId) VALUES
	('HSA_MOD_HSA_DT_GOLD_B0', 'MODIFIER_PLAYER_DISTRICTS_ADJUST_YIELD_CHANGE', 'HSA_RS_HSA_DT_GOLD_B0'),
	('HSA_MOD_HSA_DT_GOLD_B1', 'MODIFIER_PLAYER_DISTRICTS_ADJUST_YIELD_CHANGE', 'HSA_RS_HSA_DT_GOLD_B1'),
	('HSA_MOD_HSA_DT_GOLD_B2', 'MODIFIER_PLAYER_DISTRICTS_ADJUST_YIELD_CHANGE', 'HSA_RS_HSA_DT_GOLD_B2'),
	('HSA_MOD_HSA_DT_GOLD_B3', 'MODIFIER_PLAYER_DISTRICTS_ADJUST_YIELD_CHANGE', 'HSA_RS_HSA_DT_GOLD_B3'),
	('HSA_MOD_HSA_DT_GOLD_B4', 'MODIFIER_PLAYER_DISTRICTS_ADJUST_YIELD_CHANGE', 'HSA_RS_HSA_DT_GOLD_B4');
INSERT INTO ModifierArguments (ModifierId, Name, Value) VALUES
	('HSA_MOD_HSA_DT_GOLD_B0', 'YieldType', 'YIELD_GOLD'),
	('HSA_MOD_HSA_DT_GOLD_B0', 'Amount', 1),
	('HSA_MOD_HSA_DT_GOLD_B1', 'YieldType', 'YIELD_GOLD'),
	('HSA_MOD_HSA_DT_GOLD_B1', 'Amount', 2),
	('HSA_MOD_HSA_DT_GOLD_B2', 'YieldType', 'YIELD_GOLD'),
	('HSA_MOD_HSA_DT_GOLD_B2', 'Amount', 4),
	('HSA_MOD_HSA_DT_GOLD_B3', 'YieldType', 'YIELD_GOLD'),
	('HSA_MOD_HSA_DT_GOLD_B3', 'Amount', 8),
	('HSA_MOD_HSA_DT_GOLD_B4', 'YieldType', 'YIELD_GOLD'),
	('HSA_MOD_HSA_DT_GOLD_B4', 'Amount', 16);
INSERT INTO TraitModifiers (TraitType, ModifierId) VALUES
	('TRAIT_LEADER_HONGSHAN_SI', 'HSA_MOD_HSA_DT_GOLD_B0'),
	('TRAIT_LEADER_HONGSHAN_SI', 'HSA_MOD_HSA_DT_GOLD_B1'),
	('TRAIT_LEADER_HONGSHAN_SI', 'HSA_MOD_HSA_DT_GOLD_B2'),
	('TRAIT_LEADER_HONGSHAN_SI', 'HSA_MOD_HSA_DT_GOLD_B3'),
	('TRAIT_LEADER_HONGSHAN_SI', 'HSA_MOD_HSA_DT_GOLD_B4');

-- YIELD_SCIENCE
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES
	('HSA_RS_HSA_DT_SCI_B0', 'REQUIREMENTSET_TEST_ALL');
INSERT INTO Requirements (RequirementId, RequirementType) VALUES
	('HSA_REQ_HSA_DT_SCI_B0', 'REQUIREMENT_PLOT_PROPERTY_MATCHES');
INSERT INTO RequirementArguments (RequirementId, Name, Value) VALUES
	('HSA_REQ_HSA_DT_SCI_B0', 'PropertyName', 'HSA_DT_SCI_B0'),
	('HSA_REQ_HSA_DT_SCI_B0', 'PropertyMinimum', 1);
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES
	('HSA_RS_HSA_DT_SCI_B0', 'HSA_REQ_HSA_DT_SCI_B0');
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES
	('HSA_RS_HSA_DT_SCI_B1', 'REQUIREMENTSET_TEST_ALL');
INSERT INTO Requirements (RequirementId, RequirementType) VALUES
	('HSA_REQ_HSA_DT_SCI_B1', 'REQUIREMENT_PLOT_PROPERTY_MATCHES');
INSERT INTO RequirementArguments (RequirementId, Name, Value) VALUES
	('HSA_REQ_HSA_DT_SCI_B1', 'PropertyName', 'HSA_DT_SCI_B1'),
	('HSA_REQ_HSA_DT_SCI_B1', 'PropertyMinimum', 1);
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES
	('HSA_RS_HSA_DT_SCI_B1', 'HSA_REQ_HSA_DT_SCI_B1');
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES
	('HSA_RS_HSA_DT_SCI_B2', 'REQUIREMENTSET_TEST_ALL');
INSERT INTO Requirements (RequirementId, RequirementType) VALUES
	('HSA_REQ_HSA_DT_SCI_B2', 'REQUIREMENT_PLOT_PROPERTY_MATCHES');
INSERT INTO RequirementArguments (RequirementId, Name, Value) VALUES
	('HSA_REQ_HSA_DT_SCI_B2', 'PropertyName', 'HSA_DT_SCI_B2'),
	('HSA_REQ_HSA_DT_SCI_B2', 'PropertyMinimum', 1);
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES
	('HSA_RS_HSA_DT_SCI_B2', 'HSA_REQ_HSA_DT_SCI_B2');
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES
	('HSA_RS_HSA_DT_SCI_B3', 'REQUIREMENTSET_TEST_ALL');
INSERT INTO Requirements (RequirementId, RequirementType) VALUES
	('HSA_REQ_HSA_DT_SCI_B3', 'REQUIREMENT_PLOT_PROPERTY_MATCHES');
INSERT INTO RequirementArguments (RequirementId, Name, Value) VALUES
	('HSA_REQ_HSA_DT_SCI_B3', 'PropertyName', 'HSA_DT_SCI_B3'),
	('HSA_REQ_HSA_DT_SCI_B3', 'PropertyMinimum', 1);
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES
	('HSA_RS_HSA_DT_SCI_B3', 'HSA_REQ_HSA_DT_SCI_B3');
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES
	('HSA_RS_HSA_DT_SCI_B4', 'REQUIREMENTSET_TEST_ALL');
INSERT INTO Requirements (RequirementId, RequirementType) VALUES
	('HSA_REQ_HSA_DT_SCI_B4', 'REQUIREMENT_PLOT_PROPERTY_MATCHES');
INSERT INTO RequirementArguments (RequirementId, Name, Value) VALUES
	('HSA_REQ_HSA_DT_SCI_B4', 'PropertyName', 'HSA_DT_SCI_B4'),
	('HSA_REQ_HSA_DT_SCI_B4', 'PropertyMinimum', 1);
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES
	('HSA_RS_HSA_DT_SCI_B4', 'HSA_REQ_HSA_DT_SCI_B4');

INSERT INTO Modifiers (ModifierId, ModifierType, SubjectRequirementSetId) VALUES
	('HSA_MOD_HSA_DT_SCI_B0', 'MODIFIER_PLAYER_DISTRICTS_ADJUST_YIELD_CHANGE', 'HSA_RS_HSA_DT_SCI_B0'),
	('HSA_MOD_HSA_DT_SCI_B1', 'MODIFIER_PLAYER_DISTRICTS_ADJUST_YIELD_CHANGE', 'HSA_RS_HSA_DT_SCI_B1'),
	('HSA_MOD_HSA_DT_SCI_B2', 'MODIFIER_PLAYER_DISTRICTS_ADJUST_YIELD_CHANGE', 'HSA_RS_HSA_DT_SCI_B2'),
	('HSA_MOD_HSA_DT_SCI_B3', 'MODIFIER_PLAYER_DISTRICTS_ADJUST_YIELD_CHANGE', 'HSA_RS_HSA_DT_SCI_B3'),
	('HSA_MOD_HSA_DT_SCI_B4', 'MODIFIER_PLAYER_DISTRICTS_ADJUST_YIELD_CHANGE', 'HSA_RS_HSA_DT_SCI_B4');
INSERT INTO ModifierArguments (ModifierId, Name, Value) VALUES
	('HSA_MOD_HSA_DT_SCI_B0', 'YieldType', 'YIELD_SCIENCE'),
	('HSA_MOD_HSA_DT_SCI_B0', 'Amount', 1),
	('HSA_MOD_HSA_DT_SCI_B1', 'YieldType', 'YIELD_SCIENCE'),
	('HSA_MOD_HSA_DT_SCI_B1', 'Amount', 2),
	('HSA_MOD_HSA_DT_SCI_B2', 'YieldType', 'YIELD_SCIENCE'),
	('HSA_MOD_HSA_DT_SCI_B2', 'Amount', 4),
	('HSA_MOD_HSA_DT_SCI_B3', 'YieldType', 'YIELD_SCIENCE'),
	('HSA_MOD_HSA_DT_SCI_B3', 'Amount', 8),
	('HSA_MOD_HSA_DT_SCI_B4', 'YieldType', 'YIELD_SCIENCE'),
	('HSA_MOD_HSA_DT_SCI_B4', 'Amount', 16);
INSERT INTO TraitModifiers (TraitType, ModifierId) VALUES
	('TRAIT_LEADER_HONGSHAN_SI', 'HSA_MOD_HSA_DT_SCI_B0'),
	('TRAIT_LEADER_HONGSHAN_SI', 'HSA_MOD_HSA_DT_SCI_B1'),
	('TRAIT_LEADER_HONGSHAN_SI', 'HSA_MOD_HSA_DT_SCI_B2'),
	('TRAIT_LEADER_HONGSHAN_SI', 'HSA_MOD_HSA_DT_SCI_B3'),
	('TRAIT_LEADER_HONGSHAN_SI', 'HSA_MOD_HSA_DT_SCI_B4');

-- YIELD_CULTURE
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES
	('HSA_RS_HSA_DT_CULT_B0', 'REQUIREMENTSET_TEST_ALL');
INSERT INTO Requirements (RequirementId, RequirementType) VALUES
	('HSA_REQ_HSA_DT_CULT_B0', 'REQUIREMENT_PLOT_PROPERTY_MATCHES');
INSERT INTO RequirementArguments (RequirementId, Name, Value) VALUES
	('HSA_REQ_HSA_DT_CULT_B0', 'PropertyName', 'HSA_DT_CULT_B0'),
	('HSA_REQ_HSA_DT_CULT_B0', 'PropertyMinimum', 1);
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES
	('HSA_RS_HSA_DT_CULT_B0', 'HSA_REQ_HSA_DT_CULT_B0');
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES
	('HSA_RS_HSA_DT_CULT_B1', 'REQUIREMENTSET_TEST_ALL');
INSERT INTO Requirements (RequirementId, RequirementType) VALUES
	('HSA_REQ_HSA_DT_CULT_B1', 'REQUIREMENT_PLOT_PROPERTY_MATCHES');
INSERT INTO RequirementArguments (RequirementId, Name, Value) VALUES
	('HSA_REQ_HSA_DT_CULT_B1', 'PropertyName', 'HSA_DT_CULT_B1'),
	('HSA_REQ_HSA_DT_CULT_B1', 'PropertyMinimum', 1);
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES
	('HSA_RS_HSA_DT_CULT_B1', 'HSA_REQ_HSA_DT_CULT_B1');
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES
	('HSA_RS_HSA_DT_CULT_B2', 'REQUIREMENTSET_TEST_ALL');
INSERT INTO Requirements (RequirementId, RequirementType) VALUES
	('HSA_REQ_HSA_DT_CULT_B2', 'REQUIREMENT_PLOT_PROPERTY_MATCHES');
INSERT INTO RequirementArguments (RequirementId, Name, Value) VALUES
	('HSA_REQ_HSA_DT_CULT_B2', 'PropertyName', 'HSA_DT_CULT_B2'),
	('HSA_REQ_HSA_DT_CULT_B2', 'PropertyMinimum', 1);
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES
	('HSA_RS_HSA_DT_CULT_B2', 'HSA_REQ_HSA_DT_CULT_B2');
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES
	('HSA_RS_HSA_DT_CULT_B3', 'REQUIREMENTSET_TEST_ALL');
INSERT INTO Requirements (RequirementId, RequirementType) VALUES
	('HSA_REQ_HSA_DT_CULT_B3', 'REQUIREMENT_PLOT_PROPERTY_MATCHES');
INSERT INTO RequirementArguments (RequirementId, Name, Value) VALUES
	('HSA_REQ_HSA_DT_CULT_B3', 'PropertyName', 'HSA_DT_CULT_B3'),
	('HSA_REQ_HSA_DT_CULT_B3', 'PropertyMinimum', 1);
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES
	('HSA_RS_HSA_DT_CULT_B3', 'HSA_REQ_HSA_DT_CULT_B3');
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES
	('HSA_RS_HSA_DT_CULT_B4', 'REQUIREMENTSET_TEST_ALL');
INSERT INTO Requirements (RequirementId, RequirementType) VALUES
	('HSA_REQ_HSA_DT_CULT_B4', 'REQUIREMENT_PLOT_PROPERTY_MATCHES');
INSERT INTO RequirementArguments (RequirementId, Name, Value) VALUES
	('HSA_REQ_HSA_DT_CULT_B4', 'PropertyName', 'HSA_DT_CULT_B4'),
	('HSA_REQ_HSA_DT_CULT_B4', 'PropertyMinimum', 1);
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES
	('HSA_RS_HSA_DT_CULT_B4', 'HSA_REQ_HSA_DT_CULT_B4');

INSERT INTO Modifiers (ModifierId, ModifierType, SubjectRequirementSetId) VALUES
	('HSA_MOD_HSA_DT_CULT_B0', 'MODIFIER_PLAYER_DISTRICTS_ADJUST_YIELD_CHANGE', 'HSA_RS_HSA_DT_CULT_B0'),
	('HSA_MOD_HSA_DT_CULT_B1', 'MODIFIER_PLAYER_DISTRICTS_ADJUST_YIELD_CHANGE', 'HSA_RS_HSA_DT_CULT_B1'),
	('HSA_MOD_HSA_DT_CULT_B2', 'MODIFIER_PLAYER_DISTRICTS_ADJUST_YIELD_CHANGE', 'HSA_RS_HSA_DT_CULT_B2'),
	('HSA_MOD_HSA_DT_CULT_B3', 'MODIFIER_PLAYER_DISTRICTS_ADJUST_YIELD_CHANGE', 'HSA_RS_HSA_DT_CULT_B3'),
	('HSA_MOD_HSA_DT_CULT_B4', 'MODIFIER_PLAYER_DISTRICTS_ADJUST_YIELD_CHANGE', 'HSA_RS_HSA_DT_CULT_B4');
INSERT INTO ModifierArguments (ModifierId, Name, Value) VALUES
	('HSA_MOD_HSA_DT_CULT_B0', 'YieldType', 'YIELD_CULTURE'),
	('HSA_MOD_HSA_DT_CULT_B0', 'Amount', 1),
	('HSA_MOD_HSA_DT_CULT_B1', 'YieldType', 'YIELD_CULTURE'),
	('HSA_MOD_HSA_DT_CULT_B1', 'Amount', 2),
	('HSA_MOD_HSA_DT_CULT_B2', 'YieldType', 'YIELD_CULTURE'),
	('HSA_MOD_HSA_DT_CULT_B2', 'Amount', 4),
	('HSA_MOD_HSA_DT_CULT_B3', 'YieldType', 'YIELD_CULTURE'),
	('HSA_MOD_HSA_DT_CULT_B3', 'Amount', 8),
	('HSA_MOD_HSA_DT_CULT_B4', 'YieldType', 'YIELD_CULTURE'),
	('HSA_MOD_HSA_DT_CULT_B4', 'Amount', 16);
INSERT INTO TraitModifiers (TraitType, ModifierId) VALUES
	('TRAIT_LEADER_HONGSHAN_SI', 'HSA_MOD_HSA_DT_CULT_B0'),
	('TRAIT_LEADER_HONGSHAN_SI', 'HSA_MOD_HSA_DT_CULT_B1'),
	('TRAIT_LEADER_HONGSHAN_SI', 'HSA_MOD_HSA_DT_CULT_B2'),
	('TRAIT_LEADER_HONGSHAN_SI', 'HSA_MOD_HSA_DT_CULT_B3'),
	('TRAIT_LEADER_HONGSHAN_SI', 'HSA_MOD_HSA_DT_CULT_B4');

-- YIELD_FAITH
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES
	('HSA_RS_HSA_DT_FAITH_B0', 'REQUIREMENTSET_TEST_ALL');
INSERT INTO Requirements (RequirementId, RequirementType) VALUES
	('HSA_REQ_HSA_DT_FAITH_B0', 'REQUIREMENT_PLOT_PROPERTY_MATCHES');
INSERT INTO RequirementArguments (RequirementId, Name, Value) VALUES
	('HSA_REQ_HSA_DT_FAITH_B0', 'PropertyName', 'HSA_DT_FAITH_B0'),
	('HSA_REQ_HSA_DT_FAITH_B0', 'PropertyMinimum', 1);
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES
	('HSA_RS_HSA_DT_FAITH_B0', 'HSA_REQ_HSA_DT_FAITH_B0');
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES
	('HSA_RS_HSA_DT_FAITH_B1', 'REQUIREMENTSET_TEST_ALL');
INSERT INTO Requirements (RequirementId, RequirementType) VALUES
	('HSA_REQ_HSA_DT_FAITH_B1', 'REQUIREMENT_PLOT_PROPERTY_MATCHES');
INSERT INTO RequirementArguments (RequirementId, Name, Value) VALUES
	('HSA_REQ_HSA_DT_FAITH_B1', 'PropertyName', 'HSA_DT_FAITH_B1'),
	('HSA_REQ_HSA_DT_FAITH_B1', 'PropertyMinimum', 1);
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES
	('HSA_RS_HSA_DT_FAITH_B1', 'HSA_REQ_HSA_DT_FAITH_B1');
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES
	('HSA_RS_HSA_DT_FAITH_B2', 'REQUIREMENTSET_TEST_ALL');
INSERT INTO Requirements (RequirementId, RequirementType) VALUES
	('HSA_REQ_HSA_DT_FAITH_B2', 'REQUIREMENT_PLOT_PROPERTY_MATCHES');
INSERT INTO RequirementArguments (RequirementId, Name, Value) VALUES
	('HSA_REQ_HSA_DT_FAITH_B2', 'PropertyName', 'HSA_DT_FAITH_B2'),
	('HSA_REQ_HSA_DT_FAITH_B2', 'PropertyMinimum', 1);
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES
	('HSA_RS_HSA_DT_FAITH_B2', 'HSA_REQ_HSA_DT_FAITH_B2');
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES
	('HSA_RS_HSA_DT_FAITH_B3', 'REQUIREMENTSET_TEST_ALL');
INSERT INTO Requirements (RequirementId, RequirementType) VALUES
	('HSA_REQ_HSA_DT_FAITH_B3', 'REQUIREMENT_PLOT_PROPERTY_MATCHES');
INSERT INTO RequirementArguments (RequirementId, Name, Value) VALUES
	('HSA_REQ_HSA_DT_FAITH_B3', 'PropertyName', 'HSA_DT_FAITH_B3'),
	('HSA_REQ_HSA_DT_FAITH_B3', 'PropertyMinimum', 1);
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES
	('HSA_RS_HSA_DT_FAITH_B3', 'HSA_REQ_HSA_DT_FAITH_B3');
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES
	('HSA_RS_HSA_DT_FAITH_B4', 'REQUIREMENTSET_TEST_ALL');
INSERT INTO Requirements (RequirementId, RequirementType) VALUES
	('HSA_REQ_HSA_DT_FAITH_B4', 'REQUIREMENT_PLOT_PROPERTY_MATCHES');
INSERT INTO RequirementArguments (RequirementId, Name, Value) VALUES
	('HSA_REQ_HSA_DT_FAITH_B4', 'PropertyName', 'HSA_DT_FAITH_B4'),
	('HSA_REQ_HSA_DT_FAITH_B4', 'PropertyMinimum', 1);
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES
	('HSA_RS_HSA_DT_FAITH_B4', 'HSA_REQ_HSA_DT_FAITH_B4');

INSERT INTO Modifiers (ModifierId, ModifierType, SubjectRequirementSetId) VALUES
	('HSA_MOD_HSA_DT_FAITH_B0', 'MODIFIER_PLAYER_DISTRICTS_ADJUST_YIELD_CHANGE', 'HSA_RS_HSA_DT_FAITH_B0'),
	('HSA_MOD_HSA_DT_FAITH_B1', 'MODIFIER_PLAYER_DISTRICTS_ADJUST_YIELD_CHANGE', 'HSA_RS_HSA_DT_FAITH_B1'),
	('HSA_MOD_HSA_DT_FAITH_B2', 'MODIFIER_PLAYER_DISTRICTS_ADJUST_YIELD_CHANGE', 'HSA_RS_HSA_DT_FAITH_B2'),
	('HSA_MOD_HSA_DT_FAITH_B3', 'MODIFIER_PLAYER_DISTRICTS_ADJUST_YIELD_CHANGE', 'HSA_RS_HSA_DT_FAITH_B3'),
	('HSA_MOD_HSA_DT_FAITH_B4', 'MODIFIER_PLAYER_DISTRICTS_ADJUST_YIELD_CHANGE', 'HSA_RS_HSA_DT_FAITH_B4');
INSERT INTO ModifierArguments (ModifierId, Name, Value) VALUES
	('HSA_MOD_HSA_DT_FAITH_B0', 'YieldType', 'YIELD_FAITH'),
	('HSA_MOD_HSA_DT_FAITH_B0', 'Amount', 1),
	('HSA_MOD_HSA_DT_FAITH_B1', 'YieldType', 'YIELD_FAITH'),
	('HSA_MOD_HSA_DT_FAITH_B1', 'Amount', 2),
	('HSA_MOD_HSA_DT_FAITH_B2', 'YieldType', 'YIELD_FAITH'),
	('HSA_MOD_HSA_DT_FAITH_B2', 'Amount', 4),
	('HSA_MOD_HSA_DT_FAITH_B3', 'YieldType', 'YIELD_FAITH'),
	('HSA_MOD_HSA_DT_FAITH_B3', 'Amount', 8),
	('HSA_MOD_HSA_DT_FAITH_B4', 'YieldType', 'YIELD_FAITH'),
	('HSA_MOD_HSA_DT_FAITH_B4', 'Amount', 16);
INSERT INTO TraitModifiers (TraitType, ModifierId) VALUES
	('TRAIT_LEADER_HONGSHAN_SI', 'HSA_MOD_HSA_DT_FAITH_B0'),
	('TRAIT_LEADER_HONGSHAN_SI', 'HSA_MOD_HSA_DT_FAITH_B1'),
	('TRAIT_LEADER_HONGSHAN_SI', 'HSA_MOD_HSA_DT_FAITH_B2'),
	('TRAIT_LEADER_HONGSHAN_SI', 'HSA_MOD_HSA_DT_FAITH_B3'),
	('TRAIT_LEADER_HONGSHAN_SI', 'HSA_MOD_HSA_DT_FAITH_B4');
