-- 宏山科学院 · 祀 (Hongshan Academy - Si) v0.4.5
-- 烟火生缘 completion: Great Scientist and Great Engineer points, 2/3 of what a base district
-- project gives in its own class (same growth over the game).
-- (+1 population on completion and the food while it runs come from the Lua script.)

CREATE TEMPORARY TABLE HSA_TmpProjectGPP AS
	SELECT * FROM Project_GreatPersonPoints WHERE ProjectType = (SELECT ProjectType FROM Project_GreatPersonPoints
	WHERE ProjectType IN ('PROJECT_ENHANCE_DISTRICT_THEATER', 'PROJECT_ENHANCE_DISTRICT_CAMPUS',
	                      'PROJECT_ENHANCE_DISTRICT_HOLY_SITE', 'PROJECT_ENHANCE_DISTRICT_COMMERCIAL_HUB')
	ORDER BY (ProjectType = 'PROJECT_ENHANCE_DISTRICT_THEATER') DESC, ProjectType LIMIT 1) LIMIT 1;
UPDATE HSA_TmpProjectGPP SET ProjectType = 'PROJECT_HONGSHAN_FIREWORKS', GreatPersonClassType = 'GREAT_PERSON_CLASS_SCIENTIST',
	Points = MAX(1, CAST(ROUND(Points * 2.0 / 3) AS INTEGER));
INSERT INTO Project_GreatPersonPoints SELECT * FROM HSA_TmpProjectGPP
	WHERE EXISTS (SELECT 1 FROM Projects WHERE ProjectType = 'PROJECT_HONGSHAN_FIREWORKS');
DROP TABLE HSA_TmpProjectGPP;

CREATE TEMPORARY TABLE HSA_TmpProjectGPP AS
	SELECT * FROM Project_GreatPersonPoints WHERE ProjectType = (SELECT ProjectType FROM Project_GreatPersonPoints
	WHERE ProjectType IN ('PROJECT_ENHANCE_DISTRICT_THEATER', 'PROJECT_ENHANCE_DISTRICT_CAMPUS',
	                      'PROJECT_ENHANCE_DISTRICT_HOLY_SITE', 'PROJECT_ENHANCE_DISTRICT_COMMERCIAL_HUB')
	ORDER BY (ProjectType = 'PROJECT_ENHANCE_DISTRICT_THEATER') DESC, ProjectType LIMIT 1) LIMIT 1;
UPDATE HSA_TmpProjectGPP SET ProjectType = 'PROJECT_HONGSHAN_FIREWORKS', GreatPersonClassType = 'GREAT_PERSON_CLASS_ENGINEER',
	Points = MAX(1, CAST(ROUND(Points * 2.0 / 3) AS INTEGER));
INSERT INTO Project_GreatPersonPoints SELECT * FROM HSA_TmpProjectGPP
	WHERE EXISTS (SELECT 1 FROM Projects WHERE ProjectType = 'PROJECT_HONGSHAN_FIREWORKS');
DROP TABLE HSA_TmpProjectGPP;
