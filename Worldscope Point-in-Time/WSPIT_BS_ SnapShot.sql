/*
	@Author:	JSluciak
	@Date:		11/14/2019
	@Desc:		This query returns WS PIT data for most recent period for a for a given Company / Balance Sheet item combination on a given date. 
				

	Identify Weekday Dates: SELECT * FROM SDInfo_v WHERE [Name] LIKE '%Week%'
*/

DECLARE @ITEM INT = 2003;	-- DECLARE Worldscope balance sheet item here
DECLARE @DATE DATE = '07-29-2013' --Spot Date
DECLARE @WSID VARCHAR(MAX) = 'C840O2890' --Insert WSID (WSID PIT <> WSID)

;
WITH
BSPITData AS (
	SELECT
		i.Code,
		i.WsID,
		i.EntityTypeCode,
		i.NameShort			AS CompanyName,
		t.Item,
		t.Name_				AS [ItemName],
		d.FiscalPrd,
		d.FreqCode,
		fc.Desc_			AS [Freq],
		fcd.Desc_			AS [FreqDesc],
		d.PointDate,
		ut.Desc_			AS [UpdateType],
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
		ROW_NUMBER() OVER (PARTITION BY WSID ORDER BY d.calprdenddate desc, d.pointdate desc) AS RANK_ --Ranks periods for each company, 1 being most recent as of @Date
	FROM WsPITInfo i
	JOIN WsPITFinVal d
		ON	d.Code = i.Code
		AND	d.Item = @ITEM
		AND d.FreqCode IN (1,2,3,8,5,10)		-- All frequencies(Annual, Quarterly, Semi)
		and D.PointDate <= @DATE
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

SELECT 
	A.WsID,A.CompanyName,A.Item,A.ItemName,
	A.FreqDesc,A.PointDate,A.UpdateType,A.FiscalPrd,A.FiscalPrdDesc,A.CalPrdEndDate,A.FiscalPeriodEndDate,A.[Value] as RecentBalanceSheet,A.Currency
FROM  BSPITData A
	WHERE RANK_ = 1 --Takes most recent reported value from @Date for each Company
