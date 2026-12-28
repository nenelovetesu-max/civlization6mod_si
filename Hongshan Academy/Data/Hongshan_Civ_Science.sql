-- 壤流不息 (modinfo 82):
--   cities +10% of all six yields (Food, Production, Science, Culture, Gold, Faith), and
--   +1% more of each for every district type and
--   every world wonder the city has (completed; a district also unpillaged: MustBeFunctioning).
--   The City Center and the wonder pseudo-district do not count;
--   a unique district counts as the district it replaces, so a type counts once however many
--   districts of it the city has;
--   Great Person points from districts and their non-wonder buildings
--     (District_GreatPersonPoints + Building_GreatPersonPoints) +100%;
--   a completed world wonder gives one Eureka and one Inspiration (Civ trait),
--     plus one free Technology and one free Civic (Si leader trait), stacking
--     (Scripts/Hongshan_Gameplay.lua).
-- Science and Production +10% are trait modifiers since v0.6.32-fix45. Everything added in
-- modinfo 82 is named HSA_ATT_* and has no TraitModifiers row: the gameplay script attaches each
-- one once per player, so new games and saves from older versions both get exactly one copy.
-- Culture, Gold and Faith were added in modinfo 130, as HSA_ATT_* for the same reason.
INSERT INTO Modifiers (ModifierId, ModifierType)
VALUES ('HSA_CIV_SCIENCE', 'MODIFIER_PLAYER_CITIES_ADJUST_CITY_YIELD_MODIFIER'),
       ('HSA_CIV_PRODUCTION', 'MODIFIER_PLAYER_CITIES_ADJUST_CITY_YIELD_MODIFIER'),
       ('HSA_ATT_CIV_FOOD', 'MODIFIER_PLAYER_CITIES_ADJUST_CITY_YIELD_MODIFIER'),
       ('HSA_ATT_CIV_CULTURE', 'MODIFIER_PLAYER_CITIES_ADJUST_CITY_YIELD_MODIFIER'),
       ('HSA_ATT_CIV_GOLD', 'MODIFIER_PLAYER_CITIES_ADJUST_CITY_YIELD_MODIFIER'),
       ('HSA_ATT_CIV_FAITH', 'MODIFIER_PLAYER_CITIES_ADJUST_CITY_YIELD_MODIFIER');
INSERT INTO ModifierArguments (ModifierId, Name, Value)
VALUES ('HSA_CIV_SCIENCE', 'YieldType', 'YIELD_SCIENCE'), ('HSA_CIV_SCIENCE', 'Amount', 10),
       ('HSA_CIV_PRODUCTION', 'YieldType', 'YIELD_PRODUCTION'), ('HSA_CIV_PRODUCTION', 'Amount', 10),
       ('HSA_ATT_CIV_FOOD', 'YieldType', 'YIELD_FOOD'), ('HSA_ATT_CIV_FOOD', 'Amount', 10),
       ('HSA_ATT_CIV_CULTURE', 'YieldType', 'YIELD_CULTURE'), ('HSA_ATT_CIV_CULTURE', 'Amount', 10),
       ('HSA_ATT_CIV_GOLD', 'YieldType', 'YIELD_GOLD'), ('HSA_ATT_CIV_GOLD', 'Amount', 10),
       ('HSA_ATT_CIV_FAITH', 'YieldType', 'YIELD_FAITH'), ('HSA_ATT_CIV_FAITH', 'Amount', 10);
INSERT INTO TraitModifiers (TraitType, ModifierId)
VALUES ('TRAIT_CIVILIZATION_HONGSHAN_ACADEMY', 'HSA_CIV_SCIENCE'),
       ('TRAIT_CIVILIZATION_HONGSHAN_ACADEMY', 'HSA_CIV_PRODUCTION');

-- +1% of all six yields per district type. One group per base district type (or per
-- unique district that replaces nothing): "the city has this district or one that replaces it".
CREATE TEMP TABLE HSA_CivDistrictGroups AS
SELECT DistrictType AS GroupType, DistrictType AS MemberType FROM Districts
WHERE DistrictType NOT IN ('DISTRICT_CITY_CENTER', 'DISTRICT_WONDER')
  AND DistrictType NOT IN (SELECT CivUniqueDistrictType FROM DistrictReplaces)
UNION
SELECT r.ReplacesDistrictType, r.CivUniqueDistrictType FROM DistrictReplaces AS r
WHERE r.ReplacesDistrictType NOT IN ('DISTRICT_CITY_CENTER', 'DISTRICT_WONDER')
  AND EXISTS (SELECT 1 FROM Districts WHERE DistrictType = r.ReplacesDistrictType)
  AND EXISTS (SELECT 1 FROM Districts WHERE DistrictType = r.CivUniqueDistrictType);

INSERT INTO Requirements (RequirementId, RequirementType)
SELECT DISTINCT 'HSA_ATT_REQ_CITY_HAS_' || MemberType, 'REQUIREMENT_CITY_HAS_DISTRICT' FROM HSA_CivDistrictGroups;
INSERT INTO RequirementArguments (RequirementId, Name, Value)
SELECT DISTINCT 'HSA_ATT_REQ_CITY_HAS_' || MemberType, 'DistrictType', MemberType FROM HSA_CivDistrictGroups
UNION
SELECT DISTINCT 'HSA_ATT_REQ_CITY_HAS_' || MemberType, 'MustBeFunctioning', 1 FROM HSA_CivDistrictGroups;
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType)
SELECT DISTINCT 'HSA_ATT_RS_CITY_HAS_' || GroupType, 'REQUIREMENTSET_TEST_ANY' FROM HSA_CivDistrictGroups;
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId)
SELECT DISTINCT 'HSA_ATT_RS_CITY_HAS_' || GroupType, 'HSA_ATT_REQ_CITY_HAS_' || MemberType FROM HSA_CivDistrictGroups;

CREATE TEMP TABLE HSA_CivPerItem AS
SELECT DISTINCT 'HSA_ATT_CIV_DISTRICT_' || GroupType AS ModifierId,
       'HSA_ATT_RS_CITY_HAS_' || GroupType AS RequirementSetId
FROM HSA_CivDistrictGroups
UNION ALL
-- +1% per world wonder: the requirement sets of Hongshan_Leader_WonderReqs.sql (loaded earlier)
SELECT 'HSA_ATT_CIV_WONDER_' || b.BuildingType, 'HSA_RS_CITY_HAS_' || b.BuildingType
FROM Buildings AS b
WHERE b.IsWonder = 1
  AND EXISTS (SELECT 1 FROM RequirementSets WHERE RequirementSetId = 'HSA_RS_CITY_HAS_' || b.BuildingType);

INSERT INTO Modifiers (ModifierId, ModifierType, SubjectRequirementSetId)
SELECT ModifierId, 'MODIFIER_PLAYER_CITIES_ADJUST_CITY_YIELD_MODIFIER', RequirementSetId FROM HSA_CivPerItem;
INSERT INTO ModifierArguments (ModifierId, Name, Value)
SELECT ModifierId, 'YieldType', 'YIELD_FOOD, YIELD_PRODUCTION, YIELD_SCIENCE, YIELD_CULTURE, YIELD_GOLD, YIELD_FAITH' FROM HSA_CivPerItem
UNION ALL
SELECT ModifierId, 'Amount', '1, 1, 1, 1, 1, 1' FROM HSA_CivPerItem;
DROP TABLE HSA_CivPerItem;
DROP TABLE HSA_CivDistrictGroups;

-- The population-yield effect accepts fractional rates and includes them in the city's
-- actual yields. One city requirement prevents multiple Manors from repeating the bonus.
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType)
VALUES ('HSA_RS_YYZ_CITY_OPERATIONAL', 'REQUIREMENTSET_TEST_ALL');
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId)
VALUES ('HSA_RS_YYZ_CITY_OPERATIONAL', 'HSA_ATT_REQ_CITY_HAS_DISTRICT_HONGSHAN_YUANYUAN');

WITH ManorYields(YieldType) AS (
    VALUES ('YIELD_FOOD'), ('YIELD_PRODUCTION'), ('YIELD_GOLD'),
           ('YIELD_SCIENCE'), ('YIELD_CULTURE'), ('YIELD_FAITH')
)
INSERT INTO Modifiers (ModifierId, ModifierType, SubjectRequirementSetId)
SELECT 'HSA_ATT_YYZ_POP_' || YieldType, 'MODIFIER_PLAYER_CITIES_ADJUST_CITY_YIELD_PER_POPULATION',
       'HSA_RS_YYZ_CITY_OPERATIONAL'
FROM ManorYields;

INSERT INTO ModifierArguments (ModifierId, Name, Value)
SELECT ModifierId, 'YieldType', SUBSTR(ModifierId, LENGTH('HSA_ATT_YYZ_POP_') + 1)
FROM Modifiers WHERE ModifierId GLOB 'HSA_ATT_YYZ_POP_*'
UNION ALL
SELECT ModifierId, 'Amount', '0.5' FROM Modifiers WHERE ModifierId GLOB 'HSA_ATT_YYZ_POP_*';

-- Districts' own Great Person points +100%: the same points once more, per district type and class.
INSERT INTO Requirements (RequirementId, RequirementType)
SELECT DISTINCT 'HSA_ATT_REQ_DISTRICT_IS_' || DistrictType, 'REQUIREMENT_DISTRICT_TYPE_MATCHES'
FROM District_GreatPersonPoints WHERE DistrictType IN (SELECT DistrictType FROM Districts);
INSERT INTO RequirementArguments (RequirementId, Name, Value)
SELECT DISTINCT 'HSA_ATT_REQ_DISTRICT_IS_' || DistrictType, 'DistrictType', DistrictType
FROM District_GreatPersonPoints WHERE DistrictType IN (SELECT DistrictType FROM Districts);
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType)
SELECT DISTINCT 'HSA_ATT_RS_DISTRICT_IS_' || DistrictType, 'REQUIREMENTSET_TEST_ALL'
FROM District_GreatPersonPoints WHERE DistrictType IN (SELECT DistrictType FROM Districts);
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId)
SELECT DISTINCT 'HSA_ATT_RS_DISTRICT_IS_' || DistrictType, 'HSA_ATT_REQ_DISTRICT_IS_' || DistrictType
FROM District_GreatPersonPoints WHERE DistrictType IN (SELECT DistrictType FROM Districts);
INSERT INTO Modifiers (ModifierId, ModifierType, SubjectRequirementSetId)
SELECT 'HSA_ATT_GPP_' || DistrictType || '_' || GreatPersonClassType,
       'MODIFIER_PLAYER_DISTRICTS_ADJUST_GREAT_PERSON_POINTS', 'HSA_ATT_RS_DISTRICT_IS_' || DistrictType
FROM District_GreatPersonPoints
WHERE DistrictType IN (SELECT DistrictType FROM Districts) AND PointsPerTurn > 0;
INSERT INTO ModifierArguments (ModifierId, Name, Value)
SELECT 'HSA_ATT_GPP_' || DistrictType || '_' || GreatPersonClassType, 'GreatPersonClassType', GreatPersonClassType
FROM District_GreatPersonPoints
WHERE DistrictType IN (SELECT DistrictType FROM Districts) AND PointsPerTurn > 0
UNION ALL
SELECT 'HSA_ATT_GPP_' || DistrictType || '_' || GreatPersonClassType, 'Amount', PointsPerTurn
FROM District_GreatPersonPoints
WHERE DistrictType IN (SELECT DistrictType FROM Districts) AND PointsPerTurn > 0;

-- Non-wonder buildings inside districts (excluding City Center and Wonder pseudo-district):
-- add their own Great Person points once more, requiring the building to be unpillaged.
CREATE TEMP TABLE HSA_CivBuildingGPP (
    BuildingType TEXT NOT NULL,
    GreatPersonClassType TEXT NOT NULL,
    PointsPerTurn INTEGER NOT NULL
);
INSERT INTO HSA_CivBuildingGPP (BuildingType, GreatPersonClassType, PointsPerTurn)
SELECT bgp.BuildingType AS BuildingType,
       bgp.GreatPersonClassType AS GreatPersonClassType,
       SUM(bgp.PointsPerTurn) AS PointsPerTurn
FROM Building_GreatPersonPoints AS bgp
JOIN Buildings AS b ON b.BuildingType = bgp.BuildingType
WHERE COALESCE(b.IsWonder, 0) = 0
  AND b.PrereqDistrict IN (
      SELECT DistrictType FROM Districts
      WHERE DistrictType NOT IN ('DISTRICT_CITY_CENTER', 'DISTRICT_WONDER')
  )
  AND bgp.PointsPerTurn > 0
GROUP BY bgp.BuildingType, bgp.GreatPersonClassType;

INSERT OR IGNORE INTO Requirements (RequirementId, RequirementType)
SELECT DISTINCT 'HSA_ATT_REQ_CITY_HAS_' || BuildingType, 'REQUIREMENT_CITY_HAS_BUILDING'
FROM HSA_CivBuildingGPP;
INSERT OR IGNORE INTO RequirementArguments (RequirementId, Name, Value)
SELECT DISTINCT 'HSA_ATT_REQ_CITY_HAS_' || BuildingType, 'BuildingType', BuildingType
FROM HSA_CivBuildingGPP
UNION ALL
SELECT DISTINCT 'HSA_ATT_REQ_CITY_HAS_' || BuildingType, 'MustBeFunctioning', 1
FROM HSA_CivBuildingGPP;
INSERT OR IGNORE INTO RequirementSets (RequirementSetId, RequirementSetType)
SELECT DISTINCT 'HSA_ATT_RS_CITY_HAS_' || BuildingType, 'REQUIREMENTSET_TEST_ALL'
FROM HSA_CivBuildingGPP;
INSERT OR IGNORE INTO RequirementSetRequirements (RequirementSetId, RequirementId)
SELECT DISTINCT 'HSA_ATT_RS_CITY_HAS_' || BuildingType, 'HSA_ATT_REQ_CITY_HAS_' || BuildingType
FROM HSA_CivBuildingGPP;
INSERT INTO Modifiers (ModifierId, ModifierType, SubjectRequirementSetId)
SELECT 'HSA_ATT_GPP_BLDG_' || BuildingType || '_' || GreatPersonClassType,
       'MODIFIER_PLAYER_CITIES_ADJUST_GREAT_PERSON_POINT',
       'HSA_ATT_RS_CITY_HAS_' || BuildingType
FROM HSA_CivBuildingGPP;
INSERT INTO ModifierArguments (ModifierId, Name, Value)
SELECT 'HSA_ATT_GPP_BLDG_' || BuildingType || '_' || GreatPersonClassType, 'GreatPersonClassType', GreatPersonClassType
FROM HSA_CivBuildingGPP
UNION ALL
SELECT 'HSA_ATT_GPP_BLDG_' || BuildingType || '_' || GreatPersonClassType, 'Amount', PointsPerTurn
FROM HSA_CivBuildingGPP;
DROP TABLE HSA_CivBuildingGPP;

-- Retired in modinfo 82: +1% Science and +1% Production per completed building in the City Center
-- and Government Plaza (v0.6.32-fix45). Same ids, Amount 0 and no TraitModifiers rows, so
-- instances in older saves resolve to zero. The 10% Science conversion was a Lua effect.
CREATE TEMP TABLE HSA_CivicScienceBuildings AS
SELECT BuildingType FROM Buildings
WHERE (PrereqDistrict IN ('DISTRICT_CITY_CENTER', 'DISTRICT_GOVERNMENT')
       OR PrereqDistrict IN (SELECT CivUniqueDistrictType FROM DistrictReplaces
                            WHERE ReplacesDistrictType = 'DISTRICT_GOVERNMENT'))
  AND BuildingType NOT IN ('BUILDING_PALACE','BUILDING_WALLS','BUILDING_CASTLE','BUILDING_STAR_FORT','BUILDING_TSIKHE')
  AND COALESCE(OuterDefenseHitPoints, 0) = 0
  AND COALESCE(InternalOnly, 0) = 0 AND Cost > 0
  AND COALESCE(IsWonder, 0) = 0;

INSERT INTO RequirementSets (RequirementSetId, RequirementSetType)
SELECT 'HSA_SCI_SET_' || BuildingType, 'REQUIREMENTSET_TEST_ALL' FROM HSA_CivicScienceBuildings;
INSERT INTO Requirements (RequirementId, RequirementType)
SELECT 'HSA_SCI_REQ_' || BuildingType, 'REQUIREMENT_CITY_HAS_BUILDING' FROM HSA_CivicScienceBuildings;
INSERT INTO RequirementArguments (RequirementId, Name, Value)
SELECT 'HSA_SCI_REQ_' || BuildingType, 'BuildingType', BuildingType FROM HSA_CivicScienceBuildings;
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId)
SELECT 'HSA_SCI_SET_' || BuildingType, 'HSA_SCI_REQ_' || BuildingType FROM HSA_CivicScienceBuildings;
INSERT INTO Modifiers (ModifierId, ModifierType, SubjectRequirementSetId)
SELECT 'HSA_SCI_MOD_' || BuildingType, 'MODIFIER_PLAYER_CITIES_ADJUST_CITY_YIELD_MODIFIER', 'HSA_SCI_SET_' || BuildingType
FROM HSA_CivicScienceBuildings
UNION ALL
SELECT 'HSA_PRD_MOD_' || BuildingType, 'MODIFIER_PLAYER_CITIES_ADJUST_CITY_YIELD_MODIFIER', 'HSA_SCI_SET_' || BuildingType
FROM HSA_CivicScienceBuildings;
INSERT INTO ModifierArguments (ModifierId, Name, Value)
SELECT 'HSA_SCI_MOD_' || BuildingType, 'YieldType', 'YIELD_SCIENCE' FROM HSA_CivicScienceBuildings
UNION ALL
SELECT 'HSA_SCI_MOD_' || BuildingType, 'Amount', 0 FROM HSA_CivicScienceBuildings
UNION ALL
SELECT 'HSA_PRD_MOD_' || BuildingType, 'YieldType', 'YIELD_PRODUCTION' FROM HSA_CivicScienceBuildings
UNION ALL
SELECT 'HSA_PRD_MOD_' || BuildingType, 'Amount', 0 FROM HSA_CivicScienceBuildings;
DROP TABLE HSA_CivicScienceBuildings;
