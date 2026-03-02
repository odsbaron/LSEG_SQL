/*
############# DATASTREAM EQUITY PRICING ##################

Requires a Datasream pricing license.

This query pulls out a simple daily total return percentage.  RI is a total return
index value beginning at 100 on the first pricing date of the security.  
Value is rounded to 5 decimals.

Date_            Author               comments                edits
----------------------------------------------------------------------
Oct 2013        Mary Ann Serrahn	Created
*/

SELECT
	G.ID
,	G.NAME
,	I.DSCODE
,	I.DSQTNAME
,	D.MARKETDATE
,	D.RI
,	D2.RI AS PREV_RI
,	ROUND(((D.RI - D2.RI)/D2.RI) * 100, 3) AS TOTRET_PCT_CHG 

FROM		GSECMSTRX G
JOIN		GSECMAPX M
	ON	M.SECCODE = G.SECCODE
	AND	M.VENTYPE = 33			-- DATASTREAM
	AND	M.RANK = 1
JOIN	DS2CTRYQTINFO I
	ON I.INFOCODE = M.VENCODE
JOIN DS2PRIMQTRI D
	ON D.INFOCODE = I.INFOCODE
LEFT JOIN DS2PRIMQTRI D2 
	ON D2.INFOCODE = I.INFOCODE
AND D2.MARKETDATE = (SELECT MAX(MARKETDATE) 
					FROM DS2PRIMQTRI 
					WHERE INFOCODE = D.INFOCODE 
					AND MARKETDATE < D.MARKETDATE)  -- 3.
WHERE	G.ID = '@VODAF1' -- VODAFONE
