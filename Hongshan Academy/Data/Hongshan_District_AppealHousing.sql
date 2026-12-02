-- 宏山科学院 · 祀 (Hongshan Academy - Si) v0.4.5
-- 缘缘庄 gets the Neighborhood's appeal-based housing (table AppealHousingChanges;
-- v0.2 used the wrong name "Appeal_Housing").
CREATE TEMPORARY TABLE HSA_TmpAppealHousing AS
	SELECT * FROM AppealHousingChanges WHERE DistrictType = 'DISTRICT_NEIGHBORHOOD';
UPDATE HSA_TmpAppealHousing SET DistrictType = 'DISTRICT_HONGSHAN_YUANYUAN';
INSERT INTO AppealHousingChanges SELECT * FROM HSA_TmpAppealHousing
	WHERE EXISTS (SELECT 1 FROM Districts WHERE DistrictType = 'DISTRICT_HONGSHAN_YUANYUAN');
DROP TABLE HSA_TmpAppealHousing;
