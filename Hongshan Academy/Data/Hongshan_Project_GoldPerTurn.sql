-- 宏山科学院 · 祀 (Hongshan Academy - Si) v0.4.5
-- 烟火生缘: while it runs, gold every turn = 50% of the city's production (modinfo 82; 20% before)
-- (the same per-turn conversion the base district projects use).
INSERT INTO Project_YieldConversions (ProjectType, YieldType, PercentOfProductionRate)
	SELECT 'PROJECT_HONGSHAN_FIREWORKS', 'YIELD_GOLD', 50
	WHERE EXISTS (SELECT 1 FROM Projects WHERE ProjectType = 'PROJECT_HONGSHAN_FIREWORKS');
