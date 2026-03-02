/*
	---------------------------------------------------------------------------
	IBES V2 - Guidance Data sample for all Measures using Comparable Data Table
	---------------------------------------------------------------------------
	New license Estimates Guidance Americas and Estimates Guidance ex-Americas
        Upgrade to version 7.27 is required
	
		MAINTENANCE LOG
	Date			Developer		Action	   Notes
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
,C.VALUEDESCRIPTOR
,C2.DESCRIPTION
,C.UNIT
,C3.DESCRIPTION
,C.SCALE
,C.CURRENCYID
,C.NORMCURRENCYADJ
,C.COMPOUNDSPLITADJ
,C.VALUE1
,C.VALUE2
,C.MEANESTATDATE
FROM TREINFO I
JOIN TREGUICOMPDATA C
ON C.ESTPERMID = I.ESTPERMID
AND I.ESTPERMID = '30064853964' ----RAD
JOIN TRECODE C1
ON C1.CODE = C.MEASURE
AND C1.CODETYPE = 5
JOIN TRECODE C2
ON C2.CODE = C.VALUEDESCRIPTOR
AND C2.CODETYPE = 38
JOIN TRECODE C3
ON C3.CODE = C.UNIT
AND C3.CODETYPE = 37
ORDER BY C.PERENDDATE

