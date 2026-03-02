/*
Schema Catalog - RQA Field Search
--------------------------------------------

This query will search all RQA Fields that match a certain string value. In this example,
all fields with 'Dividend' in the description are displayed. This is a powerful search option
for quickly locating data within the RQA database. The query will return results for RQA table columns, or 
Item table values that match the string search value

	MAINTENANCE LOG
	Date			Developer			Action		Notes
	------------------------------------------------------------------------------
	August 2023		Jason Sluciak		Creation

-----------------------------------------------------------------------------------------
*/

DECLARE @item_name NVARCHAR(MAX) = '%dividend%';

-- Search RQA Table Columns for string value
SELECT 
	SUBSTRING(i.[Name],21,79) AS SchemaName,
	t.[Name] AS TableName,
	f.[Name] AS Field,
	f.[Description] AS FieldDetails
FROM QASchInfo i
JOIN QASchTableInfo t ON t.SchemaID = i.SchemaID
JOIN QASchFieldInfo f ON f.TableID = t.TableID
WHERE f.[Description] LIKE @item_name OR f.[Name] LIKE @item_name;

-- Search Item Table details for string value
SELECT
	SUBSTRING(i.[Name],21,79) AS SchemaName,
	t.[Name] AS TableName,
	c2.Code AS Item,
	c2.[Description] AS ItemName
FROM QASchTableInfo t
JOIN QASchCode d ON t.AvailableOn = d.Code and d.CodeType = 1
JOIN QASchCode c ON t.[Name] = c.[Description] and c.CodeType = 0 
JOIN QASchCode c2 ON c.Code = c2.CodeType
JOIN QASchInfo i ON t.SchemaId = i.SchemaId
WHERE c2.[Description] LIKE @item_name