/*
#### WORLDSCOPE POINT-IN-TIME###

Worldscope and Worldscope Point-in-Time are accessed via different vendor codes
in QA Direct.  Note Worldscope uses VenType 10 and WS PIT uses VenType 35.  
Worldscope PIT identifiers are unique and may not match the WS IDs found in WS Standardized. 
Below is an example of retrieval of both for IBM.

Licenses Required:  Worldscope Standardized and Worldscope Point-in-Time

Date_             Author                  Comments                    Edits
------------------------------------------------------------------------------------
2012 OCT			JEN KIBBON
*/

SELECT
	SR.ID
,	SR.NAME
,	WO.CODE [WS_CODE]
,	WO.WSID [WS_WSID]
,	SP1.RANK [WS_RANK]
,	WP.CODE [WSPIT_CODE]
,	WP.WSID [WSPIT_WSID]
,	SP2.RANK [WSPIT_RANK]
FROM	SECMSTRX SR -- North America
	JOIN SECMAPX SP1
ON	SP1.SECCODE = SR.SECCODE
	AND SR.TYPE_ =1 
	AND SP1.VENTYPE = 10		-- WS
	JOIN WSINFO WO
ON	WO.CODE = SP1.VENCODE
	JOIN SECMAPX SP2
ON	SP2.SECCODE = SR.SECCODE
	AND SR.TYPE_ = 1
	AND SP2.VENTYPE = 35		-- WS PIT
	JOIN WSPITINFO WP
ON	WP.CODE = SP2.VENCODE
WHERE	SR.seccode in (SELECT s.PrcCode AS SecCode--,p.VenCode AS IDCCode
FROM IdxSpCmp c
JOIN Prc.IdxSec s ON s.Code = c.SecCode AND s.Vendor = 1 
-- Add JOIN to SecMapX here if you need the vencode and not the SecCode for your universe testing
--JOIN SecMapX p ON p.SecCode = s.PrcCode AND p.VenType = 1 AND p.Exchange = 1 
WHERE	c.Date_ = '2023-10-02' AND c.IdxCode = 203)
--WHERE SR.ID = 'BFCF.A'

