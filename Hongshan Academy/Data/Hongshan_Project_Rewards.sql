-- 宏山科学院 · 祀 (Hongshan Academy - Si) v0.4.5
-- 烟火生缘 completion: Great Person points of every class earned with points (通用伟人点数),
-- each 2/3 of what a base district project gives in its own class (same growth over the game).
-- Gran Colombia's Comandante Generals come with new eras, not points, so that class is left out.
-- (+1 population on completion and the food while it runs come from the Lua script.)

INSERT INTO Project_GreatPersonPoints (ProjectType, GreatPersonClassType, Points, PointProgressionModel, PointProgressionParam1)
	SELECT 'PROJECT_HONGSHAN_FIREWORKS', g.GreatPersonClassType, MAX(1, CAST(ROUND(t.Points * 2.0 / 3) AS INTEGER)),
		t.PointProgressionModel, t.PointProgressionParam1
	FROM (SELECT Points, PointProgressionModel, PointProgressionParam1 FROM Project_GreatPersonPoints
		WHERE ProjectType IN ('PROJECT_ENHANCE_DISTRICT_THEATER', 'PROJECT_ENHANCE_DISTRICT_CAMPUS',
		                      'PROJECT_ENHANCE_DISTRICT_HOLY_SITE', 'PROJECT_ENHANCE_DISTRICT_COMMERCIAL_HUB')
		ORDER BY (ProjectType = 'PROJECT_ENHANCE_DISTRICT_THEATER') DESC, ProjectType LIMIT 1) t
	JOIN GreatPersonClasses g ON g.GreatPersonClassType IN ('GREAT_PERSON_CLASS_ADMIRAL', 'GREAT_PERSON_CLASS_ARTIST',
		'GREAT_PERSON_CLASS_ENGINEER', 'GREAT_PERSON_CLASS_GENERAL', 'GREAT_PERSON_CLASS_MERCHANT', 'GREAT_PERSON_CLASS_MUSICIAN',
		'GREAT_PERSON_CLASS_PROPHET', 'GREAT_PERSON_CLASS_SCIENTIST', 'GREAT_PERSON_CLASS_WRITER')
	WHERE EXISTS (SELECT 1 FROM Projects WHERE ProjectType = 'PROJECT_HONGSHAN_FIREWORKS');
