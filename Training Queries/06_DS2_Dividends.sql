/*
	Training Query 7 - Datastream Dividends 
	--------------------------------------------
	
	
	MAINTENANCE LOG
	Date			Developer			Action		Notes
	------------------------------------------------------------------------------
	2013-11-13		BWALLER				CREATED
*/ 

-- QUERY 1
SELECT		G.ID 
	,	G.SECCODE
	,	G.NAME
	,	D.DIVTYPECODE
	,	DT.DESC_ AS DIVTYPEDESC
	,	D.EFFECTIVEDATE
	,	D.RECORDDATE
	,	D.PAYDATE
	,	D.DIVRATE
	,	D.TAXMARKER -- 'N' = NET;  'G' = GROSS
	,	D.ISOCURRCODE
	,	d.infocode
FROM		GSECMSTRX G
JOIN		GSECMAPX M
	ON	M.SECCODE = G.SECCODE
	AND	M.VENTYPE = 33
JOIN		DS2DIV D
	ON	D.INFOCODE = M.VENCODE
JOIN		DS2XREF DT
	ON	DT.CODE = D.DIVTYPECODE
	AND	DT.TYPE_ = 8

WHERE		G.ID = '@TOYOT17'
ORDER BY EFFECTIVEDATE DESC


