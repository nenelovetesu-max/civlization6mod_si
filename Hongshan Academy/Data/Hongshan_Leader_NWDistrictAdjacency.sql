-- 宏山科学院 · 祀 (Hongshan Academy - Si) v0.6.29
-- 山河为墨: districts get an extra +1 of their main yield for each adjacent natural wonder
-- and each adjacent world wonder. Native adjacency rows, so the placement preview and the
-- finished district follow the same rules, with their own text naming the leader ability.
-- Si doubles any existing natural wonder adjacency before adding the extra +1.
-- World wonder adjacency keeps its existing base, with the same extra +1.
-- Other leaders have TRAIT_HSA_EXCLUDE_WONDER_ADJACENCY to exclude Si's rows.
CREATE TEMPORARY TABLE HSA_NWDistricts AS
SELECT d.DistrictType, COALESCE(r.ReplacesDistrictType, d.DistrictType) AS BaseDistrict,
       CASE COALESCE(r.ReplacesDistrictType, d.DistrictType)
         WHEN 'DISTRICT_CAMPUS' THEN 'YIELD_SCIENCE'
         WHEN 'DISTRICT_THEATER' THEN 'YIELD_CULTURE'
         WHEN 'DISTRICT_INDUSTRIAL_ZONE' THEN 'YIELD_PRODUCTION'
         WHEN 'DISTRICT_COMMERCIAL_HUB' THEN 'YIELD_GOLD'
         WHEN 'DISTRICT_HARBOR' THEN 'YIELD_GOLD'
         WHEN 'DISTRICT_HOLY_SITE' THEN 'YIELD_FAITH'
         WHEN 'DISTRICT_PRESERVE' THEN 'YIELD_CULTURE'
         ELSE (SELECT a.YieldType
               FROM District_Adjacencies da JOIN Adjacency_YieldChanges a ON a.ID=da.YieldChangeId
               WHERE da.DistrictType=d.DistrictType AND a.YieldChange>0
               GROUP BY a.YieldType ORDER BY COUNT(*) DESC, a.YieldType LIMIT 1)
       END AS YieldType
FROM Districts d
LEFT JOIN DistrictReplaces r ON r.CivUniqueDistrictType=d.DistrictType
WHERE d.DistrictType NOT IN ('DISTRICT_CITY_CENTER','DISTRICT_WONDER','DISTRICT_HONGSHAN_YUANYUAN');

INSERT INTO Types (Type,Kind) VALUES ('TRAIT_HSA_EXCLUDE_WONDER_ADJACENCY','KIND_TRAIT');
-- InternalOnly: an engine-only trait, kept out of the Civilopedia and leader tooltips
INSERT INTO Traits (TraitType, InternalOnly) VALUES ('TRAIT_HSA_EXCLUDE_WONDER_ADJACENCY', 1);
INSERT INTO LeaderTraits (LeaderType,TraitType)
SELECT LeaderType,'TRAIT_HSA_EXCLUDE_WONDER_ADJACENCY' FROM Leaders
WHERE LeaderType NOT IN ('LEADER_DEFAULT','LEADER_HONGSHAN_SI');

-- Put a combined rule in the engine for districts that already use the same
-- independent wonder criterion. Keep their original rule for other leaders.
CREATE TEMPORARY TABLE HSA_WonderOverlap AS
WITH Matches AS (
    SELECT d.DistrictType, d.BaseDistrict, a.ID,
           CASE WHEN a.AdjacentNaturalWonder = 1 THEN 'NW' ELSE 'WW' END AS Kind,
           a.YieldType, a.YieldChange, a.Description
    FROM HSA_NWDistricts d JOIN District_Adjacencies da ON da.DistrictType = d.DistrictType
    JOIN Adjacency_YieldChanges a ON a.ID = da.YieldChangeId AND a.YieldType = d.YieldType
    WHERE (a.AdjacentNaturalWonder = 1 OR a.AdjacentWonder = 1)
      AND a.YieldChange > 0 AND a.TilesRequired = 1
)
SELECT *, 'HSA_WBASE_' || DistrictType || '_' || Kind AS BaseID,
          'HSA_WTOTAL_' || DistrictType || '_' || Kind AS TotalID
FROM Matches m WHERE NOT EXISTS (
    SELECT 1 FROM Matches better WHERE better.DistrictType=m.DistrictType AND better.Kind=m.Kind
      AND (better.YieldChange>m.YieldChange OR (better.YieldChange=m.YieldChange AND better.ID<m.ID))
);

INSERT INTO Types (Type,Kind) VALUES ('TRAIT_HSA_SI_WONDER_ADJACENCY','KIND_TRAIT');
INSERT INTO Traits (TraitType,InternalOnly) VALUES ('TRAIT_HSA_SI_WONDER_ADJACENCY',1);
INSERT INTO LeaderTraits (LeaderType,TraitType)
VALUES ('LEADER_HONGSHAN_SI','TRAIT_HSA_SI_WONDER_ADJACENCY');

INSERT INTO Adjacency_YieldChanges
(ID,Description,YieldType,YieldChange,TilesRequired,AdjacentNaturalWonder,AdjacentWonder)
SELECT BaseID,Description,YieldType,YieldChange,1,Kind='NW',Kind='WW' FROM HSA_WonderOverlap
UNION ALL
SELECT TotalID,'LOC_HSA_WONDER_TOTAL_' || Kind || '_' || YieldType,YieldType,
       1 + CASE WHEN Kind='NW' THEN 2 * YieldChange
                WHEN BaseDistrict='DISTRICT_THEATER' AND Kind='WW' THEN 2 ELSE YieldChange END,
       1,Kind='NW',Kind='WW' FROM HSA_WonderOverlap;
INSERT INTO District_Adjacencies (DistrictType,YieldChangeId)
SELECT DistrictType,BaseID FROM HSA_WonderOverlap
UNION ALL SELECT DistrictType,TotalID FROM HSA_WonderOverlap;
INSERT OR IGNORE INTO ExcludedAdjacencies (TraitType,YieldChangeId)
SELECT e.TraitType,o.BaseID FROM HSA_WonderOverlap o JOIN ExcludedAdjacencies e ON e.YieldChangeId=o.ID;
INSERT OR IGNORE INTO ExcludedAdjacencies (TraitType,YieldChangeId)
SELECT 'TRAIT_HSA_SI_WONDER_ADJACENCY',BaseID FROM HSA_WonderOverlap
UNION ALL SELECT 'TRAIT_HSA_EXCLUDE_WONDER_ADJACENCY',TotalID FROM HSA_WonderOverlap;
DELETE FROM District_Adjacencies
WHERE EXISTS (SELECT 1 FROM HSA_WonderOverlap o
              WHERE o.DistrictType=District_Adjacencies.DistrictType AND o.ID=District_Adjacencies.YieldChangeId);

INSERT INTO Adjacency_YieldChanges
(ID,Description,YieldType,YieldChange,TilesRequired,AdjacentNaturalWonder,AdjacentWonder)
SELECT 'HSA_NATIVE_NW_'||YieldType,'LOC_HSA_NW_ADJACENCY_'||YieldType,YieldType,1,1,1,0
FROM HSA_NWDistricts WHERE YieldType IS NOT NULL GROUP BY YieldType
UNION ALL
SELECT 'HSA_NATIVE_WW_'||YieldType,'LOC_HSA_WW_ADJACENCY_'||YieldType,YieldType,1,1,0,1
FROM HSA_NWDistricts WHERE YieldType IS NOT NULL GROUP BY YieldType;

INSERT INTO District_Adjacencies (DistrictType,YieldChangeId)
SELECT DistrictType,'HSA_NATIVE_NW_'||YieldType FROM HSA_NWDistricts d WHERE YieldType IS NOT NULL
AND NOT EXISTS (SELECT 1 FROM HSA_WonderOverlap o WHERE o.DistrictType=d.DistrictType AND o.Kind='NW')
UNION ALL
SELECT DistrictType,'HSA_NATIVE_WW_'||YieldType FROM HSA_NWDistricts d WHERE YieldType IS NOT NULL
AND NOT EXISTS (SELECT 1 FROM HSA_WonderOverlap o WHERE o.DistrictType=d.DistrictType AND o.Kind='WW');
INSERT INTO ExcludedAdjacencies (TraitType,YieldChangeId)
SELECT 'TRAIT_HSA_EXCLUDE_WONDER_ADJACENCY', ID FROM Adjacency_YieldChanges
WHERE ID GLOB 'HSA_NATIVE_?W_*';

-- A Manor supplies +1 of the recipient district's primary adjacency yield, using the
-- same leader filter as the wonder rows. The native placement preview reads these rows.
INSERT INTO Adjacency_YieldChanges
(ID,Description,YieldType,YieldChange,TilesRequired,AdjacentDistrict)
SELECT 'HSA_NATIVE_YYZ_' || YieldType, 'LOC_HSA_YYZ_ADJACENCY_' || YieldType, YieldType, 1, 1,
       'DISTRICT_HONGSHAN_YUANYUAN'
FROM HSA_NWDistricts WHERE YieldType IS NOT NULL GROUP BY YieldType;
INSERT INTO District_Adjacencies (DistrictType,YieldChangeId)
SELECT DistrictType, 'HSA_NATIVE_YYZ_' || YieldType
FROM HSA_NWDistricts WHERE YieldType IS NOT NULL;
INSERT INTO ExcludedAdjacencies (TraitType,YieldChangeId)
SELECT 'TRAIT_HSA_EXCLUDE_WONDER_ADJACENCY', ID FROM Adjacency_YieldChanges
WHERE ID GLOB 'HSA_NATIVE_YYZ_*';

DROP TABLE HSA_WonderOverlap;
DROP TABLE HSA_NWDistricts;
