-- 宏山科学院 · 祀 (Hongshan Academy - Si) v0.4.5
-- Unique district: 缘缘庄 (DISTRICT_HONGSHAN_YUANYUAN), replaces the Neighborhood. Base cost is 90%
-- of the Neighborhood's, rounded; Hongshan_Late_Compatibility.sql sets it again after balance mods.
-- Unlocked by Feudalism (the Neighborhood's own civic is kept if the game has no such
-- civic).
-- Housing comes from appeal like the Neighborhood (Hongshan_District_AppealHousing.sql);
-- +1 per adjacent mountain and +2 per adjacent wonder tile come from the Lua script.

INSERT INTO Types (Type, Kind) VALUES
	('DISTRICT_HONGSHAN_YUANYUAN', 'KIND_DISTRICT');

CREATE TEMPORARY TABLE HSA_TmpDistricts AS
	SELECT * FROM Districts WHERE DistrictType = 'DISTRICT_NEIGHBORHOOD';
UPDATE HSA_TmpDistricts SET
	DistrictType = 'DISTRICT_HONGSHAN_YUANYUAN',
	Name         = 'LOC_DISTRICT_HONGSHAN_YUANYUAN_NAME',
	Description  = 'LOC_DISTRICT_HONGSHAN_YUANYUAN_DESCRIPTION',
	TraitType    = 'TRAIT_CIVILIZATION_DISTRICT_HONGSHAN_YUANYUAN',
	Cost         = CAST(ROUND(Cost * 0.9) AS INTEGER),
	PrereqTech   = NULL,
	PrereqCivic  = COALESCE((SELECT CivicType FROM Civics WHERE CivicType = 'CIVIC_FEUDALISM'), PrereqCivic);
INSERT INTO Districts SELECT * FROM HSA_TmpDistricts;
DROP TABLE HSA_TmpDistricts;

INSERT INTO DistrictReplaces (CivUniqueDistrictType, ReplacesDistrictType) VALUES
	('DISTRICT_HONGSHAN_YUANYUAN', 'DISTRICT_NEIGHBORHOOD');
