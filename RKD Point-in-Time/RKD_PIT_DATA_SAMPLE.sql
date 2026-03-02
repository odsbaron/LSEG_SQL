/* 
	-------------------------------------------------------------------
	REFINITIV FUNDAMENTALS - Point in Time (PIT) - Data Sample
	-------------------------------------------------------------------

	The below query show data sample for RKD PIT 

	Licenses needed for this Query:  
	Reuters Point In Time - Asia Pacific
	Reuters Point In Time - Europe & Africa
	Reuters Point In Time - North America

	MAINTENANCE LOG
	Date			Developer			Action		Notes
	-------------------------------------------------------------------
	Apr 2020		Brian				Created
	Jan 2022		Brian				Modified Currency


*/


DECLARE @ID VARCHAR(20)
DECLARE @IPERTYPECODE INT
DECLARE @STMTTYPECODE INT
DECLARE @IPERENDDT SMALLDATETIME
DECLARE @ICOA VARCHAR(10)
DECLARE @IFYR INT

SET @ID = 'IBM' -- '@CHINA1694' -- '@NOVON4' -- '@HONDA9' --'IBM'
SET @IPERTYPECODE = 1   -- 1 = ANNUAL, 2 = Interim - Quarterly, 3 = Interim - Semi-Annual, 4 = Interim - Triannual
SET @STMTTYPECODE = 1	-- 1 = INCOME STATEMENT, 2 = CASH FLOW, 3 = BALANCE SHEET
SET @IPERENDDT = '2021-12-31' -- Use @IFYR to indicate Fiscal Year as PerEndDt may be diffent for many companies
SET @ICOA = 'RNTS' --'RNTS'
SET @IFYR = 2021

-- Point in Time 
SELECT	
	
	'RKD_PIT' AS VENDOR
	, I.CODE
	, I.REPNO
	, I.SEDOL
	, I.NAME_

	, CAST (V.PointDt AS DATE) PointDate -- date when the data was made available to the public
	, CAST (V.PERENDDT AS DATE) FiscalPeriodEndDate
	, V.PERTYPECODE
	, C1.DESC_ AS PERIODDESC
	, C2.DESC_ AS FinStmtCurrCodeDesc
	
	, E.COA, E.LINEID, E.DESC_ as COADESC
	, V.VALUE_

	, ST.SOURCE
	, CAST (ST.SOURCEDT AS DATE) AS SourceDate -- date the information became available to the public
	, CAST (ST.ORIGANNCDT AS DATE) AS OriginalAnnounceDate -- date the original announcement was filed

	, D2.DESC_ AS UPDTYPEDESC

	, CAST (SP.STMTDT AS DATE) AS StatementDate -- StmtDt is the end date of the period for which the document was filed.
	, SP.FYR, SP.FiscalMth--, SP.ISOCurrCode

	
	, CASE V.STMTTYPECODE
		WHEN 1 THEN 'INC' -- Income Statement
		WHEN 2 THEN 'CAS' -- Cash Flow
		WHEN 3 THEN 'BAL' -- Balance Sheet
		ELSE 'NULL' END AS [STMTTYPE]

FROM   VW_SECURITYMASTERX MX
JOIN   VW_SECURITYMAPPINGX MP
	ON MP.SECCODE = MX.SECCODE
	AND MP.TYP = MX.TYP
	AND MP.VENTYPE = 26  -- RKD

JOIN   RKDPIT2FNDCMPREFISS PCI
	ON PCI.ISSUECODE = MP.VENCODE

JOIN   RKDFNDINFO I                 
	ON I.CODE = PCI.CODE

JOIN   RKDFNDCMPREF FR
	ON FR.CODE = I.CODE

JOIN   RKDFNDCODE C2
	ON C2.CODE = FR.FINSTMTCURRCODE
	AND C2.TYPE_ = 58

JOIN   RKDPIT2FNDSTDFINVAL V
	ON V.CODE = I.CODE

JOIN   RKDFNDCODE C1
	ON C1.CODE = V.PERTYPECODE
	AND C1.TYPE_ = 44

JOIN   RKDPIT2FNDSTDSTMT ST
	ON ST.CODE = V.CODE
	AND ST.PERTYPECODE = V.PERTYPECODE
	AND ST.STMTTYPECODE = V.STMTTYPECODE
	AND ST.POINTDT = V.POINTDT
	AND ST.PERENDDT = V.PERENDDT
	
JOIN   RKDPIT2FNDSTDPERIOD SP
	ON SP.CODE = ST.CODE
	AND SP.PERTYPECODE = ST.PERTYPECODE
	AND SP.POINTDT = ST.POINTDT
	AND SP.PERENDDT = ST.PERENDDT

JOIN   RKDFNDSTDITEM E
	ON  E.ITEM = V.ITEM
	AND E.STMTTYPECODE = V.STMTTYPECODE

JOIN   RKDFNDDESC D2
	ON	D2.CODE = ST.UPDTYPECODE
	AND D2.TYPE_ = 33
	

WHERE 
	MX.ID = @ID
	--PCI.Code = 23467
	AND V.PERTYPECODE = @IPERTYPECODE
	--AND V.PERTYPECODE IN (1, 2, 5)
	--AND V.STMTTYPECODE = @STMTTYPECODE
	AND V.STMTTYPECODE IN (1, 2, 3) 
	AND V.PERENDDT = @IPERENDDT
	--AND year(V.PERENDDT) >= 2005
	--AND E.COA = @ICOA
	--AND SP.FYR = @IFYR
ORDER BY MX.ID, V.PERTYPECODE, V.STMTTYPECODE, V.PERENDDT, V.POINTDT, E.LINEID  


