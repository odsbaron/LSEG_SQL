/*
	@Author:	JSluciak
	@Date:		11/14/2019
	@Desc:		This query returns WS PIT data for quarterly and quarterly restated periods for a given Company / Item combination. 
				It will return daily dates and show the four most recent reported quarterly periods as od the daily date.

	Identify Weekday Dates: SELECT * FROM SDInfo_v WHERE [Name] LIKE '%Week%'
*/

DECLARE @ITEM INT = 1001;	--NET SALES or REVENUES      DECLARE Worldscope item here
DECLARE @WSID VARCHAR(MAX) = 'C840O2890'; -- APPLE INC   Declare company (WS PIT ID <> WSID)

WITH
QtrlyPITData AS (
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
		d.fiscalprd,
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
		cur.Value_			AS [Currency]
	FROM WsPITInfo i
	JOIN WsPITFinVal d
		ON	d.Code = i.Code
		AND	d.Item = @ITEM
		AND	i.WSID = @WSID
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
)



SELECT
	dly.Date_		AS	DailyDate,
	q0.WsID,q0.CompanyName,q0.Item,q0.ItemName,
	q0.FreqDesc,q0.PointDate,q0.UpdateType,q0.FiscalPrdDesc,q0.CalPrdEndDate,q0.FiscalPeriodEndDate,q0.[Value],q0.Currency,
	q1.FreqDesc,q1.PointDate,q1.UpdateType,q1.FiscalPrdDesc,q1.CalPrdEndDate,q1.FiscalPeriodEndDate,q1.[Value],q1.Currency,
	q2.FreqDesc,q2.PointDate,q2.UpdateType,q2.FiscalPrdDesc,q2.CalPrdEndDate,q2.FiscalPeriodEndDate,q2.[Value],q2.Currency,
	q3.FreqDesc,q3.PointDate,q3.UpdateType,q3.FiscalPrdDesc,q3.CalPrdEndDate,q3.FiscalPeriodEndDate,q3.[Value],q3.Currency
FROM SDDates_V dly
CROSS APPLY (
	SELECT TOP 1 *
	FROM QtrlyPITData q
	WHERE
			dly.Code = 121				-- All Weekdays
		AND	q.FreqCode IN (8,3)		-- Quarterly, Quarterly Restated
		AND	q.PointDate <= dly.Date_
	ORDER BY CalPrdEndDate DESC) q0
CROSS APPLY (
	SELECT TOP 1 *
	FROM QtrlyPITData q
	WHERE
			q.Code = q0.Code
		AND	q.FreqCode IN (8,3)		-- Quarterly, Quarterly Restated
		AND	q.PointDate = (Select max(pointdate) from WSPITFinVal where code = q.Code and FiscalPrd = q.FiscalPrd and item = q.Item and CalPrdEndDate = q.CalPrdEndDate and FreqCode in (3,8) and PointDate <= dly.Date_)
		AND	q.CalPrdEndDate < q0.CalPrdEndDate
	ORDER BY CalPrdEndDate DESC) q1
CROSS APPLY (
	SELECT TOP 1 *
	FROM QtrlyPITData q
	WHERE
			q.Code = q0.Code
		AND	q.FreqCode IN (8,3)		-- Quarterly, Quarterly Restated
		AND	q.PointDate = (Select max(pointdate) from WSPITFinVal where code = q.Code and FiscalPrd = q.FiscalPrd and item = q.Item and CalPrdEndDate = q.CalPrdEndDate and FreqCode in (3,8) and PointDate <= dly.Date_)
		AND	q.CalPrdEndDate < q1.CalPrdEndDate
	ORDER BY CalPrdEndDate DESC) q2
CROSS APPLY (
	SELECT TOP 1 *
	FROM QtrlyPITData q
	WHERE
			q.Code = q0.Code
		AND	q.FreqCode IN (8,3)		-- Quarterly, Quarterly Restated
		AND	q.PointDate = (Select max(pointdate) from WSPITFinVal where code = q.Code and FiscalPrd = q.FiscalPrd and item = q.Item and CalPrdEndDate = q.CalPrdEndDate and FreqCode in (3,8) and PointDate <= dly.Date_)
		AND	q.CalPrdEndDate < q2.CalPrdEndDate
	ORDER BY CalPrdEndDate DESC) q3
WHERE
		dly.Date_ <= GETDATE()
ORDER BY dly.Date_ DESC
