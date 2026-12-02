-- Reuse the stock artwork under a separate icon name. HD dispatches Great Person
-- activation logic by the original icon name, even for a custom action.
INSERT OR IGNORE INTO IconDefinitions (Name, Atlas, "Index")
SELECT 'ICON_HSA_MOLIANG_SIGNOFF', Atlas, "Index"
FROM IconDefinitions
WHERE Name = 'ICON_UNITCOMMAND_ACTIVATE_GREAT_PERSON';
