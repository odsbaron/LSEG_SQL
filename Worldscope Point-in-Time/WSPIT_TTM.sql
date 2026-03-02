/*
	@Author:	JSluciak
	@Date:		12/5/2019
	@Desc:		This query returns WS PIT data for quarterly, quarterly restated, annual, annual restated, semi annual, and semi annual restated periods for a universe of WsIDs and a single Item. 
				It will return data as of a single calculation date and show the most recent valid TTM value for each company as of that date.  Valid is defined as a TTM value with proper sequential periods
				to form a valid TTM calculation (quarterly needs 4 sequential periods, semi annual needs 2, annual needs none).


				Identify Weekday Dates: SELECT * FROM SDInfo_v WHERE [Name] LIKE '%Week%'
*/

DECLARE @ITEM INT = 1001;						-- Declare Worldscope item here
DECLARE @DATE SMALLDATETIME = '2019-12-05';		-- Declare start date for timeseries
DECLARE @WSID VARCHAR(MAX) = 'C840O2890';		-- Declare company (WSID PIT <> WSID)


WITH
PITData AS (
	SELECT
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
	FROM WsPITInfo i
	JOIN WsPITFinVal d
		ON	d.Code = i.Code
		AND	d.Item = @ITEM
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
	WHERE i.WSID = @WSID
)
, TTM AS (
SELECT 
	dly.Date_		AS	CalcDate,
	q0.WsID,q0.CompanyName,q0.Item,q0.ItemName,
	q0.FreqGroup,q0.PointDate,q0.CalPrdEndDate,q0.Value AS LatestReported, --LatestReported representing latest reported period used to calculate latest valid TTM value
	q0.Value + q1.Value + q2.Value + q3.Value AS TTM 
FROM (SELECT * FROM SDDates_V WHERE Code = 121 and Date_ = @DATE) dly
JOIN PITData q0
	ON	q0.p0Rank = 1
	and FreqCode in (3,8)
LEFT JOIN PITData q1
	ON	q1.Code = q0.Code
	AND	q1.FiscalPrd = (q0.FiscalPrd-1)
	AND q1.FreqCode in (3,8)
	AND	q1.PRank = 1
LEFT JOIN PITData q2
	ON	q2.Code = q0.Code
	AND	q2.FiscalPrd = (q0.FiscalPrd-2)
	AND q2.FreqCode in (3,8)
	AND	q2.PRank = 1
LEFT JOIN PITData q3
	ON	q3.Code = q0.Code
	AND	q3.FiscalPrd = (q0.FiscalPrd-3)
	AND q3.FreqCode in (3,8)
	AND	q3.PRank = 1

UNION ALL

SELECT 
	dly.Date_		AS	CalcDate,
	a0.WsID,a0.CompanyName,a0.Item,a0.ItemName,
	a0.FreqGroup,a0.PointDate,a0.CalPrdEndDate,a0.Value AS LatestReported, --LatestReported representing latest reported period used to calculate latest valid TTM value
	a0.Value AS TTM
FROM (SELECT * FROM SDDates_V WHERE Code = 121 and Date_ = @DATE) dly
JOIN PITData a0
	on a0.p0rank = 1
	and a0.FreqCode in (1,2)

UNION ALL 

SELECT 
	dly.Date_		AS	CalcDate,
	s0.WsID,s0.CompanyName,s0.Item,s0.ItemName,
	s0.FreqGroup,s0.PointDate,s0.CalPrdEndDate,s0.Value AS LatestReported, --LatestReported representing latest reported period used to calculate latest valid TTM value
	s0.Value + s1.Value AS TTM
FROM (SELECT * FROM SDDates_V WHERE Code = 121 and Date_ = @DATE) dly
JOIN PITData s0
	on s0.p0rank = 1
	and s0.FreqCode in (5,10)
LEFT JOIN PITData s1
	on s1.prank = 1
	and s1.Code = s0.Code
	and s1.FreqCode in (5,10)
	AND	s1.FiscalPrd = (s0.FiscalPrd-1)
)
, TTMRank AS (
SELECT
	*,
	ROW_NUMBER() OVER (PARTITION BY WsID,CalcDate ORDER BY CalPrdEndDate DESC,PointDate DESC,CASE FreqGroup WHEN 'Q' THEN 1 WHEN 'S' THEN 2 ELSE 3 END ASC) AS TTMRank
FROM TTM
WHERE TTM is not null
)

SELECT * FROM TTMRank WHERE TTMRank = 1