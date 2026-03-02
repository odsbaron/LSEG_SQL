/*
Schema Catalog - RQA Item Table Details
--------------------------------------------

This query will show all items avaiable in the *item tables in RQA (ex. WsItem, RDCItem, etc.) 

	MAINTENANCE LOG
	Date			Developer			Action		Notes
	------------------------------------------------------------------------------
	September 2023	Jason Sluciak		Creation

-----------------------------------------------------------------------------------------
*/

SELECT
	SUBSTRING(i.[Name],21,79) AS SchemaName,
	t.[Name] AS TableName,
	d.[Description] AS AvailableOn,
	c2.Code AS Item,
	c2.[Description] AS ItemName
FROM QASchTableInfo t
JOIN QASchCode d ON t.AvailableOn = d.Code and d.CodeType = 1
JOIN QASchCode c ON t.[Name] = c.[Description] and c.CodeType = 0 
JOIN QASchCode c2 ON c.Code = c2.CodeType
JOIN QASchInfo i ON t.SchemaId = i.SchemaId