/*---------------------------------------------------------------------------------------------------------------------------------------------------
	STARMINE COMBINED ALPHA MODEL (CAM) UNIVERSE FILTER
	---------------------------------------------------------------------------------------------------------------------------------------------------
	THIS QUERY RETURNS A GLOBAL UNIVERSE OF BOTH THE TOP AND BOTTOM DECILES OF CAM SCORES ON A SPECIFIC DATE.

    THE QUERY FILTERS HE UNIVERSE BASED ON MARKET CAP AND AVERAGE TRADING VOLUME THRESHOLDS.  ALL SECURITY MARKET CAPS ARE CONVERTED INTO USD.

	ADJUSTED CLOSE PRICE IS ALSO INCLUDED, IN LOCAL CURRENCY.

    DATASTREAM IS USED AS THE SOURCE FOR PRICING AND MARKET CAPS
	
	**NOTE CAM TABLE NAMES ARE REGIONAL SPECIFIC WITH SEPARATE LICENSING.
	
	USE SMACAMAM FOR AMERICAS.  
	USE SMACAMEA FOR EUROPE/MIDDLE EAST/AFRICA
	USE SMACAMAP FOR ASIA PACIFIC


	MAINTENANCE LOG
	DATE			   DEVELOPER			ACTION						        	NOTES
	-------------------------------------------------------------------------------------------------------------------------------------
	AUG 2020		ANDREW JACOBS		CREATED			
	SEPT 2020	    ANDREW JACOBS	  MODIFIED QUERY				MODIFIED QUERY TO UTILIZE SECID FOR MAPPING
	MAR 2024	    ANDREW JACOBS	  REFACTOR QUERY				REFACTOR TO GET TOP/BOTTOM DECILES AND MAKE ALL MKT CAPS INTO USD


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
----------------------------------------------------------------------------------------------------------------------------------------------------*/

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