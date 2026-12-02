-- Yuanyuan Manor: each yield is 25% of base housing, rounded half up, minimum 1.
-- Appeal requirements stack. Each threshold adds the change from the preceding tier.
CREATE TEMP TABLE HSA_ManorYieldBands AS
WITH Manor AS (
    SELECT DistrictType, Housing FROM Districts WHERE DistrictType = 'DISTRICT_HONGSHAN_YUANYUAN'
), GameBands AS (
    SELECT MinimumValue, Manor.Housing + AppealChange AS Housing
    FROM Manor JOIN AppealHousingChanges USING (DistrictType)
), DefaultBands(MinimumValue, Housing) AS (
    VALUES (-3, 3), (-1, 4), (2, 5), (4, 6)
), HousingBands AS (
    SELECT MinimumValue, Housing FROM GameBands
    UNION ALL
    SELECT MinimumValue, Housing FROM DefaultBands WHERE NOT EXISTS (SELECT 1 FROM GameBands)
), RoundedBands AS (
    SELECT MinimumValue, MAX(1, CAST(Housing / 4.0 + 0.5 AS INTEGER)) AS Amount
    FROM HousingBands
), Baseline AS (
    SELECT CASE WHEN EXISTS (SELECT 1 FROM GameBands)
                THEN MAX(1, CAST(Housing / 4.0 + 0.5 AS INTEGER)) ELSE 1 END AS Amount
    FROM Manor
)
SELECT 'BASE' AS Band, NULL AS MinimumAppeal, Amount FROM Baseline
UNION ALL
SELECT CASE WHEN Current.MinimumValue < 0 THEN 'M' ELSE 'P' END || ABS(Current.MinimumValue),
       Current.MinimumValue,
       Current.Amount - COALESCE(
           (SELECT Previous.Amount FROM RoundedBands AS Previous
            WHERE Previous.MinimumValue < Current.MinimumValue
            ORDER BY Previous.MinimumValue DESC LIMIT 1),
           (SELECT Amount FROM Baseline)
       )
FROM RoundedBands AS Current;

INSERT INTO Requirements (RequirementId, RequirementType)
VALUES ('HSA_REQ_DISTRICT_IS_YYZ', 'REQUIREMENT_DISTRICT_TYPE_MATCHES');
INSERT INTO RequirementArguments (RequirementId, Name, Value)
VALUES ('HSA_REQ_DISTRICT_IS_YYZ', 'DistrictType', 'DISTRICT_HONGSHAN_YUANYUAN');

INSERT INTO RequirementSets (RequirementSetId, RequirementSetType)
SELECT 'HSA_RS_YYZ_APPEAL_' || Band, 'REQUIREMENTSET_TEST_ALL' FROM HSA_ManorYieldBands;
INSERT INTO Requirements (RequirementId, RequirementType)
SELECT 'HSA_REQ_APPEAL_' || Band, 'REQUIREMENT_PLOT_IS_APPEAL_BETWEEN'
FROM HSA_ManorYieldBands WHERE MinimumAppeal IS NOT NULL;
INSERT INTO RequirementArguments (RequirementId, Name, Value)
SELECT 'HSA_REQ_APPEAL_' || Band, 'MinimumAppeal', MinimumAppeal
FROM HSA_ManorYieldBands WHERE MinimumAppeal IS NOT NULL;
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId)
SELECT 'HSA_RS_YYZ_APPEAL_' || Band, 'HSA_REQ_DISTRICT_IS_YYZ' FROM HSA_ManorYieldBands
UNION ALL
SELECT 'HSA_RS_YYZ_APPEAL_' || Band, 'HSA_REQ_APPEAL_' || Band
FROM HSA_ManorYieldBands WHERE MinimumAppeal IS NOT NULL;

CREATE TEMP TABLE HSA_ManorYieldModifiers AS
WITH Yields(Name, YieldType, ModifierType) AS (
    VALUES ('FOOD', 'YIELD_FOOD', 'MODIFIER_PLAYER_DISTRICTS_ADJUST_YIELD_CHANGE'),
           ('GOLD', 'YIELD_GOLD', 'MODIFIER_PLAYER_DISTRICTS_ADJUST_YIELD_CHANGE'),
           ('TOURISM', NULL, 'MODIFIER_PLAYER_DISTRICTS_ADJUST_TOURISM_CHANGE')
)
SELECT 'HSA_YYZ_' || Name || '_' || Band AS ModifierId, ModifierType,
       'HSA_RS_YYZ_APPEAL_' || Band AS RequirementSetId, YieldType, Amount
FROM Yields CROSS JOIN HSA_ManorYieldBands;

INSERT INTO Modifiers (ModifierId, ModifierType, SubjectRequirementSetId)
SELECT ModifierId, ModifierType, RequirementSetId FROM HSA_ManorYieldModifiers;
INSERT INTO ModifierArguments (ModifierId, Name, Value)
SELECT ModifierId, 'Amount', Amount FROM HSA_ManorYieldModifiers
UNION ALL
SELECT ModifierId, 'YieldType', YieldType FROM HSA_ManorYieldModifiers WHERE YieldType IS NOT NULL;
INSERT INTO TraitModifiers (TraitType, ModifierId)
SELECT 'TRAIT_CIVILIZATION_DISTRICT_HONGSHAN_YUANYUAN', ModifierId FROM HSA_ManorYieldModifiers;

DROP TABLE HSA_ManorYieldModifiers;
DROP TABLE HSA_ManorYieldBands;
