/*
	STARMINE COMBINED ALPHA MODEL (CAM) DEEP HISTORY SCORES WITH COMPONENT SCORES:
	--------------------------------------------------------------------------------------------------------------------------------
	THESE QUERIES PRODUCE AN EVOLUTION OF PRICE HISTORY AND CAM SCORES.  IT ALSO INCLUDES REGIONAL SCORE COMPONENTS THAT COMPRISE 
	THE CAM REGION SCORE.  PRICES ARE TAKEN FROM PRIMARY EXCHANGE IN DATASTREAM.
	
	**NOTE TABLE NAMES ARE REGIONAL SPECIFIC WITH SEPARATE LICENSING.  
	
	USE SMACAMAM FOR AMERICAS.  
	USE SMACAMEA FOR EUROPE/MIDDLE EAST/AFRICA
	USE SMACAMAP FOR ASIA PACIFIC
	
    ╒════════════════════════╤═══════════════╕
    │ CAM COMPONENT          │  ITEM NUMBER  │
    ╞════════════════════════╪═══════════════╡
    │ INSTRINSIC_VALUE_RANK  │      142      │
    │ RELATIVE_VALUE_RANKS   │      146      │
    │ ANALYST_REVISION_MODEL │      44       │
    │ PRICE_MOMEMTUM         │      161      │
    │ SMART_HOLDINGS         │      177      │
    │ EARNINGS_QUALITY       │      19       │
    ╘════════════════════════╧═══════════════╛


		
	MAINTENANCE LOG
	DATE			   DEVELOPER			ACTION						NOTES
	---------------------------------------------------------------------------------------------------------------------------------
	AUG 2020		ANDREW JACOBS		CREATED			



    STARMINE CAM WEIGHTS
    ╒═════════════════════════╤═══════╤════════════╤═══════════════════════╤══════════════════════╤════════════════════╤══════════════════╤══════════════════╤═══════════════════╕
    │ Region                  │  ARM  │  Price Mo  │  Intrinsic Valuation  │  Relative Valuation  │  Earnings Quality  │  Short Holdings  │  Short Interest  │  Insider Filings  │
    ╞═════════════════════════╪═══════╪════════════╪═══════════════════════╪══════════════════════╪════════════════════╪══════════════════╪══════════════════╪═══════════════════╡
    │ Developed Asia Ex-Japan │  0.3  │    0.2     │         0.15          │         0.15         │        0.1         │       0.1        │       nan        │        nan        │
    │ Developed Europe        │  0.3  │    0.2     │         0.125         │        0.125         │        0.2         │       0.05       │       nan        │        nan        │
    │ Emerging Markets        │  0.3  │    0.2     │         0.15          │         0.15         │        0.1         │       0.1        │       nan        │        nan        │
    │ Japan                   │ 0.35  │    0.05    │         0.25          │         0.25         │        0.05        │       0.05       │       nan        │        nan        │
    │ United States           │  0.2  │    0.05    │         0.17          │         0.17         │        0.12        │       0.12       │       0.12       │       0.12        │
    ╘═════════════════════════╧═══════╧════════════╧═══════════════════════╧══════════════════════╧════════════════════╧══════════════════╧══════════════════╧═══════════════════╛					0.12						0.12

                                                                                                                                                                                                                                                                                                                            */


/*---------------------------------------------------TOYOTA-----------------------------------------------------*/
SELECT dinfo.CmpName,
       ident.RIC,
       ident.CmpCtry,
       gsmx.Sedol,
       ident.QuotePermID,
       ident.InstrumentPermID,
       ident.OrgPermID,
       smmap.SecID,
       apcam.CalcDate,
       pprc.ISOCurrCode,
       pprc.Close_ * ADJ.CumAdjFactor AS 'ADJ_CLOSE',
       apcam.CAMRegRank,
       apcam.CAMCtryRank,
       apcam.CAMSectRank,
       apcam.CAMIndRank,
       ivap.Value_ AS 'INTRINSIC_VALUATION_SCORE',
       rvap.Value_ AS 'RELATIVE_VALUATION_SCORE',
       armsap.Value_ AS 'ANALYST_REVISION_SCORE',
       moap.Value_ AS 'PRICE_MOMENTUM_SCORE',
       shap.Value_ AS 'SMART_HOLDINGS',
       eqap.Value_ AS 'EARNINGS_QUALITY'
FROM GSecMstrX gsmx
JOIN PermSecMapX pmapx ON pmapx.SecCode = gsmx.SecCode AND pmapx.EntType = 55 AND pmapx.RegCode = 0 AND pmapx.Rank = (
                                                                                                                         SELECT MIN(p.Rank)
                                                                                                                         FROM PermSecMapX p
                                                                                                                         WHERE p.SecCode = pmapx.SecCode AND
                                                                                                                               p.RegCode = pmapx.RegCode AND
                                                                                                                               p.EntType = pmapx.EntType AND
                                                                                                                               p.EntPermID = pmapx.EntPermID
                                                                                                                     )
JOIN SMAIdent ident ON ident.QuotePermID = pmapx.EntPermID
JOIN SMAMap smmap ON smmap.QuotePermID = ident.QuotePermID
JOIN SM2DInfo dinfo ON dinfo.SecId = smmap.SecID
JOIN SMACAMAp apcam ON apcam.QuotePermID = smmap.QuotePermID
    -- INTRINSIC VALUE MODEL
LEFT JOIN SM2DIVAP ivap ON ivap.SecId = smmap.SecID AND ivap.Item = 142 --INTRINSIC VALUE REGION RANK
    AND ivap.FscPeriod = 0 AND apcam.CalcDate BETWEEN ivap.StartDate AND ISNULL(ivap.EndDate, GETDATE())
    -- RELATIVE VALUE MODEL
LEFT JOIN SM2DIVAP rvap ON rvap.SecId = smmap.SecID AND rvap.Item = 146 --RELATIVE VALUE REGION RANK
    AND rvap.FscPeriod = 0 AND apcam.CalcDate BETWEEN rvap.StartDate AND ISNULL(rvap.EndDate, GETDATE())
    --ANALYST REVISION MODEL (ARM)
LEFT JOIN SM2DARMAAP armsap ON armsap.SecId = smmap.SecID AND armsap.Item = 44 --ANALYST REVISION SCORE (REGIONAL)
    AND apcam.CalcDate BETWEEN armsap.StartDate AND ISNULL(armsap.EndDate, GETDATE())
    --PRICE MOMENTUM MODEL
LEFT JOIN SM2DVMoAP moap ON moap.SecId = smmap.SecID AND moap.Item = 161 --PRICE MOMENTUM (REGION SCORE)
    AND apcam.CalcDate BETWEEN moap.StartDate AND ISNULL(moap.EndDate, GETDATE())
    --SMART HOLDINGS MODEL
LEFT JOIN Sm2DSHAp shap ON shap.SecId = smmap.SecID AND shap.Item = 177 --SMART HOLDINGS (REGION SCORE)
    AND apcam.CalcDate BETWEEN shap.StartDate AND ISNULL(shap.EndDate, GETDATE())
    --EARNINGS QUALITY MODEL
LEFT JOIN SM2DEQAP eqap ON eqap.SecId = smmap.SecID AND eqap.Item = 119 --EARNINGS QUALITY (REGION SCORE)
    AND eqap.FscPeriod = 19 -- CURRENT FISCAL PEROID
    AND apcam.CalcDate BETWEEN eqap.StartDate AND ISNULL(eqap.EndDate, GETDATE())
    -- DATASTREAM MAPPING
JOIN GSecMapX dsmap ON dsmap.SecCode = gsmx.SecCode AND dsmap.VenType = 33
    -- PRIMARY PRICING
JOIN DS2PrimQtPrc pprc ON pprc.InfoCode = dsmap.VenCode AND pprc.MarketDate = apcam.CalcDate
    -- ADJUST FOR SPLITS/SPLINOFFS
JOIN DS2Adj ADJ
     ON ADJ.InfoCode = pprc.InfoCode AND pprc.MarketDate BETWEEN ADJ.AdjDate AND ISNULL(ADJ.EndAdjDate, GETDATE()) AND
        ADJ.AdjType = 2
WHERE gsmx.Id = '@TOYOT17'
ORDER BY apcam.CalcDate DESC;


/*---------------------------------------------------AMAZON-------------------------------------------------------------*/
SELECT dinfo.CmpName,
       ident.RIC,
       ident.CmpCtry,
       smx.Sedol,
       smmap.QuotePermID,
       smmap.PriQuotePermID,
       ident.InstrumentPermID,
       ident.OrgPermID,
       smmap.SecID,
       amcam.CalcDate,
       DSPRC.ISOCurrCode,
       DSPRC.Close_ * ADJ.CumAdjFactor AS 'ADJ_CLOSE',
       amcam.CAMRegRank,
       amcam.CAMCtryRank,
       amcam.CAMSectRank,
       amcam.CAMIndRank,
       ivam.Value_ AS 'INTRINSIC_VALUATION_SCORE',
       rvam.Value_ AS 'RELATIVE_VALUATION_SCORE',
       armsam.Value_ AS 'ANALYST_REVISION_SCORE',
       moam.Value_ AS 'PRICE_MOMENTUM_SCORE',
       sham.Value_ AS 'SMART_HOLDINGS',
       eqam.Value_ AS 'EARNINGS_QUALITY'
FROM SecMstrX smx
JOIN PermSecMapX pmapx ON pmapx.SecCode = smx.SecCode AND pmapx.EntType = 55 AND pmapx.RegCode = 1 AND pmapx.Rank = (
                                                                                                                        SELECT MIN(p.Rank)
                                                                                                                        FROM PermSecMapX p
                                                                                                                        WHERE p.SecCode = pmapx.SecCode AND
                                                                                                                              p.RegCode = pmapx.RegCode AND
                                                                                                                              p.EntType = pmapx.EntType AND
                                                                                                                              p.EntPermID = pmapx.EntPermID
                                                                                                                    )
JOIN SMAIdent ident ON ident.QuotePermID = pmapx.EntPermID
JOIN SMAMap smmap ON smmap.QuotePermID = ident.QuotePermID
JOIN SM2DInfo dinfo ON dinfo.SecId = smmap.SecID
JOIN SMACAMAm amcam ON amcam.QuotePermID = smmap.QuotePermID
    --INTRINSIC VALUE MODEL
LEFT JOIN SM2DIVAM ivam ON ivam.SecId = smmap.SecID AND ivam.Item = 142 --INTRINSIC VALUE REGION RANK
    AND ivam.FscPeriod = 0 AND amcam.CalcDate BETWEEN ivam.StartDate AND ISNULL(ivam.EndDate, GETDATE())
    --RELATIVE VALUE MODEL
LEFT JOIN SM2DIVAM rvam ON rvam.SecId = smmap.SecID AND rvam.Item = 146 --RELATIVE VALUE REGION RANK
    AND rvam.FscPeriod = 0 AND amcam.CalcDate BETWEEN rvam.StartDate AND ISNULL(rvam.EndDate, GETDATE())
    --ANALYST REVISION MODEL (ARM)
LEFT JOIN SM2DARMAAM armsam ON armsam.SecId = smmap.SecID AND armsam.Item = 44 --ANALYST REVISION SCORE (REGIONAL)
    AND amcam.CalcDate BETWEEN armsam.StartDate AND ISNULL(armsam.EndDate, GETDATE())
    --PRICE MOMENTUM MODEL
LEFT JOIN SM2DVMoAM moam ON moam.SecId = smmap.SecID AND moam.Item = 161 --PRICE MOMENTUM (REGION SCORE)
    AND amcam.CalcDate BETWEEN moam.StartDate AND ISNULL(moam.EndDate, GETDATE())
    --SMART HOLDINGS MODEL
LEFT JOIN Sm2DSHAm sham ON sham.SecId = smmap.SecID AND sham.Item = 177 --SMART HOLDINGS (REGION SCORE)
    AND amcam.CalcDate BETWEEN sham.StartDate AND ISNULL(sham.EndDate, GETDATE())
    --EARNINGS QUALITY MODEL
LEFT JOIN SM2DEQAM eqam ON eqam.SecId = smmap.SecID AND eqam.Item = 119 --EARNINGS QUALITY (REGION SCORE)
    AND eqam.FscPeriod = 19 -- CURRENT FISCAL PEROID
    AND amcam.CalcDate BETWEEN eqam.StartDate AND ISNULL(eqam.EndDate, GETDATE())
    -- DATASTREAM MAPPING
JOIN SecMapX DSMAP ON DSMAP.SecCode = smx.SecCode AND DSMAP.VenType = 33
    -- PRIMARY PRICING
JOIN DS2PrimQtPrc DSPRC ON DSPRC.InfoCode = DSMAP.VenCode AND DSPRC.MarketDate = amcam.CalcDate
    -- ADJUST FOR SPLITS/SPLINOFFS
JOIN DS2Adj ADJ
     ON ADJ.InfoCode = DSPRC.InfoCode AND DSPRC.MarketDate BETWEEN ADJ.AdjDate AND ISNULL(ADJ.EndAdjDate, GETDATE()) AND
        ADJ.AdjType = 2
WHERE smx.Id = 'AMZN'
ORDER BY amcam.CalcDate DESC;


/*---------------------------------------------------ADIDAS--------------------------------------------------------------*/

SELECT dinfo.CmpName,
       ident.RIC,
       ident.CmpCtry,
       gsmx.Sedol,
       smmap.QuotePermID,
       smmap.PriQuotePermID,
       ident.InstrumentPermID,
       ident.OrgPermID,
       smmap.SecID,
       eacam.CalcDate,
       DSPRC.ISOCurrCode,
       DSPRC.Close_ * ADJ.CumAdjFactor AS 'ADJ_CLOSE',
       eacam.CAMRegRank,
       eacam.CAMCtryRank,
       eacam.CAMSectRank,
       eacam.CAMIndRank,
       ivea.Value_ AS 'INTRINSIC_VALUATION_SCORE',
       rvea.Value_ AS 'RELATIVE_VALUATION_SCORE',
       armsea.Value_ AS 'ANALYST_REVISION_SCORE',
       moea.Value_ AS 'PRICE_MOMENTUM_SCORE',
       shea.Value_ AS 'SMART_HOLDINGS',
       eqea.Value_ AS 'EARNINGS_QUALITY'
FROM GSecMstrX gsmx
JOIN PermSecMapX pmapx ON pmapx.SecCode = gsmx.SecCode AND pmapx.EntType = 55 AND pmapx.RegCode = 0 AND pmapx.Rank = (
                                                                                                                         SELECT MIN(p.Rank)
                                                                                                                         FROM PermSecMapX p
                                                                                                                         WHERE p.SecCode = pmapx.SecCode AND
                                                                                                                               p.RegCode = pmapx.RegCode AND
                                                                                                                               p.EntType = pmapx.EntType AND
                                                                                                                               p.EntPermID = pmapx.EntPermID
                                                                                                                     )
JOIN SMAIdent ident ON ident.QuotePermID = pmapx.EntPermID
JOIN SMAMap smmap ON smmap.QuotePermID = ident.QuotePermID
JOIN SM2DInfo dinfo ON dinfo.SecId = smmap.SecID
JOIN SMACAMEa eacam ON eacam.QuotePermID = smmap.QuotePermID
    --INTRINSIC VALUE MODEL
LEFT JOIN SM2DIVEA ivea ON ivea.SecId = smmap.SecID AND ivea.Item = 142 --INTRINSIC VALUE REGION RANK
    AND ivea.FscPeriod = 0 AND eacam.CalcDate BETWEEN ivea.StartDate AND ISNULL(ivea.EndDate, GETDATE())
    --RELATIVE VALUE MODEL
LEFT JOIN SM2DIVEA rvea ON rvea.SecId = smmap.SecID AND rvea.Item = 146 --RELATIVE VALUE REGION RANK
    AND rvea.FscPeriod = 0 AND eacam.CalcDate BETWEEN rvea.StartDate AND ISNULL(rvea.EndDate, GETDATE())
    --ANALYST REVISION MODEL (ARM)
LEFT JOIN SM2DARMAEA armsea ON armsea.SecId = smmap.SecID AND armsea.Item = 44 --ANALYST REVISION SCORE (REGIONAL)
    AND eacam.CalcDate BETWEEN armsea.StartDate AND ISNULL(armsea.EndDate, GETDATE())
    --PRICE MOMENTUM MODEL
LEFT JOIN SM2DVMoEA moea ON moea.SecId = smmap.SecID AND moea.Item = 161 --PRICE MOMENTUM (REGION SCORE)
    AND eacam.CalcDate BETWEEN moea.StartDate AND ISNULL(moea.EndDate, GETDATE())
    --SMART HOLDINGS MODEL
LEFT JOIN Sm2DSHEa shea ON shea.SecId = smmap.SecID AND shea.Item = 177 --SMART HOLDINGS (REGION SCORE)
    AND eacam.CalcDate BETWEEN shea.StartDate AND ISNULL(shea.EndDate, GETDATE())
    --EARNINGS QUALITY MODEL
LEFT JOIN SM2DEQEA eqea ON eqea.SecId = smmap.SecID AND eqea.Item = 119 --EARNINGS QUALITY (REGION SCORE)
    AND eqea.FscPeriod = 19 -- CURRENT FISCAL PEROID
    AND eacam.CalcDate BETWEEN eqea.StartDate AND ISNULL(eqea.EndDate, GETDATE())
    -- DATASTREAM MAPPING
JOIN GSecMapX DSMAP ON DSMAP.SecCode = gsmx.SecCode AND DSMAP.VenType = 33
    -- PRIMARY PRICING
JOIN DS2PrimQtPrc DSPRC ON DSPRC.InfoCode = DSMAP.VenCode AND DSPRC.MarketDate = eacam.CalcDate
    -- ADJUST FOR SPLITS/SPLINOFFS
JOIN DS2Adj ADJ
     ON ADJ.InfoCode = DSPRC.InfoCode AND DSPRC.MarketDate BETWEEN ADJ.AdjDate AND ISNULL(ADJ.EndAdjDate, GETDATE()) AND
        ADJ.AdjType = 2
WHERE gsmx.Id = '@ADIDA1'
ORDER BY eacam.CalcDate DESC;