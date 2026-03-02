
/*
	-------------------------------------------------------------------
	WORLDSCOPE FUNDAMENTALS POINT-IN-TIME SAMPLE RATIO QUERY
	-------------------------------------------------------------------

	The below query extracts Worldscope PIT sample Ratios for given QAID 

	Licenses needed for this Query: Worldscope PIT

	MAINTENANCE LOG
	Date			Developer			Action		Notes
	-------------------------------------------------------------------
	Oct 2021        Brian Leung			Created


*/

-- Worldscope PIT 
DECLARE @ITEM AS INT
DECLARE @QAID as varchar(100)
SET @ITEM = 8101 -- Quick Ratio
SET @QAID = 'AAPL'

select
	'WS PIT' as Vendor, MX.ID as QAID, MX.SecCode, MX.Name
	, I.WSID, I.Code as WSCode, I.NameShort
	,cast(R.PointDate as date) as PointDate, R.FreqCode, d1.Desc_ as FreqDesc, R.FiscalPrd
	, R.Item, im.Name_ as ItemDesc, R.Value_

from vw_SecurityMasterX MX
join vw_SecurityMappingX MP
	on MP.SecCode = MX.SecCode
	and MP.Typ = MX.Typ
	and MP.VenType = 35
join WSPITInfo I
	on I.Code = MP.VenCode
join WSPITRatios R
	on R.Code = I.Code
join WSPITItem im
	on  im.Item = R.Item
join WSPITCode c1
	on c1.Code = R.FreqCode
	and c1.Type_ = 11
join WSPITDesc d1
	on d1.Code = c1.Desc_
	and d1.Type_ = 5
where 
MX.ID = @QAID
and R.Item = @ITEM 
order by R.CalPrdEndDate, R.PointDate



 -- WSPIT Ratio
select * from WSPITItem where tablecode like '%D%'
