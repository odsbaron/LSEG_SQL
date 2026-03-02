/*
	IDC GLOBAL
	--------------------------------------------
	THIS QUERY RETURNS ALL DIVIDENDS FOR TOYOTA ALONG WITH THE RATE IN USD AND ADJUSTED.
		
	MAINTENANCE LOG
	DATE			DEVELOPER		ACTION		NOTES
	------------------------------------------------------------------------------
	2013-08-15		BWALLER			CREATED
	2014-03-12		BWALLER			ADDED ISNULL FOR USD ADJUSTED TO ACCOUNT FOR NON-CASH DIVS

*/

SELECT  MR.ID
,                             MR.SEDOL
,                             MR.NAME
,                             D.EXDATE
,                             D.RECDATE
,                             D.PAYDATE
,                             D.ENTDATE
,                             D.GROSSRATE AS 'GROSS_RAW'
,                             C2.DESC_ AS 'CURRENCY'
,                             ISNULL((D.GROSSRATE * A.FACTOR)/FX.RATE,D.GROSSRATE) AS 'GROSS_USD_ADJ'
,                             CASE DIVTYPE 
                                             WHEN 1 THEN 'CASHDIV'
                                             ELSE 'NONCASHDIV'
                              END AS 'DIVTYPE'
,                             C.DESC_ AS 'PAYTYPE'

FROM    GSECMSTRX MR
JOIN      GSECMAPX MP
               ON         MP.SECCODE = MR.SECCODE
               AND MP.VENTYPE = 1
JOIN      GPRCDIV D
               ON         D.CODE = MP.VENCODE
               AND              D.EXDATE BETWEEN MP.STARTDATE AND MP.ENDDATE
JOIN      GPRCADJ A
               ON         A.CODE = D.CODE
               AND D.EXDATE BETWEEN A.STARTDATE AND A.ENDDATE
LEFT JOIN            GPRCEXR FX
               ON         FX.CURRENCY_ = D.CURRENCY_
               AND FX.DATE_ = (SELECT MAX(DATE_) FROM GPRCEXR WHERE CURRENCY_ = FX.CURRENCY_ AND DATE_ <= D.EXDATE)
JOIN      GPRCCODE C
               ON         C.TYPE_ = 78
               AND D.PAYTYPE = C.CODE
JOIN      GPRCCODE C2
               ON C2.TYPE_ = 6
               AND C2.CODE = D.CURRENCY_

WHERE MR.ID = '@ROYAL11'
ORDER BY D.EXDATE
