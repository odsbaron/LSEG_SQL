/*
	--------------------------------------------------------------------------------
	MARKETPSYCH INDICES (RMI) 
	--------------------------------------------------------------------------------

	THIS QUERY SET PROVIDES COMPANY ASSET SAMPLE QUERY

	MAINTENANCE LOG
	DATE			DEVELOPER				ACTION			NOTES
	--------------------------------------------------------------------------------
	JAN 2021		BRIAN LEUNG			CREATED
	Feb 2024        Andrew Jacobs       Refactor            Narrow scope of 2nd SQL query
	

*/

-- Query 1: Company Information
SELECT ci.*,
       s.Date_,
       s.OrgName,
       s.TrackingStatus,
       c.Desc_ Region_Code,
       d.Desc_ AS Region_Desc,
       d1.Desc_ AS CountryOfDomicile
FROM MPICmpInfo ci
LEFT JOIN MPICmpStatus s ON s.OrgPermID = ci.OrgPermID
JOIN MPICode c ON c.Code = ci.RegionCode AND c.Type_ = 1 -- Company Region Code
JOIN MPIDesc d ON d.Code = c.Desc_ AND d.Type_ = 2 -- Region Code
JOIN MPIDesc d1 ON d1.Code = ci.DomISOCntryCode AND d1.Type_ = 3 -- Domicile Country Code
ORDER BY ci.OrgPermID, s.Date_;

-- Query 2: Company index scores in Apac / Amer / Emea
SELECT TOP 100 ci.*,
               cpd.DataType,
               c.Desc_ AS DataType_Desc,
               cpd.Date_,
               cpd.WindowHour,
               cpd.Buzz,
               cpd.Sentiment,
               cpd.MarketRisk,
               cpd.LongShortForecast,
               cpd.Volatility,
               cpd.AnalystRating,
               cpd.DebtDefault,
               cpd.FndStrength,
               cpd.MgmtTrust,
               cpd.Mergers,
               cpd.SysVer
FROM (
         SELECT OrgPermId,
                DataType,
                Date_,
                WindowHour,
                Buzz,
                Sentiment,
                MarketRisk,
                LongShortForecast,
                Volatility,
                AnalystRating,
                DebtDefault,
                FndStrength,
                MgmtTrust,
                Mergers,
                SysVer
         FROM MPICmpApacData a
         WHERE a.Date_ = '2021-01-01' AND a.WindowHour = 10 AND a.DataType = 3
         UNION
         SELECT OrgPermId,
                DataType,
                Date_,
                WindowHour,
                Buzz,
                Sentiment,
                MarketRisk,
                LongShortForecast,
                Volatility,
                AnalystRating,
                DebtDefault,
                FndStrength,
                MgmtTrust,
                Mergers,
                SysVer
         FROM MPICmpAmerData m
         WHERE m.Date_ = '2021-01-01' AND m.WindowHour = 10 AND m.DataType = 3
         UNION
         SELECT OrgPermId,
                DataType,
                Date_,
                WindowHour,
                Buzz,
                Sentiment,
                MarketRisk,
                LongShortForecast,
                Volatility,
                AnalystRating,
                DebtDefault,
                FndStrength,
                MgmtTrust,
                Mergers,
                SysVer
         FROM MPICmpEmeaData d
         WHERE d.Date_ = '2021-01-01' AND d.WindowHour = 10 AND d.DataType = 3
     ) cpd -- MPICmpApacData / MPICmpAmerData / MPICmpEmeaData
LEFT JOIN MPICmpInfo ci ON ci.OrgPermID = cpd.OrgPermId
JOIN MPICode c ON c.Code = cpd.DataType -- News / Social / News_Social
    AND c.Type_ = 2
WHERE ci.TrackingStatus = 'active' -- Current Active
ORDER BY ci.OrgPermID, cpd.DataType, cpd.Date_, cpd.WindowHour;