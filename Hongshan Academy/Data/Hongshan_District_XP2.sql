-- 宏山科学院 · 祀 (Hongshan Academy - Si) v0.4.5
-- Optional: copy any Gathering Storm district extras the Neighborhood has.
CREATE TEMPORARY TABLE HSA_TmpDistrictsXP2 AS
	SELECT * FROM Districts_XP2 WHERE DistrictType = 'DISTRICT_NEIGHBORHOOD';
UPDATE HSA_TmpDistrictsXP2 SET DistrictType = 'DISTRICT_HONGSHAN_YUANYUAN';
INSERT INTO Districts_XP2 SELECT * FROM HSA_TmpDistrictsXP2
	WHERE EXISTS (SELECT 1 FROM Districts WHERE DistrictType = 'DISTRICT_HONGSHAN_YUANYUAN');
DROP TABLE HSA_TmpDistrictsXP2;
