/*
Schema Catalog - RQA Table Field Info
--------------------------------------------

This query returns a list of fields avaialbe in an RQA Table for a specified schema (in this examples IBES v2), 
along with details on what information is held in each field.

	MAINTENANCE LOG
	Date			Developer			Action		Notes
	------------------------------------------------------------------------------
	August 2023		Jason Sluciak		Creation

-----------------------------------------------------------------------------------------
*/

SELECT 
	i.[Name] AS SchemaName,i.[Description] AS SchemaDescription,
	t.[Name] AS TableName,t.[Description] AS TableDetails,
	f.[Name] AS Field,f.[Description] AS FieldDetails,f.DataType,f.IsPrimayKey,f.OrdinalPosition,
	uf.[Description] AS UpdateFrequency
FROM QASchInfo i
JOIN QASchTableInfo t
	ON	t.SchemaID = i.SchemaID
JOIN QASchFieldInfo f
	ON	f.TableID = t.TableID
JOIN QASchCode c
	ON	c.Code = i.AvailableOn
	AND	c.CodeType = 1
JOIN QASchCode uf
	ON	uf.Code = t.UpdateFrequency
	AND	uf.CodeType = 2
WHERE	i.SchemaID = 592810	-- IBES v2
	AND	t.TableID =	16811	-- TRESumPer
ORDER BY f.OrdinalPosition ASC