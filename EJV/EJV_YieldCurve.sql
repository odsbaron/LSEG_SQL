/*
 EJV FIXED INCOME
 --------------------------------------------------------------------
 THIS QUERY DISPLAYS THE YIELD CURVE ON A GIVEN DATE.  NOT ALL CURVE POINTIDS HAVE 
 ASSOCIATED INSTRUMENT CODES.   
 
	MAINTENANCE LOG
	DATE			DEVELOPER			ACTION		NOTES
	------------------------------------------------------------------------------
	SEPT 2012		H_SHIRATORI		CREATED
*/

--MSSQL
SELECT C.CurveId,
       C.LongName CURVENAME,
       C.ISOCurCode,
       C.PriCtryFl,
       C.YldCurveCode,
       CV.Desc_
--	,		C.YLDCURVESUBCODE
--	,		CVSB.DESC_
--	,		C.YLDCURVEINDCODE
--	,		IND.DESC_
        ,
       CP.PointID,
       B.InstrCode,
       CP.LongName CURVEPOINTNAME,
       CP.NomTermToMat
--	,		B.STARTDATE
--	,		B.ENDDATE
--	,		R.EFFDATE
--	,		R.CPNRATE
        ,
       P.TradeDate,
       P.Prc, -- PRICE QUOTED
       D.Desc_ AS PRICEDESC,
       P.PrcSrcCode,
       D2.Desc_ AS PRICESOURCE,
       P.MatCorpYld,
       P.WrstCorpYld,
       P.MatStdYld,
       P.WrstStdYld
FROM FIEJVCurve C
LEFT JOIN FIEJVDesc IND ON IND.Code = C.YldCurveIndCode AND IND.Type_ = 38
LEFT JOIN FIEJVDesc CV ON CV.Code = C.YldCurveCode AND CV.Type_ = 24
LEFT JOIN FIEJVDesc CVSB ON CVSB.Code = C.YldCurveSubCode AND CVSB.Type_ = 25
JOIN FIEJVCurvePoint CP ON CP.CurveId = C.CurveId
JOIN FIEJVCurveBenchmark B ON B.CurveId = CP.CurveId AND B.PointID = CP.PointID
LEFT JOIN FIEJVCpnFltRate R
          ON R.InstrCode = B.InstrCode AND R.EffDate BETWEEN B.StartDate AND ISNULL(B.EndDate, '1/1/2050')
LEFT JOIN FIEJVPRCDly P
          ON P.InstrCode = B.InstrCode AND P.TradeDate BETWEEN B.StartDate AND ISNULL(B.EndDate, '1/1/2050')
JOIN FIEJVPRCDesc D ON D.Code = P.PrcgMetCode AND D.Type_ = 4
JOIN FIEJVPRCDesc D2 ON D2.Code = P.PrcSrcCode AND D2.Type_ = 1
WHERE C.CurveId = 1 AND P.TradeDate = '7/1/11'
ORDER BY C.CurveId, CP.NomTermToMat;