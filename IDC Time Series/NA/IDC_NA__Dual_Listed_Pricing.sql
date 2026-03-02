/*
	IDC NORTH AMERICA DUAL LISTED PRICING 
	------------------------------------------------------------------------------------------------------------
	THIS QUERY TAKES A GIVEN CUSIP AND RETURNS ITS UNADJUSTED PRICING HISTORY FROM THE US, CANADA OR BOTH IF DUAL
	LISTED.
		
	MAINTENANCE LOG
	DATE			DEVELOPER			ACTION		NOTES
	------------------------------------------------------------------------------------------------------------
	2013-07-22	BWALLER			CREATED

*/
DECLARE @CUSIP AS VARCHAR(8)
SET @CUSIP = '88490310'

SELECT	MX.ID
,		MX.CUSIP
,		P.DATE_
,		P.CLOSE_
,		'US' AS REGION
FROM              SECMSTRX MX
      JOIN        SECMAPX MP1
            ON    MP1.SECCODE = MX.SECCODE
            AND   MX.TYPE_ = 1
            AND   MP1.VENTYPE = 1
            AND   MP1.EXCHANGE = 1 -- US PRICING
		
      JOIN		PRC.PRCDLY P
			ON	P.CODE = MP1.VENCODE
			AND P.DATE_ BETWEEN MP1.STARTDATE AND MP1.ENDDATE
WHERE MX.CUSIP = @CUSIP

UNION

SELECT	MX.ID
,		MX.CUSIP
,		P.DATE_
,		P.CLOSE_
,		'CAN' AS REGION
FROM              SECMSTRX MX
      JOIN        SECMAPX MP2
            ON    MP2.SECCODE = MX.SECCODE
            AND   MX.TYPE_ = 1
            AND   MP2.VENTYPE = 1
            AND   MP2.EXCHANGE = 2 -- CANADIAN PRICING
		
      JOIN		CPRCDLY P
			ON	P.CODE = MP2.VENCODE
		    AND P.DATE_ BETWEEN MP2.STARTDATE AND MP2.ENDDATE
WHERE MX.CUSIP = @CUSIP		
			
ORDER BY DATE_,REGION