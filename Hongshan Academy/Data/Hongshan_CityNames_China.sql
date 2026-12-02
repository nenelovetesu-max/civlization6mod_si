-- 宏山科学院 · 祀 (Hongshan Academy - Si) v0.4.5
-- After our own names run out, continue with China (Qin Shi Huang) city names, in order.
INSERT INTO CityNames (CivilizationType, CityName)
	SELECT 'CIVILIZATION_HONGSHAN_ACADEMY', CityName FROM CityNames WHERE CivilizationType = 'CIVILIZATION_CHINA';
