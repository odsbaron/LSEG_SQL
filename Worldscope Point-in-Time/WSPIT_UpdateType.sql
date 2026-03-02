/*
	-------------------------------------------------------------------
	WORLDSCOPE FUNDAMENTALS POINT-IN-TIME SAMPLE QUERY
	-------------------------------------------------------------------

	The below query extracts the same item of the same fiscal year and frequency 
	from Worldscope Standard and Worldscope PIT for a given QAID 

	Licenses needed for this Query: Worldscope PIT

	MAINTENANCE LOG
	Date			Developer			Action		Notes
	-------------------------------------------------------------------
	Oct 2021        Brian Leung			Created


*/

DECLARE @PERIODENDDATE AS DATE, @ITEM AS INT
DECLARE @QAID as varchar(100)
SET @PERIODENDDATE = '2012-12-31'
SET @ITEM = 2201 -- Current Assets - Total
SET @QAID = 'TEF'


-- Worldscope Standard
select
	'WS Standard' as Vendor, m.ID as QAID, m.SecCode,  m.Name
	, I.WSID, I.Code as WSCode, I.CompanyName
	, d.Year_
	, Case 
	when d.Freq = 'A' then ' Annual'
	when d.Freq = 'B' then ' Restated – Annual'
	when d.Freq = 'C' then ' Current'
	when d.Freq = 'D' then ' Daily'
	when d.Freq = 'E' then ' Restated – Quarterly Cumulative'
	when d.Freq = 'F' then ' Restated – Semi-Annual'
	when d.Freq = 'G' then ' Annual U.S. GAAP Data (ADRs only)'
	when d.Freq = 'H' then ' Quarterly U.S. GAAP Data (ADRs only)'
	when d.Freq = 'I' then ' Quarterly – Cumulative U.S. GAPP Data (ADRs only)'
	when d.Freq = 'J' then ' Adjustment Period'
	when d.Freq = 'K' then ' Restated – Trimester'
	when d.Freq = 'L' then ' Restated – Trimester Cumulative'
	when d.Freq = 'M' then ' Monthly'
	when d.Freq = 'Q' then ' Quarterly'
	when d.Freq = 'R' then ' Quarterly – Cumulative'
	when d.Freq = 'S' then ' Semi-Annual'
	when d.Freq = 'T' then ' Trimester'
	when d.Freq = 'U' then ' Trimester – Cumulative'
	when d.Freq = 'W' then ' Weekly'
	when d.Freq = '@' then ' Restated – Quarterly'
	End As 'Freq'
	, d.FiscalPeriodEndDate
	, D.Item
	, d.Value_
	, u.ItemName as ItemDesc
	, d.PeriodUpdateDescription
from vw_SecurityMasterX m
join vw_SecurityMappingX w
	on w.SecCode = m.SecCode
	and w.Typ = m.Typ
	and w.VenType = 10
join vw_WSCompanyInfo I
	on I.Code = w.VenCode
join vw_WsItemData d
	on d.Code = I.Code
	and d.Item = @ITEM
join vw_WSItemUnits u
	on u.Code = i.Code
	and u.Item = d.Item
where m.ID = @QAID
and d.FiscalPeriodEndDate = @PERIODENDDATE
--and d.Freq in ('A','B') -- Annual data
and d.Freq in ('E','H','I','Q','R','@') -- Quarterly
order by FiscalPeriodEndDate, d.Year_, d.Seq, d.Freq

-- Worldscope PIT 
select
	'WS PIT' as Vendor, m.ID as QAID, m.SecCode, m.Name
	, I.WSID, I.Code as WSCode, I.NameShort
	, cast(V.PointDate as date) as PointDate
	, V.FreqCode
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
	, d1.Desc_ as FreqDesc
	, cast(V.CalPrdEndDate as date) as CalPrdEndDate
	, V.Value_ --* 1000000 AS [Value]
	, im.Item, im.Name_ as ItemDesc
	, c2.Desc_ AS [UpdateType]
from vw_SecurityMasterX m
join vw_SecurityMappingX w
	on w.SecCode = m.SecCode
	and w.Typ = m.Typ
	and w.VenType = 35
join WSPITInfo I
	on I.Code = w.VenCode
join WSPITFinVal V
	on V.Code = I.Code
	and V.Item = @ITEM
	and V.Value_ <> '-1E+38' -- Keep out system ingestion error
join WSPITItem im
	on  im.Item = V.Item
join WSPITCode c1
	on c1.Code = V.FreqCode
	and c1.Type_ = 11
join WSPITDesc d1
	on d1.Code = c1.Desc_
	and d1.Type_ = 5
left join WSPITCalPrd d
	on d.Code = i.Code
	and d.PointDate = (SELECT MAX(PointDate) FROM WsPITCalPrd WHERE Code = d.Code AND FreqCode = d.FreqCode AND FiscalPrd = d.FiscalPrd AND PointDate <= V.PointDate)
	and d.FreqCode = V.FreqCode
	and d.FiscalPrd = V.FiscalPrd
left join WSPITCode c2
	on c2.Code = d.UpdTypeCode 
	and c2.Type_ = 13
where m.ID = @QAID
and V.CalPrdEndDate = @PERIODENDDATE
--and V.FreqCode in (1, 2) -- Annual data
and V.FreqCode in (3, 4, 8, 9) -- Quarterly
order by V.Item, V.CalPrdEndDate, Cal_FiscalPrd, V.PointDate

