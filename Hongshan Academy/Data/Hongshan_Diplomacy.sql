-- 宏山科学院 · 祀 (Hongshan Academy - Si) v0.4.5
-- Static diplomacy scene: LeaderScene renders the portrait separately in front of the courtyard.
INSERT INTO DiplomacyInfo (Type, BackgroundImage) VALUES
	('LEADER_HONGSHAN_SI', 'LEADER_HONGSHAN_SI_DIPLO.dds');

-- The human confirms even a one-sided gift in the deal UI. Use the
-- initiating player's acceptance line while preserving each mood's animation.
INSERT INTO DiplomacyStatements
    (Type, SubType, Initiator, Leader, Mood, StatementText, LeaderAnimation, Selections)
SELECT Type, SubType, Initiator, 'LEADER_HONGSHAN_SI', Mood,
       'LOC_DIPLO_MAKE_DEAL_AI_ACCEPT_DEAL_$(LEADER)_$(MOOD)', LeaderAnimation, Selections
FROM DiplomacyStatements
WHERE Type = 'MAKE_DEAL' AND SubType = 'HUMAN_ACCEPT_DEAL'
  AND Initiator = 'HUMAN' AND Leader = 'ANY';
