/*
	EJV - Mapping to Equities database via Issue-to-Issuer security master tables
	--------------------------------------------
	This query takes a TQA Equity ID and displays all the FI EJV bond issues via that equity's specific issuer. 
	Mapping is done at the EJV issuer to Equity Issuer level. 
	
	MAINTENANCE LOG
	Date			Developer			Action		Notes
	------------------------------------------------------------------------------
	2011-FEB		HASAN SHAH				CREATED
	2013-SEPT		HIROSHI SHIRATORI		Added union for mapping to IsrCode
	2013-OCT		MARY ANN SERRAHN		Added comments and Immediate Parent details
	2023-DEC        TOLGA SECER             Simplified 3 queries to 1
	
*/

SELECT                  SM.ID as MstrEqtyID -- PRIMARY EQUITY ISSUE
,                       SM.NAME as MstrEqtyName
--,						MS.NAME AS FIMSTREQTYNAME
,						ISS.ISRCODE AS PRC_ISRCODE	-- ISRCODE THAT SPANS EQUITIES AND FIXED INCOME
,						NM2.ORGCODE AS FIEJV_ULTPARENTOrgCode  -- ULTIMATE PARENT
,                       NM2.ORGNAME as FIEJV_ULTPARENTOrgName
,                       NM3.ORGCODE as FIEJV_IMMPARENTOrgCode  -- IMMEDIATE PARENT
,                       NM3.ORGNAME as FIEJV_IMMPARENTOrgName
,                       NM.ORGCODE as FIEJV_ISROrgCode		-- ISSUER
,                       NM.ORGNAME as FIEJV_ISROrgName
,                       SI2.InstrCode as FIEJV_IssCode	-- FI ISSUES
,                       SI2.IssName as FIEJV_IssName
,                       SI2.IssSovTypeCode as FIEJV_IssSovTypeCode
,                       SI2.MatDate as FIEJV_IssMatDate
,                       SI2.IssStatusCode as FIEJV_IssStatusCode
,                       SI2.IssStatusEffDate as FIEJV_IssStatusEffDate
,                       SI2.OffgMktCode as FIEJV_IssOffgMktCode


FROM FIEJVSecInfo SI2  -- LIST OF FIXED INCOME INSTRUMENT CODES

-- BEGIN BRIDGE TO EQUITIES DATABASE
LEFT JOIN   FISECMAPX MX  
ON                MX.VENCODE = SI2.INSTRCODE
AND               MX.TYPE_ = 21 
AND				  MX.VENTYPE = 45 -- FIEJV  

LEFT JOIN   FISECMSTRX MS
ON                MS.SECCODE = MX.SECCODE  --THE PRIMARY LINK ACROSS FI SECURITY MASTER TABLES
AND               MS.TYPE_ = 21   -- THE ONLY TYPE_ IN FISECMSTRX

LEFT JOIN   PRC.PRCISS ISS -- FIND THE EJV ISSUE IN THE ISSUE TABLES.  THIS TABLE HOLD EQUITIES, TOO.
ON                ISS.CODE = MS.SECCODE
AND               ISS.TYPE_ = 21  -- FIXED INCOME EJV

-- GIVEN THE ISRCODE, FIND THE PRIMARY EQUITY ISSUE (CODE) AND WHICH MASTER TABLE IT IS FOUND IN (GBL = 1 = GSECMSTRX (GLOBAL), GBL = 0 = SECMSTRX (US/CAN))
LEFT JOIN   (SELECT TYPE_, ISRCODE, CODE, 0 AS GLBL FROM PRC.PRCISS WHERE TYPE_ = 1 AND RANK = 1
                  UNION
             SELECT TYPE_, ISRCODE, CODE, 1 AS GLBL FROM PRC.PRCISS WHERE TYPE_ = 6 AND RANK = 1
                  ) ISS2
ON				ISS2.ISRCODE = ISS.ISRCODE

-- GIVEN THE CODE OF THE PRIMARY ISSUE, DISPLAY ITS TQA ID.  THIS TQA ID WILL TYPICALLY HOLD THE FUNDAMENTALS, ESTIMATES, ETC.
LEFT JOIN    (SELECT SECCODE, ID, NAME, 0 AS GLBL FROM SECMSTRX WHERE TYPE_ = 1
                  UNION
                  SELECT SECCODE, ID,  NAME, 1 AS GLBL FROM GSECMSTRX
                  ) SM
ON               SM.SECCODE = ISS2.CODE
AND              SM.GLBL = ISS2.GLBL  -- (GBL = 1 = GSECMSTRX (GLOBAL), GBL = 0 = SECMSTRX (US/CAN))

-- GIVEN FI INSTRUMENT INFO, FETCH THE ISSUER DETAILS
LEFT JOIN   FIEJVORGINFO OI
ON               OI.GEMORGID = SI2.ISSRGEMORGID  -- FETCHING ISSUER OF FI INSTRUMENT

LEFT JOIN   FIEJVORGNAME NM -- ORG NAME OF ISSUER
ON               NM.ORGCODE = OI.ORGCODE
AND              NM.ORGNAMETYPECODE = 5 -- LEGAL NAME (vs short name or long name)
AND              NM.NAMEENDDATE IS NULL -- MOST RECENT

--GIVEN THE IMMEDIATE PARENT CODE OF THE ISSUER, FETCH IMMEDIATE PARENT DETAILS
-- An immediate parent is a company that owns or controls the issuer
-- through the ownership of greater than 50% of the voting stock.
LEFT JOIN   FIEJVORGINFO OI3  
ON               OI.CURIMMPARORGID = OI3.GEMORGID  

LEFT JOIN   FIEJVORGNAME NM3  -- ORG NAME OF ULTIMATE PARENT
ON               NM3.ORGCODE = OI3.ORGCODE
AND              NM3.ORGNAMETYPECODE = 5
AND              NM3.NAMEENDDATE IS NULL


--GIVEN THE ULTIMATE PARENT CODE OF THE ISSUER, FETCH PARENT DETAILS
--An ultimate parent is a company that owns or controls the
--immediate parent through the ownership of greater than 50% of the
--voting stock.
LEFT JOIN   FIEJVORGINFO OI2  
ON               OI.CURULTPARORGID = OI2.GEMORGID  

LEFT JOIN   FIEJVORGNAME NM2  -- ORG NAME OF ULTIMATE PARENT
ON               NM2.ORGCODE = OI2.ORGCODE
AND              NM2.ORGNAMETYPECODE = 5
AND              NM2.NAMEENDDATE IS NULL

WHERE ISS.ISRCODE = 1010682 -- Siemens IsrCode from Issue/Issuer tables 1003590734955
--WHERE SM.ID = '@SIEME18' -- TQA Equity ID for Siemens AG
--WHERE OI.ORGCODE = 43385  -- Find all the issues under Siemens orgcode
--WHERE SM.ID IS NOT NULL AND OI.CURIMMPARORGID = 1003590697388 --the immediate parent of Siemens AG
--WHERE  SM.ID IS NOT NULL AND OI.CURULTPARORGID = 1003590697388 --the immediate parent of Siemens AG
--WHERE SI2.ISSRGEMORGID = 1003590734955 -- SIEMENS  ORGID
ORDER BY    SM.ID, NM.ORGNAME, SI2.ISSNAME;

