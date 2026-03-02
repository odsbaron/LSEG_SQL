/*
	-------------------------------------------------------------------
	WORLDSCOPE FUNDAMENTALS - COMPANY COVERAGE BY REGION, COUNTRY AND YEAR
	-------------------------------------------------------------------

	The below query show coverage counts over time for Worldscope Fundamentals by Country/Region and Financial Year

	Licenses needed for this Query: Worldscope Fundamentals, Datastream for Region Group

	MAINTENANCE LOG
	Date			Developer			Action		Notes
	-------------------------------------------------------------------
	NOV 2019		LFOSTER				Created
	APR 2020		YULEI MA			Revised		Replace WSNData to WSDData to improve the performance

*/

IF OBJECT_ID('tempdb..#WSC_DATA', 'U') IS NOT NULL DROP TABLE #WSC_DATA

DECLARE @STARTYEAR AS INT = 1980
DECLARE @ENDYEAR AS INT = 2021

;
WITH
WSC_DATA AS 
(
		SELECT R.PermRegion AS PermRegion
			,	A.DESC_ AS [COUNTRY]
			,	B.YEAR_
			,	B.COUNT_
		FROM	(	
					SELECT	D.YEAR_
					, I.IsoCtry
					, I.Country AS [COUNTRY_CODE]--, RC.Value_ AS [REGION_CODE]
					, COUNT(DISTINCT I.CODE) AS COUNT_
					FROM WSINFO I
					LEFT JOIN WSDDATA D
							ON	D.CODE = I.CODE
							AND D.ITEM=5350 --- PERIODENDDATE
							AND D.Year_<>0
					WHERE I.ENTITY='C' 
		
					GROUP BY	D.YEAR_, I.IsoCtry, I.Country--, RC.Value_
				) B
		JOIN WSCODE A
				ON	B.COUNTRY_CODE = A.VALUE_
				AND	A.SECTION_ = 'F'
				AND	A.FIELD = 4 --COUNTRY NAME
		JOIN WSCODE C 
				ON C.SECTION_ = 'F' 
				AND C.Field = 3 
				AND C.Value_ = [COUNTRY_CODE] --COUNTRY ISO 3
		LEFT JOIN DS2XREF X
			ON X.Type_ = 1006 
			AND X.Desc_ = C.Desc_
		LEFT JOIN DS2Region R 
			ON R.Region = X.Code
)

SELECT DISTINCT 'WSC' AS VenID, 'Fundamentals' AS DataGrp, YEAR_, PermRegion, Country, COUNT_ AS VenCodes
INTO #WSC_DATA
FROM WSC_DATA		
WHERE YEAR_ BETWEEN @STARTYEAR AND @ENDYEAR
ORDER BY YEAR_ DESC, PermRegion, COUNTRY



--PIVOTED DETAILED REPORT - Year_ COLUMNS
DECLARE @DynamicCol nvarchar(max), @StaticCol nvarchar(max), @StaticCol2 nvarchar(max), @ListCol nvarchar(Max), @ListColNull nvarchar(Max), @DynamicColNull nvarchar(max), @Sql nvarchar(max), @Sql2 nvarchar(max)
SELECT @StaticCol = STUFF('  VenID, DataGrp, PermRegion, Country, ',1,2,'')
SELECT @StaticCol2 = STUFF('  VenID, DataGrp, PermRegion, ',1,2,'')
SELECT @DynamicColNull=STUFF((SELECT ', '+'ISNULL('+QUOTENAME(Year_),','+'''0'''+') As '+QUOTENAME(Year_) FROM (SELECT DISTINCT Year_ FROM #WSC_DATA) Sub ORDER BY Year_ DESC FOR XML PATH ('')),1,2,'')
SELECT @DynamicCol=STUFF((SELECT  ', '+QUOTENAME(Year_) FROM (SELECT DISTINCT Year_ FROM #WSC_DATA) Sub ORDER BY Year_ DESC FOR XML PATH ('')),1,2,'')

SET @Sql=	'SELECT DISTINCT '+@StaticCol+@DynamicColNull+' 
			FROM (SELECT DISTINCT VenID, DataGrp, PermRegion, Country, Year_, VenCodes FROM #WSC_DATA) D
			PIVOT (SUM([VenCodes]) FOR [Year_] IN ('+@DynamicCol+')) P 			
			ORDER BY VenID, DataGrp, PermRegion, Country'

SET @Sql2=	'SELECT DISTINCT '+@StaticCol2+@DynamicColNull+' 
			FROM (SELECT DISTINCT VenID, DataGrp, PermRegion, Year_, VenCodes FROM #WSC_DATA) D
			PIVOT (SUM([VenCodes]) FOR [Year_] IN ('+@DynamicCol+')) P 			
			ORDER BY VenID, DataGrp, PermRegion'

EXECUTE SP_EXECUTESQL  @Sql --Countries
EXECUTE SP_EXECUTESQL  @Sql2 --Regions

