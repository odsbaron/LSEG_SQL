/*
	--------------------------------------------------------------------------------
	MARKETPSYCH INDICES (RMI) 
	--------------------------------------------------------------------------------

	THIS QUERY SET PROVIDES CURRENCIES ASSET SAMPLE QUERY

	MAINTENANCE LOG
	DATE			DEVELOPER				ACTION			NOTES
	--------------------------------------------------------------------------------
	JAN 2021		BRIAN LEUNG			CREATED
    FEB 2024        Andrew Jacobs       Refactor            Narrow scope

*/

-- Currencies Assets index scores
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
       cd.Violence,
       cd.EmotionVsFact,
       cd.MarketRisk,
       cd.LongShort,
       cd.LongShortForecast,
       cd.PrcDirection,
       cd.PrcForecast,
       cd.Volatility,
       cd.CarryTrade,
       cd.CurrPegInstability,
       cd.PrcMomentum,
       cd.SysVer
FROM MPICurInfo ci
JOIN MPICurData cd ON cd.AstId = ci.AstId AND cd.Date_ = '2022-05-29' AND cd.WindowHour = 11
JOIN MPICode c ON c.Code = cd.DataType -- News / Social / News_Social
    AND c.Type_ = 2
ORDER BY ci.AstId, cd.DataType, cd.Date_, cd.WindowHour