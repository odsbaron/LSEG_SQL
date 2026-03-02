
/*
	-------------------------------------------------------------------
	WORLDSCOPE FUNDAMENTALS POINT-IN-TIME SAMPLE QUERY
	-------------------------------------------------------------------

	The below query calculate time-series of Price to TTM Sales Ratio using Worldscope PIT and Datastream data 
	for given QAID. Consolidatd market cap is divided by TTM Sales.

	TTM Logic: From input date @Date, 
	for each frequency (annual, semi-annual, quarterly), TTM is calculated for each point date
	using the most recent available data at that point-in-time (where quarterly needs 4 sequential periods,
	semi annual needs 2, annual needs none).

	Price to TTM Sales Ratio: Consolidatd market cap is divided by TTM. Market Date of market cap is based on the point date.
	If consolidatd market cap is not available, security market cap is used.

	Licenses needed for this Query: Worldscope PIT + Datastream Equity

	MAINTENANCE LOG
	Date			Developer			Action		Notes
	-------------------------------------------------------------------
	Oct 2021        Brian Leung			Created


*/
	
DECLARE @ITEM INT = 1001  -- @ITEM / Net Sales Or Revenues

DECLARE @DATE SMALLDATETIME = '2022-04-01';		-- Declare start date for timeseries
DECLARE @QAID VARCHAR(MAX) = '@GUORU1';
--DECLARE @QAID VARCHAR(MAX) = '@HONDA9';



IF OBJECT_ID('tempdb..#PITData', 'U') IS NOT NULL DROP TABLE #PITData

	SELECT
		m.ID as QAID,
		i.Code,
		i.WsID,
		i.EntityTypeCode,
		i.NameShort			AS CompanyName,
		t.Item,
		t.Name_				AS [ItemName],
		d.FreqCode,
		fc.Desc_			AS [Freq],
		fcd.Desc_			AS [FreqDesc],
		d.PointDate,
		ut.Desc_			AS [UpdateType],
		d.FiscalPrd,
		CASE 
			WHEN d.FreqCode IN (3,4,8,9) 
				THEN 'Q' + CONVERT (CHAR (1), (d.FiscalPrd%4) +1) + 'Y' + SUBSTRING (CONVERT (CHAR (4), (d.FiscalPrd/4)), 3, 2) 
			WHEN d.FreqCode IN (1,2)
				THEN 'Y' + SUBSTRING (CONVERT (CHAR (4), d.FiscalPrd), 3, 2)  
			WHEN d.FreqCode IN (5,10)
				THEN 'S' + CONVERT (CHAR (1), (d.FiscalPrd%2)+1) + 'Y' + SUBSTRING (CONVERT (CHAR (4), (d.FiscalPrd/2)), 3, 2)  
			WHEN d.FreqCode IN (6,7,11,12)
				THEN 'T' + CONVERT (CHAR (1), (d.FiscalPrd%3)+1) + 'Y' + SUBSTRING (CONVERT (CHAR (4), (d.FiscalPrd/3)), 3, 2)  
				ELSE NULL
		END AS FiscalPrdDesc,
		d.CalPrdEndDate,
		c.PrdEndDate		AS [FiscalPeriodEndDate],
		c.SrcDate,
		d.Value_ * 1000000	AS [Value],	
		cur.Value_			AS [Currency],
        CASE d.FreqCode WHEN 8 THEN 'Q' WHEN 3 THEN 'Q' WHEN 1 THEN 'A' WHEN 2 THEN 'A' WHEN 5 THEN 'S' WHEN 10 THEN 'S' END    AS FreqGroup, --Grouping Restated and Normal
        ROW_NUMBER() OVER(PARTITION BY i.WsID,CASE d.FreqCode WHEN 8 THEN 'Q' WHEN 3 THEN 'Q' WHEN 1 THEN 'A' WHEN 2 THEN 'A' WHEN 5 THEN 'S' WHEN 10 THEN 'S' END ORDER BY d.CalPrdEndDate DESC,d.PointDate DESC) AS [P0Rank], --P0 most recently reported period for each freq given observation date
        ROW_NUMBER() OVER(PARTITION BY i.WsID,CASE d.FreqCode WHEN 8 THEN 'Q' WHEN 3 THEN 'Q' WHEN 1 THEN 'A' WHEN 2 THEN 'A' WHEN 5 THEN 'S' WHEN 10 THEN 'S' END ,d.CalPrdEndDate ORDER BY d.CalPrdEndDate DESC,d.PointDate DESC) AS [PRank] --PRank partitions by WSID and period- puliing best/most recent period after P0
into #PITData
from vw_SecurityMasterX m
join vw_SecurityMappingX w
	on w.SecCode = m.SecCode
	and w.Typ = m.Typ
	and w.VenType = 35
join WSPITInfo I
	on I.Code = w.VenCode
	
JOIN WsPITFinVal d
	ON	d.Code = i.Code
	AND	d.Item = @ITEM --  Net Sales Or Revenues
	AND	d.FreqCode IN (8,3,10,5,1,2)		-- Quarterly, Quarterly Restated, Semi, Semi Restated, Annual, Annual Restated
	AND	d.PointDate <= @DATE
	AND d.Value_ <> '-1E+38'				--Keep out system ingestion error
LEFT JOIN WSPITCmpIssSData cur
	ON	cur.Code = i.Code
	AND	d.PointDate BETWEEN cur.StartDate AND COALESCE(cur.EndDate,GetDATE())
	AND	cur.Item = 56027
LEFT JOIN WsPITCalPrd c
	ON	c.Code = d.Code
	AND	c.PointDate = (SELECT MAX(PointDate) FROM WsPITCalPrd WHERE Code = c.Code AND FreqCode = c.FreqCode AND FiscalPrd = c.FiscalPrd AND PointDate <= d.PointDate)
	AND	c.FreqCode = d.FreqCode
	AND	c.FiscalPrd = d.FiscalPrd
JOIN WsPITItem t
	ON	t.Item = d.Item
JOIN WsPITCode fc
	ON	fc.Code = d.FreqCode
	AND	fc.Type_ = 11
JOIN WsPITDesc fcd
	ON	fcd.Code = fc.Desc_
	AND	fcd.Type_ = 5
LEFT JOIN WsPITCode ut
	ON	ut.Code = c.UpdTypeCode
	AND	ut.Type_ = 13
WHERE m.ID = @QAID



IF OBJECT_ID('tempdb..#TTM', 'U') IS NOT NULL DROP TABLE #TTM

select * 
into #TTM
from (
-- Quarterly
SELECT 
	dly.Date_		AS	CalcDate,
	q0.QAID, q0.WsID, q0.CompanyName,q0.Item,q0.ItemName,
	q0.FreqGroup,q0.PointDate,q0.CalPrdEndDate,q0.Value AS LatestReported, --LatestReported representing latest reported period used to calculate latest valid TTM value
	q0.Value + q1.Value + q2.Value + q3.Value AS TTM , q0.Currency
FROM (SELECT * FROM SDDates_V WHERE Code = 121 and Date_ = @DATE) dly
JOIN #PITData q0

	ON FreqCode in (3,8)
LEFT JOIN #PITData q1
	ON	q1.Code = q0.Code
	AND	q1.FiscalPrd = (q0.FiscalPrd-1)
	AND q1.FreqCode in (3,8)
	AND	q1.PRank = 1
LEFT JOIN #PITData q2
	ON	q2.Code = q0.Code
	AND	q2.FiscalPrd = (q0.FiscalPrd-2)
	AND q2.FreqCode in (3,8)
	AND	q2.PRank = 1
LEFT JOIN #PITData q3
	ON	q3.Code = q0.Code
	AND	q3.FiscalPrd = (q0.FiscalPrd-3)
	AND q3.FreqCode in (3,8)
	AND	q3.PRank = 1

UNION ALL

-- Annual
SELECT 
	dly.Date_		AS	CalcDate,
	a0.QAID, a0.WsID,a0.CompanyName,a0.Item,a0.ItemName,
	a0.FreqGroup,a0.PointDate,a0.CalPrdEndDate,a0.Value AS LatestReported, --LatestReported representing latest reported period used to calculate latest valid TTM value
	a0.Value AS TTM, a0.Currency
FROM (SELECT * FROM SDDates_V WHERE Code = 121 and Date_ = @DATE) dly
JOIN #PITData a0
	on a0.FreqCode in (1,2)

UNION ALL 

-- Semi-Annual
SELECT 
	dly.Date_		AS	CalcDate,
	s0.QAID, s0.WsID,s0.CompanyName,s0.Item,s0.ItemName,
	s0.FreqGroup,s0.PointDate,s0.CalPrdEndDate,s0.Value AS LatestReported, --LatestReported representing latest reported period used to calculate latest valid TTM value
	s0.Value + s1.Value AS TTM, s0.Currency
FROM (SELECT * FROM SDDates_V WHERE Code = 121 and Date_ = @DATE) dly
JOIN #PITData s0
	on s0.FreqCode in (5,10)
LEFT JOIN #PITData s1
	on s1.prank = 1
	and s1.Code = s0.Code
	and s1.FreqCode in (5,10)
	AND	s1.FiscalPrd = (s0.FiscalPrd-1)
) A

IF OBJECT_ID('tempdb..#TTMRank', 'U') IS NOT NULL DROP TABLE #TTMRank
SELECT
	*,
	ROW_NUMBER() OVER (PARTITION BY WsID,CalcDate ORDER BY CalPrdEndDate DESC,PointDate DESC,CASE FreqGroup WHEN 'Q' THEN 1 WHEN 'S' THEN 2 ELSE 3 END ASC) AS TTMRank
into #TTMRank
FROM #TTM
WHERE TTM is not null

--select * from #TTM
--select * from #TTMRank 

-- Datastream Close Price using PointDate
select 
	MX.ID, MX.SecCode, MX.Name
	, P.InfoCode, cast(P.MarketDate as date) as MarketDate, P.Close_--, P.PCurrency
	, TD.WSID
	, TD.FreqGroup
	, cast(TD.PointDate as date) as PointDate, cast(TD.CalPrdEndDate as date) as CalPrdEndDate , TD.TTM--, TD.Currency
	, coalesce(CM.ConsolMktVal, (P.Close_ * NS.NumShrs * 1000)) / TD.TTM as Price_to_TTM_Sales

from vw_SecurityMasterX MX
join vw_SecurityMappingX MP
	on MP.SecCode = MX.SecCode
	and MP.Typ = MX.Typ
	and MP.VenType = 33
join DS2CtryQtInfo DI
	on DI.InfoCode = MP.VenCode
join vw_Ds2Pricing P
	on P.InfoCode = DI.InfoCode
	and P.AdjType = 2
	and P.IsPrimExchQt = 'Y'
join Ds2NumShares NS
	on NS.InfoCode = DI.InfoCode
	and NS.EventDate = (select max(EventDate) from Ds2NumShares where InfoCode = NS.InfoCode and EventDate <= P.MarketDate)

join vw_Ds2ConsolidatedMktCap CM
	on CM.InfoCode = DI.InfoCode
	and CM.ValDate = P.MarketDate

join #TTMRank TD
	on TD.QAID = MX.ID
	and P.MarketDate = TD.PointDate

where 
MX.ID = @QAID
order by TD.FreqGroup, TD.CalPrdEndDate, TD.PointDate 



