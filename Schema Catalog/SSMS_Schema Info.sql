/*
Schema Catalog - RQA Schema Info
--------------------------------------------

This query returns a list of the RQA Schemas, when they were added to the product, and other basic information about the schema.

	MAINTENANCE LOG
	Date			Developer			Action		Notes
	------------------------------------------------------------------------------
	August 2023		Jason Sluciak		Creation

-----------------------------------------------------------------------------------------
*/

SELECT 
	i.[Name] AS SchemaName,i.[Description] AS SchemaDescription,
	CASE IsProprietary WHEN 1 THEN 'LSEG Content' ELSE '3rd Party' END AS [Source],
	i.StartDate,i.SchemaLink,c.[Description] AS AvailableDeliveryOptions
FROM QASchInfo i
JOIN QASchCode c
	ON	c.Code = i.AvailableOn
	AND	c.CodeType = 1