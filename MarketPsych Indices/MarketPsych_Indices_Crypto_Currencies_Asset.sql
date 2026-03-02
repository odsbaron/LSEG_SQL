/*
	--------------------------------------------------------------------------------
	MARKETPSYCH INDICES (RMI) 
	--------------------------------------------------------------------------------

	THIS QUERY SET PROVIDES CRYPTO CURRENCIES ASSET SAMPLE QUERY

	MAINTENANCE LOG
	DATE			DEVELOPER				ACTION			NOTES
	--------------------------------------------------------------------------------
	JAN 2021		BRIAN LEUNG			CREATED
	FEB 2024        Andrew Jacobs       Refactor        Narrow scope of 2nd SQL query

*/

-- Crypto Currencies Status
SELECT cyi.*, cys.AstDesc, cys.Date_, cys.TrackingStatus
FROM MPICryptoCurInfo cyi
LEFT JOIN MPICryptoCurStatus cys ON cys.AstId = cyi.AstId;

-- Crypto Currencies Assets index scores
SELECT cyi.*,
       cyd.DataType,
       c.Desc_ AS DataType_Desc,
       cyd.Date_,
       cyd.WindowHour,
       cyd.Buzz,
       cyd.Sentiment,
       cyd.Optimism,
       cyd.Joy,
       cyd.LoveHate,
       cyd.Trust,
       cyd.Anger,
       cyd.Conflict,
       cyd.Fear,
       cyd.Gloom,
       cyd.Stress,
       cyd.Surprise,
       cyd.TimeUrgency,
       cyd.Uncertainty,
       cyd.Violence,
       cyd.EmotionVsFact,
       cyd.MarketRisk,
       cyd.LongShort,
       cyd.LongShortForecast,
       cyd.PrcDirection,
       cyd.PrcForecast,
       cyd.Volatility,
       cyd.PrcMomentum,
       cyd.Adoption,
       cyd.AdoptionForecast,
       cyd.Anonymity,
       cyd.Attack,
       cyd.CodeSentiment,
       cyd.CodeUpgrade,
       cyd.CriminalActivity,
       cyd.DevSentiment,
       cyd.FOMO,
       cyd.Fork,
       cyd.ForkForecast,
       cyd.HODL,
       cyd.Innovation,
       cyd.Litigation,
       cyd.MajorityAttack,
       cyd.Noobs,
       cyd.RegCrackdown,
       cyd.RegIssues,
       cyd.Scam,
       cyd.TransSpeed,
       cyd.Vulnerability,
       cyd.SysVer
FROM MPICryptoCurInfo cyi
JOIN MPICryptoCurData cyd ON cyd.AstId = cyi.AstId AND cyd.Date_ = '2020-04-01' AND cyd.WindowHour = 12
JOIN MPICode c ON c.Code = cyd.DataType -- News / Social / News_Social
    AND c.Type_ = 2
WHERE cyi.TrackingStatus = 'active'
ORDER BY cyi.AstId, cyd.DataType, cyd.Date_, cyd.WindowHour;