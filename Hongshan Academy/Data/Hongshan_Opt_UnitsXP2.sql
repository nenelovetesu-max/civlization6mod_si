-- 宏山科学院 · 祀 (Hongshan Academy - Si) v0.4.5
-- Optional: copy any Gathering Storm unit extras the Warrior has (usually none).
CREATE TEMPORARY TABLE HSA_TmpUnitsXP2 AS
	SELECT * FROM Units_XP2 WHERE UnitType = 'UNIT_WARRIOR';
UPDATE HSA_TmpUnitsXP2 SET UnitType = 'UNIT_HONGSHAN_MOLIANG';
INSERT INTO Units_XP2 SELECT * FROM HSA_TmpUnitsXP2
	WHERE EXISTS (SELECT 1 FROM Units WHERE UnitType = 'UNIT_HONGSHAN_MOLIANG');
DROP TABLE HSA_TmpUnitsXP2;
