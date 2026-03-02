/*
	--------------------------------------------------------------------------------
	MARKETPSYCH INDICES (RMI) 
	--------------------------------------------------------------------------------

	THIS QUERY SET PROVIDES COUNTRIES ASSET SAMPLE QUERY

	MAINTENANCE LOG
	DATE			DEVELOPER				ACTION			NOTES
	--------------------------------------------------------------------------------
	JAN 2021		BRIAN LEUNG			CREATED
	FEB 2024        Andrew Jacobs       Refactor            Narrow Scope

*/

-- Countries Assets index scores
SELECT ci.*,
       cd.DataType,
       c.Desc_ AS DataType_Desc,
       cd.Date_,
       cd.WindowHour,
       cd.Buzz,
       cd.Sentiment,
       cd.Optimism,
       cd.Joy,
       cd.LoveHate,
       cd.Trust,
       cd.Anger,
       cd.Conflict,
       cd.Fear,
       cd.Gloom,
       cd.Stress,
       cd.Surprise,
       cd.TimeUrgency,
       cd.Uncertainty,
       cd.EmotionVsFact,
       cd.MarketRisk,
       cd.BudgetDeficit,
       cd.BizExpansion,
       cd.CommRealEstateSentiment,
       cd.ConsumerSentiment,
       cd.CreditEasyVsTight,
       cd.EcoGrowth,
       cd.EcoUncertainty,
       cd.EcoVolatility,
       cd.FinSysInstability,
       cd.FiscalLooseVsTight,
       cd.Inflation,
       cd.InflationForecast,
       cd.InfraSentiment,
       cd.Innovation,
       cd.InvestmentFlows,
       cd.ResRealEstateGrowth,
       cd.ResRealEstateSales,
       cd.ResRealEstateSentiment,
       cd.ResRealEstateVal,
       cd.TradeBalance,
       cd.Unemployment,
       cd.UnemploymentForecast,
       cd.GovtAnger,
       cd.GovtCorruption,
       cd.GovtInstability,
       cd.PoliticalSentiment,
       cd.RegimeChange,
       cd.Sanctions,
       cd.SocialInequality,
       cd.SocialUnrest,
       cd.CyberCrime,
       cd.Terrorism,
       cd.ViolentCrime,
       cd.War,
       cd.AgriculturalStress,
       cd.Coldwave,
       cd.Drought,
       cd.Earthquake,
       cd.Famine,
       cd.Fire,
       cd.Flood,
       cd.Heatwave,
       cd.HumanInfectiousDisease,
       cd.Tsunami,
       cd.VolcanicActivity,
       cd.WindStorm,
       cd.SysVer
FROM MPICntryInfo ci
JOIN MPICntryData cd ON cd.AstId = ci.AstId AND cd.Date_ = '2022-02-02' AND cd.WindowHour = 12
JOIN MPICode c ON c.Code = cd.DataType -- News / Social / News_Social
    AND c.Type_ = 2
WHERE cd.Date_ >= '20210101'
ORDER BY ci.AstId, cd.DataType, cd.Date_, cd.WindowHour