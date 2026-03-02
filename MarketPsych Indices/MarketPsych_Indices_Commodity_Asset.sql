/*
	--------------------------------------------------------------------------------
	MARKETPSYCH INDICES (RMI) 
	--------------------------------------------------------------------------------

	THIS QUERY SET PROVIDES AGRICULTURAL COMMODITY AND ENERGY AND MATERIAL COMMODITY ASSET SAMPLE QUERY

	MAINTENANCE LOG
	DATE			DEVELOPER				ACTION			NOTES
	--------------------------------------------------------------------------------
	JAN 2021		BRIAN LEUNG			CREATED
	Feb 2024        Andrew Jacobs       Refactor            Narrow scope

*/

-- Agricultural Commodity Assets index scores
SELECT cmi.AstId,
       cmi.AstCode,
       cmi.AstDesc,
       cmi.CmdtyType,
       d.Desc_ AS CmdtyType_Desc,
       ac.DataType,
       c.Desc_ AS DataType_Desc,
       ac.Date_,
       ac.WindowHour,
       ac.Buzz,
       ac.Sentiment,
       ac.Optimism,
       ac.Joy,
       ac.LoveHate,
       ac.Trust,
       ac.Anger,
       ac.Conflict,
       ac.Fear,
       ac.Gloom,
       ac.Stress,
       ac.Surprise,
       ac.TimeUrgency,
       ac.Uncertainty,
       ac.Violence,
       ac.EmotionVsFact,
       ac.LongShort,
       ac.LongShortForecast,
       ac.PrcDirection,
       ac.PrcForecast,
       ac.Volatility,
       ac.ConsumptionVol,
       ac.ProductionVol,
       ac.RegIssues,
       ac.SupVsDem,
       ac.SupVsDemForecast,
       ac.AcreageCultivated,
       ac.AgDisease,
       ac.AgStress,
       ac.Subsidies,
       ac.SubsidiesSentiment,
       ac.WeatherDamage,
       ac.SysVer
FROM MPICmdtyInfo cmi
JOIN MPIAgrCmdtyData ac -- MPIAgrCmdtyData / MPIEnmCmdtyData
     ON ac.AstId = cmi.AstId AND ac.Date_ >= '20210101'
JOIN MPICode c ON c.Code = ac.DataType -- News / Social / News_Social
    AND c.Type_ = 2
JOIN MPIDesc d -- AGR / ENM
     ON d.Code = cmi.CmdtyType AND d.Type_ = 5
WHERE cmi.AstId = 14 --Wheat
ORDER BY cmi.CmdtyType, cmi.AstId, ac.DataType, ac.Date_, ac.WindowHour;

-- Energy and material Commodity Assets index scores
SELECT cmi.*,
       d.Desc_ AS CmdtyType_Desc,
       ac.DataType,
       c.Desc_ AS DataType_Desc,
       ac.Date_,
       ac.WindowHour,
       ac.Buzz,
       ac.Sentiment,
       ac.Optimism,
       ac.Joy,
       ac.LoveHate,
       ac.Trust,
       ac.Anger,
       ac.Conflict,
       ac.Fear,
       ac.Gloom,
       ac.Stress,
       ac.Surprise,
       ac.TimeUrgency,
       ac.Uncertainty,
       ac.Violence,
       ac.EmotionVsFact,
       ac.LongShort,
       ac.LongShortForecast,
       ac.PrcDirection,
       ac.PrcForecast,
       ac.Volatility,
       ac.ConsumptionVol,
       ac.ProductionVol,
       ac.RegIssues,
       ac.SupVsDem,
       ac.SupVsDemForecast,
       ac.NewExploration,
       ac.SafetyAccident,
       ac.SysVer
FROM MPICmdtyInfo cmi
JOIN MPIEnmCmdtyData ac -- MPIAgrCmdtyData / MPIEnmCmdtyData
     ON ac.AstId = cmi.AstId AND ac.Date_ >= '20210101'
JOIN MPICode c ON c.Code = ac.DataType -- News / Social / News_Social
    AND c.Type_ = 2
JOIN MPIDesc d -- AGR / ENM
     ON d.Code = cmi.CmdtyType AND d.Type_ = 5
WHERE cmi.AstId = 15 -- Aluminum
ORDER BY cmi.CmdtyType, cmi.AstId, ac.DataType, ac.Date_, ac.WindowHour;