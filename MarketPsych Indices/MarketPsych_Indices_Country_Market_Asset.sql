/*
	--------------------------------------------------------------------------------
	MARKETPSYCH INDICES (RMI) 
	--------------------------------------------------------------------------------

	THIS QUERY SET PROVIDES COUNTRY MARKET ASSET SAMPLE QUERY

	MAINTENANCE LOG
	DATE			DEVELOPER				ACTION			NOTES
	--------------------------------------------------------------------------------
	JAN 2021		BRIAN LEUNG			CREATED
    Feb 2024        Andrew Jacobs       Refactor        Narrow Scope
*/


-- Country Market Assets index scores
SELECT mktinfo.*,
       mkt.DataType,
       c.Desc_ AS DataType_Desc,
       mkt.Date_,
       mkt.WindowHour,
       mkt.StockIdxBuzz,
       mkt.BondBuzz,
       mkt.RatesBuzz,
       mkt.StockIdxSentiment,
       mkt.StockIdxOptimism,
       mkt.StockIdxTrust,
       mkt.StockIdxFear,
       mkt.StockIdxStress,
       mkt.StockIdxSurprise,
       mkt.StockIdxUncertainty,
       mkt.StockIdxMarketRisk,
       mkt.StockIdxPrcDirection,
       mkt.StockIdxPrcForecast,
       mkt.StockIdxVolatility,
       mkt.BondSentiment,
       mkt.BondOptimism,
       mkt.BondTrust,
       mkt.BondFear,
       mkt.BondStress,
       mkt.BondSurprise,
       mkt.BondUncertainty,
       mkt.BondDefault,
       mkt.BondPrcDirection,
       mkt.BondPrcForecast,
       mkt.BondVolatility,
       mkt.CentralBank,
       mkt.DebtDefault,
       mkt.InterestRates,
       mkt.InterestRatesForecast,
       mkt.MonPolicyLooseVsTight,
       mkt.SysVer
FROM MPICntryMrktInfo mktinfo
JOIN MPICntryMrktData mkt ON mkt.AstId = mktinfo.AstId AND mkt.Date_ = '2022-02-14' AND mkt.WindowHour = 8
JOIN MPICode c ON c.Code = mkt.DataType -- News / Social / News_Social
    AND c.Type_ = 2
-- WHERE mkt.Date_ >= '20210101'
ORDER BY mktinfo.AstId, mkt.DataType, mkt.Date_, mkt.WindowHour