-- 宏山科学院 · 祀 (Hongshan Academy - Si) v0.4.5
-- 山河为墨: wonders count twice - their own Housing and Amenities once more

INSERT INTO Modifiers (ModifierId, ModifierType, SubjectRequirementSetId)
	SELECT 'HSA_W2H_' || BuildingType, 'MODIFIER_PLAYER_CITIES_ADJUST_POLICY_HOUSING', 'HSA_RS_CITY_HAS_' || BuildingType FROM Buildings WHERE IsWonder = 1 AND Housing > 0;
INSERT INTO ModifierArguments (ModifierId, Name, Value)
	SELECT 'HSA_W2H_' || BuildingType, 'Amount', Housing FROM Buildings WHERE IsWonder = 1 AND Housing > 0;
INSERT INTO TraitModifiers (TraitType, ModifierId)
	SELECT 'TRAIT_LEADER_HONGSHAN_SI', 'HSA_W2H_' || BuildingType FROM Buildings WHERE IsWonder = 1 AND Housing > 0;

INSERT INTO Modifiers (ModifierId, ModifierType, SubjectRequirementSetId)
	SELECT 'HSA_W2A_' || BuildingType, 'MODIFIER_PLAYER_CITIES_ADJUST_POLICY_AMENITY', 'HSA_RS_CITY_HAS_' || BuildingType FROM Buildings WHERE IsWonder = 1 AND Entertainment > 0;
INSERT INTO ModifierArguments (ModifierId, Name, Value)
	SELECT 'HSA_W2A_' || BuildingType, 'Amount', Entertainment FROM Buildings WHERE IsWonder = 1 AND Entertainment > 0;
INSERT INTO TraitModifiers (TraitType, ModifierId)
	SELECT 'TRAIT_LEADER_HONGSHAN_SI', 'HSA_W2A_' || BuildingType FROM Buildings WHERE IsWonder = 1 AND Entertainment > 0;
