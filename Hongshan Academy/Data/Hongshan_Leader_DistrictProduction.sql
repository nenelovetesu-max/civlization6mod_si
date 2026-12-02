-- 山河为墨: -80% Production toward specialty districts. 缘缘庄 is not a specialty district,
-- so it keeps the normal (Neighborhood) cost, same as every non-specialty district.
INSERT INTO Types (Type, Kind) VALUES
	('MODIFIER_HSA_PLAYER_CITIES_ADJUST_DISTRICT_PRODUCTION', 'KIND_MODIFIER');
INSERT INTO DynamicModifiers (ModifierType, CollectionType, EffectType) VALUES
	('MODIFIER_HSA_PLAYER_CITIES_ADJUST_DISTRICT_PRODUCTION', 'COLLECTION_PLAYER_CITIES', 'EFFECT_ADJUST_DISTRICT_PRODUCTION');

INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES
	('HSA_RS_SI_DISTRICT_PRODUCTION_OWNER', 'REQUIREMENTSET_TEST_ALL');
INSERT INTO Requirements (RequirementId, RequirementType) VALUES
	('HSA_REQ_SI_DISTRICT_PRODUCTION_OWNER', 'REQUIREMENT_PLAYER_LEADER_TYPE_MATCHES');
INSERT INTO RequirementArguments (RequirementId, Name, Value) VALUES
	('HSA_REQ_SI_DISTRICT_PRODUCTION_OWNER', 'LeaderType', 'LEADER_HONGSHAN_SI');
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES
	('HSA_RS_SI_DISTRICT_PRODUCTION_OWNER', 'HSA_REQ_SI_DISTRICT_PRODUCTION_OWNER');

-- RequiresPopulation is the game's specialty flag. DistrictType scopes the effect
-- to the item under construction, even in cities that have no completed districts.
INSERT INTO Modifiers (ModifierId, ModifierType, OwnerRequirementSetId)
	SELECT 'HSA_SI_DISTRICT_PRODUCTION_' || DistrictType,
	       'MODIFIER_HSA_PLAYER_CITIES_ADJUST_DISTRICT_PRODUCTION',
	       'HSA_RS_SI_DISTRICT_PRODUCTION_OWNER'
	FROM Districts
	WHERE RequiresPopulation = 1 AND DistrictType <> 'DISTRICT_HONGSHAN_YUANYUAN';
INSERT INTO ModifierArguments (ModifierId, Name, Value)
	SELECT m.ModifierId, 'DistrictType', d.DistrictType
	FROM Districts AS d
	JOIN Modifiers AS m ON m.ModifierId = 'HSA_SI_DISTRICT_PRODUCTION_' || d.DistrictType
	UNION ALL
	SELECT ModifierId, 'Amount', -80 FROM Modifiers
	WHERE OwnerRequirementSetId = 'HSA_RS_SI_DISTRICT_PRODUCTION_OWNER';
INSERT INTO TraitModifiers (TraitType, ModifierId)
	SELECT 'TRAIT_LEADER_HONGSHAN_SI', ModifierId FROM Modifiers
	WHERE OwnerRequirementSetId = 'HSA_RS_SI_DISTRICT_PRODUCTION_OWNER';
