/*
	REUTERS FUNDAMENTALS - Point in Time (PIT)
	--------------------------------------------------------------------
	This query performs a count of distinct Reuters RepNo (Company Identifier) by country by year for historical coverage. 
	By default, this query only limits instruments to publicly traded equities.  Debt, private equity and other
	instrument types can be substituted.  

	Period Type / Start Year & End Year can be set to filter the resultset
 
	Licenses needed for this Query:  
	Reuters Point In Time - Asia Pacific
	Reuters Point In Time - Europe & Africa
	Reuters Point In Time - North America

	MAINTENANCE LOG
	Date			Developer			Action		Notes
	------------------------------------------------------------------------------
	APR 2020		BRIAN		Created


*/

IF OBJECT_ID('tempdb..#RKD_DATA', 'U') IS NOT NULL DROP TABLE #RKD_DATA

DECLARE @ISSUERTYPECODE AS VARCHAR(4) = 'EQU' -- 'OR 'PVT', 'DBT'
DECLARE @FILCURRSTATUS AS VARCHAR(10) = 'FILING' -- OR INACTIVE
DECLARE @PERIODTYPE AS VARCHAR(25) = 'ANNUAL' -- ANNUAL / Interim - Quarterly / Interim - Semi-Annual / Interim - Triannual
DECLARE @STARTYEAR AS INT = 2000
DECLARE @ENDDATE AS INT = 2020

;

WITH RKD_DATA AS
(
SELECT	B.FYR AS YEAR_
	,	B.COUNTRY_CODE
	,	A.DESC_ AS [COUNTRY]
	,	B.PERIODTYPE
	,	B.COUNT_

FROM	RKDFNDDESC A

JOIN	(	SELECT	D.FYR
				,	I.CNTRYCODE AS [COUNTRY_CODE]
				,	COUNT(DISTINCT I.CODE) AS COUNT_
				,	C.DESC_ AS [PERIODTYPE]
			FROM RKDFNDINFO I
			JOIN	RKDPIT2FNDSTDPERIOD D
					ON	D.CODE = I.CODE
					--AND D.FYR = @FISCAL_YEAR -- ACTIVATE TO ISOLATE A FISCAL YEAR
			JOIN	RKDFNDCMPREF R
					ON R.CODE = I.CODE	
					AND	R.ISSUERTYPECODE = @ISSUERTYPECODE
					--AND R.FILCURRSTATUS = @FILCURRSTATUS	-- ACTIVATE TO SHOW CURRENT STATUS
			LEFT JOIN RKDFNDCODE C
					ON C.CODE = D.PERTYPECODE		-- Only 1, 2, 3, 4
					AND C.TYPE_ = 44 
			
			GROUP BY	D.FYR, I.CNTRYCODE, C.DESC_	-- Aggregate by Year, Country, PerType
		) B
		ON	B.COUNTRY_CODE = A.CODE
		AND	A.TYPE_ = 3

WHERE B.FYR IS NOT NULL AND PERIODTYPE = @PERIODTYPE

)



SELECT DISTINCT 'RKD_PIT' AS VenID, YEAR_, COUNTRY, PERIODTYPE, COUNT_ AS VenCodes
INTO #RKD_DATA
FROM RKD_DATA		
WHERE YEAR_ BETWEEN @STARTYEAR AND @ENDDATE
--AND Country = 'Australia'
ORDER BY VenID, PERIODTYPE, YEAR_ DESC, COUNTRY


--SELECT * FROM #RKD_DATA

--PIVOTED DETAILED REPORT - Year_ COLUMNS
DECLARE @DynamicCol nvarchar(max), @StaticCol nvarchar(max), @StaticCol2 nvarchar(max), @ListCol nvarchar(Max), @ListColNull nvarchar(Max), @DynamicColNull nvarchar(max), @Sql nvarchar(max), @Sql2 nvarchar(max)
SELECT @StaticCol = STUFF('  VenID, Country, ',1,2,'')
SELECT @DynamicColNull=STUFF((SELECT ', '+'ISNULL('+QUOTENAME(Year_),','+'''0'''+') As '+QUOTENAME(Year_) FROM (SELECT DISTINCT Year_ FROM #RKD_DATA) Sub ORDER BY Year_ DESC FOR XML PATH ('')),1,2,'')
SELECT @DynamicCol=STUFF((SELECT  ', '+QUOTENAME(Year_) FROM (SELECT DISTINCT Year_ FROM #RKD_DATA) Sub ORDER BY Year_ DESC FOR XML PATH ('')),1,2,'')

SET @Sql=	'SELECT DISTINCT '+@StaticCol+@DynamicColNull+'
			FROM (SELECT DISTINCT VenID, Country, YEAR_, VenCodes FROM #RKD_DATA) D
			PIVOT (SUM([VenCodes]) FOR [YEAR_] IN ('+@DynamicCol+')) P 			
			ORDER BY VenID, Country'

EXECUTE SP_EXECUTESQL  @Sql --Countries




