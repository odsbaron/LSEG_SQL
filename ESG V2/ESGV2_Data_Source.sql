	/*

	ESG Data Source

	------------------------------------------------------------

	The query returns source information for the data points.

	------------------------------------------------------------

	Maintenance Log

	Date       Developer        Action         Notes
	------------------------------------------------
	2021-9-8   Meredith Shen    Created

	*/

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
	, D.[URL]
	, D.COMMENT

	FROM PERMORGREF R

	JOIN QAI2..ESGSOURCEMAP M -- SOURCE MAP
		ON R.ORGPERMID = M.ORGPERMID

	JOIN QAI2..ESGSTMTDET S
		ON M.ORGPERMID = S.ORGPERMID
		AND M.FY = S.FY

	JOIN QAI2..ESGITEM I
		ON M.ITEM = I.ITEM

	JOIN QAI2..ESGSOURCEDATA D -- DETAILED SOURCE INFORMATION
		ON M.SOURCEID = D.SOURCEID

	WHERE R.ORGPERMID = 4295860738 -- ATCO LTD
		AND M.FY = 2019

	ORDER BY I.TITLE