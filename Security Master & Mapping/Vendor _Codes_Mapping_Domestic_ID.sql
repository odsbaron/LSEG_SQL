/*
SECURITY MASTER - NORTH AMERICA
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
FROM		SECMSTRX M
JOIN		SECMAPX MP
ON			MP.SECCODE = M.SECCODE
--AND			MP.RANK = 1
AND				M.TYPE_ = 1
JOIN		SECVENTYPE V -- HOLDS  THE VENTYPES INFORMATION
ON			V.VENTYPE = MP.VENTYPE
WHERE		ID = 'IBM'
AND MP.VENTYPE != 30 AND MP.VENTYPE != 42 --32 -GEM,  42 --IBESX


