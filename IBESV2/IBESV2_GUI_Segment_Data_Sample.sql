/*
	---------------------------------------------------------------------------
	IBES V2 - Guidance Data sample for all Measures using Collected Data Table
	FOR ONE SEGMENT
	---------------------------------------------------------------------------
	New license Estimates Guidance Americas and Estimates Guidance ex-Americas
        Upgrade to version 7.27 is required
	
		MAINTENANCE LOG

	Date			Developer			Action		Notes
	-------------------------------------------------------------------
	Jul 2021		Sabarinathan		Created		

*/

SELECT I.ESTPERMID
,I.IBESTICKER
,C.PERTYPE
,C.PERENDDATE
,C.MEASURE
,C1.DESCRIPTION
,C.SEGMENTTYPE
,C.SEGMENTNAME
,C.EFFECTIVEDATE
,C.ACTIVATIONDATE
,C.SCALE
,C.DATAFORM
,C.VALUE1
,C.VALUE2
,SEG.SEGMENTSTARTDATE
,SEG.SEGMENTENDDATE
FROM TREINFO I
JOIN TREGUICOLDATA C
ON C.ESTPERMID = I.ESTPERMID
AND I.ESTPERMID= 30064848647 ----Microsoft
JOIN TRECODE C1
ON C1.CODE = C.MEASURE
AND C1.CODETYPE = 5
JOIN TREGUICOMPANYSEG SEG
ON SEG.ESTPERMID = C.ESTPERMID
AND SEG.SEGMENTTYPE = C.SEGMENTTYPE
AND SEG.SEGMENTNAME = C.SEGMENTNAME
AND SEG.SEGMENTNAME = 'INTELLIGENT CLOUD'
ORDER BY C.PERENDDATE,C.SEGMENTNAME