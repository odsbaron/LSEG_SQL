/*
	DATASTREAM 2 - CORPORATE ACTIONS
	--------------------------------------------
	These queries return the changes data, such as cusips, isins, name changes, and more.  Some of these are 
	entitled separately
		
	MAINTENANCE LOG
	Date			Developer		Action		Notes
	------------------------------------------------------------------------------
	2009-01-15		J_CRAWFORD		CREATED		EDITED LATER FOR DS2 AND X MAPPING TABLES

*/

-- QUERY 1; CUSIP CHANGES
SELECT		G.ID 
	,	G.SECCODE
	,	G.NAME
	,	C.STARTDATE
	,	C.ENDDATE
	,	C.CUSIP
	
FROM		SECMSTRX G
JOIN		SECMAPX M
	ON	M.SECCODE = G.SECCODE
	AND	M.VENTYPE = 33
	AND	M.RANK = 1
JOIN		DS2CUSIPCHG C		-- CUSIP CHANGES
	ON	C.INFOCODE = M.VENCODE
WHERE		G.ID = 'C'



--QUERY 2; TICKER/NAME CHANGES
SELECT		G.ID 
	,	G.SECCODE
	,	G.NAME
	,	C.STARTDATE
	,	C.ENDDATE
	,	C.TICKER

FROM		SECMSTRX G
JOIN		SECMAPX M
	ON	M.SECCODE = G.SECCODE
	AND	M.VENTYPE = 33

JOIN		DS2MNEMCHG C		-- DATASTREAM TICKER/MNEMONIC CHANGES
	ON	C.INFOCODE = M.VENCODE
WHERE		G.ID = 'C'
