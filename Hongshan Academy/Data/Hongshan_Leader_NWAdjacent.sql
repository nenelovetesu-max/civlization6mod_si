-- 宏山科学院 · 祀 (Hongshan Academy - Si) v0.4.5
-- 山河为墨: the bonus natural wonders give to adjacent tiles is doubled on our tiles

INSERT INTO RequirementSets (RequirementSetId, RequirementSetType)
	SELECT 'HSA_RS_PLOT_ADJ_' || FeatureType, 'REQUIREMENTSET_TEST_ALL' FROM Features WHERE NaturalWonder = 1;
INSERT INTO Requirements (RequirementId, RequirementType)
	SELECT 'HSA_REQ_PLOT_ADJ_' || FeatureType, 'REQUIREMENT_PLOT_ADJACENT_FEATURE_TYPE_MATCHES' FROM Features WHERE NaturalWonder = 1;
INSERT INTO RequirementArguments (RequirementId, Name, Value)
	SELECT 'HSA_REQ_PLOT_ADJ_' || FeatureType, 'FeatureType', FeatureType FROM Features WHERE NaturalWonder = 1;
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId)
	SELECT 'HSA_RS_PLOT_ADJ_' || FeatureType, 'HSA_REQ_PLOT_ADJ_' || FeatureType FROM Features WHERE NaturalWonder = 1;

INSERT INTO Modifiers (ModifierId, ModifierType, SubjectRequirementSetId)
	SELECT 'HSA_SI_NWADJ_' || y.FeatureType || '_' || y.YieldType, 'MODIFIER_PLAYER_ADJUST_PLOT_YIELD', 'HSA_RS_PLOT_ADJ_' || y.FeatureType
	FROM Feature_AdjacentYields y JOIN Features f ON f.FeatureType = y.FeatureType WHERE f.NaturalWonder = 1 AND y.YieldChange > 0;
INSERT INTO ModifierArguments (ModifierId, Name, Value)
	SELECT 'HSA_SI_NWADJ_' || y.FeatureType || '_' || y.YieldType, 'YieldType', y.YieldType
	FROM Feature_AdjacentYields y JOIN Features f ON f.FeatureType = y.FeatureType WHERE f.NaturalWonder = 1 AND y.YieldChange > 0;
INSERT INTO ModifierArguments (ModifierId, Name, Value)
	SELECT 'HSA_SI_NWADJ_' || y.FeatureType || '_' || y.YieldType, 'Amount', y.YieldChange
	FROM Feature_AdjacentYields y JOIN Features f ON f.FeatureType = y.FeatureType WHERE f.NaturalWonder = 1 AND y.YieldChange > 0;
INSERT INTO TraitModifiers (TraitType, ModifierId)
	SELECT 'TRAIT_LEADER_HONGSHAN_SI', 'HSA_SI_NWADJ_' || y.FeatureType || '_' || y.YieldType
	FROM Feature_AdjacentYields y JOIN Features f ON f.FeatureType = y.FeatureType WHERE f.NaturalWonder = 1 AND y.YieldChange > 0;

-- Torres del Paine already adds one copy of the base terrain yield in the engine.
-- Add two more copies for Si's plots to double the resulting terrain yield.
CREATE TEMP TABLE HSA_PaineTerrainYields (
    TerrainType TEXT NOT NULL,
    YieldType TEXT NOT NULL,
    YieldChange INTEGER NOT NULL,
    ModifierId TEXT PRIMARY KEY
);
INSERT INTO HSA_PaineTerrainYields (TerrainType, YieldType, YieldChange, ModifierId)
    SELECT y.TerrainType, y.YieldType, SUM(y.YieldChange),
           'HSA_PAINE_' || y.TerrainType || '_' || y.YieldType
    FROM Terrain_YieldChanges y
    JOIN Features f ON f.FeatureType = 'FEATURE_TORRES_DEL_PAINE'
    WHERE f.NaturalWonder = 1 AND f.DoubleAdjacentTerrainYield = 1
    GROUP BY y.TerrainType, y.YieldType
    HAVING SUM(y.YieldChange) <> 0;

INSERT INTO Requirements (RequirementId, RequirementType)
    SELECT DISTINCT 'HSA_PAINE_REQ_' || TerrainType, 'REQUIREMENT_PLOT_TERRAIN_TYPE_MATCHES'
    FROM HSA_PaineTerrainYields;
INSERT INTO RequirementArguments (RequirementId, Name, Value)
    SELECT DISTINCT 'HSA_PAINE_REQ_' || TerrainType, 'TerrainType', TerrainType
    FROM HSA_PaineTerrainYields;
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType)
    SELECT DISTINCT 'HSA_PAINE_RS_' || TerrainType, 'REQUIREMENTSET_TEST_ALL'
    FROM HSA_PaineTerrainYields;
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId)
    SELECT DISTINCT 'HSA_PAINE_RS_' || TerrainType, 'HSA_PAINE_REQ_' || TerrainType FROM HSA_PaineTerrainYields
    UNION ALL
    SELECT DISTINCT 'HSA_PAINE_RS_' || TerrainType, 'HSA_REQ_PLOT_ADJ_FEATURE_TORRES_DEL_PAINE'
    FROM HSA_PaineTerrainYields;

INSERT INTO Modifiers (ModifierId, ModifierType, SubjectRequirementSetId)
    SELECT ModifierId, 'MODIFIER_PLAYER_ADJUST_PLOT_YIELD', 'HSA_PAINE_RS_' || TerrainType
    FROM HSA_PaineTerrainYields;
INSERT INTO ModifierArguments (ModifierId, Name, Value)
    SELECT ModifierId, 'YieldType', YieldType FROM HSA_PaineTerrainYields
    UNION ALL
    SELECT ModifierId, 'Amount', 2 * YieldChange FROM HSA_PaineTerrainYields;
INSERT INTO TraitModifiers (TraitType, ModifierId)
    SELECT 'TRAIT_LEADER_HONGSHAN_SI', ModifierId FROM HSA_PaineTerrainYields;

DROP TABLE HSA_PaineTerrainYields;
