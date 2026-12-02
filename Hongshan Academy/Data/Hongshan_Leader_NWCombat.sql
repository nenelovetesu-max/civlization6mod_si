-- 山河为墨: a unit that earned a natural wonder's ability gets the numerical part of it once more
-- while Si owns that natural wonder (Scripts/Hongshan_Gameplay.lua switches the copies on and off).
-- Pairs (natural wonder, ability), passed to the script as GlobalParameters HSA_NWABILITY_<ability>
-- (comma-separated natural wonders):
--   the Matterhorn's Alpine Training and the Giant's Causeway's Spear of Fionn, and any ability the
--   database grants through a requirement on a natural wonder feature (other mods included).
-- Copied: the ability's modifiers of combat strength, movement or healing with a numeric Amount.
-- Their requirements (Hills for Alpine Training) and combat preview strings are kept.
CREATE TEMP TABLE HSA_NWAbilities (
    FeatureType TEXT NOT NULL,
    AbilityType TEXT NOT NULL,
    PRIMARY KEY (FeatureType, AbilityType)
);

INSERT OR IGNORE INTO HSA_NWAbilities (FeatureType, AbilityType)
SELECT k.FeatureType, k.AbilityType
FROM (SELECT 'FEATURE_MATTERHORN' AS FeatureType, 'ABILITY_ALPINE_TRAINING' AS AbilityType
      UNION ALL SELECT 'FEATURE_GIANTS_CAUSEWAY', 'ABILITY_SPEAR_OF_FIONN') k
WHERE EXISTS (SELECT 1 FROM Features f WHERE f.FeatureType = k.FeatureType)
  AND EXISTS (SELECT 1 FROM UnitAbilities u WHERE u.UnitAbilityType = k.AbilityType);

INSERT OR IGNORE INTO HSA_NWAbilities (FeatureType, AbilityType)
SELECT DISTINCT f.FeatureType, ab.Value
FROM ModifierArguments ab
JOIN Modifiers m ON m.ModifierId = ab.ModifierId
JOIN RequirementSetRequirements rsr
  ON rsr.RequirementSetId = m.SubjectRequirementSetId OR rsr.RequirementSetId = m.OwnerRequirementSetId
JOIN Requirements r ON r.RequirementId = rsr.RequirementId AND COALESCE(r.Inverse, 0) = 0
JOIN RequirementArguments ra ON ra.RequirementId = r.RequirementId AND ra.Name = 'FeatureType'
JOIN Features f ON f.FeatureType = ra.Value AND f.NaturalWonder = 1
JOIN UnitAbilities u ON u.UnitAbilityType = ab.Value
WHERE ab.Name = 'AbilityType' AND ab.Value NOT LIKE 'HSA_%';

-- one level of nesting: a requirement "requirement set is met" whose set names the wonder
INSERT OR IGNORE INTO HSA_NWAbilities (FeatureType, AbilityType)
SELECT DISTINCT f.FeatureType, ab.Value
FROM ModifierArguments ab
JOIN Modifiers m ON m.ModifierId = ab.ModifierId
JOIN RequirementSetRequirements rsr
  ON rsr.RequirementSetId = m.SubjectRequirementSetId OR rsr.RequirementSetId = m.OwnerRequirementSetId
JOIN Requirements r ON r.RequirementId = rsr.RequirementId AND COALESCE(r.Inverse, 0) = 0
JOIN RequirementArguments rs ON rs.RequirementId = r.RequirementId AND rs.Name = 'RequirementSetId'
JOIN RequirementSetRequirements inner_rsr ON inner_rsr.RequirementSetId = rs.Value
JOIN Requirements r2 ON r2.RequirementId = inner_rsr.RequirementId AND COALESCE(r2.Inverse, 0) = 0
JOIN RequirementArguments ra ON ra.RequirementId = r2.RequirementId AND ra.Name = 'FeatureType'
JOIN Features f ON f.FeatureType = ra.Value AND f.NaturalWonder = 1
JOIN UnitAbilities u ON u.UnitAbilityType = ab.Value
WHERE ab.Name = 'AbilityType' AND ab.Value NOT LIKE 'HSA_%';

CREATE TEMP TABLE HSA_NWCombat AS
SELECT DISTINCT ua.UnitAbilityType AS AbilityType, m.ModifierId
FROM UnitAbilityModifiers ua
JOIN Modifiers m ON m.ModifierId = ua.ModifierId
JOIN ModifierArguments a ON a.ModifierId = m.ModifierId AND a.Name = 'Amount'
LEFT JOIN DynamicModifiers dm ON dm.ModifierType = m.ModifierType
WHERE ua.UnitAbilityType IN (SELECT AbilityType FROM HSA_NWAbilities)
  AND CAST(a.Value AS REAL) <> 0
  AND (m.ModifierType LIKE '%COMBAT_STRENGTH%' OR COALESCE(dm.EffectType, '') LIKE '%COMBAT_STRENGTH%'
       OR COALESCE(dm.EffectType, '') = 'EFFECT_ADJUST_UNIT_STRENGTH'
       OR m.ModifierType LIKE '%MOVEMENT%' OR COALESCE(dm.EffectType, '') LIKE '%MOVEMENT%'
       OR m.ModifierType LIKE '%HEAL%' OR COALESCE(dm.EffectType, '') LIKE '%HEAL%');

-- abilities with nothing numerical to copy are not listed for the script
DELETE FROM HSA_NWAbilities WHERE AbilityType NOT IN (SELECT AbilityType FROM HSA_NWCombat);

INSERT OR IGNORE INTO Types (Type, Kind)
SELECT DISTINCT 'HSA_' || AbilityType, 'KIND_ABILITY' FROM HSA_NWCombat;
INSERT OR IGNORE INTO UnitAbilities (UnitAbilityType, Name, Description, Inactive, Permanent)
SELECT DISTINCT 'HSA_' || AbilityType,
    'LOC_HSA_NW_COMBAT_NAME', 'LOC_HSA_NW_COMBAT_DESCRIPTION', 1, 0 FROM HSA_NWCombat;
INSERT OR IGNORE INTO TypeTags (Type, Tag)
SELECT DISTINCT 'HSA_' || c.AbilityType, t.Tag
FROM HSA_NWCombat c JOIN TypeTags t ON t.Type = c.AbilityType;

CREATE TEMP TABLE HSA_NWCombatMods AS
SELECT * FROM Modifiers WHERE ModifierId IN (SELECT ModifierId FROM HSA_NWCombat);
UPDATE HSA_NWCombatMods SET ModifierId = 'HSA_NWC_' || ModifierId, Permanent = 0;
INSERT OR IGNORE INTO Modifiers SELECT * FROM HSA_NWCombatMods;
DROP TABLE HSA_NWCombatMods;

CREATE TEMP TABLE HSA_NWCombatArgs AS
SELECT * FROM ModifierArguments WHERE ModifierId IN (SELECT ModifierId FROM HSA_NWCombat);
UPDATE HSA_NWCombatArgs SET ModifierId = 'HSA_NWC_' || ModifierId;
INSERT OR IGNORE INTO ModifierArguments SELECT * FROM HSA_NWCombatArgs;
DROP TABLE HSA_NWCombatArgs;

-- the combat preview lists the copy under the same text as the original
CREATE TEMP TABLE HSA_NWCombatStrings AS
SELECT * FROM ModifierStrings WHERE ModifierId IN (SELECT ModifierId FROM HSA_NWCombat);
UPDATE HSA_NWCombatStrings SET ModifierId = 'HSA_NWC_' || ModifierId;
INSERT OR IGNORE INTO ModifierStrings SELECT * FROM HSA_NWCombatStrings;
DROP TABLE HSA_NWCombatStrings;

INSERT OR IGNORE INTO UnitAbilityModifiers (UnitAbilityType, ModifierId)
SELECT 'HSA_' || AbilityType, 'HSA_NWC_' || ModifierId FROM HSA_NWCombat;
DROP TABLE HSA_NWCombat;

INSERT OR REPLACE INTO GlobalParameters (Name, Value)
SELECT 'HSA_NWABILITY_' || AbilityType, group_concat(FeatureType, ',')
FROM HSA_NWAbilities GROUP BY AbilityType;
DROP TABLE HSA_NWAbilities;
