/*
      DS2 TOTAL ADJUSTMENT
      --------------------------------------------
      THIS QUERY RETURNS THE DS2 PRIMARY EXCHANGE PRICES ADJUSTED FOR EVERYTHING (CASH DIVIDENDS AND TYPE 2 ADJ) FOR A GIVEN INFOCODE.
      METHODOLOGY SOURCE LINK: https://support.stockcharts.com/doku.php?id=policies:adjusted_data
      
      MAINTENANCE LOG
      DATE              DEVELOPER               ACTION            NOTES
      ------------------------------------------------------------------------------
      03/2016           ALESSIO FIUMANO'         CREATED
      04/2016			ALESSIO FIUMANO'		 IMPROVED
      05/2016			ALESSIO FIUMANO'		 MODIFIED THE ADJUSTMENT OF THE DIVIDEND
	  03/2025           YANTING YU				 ADDED SOURCECODE FOR FX RATE PART

*/
DECLARE @SourceCode varchar(5)
SET @SourceCode = '1231'---1231 IS FOR REFINITIV RATES AND 861 IS FOR WMR, USER SHOULD CHOOSE EITHER OF THEM UNDER THEIR LICENSE SUBSCRIPTION.

SELECT UU.InfoCode,
       UU.MarketDate,
       UU.ISOCurrCode,
       UU.Close_ AS UNADJ_CLOSE,
       TT.AdjDate,
       TT.EndAdjDate,
       TT.AdjType,
       TT.CumAdjFactor,
       UU.CUM_DIV_ADJ_FACT * ISNULL(TT.CumAdjFactor, 1) AS CUM_TOT_ADJ_FACT,
       UU.DIV_ADJ_CLOSE * ISNULL(TT.CumAdjFactor, 1) AS SPLIT_SPIN_DIV_ADJ_CLOSE
FROM (
         SELECT GG.*, HH.CUMDIVADJFACT AS CUM_DIV_ADJ_FACT, GG.Close_ * HH.CUMDIVADJFACT AS DIV_ADJ_CLOSE
         FROM DS2PrimQtPrc GG
         JOIN (
                  SELECT EE.MarketDate, EE.InfoCode, ISNULL(EXP(SUM(LOG(FF.DIVADJFACT))), 1) AS CUMDIVADJFACT
                  FROM DS2PrimQtPrc EE
                  OUTER APPLY (
                                  SELECT OO.EffectiveDate,
                                         OO.ISOCurrCode,
                                         OO.InfoCode,
                                         OO.MARK2,
                                         OO.ADJCLOSE,
                                         OO.PriceUnit,
                                         SUM(OO.DIVRATECONV) AS DIVRATESUM,
                                         CASE
                                             WHEN ISNULL((CASE
                                                              WHEN OO.PriceUnit = 'E-02' THEN OO.ADJCLOSE / 100
                                                              ELSE OO.ADJCLOSE
                                                          END - SUM(OO.DIVRATECONV)) / NULLIF(CASE
                                                                                                  WHEN OO.PriceUnit = 'E-02'
                                                                                                      THEN OO.ADJCLOSE / 100
                                                                                                  ELSE OO.ADJCLOSE
                                                                                              END, 0), 1) < 0 THEN NULL
                                             ELSE ISNULL((CASE
                                                              WHEN OO.PriceUnit = 'E-02' THEN OO.ADJCLOSE / 100
                                                              ELSE OO.ADJCLOSE
                                                          END - SUM(OO.DIVRATECONV)) / NULLIF(CASE
                                                                                                  WHEN OO.PriceUnit = 'E-02'
                                                                                                      THEN OO.ADJCLOSE / 100
                                                                                                  ELSE OO.ADJCLOSE
                                                                                              END, 0), 1)
                                         END AS DIVADJFACT
                                  FROM (
                                           SELECT AA.DivRate,
                                                  AA.EffectiveDate,
                                                  DD.ISOCurrCode,
                                                  AA.InfoCode,
                                                  AA.EventNum,
                                                  DD.MARK2,
                                                  (DD.Close_ * ISNULL(QQ.CumAdjFactor, 1)) AS ADJCLOSE,
                                                  NN.PriceUnit,
                                                  (AA.DivRate * ISNULL(PP.CumAdjFactor, 1)) / CASE
                                                                                                  WHEN
                                                                                                      (JJ.MidRate IS NULL OR WW.MidRate IS NULL) AND
                                                                                                      AA.ISOCurrCode =
                                                                                                      DD.ISOCurrCode
                                                                                                      THEN 1
                                                                                                  ELSE JJ.MidRate / WW.MidRate
                                                                                              END AS DIVRATECONV
                                           FROM DS2Div AA
                                           CROSS APPLY (
                                                           SELECT TOP 1 CC.MarketDate AS MARK2,
                                                                        CC.Close_,
                                                                        CC.ExchIntCode,
                                                                        CC.ISOCurrCode
                                                           FROM DS2PrimQtPrc CC
                                                           WHERE CC.InfoCode = AA.InfoCode
                                                             AND CC.MarketDate < AA.EffectiveDate
                                                             AND CC.Close_ IS NOT NULL
                                                           ORDER BY MarketDate DESC
                                                       ) DD --GET THE LAST PRICING DATE FOR THE BEFORE THE DIVIDEND EXDATE
                                           JOIN DS2ExchQtInfo NN
                                                ON NN.InfoCode = AA.InfoCode AND NN.ExchIntCode = DD.ExchIntCode
                                           LEFT JOIN DS2Adj PP ON PP.InfoCode = NN.InfoCode AND
                                                                  PP.AdjType = 2 --SPIN  AND SPLIT-OFF ADJUSTMENT
                                               AND
                                                                  DATEADD(DD, -1, AA.EffectiveDate) BETWEEN PP.AdjDate AND ISNULL(PP.EndAdjDate, '2077-01-01')
                                           LEFT JOIN DS2Adj QQ ON QQ.InfoCode = NN.InfoCode AND
                                                                  QQ.AdjType = 2 ----SPIN  AND SPLIT-OFF ADJUSTMENT
                                               AND DD.MARK2 BETWEEN QQ.AdjDate AND ISNULL(QQ.EndAdjDate, '2077-01-01')
                                           LEFT JOIN Ds2FxCode II
                                                     ON II.FromCurrCode = AA.ISOCurrCode AND II.ToCurrCode = 'GBP' AND
                                                        II.RateTypeCode = 'SPOT' AND II.SourceCode = @SourceCode
                                           LEFT JOIN DS2FXRate JJ
                                                     ON JJ.ExRateIntCode = II.ExRateIntCode AND JJ.ExRateDate = (
                                                                                                                    SELECT MAX(KK.ExRateDate)
                                                                                                                    FROM DS2FXRate KK
                                                                                                                    WHERE KK.ExRateIntCode = JJ.ExRateIntCode
                                                                                                                      AND KK.MidRate > 0
                                                                                                                      AND KK.ExRateDate <= DD.MARK2
                                                                                                                )
                                           LEFT JOIN Ds2FxCode VV
                                                     ON VV.FromCurrCode = DD.ISOCurrCode AND VV.ToCurrCode = 'GBP' AND
                                                        VV.RateTypeCode = 'SPOT' AND VV.SourceCode = @SourceCode
                                           LEFT JOIN DS2FXRate WW
                                                     ON WW.ExRateIntCode = VV.ExRateIntCode AND WW.ExRateDate = (
                                                                                                                    SELECT MAX(XX.ExRateDate)
                                                                                                                    FROM DS2FXRate XX
                                                                                                                    WHERE XX.ExRateIntCode = WW.ExRateIntCode
                                                                                                                      AND XX.MidRate > 0
                                                                                                                      AND XX.ExRateDate <= DD.MARK2
                                                                                                                )
                                           WHERE AA.InfoCode = EE.InfoCode AND AA.EffectiveDate <= GETDATE() --DECOMMENT THIS LINE IF YOU DON'T WANT TO ADJUST FOR FUTURE DIVIDENDS ALREADY ANNOUNCED
                                       ) OO --GET THE ADJUSTED CLOSE AND ADJUSTED DIVIDEND WITH FX CONVERSION
                                  WHERE EE.MarketDate < OO.EffectiveDate AND OO.InfoCode = EE.InfoCode
                                  GROUP BY OO.EffectiveDate, OO.ISOCurrCode, OO.InfoCode, OO.MARK2, OO.ADJCLOSE,
                                           OO.PriceUnit
                              ) FF --GET DIVIEND AJUSTMENT FACTOR
                  GROUP BY EE.MarketDate, EE.InfoCode
              ) HH --GET CUMULATIVE DIVIDEND ADJUSTMENT FACTOR
              ON GG.InfoCode = HH.InfoCode AND GG.MarketDate = HH.MarketDate
     ) UU
LEFT JOIN DS2Adj TT
          ON TT.InfoCode = UU.InfoCode AND UU.MarketDate BETWEEN TT.AdjDate AND ISNULL(TT.EndAdjDate, '2095-01-01') AND
             TT.AdjType = 2
WHERE UU.InfoCode = 39988 --MSFT
ORDER BY UU.MarketDate DESC