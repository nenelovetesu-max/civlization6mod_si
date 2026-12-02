-- 宏山科学院 · 祀 (Hongshan Academy - Si) v0.4.5
-- 缘缘庄: +1 housing per adjacent mountain, +2 per adjacent wonder tile (natural wonder tiles
-- and finished world wonders).
-- The Lua script adds this up for every finished 缘缘庄 in a city and writes it as
-- 6 bit properties HSA_HOUSE_B0 .. _B5 on the city-centre plot.

INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES
	('HSA_RS_HSA_HOUSE_B0', 'REQUIREMENTSET_TEST_ALL');
INSERT INTO Requirements (RequirementId, RequirementType) VALUES
	('HSA_REQ_HSA_HOUSE_B0', 'REQUIREMENT_PLOT_PROPERTY_MATCHES');
INSERT INTO RequirementArguments (RequirementId, Name, Value) VALUES
	('HSA_REQ_HSA_HOUSE_B0', 'PropertyName', 'HSA_HOUSE_B0'),
	('HSA_REQ_HSA_HOUSE_B0', 'PropertyMinimum', 1);
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES
	('HSA_RS_HSA_HOUSE_B0', 'HSA_REQ_HSA_HOUSE_B0');
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES
	('HSA_RS_HSA_HOUSE_B1', 'REQUIREMENTSET_TEST_ALL');
INSERT INTO Requirements (RequirementId, RequirementType) VALUES
	('HSA_REQ_HSA_HOUSE_B1', 'REQUIREMENT_PLOT_PROPERTY_MATCHES');
INSERT INTO RequirementArguments (RequirementId, Name, Value) VALUES
	('HSA_REQ_HSA_HOUSE_B1', 'PropertyName', 'HSA_HOUSE_B1'),
	('HSA_REQ_HSA_HOUSE_B1', 'PropertyMinimum', 1);
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES
	('HSA_RS_HSA_HOUSE_B1', 'HSA_REQ_HSA_HOUSE_B1');
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES
	('HSA_RS_HSA_HOUSE_B2', 'REQUIREMENTSET_TEST_ALL');
INSERT INTO Requirements (RequirementId, RequirementType) VALUES
	('HSA_REQ_HSA_HOUSE_B2', 'REQUIREMENT_PLOT_PROPERTY_MATCHES');
INSERT INTO RequirementArguments (RequirementId, Name, Value) VALUES
	('HSA_REQ_HSA_HOUSE_B2', 'PropertyName', 'HSA_HOUSE_B2'),
	('HSA_REQ_HSA_HOUSE_B2', 'PropertyMinimum', 1);
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES
	('HSA_RS_HSA_HOUSE_B2', 'HSA_REQ_HSA_HOUSE_B2');
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES
	('HSA_RS_HSA_HOUSE_B3', 'REQUIREMENTSET_TEST_ALL');
INSERT INTO Requirements (RequirementId, RequirementType) VALUES
	('HSA_REQ_HSA_HOUSE_B3', 'REQUIREMENT_PLOT_PROPERTY_MATCHES');
INSERT INTO RequirementArguments (RequirementId, Name, Value) VALUES
	('HSA_REQ_HSA_HOUSE_B3', 'PropertyName', 'HSA_HOUSE_B3'),
	('HSA_REQ_HSA_HOUSE_B3', 'PropertyMinimum', 1);
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES
	('HSA_RS_HSA_HOUSE_B3', 'HSA_REQ_HSA_HOUSE_B3');
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES
	('HSA_RS_HSA_HOUSE_B4', 'REQUIREMENTSET_TEST_ALL');
INSERT INTO Requirements (RequirementId, RequirementType) VALUES
	('HSA_REQ_HSA_HOUSE_B4', 'REQUIREMENT_PLOT_PROPERTY_MATCHES');
INSERT INTO RequirementArguments (RequirementId, Name, Value) VALUES
	('HSA_REQ_HSA_HOUSE_B4', 'PropertyName', 'HSA_HOUSE_B4'),
	('HSA_REQ_HSA_HOUSE_B4', 'PropertyMinimum', 1);
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES
	('HSA_RS_HSA_HOUSE_B4', 'HSA_REQ_HSA_HOUSE_B4');
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES
	('HSA_RS_HSA_HOUSE_B5', 'REQUIREMENTSET_TEST_ALL');
INSERT INTO Requirements (RequirementId, RequirementType) VALUES
	('HSA_REQ_HSA_HOUSE_B5', 'REQUIREMENT_PLOT_PROPERTY_MATCHES');
INSERT INTO RequirementArguments (RequirementId, Name, Value) VALUES
	('HSA_REQ_HSA_HOUSE_B5', 'PropertyName', 'HSA_HOUSE_B5'),
	('HSA_REQ_HSA_HOUSE_B5', 'PropertyMinimum', 1);
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES
	('HSA_RS_HSA_HOUSE_B5', 'HSA_REQ_HSA_HOUSE_B5');

INSERT INTO Modifiers (ModifierId, ModifierType, SubjectRequirementSetId) VALUES
	('HSA_MOD_HSA_HOUSE_B0', 'MODIFIER_PLAYER_CITIES_ADJUST_POLICY_HOUSING', 'HSA_RS_HSA_HOUSE_B0'),
	('HSA_MOD_HSA_HOUSE_B1', 'MODIFIER_PLAYER_CITIES_ADJUST_POLICY_HOUSING', 'HSA_RS_HSA_HOUSE_B1'),
	('HSA_MOD_HSA_HOUSE_B2', 'MODIFIER_PLAYER_CITIES_ADJUST_POLICY_HOUSING', 'HSA_RS_HSA_HOUSE_B2'),
	('HSA_MOD_HSA_HOUSE_B3', 'MODIFIER_PLAYER_CITIES_ADJUST_POLICY_HOUSING', 'HSA_RS_HSA_HOUSE_B3'),
	('HSA_MOD_HSA_HOUSE_B4', 'MODIFIER_PLAYER_CITIES_ADJUST_POLICY_HOUSING', 'HSA_RS_HSA_HOUSE_B4'),
	('HSA_MOD_HSA_HOUSE_B5', 'MODIFIER_PLAYER_CITIES_ADJUST_POLICY_HOUSING', 'HSA_RS_HSA_HOUSE_B5');
INSERT INTO ModifierArguments (ModifierId, Name, Value) VALUES
	('HSA_MOD_HSA_HOUSE_B0', 'Amount', 1),
	('HSA_MOD_HSA_HOUSE_B1', 'Amount', 2),
	('HSA_MOD_HSA_HOUSE_B2', 'Amount', 4),
	('HSA_MOD_HSA_HOUSE_B3', 'Amount', 8),
	('HSA_MOD_HSA_HOUSE_B4', 'Amount', 16),
	('HSA_MOD_HSA_HOUSE_B5', 'Amount', 32);
INSERT INTO TraitModifiers (TraitType, ModifierId) VALUES
	('TRAIT_CIVILIZATION_DISTRICT_HONGSHAN_YUANYUAN', 'HSA_MOD_HSA_HOUSE_B0'),
	('TRAIT_CIVILIZATION_DISTRICT_HONGSHAN_YUANYUAN', 'HSA_MOD_HSA_HOUSE_B1'),
	('TRAIT_CIVILIZATION_DISTRICT_HONGSHAN_YUANYUAN', 'HSA_MOD_HSA_HOUSE_B2'),
	('TRAIT_CIVILIZATION_DISTRICT_HONGSHAN_YUANYUAN', 'HSA_MOD_HSA_HOUSE_B3'),
	('TRAIT_CIVILIZATION_DISTRICT_HONGSHAN_YUANYUAN', 'HSA_MOD_HSA_HOUSE_B4'),
	('TRAIT_CIVILIZATION_DISTRICT_HONGSHAN_YUANYUAN', 'HSA_MOD_HSA_HOUSE_B5');

-- One amenity to the host city per completed Yuanyuan Manor.
CREATE TEMPORARY TABLE HSA_YuanyuanAmenities AS
WITH RECURSIVE Bits(Bit, Amount) AS (VALUES(0, 1) UNION ALL SELECT Bit+1, Amount*2 FROM Bits WHERE Bit<5)
SELECT 'HSA_YYZ_AMENITY_B'||Bit AS Id, Amount FROM Bits;
INSERT INTO RequirementSets (RequirementSetId,RequirementSetType)
SELECT 'HSA_RS_'||Id, 'REQUIREMENTSET_TEST_ALL' FROM HSA_YuanyuanAmenities;
INSERT INTO Requirements (RequirementId,RequirementType)
SELECT 'HSA_REQ_'||Id, 'REQUIREMENT_PLOT_PROPERTY_MATCHES' FROM HSA_YuanyuanAmenities;
INSERT INTO RequirementArguments (RequirementId,Name,Value)
SELECT 'HSA_REQ_'||Id, 'PropertyName', Id FROM HSA_YuanyuanAmenities
UNION ALL SELECT 'HSA_REQ_'||Id, 'PropertyMinimum', 1 FROM HSA_YuanyuanAmenities;
INSERT INTO RequirementSetRequirements (RequirementSetId,RequirementId)
SELECT 'HSA_RS_'||Id, 'HSA_REQ_'||Id FROM HSA_YuanyuanAmenities;
INSERT INTO Modifiers (ModifierId,ModifierType,SubjectRequirementSetId)
SELECT Id, 'MODIFIER_PLAYER_CITIES_ADJUST_POLICY_AMENITY','HSA_RS_'||Id FROM HSA_YuanyuanAmenities;
INSERT INTO ModifierArguments (ModifierId,Name,Value) SELECT Id,'Amount',Amount FROM HSA_YuanyuanAmenities;
INSERT INTO TraitModifiers (TraitType,ModifierId)
SELECT 'TRAIT_CIVILIZATION_DISTRICT_HONGSHAN_YUANYUAN',Id FROM HSA_YuanyuanAmenities;
DROP TABLE HSA_YuanyuanAmenities;
