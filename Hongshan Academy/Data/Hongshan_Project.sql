-- 宏山科学院 · 祀 (Hongshan Academy - Si) v0.4.5
-- Project 烟火生缘 (PROJECT_HONGSHAN_FIREWORKS), needs a 缘缘庄. Cost and cost growth are copied
-- from a base district project (Theater Square one if present), then x4 (modinfo 82; x2 from v0.6.12,
-- x1.5 from v0.5.8). Hongshan_Late_Compatibility.sql sets the cost again after balance mods.
-- Completion rewards are given by Scripts/Hongshan_Gameplay.lua.

INSERT INTO Types (Type, Kind) VALUES
	('PROJECT_HONGSHAN_FIREWORKS', 'KIND_PROJECT');

CREATE TEMPORARY TABLE HSA_TmpProjects AS
	SELECT * FROM Projects
	WHERE ProjectType IN ('PROJECT_ENHANCE_DISTRICT_THEATER', 'PROJECT_ENHANCE_DISTRICT_CAMPUS',
	                      'PROJECT_ENHANCE_DISTRICT_HOLY_SITE', 'PROJECT_ENHANCE_DISTRICT_COMMERCIAL_HUB')
	ORDER BY (ProjectType = 'PROJECT_ENHANCE_DISTRICT_THEATER') DESC, ProjectType
	LIMIT 1;
UPDATE HSA_TmpProjects SET
	ProjectType    = 'PROJECT_HONGSHAN_FIREWORKS',
	Name           = 'LOC_PROJECT_HONGSHAN_FIREWORKS_NAME',
	ShortName      = 'LOC_PROJECT_HONGSHAN_FIREWORKS_SHORT_NAME',
	Description    = 'LOC_PROJECT_HONGSHAN_FIREWORKS_DESCRIPTION',
	PrereqDistrict = 'DISTRICT_HONGSHAN_YUANYUAN',
	Cost           = Cost * 4;
INSERT INTO Projects SELECT * FROM HSA_TmpProjects
	WHERE EXISTS (SELECT 1 FROM Districts WHERE DistrictType = 'DISTRICT_HONGSHAN_YUANYUAN');
DROP TABLE HSA_TmpProjects;
