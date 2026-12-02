-- 宏山科学院 · 祀 (Hongshan Academy - Si) v0.4.5
-- 山河为墨: wonders count twice - their own yields once more (on the wonder itself)

INSERT INTO Modifiers (ModifierId, ModifierType)
	SELECT 'HSA_W2Y_' || y.BuildingType || '_' || y.YieldType, 'MODIFIER_PLAYER_CITIES_ADJUST_BUILDING_YIELD_CHANGE'
	FROM Building_YieldChanges y JOIN Buildings b ON b.BuildingType = y.BuildingType WHERE b.IsWonder = 1 AND y.YieldChange <> 0;
INSERT INTO ModifierArguments (ModifierId, Name, Value)
	SELECT 'HSA_W2Y_' || y.BuildingType || '_' || y.YieldType, 'BuildingType', y.BuildingType
	FROM Building_YieldChanges y JOIN Buildings b ON b.BuildingType = y.BuildingType WHERE b.IsWonder = 1 AND y.YieldChange <> 0;
INSERT INTO ModifierArguments (ModifierId, Name, Value)
	SELECT 'HSA_W2Y_' || y.BuildingType || '_' || y.YieldType, 'YieldType', y.YieldType
	FROM Building_YieldChanges y JOIN Buildings b ON b.BuildingType = y.BuildingType WHERE b.IsWonder = 1 AND y.YieldChange <> 0;
INSERT INTO ModifierArguments (ModifierId, Name, Value)
	SELECT 'HSA_W2Y_' || y.BuildingType || '_' || y.YieldType, 'Amount', y.YieldChange
	FROM Building_YieldChanges y JOIN Buildings b ON b.BuildingType = y.BuildingType WHERE b.IsWonder = 1 AND y.YieldChange <> 0;
INSERT INTO TraitModifiers (TraitType, ModifierId)
	SELECT 'TRAIT_LEADER_HONGSHAN_SI', 'HSA_W2Y_' || y.BuildingType || '_' || y.YieldType
	FROM Building_YieldChanges y JOIN Buildings b ON b.BuildingType = y.BuildingType WHERE b.IsWonder = 1 AND y.YieldChange <> 0;
