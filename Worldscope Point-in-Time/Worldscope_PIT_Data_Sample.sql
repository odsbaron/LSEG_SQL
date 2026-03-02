
/*
	-------------------------------------------------------------------
	WORLDSCOPE FUNDAMENTALS POINT-IN-TIME SAMPLE QUERY
	-------------------------------------------------------------------

	The below query extracts Worldscope PIT sample data for given QAID 

	Licenses needed for this Query: Worldscope PIT

	MAINTENANCE LOG
	Date			Developer			Action		Notes
	-------------------------------------------------------------------
	Oct 2021        Brian Leung			Created


*/

-- Worldscope PIT 
DECLARE @PERIODENDDATE AS DATE, @ITEM AS INT
DECLARE @QAID as varchar(100)
SET @PERIODENDDATE = '2019-09-30'
SET @ITEM = 1001 -- Net Sales Or Revenues
SET @QAID = 'IBM'

select
	'WS PIT' as Vendor, MX.ID as QAID, MX.SecCode, /*MX.Sedol, MX.Cusip, MX.ISIN, */MX.Name
	, I.WSID, I.Code as WSCode, I.NameShort
	, cast(V.PointDate as date) as PointDate
	, CASE
		WHEN V.FreqCode in (3, 4, 8, 9)
		THEN 'Q' + CONVERT(CHAR(1), (V.FiscalPrd%4) + 1) + 'Y' + SUBSTRING(CONVERT(CHAR(4), (V.FiscalPrd/4)), 3, 2)
		WHEN V.FreqCode in (1, 2)
		THEN 'Y' + SUBSTRING(CONVERT(CHAR(4), V.FiscalPrd), 3, 2)
		WHEN V.FreqCode in (5, 10)
		THEN 'S' + CONVERT(CHAR(1), (V.FiscalPrd%2) + 1) + 'Y' + SUBSTRING(CONVERT(CHAR(4), (V.FiscalPrd / 2)), 3, 2)
		WHEN V.FreqCode in (6, 7, 11, 12)
		THEN 'T' + CONVERT(CHAR(1), (V.FiscalPrd%3) + 1) + 'Y' + SUBSTRING(CONVERT(CHAR(4), (V.FiscalPrd / 3)), 3, 2)
		ELSE null
	END AS Cal_FiscalPrd
	--, V.FiscalPrd
	, d1.Desc_ as FreqDesc
	, cast(V.CalPrdEndDate as date) as CalPrdEndDate
	, V.Value_ --* 1000000 AS [Value]
	, im.Item, im.Name_ as ItemDesc
	, Cur.Value_ as Currency
	--, cast(Rep.Value_ as date) as EPSReportDate
	, c2.Desc_	AS [UpdateType]
from vw_SecurityMasterX MX
join vw_SecurityMappingX MP
	on MP.SecCode = MX.SecCode
	and MP.Typ = MX.Typ
	and MP.VenType = 35
join WSPITInfo I
	on I.Code = MP.VenCode
join WSPITFinVal V
	on	V.Code = I.Code
	--and	V.Item = @ITEM	
	and V.Value_ <> '-1E+38' -- Keep out system ingestion error
join WSPITItem im
	on  im.Item = V.Item
join WSPITCode c1
	on	c1.Code = V.FreqCode
	and	c1.Type_ = 11
join WSPITDesc d1
	on	d1.Code = c1.Desc_
	and	d1.Type_ = 5
left join WSPITCalPrd d
	on	d.Code = i.Code
	and	d.PointDate = (SELECT MAX(PointDate) FROM WsPITCalPrd WHERE Code = d.Code AND FreqCode = d.FreqCode AND FiscalPrd = d.FiscalPrd AND PointDate <= V.PointDate)
	and	d.FreqCode = V.FreqCode
	and	d.FiscalPrd = V.FiscalPrd
left join WSPITCode c2
	on c2.Code = d.UpdTypeCode 
	and c2.Type_ = 13		
left join WSPITCmpIssSData Cur
	on	Cur.Code = I.Code
	and	V.PointDate BETWEEN Cur.StartDate AND COALESCE(Cur.EndDate,GetDATE())
	and	Cur.Item = 56027 -- Iso Currency Code
left join WSPITStmtDData Rep
	on	Rep.Code = I.Code
	and Rep.PointDate = V.PointDate
	and Rep.FreqCode = V.FreqCode
	and Rep.FiscalPrd = V.FiscalPrd
	and	Rep.Item = 5905 -- Earnings Per Share Report Date

where MX.ID = @QAID
--and V.CalPrdEndDate = @PERIODENDDATE
and year(V.CalPrdEndDate) >= 2010
--and V.FreqCode in (1, 2) -- Annual data
--and V.FreqCode in (3, 4, 8, 9) -- Quarterly
--and	V.Item = @ITEM	
order by V.Item, V.CalPrdEndDate, Cal_FiscalPrd, V.PointDate



