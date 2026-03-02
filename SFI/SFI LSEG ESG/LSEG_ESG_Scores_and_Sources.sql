/*
	ESG Scores + Standardized Value Scores + Source + Controversy Score
		Includes all Score tables
			- ESG Score, Pillar, Categories				- ESG2Scores
			- Environmental Standardized Value Scores	- ESG2EnvValScore
			- Social Standardized Value Scores			- ESG2SocValScore
			- Governance Standardized Value Scores		- ESG2GovValScore
			- Diversity and Inclusion Scores			- ESG2DnIValScore
		Includes all Source tables
		    - Source data for ESG Values				- ESG2SourceData
		    - Source data for Controversy				- ESG2SourceCtrvData
	---------------------------------------------------------------------------------

	License requirements: 
		"ESG Standardized Data" for ESG2Env*, ESG2Soc*, ESG2Gov* tables
		"ESG Scores" for ESG2Scores and ESG2DnIScores tables
		"ESG Source Data" for ESG2SourceMap and ESG2SourceData tables
			and / or 
		"ESG Source Controversy Data" for ESG2SourceMap and ESG2SourceCtrvData tables

	---------------------------------------------------------------------------------

	Maintenance Log

	Date         Developer        Action		Notes
	-------------------------------------------------
	2021-09-08   Meredith Shen	  Created
	2022-08-12	 J Clifford		  Added Pillar Item Description
	2024-08-29   J Clifford		  Converted to LSEG ESG Data Tables
								  Added New Standardized Value and Diversity Scores
								  Added Source and Controversy Source								 										

	*/


DECLARE @ORGPERMID AS BIGINT
DECLARE @FY AS INT

SET @ORGPERMID = 4295912121;	-- EXXON MOBIL ORGPERMID
SET @FY = 2020;					-- FISCAL YEAR

WITH ESG_ALL_SCORES AS
(
SELECT ORGPERMID, ITEM, FY,SCORECALCDT, SCORE, SCOREGRADE FROM ESG2SCORES
    UNION  
SELECT ORGPERMID, ITEM, FY,SCORECALCDT, SCORE, NULL AS SCOREGRADE FROM ESG2ENVVALSCORE
    UNION
SELECT ORGPERMID, ITEM, FY,SCORECALCDT, SCORE, NULL AS SCOREGRADE FROM ESG2SOCVALSCORE
    UNION
SELECT ORGPERMID, ITEM, FY,SCORECALCDT, SCORE, NULL AS SCOREGRADE FROM ESG2GOVVALSCORE
    UNION
SELECT ORGPERMID, ITEM, FY,SCORECALCDT, SCORE, NULL AS SCOREGRADE FROM ESG2DNISCORES
)
,
ESG_SOURCE_DATA AS  -- FOR SOURCE DATA AND CONTROVERSY SOURCE DATA
(
SELECT 	SOURCEID, DATE_, PUBLISHER, TITLE, URL, COMMENT FROM ESG2SOURCEDATA
    UNION  
SELECT SOURCEID, DATE_, PUBLISHER, NULL AS TITLE, NULL AS URL, NULL AS COMMENT FROM ESG2SOURCECTRVDATA
)

SELECT
	  O.ORGPERMID
	, O.COMNAME AS ORGANIZATION_NAME
	, S.FY
	, D.PERENDDT
	, S.ITEM
	, I.TITLE AS ITEM_NAME
	, C.DESC_ AS PILLARITEM_DESC  
	, S.SCORECALCDT
	, S.SCORE
	, S.SCOREGRADE    
	, M.SOURCEID
	, A.DATE_ AS SOURCE_DATE
	, A.PUBLISHER
	, A.TITLE
	, A.URL
	, A.COMMENT
    , D.ORGCOVCODE
    , C.DESC_ 
    , E.DESC_ AS ORGCOVDESC

FROM PERMORGREF O
JOIN ESG_ALL_SCORES S
	ON O.ORGPERMID = S.ORGPERMID
JOIN ESG2ITEM I
	ON S.ITEM = I.ITEM
JOIN ESG2STMTDET D
	ON S.ORGPERMID = D.ORGPERMID
	AND S.FY = D.FY
LEFT JOIN ESG2CODE C	
	ON C.TYPE_ = 5
    AND I.PILLARITEM = C.CODE
LEFT JOIN ESG2SOURCEMAP M 
	ON S.ORGPERMID = M.ORGPERMID
    AND S.FY = M.FY
    AND S.ITEM = M.ITEM
LEFT JOIN ESG_SOURCE_DATA A
	ON M.SOURCEID = A.SOURCEID
LEFT JOIN ESG2CODE  B
    ON D.ORGCOVCODE = B.CODE
    AND B.TYPE_ = 10
LEFT JOIN ESG2DESC E
    ON B.DESC_ = E.CODE
    AND E.TYPE_ = 3
    
WHERE O.ORGPERMID = @ORGPERMID  
	AND S.FY = @FY     
ORDER BY I.ITEM
