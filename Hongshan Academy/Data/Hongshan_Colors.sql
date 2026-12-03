-- Colours (loaded with UpdateColors, Gathering Storm jersey format)
-- 2026-12-03: taken from an autumn landscape the user picked (red maples, white cliffs and mist).
-- Primary = the civ icon's background, city banners and borders: maple red. Secondary = the
-- emblem: mist white. The alternates, used when another player's colours are too close, keep to
-- the same picture: mist white with a maple emblem, dark branch brown with autumn orange, and
-- amber with dark branch brown.
INSERT INTO Colors (Type, Color) VALUES
	('COLOR_PLAYER_HONGSHAN_PRIMARY',        '184, 74, 46, 255'),
	('COLOR_PLAYER_HONGSHAN_SECONDARY',      '242, 240, 246, 255'),
	('COLOR_PLAYER_HONGSHAN_ALT1_PRIMARY',   '238, 236, 242, 255'),
	('COLOR_PLAYER_HONGSHAN_ALT1_SECONDARY', '184, 74, 46, 255'),
	('COLOR_PLAYER_HONGSHAN_ALT2_PRIMARY',   '66, 41, 39, 255'),
	('COLOR_PLAYER_HONGSHAN_ALT2_SECONDARY', '220, 138, 76, 255'),
	('COLOR_PLAYER_HONGSHAN_ALT3_PRIMARY',   '222, 150, 72, 255'),
	('COLOR_PLAYER_HONGSHAN_ALT3_SECONDARY', '60, 38, 36, 255');

INSERT INTO PlayerColors
	(Type, Usage, PrimaryColor, SecondaryColor,
	 Alt1PrimaryColor, Alt1SecondaryColor, Alt2PrimaryColor, Alt2SecondaryColor, Alt3PrimaryColor, Alt3SecondaryColor)
VALUES
	('LEADER_HONGSHAN_SI', 'Unique',
	 'COLOR_PLAYER_HONGSHAN_PRIMARY',      'COLOR_PLAYER_HONGSHAN_SECONDARY',
	 'COLOR_PLAYER_HONGSHAN_ALT1_PRIMARY', 'COLOR_PLAYER_HONGSHAN_ALT1_SECONDARY',
	 'COLOR_PLAYER_HONGSHAN_ALT2_PRIMARY', 'COLOR_PLAYER_HONGSHAN_ALT2_SECONDARY',
	 'COLOR_PLAYER_HONGSHAN_ALT3_PRIMARY', 'COLOR_PLAYER_HONGSHAN_ALT3_SECONDARY');
