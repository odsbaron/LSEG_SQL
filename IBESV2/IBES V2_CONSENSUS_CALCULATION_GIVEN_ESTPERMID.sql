/*
	IBES V2 - IBES V2 CONSENSUS CALCULATION FOR GIVEN ESTPERMID
	------------------------------------------------------------------
	The query illustrates how to calculate consensus data for given EstPermID.

	Calculation Logic
		1. Most recent estimate for every broker for specific period (FY1, FQ1, etc) at any given time (e.g. Effective Date in TRESumPer table)
		2. IsOpen flag is 1
		3. IsExcluded is 0
		4. IsPublic is 1
		5. The estimates should not fall in restricted period


	Broker Entitlement:
		IBES V2 broker information (broker name, etc) is anonymized for non-entitled clients.
		Clients without entitlement of UBS Equities cannot extract UBS estimates. Therefore there might be discrepancies between data stored
		in TRESumPer and calculated ones based on TREDetPer.



	MAINTENANCE LOG
	Date			Developer			Action		Notes
	-------------------------------------------------------------------
	JUN 2020		Quan Bai			Created


*/



DECLARE @PerType		AS SMALLINT			= 4  --Annual
DECLARE @Measure		AS SMALLINT			= 9  --EPS
DECLARE @Date			AS DATETIME			= DATEADD(mi, 240, '2019-06-25 02:55:01.803') --UTC Time
DECLARE @EstPermID		AS BIGINT			= 30064869138
DECLARE @PerEndDate		AS DATE				= '2019-12-31'
DECLARE @IsParent		AS SMALLINT			= 0


IF OBJECT_ID('tempdb..#NormDet')			IS NOT NULL DROP TABLE #NormDet
IF OBJECT_ID('tempdb..#DataSetDetail')		IS NOT NULL DROP TABLE #DataSetDetail
IF OBJECT_ID('tempdb..#DataSetCalc ')		IS NOT NULL DROP TABLE #DataSetCalc
IF OBJECT_ID('tempdb..#DetEstIncl')			IS NOT NULL DROP TABLE #DetEstIncl


--Extract detailed estimates for given EstPermID, Period, Measure

SELECT D.*
,  ROW_NUMBER() OVER(PARTITION BY D.EstPermID, D.PerType, D.Measure, D.PerEndDate, D.BrokerID, D.IsParent, D.FYEMonth, D.AnnounceDate ORDER BY CONVERT(DATE, EffectiveDate), D.DomainAction, EffectiveDate) RowNum	
INTO #NormDet
FROM (SELECT *
		FROM (SELECT EstPermID, Measure, IsParent, PerEndDate, FYEMonth, PerType, BrokerID, EffectiveDate, DomainAction, EffectiveOffset, ExpireDate, ExpireOffset, AnnounceDate, AnnounceOffset,
					ActivationDate, IsOpen, IsConfirmed, IsExcluded, IsPublic, UnitType, NormEstValue 
				FROM TREDetPer
				UNION ALL
				SELECT C.EstPermID, C.Measure, C.IsParent, C.PerEndDate, C.FYEMonth, C.PerType, C.BrokerID, C.ConfirmDate AS EffectiveDate, C.DomainAction, NULL AS EffectiveOffset, C.ExpireDate, C.ExpireOffset, D.AnnounceDate, D.AnnounceOffset,
					C.ActivationDate, C.IsOpen, 1 AS IsConfirmed, D.IsExcluded
					,	D.IsPublic, D.UnitType, D.NormEstValue 
				FROM TREDetConfPer C
				JOIN TREDetPer  D
					ON C.EstPermID = D.EstPermID
					AND C.Measure = D.Measure
					AND c.IsParent = D.IsParent
					AND c.PerEndDate = D.PerEndDate
					AND C.PerType = D.PerType
					AND C.FYEMonth = D.FYEMonth
					AND C.BrokerID = D.BrokerID
					AND DATEADD(MI, -(ISNULL(C.EstEffectiveOffset, 0)), C.EstEffectiveDate) = DATEADD(MI, -(ISNULL(D.EffectiveOffset, 0)), D.EffectiveDate)
					AND D.DomainAction = 4
					AND C.DomainAction = 5
			) A
	) D
	WHERE 1 = 1
		AND D.EstPermID		= @EstPermID
		AND D.PerType		= @PerType
		AND D.PerEndDate	= @PerEndDate
		AND D.Measure		= @Measure
		AND D.IsParent		= @IsParent

--Format Effective Date for all domain actions
SELECT A.*
	,	CASE WHEN A.DomainAction = 5 AND B.DomainAction <> 5 AND CONVERT(DATE, A.EffectiveDate) = CONVERT(DATE, B.ExpireDate) 
				THEN DATEADD(mi, -(ISNULL(B.ExpireOffset, 0)), B.ExpireDate) ELSE DATEADD(mi, -(ISNULL(A.EffectiveOffset, 0)), A.EffectiveDate) END AS EffectiveDateUTC  --Use TimeStamp of previous domain action as Effective Date
	,	CASE WHEN A.IsOpen = 1 AND B.IsOpen = 0 THEN 0 ELSE A.IsOpen END AS EstIsOpen  --If previous domain is closed (IsOpen=0), then current domain sould be in Close status as well

	,	DATEADD(mi, -(ISNULL(A.AnnounceOffset, 0)), A.AnnounceDate) AS AnnounceDateUTC
INTO #DataSetDetail
FROM #NormDet  A
LEFT JOIN  #NormDet  B
	ON A.EstPermID = B.EstPermID
	AND A.Measure = B.Measure
	AND A.PerType = B.PerType
	AND A.FYEMonth = B.FYEMonth
	AND A.IsParent = B.IsParent
	AND A.BrokerID = B.BrokerID
	AND A.PerEndDate = B.PerEndDate
	AND A.AnnounceDate = B.AnnounceDate
	AND A.RowNum  = B.RowNum + 1

 --Select most recent estimate (determined by AnnounceDateUTC and EffectiveDateUTC)
SELECT D.EstPermID, D.Measure, D.PerType, D.PerEndDate, D.IsParent, D.FYEMonth, D.EffectiveDate, D.EffectiveDateUTC, D.BrokerID, D.NormEstValue, D.EstIsOpen, D.IsPublic, D.AnnounceDate, D.AnnounceDateUTC, A.PreDomainAction
	,	CASE WHEN D.DomainAction = 5 AND A.PreDomainAction = 7 THEN 1 ELSE D.IsExcluded END AS IsExcluded
	,	CASE
			WHEN D.ExpireDate IS NOT NULL AND D.EstIsOpen = 0 
				AND @Date >= D.EffectiveDateUTC AND @Date < ISNULL(DATEADD(mi, -(ISNULL(D.ExpireOffset, 0)), D.ExpireDate), '2079-01-01') THEN 1 
			ELSE D.EstIsOpen
			END AS IsOpen  
	,	DATEADD(mi, -(ISNULL(DR.EffectiveOffset,0)), DR.EffectiveDate) AS StopDateUTC
INTO #DataSetCalc
FROM #DataSetDetail D
JOIN TREBrokers B
	ON B.BrokerID = D.BrokerID
	AND D.EffectiveDateUTC = (SELECT TOP 1 EffectiveDateUTC FROM #DataSetDetail 
			WHERE EstPermID = D.EstPermID AND IsParent = D.IsParent AND Measure = D.Measure AND PerEndDate = D.PerEndDate 
			AND FYEMonth = D.FYEMonth AND PerType = D.PerType AND BrokerID = D.BrokerID AND AnnounceDateUTC = D.AnnounceDateUTC AND EffectiveDateUTC <= @Date
			ORDER BY EffectiveDateUTC DESC, ISNULL(ExpireDate, '2079-01-01') DESC)
	AND D.RowNum = (SELECT TOP 1 RowNum FROM #DataSetDetail 
			WHERE EstPermID = D.EstPermID AND IsParent = D.IsParent AND Measure = D.Measure AND PerEndDate = D.PerEndDate 
			AND FYEMonth = D.FYEMonth AND PerType = D.PerType AND BrokerID = D.BrokerID AND AnnounceDateUTC = D.AnnounceDateUTC AND EffectiveDateUTC = D.EffectiveDateUTC
			ORDER BY RowNum DESC)
	AND D.AnnounceDateUTC = (SELECT TOP 1 AnnounceDateUTC FROM #DataSetDetail
			WHERE EstPermID = D.EstPermID AND IsParent = D.IsParent AND Measure = D.Measure AND PerEndDate = D.PerEndDate 
			AND FYEMonth = D.FYEMonth AND PerType = D.PerType AND BrokerID = D.BrokerID AND AnnounceDateUTC <= @Date
			ORDER BY AnnounceDateUTC DESC)
LEFT JOIN TREDetRestr DR
	ON DR.EstPermID = D.EstPermID
	AND DR.BrokerID = D.BrokerID
	AND DR.RestrType = 'FR'
	AND D.EffectiveDateUTC <= ISNULL(DATEADD(mi, -(ISNULL(DR.ExpireOffset, 0)), DR.ExpireDate), '2079-01-01')
	AND ISNULL(DATEADD(mi, -(ISNULL(D.ExpireOffset, 0)), D.ExpireDate), '2079-01-01') >= DATEADD(mi, -(ISNULL(DR.EffectiveOffset, 0)), DR.EffectiveDate)
OUTER APPLY (
	SELECT TOP 1 DomainAction PreDomainAction
	FROM #DataSetDetail	
	WHERE  EstPermID = D.EstPermID
		AND IsParent = D.IsParent
		AND Measure = D.Measure
		AND PerEndDate = D.PerEndDate
		AND FYEMonth = D.FYEMonth
		AND PerType = D.PerType
		AND BrokerID = D.BrokerID
		AND AnnounceDateUTC = D.AnnounceDateUTC
		AND EffectiveDateUTC <= D.EffectiveDateUTC
		AND DomainAction <> D.DomainAction
		ORDER BY EffectiveDateUTC DESC, ISNULL(DATEADD(mi, -(ISNULL(D.ExpireOffset, 0)), D.ExpireDate), '2079-01-01')  DESC) A
	WHERE 1 = 1
		AND  D.EffectiveDateUTC <> ISNULL(DATEADD(mi, -(ISNULL(D.ExpireOffset, 0)), D.ExpireDate), '2079-01-01') --Filter records with identical Effective and Expire dates

	
SELECT  @Date AS CalcDate,	* 
INTO #DetEstIncl
FROM #DataSetCalc WHERE IsOpen = 1 AND IsExcluded = 0 AND IsPublic = 1 AND StopDateUTC IS NULL

SELECT * FROM #DetEstIncl --Find estimates included in calculation

SELECT CalcDate, EstPermID, IsParent, Measure, PerEndDate, FYEMonth, PerType, AVG(NormEstValue) AS CalcSummary, COUNT(BrokerID) AS NumInclBrokers
 FROM #DetEstIncl GROUP BY CalcDate, EstPermID, IsParent, Measure, PerEndDate, FYEMonth, PerType