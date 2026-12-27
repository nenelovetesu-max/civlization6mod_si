-- 宏山科学院 · 祀 (Hongshan Academy - Si) v0.4.5
-- 烟火生缘 needs a 缘缘庄. Base cost 50 (75 until modinfo 120) and game-progress factor 1500 in all rulesets.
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
	Cost           = 50,
	CostProgressionModel = 'COST_PROGRESSION_GAME_PROGRESS',
	CostProgressionParam1 = 1500;
INSERT INTO Projects SELECT * FROM HSA_TmpProjects
	WHERE EXISTS (SELECT 1 FROM Districts WHERE DistrictType = 'DISTRICT_HONGSHAN_YUANYUAN');
DROP TABLE HSA_TmpProjects;

-- Dynamic awards use the stock free-point effect, in reusable powers of two.
-- RunOnce and Permanent match Alfred Nobel. Each attachment funds a new award.
WITH RECURSIVE Bits(n) AS (VALUES (0) UNION ALL SELECT n + 1 FROM Bits WHERE n < 22),
    Directions(Prefix, Sign) AS (VALUES ('HSA_FREE_GPP_', 1), ('HSA_SPENT_GPP_', -1))
INSERT OR IGNORE INTO Modifiers (ModifierId, ModifierType, RunOnce, Permanent, Repeatable)
SELECT Prefix || n, 'MODIFIER_PLAYER_ADJUST_FREE_GREAT_PERSON_POINTS', 1, 1, 1
FROM Bits CROSS JOIN Directions
WHERE EXISTS (
    SELECT 1 FROM DynamicModifiers WHERE ModifierType = 'MODIFIER_PLAYER_ADJUST_FREE_GREAT_PERSON_POINTS'
);

WITH RECURSIVE Bits(n) AS (VALUES (0) UNION ALL SELECT n + 1 FROM Bits WHERE n < 22),
    Directions(Prefix, Sign) AS (VALUES ('HSA_FREE_GPP_', 1), ('HSA_SPENT_GPP_', -1))
INSERT OR IGNORE INTO ModifierArguments (ModifierId, Name, Value)
SELECT ModifierId, 'Amount', Sign * (1 << n)
FROM Bits CROSS JOIN Directions JOIN Modifiers ON ModifierId = Prefix || n;
