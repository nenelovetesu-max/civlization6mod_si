-- Keep the ability ID used by existing saves. Grinding Ink grants the tooltip.
-- The manual operation spends HSA_CHARGES, independently of civilian Builder charges.
-- v0.6.32-fix44: one charge = 10% of the wonder's original cost (before our discount); was 5% of the discounted cost (v0.5.8)
INSERT INTO GlobalParameters (Name, Value) VALUES ('HSA_MOLIANG_RUSH_PERCENT', 10);
INSERT INTO Types (Type, Kind) VALUES ('ABILITY_HONGSHAN_MOLIANG_WONDER', 'KIND_ABILITY');
INSERT INTO UnitAbilities (UnitAbilityType, Name, Description, Inactive) VALUES
    ('ABILITY_HONGSHAN_MOLIANG_WONDER', 'LOC_HSA_UI_RUSH', 'LOC_ABILITY_HONGSHAN_MOLIANG_WONDER_DESCRIPTION', 1);
INSERT INTO TypeTags (Type, Tag) VALUES ('ABILITY_HONGSHAN_MOLIANG_WONDER', 'CLASS_HONGSHAN_MOLIANG');

INSERT INTO Types (Type, Kind) VALUES ('ABILITY_HONGSHAN_MOLIANG_SIGNOFF', 'KIND_ABILITY');
INSERT INTO UnitAbilities (UnitAbilityType, Name, Description, Inactive) VALUES
    ('ABILITY_HONGSHAN_MOLIANG_SIGNOFF', 'LOC_HSA_SIGNOFF_NAME', 'LOC_ABILITY_HONGSHAN_MOLIANG_SIGNOFF_DESCRIPTION', 0);
INSERT INTO TypeTags (Type, Tag) VALUES ('ABILITY_HONGSHAN_MOLIANG_SIGNOFF', 'CLASS_HONGSHAN_MOLIANG');
