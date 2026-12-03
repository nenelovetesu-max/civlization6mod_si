-- AI 祀 trains 墨魉 more often (2026-12-03).
-- System 'Units' is the AI's preference among units when a city picks one to build.
-- Firaxis gives a favoured unit Value 1 (every major civ's Settlers, Victoria's Military
-- Engineers); 20 is the largest Units value in the game database with the current mod set.
-- The cost still rises by 60 for every 墨魉 trained or bought and each costs 5 gold a turn,
-- which keeps the AI from building nothing else.
-- AiLists.LeaderType stores TRAIT_* names (see Hongshan_AI_War.sql).
INSERT OR REPLACE INTO AiListTypes (ListType) VALUES
    ('HSA_SI_MOLIANG_UNITS');

INSERT OR REPLACE INTO AiLists (ListType, LeaderType, System) VALUES
    ('HSA_SI_MOLIANG_UNITS', 'TRAIT_LEADER_HONGSHAN_SI', 'Units');

INSERT OR REPLACE INTO AiFavoredItems (ListType, Item, Favored, Value) VALUES
    ('HSA_SI_MOLIANG_UNITS', 'UNIT_HONGSHAN_MOLIANG', 1, 20);
