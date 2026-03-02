

	/*

	TRBC, SIC and NAICS 
	------------------------------------------------------------------
	Given a OrgPermID, the query returns the TRBC, SIC and NAICS info

	------------------------------------------------------------------

	Maintenance Log

	Date       Developer        Action         Notes
	-------------------------------------------------
	2021-9-8   Meredith Shen    Created

	*/



	SELECT 

	  O.ORGPERMID
	, O.COMNAME AS ORGNIZATION_NAME
	, OI.PRITRBCINDPERMID AS PRIMARY_TRBC
	, C.DESCRIPTION AS TRBC_DESC
	, E.SICCODE
	, D.DESC_ AS SIC_DESC
	, E.NAICSCODE
	, D2.DESC_ AS NAICS_DESC

	FROM PERMORGREF O

	JOIN PERMORGINFO OI
		ON O.ORGPERMID = OI.ORGPERMID
		AND OI.ADDRTYPECODE = 1 -- 1: HEADQUARTERS

	JOIN PERMCODE C
		ON C.CODE = OI.PRITRBCINDPERMID
		AND C.CODETYPE = 9 -- TRBC DESCRIPTION

	JOIN QAI2..ESGORGINDCLS E
		ON O.ORGPERMID = E.ORGPERMID

	JOIN QAI2..ESGDESC D
		ON D.TYPE_ = 2 -- SIC CODE DESCRIPTIONS
		AND D.CODE = E.SICCODE

	JOIN QAI2..ESGDESC D2
		ON D2.TYPE_ = 1 -- NAICS CODE DESCRIPTIONS
		AND D2.CODE = E.NAICSCODE

	WHERE O.ORGPERMID IN (4295866480, 4295876746, 4295905573, 4295907168)
