/*
	Russel Index Composition and ICB Classifications
	--------------------------------------------
	
	This query show how to join IdxRlCmp/IdxRfCmp/IdxRpCmp to the IdxRlClsCode table to get descriptions for ICB codes and RGS classification codes historically
		- History in IdxRlClsCode begins 29-June-2009. To get classification descriptions prior to 29-June-2009 clients must use the PrcCode2 table
		- RGS classifications are used between 29-June-2009 and 20-Sept-2020
		- ICB classifications are used after 20-Sept-2020

	
	MAINTENANCE LOG
	DATE			DEVELOPER			ACTION		NOTES
	------------------------------------------------------------------------------
	4-June-2021		JSluciak			Creation	
*/


SELECT 
	i.Ticker,
	i.[Name] AS IdxName,
	c.IdxCode,
	c.Date_,
	c.SecCode,
	c.Industry,
	c.Sector1,
	c.Sector2,
	c.[Weight],
	c.Shares,
	CASE
		WHEN c.Date_ < '2009-06-29' THEN (SELECT Desc_ FROM PrcCode2 WHERE Type_ = 10 AND Code = c.Industry)
		WHEN c.Date_ BETWEEN '2009-06-29' AND '2020-09-20' THEN (SELECT CodeDesc FROM IdxRlClsCode WHERE Code = CONCAT(c.Sector1,c.Sector2,c.Industry) AND c.Date_ BETWEEN StartDate AND COALESCE(EndDate,GETDATE()))
		WHEN c.Date_ > '2020-09-20' THEN (SELECT CodeDesc FROM IdxRlClsCode WHERE Code = c.Sector2 AND c.Date_ BETWEEN StartDate AND COALESCE(EndDate,GETDATE()))
		END AS SubSector,	-- ICB Subsector description after Sept 2020, RGS Industry description prior to Sept 2020
	CASE
		WHEN c.Date_ BETWEEN '2009-06-29' AND '2020-09-20' THEN (SELECT CodeDesc FROM IdxRlClsCode WHERE Code = CONCAT(c.Sector1,c.Sector2) AND c.Date_ BETWEEN StartDate AND COALESCE(EndDate,GETDATE()))
		WHEN c.Date_ > '2020-09-20' THEN (SELECT CodeDesc FROM IdxRlClsCode WHERE Code = c.Sector1 AND c.Date_ BETWEEN StartDate AND COALESCE(EndDate,GETDATE()))
		END AS Sector,		-- ICB Sector Description after Sept 2020, RGS SubSector description prior to Sept 2020
	CASE
		WHEN c.Date_ < '2009-06-29' THEN (SELECT Desc_ FROM PrcCode2 WHERE Type_ = 11 AND Code = c.Sector1)
		WHEN c.Date_ BETWEEN '2009-06-29' AND '2020-09-20' THEN (SELECT CodeDesc FROM IdxRlClsCode WHERE Code = c.Sector1 AND c.Date_ BETWEEN StartDate AND COALESCE(EndDate,GETDATE()))
		WHEN c.Date_ > '2020-09-20' THEN (SELECT CodeDesc FROM IdxRlClsCode WHERE Code = c.Industry AND c.Date_ BETWEEN StartDate AND COALESCE(EndDate,GETDATE()))
		END AS Industry,	-- ICB Industry Description after Sept 2020, RGS Sector description prior to Sept 2020
	CASE
		WHEN c.Date_ > '2020-09-20' THEN (SELECT CodeDesc FROM IdxRlClsCode WHERE Code = LEFT(c.Sector2,4) AND c.Date_ BETWEEN StartDate AND COALESCE(EndDate,GETDATE()))
		END AS SuperSector	-- ICB Supersector Description (There is no RGS equilivent to the ICB Supersector so you will only get data after Sept. 2020
FROM IdxInfo i
JOIN (SELECT * FROM IdxRfCmp UNION SELECT * FROM IdxRlCmp UNION SELECT * FROM IdxRpCmp) c
	ON	c.IdxCode = i.Code
WHERE
		c.Date_ IN ('2000-01-12','2019-05-07','2021-05-07')	-- Observation Dates
	AND	i.Ticker = 'RUI_IDX'								-- Russell 1000
ORDER BY c.Date_ ASC