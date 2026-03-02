/*
#### WORLDSCOPE POINT-IN-TIME###

This query compares Annual Sales and Update Type Codes between Worldscope and Worldscope PIT.
Worldscope will only have the final values for each Frequency for a given fiscal period, while Worldscope PIT will retain all update types and codes as they 
changed through time.

Licenses Required:  Worldscope Point-in-Time and Worldscope
Install Required:  Worldscope SQL Views

Date_             Author                  Comments                    Edits
------------------------------------------------------------------------------------
2017 MAY			REMEK JAKIMOW
*/

-------------- QUERY 1 ---------------------
--WS STD Annual Sales

SELECT 		S.ID
	,	S.SEDOL
	,	INFO.WSID
	,	S.NAME
	,	D.CODE
	,	D.YEAR_	
	,	D.FREQ 
	,	CASE WHEN D.FREQ = 'A' THEN 'ANNUAL' WHEN D.FREQ = 'B' THEN 'RESTATED' END AS 'FREQ'
	,	D.SEQ
	,	D2.VALUE_ AS FPE
	,	D.VALUE_
	,	I.NAME AS ITEM
	,	C.DESC_ AS UPDATETYPEDESC
FROM 		 VW_SECURITYMASTERX S
	JOIN	 VW_WSCOMPANYMAPPING M
		ON	M.SECCODE = S.SECCODE
		AND	M.TYP = S.TYP
	JOIN	 DBO.WSINFO INFO
		ON   INFO.CODE = M.VENCODE
	JOIN	 DBO.WSNDATA D
		ON	D.CODE = M.VENCODE
	JOIN	 DBO.WSITEM I
		ON	I.NUMBER = D.ITEM
	JOIN	DBO.WSDDATA D2
		ON  D2.CODE = D.CODE
		AND D2.FREQ = D.FREQ
		AND D2.YEAR_ = D.YEAR_
		AND D2.SEQ = D.SEQ
		AND D2.ITEM = 5350
	LEFT JOIN WSSDATA WD				-- fetch the update type code from the short string table
		ON WD.CODE = M.VENCODE
		AND WD.ITEM = 7034 -- update indicator (prelim, final, flash, FAST, etc)
		AND WD.YEAR_ = D.YEAR_
		AND WD.SEQ = D.SEQ			
		AND WD.FREQ = D.FREQ
	
    LEFT JOIN WSCODE C				-- get long text description of update type indicator
		ON C.FIELD = WD.ITEM
		AND C.VALUE_ = WD.VALUE_	
		
--WHERE		S.ID in ('BAC','CECE')
WHERE		S.ID in ('BAC')
	AND	I.NUMBER = 1001 -- Net Sales or Revenue
	AND	D.FREQ in ('A','B') -- Annual data
	AND D.YEAR_ = 2015
ORDER BY	D.YEAR_, D.SEQ, D.FREQ


-------------- QUERY 2 ---------------------
--WSPIT Annual Sales

SELECT
	M.ID
,	M.SEDOL
,	I.WSID
,	I.NAMELONG
,	S.POINTDATE
,	S.CODE
,	S.FISCALPRD
,	C.DESC_ AS FREQ
,	CASE WHEN C.DESC_ = 'A' THEN 'ANNUAL' WHEN C.DESC_ = 'B' THEN 'RESTATED' END AS 'FREQ'
,	S.CALPRDENDDATE
,	S.VALUE_
,	ITEM.NAME_
,	CASE WHEN CD2.DESC_ IS NULL THEN 'Final' ELSE CD2.DESC_ END AS UPDATETYPEDESC
FROM SECMSTRX M
	JOIN SECMAPX P
		ON	P.SECCODE = M.SECCODE
		AND	P.VENTYPE = 35	-- WORLDSCOPE PIT
		AND	P.RANK = 1
	JOIN WSPITINFO I
		ON	I.CODE = P.VENCODE
	JOIN WSPITFINVAL S
		ON	S.CODE = I.CODE
		AND	S.ITEM = 1001	-- SALES
	JOIN WSPITITEM ITEM
		ON  ITEM.ITEM = S.ITEM
	JOIN WSPITCODE C
		ON	C.CODE = S.FREQCODE
		AND	C.TYPE_ = 11
		AND	C.DESC_ in ('A','B')
	LEFT JOIN WSPITCALPRD D
		ON	D.CODE = I.CODE
		AND	D.POINTDATE = S.POINTDATE
		AND	D.FREQCODE = S.FREQCODE
		AND	D.FISCALPRD = S.FISCALPRD
	LEFT JOIN WSPITCODE CD2
		ON CD2.CODE = D.UPDTYPECODE 
		AND CD2.TYPE_ = 13			
--WHERE M.ID in ('BAC','CECE')
WHERE M.ID in ('BAC')
AND S.CALPRDENDDATE in ('20151231')
ORDER BY M.ID, S.POINTDATE, D.PRDENDDATE

		--select * from wspitcalprd where code = 20804 and freqcode in (1,2) and fiscalprd = 2015
