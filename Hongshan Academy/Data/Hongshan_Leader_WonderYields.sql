-- 宏山科学院 · 祀 (Hongshan Academy - Si) v0.4.5
-- 山河为墨: every completed world wonder grants its city +1 of each standard yield.
-- HSA_SI_WONDER_YIELD_* were trait modifiers until modinfo 81 and stay defined with Amount 0 and
-- without a TraitModifiers row, so the instances older saves carry resolve to zero (a trait row
-- added later is not attached to a save that already exists). The +1 comes from the
-- HSA_ATT_SI_WONDER_YIELD_* copies below, which the gameplay script attaches once per player
-- (AttachScriptModifiers): one copy in new games and in saves from every older version (modinfo 97).
INSERT INTO Types (Type, Kind) VALUES
	('MODIFIER_HSA_PLAYER_CITIES_ADJUST_WONDER_YIELD_CHANGE', 'KIND_MODIFIER');
INSERT INTO DynamicModifiers (ModifierType, CollectionType, EffectType) VALUES
	('MODIFIER_HSA_PLAYER_CITIES_ADJUST_WONDER_YIELD_CHANGE', 'COLLECTION_PLAYER_CITIES', 'EFFECT_ADJUST_WONDER_YIELD_CHANGE');
INSERT INTO Modifiers (ModifierId, ModifierType, SubjectRequirementSetId) VALUES
	('HSA_SI_WONDER_YIELD_FOOD', 'MODIFIER_HSA_PLAYER_CITIES_ADJUST_WONDER_YIELD_CHANGE', NULL),
	('HSA_SI_WONDER_YIELD_PRODUCTION', 'MODIFIER_HSA_PLAYER_CITIES_ADJUST_WONDER_YIELD_CHANGE', NULL),
	('HSA_SI_WONDER_YIELD_GOLD', 'MODIFIER_HSA_PLAYER_CITIES_ADJUST_WONDER_YIELD_CHANGE', NULL),
	('HSA_SI_WONDER_YIELD_SCIENCE', 'MODIFIER_HSA_PLAYER_CITIES_ADJUST_WONDER_YIELD_CHANGE', NULL),
	('HSA_SI_WONDER_YIELD_CULTURE', 'MODIFIER_HSA_PLAYER_CITIES_ADJUST_WONDER_YIELD_CHANGE', NULL),
	('HSA_SI_WONDER_YIELD_FAITH', 'MODIFIER_HSA_PLAYER_CITIES_ADJUST_WONDER_YIELD_CHANGE', NULL);
INSERT INTO ModifierArguments (ModifierId, Name, Value) VALUES
	('HSA_SI_WONDER_YIELD_FOOD', 'YieldType', 'YIELD_FOOD'),
	('HSA_SI_WONDER_YIELD_FOOD', 'Amount', 0),
	('HSA_SI_WONDER_YIELD_PRODUCTION', 'YieldType', 'YIELD_PRODUCTION'),
	('HSA_SI_WONDER_YIELD_PRODUCTION', 'Amount', 0),
	('HSA_SI_WONDER_YIELD_GOLD', 'YieldType', 'YIELD_GOLD'),
	('HSA_SI_WONDER_YIELD_GOLD', 'Amount', 0),
	('HSA_SI_WONDER_YIELD_SCIENCE', 'YieldType', 'YIELD_SCIENCE'),
	('HSA_SI_WONDER_YIELD_SCIENCE', 'Amount', 0),
	('HSA_SI_WONDER_YIELD_CULTURE', 'YieldType', 'YIELD_CULTURE'),
	('HSA_SI_WONDER_YIELD_CULTURE', 'Amount', 0),
	('HSA_SI_WONDER_YIELD_FAITH', 'YieldType', 'YIELD_FAITH'),
	('HSA_SI_WONDER_YIELD_FAITH', 'Amount', 0);
INSERT INTO Modifiers (ModifierId, ModifierType, SubjectRequirementSetId)
SELECT 'HSA_ATT_SI_WONDER_YIELD_' || substr(ModifierId, 21), ModifierType, NULL
FROM Modifiers WHERE ModifierId GLOB 'HSA_SI_WONDER_YIELD_*';
INSERT INTO ModifierArguments (ModifierId, Name, Value)
SELECT 'HSA_ATT_SI_WONDER_YIELD_' || substr(ModifierId, 21), Name, CASE WHEN Name = 'Amount' THEN 1 ELSE Value END
FROM ModifierArguments WHERE ModifierId GLOB 'HSA_SI_WONDER_YIELD_*';
