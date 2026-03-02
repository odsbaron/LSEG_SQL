/*
STARMINE CAM (COMBINED ALPHA MODEL) TRAINING QUERIES

THESE QUERIES OUTLINE EACH TABLE IN THE CAM CONTENT SET AND DETAILS HOW THEY ARE MAPPED AND USED.

DATE_             AUTHOR                  COMMENTS                                  EDITS
-------------------------------------------------------------------------------------------------
SEPT 2020        JUSTIN HOWARD
MAR 2024        ANDREW JACOBS           UPDATED QUERIES TO NEW VERSIONS
*/

--1.)
--BASIC MAPPING FOR CAM USING SECMASTER VIEW

--QUERY WILL LEVERAGE THE SECURITY MASTER VIEW TO CREATE A FULL UNIVERSE OF SECURITIES
--MAPPING IS BASED ON SYMBOLOGY QUOTE LEVEL, STARMINE, AND SYMBOLOGY NA INSTRUMENT MAPPING
--WE ARE JOINING THE SECURITY MASTER VIEW TO THE BEST MAPPING TEMP TABLE ON SECCODE AND TYP
--THIS BEST MAPPING TEMP TABLE WILL LOOK TO JOIN QUOTE LEVEL FIRST, SECID SECOND, AND INSTRUMENT LEVEL THIRD
--FROM THE BEST MAPPING TEMP TABLE YOU CAN JOIN SCORING TABLES ON QUOTEPERMID
--CAM SCORING IS BASED ON INSTRUMENT AND QUOTE LEVEL IDENTIFIERS, SO ORG LEVEL MAPPING SHOULD NOT BE USED

WITH SM_IDENT_PERMSECID AS ( -- QuotePermIDs and corresponding SECIDs where there is a valid Instrument
                               SELECT ident.QuotePermID, M.SecID
                               FROM SMAIdent ident
                               LEFT JOIN SMAMap M ON M.QuotePermID = ident.QuotePermID
                               WHERE ident.InstrumentPermID IS NOT NULL
                           ),
     SECURITYMAP AS ( -- Starmine Security Master Mapping Ventype 23
                               SELECT SecCode, VenType, VenCode, Rank, Exchange, StartDate, EndDate, 1 AS REGCODE
                               FROM SecMapX
                               WHERE VenType = 23 -- Starmine
                               UNION ALL
                               SELECT SecCode, VenType, VenCode, Rank, Exchange, StartDate, EndDate, 0 AS REGCODE
                               FROM GSecMapX
                               WHERE VenType = 23 -- Starmine
                           ),
     NO_SECCODE_SM_IDENT_PERMSECID
         AS ( -- Starmine SECIDs/QuotePermIDs where SECID mapping does not exist to Security Master
                               SELECT smmap.SecID, smmap.QuotePermID
                               FROM SMAMap smmap
                               LEFT JOIN SECURITYMAP V ON V.VenCode = smmap.SecID AND V.SecCode IS NULL
                           ),
     NO_SECCODE_SYM_MAP AS ( -- MAP MISSING QUOTEPERMID SECCODES THROUGH STARMINE SECID SECCODES
                               SELECT ident.QuotePermID,
                                      ident.InstrumentPermID,
                                      ident.OrgPermID,
                                      ident.RIC,
                                      ident.EstimatePermID,
                                      ident.CmpCtry
                               FROM SMAIdent ident
                               LEFT JOIN PermSecMapX pmapx ON pmapx.EntPermID = ident.QuotePermID AND pmapx.EntType = 55
                               WHERE pmapx.SecCode IS NULL
                           ),

     INST_NO_PERMSECID AS (-- MAP MISSING QUOTEPERMID AND SECID SECCODES USING INSTRUMENT PERMID (LIMIT INSTRUMENT TO ONLY NA)
                               SELECT NQ2.QuotePermID,
                                      NQ2.InstrumentPermID,
                                      NQ2.OrgPermID,
                                      NQ2.RIC,
                                      NQ2.EstimatePermID,
                                      NQ2.CmpCtry,
                                      nscd.SecID
                               FROM NO_SECCODE_SYM_MAP NQ2
                               LEFT JOIN NO_SECCODE_SM_IDENT_PERMSECID nscd ON nscd.QuotePermID = NQ2.QuotePermID
                           ),
     QUOTEPERMID_MAP AS ( -- 1ST LEVEL MAPPING -> QUOTEPERMIDS MAPPED TO SECCODES
                               SELECT ident.QuotePermID,
                                      ident.InstrumentPermID,
                                      ident.OrgPermID,
                                      ident.RIC,
                                      ident.EstimatePermID,
                                      ident.CmpCtry,
                                      sipsid.SecID,
                                      pmapx.RegCode,
                                      pmapx.SecCode,
                                      pmapx.EntType,
                                      pmapx.StartDate,
                                      1 MAP_RANK
                               FROM SMAIdent ident
                               JOIN PermSecMapX pmapx
                                    ON pmapx.EntPermID = ident.QuotePermID AND EntType = 55 AND pmapx.Rank = (
                                                                                                                 SELECT MIN(p.Rank)
                                                                                                                 FROM PermSecMapX p
                                                                                                                 WHERE p.SecCode = pmapx.SecCode AND
                                                                                                                       p.RegCode = pmapx.RegCode AND
                                                                                                                       p.EntType = pmapx.EntType AND
                                                                                                                       p.EntPermID = pmapx.EntPermID
                                                                                                             )
                               LEFT JOIN SM_IDENT_PERMSECID sipsid ON sipsid.QuotePermID = ident.QuotePermID
                               WHERE ident.InstrumentPermID IS NOT NULL
                           ),
     SM_SECID_MAP AS ( -- 2ND LEVEL MAPPING -> SECIDS MAPPED TO SECCODES
                               SELECT NQ.QuotePermID,
                                      NQ.InstrumentPermID,
                                      NQ.OrgPermID,
                                      NQ.RIC,
                                      NQ.EstimatePermID,
                                      NQ.CmpCtry,
                                      smmap.SecID,
                                      secmap.REGCODE,
                                      secmap.SecCode,
                                      NULL ENTTYPE,
                                      secmap.StartDate SECMAP_START,
                                      2 MAP_RANK
                               FROM NO_SECCODE_SYM_MAP NQ
                               JOIN SMAMap smmap ON smmap.QuotePermID = NQ.QuotePermID
                               JOIN SECURITYMAP secmap ON secmap.VenCode = smmap.SecID
                           ),
     INSTRUMENT_MAP AS ( -- 3RD LEVEL MAPPING -> INSTRUMENT PERMID MAPPED TO SECCODES
                               SELECT nsid.QuotePermID,
                                      nsid.InstrumentPermID,
                                      nsid.OrgPermID,
                                      nsid.RIC,
                                      nsid.EstimatePermID,
                                      nsid.CmpCtry,
                                      nsid.SecID,
                                      pmapx.RegCode,
                                      pmapx.SecCode,
                                      pmapx.EntType,
                                      pmapx.StartDate,
                                      3 MAP_RANK
                               FROM INST_NO_PERMSECID nsid
                               JOIN PermSecMapX pmapx
                                    ON pmapx.EntPermID = nsid.InstrumentPermID AND pmapx.EntType = 49 AND
                                       pmapx.RegCode = 1 AND pmapx.Rank = (
                                                                              SELECT MIN(p.Rank)
                                                                              FROM PermSecMapX p
                                                                              WHERE p.SecCode = pmapx.SecCode AND
                                                                                    p.RegCode = pmapx.RegCode AND
                                                                                    p.EntType = pmapx.EntType AND
                                                                                    p.EntPermID = pmapx.EntPermID
                                                                          )
                           ),
     CAMMAP AS (
                               SELECT map.QuotePermID,
                                      map.InstrumentPermID,
                                      map.OrgPermID,
                                      map.RIC,
                                      map.EstimatePermID,
                                      map.CmpCtry,
                                      map.SecID,
                                      map.RegCode,
                                      map.SecCode,
                                      map.EntType,
                                      map.MAP_RANK,
                                      CASE map.MAP_RANK
                                          WHEN 1
                                              THEN 'QuotePermID'
                                          WHEN 2
                                              THEN 'SECID'
                                          WHEN 3
                                              THEN 'InstrumentPermID'
                                      END MAPPING
                               FROM (
                                        SELECT *,
                                               ROW_NUMBER() OVER (PARTITION BY m.QuotePermID,m.RegCode, m.SecCode ORDER BY m.MAP_RANK) rn
                                        FROM (
                                                 SELECT *
                                                 FROM QUOTEPERMID_MAP qtmap
                                                 UNION
                                                 SELECT *
                                                 FROM SM_SECID_MAP sidmap
                                                 UNION
                                                 SELECT *
                                                 FROM INSTRUMENT_MAP instmap
                                             ) m
                                    ) map
                               WHERE map.rn = 1
                           )


SELECT *
FROM vw_SecurityMasterX A
JOIN CAMMAP B ON A.seccode = B.SecCode AND A.typ = IIF(B.RegCode = 1, 1, 6)
WHERE A.id = 'AAPL'

--2.)
--SCORING OF THE MODEL OCCURS IN THREE TABLES SEPARATED BY REGION SMACAMAM (AMER), SMACAMEA (EMEA), SMACAMAP (APAC)
--THESE REGIONS ARE SEPARATED BECAUSE EACH REASON USES SLIGHTLY DIFFERENT WEIGHTS DUE TO TRADING PATTERNS (EG. STARMINE FOUND THAT AMER INVESTORS FAVORED VALUE BASED INVESTING WHILE APAC FAVORED MOMENTUM INVESTING)
--NOTE THAT THE SCORING METHODOLOGY IS BASED ON REGION SO SECURITIES SHOULD NOT BE COMPARED ONE REGION TO THE NEXT
--EACH REGIONPERMID IS BROKEN UP INTO SEPARATE SECCTRYPERMIDS
--CAMREGRANK = RANKING RELATIVE TO QUOTES IN REGION
--CAMCTRYRANK = RANKING RELATIVE TO QUOTES IN COUNTRY
--CAMSECTRANK = RANKING RELATIVE TO QUOTES IN REGION AND ECON SECTOR (INDUSTRY BASED ON TRBC CODES)
--CAMINDRANK = RANKING RELATIVE TO QUOTES IN REGION AND TRBC INDUSTRY
SELECT TOP 1 * FROM SMACAMAm

SELECT TOP 1 * FROM SMACAMEa

SELECT TOP 1 * FROM SMACAMAp


--3.)
--IDENTIFIER TABLE
--RIC, QUOTEPERMID, INSTURMENT, ORG, ESTIMATE, COUNTRY
SELECT A.* FROM SMAIdent A WHERE OrgPermID = 4295914405

--PULL PRIMARY QUOTEPERMID USED IN SCORING TABLES
SELECT A.*, B.PriQuotePermID
FROM SMAIdent A
JOIN SMAMap B ON A.QuotePermID = B.QuotePermID
WHERE OrgPermID = 4295914405


--4.)
--USED FOR IDENTIFYING CERTAIN FIELDS CONTAINED IN THE CAM TABLES
-- REGIONPERMID: CODETYPE = 1 
-- SECCTRYPERMID: CODETYPE = 2
-- CMPCTRY: CODETYPE = 3
SELECT A.*, C.Description AS SECCOUNTRY, B.*
FROM SMAIdent A
JOIN SMACAMAm B ON A.QuotePermID = B.QuotePermID
JOIN SMACode C ON C.Code = B.SecCtryPermID AND C.CodeType = 2
WHERE A.QuotePermID = 55835357097 AND CalcDate = '2020-09-02'

SELECT A.*, C.Description AS SECCOUNTRY, B.*
FROM SMAIdent A
JOIN SMACAMAm B ON A.QuotePermID = B.QuotePermID
JOIN SMACode C ON C.Code = A.CmpCtry AND C.CodeType = 3
WHERE A.QuotePermID = 55835357097 AND CalcDate = '2020-09-02'


--POSSIBLE CUSTOMER USE CASE OF CREATING A UNIVERSE
--USE CASE USING CAM BEST MAPPING PRACTICE AND CAM RANKINGS AND DATASTREAM VALUES TO GENERATE UNIVERSE OF SECURITIES
--TOP/BOTTOM 10% OF SECURITIES BASED ON USD MARKET CAP AND AVG TRADING VOLUME
--AT LEAST 2 BILLION MARKET CAP
--500,000 IN TRADE VOLUME

DECLARE @upper_cutoff float = .90;

DECLARE @lower_cutoff float = .10;

DECLARE @target_date smalldatetime = '2020-09-29';

DECLARE @mktval int = 2000; -- in millions
DECLARE @avg_vol int = 500000; --average volume cutoff

WITH CAM AS ( -- ALL CAM Regions (1 = AMERS, 2 = EMEA, 3 = APAC)
                SELECT QuotePermID, CalcDate, CAMRegRank, CAMCtryRank, CAMSectRank, CAMIndRank, 1 REGION
                FROM SMACAMAm
                UNION ALL
                SELECT QuotePermID, CalcDate, CAMRegRank, CAMCtryRank, CAMSectRank, CAMIndRank, 2 REGION
                FROM SMACAMEa
                UNION ALL
                SELECT QuotePermID, CalcDate, CAMRegRank, CAMCtryRank, CAMSectRank, CAMIndRank, 3 REGION
                FROM SMACAMAp
            ),
     CAM_PERCRNK AS ( -- CAM Ranking Percentage
                SELECT cm.*,
                       smmap.SecID,
                       PERCENTILE_DISC(@upper_cutoff) WITHIN GROUP ( ORDER BY cm.CAMRegRank)
                                       OVER (PARTITION BY cm.REGION) DEC_90,
                       PERCENTILE_DISC(@lower_cutoff) WITHIN GROUP ( ORDER BY cm.CAMRegRank)
                                       OVER (PARTITION BY cm.REGION) DEC_10
                FROM CAM cm
                JOIN SMAMap smmap ON smmap.QuotePermID = cm.QuotePermID
                WHERE cm.CalcDate = @target_date AND cm.CAMRegRank IS NOT NULL
            ),
     SMSECURITYMAP AS ( -- Starmine Security Master Mapping Ventype 23
                SELECT SecCode, VenType, VenCode, Rank, Exchange, StartDate, EndDate, 1 AS REGCODE
                FROM SecMapX
                WHERE VenType = 23 AND Rank = 1
                UNION ALL
                SELECT SecCode, VenType, VenCode, Rank, Exchange, StartDate, EndDate, 0 AS REGCODE
                FROM GSecMapX
                WHERE VenType = 23 AND Rank = 1
            ),
     DSSECURITYMAP AS ( -- Datastream Security Master Mapping Ventype 33
                SELECT SecCode, VenType, VenCode, Rank, Exchange, StartDate, EndDate, 1 AS REGCODE
                FROM SecMapX
                WHERE VenType = 33 AND Rank = 1
                UNION ALL
                SELECT SecCode, VenType, VenCode, Rank, Exchange, StartDate, EndDate, 0 AS REGCODE
                FROM GSecMapX
                WHERE VenType = 33 AND Rank = 1
            ),
     AVG_VOLUME AS ( -- AVG Volume calculation
                SELECT *
                FROM (
                         SELECT pprc.InfoCode, AVG(pprc.Volume / adj.CumAdjFactor) AS AVG_VOLUME
                         FROM DS2PrimQtPrc pprc
                         JOIN DS2Adj adj ON adj.InfoCode = pprc.InfoCode AND
                                            pprc.MarketDate BETWEEN adj.AdjDate AND ISNULL(adj.EndAdjDate, pprc.MarketDate) AND
                                            adj.AdjType = 2
                         WHERE pprc.MarketDate <= @target_date
                         GROUP BY pprc.InfoCode
                     ) v
                WHERE v.AVG_VOLUME >= @avg_vol
            ),
     USDFX AS ( -- USD FX Rates
                SELECT fxcd.FromCurrCode, fxcd.ToCurrCode, fxrt.ExRateDate, fxrt.MidRate, d2xr.Desc_ FX_Source
                FROM DS2FXCode fxcd
                JOIN DS2FXRate fxrt ON fxrt.ExRateIntCode = fxcd.ExRateIntCode
                JOIN DS2XRef d2xr ON d2xr.Code = fxcd.SourceCode AND d2xr.Type_ = 4 --Source of FX Rate
                WHERE fxcd.SourceCode = 1231 -- 861 = WMR ,1231 = Refinitiv Rates
                  AND fxcd.RateTypeCode = 'SPOT' AND fxcd.ToCurrCode = 'USD'
            ),
     MARKETCAP AS ( -- USD Market Caps
                SELECT mcap.InfoCode,
                       mcap.ValDate,
                       IIF(exqt.ISOCurrCode = 'USD', mcap.ConsolMktVal, mcap.ConsolMktVal / fx.MidRate) MKTCAP_USD,
                       fx.MidRate,
                       fx.FX_Source
                FROM DS2MktVal mcap
                JOIN DS2ExchQtInfo exqt ON exqt.InfoCode = mcap.InfoCode AND exqt.IsPrimExchQt = 'Y'
                LEFT JOIN USDFX fx ON fx.FromCurrCode = exqt.ISOCurrCode AND fx.ExRateDate = mcap.ValDate
                WHERE mcap.ValDate = @target_date
            )
SELECT exqt.DsQtName,
       ident.RIC,
       camrnk.QuotePermID,
       ident.InstrumentPermID,
       ident.OrgPermID,
       camrnk.SecID,
       ident.CmpCtry,
       CAST(camrnk.CalcDate AS date) AS 'CALCDATE',
       pprc.ISOCurrCode,
       IIF(exqt.PriceUnit = 'E-02', (pprc.Close_ / 100) * adj.CumAdjFactor, pprc.Close_ * adj.CumAdjFactor) ADJ_CLOSE,
       mcap.MKTCAP_USD,
       vol.AVG_VOLUME,
       camrnk.CAMRegRank,
       camrnk.CAMCtryRank,
       camrnk.CAMSectRank,
       camrnk.CAMIndRank,
       camrnk.DEC_90,
       camrnk.DEC_10,
       CASE camrnk.REGION
           WHEN 1
               THEN 'AMERS'
           WHEN 2
               THEN 'EMEA'
           WHEN 3
               THEN 'APAC'
       END REGION,
       ex.ExchName
FROM CAM_PERCRNK camrnk
    -- ADDITIONAL IDENTIFIERS
JOIN SMAIdent ident ON ident.QuotePermID = camrnk.QuotePermID
    -- STARMINE SECID MAPPING
JOIN SMSECURITYMAP smine ON smine.VenCode = camrnk.SecID
    -- DATASTREAM MAPPING
JOIN DSSECURITYMAP dsmap
     ON dsmap.SecCode = smine.SecCode AND dsmap.VenType = 33 AND dsmap.REGCODE = smine.REGCODE AND dsmap.[RANK] = 1
JOIN DS2CtryQtInfo qtinfo ON qtinfo.InfoCode = dsmap.VenCode
    -- MAP TO DATASTREAM PRIMARY SECURITY
JOIN DS2Security sec ON sec.DsSecCode = qtinfo.DsSecCode AND sec.IsMajorSec = 'Y'
    -- PRIMARY PRICING
JOIN DS2PrimQtPrc pprc ON pprc.InfoCode = qtinfo.InfoCode AND pprc.MarketDate = camrnk.CalcDate
    -- MARKET CAP FILTERING
JOIN MARKETCAP mcap ON mcap.InfoCode = pprc.InfoCode AND mcap.ValDate = pprc.MarketDate AND mcap.MKTCAP_USD >= @mktval
-- EXCHANGE INFORMATION
JOIN DS2Exchange ex ON ex.ExchIntCode = pprc.ExchIntCode
JOIN DS2ExchQtInfo exqt ON exqt.InfoCode = pprc.InfoCode AND exqt.ExchIntCode = pprc.ExchIntCode
    -- ADJUST FOR SPLITS/SPINOFFS
JOIN DS2Adj adj
     ON adj.InfoCode = pprc.InfoCode AND pprc.MarketDate BETWEEN adj.AdjDate AND ISNULL(adj.EndAdjDate, GETDATE()) AND
        adj.AdjType = 2
    -- VOLUME FILTERING
JOIN AVG_VOLUME vol ON vol.InfoCode = pprc.InfoCode
WHERE camrnk.CAMRegRank > camrnk.DEC_90 OR camrnk.CAMRegRank < camrnk.DEC_10
ORDER BY CAMCtryRank DESC, mcap.MKTCAP_USD DESC, AVG_VOLUME DESC;