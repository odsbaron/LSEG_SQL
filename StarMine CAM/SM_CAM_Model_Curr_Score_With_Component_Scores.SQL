/*
	STARMINE COMBINED ALPHA MODEL (CAM) CURRENT SCORE WITH COMPONENT SCORES:
	--------------------------------------------------------------------------------------------------------------------------------
	THESE QUERIES PRODUCE THE MOST CURRENT CAM SCORES ALONG WITH THE REGIONAL SCORE COMPONENTS THAT COMPRISE THE CAM REGION SCORE
	THEY WILL MIMIC THE SCORES YOU SEE IN WORKSPACE.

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


    STARMINE CAM WEIGHTS
    ╒═════════════════════════╤═══════╤════════════╤═══════════════════════╤══════════════════════╤════════════════════╤══════════════════╤══════════════════╤═══════════════════╕
    │ Region                  │  ARM  │  Price Mo  │  Intrinsic Valuation  │  Relative Valuation  │  Earnings Quality  │  Short Holdings  │  Short Interest  │  Insider Filings  │
    ╞═════════════════════════╪═══════╪════════════╪═══════════════════════╪══════════════════════╪════════════════════╪══════════════════╪══════════════════╪═══════════════════╡
    │ Developed Asia Ex-Japan │  0.3  │    0.2     │         0.15          │         0.15         │        0.1         │       0.1        │                  │                   │
    │ Developed Europe        │  0.3  │    0.2     │         0.125         │        0.125         │        0.2         │       0.05       │                  │                   │
    │ Emerging Markets        │  0.3  │    0.2     │         0.15          │         0.15         │        0.1         │       0.1        │                  │                   │
    │ Japan                   │ 0.35  │    0.05    │         0.25          │         0.25         │        0.05        │       0.05       │                  │                   │
    │ United States           │  0.2  │    0.05    │         0.17          │         0.17         │        0.12        │       0.12       │       0.12       │       0.12        │
    ╘═════════════════════════╧═══════╧════════════╧═══════════════════════╧══════════════════════╧════════════════════╧══════════════════╧══════════════════╧═══════════════════╛


	MAINTENANCE LOG
	DATE			   DEVELOPER			ACTION						NOTES
	---------------------------------------------------------------------------------------------------------------------------------
	AUG 2020		ANDREW JACOBS		CREATED
	FEB 2024        ANDREW JACOBS       REFACTORED

*/


/*---------------------------------------------------APPLE-----------------------------------------------------*/

SELECT smx.SecCode,
       smx.Id,
       dinfo.CmpName,
       ident.RIC,
       ident.CmpCtry,
       smx.Cusip,
       smx.Sedol,
       ident.QuotePermID,
       ident.InstrumentPermID,
       ident.OrgPermID,
       smmap.SecID,
       amcam.CalcDate,
       amcam.CAMRegRank,
       amcam.CAMCtryRank,
       amcam.CAMSectRank,
       amcam.CAMIndRank,
       ivam.Value_ AS INTRINSIC_VALUATION_SCORE,
       rvam.Value_ AS RELATIVE_VALUATION_SCORE,
       armsam.Value_ AS ANALYST_REVISION_SCORE,
       moam.Value_ AS PRICE_MOMENTUM_SCORE,
       sham.Value_ AS SMART_HOLDINGS,
       eqam.Value_ AS EARNINGS_QUALITY
FROM SecMstrX smx
JOIN PermSecMapX pmapx ON pmapx.SecCode = smx.SecCode AND pmapx.RegCode = 1 AND pmapx.EntType = 55 AND pmapx.Rank = (
                                                                                                                        SELECT MIN(p.Rank)
                                                                                                                        FROM PermSecMapX p
                                                                                                                        WHERE p.SecCode = pmapx.SecCode AND
                                                                                                                              p.RegCode = pmapx.RegCode AND
                                                                                                                              p.EntType = pmapx.EntType AND
                                                                                                                              p.EntPermID = pmapx.EntPermID
                                                                                                                    )
JOIN SMAIdent ident ON ident.QuotePermID = pmapx.EntPermID
JOIN SMAMap smmap ON smmap.QuotePermID = ident.QuotePermID AND smmap.PriQuotePermID = smmap.QuotePermID -- Exclude inconsistent early AMERS history to get current CAM score.
JOIN SM2DInfo dinfo ON dinfo.SecId = smmap.SecID
JOIN SMACAMAm amcam ON amcam.QuotePermID = smmap.QuotePermID AND amcam.CalcDate = (
                                                                                      SELECT MAX(CalcDate)
                                                                                      FROM SMACAMAm c
                                                                                      WHERE c.QuotePermID = amcam.QuotePermID
                                                                                  )
    -- Intrinsic Value Model
LEFT JOIN SM2DIVAM ivam ON ivam.SecId = smmap.SecID AND ivam.Item = 142 --INTRINSIC VALUE REGION RANK
    AND ivam.StartDate = (
                             SELECT MAX(StartDate) FROM SM2DIVAM WHERE SecId = smmap.SecID AND Item = 142
                         )
    -- Relative Value Model
LEFT JOIN SM2DIVAM rvam ON rvam.SecId = smmap.SecID AND rvam.Item = 146 --RELATIVE VALUE REGION RANK
    AND rvam.StartDate = (
                             SELECT MAX(StartDate) FROM SM2DIVAM WHERE SecId = rvam.SecId AND Item = rvam.Item
                         )
    -- Analyst Revision Model (ARM)
LEFT JOIN SM2DARMAAM armsam ON armsam.SecId = smmap.SecID AND armsam.Item = 44 --ANALYST REVISION SCORE (REGIONAL)
    AND armsam.StartDate = (
                               SELECT MAX(StartDate) FROM SM2DARMAAM WHERE SecId = armsam.SecId AND Item = armsam.Item
                           )
    -- Price Momentum Model
LEFT JOIN SM2DVMoAM moam ON moam.SecId = smmap.SecID AND moam.Item = 161 --PRICE MOMENTUM (REGION SCORE)
    AND moam.StartDate = (
                             SELECT MAX(StartDate) FROM SM2DVMoAM WHERE SecId = moam.SecId AND Item = moam.Item
                         )
    -- Smart Holdings Model
LEFT JOIN Sm2DSHAm sham ON sham.SecId = smmap.SecID AND sham.Item = 177 --SMART HOLDINGS (REGION SCORE)
    AND sham.StartDate = (
                             SELECT MAX(StartDate) FROM Sm2DSHAm WHERE SecId = sham.SecId AND Item = sham.Item
                         )
    -- Earnings Quality Model
LEFT JOIN SM2DEQAM eqam ON eqam.SecId = smmap.SecID AND eqam.Item = 119 --EARNINGS QUALITY (REGION SCORE)
    AND eqam.FscPeriod = 19 AND -- CURRENT FISCAL PEROID
                           eqam.StartDate = (
                                                SELECT MAX(StartDate)
                                                FROM SM2DEQAM
                                                WHERE SecId = eqam.SecId AND Item = eqam.Item
                                            )
WHERE smx.Id = 'AAPL';


/*---------------------------------------------------SIEMENS-----------------------------------------------------*/

SELECT gsmx.SecCode,
       gsmx.Id,
       dinfo.CmpName,
       ident.RIC,
       ident.CmpCtry,
       gsmx.Cusip,
       gsmx.Sedol,
       ident.QuotePermID,
       ident.InstrumentPermID,
       ident.OrgPermID,
       ident.EstimatePermID,
       smmap.SecID,
       eacam.CalcDate,
       eacam.CAMRegRank,
       eacam.CAMCtryRank,
       eacam.CAMSectRank,
       eacam.CAMIndRank,
       ivea.Value_ AS INTRINSIC_VALUATION_SCORE,
       rvea.Value_ AS RELATIVE_VALUATION_SCORE,
       armsea.Value_ AS ANALYST_REVISION_SCORE,
       moea.Value_ AS PRICE_MOMENTUM_SCORE,
       shea.Value_ AS SMART_HOLDINGS,
       eqea.Value_ AS EARNINGS_QUALITY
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
JOIN SMACAMEa eacam ON eacam.QuotePermID = pmapx.EntPermID AND eacam.CalcDate = (
                                                                                    SELECT MAX(CalcDate)
                                                                                    FROM SMACAMEa
                                                                                    WHERE QuotePermID = pmapx.EntPermID
                                                                                )
JOIN SM2DInfo dinfo ON dinfo.SecId = smmap.SecID
    -- Intrinsiv Value Model
LEFT JOIN SM2DIVEA ivea ON ivea.SecId = smmap.SecID AND ivea.Item = 142 --INTRINSIC VALUE REGION RANK
    AND ivea.StartDate = (
                             SELECT MAX(StartDate) FROM SM2DIVEA WHERE SecId = ivea.SecId AND Item = ivea.Item
                         )
    -- Relative Value Model
LEFT JOIN SM2DIVEA rvea ON rvea.SecId = smmap.SecID AND rvea.Item = 146 --RELATIVE VALUE REGION RANK
    AND rvea.StartDate = (
                             SELECT MAX(StartDate) FROM SM2DIVEA WHERE SecId = rvea.SecId AND Item = rvea.Item
                         )
    -- Analyst Revision Model (ARM)
LEFT JOIN SM2DARMAEA armsea ON armsea.SecId = smmap.SecID AND armsea.Item = 44 AND --ANALYST REVISION SCORE (REGIONAL)
                               armsea.StartDate = (
                                                      SELECT MAX(StartDate)
                                                      FROM SM2DARMAEA
                                                      WHERE SecId = armsea.SecId AND Item = armsea.Item
                                                  )
    -- Price Momentum Model
LEFT JOIN SM2DVMoEA moea ON moea.SecId = smmap.SecID AND moea.Item = 161 --PRICE MOMENTUM (REGION SCORE)
    AND moea.StartDate = (
                             SELECT MAX(StartDate) FROM SM2DVMoEA WHERE SecId = moea.SecId AND Item = moea.Item
                         )
    -- Smart Holdings Model
LEFT JOIN Sm2DSHEa shea ON shea.SecId = smmap.SecID AND shea.Item = 177 --SMART HOLDINGS (REGION SCORE)
    AND shea.StartDate = (
                             SELECT MAX(StartDate) FROM Sm2DSHEa WHERE SecId = shea.SecId AND Item = shea.Item
                         )
    -- Earnings Quality Model
LEFT JOIN SM2DEQEA eqea ON eqea.SecId = smmap.SecID AND eqea.Item = 119 AND --EARNINGS QUALITY (REGION SCORE)
                           eqea.FscPeriod = 19 -- CURRENT FISCAL PEROID
    AND eqea.StartDate = (
                             SELECT MAX(StartDate) FROM SM2DEQEA WHERE SecId = eqea.SecId AND Item = eqea.Item
                         )
WHERE gsmx.Id = '@SIEME18';

/*---------------------------------------------------TOYOTA-----------------------------------------------------*/

SELECT mstrx.SecCode,
       mstrx.Id,
       dinfo.CmpName,
       ident.RIC,
       ident.CmpCtry,
       mstrx.Sedol,
       ident.QuotePermID,
       ident.InstrumentPermID,
       ident.OrgPermID,
       ident.EstimatePermID,
       smmap.SecID,
       apcam.CalcDate,
       apcam.CAMRegRank,
       apcam.CAMCtryRank,
       apcam.CAMSectRank,
       apcam.CAMIndRank,
       ivap.Value_ INTRINSIC_VALUATION_SCORE,
       rvap.Value_ RELATIVE_VALUATION_SCORE,
       armsap.Value_ ANALYST_REVISION_SCORE,
       moap.Value_ PRICE_MOMENTUM_SCORE,
       shap.Value_ SMART_HOLDINGS,
       eqap.Value_ EARNINGS_QUALITY
FROM (
         SELECT smx.SecCode, smx.Id, smx.Sedol, 1 RegCode
         FROM SecMstrX smx
         WHERE smx.Type_ = 1
         UNION ALL
         SELECT gsmx.SecCode, gsmx.Id, gsmx.Sedol, 0 RegCode
         FROM GSecMstrX gsmx
     ) mstrx
JOIN PermSecMapX pmapx
     ON pmapx.SecCode = mstrx.SecCode AND pmapx.EntType = 55 AND pmapx.RegCode = mstrx.RegCode AND pmapx.Rank = (
                                                                                                                    SELECT MIN(p.Rank)
                                                                                                                    FROM PermSecMapX p
                                                                                                                    WHERE p.SecCode = pmapx.SecCode AND
                                                                                                                          p.RegCode = pmapx.RegCode AND
                                                                                                                          p.EntType = pmapx.EntType AND
                                                                                                                          p.EntPermID = pmapx.EntPermID
                                                                                                                )
JOIN SMAIdent ident ON ident.QuotePermID = pmapx.EntPermID
JOIN SMAMap smmap ON smmap.QuotePermID = ident.QuotePermID
    -- CAM
JOIN SMACAMAp apcam ON apcam.QuotePermID = smmap.QuotePermID AND apcam.CalcDate = (
                                                                                      SELECT MAX(CalcDate)
                                                                                      FROM SMACAMAp c
                                                                                      WHERE c.QuotePermID = apcam.QuotePermID
                                                                                  )
    -- MAP TO OTHER STARMINE MODELS
JOIN SM2DInfo dinfo ON dinfo.SecId = smmap.SecID
    --INTRINSIC VALUE MODEL
LEFT JOIN SM2DIVAP ivap ON ivap.SecId = smmap.SecID AND ivap.Item = 142 --INTRINSIC VALUE REGION RANK
    AND ivap.StartDate = (
                             SELECT MAX(StartDate) FROM SM2DIVAP WHERE SecId = ivap.SecId AND Item = ivap.Item
                         )
    --RELATIVE VALUE MODEL
LEFT JOIN SM2DIVAP rvap ON rvap.SecId = smmap.SecID AND rvap.Item = 146 --RELATIVE VALUE REGION RANK
    AND rvap.StartDate = (
                             SELECT MAX(StartDate) FROM SM2DIVAP WHERE SecId = rvap.SecId AND Item = rvap.Item
                         )
    --ANALYST REVISION MODEL (ARM)
LEFT JOIN SM2DARMAAP armsap ON armsap.SecId = smmap.SecID AND armsap.Item = 44 --ANALYST REVISION SCORE (REGIONAL)
    AND armsap.StartDate = (
                               SELECT MAX(StartDate) FROM SM2DARMAAP WHERE SecId = armsap.SecId AND Item = armsap.Item
                           )
    --PRICE MOMENTUM MODEL
LEFT JOIN SM2DVMoAP moap ON moap.SecId = smmap.SecID AND moap.Item = 161 --PRICE MOMENTUM (REGION SCORE)
    AND moap.StartDate = (
                             SELECT MAX(StartDate) FROM SM2DVMoAP WHERE SecId = moap.SecId AND Item = moap.Item
                         )
    --SMART HOLDINGS MODEL
LEFT JOIN Sm2DSHAp shap ON shap.SecId = smmap.SecID AND shap.Item = 177 --SMART HOLDINGS (REGION SCORE)
    AND shap.StartDate = (
                             SELECT MAX(StartDate) FROM Sm2DSHAp WHERE SecId = shap.SecId AND Item = shap.Item
                         )
    --EARNINGS QUALITY MODEL
LEFT JOIN SM2DEQAP eqap ON eqap.SecId = smmap.SecID AND eqap.Item = 119 --EARNINGS QUALITY (REGION SCORE)
    AND eqap.FscPeriod = 19 -- CURRENT FISCAL PEROID
    AND eqap.StartDate = (
                             SELECT MAX(StartDate) FROM SM2DEQAP WHERE SecId = eqap.SecId AND Item = eqap.Item
                         )
WHERE mstrx.Id = '@TOYOT17';