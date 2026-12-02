-- Legacy modifiers resolve to zero. Wonder discounts are credited in gameplay.
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES
	('HSA_RS_FIRST_WONDER_PENDING', 'REQUIREMENTSET_TEST_ALL');
INSERT INTO Requirements (RequirementId, RequirementType) VALUES
	('HSA_REQ_FIRST_WONDER_PENDING', 'REQUIREMENT_PLOT_PROPERTY_MATCHES');
INSERT INTO RequirementArguments (RequirementId, Name, Value) VALUES
	('HSA_REQ_FIRST_WONDER_PENDING', 'PropertyName', 'HSA_FIRST_WONDER_PENDING'),
	('HSA_REQ_FIRST_WONDER_PENDING', 'PropertyMinimum', 1);
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES
	('HSA_RS_FIRST_WONDER_PENDING', 'HSA_REQ_FIRST_WONDER_PENDING');
INSERT INTO Modifiers (ModifierId, ModifierType, SubjectRequirementSetId) VALUES
	('HSA_SI_FIRST_WONDER_PRODUCTION', 'MODIFIER_PLAYER_CITIES_ADJUST_WONDER_PRODUCTION', 'HSA_RS_FIRST_WONDER_PENDING');
INSERT INTO ModifierArguments (ModifierId, Name, Value) VALUES
	('HSA_SI_FIRST_WONDER_PRODUCTION', 'Amount', 0);
INSERT INTO TraitModifiers (TraitType, ModifierId) VALUES
	('TRAIT_LEADER_HONGSHAN_SI', 'HSA_SI_FIRST_WONDER_PRODUCTION');

-- Saved instances of the retired production-speed modifier resolve to zero.
INSERT INTO Modifiers (ModifierId,ModifierType) VALUES
    ('HSA_SI_WONDER_PRODUCTION','MODIFIER_PLAYER_CITIES_ADJUST_WONDER_PRODUCTION');
INSERT INTO ModifierArguments (ModifierId,Name,Value) VALUES ('HSA_SI_WONDER_PRODUCTION','Amount',0);
