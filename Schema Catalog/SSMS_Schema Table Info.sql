/*
Schema Catalog - RQA Table Info
--------------------------------------------

This query returns a list of the RQA Tables for a specified schema (in this examples IBES v2), 
along with details on what information is held in each table and the update frequency.

	MAINTENANCE LOG
	Date			Developer			Action		Notes
	------------------------------------------------------------------------------
	August 2023		Jason Sluciak		Creation

-----------------------------------------------------------------------------------------
*/

SELECT 
	i.[Name] AS SchemaName,i.[Description] AS SchemaDescription,
	CASE IsProprietary WHEN 1 THEN 'LSEG Content' ELSE '3rd Party' END AS [Source],
	i.StartDate AS SchemaAdded,c.[Description] AS AvailableDeliveryOptions,
	t.[Name] AS TableName,t.[Description] AS TableDetails,uf.[Description] AS UpdateFrequency
FROM QASchInfo i
JOIN QASchTableInfo t
	ON	t.SchemaID = i.SchemaID
JOIN QASchCode c
	ON	c.Code = i.AvailableOn
	AND	c.CodeType = 1
JOIN QASchCode uf
	ON	uf.Code = t.UpdateFrequency
	AND	uf.CodeType = 2
WHERE	i.SchemaID = 592810	-- IBES v2