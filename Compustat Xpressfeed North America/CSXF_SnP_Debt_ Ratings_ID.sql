/*
	Compustat Xpressfeed North America - Ratings Data
	--------------------------------------------
-- This query takes a given domestic ID and returns short and long term debt ratings for the company
MAINTENANCE LOG
	Date			Developer			Action		Notes
	------------------------------------------------------------------------------
	2009		GREG MONEGRO		CREATED
	2012		RAMSUNDAR GANESAN	EDITED			ADDED X MAPPING
	2013		KUMAR KESHAR		EDITED			ADEED S.TYPE_=1 CONDITION		
*/
DECLARE	@ID	VARCHAR(20)
SET	@ID	= 'AIG' -- AIG

SELECT 		S.ID
	,	S.CUSIP
	,	S.NAME
	,	D.DATADATE
	,	D.SPSTICRM AS SHORT_TERM_RATING
	,	D.SPLTICRM AS LONG_TERM_RATING
FROM 		 DBO.SECMSTRX S
	JOIN	 DBO.SECMAPX M
		ON	M.SECCODE = S.SECCODE
		AND	M.VENTYPE = 4 -- Compustat XF
		AND S.TYPE_=1 ---Equity
		AND	M.RANK = 1
	JOIN	 DBO.CSVSECURITY V
		ON	V.SECINTCODE = M.VENCODE
	JOIN	 DBO.CSADSPRATE D -- Monthly Debt Ratings
		ON	D.GVKEY = V.GVKEY
WHERE		S.ID = @ID
ORDER BY	D.DATADATE DESC