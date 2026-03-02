

	/*

	------------------------------------------------------------------
	Given a OrgPermID, the query returns the TRBC

	------------------------------------------------------------------

	Maintenance Log

	Date       Developer        Action         Notes
	-------------------------------------------------
	2021-09-08   Meredith Shen    Created
	2025-03-11 J Clifford		  Modified	   Updated to LSEG ESG

	*/

SELECT 
  O.ORGPERMID
, O.COMNAME AS ORGNIZATION_NAME
, OI.PRITRBCINDPERMID AS PRIMARY_TRBC
, C.DESCRIPTION AS TRBC_DESC
, T.ITEM
, T.TITLE
, T.DESCRIPTION
, S.FY
, S.SCORECALCDT
, S.SCOREGRADE
FROM PERMORGREF O
JOIN PERMORGINFO OI
	ON O.ORGPERMID = OI.ORGPERMID
	AND OI.ADDRTYPECODE = 1 -- 1: HEADQUARTERS
JOIN PERMCODE C
	ON C.CODE = OI.PRITRBCINDPERMID
	AND C.CODETYPE = 9 -- TRBC DESCRIPTION
LEFT JOIN ESG2SCORES S
	ON O.ORGPERMID = S.ORGPERMID
	AND S.FY = 2023	
	AND S.ITEM = 1
LEFT JOIN ESG2ITEM T
	ON S.ITEM = T.ITEM
WHERE O.ORGPERMID IN (4295866480, 4295876746, 4295905573, 4295907168)