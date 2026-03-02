/*
	THOMSON REUTERS CDS DATA
	--------------------------------------------
	UTILIZE THE TRCDSSPREAD TABLE TO GET THE MID VALUES FOR A GIVEN INSTRUMENT CODE.
	THE BELOW QUERY PROVIDES MID VALUES OF IBM (FULL RESTRUCTURING SENIOR UNSECURED) 
	WITH TENOR OF 1 YEAR.  COMMENT OUT THE FILTER TO SHOW ALL TENORS FOR THE ISSUER.
		
	MAINTENANCE LOG
	DATE			DEVELOPER			ACTION		NOTES
	------------------------------------------------------------------------------
	JUN 2013		HARISHA RAO		CREATED
	OCT 2013		M_SERRAHN		POSTED
*/


SELECT I.InstrCode,
       I.IsrCode,
       I.InstrName,
       I.Ident,
       I.Tenor,
       I.SnrtyType,
       D.Desc_ AS SENIORITY_DESC,
       I.RestrcType,
       D1.Desc_ AS RESTRUCURING_DESC,
       I.ISOCurrCode,
       I.RIC,
       I.DSCode,
       S.Date_,
       S.MidValue
FROM TRCDSInstrument I
JOIN TRCDSDesc D ON I.SnrtyType = D.Code AND D.Type_ = 1
JOIN TRCDSDesc D1 ON I.RestrcType = D1.Code AND D1.Type_ = 2
JOIN TRCDSSpread S ON I.InstrCode = S.InstrCode
WHERE IsrCode = 241 AND I.InstrCode = 27442 -- LIMIT TO ONE INSTRUMENT
ORDER BY Tenor, Date_