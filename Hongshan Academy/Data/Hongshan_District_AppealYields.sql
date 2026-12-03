-- Yuanyuan Manor: Food, Gold, and Tourism are 25% of base Appeal Housing (Production is 25% via Lua), minimum 1.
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
), BaseHousing AS (
    SELECT CASE WHEN EXISTS (SELECT 1 FROM GameBands) THEN Housing ELSE 2 END AS Housing FROM Manor
)
SELECT 'BASE' AS Band, NULL AS MinimumAppeal, Housing, NULL AS PreviousHousing FROM BaseHousing
UNION ALL
SELECT CASE WHEN Current.MinimumValue < 0 THEN 'M' ELSE 'P' END || ABS(Current.MinimumValue),
       Current.MinimumValue, Current.Housing,
       COALESCE(
           (SELECT Previous.Housing FROM HousingBands AS Previous
            WHERE Previous.MinimumValue < Current.MinimumValue
            ORDER BY Previous.MinimumValue DESC LIMIT 1),
           (SELECT Housing FROM BaseHousing)
       )
FROM HousingBands AS Current;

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
WITH Yields(Name, YieldType, ModifierType, Ratio) AS (
    VALUES ('FOOD', 'YIELD_FOOD', 'MODIFIER_PLAYER_DISTRICTS_ADJUST_YIELD_CHANGE', 0.25),
           ('GOLD', 'YIELD_GOLD', 'MODIFIER_PLAYER_DISTRICTS_ADJUST_YIELD_CHANGE', 0.25),
           ('TOURISM', NULL, 'MODIFIER_PLAYER_DISTRICTS_ADJUST_TOURISM_CHANGE', 0.25)
)
SELECT 'HSA_YYZ_' || Name || '_' || Band AS ModifierId, ModifierType,
       'HSA_RS_YYZ_APPEAL_' || Band AS RequirementSetId, YieldType,
       MAX(1, CAST(Housing * Ratio + 0.5 AS INTEGER)) -
       CASE WHEN PreviousHousing IS NULL THEN 0
            ELSE MAX(1, CAST(PreviousHousing * Ratio + 0.5 AS INTEGER)) END AS Amount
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
