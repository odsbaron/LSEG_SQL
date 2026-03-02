
	/*
	ESG Data Source
		The query returns source information for the data points.
	------------------------------------------------------------
	
	License requirements: 
		"ESG Source Data" for ESG2SourceMap and ESG2SourceData tables
			and / or 
		"ESG Source Controversy Data" for ESG2SourceMap and ESG2SourceCtrvData tables
	------------------------------------------------------------

	Maintenance Log

	Date		 Developer        Action         Notes
	------------------------------------------------
	2021-09-08   Meredith Shen    Created
	2024-08-07   J Clifford		  Converted to LSEG ESG Data Tables
								  Added new Controversy Source Table
	*/

DECLARE @ORGPERMID AS BIGINT
DECLARE @FY AS INT

SET @ORGPERMID = 4295860738;	-- ATCO LTD'S ORGPERMID
SET @FY = 2020;					-- FISCAL YEAR

 WITH ESG_SOURCE_DATA AS  -- FOR SOURCE DATA AND CONTROVERSY SOURCE DATA
(
SELECT 	SOURCEID, DATE_, PUBLISHER, TITLE, URL, COMMENT FROM ESG2SOURCEDATA
    UNION  
SELECT SOURCEID, DATE_, PUBLISHER, NULL AS TITLE, NULL AS URL, NULL AS COMMENT FROM ESG2SOURCECTRVDATA
)

    SELECT 
	  R.ORGPERMID
	, R.COMNAME AS ORG_NAME
	, M.FY
	, S.PERENDDT
	, I.ITEM
	, I.TITLE AS ITEM_NAME
	, M.SOURCEID
	, D.DATE_ AS SOURCE_DATE
	, D.PUBLISHER
	, D.TITLE
	, D.URL
	, D.COMMENT
    , S.ORGCOVCODE
    , C.DESC_ 
    , E.DESC_ AS ORGCOVDESC
    
	FROM PERMORGREF R
	JOIN ESG2SOURCEMAP M -- SOURCE MAP
		ON R.ORGPERMID = M.ORGPERMID
	JOIN ESG2STMTDET S
		ON M.ORGPERMID = S.ORGPERMID
		AND M.FY = S.FY
	JOIN ESG2ITEM I
		ON M.ITEM = I.ITEM
    JOIN ESG_SOURCE_DATA D
		ON M.SOURCEID = D.SOURCEID
    LEFT JOIN ESG2CODE  C  
        ON S.ORGCOVCODE = C.CODE
        AND C.TYPE_ = 10
    LEFT JOIN ESG2DESC E
        ON C.DESC_ = E.CODE
        AND E.TYPE_ = 3
	WHERE R.ORGPERMID = @ORGPERMID
		AND M.FY = @FY
	ORDER BY I.TITLE