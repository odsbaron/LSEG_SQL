/*
SECURITY MASTER - GLOBAL
--------------------------------------------

THIS QUERY RETURNS THE VENCODES FOR EACH VENDOR TYPE.  GIVEN AN ID, WHAT DOES IT MAP TO?

	MAINTENANCE LOG
	DATE			DEVELOPER			ACTION		NOTES
	------------------------------------------------------------------------------
	JAN 2012		HIROSHI SHIRATORI	CREATION

-----------------------------------------------------------------------------------------
*/

SELECT		M.ID
	,		M.SECCODE
	,		M.SEDOL
	,		M.NAME
	,		MP.RANK
	,		MP.EXCHANGE
	,		MP.VENCODE
	,		MP.VENTYPE
	,		V.VENNAME
FROM		GSECMSTRX M
JOIN		GSECMAPX MP
ON			MP.SECCODE = M.SECCODE
JOIN		SECVENTYPE V -- HOLDS  THE VENTYPES INFORMATION
ON			V.VENTYPE = MP.VENTYPE
WHERE		ID = '@VODAF1'
AND MP.VENTYPE != 30 AND MP.VENTYPE != 42 --32 -GEM,  42 --IBESX

