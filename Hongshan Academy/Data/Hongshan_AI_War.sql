-- Lower Si's willingness to start wars.
-- Mirrors Gandhi's TRAIT_AGENDA_PEACEKEEPER / PeacekeeperWarLimits.
-- Notes from the design pass:
--   * AiLists.LeaderType actually stores TRAIT_* names, not LEADER_*.
--   * Favored = 0 means "not inclined"; Value stays 0.
--   * This does NOT touch friendship / alliance / denounce.
INSERT OR REPLACE INTO AiListTypes (ListType) VALUES
    ('HSA_SI_WAR_LIMITS');

INSERT OR REPLACE INTO AiLists (ListType, LeaderType, System) VALUES
    ('HSA_SI_WAR_LIMITS', 'TRAIT_LEADER_HONGSHAN_SI', 'DiplomaticActions');

INSERT OR REPLACE INTO AiFavoredItems (ListType, Item, Favored, Value) VALUES
    ('HSA_SI_WAR_LIMITS', 'DIPLOACTION_DECLARE_SURPRISE_WAR',   0, 0),
    ('HSA_SI_WAR_LIMITS', 'DIPLOACTION_DECLARE_FORMAL_WAR',     0, 0),
    ('HSA_SI_WAR_LIMITS', 'DIPLOACTION_DECLARE_WAR_MINOR_CIV',  0, 0);
