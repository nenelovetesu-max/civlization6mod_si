-- 宏山科学院 · 祀 (Hongshan Academy - Si) v0.4.5
-- 山河为墨: wonders count twice - their Great Work slots once more

INSERT INTO Modifiers (ModifierId, ModifierType)
	SELECT 'HSA_W2S_' || g.BuildingType || '_' || g.GreatWorkSlotType, 'MODIFIER_PLAYER_CITIES_ADJUST_EXTRA_GREAT_WORK_SLOTS'
	FROM Building_GreatWorks g JOIN Buildings b ON b.BuildingType = g.BuildingType WHERE b.IsWonder = 1 AND g.NumSlots > 0;
INSERT INTO ModifierArguments (ModifierId, Name, Value)
	SELECT 'HSA_W2S_' || g.BuildingType || '_' || g.GreatWorkSlotType, 'BuildingType', g.BuildingType
	FROM Building_GreatWorks g JOIN Buildings b ON b.BuildingType = g.BuildingType WHERE b.IsWonder = 1 AND g.NumSlots > 0;
INSERT INTO ModifierArguments (ModifierId, Name, Value)
	SELECT 'HSA_W2S_' || g.BuildingType || '_' || g.GreatWorkSlotType, 'GreatWorkSlotType', g.GreatWorkSlotType
	FROM Building_GreatWorks g JOIN Buildings b ON b.BuildingType = g.BuildingType WHERE b.IsWonder = 1 AND g.NumSlots > 0;
INSERT INTO ModifierArguments (ModifierId, Name, Value)
	SELECT 'HSA_W2S_' || g.BuildingType || '_' || g.GreatWorkSlotType, 'Amount', g.NumSlots
	FROM Building_GreatWorks g JOIN Buildings b ON b.BuildingType = g.BuildingType WHERE b.IsWonder = 1 AND g.NumSlots > 0;
INSERT INTO TraitModifiers (TraitType, ModifierId)
	SELECT 'TRAIT_LEADER_HONGSHAN_SI', 'HSA_W2S_' || g.BuildingType || '_' || g.GreatWorkSlotType
	FROM Building_GreatWorks g JOIN Buildings b ON b.BuildingType = g.BuildingType WHERE b.IsWonder = 1 AND g.NumSlots > 0;
