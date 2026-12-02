-- 宏山科学院 · 祀 (Hongshan Academy - Si) v0.4.5
-- 山河为墨: wonders count twice - their Great Person points once more

INSERT INTO Modifiers (ModifierId, ModifierType, SubjectRequirementSetId)
	SELECT 'HSA_W2GP_' || g.BuildingType || '_' || g.GreatPersonClassType, 'MODIFIER_PLAYER_CITIES_ADJUST_GREAT_PERSON_POINT_BASE', 'HSA_RS_CITY_HAS_' || g.BuildingType
	FROM Building_GreatPersonPoints g JOIN Buildings b ON b.BuildingType = g.BuildingType WHERE b.IsWonder = 1 AND g.PointsPerTurn > 0;
INSERT INTO ModifierArguments (ModifierId, Name, Value)
	SELECT 'HSA_W2GP_' || g.BuildingType || '_' || g.GreatPersonClassType, 'GreatPersonClassType', g.GreatPersonClassType
	FROM Building_GreatPersonPoints g JOIN Buildings b ON b.BuildingType = g.BuildingType WHERE b.IsWonder = 1 AND g.PointsPerTurn > 0;
INSERT INTO ModifierArguments (ModifierId, Name, Value)
	SELECT 'HSA_W2GP_' || g.BuildingType || '_' || g.GreatPersonClassType, 'Amount', g.PointsPerTurn
	FROM Building_GreatPersonPoints g JOIN Buildings b ON b.BuildingType = g.BuildingType WHERE b.IsWonder = 1 AND g.PointsPerTurn > 0;
INSERT INTO TraitModifiers (TraitType, ModifierId)
	SELECT 'TRAIT_LEADER_HONGSHAN_SI', 'HSA_W2GP_' || g.BuildingType || '_' || g.GreatPersonClassType
	FROM Building_GreatPersonPoints g JOIN Buildings b ON b.BuildingType = g.BuildingType WHERE b.IsWonder = 1 AND g.PointsPerTurn > 0;

-- Per-city recurring Great Person points from Sign Off. The gameplay script
-- totals each class across the city's signed wonders and writes the bits.
CREATE TEMPORARY TABLE HSA_SignoffGPBits AS
-- 24 twentieth-point bits. Use fresh plot properties so saved half-point bits
-- cannot activate these modifiers before Lua rebuilds them on load.
WITH RECURSIVE AllBits(Bit, Amount) AS (
    VALUES (0, 0.05)
    UNION ALL SELECT Bit + 1, Amount * 2 FROM AllBits WHERE Bit < 23
)
SELECT 'HSA_SIGNOFF_GP_' || g.GreatPersonClassType || '_B' || b.Bit AS Id,
       'HSA_SIGNOFF_GP_20_' || g.GreatPersonClassType || '_B' || b.Bit AS PropertyName,
       g.GreatPersonClassType AS Class, b.Amount
FROM GreatPersonClasses g CROSS JOIN AllBits b
WHERE g.GreatPersonClassType IN ('GREAT_PERSON_CLASS_ADMIRAL', 'GREAT_PERSON_CLASS_ARTIST', 'GREAT_PERSON_CLASS_ENGINEER', 'GREAT_PERSON_CLASS_GENERAL', 'GREAT_PERSON_CLASS_MERCHANT', 'GREAT_PERSON_CLASS_MUSICIAN', 'GREAT_PERSON_CLASS_SCIENTIST', 'GREAT_PERSON_CLASS_WRITER');
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType)
    SELECT 'HSA_RS_' || Id, 'REQUIREMENTSET_TEST_ALL' FROM HSA_SignoffGPBits;
INSERT INTO Requirements (RequirementId, RequirementType)
    SELECT 'HSA_REQ_' || Id, 'REQUIREMENT_PLOT_PROPERTY_MATCHES' FROM HSA_SignoffGPBits;
INSERT INTO RequirementArguments (RequirementId, Name, Value)
    SELECT 'HSA_REQ_' || Id, 'PropertyName', PropertyName FROM HSA_SignoffGPBits
    UNION ALL SELECT 'HSA_REQ_' || Id, 'PropertyMinimum', 1 FROM HSA_SignoffGPBits;
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId)
    SELECT 'HSA_RS_' || Id, 'HSA_REQ_' || Id FROM HSA_SignoffGPBits;
INSERT INTO Modifiers (ModifierId, ModifierType, SubjectRequirementSetId)
    SELECT Id, 'MODIFIER_PLAYER_CITIES_ADJUST_GREAT_PERSON_POINT_BASE', 'HSA_RS_' || Id FROM HSA_SignoffGPBits;
INSERT INTO ModifierArguments (ModifierId, Name, Value)
    SELECT Id, 'GreatPersonClassType', Class FROM HSA_SignoffGPBits
    UNION ALL SELECT Id, 'Amount', Amount FROM HSA_SignoffGPBits;
INSERT INTO TraitModifiers (TraitType, ModifierId)
    SELECT 'TRAIT_LEADER_HONGSHAN_SI', Id FROM HSA_SignoffGPBits;
DROP TABLE HSA_SignoffGPBits;
