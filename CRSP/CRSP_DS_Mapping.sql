/*
	CRSP - BASIC MAPPING
	--------------------------------------------
	This query returns shows the work around for CRSP mapping. Due to Licensing we can not map directing to the CRSP database. 
	Here we have mapped by cusip to the Datstream Database. 
		
	MAINTENANCE LOG
	Date			Developer			Action		Notes
	------------------------------------------------------------------------------
	2014-07-31		JPAUNICKA			CREATED


*/


SELECT 
	M.ID,
	H.PERMNO AS CRSP_CODE,
	H.HCUSIP,
	H.HTICKER,
	H.HCOMNAM
	
FROM   
	SECMSTRX AS M
	JOIN
	SECMAPX AS MP
		ON MP.SECCODE = M.SECCODE
		AND M.TYPE_ = 1 -- NA Equity
		and Exchange = 1 -- US
		AND MP.VENTYPE = 33
	JOIN
	DS2CUSIPCHG AS I
		ON I.INFOCODE = MP.VENCODE
	JOIN 
	CRSHDR AS H
		ON H.HCUSIP = I.CUSIP
   
WHERE  M.ID = 'IBM'
