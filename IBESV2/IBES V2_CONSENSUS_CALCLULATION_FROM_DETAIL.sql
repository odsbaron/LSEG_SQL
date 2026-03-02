/*
	-------------------------------------------------------------------
	IBES V2 - IBES V2 SUMMARY DATA CALCULATION FROM DETAILED ESTIMATES
	------------------------------------------------------------------
	The query replicates the calculation of IBES V2 Consensus/Summary data based on detailed estimates.
	It illustrates how to filter estimates who are excluded from consensus data.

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


IF OBJECT_ID('tempdb..#IBESUniverse') IS NOT NULL DROP TABLE #IBESUniverse

DECLARE @PerType AS SMALLINT = 4
DECLARE @Measure AS SMALLINT = 9

--Set @StartDate and @EndDate to GETUTCDATE() for most recent estimates
DECLARE @StartDate	AS DATETIME = GETUTCDATE()
DECLARE @EndDate	AS DATETIME = GETUTCDATE()

---------------------------------PART 1: Create testing universe from key indices---------------------------------
SELECT * INTO #IBESUniverse FROM TREInfo WHERE EstPermID IN (30064838317)


---------------------------------PART 2： Get consensus data---------------------------------
IF OBJECT_ID('tempdb..#DataSetSummary') IS NOT NULL DROP TABLE #DataSetSummary

SELECT S1.*
	,	DATEADD(mi, -(ISNULL(S1.EffectiveOffset, 0)), S1.EffectiveDate) AS EffectiveDateUTC
	,	ISNULL(DATEADD(mi, -(ISNULL(S1.ExpireOffset, 0)), S1.ExpireDate), '2079-01-01') AS ExpireDateUTC
INTO #DataSetSummary
FROM 
	(SELECT S.*
	,	ROW_NUMBER() OVER (PARTITION BY S.EstPermID, S.PerType, S.Measure, S.PerEndDate, S.IsParent, S.FYEMonth, S.EffectiveDate ORDER BY PA.EffectiveDate DESC) RowNumS  --Filter Multiple null periods in period advance table.
	FROM TRESumPer S
	JOIN TREPerAdvance PA
			ON PA.EstPermID = S.EstPermID
			AND PA.Periodicity = 3
			AND S.PerType = PA.PerType
			AND @StartDate BETWEEN PA.EffectiveDate AND ISNULL(PA.ExpireDate, '2079-01-01')
			AND S.PerEndDate > PA.PerEndDate
	WHERE 1 = 1
		AND S.Measure = @Measure
		AND S.PerType = @PerType
		AND S.EstPermID IN (SELECT EstPermID FROM #IBESUniverse)
		AND ((S.EffectiveDate <=  @EndDate AND ISNULL(S.ExpireDate, '2079-01-01') >= @StartDate))
) S1
WHERE S1.RowNumS = 1

CREATE CLUSTERED INDEX idx_tempDataSetSummary ON #DataSetSummary (EstPermID, Measure, IsParent, PerType, PerEndDate, FYEMonth, EffectiveDate)
CREATE NONCLUSTERED INDEX idx1_tempDataSetSummary ON #DataSetSummary 
(
	[EstPermID] ASC,
	[Measure] ASC,
	[PerType] ASC,
	[PerEndDate] ASC,
	[EffectiveDate] ASC,
	[ExpireDate] ASC,
	[IsParent] ASC,
	[FYEMonth] ASC

)

--Get distinct period information
IF OBJECT_ID('tempdb..#SummaryStockUniverse') IS NOT NULL DROP TABLE #SummaryStockUniverse
SELECT DISTINCT EstPermID, PerType, Measure, PerEndDate, IsParent, FYEMonth
INTO #SummaryStockUniverse
FROM #DataSetSummary

---------------------------------PART 3： Extract detailed estimates for periods in stock universe---------------------------------
IF OBJECT_ID('tempdb..#NormDet') IS NOT NULL DROP TABLE #NormDet
SELECT D.*
,  ROW_NUMBER() OVER(PARTITION BY D.EstPermID, D.PerType, D.Measure, D.PerEndDate, D.BrokerID, D.IsParent, D.FYEMonth, D.AnnounceDate ORDER BY CONVERT(DATE, EffectiveDate), D.DomainAction, EffectiveDate) RowNum
INTO #NormDet	--Combine TREDetPer and TREDetConfPer tables to create life cycle of estimates
FROM (SELECT *
		FROM (SELECT EstPermID, Measure, IsParent, PerEndDate, FYEMonth, PerType, BrokerID, EffectiveDate, DomainAction, EffectiveOffset, ExpireDate, ExpireOffset, AnnounceDate, AnnounceOffset,
					ActivationDate, IsOpen, IsConfirmed, IsExcluded, IsPublic, UnitType, NormEstValue 
				FROM TREDetPer
				UNION ALL
				SELECT C.EstPermID, C.Measure, C.IsParent, C.PerEndDate, C.FYEMonth, C.PerType, C.BrokerID, C.ConfirmDate AS EffectiveDate, C.DomainAction, NULL AS EffectiveOffset, C.ExpireDate, C.ExpireOffset, D.AnnounceDate, D.AnnounceOffset,
					C.ActivationDate, C.IsOpen, 1 AS IsConfirmed, D.IsExcluded  --IsExcluded flag will be determined again in part 5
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
			) A) D
JOIN #SummaryStockUniverse S
	ON D.EstPermID = S.EstPermID
	AND D.Measure = S.Measure
	AND D.PerType = S.PerType
	AND D.PerEndDate = S.PerEndDate
	AND D.IsParent = S.IsParent
	AND D.FYEMonth = S.FYEMonth

CREATE CLUSTERED INDEX idx_tempNormDet ON #NormDet(EstPermID, Measure, IsParent, PerType, PerEndDate, FYEMonth, BrokerID, EffectiveDate, DomainAction)
CREATE NONCLUSTERED INDEX idx1_tempNormDet ON #NormDet(
	[EstPermID] ASC,
	[Measure] ASC,
	[PerType] ASC,
	[PerEndDate] ASC,
	[BrokerID] ASC,
	[DomainAction] ASC,
	[EffectiveDate] ASC,
	[ExpireDate] ASC,
	[IsParent] ASC,
	[FYEMonth] ASC
)

CREATE NONCLUSTERED INDEX idx2_tempNormDet ON #NormDet(
	[EstPermID] ASC,
	[Measure] ASC,
	[PerType] ASC,
	[PerEndDate] ASC,
	[EffectiveDate] ASC,
	[ExpireDate] ASC,
	[DomainAction] ASC,
	[BrokerID] ASC,
	[IsParent] ASC,
	[FYEMonth] ASC
)

---------------------------------PART 4：Create consistent data type for Effective Date of all domain actions---------------------------------
IF OBJECT_ID('tempdb..#DataSetDetail') IS NOT NULL DROP TABLE #DataSetDetail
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

CREATE CLUSTERED INDEX idx_tempDataSetDetail  ON #DataSetDetail(EstPermID, Measure, IsParent, PerType, PerEndDate, FYEMonth, BrokerID, EffectiveDateUTC, DomainAction)
CREATE NONCLUSTERED INDEX idx1_tempDataSetDetail ON #DataSetDetail(
	[EstPermID] ASC,
	[Measure] ASC,
	[PerType] ASC,
	[PerEndDate] ASC,
	[BrokerID] ASC,
	[DomainAction] ASC,
	[EffectiveDate] ASC,
	[ExpireDate] ASC,
	[IsParent] ASC,
	[FYEMonth] ASC
)
CREATE NONCLUSTERED INDEX idx2_tempDataSetDetail ON #DataSetDetail(
	[EstPermID] ASC,
	[Measure] ASC,
	[PerType] ASC,
	[PerEndDate] ASC,
	[EffectiveDate] ASC,
	[ExpireDate] ASC,
	[DomainAction] ASC,
	[BrokerID] ASC,
	[IsParent] ASC,
	[FYEMonth] ASC
)



/*---------------------------------PART 5: Determine IsExcluded and IsOpen flags---------------------------------
	1. Select most recent estimates for the brokers
	2. If latest domain action prior to Confirm is Exclude, then Confirm domain actions should be excluded
*/
IF OBJECT_ID('tempdb..#DataSetCalc') IS NOT NULL DROP TABLE #DataSetCalc
SELECT	
			S.EstPermID 
		,	S.IsParent 
		,	S.Measure
		,	S.PerEndDate
		,	S.FYEMonth
		,	S.PerType
		,	S.EffectiveDate AS CalcDate
		,	S.EffectiveDateUTC AS CalcDateUTC
		,	S.NormMeanEst
		,	S.NumEsts
		,	S.NumIncEsts
		,	D.BrokerID
		,	B.BrokerName
		,	A.PreDomainAction
		,	D.EffectiveDateUTC
		,	CASE WHEN D.DomainAction = 5 AND A.PreDomainAction = 7 THEN 1 ELSE D.IsExcluded END AS IsExcluded
		,	CASE
				WHEN D.ExpireDate IS NOT NULL AND D.EstIsOpen = 0 
					AND S.EffectiveDateUTC >= D.EffectiveDateUTC AND S.EffectiveDateUTC < ISNULL(DATEADD(mi, -(ISNULL(D.ExpireOffset, 0)), D.ExpireDate), '2079-01-01') THEN 1 
				ELSE D.EstIsOpen
				END AS IsOpen  
		,	D.EstIsOpen
		,	D.IsPublic
		,	DATEADD(mi, -(ISNULL(DR.EffectiveOffset,0)), DR.EffectiveDate) AS StopDateUTC
		,	D.DomainAction
		,	D.NormEstValue
INTO #DataSetCalc
FROM #DataSetSummary S
LEFT JOIN #DataSetDetail D
	ON S.EstPermID = D.EstPermID
	AND S.IsParent = D.IsParent
	AND S.Measure = D.Measure
	AND S.PerEndDate = D.PerEndDate
	AND S.FYEMonth = D.FYEMonth
	AND S.PerType = D.PerType
	AND D.EffectiveDateUTC = (SELECT TOP 1 EffectiveDateUTC
								FROM #DataSetDetail	
								WHERE EstPermID = D.EstPermID
									AND IsParent = D.IsParent
									AND Measure = D.Measure
									AND PerEndDate = D.PerEndDate
									AND FYEMonth = D.FYEMonth
									AND PerType = D.PerType
									AND BrokerID = D.BrokerID
									AND AnnounceDateUTC = D.AnnounceDateUTC
									AND EffectiveDateUTC <= S.EffectiveDateUTC
									ORDER BY EffectiveDateUTC DESC, ISNULL(ExpireDate, '2079-01-01') DESC)
	AND D.RowNum =  (SELECT TOP 1 RowNum
								FROM #DataSetDetail	
								WHERE EstPermID = D.EstPermID
									AND IsParent = D.IsParent
									AND Measure = D.Measure
									AND PerEndDate = D.PerEndDate
									AND FYEMonth = D.FYEMonth
									AND PerType = D.PerType
									AND BrokerID = D.BrokerID
									AND AnnounceDateUTC = D.AnnounceDateUTC
									AND EffectiveDateUTC = D.EffectiveDateUTC
									ORDER BY RowNum DESC)
	AND D.AnnounceDateUTC =  (SELECT TOP 1 AnnounceDateUTC
							FROM #DataSetDetail	
							WHERE EstPermID = D.EstPermID
								AND IsParent = D.IsParent
								AND Measure = D.Measure
								AND PerEndDate = D.PerEndDate
								AND FYEMonth = D.FYEMonth
								AND PerType = D.PerType
								AND BrokerID = D.BrokerID
								AND AnnounceDateUTC <= S.EffectiveDateUTC
								ORDER BY AnnounceDateUTC DESC)
LEFT JOIN TREBrokers B
	ON B.BrokerID = D.BrokerID
LEFT JOIN TREDetRestr DR
	ON DR.EstPermID = D.EstPermID
	AND DR.BrokerID = D.BrokerID
	AND DR.RestrType = 'FR'
	AND D.EffectiveDateUTC <= ISNULL(DATEADD(mi, -(ISNULL(DR.ExpireOffset, 0)), DR.ExpireDate), '2079-01-01')
	AND ISNULL(DATEADD(mi, -(ISNULL(D.ExpireOffset, 0)), D.ExpireDate), '2079-01-01') >= DATEADD(mi, -(ISNULL(DR.EffectiveOffset, 0)), DR.EffectiveDate)
OUTER APPLY (SELECT TOP 1 DomainAction PreDomainAction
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
		ORDER BY EffectiveDateUTC DESC, ISNULL(DATEADD(mi, -(ISNULL(D.ExpireOffset, 0)), D.ExpireDate), '2079-01-01')  DESC
) A
WHERE 1 =1
	AND D.EffectiveDateUTC <> ISNULL(DATEADD(mi, -(ISNULL(D.ExpireOffset, 0)), D.ExpireDate), '2079-01-01')
	AND S.EffectiveDateUTC <>  ISNULL(DATEADD(mi, -(ISNULL(D.ExpireOffset, 0)), D.ExpireDate), '2079-01-01')

CREATE CLUSTERED INDEX idx_tempDataSetCalc ON #DataSetCalc (EstPermID, Measure, IsParent, PerType, PerEndDate, FYEMonth, BrokerID, EffectiveDateUTC, DomainAction)

---------------------------------PART 6： Calculate summary data based on filtered detailed estimates---------------------------------
IF OBJECT_ID('tempdb..#CalcResult') IS NOT NULL DROP TABLE #CalcResult

SELECT EstPermID, IsParent, Measure, PerEndDate, FYEMonth, PerType, CalcDate, NormMeanEst, NumEsts, NumIncEsts,
		AVG(NormEstValue) AS CalcSummary
		,	COUNT(BrokerID) AS NumberofBrokers
INTO #CalcResult
FROM #DataSetCalc
WHERE 1 = 1
	AND IsOpen = 1
	AND IsExcluded = 0
	AND IsPublic = 1
	AND StopDateUTC IS NULL
GROUP BY EstPermID, IsParent, Measure, PerEndDate, FYEMonth, PerType, CalcDate, NormMeanEst, NumEsts, NumIncEsts
ORDER BY CalcDate


--Output 1: Comparison between calculated data and values in TRESumPer
SELECT * FROM #CalcResult ORDER BY PerEndDate, CalcDate

--Output 2: Show detailed estimates included in calculation
SELECT EstPermID, PerEndDate, PerType, Measure, BrokerName, NormEstValue, IsOpen, IsExcluded, IsPublic
FROM #DataSetCalc
WHERE 1 = 1
	AND IsOpen = 1
	AND IsExcluded = 0
	AND IsPublic = 1
	AND StopDateUTC IS NULL
AND PerEndDate = '2020-12-31'
ORDER BY BrokerName
