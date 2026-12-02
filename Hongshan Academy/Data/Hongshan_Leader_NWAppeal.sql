-- 宏山科学院 · 祀 (Hongshan Academy - Si) v0.4.5
-- 山河为墨: a natural wonder gives +1 appeal to every tile of the city it is in (+1 per
-- natural wonder). The Lua script counts the natural wonders of each city and writes the
-- number as 2 bit properties HSA_NWAPPEAL_B0 .. _B1 on the city-centre plot.

INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES
	('HSA_RS_HSA_NWAPPEAL_B0', 'REQUIREMENTSET_TEST_ALL');
INSERT INTO Requirements (RequirementId, RequirementType) VALUES
	('HSA_REQ_HSA_NWAPPEAL_B0', 'REQUIREMENT_PLOT_PROPERTY_MATCHES');
INSERT INTO RequirementArguments (RequirementId, Name, Value) VALUES
	('HSA_REQ_HSA_NWAPPEAL_B0', 'PropertyName', 'HSA_NWAPPEAL_B0'),
	('HSA_REQ_HSA_NWAPPEAL_B0', 'PropertyMinimum', 1);
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES
	('HSA_RS_HSA_NWAPPEAL_B0', 'HSA_REQ_HSA_NWAPPEAL_B0');
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES
	('HSA_RS_HSA_NWAPPEAL_B1', 'REQUIREMENTSET_TEST_ALL');
INSERT INTO Requirements (RequirementId, RequirementType) VALUES
	('HSA_REQ_HSA_NWAPPEAL_B1', 'REQUIREMENT_PLOT_PROPERTY_MATCHES');
INSERT INTO RequirementArguments (RequirementId, Name, Value) VALUES
	('HSA_REQ_HSA_NWAPPEAL_B1', 'PropertyName', 'HSA_NWAPPEAL_B1'),
	('HSA_REQ_HSA_NWAPPEAL_B1', 'PropertyMinimum', 1);
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES
	('HSA_RS_HSA_NWAPPEAL_B1', 'HSA_REQ_HSA_NWAPPEAL_B1');

INSERT INTO Modifiers (ModifierId, ModifierType, SubjectRequirementSetId) VALUES
	('HSA_MOD_HSA_NWAPPEAL_B0', 'MODIFIER_PLAYER_CITIES_ADJUST_CITY_APPEAL', 'HSA_RS_HSA_NWAPPEAL_B0'),
	('HSA_MOD_HSA_NWAPPEAL_B1', 'MODIFIER_PLAYER_CITIES_ADJUST_CITY_APPEAL', 'HSA_RS_HSA_NWAPPEAL_B1');
INSERT INTO ModifierArguments (ModifierId, Name, Value) VALUES
	('HSA_MOD_HSA_NWAPPEAL_B0', 'Amount', 1),
	('HSA_MOD_HSA_NWAPPEAL_B1', 'Amount', 2);
INSERT INTO TraitModifiers (TraitType, ModifierId) VALUES
	('TRAIT_LEADER_HONGSHAN_SI', 'HSA_MOD_HSA_NWAPPEAL_B0'),
	('TRAIT_LEADER_HONGSHAN_SI', 'HSA_MOD_HSA_NWAPPEAL_B1');
