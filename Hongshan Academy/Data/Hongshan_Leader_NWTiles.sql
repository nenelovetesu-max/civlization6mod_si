-- 宏山科学院 · 祀 (Hongshan Academy - Si) v0.4.5
-- 山河为墨: natural wonder tiles in our territory give their tile yields twice

INSERT INTO RequirementSets (RequirementSetId, RequirementSetType)
	SELECT 'HSA_RS_PLOT_IS_' || FeatureType, 'REQUIREMENTSET_TEST_ALL' FROM Features WHERE NaturalWonder = 1;
INSERT INTO Requirements (RequirementId, RequirementType)
	SELECT 'HSA_REQ_PLOT_IS_' || FeatureType, 'REQUIREMENT_PLOT_FEATURE_TYPE_MATCHES' FROM Features WHERE NaturalWonder = 1;
INSERT INTO RequirementArguments (RequirementId, Name, Value)
	SELECT 'HSA_REQ_PLOT_IS_' || FeatureType, 'FeatureType', FeatureType FROM Features WHERE NaturalWonder = 1;
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId)
	SELECT 'HSA_RS_PLOT_IS_' || FeatureType, 'HSA_REQ_PLOT_IS_' || FeatureType FROM Features WHERE NaturalWonder = 1;

INSERT INTO Modifiers (ModifierId, ModifierType, SubjectRequirementSetId)
	SELECT 'HSA_SI_NW_' || y.FeatureType || '_' || y.YieldType, 'MODIFIER_PLAYER_ADJUST_PLOT_YIELD', 'HSA_RS_PLOT_IS_' || y.FeatureType
	FROM Feature_YieldChanges y JOIN Features f ON f.FeatureType = y.FeatureType WHERE f.NaturalWonder = 1 AND y.YieldChange > 0;
INSERT INTO ModifierArguments (ModifierId, Name, Value)
	SELECT 'HSA_SI_NW_' || y.FeatureType || '_' || y.YieldType, 'YieldType', y.YieldType
	FROM Feature_YieldChanges y JOIN Features f ON f.FeatureType = y.FeatureType WHERE f.NaturalWonder = 1 AND y.YieldChange > 0;
INSERT INTO ModifierArguments (ModifierId, Name, Value)
	SELECT 'HSA_SI_NW_' || y.FeatureType || '_' || y.YieldType, 'Amount', y.YieldChange
	FROM Feature_YieldChanges y JOIN Features f ON f.FeatureType = y.FeatureType WHERE f.NaturalWonder = 1 AND y.YieldChange > 0;
INSERT INTO TraitModifiers (TraitType, ModifierId)
	SELECT 'TRAIT_LEADER_HONGSHAN_SI', 'HSA_SI_NW_' || y.FeatureType || '_' || y.YieldType
	FROM Feature_YieldChanges y JOIN Features f ON f.FeatureType = y.FeatureType WHERE f.NaturalWonder = 1 AND y.YieldChange > 0;
