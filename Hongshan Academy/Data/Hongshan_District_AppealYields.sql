-- Yuanyuan Manor: Food, Gold, Tourism and Production are each 25% of the Manor's own Housing,
-- minimum 1 (modinfo 82): Appeal Housing plus the Housing from adjacent Mountains, wonders and a
-- River, the district on its own, without policies or buildings. The Lua script works the amount
-- out per Manor and writes it as 6 bit properties HSA_YYZ_Y_B0 .. _B5 on the Manor's tile; the
-- HSA_ATT_YYZ_* modifiers at the end of this file turn them into the district's Food, Gold and
-- Tourism (Production is a city yield, Hongshan_Civ_LuaYields.sql). The gameplay script attaches
-- the HSA_ATT_* modifiers once per player, so saves from older versions get them too.
-- Until modinfo 81 only Appeal Housing counted, by Appeal bands. Those modifiers keep their ids
-- with Amount 0 and no TraitModifiers rows, so instances in older saves resolve to zero.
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
       0 AS Amount
FROM Yields CROSS JOIN HSA_ManorYieldBands;

INSERT INTO Modifiers (ModifierId, ModifierType, SubjectRequirementSetId)
SELECT ModifierId, ModifierType, RequirementSetId FROM HSA_ManorYieldModifiers;
INSERT INTO ModifierArguments (ModifierId, Name, Value)
SELECT ModifierId, 'Amount', Amount FROM HSA_ManorYieldModifiers
UNION ALL
SELECT ModifierId, 'YieldType', YieldType FROM HSA_ManorYieldModifiers WHERE YieldType IS NOT NULL;

DROP TABLE HSA_ManorYieldModifiers;
DROP TABLE HSA_ManorYieldBands;

CREATE TEMP TABLE HSA_ManorYieldBits AS
WITH RECURSIVE Bits(Bit, Weight) AS (VALUES(0, 1) UNION ALL SELECT Bit + 1, Weight * 2 FROM Bits WHERE Bit < 5)
SELECT Bit, Weight FROM Bits;
INSERT INTO Requirements (RequirementId, RequirementType)
SELECT 'HSA_ATT_REQ_YYZ_Y_B' || Bit, 'REQUIREMENT_PLOT_PROPERTY_MATCHES' FROM HSA_ManorYieldBits;
INSERT INTO RequirementArguments (RequirementId, Name, Value)
SELECT 'HSA_ATT_REQ_YYZ_Y_B' || Bit, 'PropertyName', 'HSA_YYZ_Y_B' || Bit FROM HSA_ManorYieldBits
UNION ALL
SELECT 'HSA_ATT_REQ_YYZ_Y_B' || Bit, 'PropertyMinimum', 1 FROM HSA_ManorYieldBits;
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType)
SELECT 'HSA_ATT_RS_YYZ_Y_B' || Bit, 'REQUIREMENTSET_TEST_ALL' FROM HSA_ManorYieldBits;
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId)
SELECT 'HSA_ATT_RS_YYZ_Y_B' || Bit, 'HSA_REQ_DISTRICT_IS_YYZ' FROM HSA_ManorYieldBits
UNION ALL
SELECT 'HSA_ATT_RS_YYZ_Y_B' || Bit, 'HSA_ATT_REQ_YYZ_Y_B' || Bit FROM HSA_ManorYieldBits;

CREATE TEMP TABLE HSA_ManorBitModifiers AS
WITH Yields(Name, YieldType, ModifierType) AS (
    VALUES ('FOOD', 'YIELD_FOOD', 'MODIFIER_PLAYER_DISTRICTS_ADJUST_YIELD_CHANGE'),
           ('GOLD', 'YIELD_GOLD', 'MODIFIER_PLAYER_DISTRICTS_ADJUST_YIELD_CHANGE'),
           ('TOURISM', NULL, 'MODIFIER_PLAYER_DISTRICTS_ADJUST_TOURISM_CHANGE')
)
SELECT 'HSA_ATT_YYZ_' || Name || '_B' || Bit AS ModifierId, ModifierType,
       'HSA_ATT_RS_YYZ_Y_B' || Bit AS RequirementSetId, YieldType, Weight AS Amount
FROM Yields CROSS JOIN HSA_ManorYieldBits;
INSERT INTO Modifiers (ModifierId, ModifierType, SubjectRequirementSetId)
SELECT ModifierId, ModifierType, RequirementSetId FROM HSA_ManorBitModifiers;
INSERT INTO ModifierArguments (ModifierId, Name, Value)
SELECT ModifierId, 'Amount', Amount FROM HSA_ManorBitModifiers
UNION ALL
SELECT ModifierId, 'YieldType', YieldType FROM HSA_ManorBitModifiers WHERE YieldType IS NOT NULL;
DROP TABLE HSA_ManorBitModifiers;
DROP TABLE HSA_ManorYieldBits;
