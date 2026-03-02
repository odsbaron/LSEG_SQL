/*
	DATASTREAM RZ CALCULATION 
	--------------------------------------------------------------------
 	THIS QUERY MANUALLY COMPUTES THE PRIMARY EXCHANGE RETURN INDEX(DS - 'RZ') FOR THE GIVEN INFOCODE
 	NOTES :
 	A) RZ IS COMPUTED ONLY WHERE THE CLOSE PRICE IS AVAILABLE .
 	B) THE RETURN INDEX AS PAID DATATYPE (RZ) USES THE EX-DATE.
 	C) THIS QUERY REQUIRES 'VW_DS2PRICING' AND 'VW_DS2FXCROSS' SQL VIEWS.

	MAINTENANCE LOG
	DATE			DEVELOPER			ACTION		NOTES
	------------------------------------------------------------------------------
	SEPT-2016		SANDEEP				CREATED
*/

IF OBJECT_ID('TEMPDB..##RZ_TAB') IS NOT NULL DROP TABLE ##RZ_TAB

DECLARE @INFOCODE int = 46241;

WITH CTE AS (
                SELECT I.MarketDate,
                       I.InfoCode,
                       INF.DsQtName AS NAME_,
                       I.Close_,
                       I.Currency AS PRC_CURR,
                       D.EffectiveDate,
                       D.DIVRATE,
                       D.ISOCurrCode AS DIVCURR,
                       F.ExRateDate,
                       1 / F.MidRate AS FX_RATE,
                       I.CumAdjFactor,
                       (I.Close_) AS ADJ_CLOSE,
                    /* CONVERT THE CURRENCY OF ADJUSTED DIV TO PRICING CCY WHERE DIV_CURR <> PRC_CURR*/
                       ISNULL((D.DIVRATE * I.CumAdjFactor / ISNULL(MidRate, 1)), 0) AS ADJ_DIV,
                       (I.Close_ + ISNULL(D.DIVRATE * I.CumAdjFactor / ISNULL(MidRate, 1), 0)) AS SUM_DIV_PRC

                FROM vw_Ds2Pricing I

                JOIN DS2CtryQtInfo INF ON INF.InfoCode = I.InfoCode

/* SUM MULTIPLE DIVIDENDS ON A GIVEN EFFECTIVE DATE */
                LEFT JOIN (
                              SELECT SUM(DivRate) AS DIVRATE, EffectiveDate, ISOCurrCode
                              FROM DS2Div
                              WHERE InfoCode = @INFOCODE
                              GROUP BY EffectiveDate, ISOCurrCode
                          ) D ON I.MarketDate = D.EffectiveDate

/* FETCH MAX EXCHANGE RATE DATES LESS THAN EQUAL TO PRICING DATE */
                LEFT JOIN (
                              SELECT MAX(ExRateDate) AS EXRATEDATE, FromCurrCode, ToCurrCode, RateType
                              FROM vw_Ds2FxCross
                              GROUP BY FromCurrCode, ToCurrCode, RateType
                          ) F1
                          ON F1.FromCurrCode = D.ISOCurrCode AND F1.ToCurrCode = I.Currency AND F1.RateType = 'SPOT' AND
                             F1.EXRATEDATE <= I.MarketDate

                LEFT JOIN vw_Ds2FxCross F
                          ON F.FromCurrCode = D.ISOCurrCode AND F.ToCurrCode = I.Currency AND F.RateType = 'SPOT' AND
                             F.ExRateDate = F1.EXRATEDATE

                WHERE I.InfoCode = @INFOCODE AND I.Close_ IS NOT NULL AND I.AdjType = 2 AND I.IsPrimExchQt = 'Y'

--AND I.MARKETDATE BETWEEN '2001-12-31' AND '2002-01-02'
            )
/* THE BELOW BLOCK COMPUTES THE RZ VALUES, THE FIRST RZ VALUE HAS BASE AS 100 */
SELECT D.*,
       LAG(D.ADJ_CLOSE, 1, 1) OVER (ORDER BY D.MarketDate) AS PREV_PRC,
       ROW_NUMBER() OVER (ORDER BY D.MarketDate) AS RN
INTO ##RZ_TAB
FROM CTE D

ALTER TABLE ##RZ_TAB
    ADD RZ float;

DECLARE @VAL float
DECLARE @I int
SET @VAL = 100
SET @I = 2

UPDATE ##RZ_TAB SET RZ = @VAL WHERE RN = 1 -- 1ST ROW AS 100

WHILE @I <= (
                SELECT COUNT(*)
                FROM ##RZ_TAB
            ) BEGIN
    SET @VAL = @VAL * (
                          SELECT (SUM_DIV_PRC / PREV_PRC)
                          FROM ##RZ_TAB
                          WHERE RN = @I
                      )
    UPDATE ##RZ_TAB SET RZ = @VAL WHERE RN = @I
    SET @I = @I + 1
END

SELECT MARKETDATE,INFOCODE,NAME_,ADJ_CLOSE,ADJ_DIV,RZ FROM ##RZ_TAB order by MARKETDATE;

