/*
	WS Total Assets
	--------------------------------------------

    This query takes a given domestic ID and returns total assets quarterly data from Worldscope

		
	MAINTENANCE LOG
	Date			Developer			Action		Notes
	------------------------------------------------------------------------------
	2012-01-06	GREG MONEGRO            CREATED
	2013-11-08	RAMSUNDAR GANESAN		AADED X TABLES/POSTED

*/



DECLARE	@ID	VARCHAR(20)
SET	@ID	= 'IBM' -- IBM

SELECT 		S.ID
	,	S.CUSIP
	,	S.NAME
	,	D.FREQ
	,	D.SEQ
	,	D.YEAR_
	,	D.DATE_
	,	D.VALUE_
	,	I.NAME AS ITEM
FROM 		 DBO.SECMSTRX S
	JOIN	 DBO.SECMAPX M
		ON	M.SECCODE = S.SECCODE
		AND	M.VENTYPE = 10 -- Worldscope
	JOIN	 DBO.WSNDATA D
		ON	D.CODE = M.VENCODE
	JOIN	 DBO.WSITEM I
		ON	I.NUMBER = D.ITEM
WHERE		S.ID = @ID
	AND	I.NUMBER = 2999 -- Total Assets
	AND	D.FREQ = 'Q' -- Annual data
ORDER BY	D.YEAR_, D.SEQ


