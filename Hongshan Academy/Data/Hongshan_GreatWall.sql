-- 宏山科学院 · 祀 (Hongshan Academy - Si) v0.4.5
-- Unique improvement: the Great Wall, shared with China (whatever trait the improvement uses).
INSERT INTO CivilizationTraits (CivilizationType, TraitType)
	SELECT 'CIVILIZATION_HONGSHAN_ACADEMY', TraitType FROM Improvements
	WHERE ImprovementType = 'IMPROVEMENT_GREAT_WALL' AND TraitType IS NOT NULL;
