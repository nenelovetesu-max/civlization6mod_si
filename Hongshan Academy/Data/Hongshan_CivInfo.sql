-- 宏山科学院 · 祀 (Hongshan Academy - Si) v0.4.5
-- Civilopedia info box
INSERT INTO CivilizationInfo (CivilizationType, Header, Caption, SortIndex) VALUES
	('CIVILIZATION_HONGSHAN_ACADEMY', 'LOC_CIVINFO_LOCATION', 'LOC_CIVINFO_HONGSHAN_ACADEMY_LOCATION', 10),
	('CIVILIZATION_HONGSHAN_ACADEMY', 'LOC_CIVINFO_CAPITAL', 'LOC_CIVINFO_HONGSHAN_ACADEMY_CAPITAL', 40);

-- Civilopedia chapter 「详细说明」 (HSA_DETAILS, v0.6.32-fix38) for the detailed rules. A chapter
-- is shown only on pages that have text for it (LOC_PEDIA_<section>_PAGE_<page>_CHAPTER_HSA_DETAILS_PARA_n),
-- so other pages do not change. Title: LOC_PEDIA_PAGE_CHAPTER_HSA_DETAILS_TITLE. SortIndex 5 puts
-- it before the history chapter (10; leaders also have 8 and 9).
INSERT OR IGNORE INTO CivilopediaPageLayoutChapters (PageLayoutId, ChapterId, SortIndex) VALUES
	('Civilization', 'HSA_DETAILS', 5),
	('Leader', 'HSA_DETAILS', 5),
	('Unit', 'HSA_DETAILS', 5),
	('District', 'HSA_DETAILS', 5),
	('Project', 'HSA_DETAILS', 5);

-- Civilopedia leader page quote (2026-12-03). Like the game's own leader quotes, the text has no
-- quotation marks. LeaderQuotes is in the gameplay database, which is the only one this file loads into.
INSERT INTO LeaderQuotes (LeaderType, Quote) VALUES
	('LEADER_HONGSHAN_SI', 'LOC_PEDIA_LEADERS_PAGE_LEADER_HONGSHAN_SI_QUOTE');
