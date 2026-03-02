/*
	---------------------------------------------------------------------------
	IBES V2 - Guidance Data sample for all Measures using Textual Data Table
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
,C.ACTIVATIONDATE
,C.SPEAKER
,C.TEXT
FROM TREINFO I
JOIN TREGUICOLTEXT C
ON C.ESTPERMID = I.ESTPERMID
AND I.ESTPERMID = 30064848647
JOIN TRECODE C1
ON C1.CODE = C.MEASURE
AND C1.CODETYPE = 5
ORDER BY C.PERENDDATE,C.SEGMENTNAME