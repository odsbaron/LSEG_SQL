/*
	Datastream Exchange Rate Triangulation
	--------------------------------------------
	This query returns a CAD to USD fxrate (C.MIDRATE).  This rate is not available prior to 1994 but we can 
	triangulate the CAD to GBP and GBP to USD rates to derive it.  This can always be done using more popular
	currencies when the target currency pairing has limited data.
			
	MAINTENANCE LOG
	Date			Developer		Action		Notes
	------------------------------------------------------------------------------
	2013-07-18		BWALLER			CREATED

*/

SELECT * FROM DS2FXCODE WHERE EXRATEINTCODE IN (264, 2404, 761)

SELECT
       F.EXRATEDATE
,      F.MIDRATE AS CAD_GBP
,      F2.MIDRATE AS GBP_USD
,      C.MIDRATE AS CAD_USD
,      ISNULL(ROUND(C.MIDRATE,6),ROUND(F.MIDRATE * F2.MIDRATE,6)) AS CONV_CAD_USD

FROM	DS2FXRATE F

JOIN	DS2FXRATE F2
		ON	F.EXRATEDATE = F2.EXRATEDATE
		AND F.EXRATEINTCODE = 264 --CAD to GBP
		AND F2.EXRATEINTCODE = 2404 --GBP to USD

LEFT JOIN	DS2FXRATE C
		ON  C.EXRATEDATE = F.EXRATEDATE
		AND C.EXRATEINTCODE = 761 --CAD to USD