
-- CORE TABLE VIEWS

 
/*----------------------------------------------------------------------------------------------------------------------
	@Author:	Jason Sluciak
	@Desc:		This view combines the NA (secmstrx) and global (gsecmstrx) security master tables


	@IdxCols:	secCode

	@Where:		(Where Condition Columns)
				* id or secCode
				* typ
					- 1 = US
					- 6 = Global
	
	@History:
	Date		Modifier		Reason
	------		----------		---------
	2014-7-07	Jason Sluciak	Initial creation of the view
*/----------------------------------------------------------------------------------------------------------------------


if exists (select * from sys.views where object_id = object_id(N'vw_SecurityMasterX'))
drop view vw_SecurityMasterX
go 

create view vw_SecurityMasterX as
	select m.seccode,m.id,m.typ,m.sedol,m.prevSedol,m.sedol2,m.prevSedol2,m.cusip,m.prevcusip,m.isin,m.name,m.country
	from (
		select seccode,id,1 as typ,sedol,prevSedol,sedol2,prevSedol2,cusip,prevcusip,isin,name,country from secmstrx where type_ = 1 
		union all 
		select seccode,id,6 as typ,sedol,prevSedol,sedol2,prevSedol2,cusip,prevcusip,isin,name,country from gsecmstrx where type_ = 10) m

go







/*----------------------------------------------------------------------------------------------------------------------
	@Author:	Jason Sluciak
	@Desc:		This view combines the NA (secmapx) and global (gsecmapx) security mapping tables
				
				
	@IdxCols:	secCode, ventype, rank
	
	@Where:		(Where Condition Columns)
				* secCode
				* ventype
				* rank
				* exchange
				* typ
					- 1 = US
					- 6 = Global
	
	@History:
	Date		Modifier		Reason
	------		----------		---------
	2014-7-07	Jason Sluciak	Initial creation of the view
*/----------------------------------------------------------------------------------------------------------------------


if exists (select * from sys.views where object_id = object_id(N'vw_SecurityMappingX'))
drop view vw_SecurityMappingX
go 

create view vw_SecurityMappingX as
	select p.seccode,p.ventype,p.typ,p.vencode,p.rank,p.exchange,p.startdate,p.enddate
	from (select seccode,ventype,1 as typ,vencode,rank,exchange,startdate,enddate from secmapx union all select seccode,ventype,6 as typ,vencode,rank,exchange,startdate,enddate from gsecmapx) p

go







-- WORLDSCOPE VIEWS


/*----------------------------------------------------------------------------------------------------------------------
	@Author:	Jason Sluciak
	@Desc:		This view create a company level mapping for Worldscope Fundamentals based on the primary security 
				for a TRQA issuer. The end result is a view with all [g]secMstrX seccodes that can be mapped to 
				Worldscope; either directly or through their issuers primary listing.


	@IdxCols:	isrCode, code, type_
	
	@Where:		(WHERE/JOIN Condition Columns)
				* code (same as [g]secMstrX seccode)
				* type_ 
				* vencode
	
	@History:
	Date		Modifier		Reason
	------		----------		---------
	2014-7-08	Jason Sluciak	Initial creation of the view
	2016-09-30	Jason Sluciak	Modified
	2017-06-19	Alessio Fiuman	Modified adding Rank_ and reRank
	2018-08-31	Alessio Fiuman	Modified adding the last passage
*/----------------------------------------------------------------------------------------------------------------------


if exists (select * from sys.views where object_id = object_id(N'vw_WsCompanyMapping'))
drop view vw_WsCompanyMapping
go 

create view vw_WsCompanyMapping as
with
issMapping as (
       select s.isrcode,s.code,s.type_,p.rank + (s.rank /1000000.0) AS rank,p.rank as mapRank,p.vencode,i.wsid
       from prc.prciss s
       left join vw_SecurityMappingX p
              on p.seccode = s.code 
              and p.typ = s.type_ 
              and p.ventype = 10
       left join wsinfo i 
              on i.code = p.vencode 
              and i.entity = 'c'
       where s.type_ in (1,6)
),
primIssMapping as (
       select m1.isrcode,m1.vencode
       from issMapping m1
       join (select isrcode,min(rank) as rank from issMapping where wsid is not null group by isrcode) m2
              on m2.isrcode = m1.isrcode and m2.rank = m1.rank
),
SemiFinal as (

select *
              ,ROW_NUMBER() over (partition by SecCode, Typ, isrCode order by Rank_) as reRank
from (
              select p1.isrcode,p1.code as seccode,p1.type_ as typ,p2.vencode, 2 as Rank_
              from issMapping p1
                     join primIssMapping p2
                           on     p1.isrcode = p2.isrcode
                           and p1.wsid is null

              union 

              select p1.isrcode,sp.SecCode,sp.typ,sp.vencode, 1as Rank_
              from vw_SecurityMappingX sp
              join wsinfo i
                     on     i.code = sp.vencode
                     and    i.entity in ('c', 'a')
                     and sp.ventype = 10
                     and    sp.rank = 1
              left join issMapping p1
                     on     p1.Type_ = sp.typ
                     and    p1.code = sp.seccode 
       ) aa
), Final as 
(
       select isrcode, seccode, typ, vencode
       from SemiFinal 
       where reRank = 1
)
select bb.IsrCode, bb.seccode, bb.typ, coalesce(dd.Code, bb.vencode) as vencode
from Final bb
left join WSSData cc
       on cc.Code = bb.vencode
       and cc.Item = 6115
left join WSInfo dd
       on dd.WsId = cc.Value_

go







/*----------------------------------------------------------------------------------------------------------------------
	@Author:	Ali Anvari
	@Desc:		Worldscope units View

	@IdxCols:	code, item

	@History:
	Date		Modifier		Reason
	------		----------		---------
	2014-08-08	Ali Anvari		Initial creation
	2016-09-30	Jason Sluciak	Modified
	2017-06-15  Alessio Fiuman Modified
*/----------------------------------------------------------------------------------------------------------------------


if exists (select * from sys.views where object_id = object_id(N'vw_WSItemUnits'))
drop view vw_WSItemUnits
go 

create view vw_WSItemUnits as

with

fx as (
       select i.Code,n.Number as item,n.name,
       CASE 
              WHEN n.Name like '%$%' 
                     THEN 'USD' 
              ELSE c.IsoUsed 
       END as currency
from wsitem n
join WSIData i 
       on     i.item = 6027
left join WScurr c 
       on     i.Value_ = c.natcode
)

select
       code,
       item,
       name as itemName,
       CASE
              WHEN item = 5277 THEN currency
              WHEN item NOT IN (5290,5473,5291,5292,5293,5294) AND Name LIKE '%shares%' THEN 'Shares'
              WHEN Name LIKE '%growth%' THEN '%' 
              WHEN item IN (08305,08660,08655,08375,08330,08380,08915,08385,08905,08315,08335,08310,08340,08345,08320,08365,08325,08350,08360,08370,08355,08301,08371,08302,08653,08656,08651,08326,08376,15567,08911,08381,08311,08316,08361,08321,08346,08356,08366,15144,15150,15611,15587,08351,15593,15599,15605,09104 ,09100 ,09101 ,09106 ,09204 ,09200 ,09201 ,09206 ,09604 ,09404 ,09400 ,09401 ,09406 ,09504 ,09304 ,09300 ,09301 ,09306 ,09904 ,08801 ,08806 ,09704,09121,09111,09116,09126,09221,09211,09216,09226,09621,09421,09411,09416,09426,09521,09321,09311,09316,09326,08805,09721) THEN ''
              WHEN Name LIKE '%employees%' THEN 'Persons'
              WHEN Item = 5941 THEN currency + '/share'
              WHEN Name not like '%used to calculate%' and Name not like '%growth%' and (Name like '%PER SHARE%' OR Name like '%Market price%' OR Name like '%Market price%' OR Name like '%eps%' OR Name like '%/share%') THEN currency + '/share'
              WHEN Name like '%ticker%' THEN ''
                       ELSE currency
       END as itemUnits
from fx

go







/*----------------------------------------------------------------------------------------------------------------------
	@Author:	Ali Anvari
	@Desc:		Worldscope fundamental data View

	@IdxCols:	code, item, freq, year_, seq

	@History:
	Date		Modifier		Reason
	------		----------		---------
	2014-08-08	Ali Anvari		Initial creation
	2017-06-15	Alessio Fiuman	Modified
*/----------------------------------------------------------------------------------------------------------------------


if exists (select * from sys.views where object_id = object_id(N'vw_WSItemData'))
drop view vw_WSItemData
go 

create view vw_WSItemData as

with

wsNums as (
select code, item, Freq, Year_, Seq, value_ from wsndata
union
select code, item, Freq, Year_, Seq, value_ from WSIData
),

dai as (
select d.code, d.Freq, d.Year_, d.Seq, d.value_ as periodUpdateFlag, c.Desc_ as periodUpdateDescription
from wssdata d
join wscode c
	on d.Item		= 7034
	and c.field		= 7034
	and c.Section_	= 'A'
	and c.Value_	= d.Value_
)

select	N.Code, N.Item, N.Freq, N.Year_, N.Seq,
		F.value_ as fiscalPeriodEndDate, R.value_ as epsReportDate, D.periodUpdateFlag, D.periodUpdateDescription,
		 C.value_ as currencyOfDocument,
		
		CASE WHEN p.value_ IS not null THEN 'RKD'
		ELSE 'WS' END as periodSource,
		
		N.Value_,
		u.itemUnits,
		u.itemName
 from wsNums N
 left join wsddata F
	on  N.Code  = F.Code
	and N.Freq  = F.Freq
	and N.Year_ = F.Year_
	and N.seq   = F.seq
	and	F.item	= 5350
 left join wsddata R
	on  N.Code  = R.Code
	and N.Freq  = R.Freq
	and N.Year_ = R.Year_
	and N.seq   = R.seq
	and	R.item	= 5905
 left join dai D
	on  N.Code  = D.Code
	and N.Freq  = D.Freq
	and N.Year_ = D.Year_
	and N.seq   = D.seq
 left join wssdata C
	on  N.Code  = C.Code
	and N.Freq  = C.Freq
	and N.Year_ = C.Year_
	and N.seq   = C.seq
	and	C.item	= 6099
 left join wssdata p
	on  N.Code  = p.Code
	and N.Freq  = p.Freq
	and N.Year_ = p.Year_
	and N.seq   = p.seq
	and	P.item = 11565
 left join vw_WSItemUnits u
	on  N.Code  = u.code	
	and N.item  = u.item

go







/*----------------------------------------------------------------------------------------------------------------------
	@Author:	Ali Anvari
	@Desc:		Worldscope Company Info View

	@IdxCols:	code

	@History:
	Date		Modifier		Reason
	------		----------		---------
	2014-08-08	Ali Anvari		Initial creation
*/---------------------------------------------------------------------------------------------------------------------- 


if exists (select * from sys.views where object_id = object_id(N'vw_WSCompanyInfo'))
drop view vw_WSCompanyInfo
go

create view vw_WSCompanyInfo as

with

icbIndustry as
(
select Desc_ as industryDescription, Value_ as industryId from WSCode where Field = 7040 and value_ = 1000*(Value_/1000)
and Section_ = 'A'
union
select Desc_ as industryDescription, Value_ as industryId from WSCode where Field = 7040 and value_ = 1
and Section_ = 'A'
),

icbSuperSector as
(
select Desc_ as superSectorDescription, Value_ as superSectorId from WSCode
 where Field = 7040 and value_ = 100*(Value_/100) and Value_ <> 1000*(Value_/1000)
and Section_ = 'A'
),

icbSector as
(
select Desc_ as sectorDescription, Value_ as sectorId from WSCode
 where Field = 7040 and value_ = 10*(Value_/10) and Value_ <> 100*(Value_/100)
and Section_ = 'A'
),

icbSubSector as
(
select Desc_ as subSectorDescription, Value_ as subSectorId from WSCode
 where Field = 7040 and value_ <> 1 and Value_ <> 10*(Value_/10)
and Section_ = 'A'
),

icbClassification as
(
select
 a.industryDescription as icbIndustryDescription,
 a.industryId as icbIndustryId,
 b.superSectorDescription as icbSuperSectorDescription,
 b.superSectorId as icbSuperSectorId,
 c.sectorDescription as icbSectorDescription,
 c.sectorId as icbSectorId,
 d.subSectorDescription as icbSubSectorDescription,
 d.subSectorId as icbSubSectorId
from icbIndustry a

join icbSuperSector b
	on b.superSectorId between a.industryId and (10*(a.industryId/10)) + 999
join icbSector c
	on (c.sectorId between b.superSectorId and b.superSectorId + 99)
	or (b.superSectorId = 8700 and c.sectorId between b.superSectorId + 200 and b.superSectorId + 299) 
join icbSubSector d
	on d.subSectorId between c.sectorId and c.sectorId + 9
),

icbTab as
(
select code, Value_ as icbCode from WSIData where item = 7040 and Freq = 'C'
),

flagTab as
(
select code, Value_ as activeFlag from WSdData where item = 7015 and Freq = 'C'
),

sourceTab as
(
select code, Value_ as sourceFlag from WSSData where item = 11563 and Freq = 'C'
),

flagged as
(
select i.*,

CASE WHEN a.activeFlag IS null THEN 1
ELSE 0 END as active,

CASE WHEN s.sourceFlag IS not null THEN 'RKD'
ELSE 'WS' END as dataSource

from WSInfo i
left join flagTab a on i.Code = a.Code left join sourceTab s on i.Code = s.code
)

select
	i.code, i.WsId,
	nullif(i.Sedol,'') as Sedol,
	nullif(i.cusip,'') as Cusip,
	i.Name as companyName, n.value_  as worldscopeNationCode,
	c.NatDesc AS nationCodeDescription,
	c.IsoUsed as worldscopeCurrency,
	ic.icbIndustryDescription,
	ic.icbIndustryId,
	ic.icbSuperSectorDescription,
	ic.icbSuperSectorId,
	ic.icbSectorDescription,
	ic.icbSectorId,
	ic.icbSubSectorDescription,
	ic.icbSubSectorId,
	 i.active,
	 i.dataSource
from flagged i
left join WSIData n
	 on i.code = n.code
	and i.Entity = 'C'
	and n.item = 6027
left join WScurr c
	 on n.Value_ = c.natcode
left join icbTab s
	 on n.code = s.code
left join icbClassification ic
	 on s.icbCode = ic.icbSubSectorId

go







/*----------------------------------------------------------------------------------------------------------------------
	@Author:	Ali Anvari
	@Desc:		Worldscope exchange rate view

	@IdxCols:	code, item, freq, year_, seq

	@History:
	Date		Modifier		Reason
	------		----------		---------
	2014-08-08	Ali Anvari		Initial creation
	2014-09-19	Jason Sluciak	Added condition to force the exchange rate to be > 0 (avoid "divide by 0" errors
*/----------------------------------------------------------------------------------------------------------------------


if exists (select * from sys.views where object_id = object_id(N'vw_WsFXAdjustment'))
drop view vw_WsFXAdjustment
go 

create view vw_WsFXAdjustment as

with

finStmtItems as
(
select *,'BS' as financialStmt from WSItem where number in
(1273,1274,1275,2004,2005,2018,2055,2205,2206,2207,2208,2209,2210,2211,2240,2250,
2255,2256,2262,2263,2264,2265,2266,2267,2268,2269,2271,2274,2275,2276,2280,2285,
2286,2287,2300,2501,2502,2503,2504,2505,2506,2507,2508,2509,2510,2511,2512,2513,
2514,2515,2516,2517,2647,2648,2649,2652,2653,2654,2655,2999,3011,3015,3017,3018,
3019,3051,3055,3056,3058,3060,3245,3249,3251,3255,3257,3260,3261,3262,3263,3273,
3351,3401,3426,3448,3449,3450,3451,3480,3481,3490,3491,3492,3493,3494,3495,3496,
3497,3498,3499,3501,3506,3999,18065,18087,18088,18089,18090,18091,18092,18093,
18141,18142,18143,18144,18145,18146,18159,18165,18166,18167,18168,18183,18184,
18214,18228,18229,18232,18280,18281,18282,18286,18289,18290,18293,18299,18352,
18353,18408,18851,18852,18853,18854)
union all
select *,'IS' as financialStmt from WSItem where number in
(1016,1007,1008,1009,1010,1075,1072,1073,1074,1251,1255,1076,1021,1018,1270,1266,1017,
1019,1014,1015,1020,1245,1084,1085,4049,1204,1302,1230,1271,1250,1253,1254,1262,1267,
1301,1401,1451,18186,18187,18188,18189,18185,1501,1503,1504,1505,1551,1701,1706,1601,
18215,18094,18095,18096,18097,18098,18140,1249,1001,1151,1149,1152,1153,1154,1155,1156,
1157,18224,18225,18226,18274,18275,18227,1268,1265,1269,18191,18198,18155,1306,1352,
1351,18200,18150,18175,18324,18571,18572,18573,18574,18575,1651,1751,1705,18218,18170,
18169,18171,18172,18173)
union all
select *,'CF' as financialStmt from WSItem where number in
(4201,4225,4831,4860,4601,4651,4355,4442,4753,4443,4760,4440,4351,4797,4795,4796,4870,
4251,4301,4302,4401,4441,4752,4821,4551,5376,5401,4701,4751,4448,4446,4447,4890,4840,
4851,4201,4225,4831,4401,4251,4301,4302,4351,4440,4443,4441,4442,4821,4446,4796,4450,
4551,5376,5401,4760,4752,4753,4701,4601,4355,4751,4651,4795,4447,4799,4840,4452,4851,
4201,4225,4831,4401,4251,4301,4302,4351,4440,4443,4441,4442,4821,4840,4452,4851,4446,
4796,4450,4551,5376,5401,4601,4355,4701,4751,4651,4760,4752,4753,4795,4447,4799,4811,
4500,4891,4892,18216,4052,4053,4054,4055,4056,4058,4148,4149,4150)
)

select
	v.code,v.item,v.freq,v.year_,v.seq,v.fiscalPeriodEndDate,v.epsReportDate,v.periodUpdateFlag,v.periodUpdateDescription,v.currencyOfDocument,v.periodSource,
	case t.financialStmt when 'BS' then bs.value_ else cfIs.value_ end as rate,
	coalesce(case t.financialStmt when 'BS' then v.value_/bs.value_ else v.value_/cfIs.value_ end,v.value_) as reportedValue,
--	v.itemUnits	-- this should be updated to reflect the currency of docuemnt for applicable items
	
CASE
WHEN v.itemUnits = 'Shares'  THEN 'Shares'
WHEN v.itemUnits = 'Persons' THEN 'Persons'
WHEN v.itemUnits like '%/share' THEN coalesce((v.currencyOfDocument+'/Share'), v.itemUnits)
ELSE coalesce(v.currencyOfDocument, v.itemUnits)
END as itemUnits
	
from vw_WSItemData v
	join finStmtItems t
		on	t.number = v.item
	left join wsndata bs
		on	bs.code = v.code
		and	bs.freq = v.freq
		and	bs.year_ = v.year_
		and	bs.seq = v.seq
		and	bs.item = 18214
		and	bs.value_ > 0
	left join wsndata cfIs
		on	cfIs.code = v.code
		and	cfIs.freq = v.freq
		and	cfIs.year_ = v.year_
		and	cfIs.seq = v.seq
		and	cfIs.item = 18215
		and	cfIs.value_ > 0

go







-- S&P GICS VIEWS


/*----------------------------------------------------------------------------------------------------------------------
	@Author:	Andrew Breton
	@Desc:		This view creates both company-level and issue-level 
				mapping for GICS Sectors, based on direct mapping and 
				primary security. The end result is a view with all 
				[g]secMstrX seccodes that can be mapped to 
				GICS; either directly or through their issuers primary listing.

	@History:
	Date		Modifier		Reason
	------		----------		---------
	2015-2-10	Andrew Breton	Initial creation of the view
*/----------------------------------------------------------------------------------------------------------------------


if exists (select * from sys.views where object_id = object_id(N'vw_SPGICSCompanyMapping'))
drop view vw_SPGICSCompanyMapping
go 

create view vw_SPGICSCompanyMapping as

with
issMapping as (
	select s.isrcode,s.code,s.type_ as Typ,p.rank + (s.rank /1000000.0) AS rank,p.rank as mapRank,p.vencode
	from prc.prciss s
	left join vw_SecurityMappingX p
		on p.seccode = s.code 
		and p.typ = s.type_ 
		and p.ventype = 47
	where s.type_ in (1,6)
),
primIssMapping as (
	select m1.isrcode,m1.vencode
	from issMapping m1
	join (select isrcode,min(rank) as rank from issMapping where vencode is not null group by isrcode) m2
		on m2.isrcode = m1.isrcode and m2.rank = m1.rank
)

-- issues with not direct mapping
select p1.IsrCode,p1.code as SecCode,p1.Typ, si.Gvkey, NULL as IssueVenCode
from issMapping p1
	join primIssMapping p2
		on	p1.isrcode = p2.isrcode
		and p1.vencode is null
	join SPG2SecInfo si
		on si.code = p2.vencode

union

select p1.isrcode,sp.SecCode,sp.Typ as Typ, si.Gvkey, sp.vencode as IssueVenCode
from vw_SecurityMappingX sp
join SPG2SecInfo si
	on	si.code = sp.vencode
	and sp.ventype = 47
	and	sp.rank = 1
left join issMapping p1
	on	p1.Typ = sp.typ
	and	p1.code = sp.seccode	

GO







/*----------------------------------------------------------------------------------------------------------------------
	@Author:	Andrew Breton
	@Desc:		This view creates company-level data for GICS Direct
				(non-time-sensitive) sector data.


	@History:
	Date		Modifier		Reason
	------		----------		---------
	2015-2-10	Andrew Breton	Initial creation of the view
*/----------------------------------------------------------------------------------------------------------------------


if exists (select * from sys.views where object_id = object_id(N'vw_SPGICSD'))
drop view vw_SPGICSD
go

create view vw_SPGICSD as
select 
g.Gvkey,
c2.code as SectorCode,
c2.desc_ as Sector,
c3.code as IndustryGroupCode,
c3.desc_ as IndustryGroup,
c4.code as IndustryCode,
c4.desc_ as Industry,
c5.code as SubindustryCode,
c5.desc_ as Subindustry 
from SPG2DGICS g
join SPG2Code c2
	on left(g.gsubind,2) = c2.code
	and c2.type_ = 2
join SPG2Code c3
	on left(g.gsubind,4) = c3.code
	and c3.type_ = 3
join SPG2Code c4
	on left(g.gsubind,6) = c4.code
	and c4.type_ = 4
join SPG2Code c5
	on left(g.gsubind,8) = c5.code
	and c5.type_ = 5

GO







/*----------------------------------------------------------------------------------------------------------------------
	@Author:	Andrew Breton
	@Desc:		This view creates company-level data for GICS Historical
				(time-sensitive) sector data.

	
	@History:
	Date		Modifier		Reason
	------		----------		---------
	2015-2-10	Andrew Breton	Initial creation of the view
*/----------------------------------------------------------------------------------------------------------------------


if exists (select * from sys.views where object_id = object_id(N'vw_SPGICSH'))
drop view vw_SPGICSH
go

create view vw_SPGICSH as
select 
g.Gvkey,
g.StartDate,
g.EndDate,
c2.code as SectorCode,
c2.desc_ as Sector,
c3.code as IndustryGroupCode,
c3.desc_ as IndustryGroup,
c4.code as IndustryCode,
c4.desc_ as Industry,
c5.code as SubindustryCode,
c5.desc_ as Subindustry 
from SPG2HGICS g
join SPG2Code c2
	on left(g.gsubind,2) = c2.code
	and c2.type_ = 2
join SPG2Code c3
	on left(g.gsubind,4) = c3.code
	and c3.type_ = 3
join SPG2Code c4
	on left(g.gsubind,6) = c4.code
	and c4.type_ = 4
join SPG2Code c5
	on left(g.gsubind,8) = c5.code
	and c5.type_ = 5

GO







/*----------------------------------------------------------------------------------------------------------------------
	@Author:	Andrew Breton
	@Desc:		This view creates a list of all GICS Classifications 
				
	
	@History:
	Date		Modifier		Reason
	------		----------		---------
	2015-2-10	Andrew Breton	Initial creation of the view
*/----------------------------------------------------------------------------------------------------------------------


if exists (select * from sys.views where object_id = object_id(N'vw_SPGICSList'))
drop view vw_SPGICSList
go

create view vw_SPGICSList as
select  
c1.Code,
c1.Desc_ as Desc_,
case when c1.Type_ =2 then 'Sector'
	when c1.Type_ = 3 then 'IndustryGroup'
	when c1.Type_ = 4 then 'Industry'
	else 'Subindustry' end as Level
from spg2code c1
where c1.type_ in (2,3,4,5)

GO







/*----------------------------------------------------------------------------------------------------------------------
	@Author:	Andrew Breton
	@Desc:		This view creates a 4-level tree view 
				of all GICS Classifications.
				
	@History:
	Date		Modifier		Reason
	------		----------		---------
	2015-2-10	Andrew Breton	Initial creation of the view
*/----------------------------------------------------------------------------------------------------------------------


if exists (select * from sys.views where object_id = object_id(N'vw_SPGICSTree'))
drop view vw_SPGICSTree
go

create view vw_SPGICSTree as
select 
left(g.code,2) as SectorCode,
c2.desc_ as Sector,
left(g.code,4) as IndustryGroupCode,
c3.desc_ as IndustryGroup,
left(g.code,6) as IndustryCode,
c4.desc_ as Industry,
g.code as SubindustryCode,
g.desc_ as Subindustry 
from SPG2Code g
join SPG2Code c2
	on left(g.code,2) = c2.code
	and c2.type_ = 2
join SPG2Code c3
	on left(g.code,4) = c3.code
	and c3.type_ = 3
join SPG2Code c4
	on left(g.code,6) = c4.code
	and c4.type_ = 4
where g.type_ = 5

GO







/*----------------------------------------------------------------------------------------------------------------------
	@Author:	Andrew Breton
	@Desc:		This view creates an issue-level view 
				of S&P GICS security info.
				 
					
	@History:
	Date		Modifier		Reason
	------		----------		---------
	2015-2-10	Andrew Breton	Initial creation of the view
*/----------------------------------------------------------------------------------------------------------------------


if exists (select * from sys.views where object_id = object_id(N'vw_SPGICSSecInfo'))
drop view vw_SPGICSSecInfo
go

create view vw_SPGICSSecInfo as
select 
si.code as IssueCode,
si.Gvkey,
si.Ticker,
ci.Name_ as CompanyName,
si.IID,
si.IssueDesc,
si.IssueTypeCode,
d1.desc_ as IssueType,
si.ExchCode,
code1.desc_ as Exchange,
si.isActive,
ci.IncISOCtryCode as CountryOfIncorporation,
ci.DomISOCtryCode as CountryOfDomicile,
ci.isActive as CmpIsActive
from 
SPG2CmpInfo ci
join SPG2SecInfo si
	on ci.gvkey = si.gvkey
join SPG2Desc d1
	on d1.Code = si.issuetypecode
	and d1.type_ = 1
join SPG2Code code1
	on code1.code = si.exchcode
	and code1.type_ = 1

GO







/*----------------------------------------------------------------------------------------------------------------------
	@Author:	Andrew Breton
	@Desc:		This view creates a Company-level view 
				of S&P GICS Company info.
				
	@History:
	Date		Modifier		Reason
	------		----------		---------
	2015-2-10	Andrew Breton	Initial creation of the view
*/----------------------------------------------------------------------------------------------------------------------


if exists (select * from sys.views where object_id = object_id(N'vw_SPGICSCmpInfo'))
drop view vw_SPGICSCmpInfo
go
create view vw_SPGICSCmpInfo as 
select 
ci.Gvkey,
ci.Name_ as CompanyName,
ci.IncISOCtryCode as CountryOfIncorporation,
ci.DomISOCtryCode as CountryOfDomicile,
ci.isActive as CmpIsActive
from 
SPG2CmpInfo ci

GO







-- DATASTREAM VIEWS


/*----------------------------------------------------------------------------------------------------------------------
	@Author:	Jason Sluciak
	@Desc:		This view selects the primary mapping to Datastream
				
				
	@IdxCols:	SecCode, rank
	
	@Where:		(Where Condition Columns)
				* id or SecCode
				* venCode
				* exchange
					- 0 = Global
					- 1 = US
					- 2 = Canada
	
	@History:
	Date		Modifier		Reason
	------		----------		---------
	2014-7-07	Jason Sluciak	Initial creation of the view
	2014-09-19	Jason Sluciak	Modified query to use partitioning. performance improved
*/----------------------------------------------------------------------------------------------------------------------


if exists (select * from sys.views where object_id = object_id(N'vw_Ds2Mapping'))
drop view vw_Ds2Mapping
go

create view vw_Ds2Mapping as

	with 
	exchReRank as (
		select *,row_number() over(partition by SecCode,typ,exchange order by rank asc) as reRank from vw_securityMappingX where ventype = 33
	)
	select SecCode,Typ,Rank,Exchange,VenCode from exchReRank where reRank = 1

go







/*----------------------------------------------------------------------------------------------------------------------
	@Author:	Ali Anvari
	@Desc:		Datastream current information for Security View
				
	@History:
	Date		Modifier		Reason
	------		----------		---------
	2014-29-08	Ali Anvari		Initial creation
	2014-09-10	Ali Anvari		equityStatusDescription now returns null if statusCode is null
								isin CTE changed to return both isin1 and isin2
	2014-09-17	Jason Sluciak	Adding countryTradingIn name column
*/----------------------------------------------------------------------------------------------------------------------



if exists (select * from sys.views where object_id = object_id(N'vw_Ds2SecInfo'))
drop view vw_Ds2SecInfo
go 

create view vw_Ds2SecInfo as

select
	cqi.InfoCode,
	cqi.DsSecCode,
	cqi.DsQtName,
	cqi.IsPrimQt,
	eqi.ExchIntCode as PrimExchIntCode,
	x.ExchName     as PrimaryExchange,
	cqi.Region		as CountryTradingIn,
	ct.name_		as CountryTradingInName,
	cqi.StatusCode,
	case cqi.StatusCode
		when 'S' then 'Suspended'
		when 'A' then 'Active'
		when 'D' then 'Dead'
		else null
	end as StatusDescription,

	cqi.TypeCode	as EquityTypeCode,
	r.Desc_			as EquityTypeDescription
from ds2ctryqtinfo cqi
left join Ds2ExchQtInfo eqi
	on  eqi.InfoCode = cqi.InfoCode
	and eqi.IsPrimExchQt = 'Y'
left join Ds2Exchange x
	on	x.ExchIntCode = eqi.ExchIntCode
left join ds2region ct
	on	ct.region = cqi.region
	and	ct.regcodetypeid = cqi.regcodetypeid
join Ds2XRef r
	on  r.Type_ = 2
	and r.code  = cqi.TypeCode

go







/*----------------------------------------------------------------------------------------------------------------------
	@Author:	Jason Sluciak
	@Desc:		This section creates a view to calculate the adjusted pricing data from datastream in local currency.
				
				
	@IdxCols:	* InfoCode
				* MarketDate
				* ExchIntCode
				* AdjType
	
	@Where:		(Where Condition Columns)
				* InfoCode
				* IsPrimExchQt	-- primary exchange
				* AdjType
					- AdjType = 0 -- Unadjusted prices
					- AdjType = 1 -- split adjusted price
					- AdjType = 2 -- split & spin-off adjusted price
	
	@History:
	Date		Modifier		Reason
	------		----------		---------
	2014-7-07	Jason Sluciak	Initial creation of the views
	2014-9-30	Jason Sluciak	Updated view to include adjTyp of 0 for Unadjusted prices
	2017-06-15	Alessio Fiuman	Modified the IsPrimExhQt
	2021-08-02	Tolga Secer		Update logic to account for InfoCodes with no record in Ds2Adj. E- Emerging market is part of many well-known MSCI indices. The E is Unadjusted quote -hence this is not located in ds2adj table
*/----------------------------------------------------------------------------------------------------------------------


if exists (select * from sys.views where object_id = object_id(N'vw_Ds2Pricing'))
drop view vw_Ds2Pricing
go 

create view vw_Ds2Pricing as

	with
	adjFactor as (
		select 
			InfoCode,
			AdjType,
			adjDate,
			coalesce(endAdjDate,'3000-01-01') as endAdjDate,
			CumAdjFactor
		from ds2adj
		union all
		select  
			a.InfoCode,  
			0 as AdjType,  
			COALESCE(min(adjDate),'1960-01-01') as adjDate,  
			'3000-01-01' as endAdjDate,  
			1 as CumAdjFactor  
		from ds2ctryqtinfo a
		left join ds2adj b
		on a.infocode=b.infocode
		group by a.infocode
	),

	allExchPricing as (
		select * , 'Y' as PrimExch from ds2primqtprc union all select *, 'N' as PrimExch from ds2scdqtprc
	)

	select 
		d.InfoCode,
		case
			when x.altDsCode is not null then x.altDsCode else i.DsCode
		end as DsCode,
		d.MarketDate,
		d.ExchIntCode,
		d.PrimExch as IsPrimExchQt,
		m.ExchName,
		a.AdjType,
		a.CumAdjFactor,
		x.PriceUnit as PriceUnitAdjustment,
			case when x.PriceUnit = 'E-02' then (d.open_*a.CumAdjFactor)/100 
				else d.open_*a.CumAdjFactor end as Open_,
		case when x.PriceUnit = 'E-02' then (d.high*a.CumAdjFactor)/100 
			else d.high*a.CumAdjFactor end as High,
		case when x.PriceUnit = 'E-02' then (d.low*a.CumAdjFactor)/100 
			else d.low*a.CumAdjFactor end as Low,
		case when x.PriceUnit = 'E-02' then (d.Close_*a.CumAdjFactor)/100 
			else d.Close_*a.CumAdjFactor end as Close_,
		case when x.PriceUnit = 'E-02' then (d.bid*a.CumAdjFactor)/100 
			else d.bid*a.CumAdjFactor end as Bid,
		case when x.PriceUnit = 'E-02' then (d.ask*a.CumAdjFactor)/100 
			else d.ask*a.CumAdjFactor end as Ask,
		case when x.PriceUnit = 'E-02' then (d.vwap*a.CumAdjFactor)/100 
			else d.vwap*a.CumAdjFactor end as VWAP,
		d.volume/a.CumAdjFactor as Volume,
		d.consolVol/a.CumAdjFactor as ConsolVol,
		d.isocurrcode as Currency
	from allExchPricing d
		join adjFactor a
			on	a.InfoCode = d.InfoCode
			and	d.MarketDate between a.adjdate and a.endadjdate
		join ds2exchqtinfo x
			on	x.InfoCode = d.InfoCode
			and	x.ExchIntCode = d.ExchIntCode
		join ds2Exchange m
			on	m.ExchIntCode = x.ExchIntCode
		join ds2ctryqtinfo i
			on	i.InfoCode = d.InfoCode

go







/*----------------------------------------------------------------------------------------------------------------------
	@Author:	Jason Sluciak
	@Desc:		This view return total return timeseries for all exchanges associated with a ds InfoCode
				
				
	@IdxCols:	* InfoCode
				* MarketDate
				* ExchIntCode
	
	@Where:		(Where Condition Columns)
				* InfoCode
				* IsPrimExchQt	-- primary exchange
	
	@History:
	Date		Modifier		Reason
	------		----------		---------
	2014-9-30	Jason Sluciak	Initial creation of the view
*/----------------------------------------------------------------------------------------------------------------------


if exists (select * from sys.views where object_id = object_id(N'vw_ds2TotalReturn'))
drop view vw_ds2TotalReturn
go 

create view vw_ds2TotalReturn as
	with
	allRI as (
		select * from ds2primqtri union all select * from ds2scdqtri
	)

	select 
		d.InfoCode,
		case
			when x.altDsCode is not null then x.altDsCode else i.DsCode
		end as DsCode,
		d.MarketDate,
		d.ExchIntCode,
		x.IsPrimExchQt,
		m.ExchName,
		d.RI
	from allRI d
		join ds2exchqtinfo x
			on	x.InfoCode = d.InfoCode
			and	x.ExchIntCode = d.ExchIntCode
		join ds2Exchange m
			on	m.ExchIntCode = x.ExchIntCode
		join ds2ctryqtinfo i
			on	i.InfoCode = d.InfoCode

go







/*----------------------------------------------------------------------------------------------------------------------
	@Author:	Jason Sluciak
	@Desc:		This view calculates the full fx rate history for currencies. Exchange rates are crossed with GBP to find
				the deepest exchange rate history possible.
				
				
	@IdxCols:	fromCurrCode, toCurrCode, exRateDate
	
	@Where:		(Where Condition Columns)
				* fromCurrCode
				* toCurrCode
				* rateType
				* exRateDate
				
	@History:
	Date		Modifier		Reason
	------		----------		---------
	2014-7-07	Jason Sluciak	Initial creation of the views
	2015-2-02	Andrew Breton	Exposing of rateType column and preventing div by zero
*/----------------------------------------------------------------------------------------------------------------------


if exists (select * from sys.views where object_id = object_id(N'vw_Ds2FxCross'))
drop view vw_Ds2FxCross
go 

create view vw_Ds2FxCross as
	select 
		gbp.SourceCode,
		xref.desc_ as 'FXMethodology',
		gbp.FromCurrCode,
		tgt.fromCurrCode as ToCurrCode,
		gbp.rateTypeCode as RateType,
		gbpFx.ExRateDate,
		gbpFx.midRate / tgtFx.midRate as MidRate,
		CASE WHEN tgtFx.bidRate = 0 THEN NULL ELSE gbpFx.bidRate / tgtFx.bidRate END AS BidRate,
		CASE WHEN tgtFx.offerRate = 0 THEN NULL ELSE gbpFx.offerRate / tgtFx.offerRate END AS OfferRate
	from ds2fxcode gbp
		join ds2fxrate gbpFx
			on	gbpFx.exrateintcode = gbp.exrateintcode
			and	gbp.toCurrCode = 'GBP'
		join ds2fxcode tgt
			on	tgt.toCurrCode = gbp.toCurrCode
			and	tgt.rateTypeCode = gbp.rateTypeCode
			and gbp.SourceCode = tgt.SourceCode -- if tables contain Refinitiv rates and WMR rates. SourceCode = 861 = WMR, SourceCode = 1231 = Refinitiv rates
		join ds2fxrate tgtFx
			on	tgtFx.exRateIntCode = tgt.exRateIntCode
			and	tgtFx.exRateDate = gbpFx.exRateDate
			and gbpFx.licflag = tgtFx.licflag 
		join DS2XRef xref 
			on	tgtfx.LicFlag = xref.code 
			and xref.type_ = 1023 
		where tgtFx.midRate > 0

go







/*----------------------------------------------------------------------------------------------------------------------
	@Author:	Jason Sluciak
	@Desc:		This view calculates the adjusted DPS data in Datastream, including currency units.
				
				
	@IdxCols:	InfoCode, EventDate
	
	@Where:		(Where Condition Columns)
				* InfoCode
				* AdjType
				* EventDate

	@History:
	Date		Modifier		Reason
	------		----------		---------
	2014-9-30	Jason Sluciak	Initial creation of the view
*/----------------------------------------------------------------------------------------------------------------------


if exists (select * from sys.views where object_id = object_id(N'vw_Ds2DPS'))
drop view vw_Ds2DPS
go 

create view vw_Ds2DPS as
	with 
	adjFactor as (
		select 
			InfoCode,
			AdjType,
			adjDate,
			coalesce(endAdjDate,'3000-01-01') as endAdjDate,
			CumAdjFactor
		from ds2adj
		union all
		select
			InfoCode,
			0 as AdjType,
			min(adjDate) as adjDate,
			'3000-01-01' as endAdjDate,
			1 as CumAdjFactor
		from ds2adj 
		group by InfoCode
	)

	select
		i.InfoCode,
		iad.EventDate,
		a.AdjType,
		a.CumAdjFactor,
		iad.DPS *a.CumAdjFactor as DPS,
		s.isocurrcode as Currency
	from ds2ctryqtinfo i
		join ds2security s
			on	s.dsSecCode = i.dsSecCode
		join ds2dps iad
			on	iad.InfoCode = i.InfoCode
		join adjFactor a
			on	a.InfoCode = i.InfoCode
			and	iad.EventDate between a.adjdate and a.endadjdate

go







/*----------------------------------------------------------------------------------------------------------------------
	@Author:	Andrew Breton
	@Desc:		This view calculates the dividend yield for a datastream security. 
				DPS data is used for the dividend value, primary exchange close 
				for the price. Dividends are converted into the pricing currency 
				using GBP cross rates when appropriate. Data is not split adjusted. 
				
				The dividend yield is calculated within the SELECT statement as the 
				following:
				(DPS / ( fx-divCcy-GBP/fx-prcCcy-GBP ) ) / Price 
				...and then divided by 100 in the case of E-02 unitType.	
				
	@IdxCols:	InfoCode, ExchIntCode, MarketDate
	
	@Where:		(Where Condition Columns)
				* InfoCode 
				* MarketDate 
				

	@History:
	Date		Modifier		Reason
	------		----------		---------
	2014-7-07	Jason Sluciak	Initial creation of the views
	2015-1-16	Andrew Breton	Restructuring for performance. Removed nested views. 
	2015-10-26	Alessio Fiumano	Fixed GBP bug in dividendYield column 
*/----------------------------------------------------------------------------------------------------------------------


if exists (select * from sys.views where object_id = object_id(N'vw_Ds2DivYield'))
drop view vw_Ds2DivYield
go 

create view vw_Ds2DivYield as

	with 
	allExchPricing as (
		select * from ds2primqtprc union all select * from ds2scdqtprc 
	),
	fxCodeLookup as (
	select fcode.sourcecode,fcode.fromcurrcode, tcode.fromcurrcode as toCurrCode, fcode.ratetypecode, 
	fcode.exrateintcode as fromIntCode, tcode.exrateintcode as toIntCode
	from ds2fxcode fcode
	join ds2fxcode tcode 
		on fcode.toCurrCode = 'GBP'
		and tcode.toCurrCode = fcode.toCurrCode
		and fcode.rateTypeCode = 'SPOT'
		and fcode.rateTypeCode = tcode.rateTypeCode
		and fcode.sourcecode = tcode.sourcecode -- adding this as both WMR and Refinitiv rates are introduced in RQA as per release 7.24 Mar-2021
	--	and fcode.SourceCode = 861 -- adding this as both WMR and Refinitiv rates are introduced in RQA. SourceCode 861 = WMR, 1231 = Refinitiv Rates 
	)
	select 
		codes.SourceCode, case when codes.SourceCode = 1231 then 'Refinitiv' when codes.SourceCode = 861 then 'WMR' end FXMethodology,
		i.InfoCode,
		case
			when x.altDsCode is not null then x.altDsCode else i.DsCode
		end as DsCode,
		d.MarketDate,
		d.Close_ / (case when x.PriceUnit = 'E-02' then 100 else 1 end) as UnadjClose,
		d.ExchIntCode as PrimExchIntCode,
		m.ExchName as PrimaryExchange,
		d.isocurrcode as PriceCurrency,
		s.isocurrcode as DivCurrency,
		((select gbpFx.midrate from  ds2fxrate gbpFx
				where gbpFx.exrateintcode = codes.fromIntCode
				and gbpFx.exRateDate = d.MarketDate and sourcecode = codes.SourceCode -- adding this as both WMR and Refinitiv rates are introduced in RQA
			) / (select tgtFx.midrate from ds2fxrate tgtFx
				where tgtFx.exrateintcode = codes.toIntCode
				and tgtFx.exRateDate = d.MarketDate
				and tgtFx.midRate > 0 and sourcecode = codes.SourceCode ) -- adding this as both WMR and Refinitiv rates are introduced in RQA
		) as FxRate,
				
		(select dps.dps from ds2dps dps
			where dps.InfoCode = d.InfoCode
			and dps.EventDate = (select max(EventDate) from ds2dps dps2
				where dps2.InfoCode = dps.InfoCode
				and dps2.EventDate <=d.MarketDate)
		) as UnadjDPS,
		
		(select max(EventDate) from ds2dps dps2
				where dps2.InfoCode = d.InfoCode
				and dps2.EventDate <=d.MarketDate)
		as DivEventDate,
		  
		((
		  (select dps.dps from ds2dps dps
			where dps.InfoCode = d.InfoCode
			and dps.EventDate = (select max(EventDate) from ds2dps dps2
				where dps2.InfoCode = dps.InfoCode
				and dps2.EventDate <=d.MarketDate)
		  )
			/ ((select gbpFx.midrate 
			from  ds2fxrate gbpFx
				where gbpFx.exrateintcode = codes.fromIntCode
				and gbpFx.exRateDate = d.MarketDate and sourcecode = codes.SourceCode  -- adding this as both WMR and Refinitiv rates are introduced in RQA
			) / (select tgtFx.midrate from ds2fxrate tgtFx
				where tgtFx.exrateintcode = codes.toIntCode
				and tgtFx.exRateDate = d.MarketDate
				and tgtFx.midRate > 0 and sourcecode = codes.SourceCode) -- adding this as both WMR and Refinitiv rates are introduced in RQA
		)
		) / (nullif(d.Close_, 0) / (case when x.PriceUnit = 'E-02' then 100 else 1 end)) ) 
		as DivYield
		
	from ds2ctryqtinfo i
		join ds2security s
			on	s.dsSecCode = i.dsSecCode
		join ds2exchqtinfo x
			on	x.InfoCode = i.InfoCode
			and	x.ExchIntCode = 
				(select ExchIntCode from DS2ExchQtInfo 
				where InfoCode = x.InfoCode and IsPrimExchQt = 'y')
		join ds2Exchange m
			on	m.ExchIntCode = x.ExchIntCode
		join allExchPricing d 
			on d.InfoCode = i.InfoCode
			and d.ExchIntCode = x.ExchIntCode	
		join fxCodeLookup codes
			on codes.fromCurrcode = s.isocurrcode
			and codes.toCurrCode = d.isocurrcode
GO







/*----------------------------------------------------------------------------------------------------------------------
	@Author:	Jason Sluciak
	@Desc:		This view provides security market cap information.  Uses primary exchange pricing. 
				
	@IdxCols:	* InfoCode
				* MarketDate
				* ExchIntCode
	
	@Where:		(Where Condition Columns)
				* InfoCode
				* MarketDate
			
				
	@History:
	Date		Modifier		Reason
	------		----------		---------
	2014-10-06	Jason Sluciak	Initial creation of view
	2017-06-15	Alessio Fiuman	Modified the view vw_Ds2Pricing
*/----------------------------------------------------------------------------------------------------------------------


go
if exists (select * from sys.views where object_id = object_id(N'vw_Ds2MktCap'))
drop view vw_Ds2MktCap
go 

create view vw_Ds2MktCap as
	select 
		a.InfoCode,
		a.MarketDate, 
		a.ExchIntCode as PrimExchIntCode, 
		a.ExchName as PrimaryExchange, 
		a.Close_ as UnadjClose,
		b.NumShrs*1000 as NumShrs,    
		b.NumShrs*1000*a.Close_ as MktCap, 
		a.currency as Currency, 
		b.EventDate
	from vw_Ds2Pricing a
	outer apply (
			select top 1 x.EventDate, x.NumShrs
			from DS2NumShares x
			where a.InfoCode=x.InfoCode
			and x.EventDate<=a.MarketDate
			order by x.EventDate desc
		) b
	where a.AdjType = 0 and a.IsPrimExchQt = 'Y'

GO







/*----------------------------------------------------------------------------------------------------------------------
	@Author:	Andrew Breton
	@Desc:		This view provides free float market cap information. Utilizes primary exchange pricing. 
	
	@IdxCols:	* InfoCode
				* MarketDate
				* ExchIntCode
	
	@Where:		(Where Condition Columns)
				* InfoCode
				* MarketDate
				
	@History:
	Date		Modifier		Reason
	------		----------		---------
	2014-10-06	Jason Sluciak	Initial creation
	2015-01-16	Andrew Breton	Restructuring for performance. Removed nested views.
*/----------------------------------------------------------------------------------------------------------------------


if exists (select * from sys.views where object_id = object_id(N'vw_Ds2FreeFloatMktCap'))
drop view vw_Ds2FreeFloatMktCap
go 

create view vw_Ds2FreeFloatMktCap as
	with 
	allExchPricing as (
		select * from ds2primqtprc union all select * from ds2scdqtprc 
	)
	select 
		i.InfoCode,
		d.MarketDate, 
		x.ExchIntCode as PrimExchIntCode,
		m.ExchName as PrimaryExchange,
		d.Close_ / (case when x.PriceUnit = 'E-02' then 100 else 1 end) as UnadjClose,
		(select 1000 * s.NumShrs
			from ds2numshares s          
		    where s.EventDate = (SELECT MAX(EventDate) FROM ds2numshares
                        WHERE InfoCode = i.InfoCode AND EventDate <= d.MarketDate)
			and s.InfoCode = i.InfoCode 
		) as NumShrs,
		
		(SELECT MAX(EventDate) FROM ds2numshares
			WHERE InfoCode = i.InfoCode AND EventDate <= d.MarketDate
		) as ShrsEventDate,
                        
		(select ff.FreeFloatPct
			from ds2sharehldgs ff
            where ff.valdate = (SELECT MAX(valdate) FROM ds2sharehldgs 
                        WHERE InfoCode = i.InfoCode AND valdate <= d.MarketDate)
			and ff.InfoCode = i.InfoCode  
		) as FreeFloatPct,
		
		(SELECT MAX(valdate) FROM ds2sharehldgs 
			WHERE InfoCode = i.InfoCode AND valdate <= d.MarketDate
		) as FreeFloatValDate,
                        
		(select (1000 * (s.NumShrs * d.Close_ * ff.FreeFloatPct)/100 )
				/ (case when x.PriceUnit = 'E-02' then 100 else 1 end)
			from ds2numshares s          
			join ds2sharehldgs ff
                on s.InfoCode = ff.InfoCode
                and ff.valdate = (SELECT MAX(valdate) FROM ds2sharehldgs 
                        WHERE InfoCode = i.InfoCode AND valdate <= d.MarketDate)
                and s.EventDate = (SELECT MAX(EventDate) FROM ds2numshares
                        WHERE InfoCode = i.InfoCode AND EventDate <= d.MarketDate)
			where ff.InfoCode = i.InfoCode 
			and s.InfoCode = i.InfoCode 
		) as FreeFloatMktCap,
		
		d.ISOCurrCode as Currency
	from ds2ctryqtinfo i
	join ds2exchqtinfo x
			on	x.InfoCode = i.InfoCode
			and x.ExchIntCode = 
				(select ExchIntCode from DS2ExchQtInfo 
				where InfoCode = i.InfoCode and IsPrimExchQt = 'y')
	join ds2Exchange m
			on	m.ExchIntCode = x.ExchIntCode
	join allExchPricing d
			on d.InfoCode = i.InfoCode
			and	x.ExchIntCode = d.ExchIntCode
	
GO







/*----------------------------------------------------------------------------------------------------------------------
	@Author:	Jason Sluciak
	@Desc:		This view provides consolidated market cap information

	@IdxCols:	* InfoCode
				* valDate
	
	@Where:		(Where Condition Columns)
				* InfoCode
				* valDate				
	@History:
	Date		Modifier		Reason
	------		----------		---------
	2014-10-06	Jason Sluciak	Initial creation
*/----------------------------------------------------------------------------------------------------------------------


if exists (select * from sys.views where object_id = object_id(N'vw_Ds2ConsolidatedMktCap'))
drop view vw_Ds2ConsolidatedMktCap
go 

create view vw_Ds2ConsolidatedMktCap as
	select
		m.InfoCode,
		m.ValDate,
		m.consolmktval*1000000 as ConsolMktVal,
		i.Primisocurrcode as Currency
	from ds2ctryqtinfo i
		join ds2mktval m
			on	m.InfoCode = i.InfoCode
		
GO







-- TRBC Views


/*----------------------------------------------------------------------------------------------------------------------
	@Author:	Andrew Breton
	@Desc:		This view maps the TRBC records
				 
					
	@History:
	Date		Modifier		Reason
	------		----------		---------
	2015-12-01	Andrew Breton	Initial creation of the view
*/-----------------------------------------------------------------------------------------------------------------


if exists (select * from sys.views where object_id = object_id(N'vw_TRBCMapping'))
drop view vw_TRBCMapping
go 

create view vw_TRBCMapping as

with RDCMappingX as (
		select seccode,ventype,1 as typ,vencode,rank,exchange,startdate,enddate from rdcsecmapx 
		where ventype = 49 and rank=1
		union all 
		select seccode,ventype,6 as typ,vencode,rank,exchange,startdate,enddate from rdcgsecmapx
		where ventype = 49 and rank=1
		
),

issMapping as (
	select s.isrcode,s.code,s.type_ as Typ,s.rank AS rank,p.rank as mapRank,p.vencode
	from prc.prciss s
	left join RDCMappingX p
		on p.seccode = s.code 
		and p.typ = s.type_ 
	where s.type_ in (1,6)
),

primIssMapping as (
	select m1.isrcode,m1.vencode
	from issMapping m1
	join (select isrcode,min(rank) as rank from issMapping where vencode is not null group by isrcode) m2
		on m2.isrcode = m1.isrcode and m2.rank = m1.rank
)

-- issues with not direct mapping
select p1.IsrCode,p1.code as SecCode,p1.Typ, si.orgID, NULL as IssueVenCode
from issMapping p1
	join primIssMapping p2
		on	p1.isrcode = p2.isrcode
		and p1.vencode is null
	join RDCINSTRINFO si 
		on si.instrid = p2.vencode

union

select p1.isrcode,sp.SecCode,sp.Typ as Typ, si.orgID, sp.vencode as IssueVenCode
from RDCMappingX sp
join RDCINSTRINFO si
	on	si.instrid = sp.vencode
	and	sp.rank = 1
left join issMapping p1
	on	p1.Typ = sp.typ
	and	p1.code = sp.seccode	

GO







/*----------------------------------------------------------------------------------------------------------------------
	@Author:	Andrew Breton
	@Desc:		This view shows the historical TRBC classification
				 
					
	@History:
	Date		Modifier		Reason
	------		----------		---------
	2015-12-01	Andrew Breton	Initial creation of the view
*/-----------------------------------------------------------------------------------------------------------------


if exists (select * from sys.views where object_id = object_id(N'vw_TRBCHistory'))
drop view vw_TRBCHistory
go 

create view vw_TRBCHistory as 

SELECT	
		D.OrgID
,		C10.TRBCID		
,		C10.HierarchicalID
,		(SELECT Max(v) 
			FROM (VALUES (d.startdate), (c10.startdate), (c8.startdate),(c6.startdate),(c4.startdate),(c2.startdate)) AS value(v)) as StartDate  
,		(SELECT Min(v) 
			FROM (VALUES (d.enddate), (c10.enddate), (c8.enddate),(c6.enddate),(c4.enddate),(c2.enddate)) AS value(v)) as EndDate  

,		C2.HIERARCHICALID AS EcoSectCode
,		C2.mnemonic AS EcoMnemonic
,		C2.shortTitle AS EcoShortTitle
,		C2.TITLE  AS EconomicSector 
,		C2.shortdesc as EcoShortDesc
,		C2.longDesc as EcoLongDesc
,		C4.HIERARCHICALID AS BusSectCode
,		C4.mnemonic AS BusMnemonic
,		C4.shortTitle AS BusShortTitle
,		C4.TITLE AS BusinessSector
,		C4.shortdesc as BusShortDesc
,		C4.longDesc as BusLongDesc
,		C6.HIERARCHICALID AS IndGrpCode
,		C6.mnemonic AS IndGrpMnemonic
,		C6.shortTitle AS IndGrpShortTitle
,		C6.TITLE AS IndustryGroup
,		C6.shortdesc as IndGrpShortDesc
,		C6.longDesc as IndGrpLongDesc
,		C8.HIERARCHICALID AS IndCode
,		C8.mnemonic AS IndMnemonic
,		C8.shortTitle AS IndShortTitle
,		C8.TITLE AS Industry
,		C8.shortdesc as IndShortDesc
,		C8.longDesc as IndLongDesc
,		CASE WHEN LEN(C10.HIERARCHICALID) = 10 THEN C10.HIERARCHICALID ELSE NULL END AS ActCode 
,		CASE WHEN LEN(C10.HIERARCHICALID) = 10 THEN C10.mnemonic ELSE NULL END AS ActMnemonic
,		CASE WHEN LEN(C10.HIERARCHICALID) = 10 THEN C10.shortTitle ELSE NULL END AS ActShortTitle
,		CASE WHEN LEN(C10.HIERARCHICALID) = 10 THEN C10.TITLE ELSE NULL END AS Activity
,		CASE WHEN LEN(C10.HIERARCHICALID) = 10 THEN C10.shortdesc ELSE NULL END as ActShortDesc
,		CASE WHEN LEN(C10.HIERARCHICALID) = 10 THEN C10.longDesc ELSE NULL END as ActLongDesc

FROM RDCTRBCDATA D

JOIN RDCTRBCINFOCHG C10	-- HIGHEST GRANULARITY LEVEL; ACTIVITY LEVEL OR INDUSTRY, DEPENDING ON LENGTH = 10 vs 8
	ON C10.TRBCID = D.TRBCID

JOIN RDCTRBCINFOCHG C8 -- INDUSTRY LEVEL
    ON LEFT(C10.HIERARCHICALID, 8) = C8.HIERARCHICALID

JOIN RDCTRBCINFOCHG C6 -- INDGROUP LEVEL
	ON LEFT(C10.HIERARCHICALID, 6) = C6.HIERARCHICALID
       
JOIN RDCTRBCINFOCHG C4  -- BUSINESS SECTOR LEVEL
	ON LEFT(C10.HIERARCHICALID, 4) = C4.HIERARCHICALID

JOIN RDCTRBCINFOCHG C2 -- ECON SECTOR LEVEL
	ON LEFT(C10.HIERARCHICALID, 2) = C2.HIERARCHICALID

--below criteria determines what combination of start & end dates warrant a new row. 
where 
(SELECT Max(v) 
			FROM (VALUES (d.startdate), (c10.startdate), (c8.startdate),(c6.startdate),(c4.startdate),(c2.startdate)) AS value(v))
 <= (SELECT Min(v) 
			FROM (VALUES (d.enddate), (c10.enddate), (c8.enddate),(c6.enddate),(c4.enddate),(c2.enddate),(getdate())) AS value(v))

GO







/*----------------------------------------------------------------------------------------------------------------------
	@Author:	Andrew Breton
	@Desc:		This view shows the information of the Organization records
				 
					
	@History:
	Date		Modifier		Reason
	------		----------		---------
	2015-12-01	Andrew Breton	Initial creation of the view
*/-----------------------------------------------------------------------------------------------------------------


if exists (select * from sys.views where object_id = object_id(N'vw_TRBCOrgInfo'))
drop view vw_TRBCOrgInfo
go 

create view vw_TRBCOrgInfo as 
Select
	t.OrgId
,	t.ComName as CommonName
,	t.LegalName
,	t.ShortName
,	case t.OrgStatus when 'AC' then 'Active' when 'DC' then 'Inactive' else NULL end as orgStatus
,	t.CntryHQISOCode
,	r27165.desc_ as CntryHQ
,	t.CntryOfIncCode
,	r30986.desc_ as CntryOfInc
,	t.ISOCurrCode
,	r80867.desc_ as Currency
,	t.OrgTypeCode
,	case t.OrgTypeCode 
		when 'CO' then 'Corporation'
		when 'FD' then 'Fund'
		when 'GA' then 'Government Agency'
		when 'GP' then 'State & Provincial'
		when 'GT' then 'Government'
		when 'SP' then 'Supranational'
		when 'CF' then 'Closed End Fund'
		when 'OF' then 'Open End Fund'
		when 'NC' then 'Not Categorized'
		when 'PC' then 'Private Corporation'
		when 'CTLB' then 'Central Bank'
		when 'MUNI' then 'Municipal'
		when 'TREA' then 'Treasury'
		when 'PS' then 'Pseudo Organization'
		else NULL end as OrgType
from RDCOrgInfo t
left join RDCDesc r27165
	on r27165.code = t.CntryHQISOCode
	and r27165.Type_ = 27165
left join RDCDesc r30986
	on r30986.code = t.CntryOfIncCode
	and r30986.Type_ = 30986
left join RDCDesc r80867
	on r80867.code = t.ISOCurrCode
	and r80867.Type_ = 80867

GO







/*----------------------------------------------------------------------------------------------------------------------
	@Author:	Andrew Breton
	@Desc:		This view shows the information for the instruments
				 
					
	@History:
	Date		Modifier		Reason
	------		----------		---------
	2015-12-01	Andrew Breton	Initial creation of the view
*/-----------------------------------------------------------------------------------------------------------------


if exists (select * from sys.views where object_id = object_id(N'vw_TRBCInstrInfo'))
drop view vw_TRBCInstrInfo
go 

create view vw_TRBCInstrInfo as 
select
	t.InstrID
,	t.InstrStatusCode
,	case t.instrstatuscode 
		when 'DE' then 'Defaulted'
		when 'EX' then 'Exchanged'
		when 'ME' then 'Merged'
		when 'MA' then 'Matured'
		when 'RE' then 'Redenominated'
		when 'AC' then 'Active'
		when 'DC' then 'De-activated'
		when 'NA' then 'Not applicable'
		else NULL end as InstrStatus
,	t.ComName as CommonName
,	t.InstrType
,	t.IssueISOCurrCode
,	r80867.desc_ as IssueCurrency
,	t.RCSAssetCla
,	t.OrgID
from RDCInstrInfo t
join RDCDesc r80867
	on t.IssueISOCurrCode = r80867.Code 
	and r80867.Type_ = 80867
GO







-- IBES V2 VIEWS


/*----------------------------------------------------------------------------------------------------------------------
	@Author:	Alessio Fiuman
	@Desc:		This view shows the Actual surprises from IBES V2.
	
	@IdxCols:	PerEndDate, EstPermID, Measure, IsParent, PerType, FYEMonth, WinType, WinLength
				
	@History:
	Date		Modifier			Reason
	------		----------			---------
	2016-09-26	Alessio Fiuman		Initial creation of the view
*/----------------------------------------------------------------------------------------------------------------------


IF OBJECT_ID('[dbo].[vw_IBES2ActSurpr]', 'V') IS NOT NULL
    DROP VIEW [dbo].[vw_IBES2ActSurpr];
GO

CREATE VIEW [dbo].[vw_IBES2ActSurpr] AS

	SELECT			  i.IBESTicker
					, d.EstPermID
					, d.IsParent
					, d.Measure
					, m.[Description]		AS Measure_Code
					, p.[Description]		AS Measure_Desc
					, d.PerType
					, t.[Description]		AS Period_Desc
					, d.FYEMonth
					, d.PerEndDate
					, d.WinType
					, d.WinLength
					, d.WinEndDate
					, d.WinEndOffset
					, d.ActivationDate
					, d.DefActSurprise
					, d.DefActSUEScore
					, d.RegionPermID
					, r.[description]		AS Region_Desc

		FROM		[dbo].[TREActSurpWin]	AS d
		
		LEFT JOIN	[dbo].[TREInfo]			AS i
			ON		d.EstPermID				= i.EstPermID
			
		LEFT JOIN	[dbo].[TRECode]			AS m		
			ON		m.CodeType				= 4
			AND		m.Code					= d.Measure
		
		LEFT JOIN	[dbo].[TRECode]			AS p		
			ON		p.CodeType				= 5
			AND		p.Code					= d.Measure
		
		LEFT JOIN	[dbo].[TRECode]			AS t		
			ON		t.CodeType				= 2
			AND		t.Code					= d.PerType
			
		LEFT JOIN	[dbo].[TRECode]			AS r		
			ON		r.CodeType				= 12
			AND		r.Code					= d.RegionPermID	

GO







/*----------------------------------------------------------------------------------------------------------------------
	@Author:	Alessio Fiuman
	@Desc:		This view shows the Actuals from IBES V2 unifying reported, restated and GoForward records.
	
	@IdxCols:	EffectiveDate, EstPermID, Measure, IsParent, PerType, PerEndDate, FYEMonth, ActType
				
	@History:
	Date		Modifier			Reason
	------		----------			---------
	2016-09-26	Alessio Fiuman		Initial creation of the view
*/----------------------------------------------------------------------------------------------------------------------


IF OBJECT_ID('[dbo].[vw_IBES2Actuals]', 'V') IS NOT NULL
    DROP VIEW [dbo].[vw_IBES2Actuals];
GO

CREATE VIEW [dbo].[vw_IBES2Actuals] AS

	SELECT			  i.IBESTicker
					, d.EstPermID
					, d.IsParent
					, d.ActType
					, d.Measure
					, m.[Description]		AS Measure_Code
					, p.[Description]		AS Measure_Desc
					, d.PerType
					, t.[Description]		AS Period_Desc
					, d.FYEMonth
					, d.PerEndDate
					, d.EffectiveDate
					, d.EffectiveOffset
					, d.[ExpireDate]
					, d.ExpireOffset
					, d.AnnounceDate
					, d.AnnounceOffset
					, d.ActivationDate
					, d.UnitType
					, d.DefActValue
					, d.DefCurrPermID
					, dn.[Description]		AS DefCurr_Desc
					, d.DefScale
					, d.DefCurrAdj
					, d.NormActValue
					, d.NormCurrPermID
					, cn.[Description]		AS NormCurr_Desc
					, d.NormScale
					, d.NormSplitFactor
					, d.NormCurrAdj
					, d.AsContribActValue
					, d.AsContribCurrPermID
					, an.[Description]		AS AsContribCurr_Desc
					, d.AsContribScale
					, d.RegionPermID
					, r.[description]		AS Region_Desc

		FROM		(	select *
								,'Reported' as ActType
						from [dbo].[TREActRpt]		
							union all
						select *
								,'Restated' as ActType
						from [dbo].[TREActRst]
							union all
						select *
								,'GoForward' as ActType
						from [dbo].[TREActGoFwd]
					)						AS d
		
		LEFT JOIN	[dbo].[TREInfo]			AS i
			ON		d.EstPermID				= i.EstPermID
			
		LEFT JOIN	[dbo].[TRECode]			AS m		
			ON		m.CodeType				= 4
			AND		m.Code					= d.Measure
		
		LEFT JOIN	[dbo].[TRECode]			AS p		
			ON		p.CodeType				= 5
			AND		p.Code					= d.Measure
		
		LEFT JOIN	[dbo].[TRECode]			AS t		
			ON		t.CodeType				= 2
			AND		t.Code					= d.PerType

		LEFT JOIN	[dbo].[TRECode]			AS dn		
			ON		dn.CodeType				= 7
			AND		dn.Code					= d.DefCurrPermID

		LEFT JOIN	[dbo].[TRECode]			AS cn		
			ON		cn.CodeType				= 7
			AND		cn.Code					= d.NormCurrPermID

		LEFT JOIN	[dbo].[TRECode]			AS an		
			ON		an.CodeType				= 7
			AND		an.Code					= d.AsContribCurrPermID	
		
		LEFT JOIN	[dbo].[TRECode]			AS r		
			ON		r.CodeType				= 12
			AND		r.Code					= d.RegionPermID

GO







/*----------------------------------------------------------------------------------------------------------------------
	@Author:	Alessio Fiuman
	@Desc:		This view shows the detail aperiodic estimates from IBES V2.
				It works only for percentages (only percentage records are present in TREDetAper table at the moment 
				of the creation of this view).
				You can have duplicate records in case of multiple restrictions during the validity period 
				of an estimate.
	
	@IdxCols:	EffectiveDate, EstPermID, Measure, IsParent, PerType, BrokerID, DomainAction, StopDate
				
	@History:
	Date		Modifier			Reason
	------		----------			---------
	2016-09-26	Alessio Fiuman		Initial creation of the view
	2018-07-14	Alessio Fiuman		Small changes on flags for confirmed records
*/----------------------------------------------------------------------------------------------------------------------


IF OBJECT_ID('[dbo].[vw_IBES2DetAper]', 'V') IS NOT NULL
    DROP VIEW [dbo].[vw_IBES2DetAper];
GO

CREATE VIEW [dbo].[vw_IBES2DetAper] AS

	SELECT			  i.IBESTicker
					, d.EstPermID	
					, d.IsParent	
					, d.Measure	
					, m.[Description]		AS Measure_Code
					, p.[Description]		AS Measure_Desc
					, d.PerType	
					, t.[Description]		AS Period_Desc
					, d.BrokerID			
					, brk.BrokerName
					, d.DomainAction
					, da.[Description]		AS DomainAction_Desc			
					, d.EffectiveDate
					, d.EffectiveOffset						
					, d.[ExpireDate]	
					, d.ExpireOffset
					, d.AnnounceDate
					, d.AnnounceOffset
					, d.ActivationDate
					, dr.EffectiveDate		AS StopDate
					, dr.EffectiveOffset    AS StopOffset
					, dr.[ExpireDate]		AS StopExpireDate
					, dr.ExpireOffset		AS StopExpireOffset
					, dr.ActivationDate		AS StopActivationDate
					, dr.RestrExpireDate	
					, dr.RestrExpireOffset  
					, dr.RestrType
					, d.IsOpen
					, d.IsConfirmed
					, d.IsExcluded
					, d.IsPublic
					, d.UnitType
					, d.DefEstValue	
					, d.DefCurrPermID	
					, dn.[Description]		AS DefCurr_Desc
					, d.DefScale
					, d.DefCurrAdj	
					, d.NormEstValue	
					, d.NormCurrPermID	
					, cn.[Description]		AS NormCurr_Desc
					, d.NormScale	
					, d.NormSplitFactor
					, d.NormCurrAdj	
					, d.AsContribEstValue
					, d.AsContribCurrPermID	
					, an.[Description]		AS AsContribCurr_Desc
					, d.AsContribScale	
					, d.DocType
					, d.DocID
					, d.RegionPermID
					, r.[description]		AS Region_Desc

		FROM		(	select *
						from [dbo].[TREDetAper]		
								union all
						select aa.EstPermID
								,aa.Measure
								,aa.IsParent
								,aa.PerType
								,aa.BrokerID
								,aa.ConfirmDate as EffectiveDate
								,aa.DomainAction
								,Null as EffectiveOffset
								,aa.[ExpireDate]
								,aa.ExpireOffset
								,bb.AnnounceDate
								,bb.AnnounceOffset
								,aa.ActivationDate
								,aa.IsOpen
								,1 as IsConfirmed
								,bb.IsExcluded
								,bb.IsPublic
								,bb.UnitType
								,bb.DefEstValue
								,bb.DefCurrPermID
								,bb.DefScale
								,bb.DefCurrAdj
								,bb.NormEstValue
								,bb.NormCurrPermID
								,bb.NormScale
								,bb.NormSplitFactor
								,bb.NormCurrAdj
								,bb.AsContribEstValue
								,bb.AsContribCurrPermID
								,bb.AsContribScale
								,aa.DocType
								,aa.DocID
								,aa.RegionPermID
						from [dbo].[TREDetConfAper] aa
						join [dbo].[TREDetAper] bb
							ON		aa.EstPermID			= bb.EstPermID
							AND		aa.Measure				= bb.Measure
							AND		aa.IsParent				= bb.IsParent
							AND		aa.PerType				= bb.PerType
							AND		aa.BrokerID				= bb.BrokerID
							AND		DATEADD(mi, -(aa.EstEffectiveOffset),  aa.EstEffectiveDate)	= DATEADD(mi, -(bb.EffectiveOffset), bb.EffectiveDate)
							AND		aa.DomainAction = 5
							AND		bb.DomainAction = 4
					) d
		
		LEFT JOIN	[dbo].[TREInfo]			AS i
			ON		d.EstPermID				= i.EstPermID
		
		LEFT JOIN	[dbo].[TREDetRestr]		AS dr
			ON		dr.EstPermID			= d.EstPermID
			AND		dr.BrokerID				= d.BrokerID
			AND		dr.RestrType			= 'FR'
			AND     DATEADD(mi, -(isnull(d.EffectiveOffset, 0)), d.EffectiveDate) <= isnull(DATEADD(mi, -(dr.ExpireOffset), dr.[ExpireDate]), '2079-09-09')
			AND     isnull(DATEADD(mi, -(d.ExpireOffset), d.[ExpireDate]), '2079-09-09') >= DATEADD(mi, -(dr.EffectiveOffset), dr.EffectiveDate)

		LEFT JOIN	[dbo].[TREBrokers]		AS brk
			ON		brk.BrokerID			= d.BrokerID

		LEFT JOIN	[dbo].[TRECode]			AS m		
			ON		m.CodeType				= 4
			AND		m.Code					= d.Measure

		LEFT JOIN	[dbo].[TRECode]			AS t		
			ON		t.CodeType				= 2
			AND		t.Code					= d.PerType

		LEFT JOIN	[dbo].[TRECode]			AS dn		
			ON		dn.CodeType				= 7
			AND		dn.Code					= d.DefCurrPermID

		LEFT JOIN	[dbo].[TRECode]			AS cn		
			ON		cn.CodeType				= 7
			AND		cn.Code					= d.NormCurrPermID

		LEFT JOIN	[dbo].[TRECode]			AS an		
			ON		an.CodeType				= 7
			AND		an.Code					= d.AsContribCurrPermID	

		LEFT JOIN	[dbo].[TRECode]			AS da		
			ON		da.CodeType				= 13
			AND		da.Code					= d.DomainAction	
			
		LEFT JOIN	[dbo].[TRECode]			AS p		
			ON		p.CodeType				= 5
			AND		p.Code					= d.Measure
		
		LEFT JOIN	[dbo].[TRECode]			AS r		
			ON		r.CodeType				= 12
			AND		r.Code					= d.RegionPermID

GO







/*----------------------------------------------------------------------------------------------------------------------
	@Author:	Alessio Fiuman
	@Desc:		This view shows the detail horizon estimates from IBES V2.
				You can have duplicate records in case of multiple restrictions during the validity period 
				of an estimate.
	
	@IdxCols:	EffectiveDate, EstPermID, Measure, IsParent, PerType, PerLength, BrokerID, DomainAction, StopDate
				
	@History:
	Date		Modifier			Reason
	------		----------			---------
	2016-09-26	Alessio Fiuman		Initial creation of the view
*/----------------------------------------------------------------------------------------------------------------------


IF OBJECT_ID('[dbo].[vw_IBES2DetHzn]', 'V') IS NOT NULL
    DROP VIEW [dbo].[vw_IBES2DetHzn];
GO

CREATE VIEW [dbo].[vw_IBES2DetHzn] AS

	SELECT			  i.IBESTicker
					, d.EstPermID	
					, d.IsParent	
					, d.Measure	
					, m.[Description]		AS Measure_Code
					, p.[Description]		AS Measure_Desc
					, d.PerType	
					, t.[Description]		AS Period_Desc
					, d.PerLength
					, d.BrokerID			
					, brk.BrokerName
					, d.DomainAction
					, da.[Description]		AS DomainAction_Desc				
					, d.EffectiveDate
					, d.EffectiveOffset						
					, d.[ExpireDate]	
					, d.ExpireOffset
					, d.AnnounceDate
					, d.AnnounceOffset
					, d.ActivationDate	
					, dr.EffectiveDate		AS StopDate
					, dr.EffectiveOffset    AS StopOffset
					, dr.[ExpireDate]		AS StopExpireDate
					, dr.ExpireOffset		AS StopExpireOffset
					, dr.ActivationDate		AS StopActivationDate
					, dr.RestrExpireDate	
					, dr.RestrExpireOffset  
					, dr.RestrType
					, d.IsOpen
					, d.IsConfirmed
					, d.IsExcluded
					, d.IsPublic
					, d.UnitType
					, d.DefEstValue	
					, d.DefCurrPermID	
					, dn.[Description]		AS DefCurr_Desc
					, d.DefScale
					, d.DefCurrAdj	
					, d.NormEstValue	
					, d.NormCurrPermID	
					, cn.[Description]		AS NormCurr_Desc
					, d.NormScale	
					, d.NormSplitFactor
					, d.NormCurrAdj
					, d.AsContribEstVal	
					, d.AsContribCurrPermID	
					, an.[Description]		AS AsContribCurr_Desc
					, d.AsContribScale		
					, d.DocType
					, d.DocID
					, d.RegionPermID
					, r.[description]		AS Region_Desc

		FROM		[dbo].[TREDetHzn]		AS d
		
		LEFT JOIN	[dbo].[TREInfo]			AS i
			ON		d.EstPermID				= i.EstPermID
		
		LEFT JOIN	[dbo].[TREDetRestr]		AS dr
			ON		dr.EstPermID			= d.EstPermID
			AND		dr.BrokerID				= d.BrokerID
			AND     DATEADD(mi, -(d.EffectiveOffset), d.EffectiveDate) <= isnull(DATEADD(mi, -(dr.ExpireOffset), dr.[ExpireDate]), '2079-09-09')
			AND     isnull(DATEADD(mi, -(d.ExpireOffset), d.[ExpireDate]), '2079-09-09') >= DATEADD(mi, -(dr.EffectiveOffset), dr.EffectiveDate)

		LEFT JOIN	[dbo].[TREBrokers]		AS brk
			ON		brk.BrokerID			= d.BrokerID

		LEFT JOIN	[dbo].[TRECode]			AS m		
			ON		m.CodeType				= 4
			AND		m.Code					= d.Measure

		LEFT JOIN	[dbo].[TRECode]			AS t		
			ON		t.CodeType				= 2
			AND		t.Code					= d.PerType

		LEFT JOIN	[dbo].[TRECode]			AS dn		
			ON		dn.CodeType				= 7
			AND		dn.Code					= d.DefCurrPermID

		LEFT JOIN	[dbo].[TRECode]			AS cn		
			ON		cn.CodeType				= 7
			AND		cn.Code					= d.NormCurrPermID

		LEFT JOIN	[dbo].[TRECode]			AS an		
			ON		an.CodeType				= 7
			AND		an.Code					= d.AsContribCurrPermID	

		LEFT JOIN	[dbo].[TRECode]			AS da		
			ON		da.CodeType				= 13
			AND		da.Code					= d.DomainAction
			
		LEFT JOIN	[dbo].[TRECode]			AS p		
			ON		p.CodeType				= 5
			AND		p.Code					= d.Measure
		
		LEFT JOIN	[dbo].[TRECode]			AS r		
			ON		r.CodeType				= 12
			AND		r.Code					= d.RegionPermID

GO







/*----------------------------------------------------------------------------------------------------------------------
	@Author:	Alessio Fiuman
	@Desc:		This view shows the detail periodic estimates from IBES V2.
				You can have duplicate records in case of multiple restrictions during the validity period 
				of an estimate.
				The Fiscal Period indicator works only if there have not been Fiscal Period End Date changes,
				and it is based on the EstimateDate.
	
	@IdxCols:	EffectiveDate, EstPermID, Measure, IsParent, PerType, PerEndDate, FYEMonth, PerLength, BrokerID, 
				DomainAction, StopDate
				
	@History:
	Date		Modifier			Reason
	------		----------			---------
	2016-09-26	Alessio Fiuman		Initial creation of the view
	2018-07-14	Alessio Fiuman		Small changes on flags for confirmed records
*/----------------------------------------------------------------------------------------------------------------------


IF OBJECT_ID('[dbo].[vw_IBES2DetPer]', 'V') IS NOT NULL
    DROP VIEW [dbo].[vw_IBES2DetPer];
GO

CREATE VIEW [dbo].[vw_IBES2DetPer] AS

	SELECT		i.IBESTicker
					, d.EstPermID	
					, d.IsParent	
					, d.Measure	
					, m.[Description]		AS Measure_Code
					, p.[Description]		AS Measure_Desc
					, d.PerType	
					, t.[Description]		AS Period_Desc
					, pa.PerLength	
					, p1.PerIndex-p0.PerIndex	AS HistoricalPeriodIndex	
					, CASE d.PerType	WHEN 3 THEN 'FQ' 
										WHEN 4 THEN 'FY' 
										WHEN 5 THEN 'FS' 
										WHEN 1 THEN 'LTG' 
										WHEN 2 THEN 'FM' END
						+ CAST(p1.PerIndex-p0.PerIndex AS CHAR(3))	AS HPIShort_Desc
					, d.BrokerID			
					, brk.BrokerName
					, d.FYEMonth	
					, d.PerEndDate	
					, d.DomainAction
					, da.[Description]		AS DomainAction_Desc				
					, d.EffectiveDate
					, d.EffectiveOffset						
					, d.[ExpireDate]	
					, d.ExpireOffset
					, d.AnnounceDate
					, d.AnnounceOffset
					, d.ActivationDate
					, dr.EffectiveDate		AS StopDate
					, dr.EffectiveOffset    AS StopOffset
					, dr.[ExpireDate]		AS StopExpireDate
					, dr.ExpireOffset		AS StopExpireOffset
					, dr.ActivationDate		AS StopActivationDate
					, dr.RestrExpireDate	
					, dr.RestrExpireOffset  
					, dr.RestrType
					, d.IsOpen
					, d.IsConfirmed
					, d.IsExcluded
					, d.IsPublic
					, d.UnitType
					, d.DefEstValue	
					, d.DefCurrPermID	
					, dn.[Description]		AS DefCurr_Desc
					, d.DefScale
					, d.DefCurrAdj	
					, d.NormEstValue	
					, d.NormCurrPermID	
					, cn.[Description]		AS NormCurr_Desc
					, d.NormScale	
					, d.NormSplitFactor
					, d.NormCurrAdj	
					, d.AsContribEstValue
					, d.AsContribCurrPermID	
					, an.[Description]		AS AsContribCurr_Desc
					, d.AsContribScale	
					, d.DocType
					, d.DocID
					, d.RegionPermID
					, r.[description]		AS Region_Desc

		FROM		(	select *
						from [dbo].[TREDetPer]		
								union all
						select aa.EstPermID
								,aa.Measure
								,aa.IsParent
								,aa.PerType
								,aa.PerEndDate
								,aa.FYEMonth
								,aa.BrokerID
								,aa.ConfirmDate as EffectiveDate
								,aa.DomainAction
								,Null as EffectiveOffset
								,aa.[ExpireDate]
								,aa.ExpireOffset
								,bb.AnnounceDate
								,bb.AnnounceOffset
								,aa.ActivationDate
								,aa.IsOpen
								,1 as IsConfirmed
								,bb.IsExcluded
								,bb.IsPublic
								,bb.UnitType
								,bb.DefEstValue
								,bb.DefCurrPermID
								,bb.DefScale
								,bb.DefCurrAdj
								,bb.NormEstValue
								,bb.NormCurrPermID
								,bb.NormScale
								,bb.NormSplitFactor
								,bb.NormCurrAdj
								,bb.AsContribEstValue
								,bb.AsContribCurrPermID
								,bb.AsContribScale
								,aa.DocType
								,aa.DocID
								,aa.RegionPermID
						from [dbo].[TREDetConfPer] aa
						join [dbo].[TREDetPer] bb
							ON		aa.EstPermID			= bb.EstPermID
							AND		aa.Measure				= bb.Measure
							AND		aa.IsParent				= bb.IsParent
							AND		aa.PerType				= bb.PerType
							AND		aa.PerEndDate			= bb.PerEndDate
							AND		aa.FYEMonth				= bb.FYEMonth
							AND		aa.BrokerID				= bb.BrokerID
							AND		DATEADD(mi, -(aa.EstEffectiveOffset),  aa.EstEffectiveDate)	= DATEADD(mi, -(bb.EffectiveOffset), bb.EffectiveDate)
							AND		aa.DomainAction = 5
							AND		bb.DomainAction = 4
					) d
		
		LEFT JOIN	[dbo].[TREInfo]			AS i
			ON		d.EstPermID				= i.EstPermID
		
		LEFT JOIN	[dbo].[TREDetRestr]		AS dr
			ON		dr.EstPermID			= d.EstPermID
			AND		dr.BrokerID				= d.BrokerID
			AND		dr.RestrType			= 'FR'
			AND     DATEADD(mi, -(isnull(d.EffectiveOffset, 0)), d.EffectiveDate) <= isnull(DATEADD(mi, -(dr.ExpireOffset), dr.[ExpireDate]), '2079-09-09')
			AND     isnull(DATEADD(mi, -(d.ExpireOffset), d.[ExpireDate]), '2079-09-09') >= DATEADD(mi, -(dr.EffectiveOffset), dr.EffectiveDate)

		LEFT JOIN	[dbo].[TREBrokers]		AS brk
			ON		brk.BrokerID			= d.BrokerID

		LEFT JOIN	[dbo].[TREPerAdvance]	AS pa		
			ON		d.EstPermID				= pa.EstPermID	
			AND		d.PerType				= pa.PerType
			AND		d.FYEMonth				= pa.FYEMonth
			AND		pa.Periodicity			= 3
			AND		DATEADD(mi, -(isnull(d.EffectiveOffset, 0)), d.EffectiveDate)	>=	DATEADD(mi, -(pa.EffectiveOffset), pa.EffectiveDate)
			AND		DATEADD(mi, -(isnull(d.EffectiveOffset, 0)), d.EffectiveDate)	<	isnull(DATEADD(mi, -(pa.ExpireOffset), pa.[ExpireDate]), '2079-09-09') 

		LEFT JOIN	[dbo].[TREPerIndex]		AS p0		
			ON		pa.EstPermID			= p0.EstPermID
			AND		pa.PerType				= p0.PerType
			AND		pa.FYEMonth				= p0.FYEMonth
			AND		pa.PerEndDate			= p0.PerEndDate		
			AND		pa.PerLength			= p0.PerLength	
			AND		pa.Periodicity			= p0.Periodicity
			AND		DATEADD(mi, -(isnull(d.EffectiveOffset, 0)), d.EffectiveDate)	>=	DATEADD(mi, -(p0.EffectiveOffset), p0.EffectiveDate)
			AND		DATEADD(mi, -(isnull(d.EffectiveOffset, 0)), d.EffectiveDate)	<	isnull(DATEADD(mi, -(p0.ExpireOffset), p0.[ExpireDate]), '2079-09-09')

		LEFT JOIN	[dbo].[TREPerIndex]		AS p1		
			ON		d.EstPermID				= p1.EstPermID
			AND		d.PerType				= p1.PerType
			AND		d.FYEMonth				= p1.FYEMonth
			AND		d.PerEndDate			= p1.PerEndDate
			AND		pa.PerLength			= p1.PerLength	
			AND		pa.Periodicity			= p1.Periodicity
			AND		DATEADD(mi, -(isnull(d.EffectiveOffset, 0)), d.EffectiveDate)	>=	DATEADD(mi, -(p1.EffectiveOffset), p1.EffectiveDate)
			AND		DATEADD(mi, -(isnull(d.EffectiveOffset, 0)), d.EffectiveDate)	<	isnull(DATEADD(mi, -(p1.ExpireOffset), p1.[ExpireDate]), '2079-09-09')

		LEFT JOIN	[dbo].[TRECode]			AS m		
			ON		m.CodeType				= 4
			AND		m.Code					= d.Measure

		LEFT JOIN	[dbo].[TRECode]			AS t		
			ON		t.CodeType				= 2
			AND		t.Code					= d.PerType

		LEFT JOIN	[dbo].[TRECode]			AS dn		
			ON		dn.CodeType				= 7
			AND		dn.Code					= d.DefCurrPermID

		LEFT JOIN	[dbo].[TRECode]			AS cn		
			ON		cn.CodeType				= 7
			AND		cn.Code					= d.NormCurrPermID

		LEFT JOIN	[dbo].[TRECode]			AS an		
			ON		an.CodeType				= 7
			AND		an.Code					= d.AsContribCurrPermID	

		LEFT JOIN	[dbo].[TRECode]			AS da		
			ON		da.CodeType				= 13
			AND		da.Code					= d.DomainAction	
			
		LEFT JOIN	[dbo].[TRECode]			AS p		
			ON		p.CodeType				= 5
			AND		p.Code					= d.Measure
		
		LEFT JOIN	[dbo].[TRECode]			AS r		
			ON		r.CodeType				= 12
			AND		r.Code					= d.RegionPermID
			
GO







/*----------------------------------------------------------------------------------------------------------------------
	@Author:	Alessio Fiuman
	@Desc:		This view shows the surprise for the detail periodic estimates from IBES V2.
				You can have duplicate records in case of multiple restrictions during the validity period 
				of an estimate.
				The Fiscal Period indicator works only if there have not been Fiscal Period End Date changes,
				and it is based on the EstimateDate.
	
	@IdxCols:	EffectiveDate, EstPermID, Measure, IsParent, PerType, PerEndDate, FYEMonth, PerLength, BrokerID, 
				DomainAction, StopDate
				
	@History:
	Date		Modifier			Reason
	------		----------			---------
	2016-09-26	Alessio Fiuman		Initial creation of the view
	2018-07-14	Alessio Fiuman		Small changes on flags for confirmed records
*/----------------------------------------------------------------------------------------------------------------------


IF OBJECT_ID('[dbo].[vw_IBES2DetPerSurpr]', 'V') IS NOT NULL
    DROP VIEW [dbo].[vw_IBES2DetPerSurpr];
GO

CREATE VIEW [dbo].[vw_IBES2DetPerSurpr] AS


	SELECT		i.IBESTicker
					, d.EstPermID	
					, d.IsParent	
					, d.Measure	
					, m.[Description]		AS Measure_Code
					, p.[Description]		AS Measure_Desc
					, d.PerType	
					, t.[Description]		AS Period_Desc
					, pa.PerLength	
					, p1.PerIndex-p0.PerIndex	AS HistoricalPeriodIndex	
					, CASE d.PerType	WHEN 3 THEN 'FQ' 
										WHEN 4 THEN 'FY' 
										WHEN 5 THEN 'FS' 
										WHEN 1 THEN 'LTG' 
										WHEN 2 THEN 'FM' END
						+ CAST(p1.PerIndex-p0.PerIndex AS CHAR(3))	AS HPIShort_Desc
					, d.BrokerID			
					, brk.BrokerName
					, d.FYEMonth	
					, d.PerEndDate	
					, d.DomainAction
					, da.[Description]		AS DomainAction_Desc			
					, d.EffectiveDate
					, d.EffectiveOffset						
					, d.[ExpireDate]	
					, d.ExpireOffset
					, d.AnnounceDate
					, d.AnnounceOffset
					, d.ActivationDate
					, dr.EffectiveDate		AS StopDate
					, dr.EffectiveOffset    AS StopOffset
					, dr.[ExpireDate]		AS StopExpireDate
					, dr.ExpireOffset		AS StopExpireOffset
					, dr.ActivationDate		AS StopActivationDate
					, dr.RestrExpireDate	
					, dr.RestrExpireOffset  
					, dr.RestrType
					, d.IsOpen
					, d.IsConfirmed
					, d.IsExcluded
					, d.IsPublic
					, d.UnitType
					, d.DefEstValue	
					, d.DefCurrPermID	
					, dn.[Description]		AS DefCurr_Desc
					, d.DefScale
					, d.DefCurrAdj	
					, d.NormEstValue	
					, d.NormCurrPermID	
					, cn.[Description]		AS NormCurr_Desc
					, d.NormScale	
					, d.NormSplitFactor
					, d.NormCurrAdj	
					, d.AsContribEstValue
					, d.AsContribCurrPermID	
					, an.[Description]		AS AsContribCurr_Desc
					, d.AsContribScale	
					, d.DocType
					, d.DocID
					, d.RegionPermID
					, r.[description]		AS Region_Desc
					, d2.EffectiveDate		AS ActEffectiveDate
					, d2.EffectiveOffset	AS ActEffectiveOffset
					, d2.[ExpireDate]		AS ActExpireDate
					, d2.ExpireOffset		AS ActExpireOffset
					, d2.AnnounceDate		AS ActAnnounceDate
					, d2.AnnounceOffset		AS ActAnnounceOffset
					, d2.ActivationDate		AS ActActivationDate
					, d2.UnitType			AS ActUnitType
					, d2.DefActValue		AS ActDefActValue
					, d2.DefCurrPermID		AS ActDefCurrPermID
					, dn2.[Description]		AS ActDefCurr_Desc
					, d2.DefScale			AS ActDefScale
					, d2.DefCurrAdj			AS ActDefCurrAdj
					, d2.NormActValue		AS ActNormActValue
					, d2.NormCurrPermID		AS ActNormCurrPermID
					, cn2.[Description]		AS ActNormCurr_Desc
					, d2.NormScale			AS ActNormScale
					, d2.NormSplitFactor	AS ActNormSplitFactor
					, d2.NormCurrAdj		AS ActNormCurrAdj	
					, d2.AsContribActValue	AS ActAsContribActValue
					, d2.AsContribCurrPermID	AS ActAsContribCurrPermID
					, an2.[Description]		AS ActAsContribCurr_Desc
					, d2.AsContribScale		AS ActAsContribScale	
					, case	when d.DefCurrAdj = d2.DefCurrAdj and d.DefCurrPermID = d2.DefCurrPermID and d.DefScale = d2.DefScale and d.UnitType = d2.UnitType
							then d2.DefActValue - d.DefEstValue
							else null
					  end as DefAbsSurpr
					, case	when d.NormCurrAdj = d2.NormCurrAdj and d.NormCurrPermID = d2.NormCurrPermID and d.NormScale = d2.NormScale and d.UnitType = d2.UnitType
							then d2.NormActValue - d.NormEstValue
							else null
					  end as NormAbsSurpr
					, case	when d.DefCurrAdj = d2.DefCurrAdj and d.DefCurrPermID = d2.DefCurrPermID and d.DefScale = d2.DefScale and d.UnitType = d2.UnitType
							then (d2.DefActValue - d.DefEstValue)/nullif(d.DefEstValue, 0)
							else null
					  end as DefSurpr
					, case	when d.NormCurrAdj = d2.NormCurrAdj and d.NormCurrPermID = d2.NormCurrPermID and d.NormScale = d2.NormScale and d.UnitType = d2.UnitType
							then (d2.NormActValue - d.NormEstValue)/nullif(d.NormEstValue, 0)
							else null
					  end as NormSurpr

		FROM		(	select *
						from [dbo].[TREDetPer]		
								union all
						select aa.EstPermID
								,aa.Measure
								,aa.IsParent
								,aa.PerType
								,aa.PerEndDate
								,aa.FYEMonth
								,aa.BrokerID
								,aa.ConfirmDate as EffectiveDate
								,aa.DomainAction
								,Null as EffectiveOffset
								,aa.[ExpireDate]
								,aa.ExpireOffset
								,bb.AnnounceDate
								,bb.AnnounceOffset
								,aa.ActivationDate
								,aa.IsOpen
								,1 as IsConfirmed
								,bb.IsExcluded
								,bb.IsPublic
								,bb.UnitType
								,bb.DefEstValue
								,bb.DefCurrPermID
								,bb.DefScale
								,bb.DefCurrAdj
								,bb.NormEstValue
								,bb.NormCurrPermID
								,bb.NormScale
								,bb.NormSplitFactor
								,bb.NormCurrAdj
								,bb.AsContribEstValue
								,bb.AsContribCurrPermID
								,bb.AsContribScale
								,aa.DocType
								,aa.DocID
								,aa.RegionPermID
						from [dbo].[TREDetConfPer] aa
						join [dbo].[TREDetPer] bb
							ON		aa.EstPermID			= bb.EstPermID
							AND		aa.Measure				= bb.Measure
							AND		aa.IsParent				= bb.IsParent
							AND		aa.PerType				= bb.PerType
							AND		aa.PerEndDate			= bb.PerEndDate
							AND		aa.FYEMonth				= bb.FYEMonth
							AND		aa.BrokerID				= bb.BrokerID
							AND		DATEADD(mi, -(aa.EstEffectiveOffset),  aa.EstEffectiveDate)	= DATEADD(mi, -(bb.EffectiveOffset), bb.EffectiveDate)
							AND		aa.DomainAction = 5
							AND		bb.DomainAction = 4
					) d
		
		LEFT JOIN	[dbo].[TREInfo]			AS i
			ON		d.EstPermID				= i.EstPermID
		
		LEFT JOIN	[dbo].[TREDetRestr]		AS dr
			ON		dr.EstPermID			= d.EstPermID
			AND		dr.BrokerID				= d.BrokerID
			AND		dr.RestrType			= 'FR'
			AND     DATEADD(mi, -(isnull(d.EffectiveOffset, 0)), d.EffectiveDate) <= isnull(DATEADD(mi, -(dr.ExpireOffset), dr.[ExpireDate]), '2079-09-09')
			AND     isnull(DATEADD(mi, -(d.ExpireOffset), d.[ExpireDate]), '2079-09-09') >= DATEADD(mi, -(dr.EffectiveOffset), dr.EffectiveDate)

		LEFT JOIN	[dbo].[TREBrokers]		AS brk
			ON		brk.BrokerID			= d.BrokerID

		LEFT JOIN	[dbo].[TREPerAdvance]	AS pa		
			ON		d.EstPermID				= pa.EstPermID	
			AND		d.PerType				= pa.PerType
			AND		d.FYEMonth				= pa.FYEMonth
			AND		pa.Periodicity			= 3
			AND		DATEADD(mi, -(isnull(d.EffectiveOffset, 0)), d.EffectiveDate)	>=	DATEADD(mi, -(pa.EffectiveOffset), pa.EffectiveDate)
			AND		DATEADD(mi, -(isnull(d.EffectiveOffset, 0)), d.EffectiveDate)	<	isnull(DATEADD(mi, -(pa.ExpireOffset), pa.[ExpireDate]), '2079-09-09') 

		LEFT JOIN	[dbo].[TREPerIndex]		AS p0		
			ON		pa.EstPermID			= p0.EstPermID
			AND		pa.PerType				= p0.PerType
			AND		pa.FYEMonth				= p0.FYEMonth
			AND		pa.PerEndDate			= p0.PerEndDate		
			AND		pa.PerLength			= p0.PerLength	
			AND		pa.Periodicity			= p0.Periodicity
			AND		DATEADD(mi, -(isnull(d.EffectiveOffset, 0)), d.EffectiveDate)	>=	DATEADD(mi, -(p0.EffectiveOffset), p0.EffectiveDate)
			AND		DATEADD(mi, -(isnull(d.EffectiveOffset, 0)), d.EffectiveDate)	<	isnull(DATEADD(mi, -(p0.ExpireOffset), p0.[ExpireDate]), '2079-09-09')

		LEFT JOIN	[dbo].[TREPerIndex]		AS p1		
			ON		d.EstPermID				= p1.EstPermID
			AND		d.PerType				= p1.PerType
			AND		d.FYEMonth				= p1.FYEMonth
			AND		d.PerEndDate			= p1.PerEndDate
			AND		pa.PerLength			= p1.PerLength	
			AND		pa.Periodicity			= p1.Periodicity
			AND		DATEADD(mi, -(isnull(d.EffectiveOffset, 0)), d.EffectiveDate)	>=	DATEADD(mi, -(p1.EffectiveOffset), p1.EffectiveDate)
			AND		DATEADD(mi, -(isnull(d.EffectiveOffset, 0)), d.EffectiveDate)	<	isnull(DATEADD(mi, -(p1.ExpireOffset), p1.[ExpireDate]), '2079-09-09')

		LEFT JOIN	[dbo].[TRECode]			AS m		
			ON		m.CodeType				= 4
			AND		m.Code					= d.Measure

		LEFT JOIN	[dbo].[TRECode]			AS t		
			ON		t.CodeType				= 2
			AND		t.Code					= d.PerType

		LEFT JOIN	[dbo].[TRECode]			AS dn		
			ON		dn.CodeType				= 7
			AND		dn.Code					= d.DefCurrPermID

		LEFT JOIN	[dbo].[TRECode]			AS cn		
			ON		cn.CodeType				= 7
			AND		cn.Code					= d.NormCurrPermID

		LEFT JOIN	[dbo].[TRECode]			AS an		
			ON		an.CodeType				= 7
			AND		an.Code					= d.AsContribCurrPermID	

		LEFT JOIN	[dbo].[TRECode]			AS da		
			ON		da.CodeType				= 13
			AND		da.Code					= d.DomainAction	
			
		LEFT JOIN	[dbo].[TRECode]			AS p		
			ON		p.CodeType				= 5
			AND		p.Code					= d.Measure
		
		LEFT JOIN	[dbo].[TRECode]			AS r		
			ON		r.CodeType				= 12
			AND		r.Code					= d.RegionPermID
		
		LEFT JOIN	[dbo].[TREActRpt]		AS d2
			ON		d2.EstPermID = d.EstPermID
			AND		d2.Measure = d.Measure
			AND		d2.IsParent = d.IsParent
			AND		d2.PerType = d.PerType
			AND		d2.PerEndDate = d.PerEndDate
			AND		d2.FYEMonth = d.FYEMonth
			AND		d2.EffectiveDate = (	select MIN(e2.EffectiveDate)
											from [dbo].[TREActRpt]	e2
											where e2.EstPermID = d2.EstPermID
												and e2.Measure = d2.Measure
												and e2.IsParent = d2.IsParent
												and e2.PerType = d2.PerType
												and e2.PerEndDate = d2.PerEndDate
												and e2.FYEMonth = d2.FYEMonth
										)

		LEFT JOIN	[dbo].[TRECode]			AS dn2		
			ON		dn2.CodeType				= 7
			AND		dn2.Code					= d2.DefCurrPermID

		LEFT JOIN	[dbo].[TRECode]			AS cn2		
			ON		cn2.CodeType				= 7
			AND		cn2.Code					= d2.NormCurrPermID

		LEFT JOIN	[dbo].[TRECode]			AS an2		
			ON		an2.CodeType				= 7
			AND		an2.Code					= d2.AsContribCurrPermID	

GO







/*----------------------------------------------------------------------------------------------------------------------
	@Author:	Jason Sluciak
	@Desc:		This view shows the summary periodic estimates from IBES V2

	@IdxCols:	SecCode, RegCode, EstPermID

	@History:
	Date		Modifier			Reason
	------		----------			---------
	2016-07-01	Jason Sluciak		Initial creation of the view
	2016-09-26  Alessio Fiuman		Modification of the join conditions
	2018-07-23	Jason Sluciak		View rewritten
*/----------------------------------------------------------------------------------------------------------------------


IF OBJECT_ID('[dbo].[vw_IBES2Mapping]', 'V') IS NOT NULL
DROP VIEW [dbo].[vw_IBES2Mapping]
GO

CREATE VIEW [dbo].[vw_IBES2Mapping] AS

	SELECT	SecCode
			,RegCode
			,Typ
			,Exchange
			,IBESTicker
			,EstPermID
			,QuotePermID
			,InstrPermID
			,CtryPermID
			,Source_
	FROM (
		SELECT
				i.RegCode,
				CASE i.RegCode WHEN 1 THEN 1 WHEN 0 THEN 6 END AS Typ,
				i.SecCode,
				i.Exchange,
				i.EntType,
				i.[Rank],
				i.MapStartDt,
				i.MapEndDt,
				i.IBESTicker,
				i.EstPermID,
				i.InstrPermID,
				i.QuotePermID,
				i.EffectiveDate,
				i.[ExpireDate],
				i.CtryPermID,
				q.isprimary,
				ROW_NUMBER() OVER (PARTITION BY i.RegCode,i.SecCode, i.Exchange ORDER BY i.[Rank] ASC,q.IsPrimary DESC,i.[ExpireDate] DESC,[EffectiveDate] DESC,i.EntType DESC) AS ReRank,
				CASE  
					WHEN i.EntType = 49 AND q.IsPrimary = 1 THEN 'instrPrimaryQuote' 
					WHEN i.EntType = 55 THEN 'quote' 
					WHEN i.EntType = 49 THEN 'instrument' 
				END AS Source_
			FROM (
				SELECT p.RegCode
						,p.SecCode
						,p.EntType
						,p.[Rank]
						,CASE WHEN i.CtryPermID = 100319 THEN 1 WHEN i.CtryPermID = 100052 THEN 2 ELSE 0 END AS Exchange
						,p.StartDate AS MapStartDt
						,p.EndDate AS MapEndDt
						,i.IBESTicker
						,i.EstPermID
						,i.InstrPermID
						,i.QuotePermID
						,COALESCE(DATEADD(mi,-(i.EffectiveOffset),i.EffectiveDate),'2079-12-31') AS EffectiveDate
						,COALESCE(DATEADD(mi,-(i.ExpireOffset),i.[ExpireDate]),'2079-12-31') AS [ExpireDate]
						,i.CtryPermID 
				FROM PermSecMapX p 
				JOIN TREInfo i 
					ON p.EntPermID =i.InstrPermID 
					AND p.EntType = 49 
				JOIN PermInstrInfo ii 
					ON ii.InstrPermID = i.InstrPermID 
				WHERE i.CtryPermID IN (100052,100319)
						UNION 
				SELECT p.RegCode
						,p.SecCode
						,p.EntType
						,p.[Rank]
						,CASE WHEN i.CtryPermID = 100319 THEN 1 WHEN i.CtryPermID = 100052 THEN 2 ELSE 0 END AS Exchange
						,p.StartDate AS MapStartDt
						,p.EndDate AS MapEndDt
						,i.IBESTicker
						,i.EstPermID
						,i.InstrPermID
						,i.QuotePermID
						,COALESCE(DATEADD(mi,-(i.EffectiveOffset),i.EffectiveDate),'2079-12-31') AS EffectiveDate
						,COALESCE(DATEADD(mi,-(i.ExpireOffset),i.[ExpireDate]),'2079-12-31') AS [ExpireDate]
						,i.CtryPermID 
				FROM PermSecMapX p 
				JOIN TREInfo i 
					ON p.EntPermID =i.QuotePermID 
					AND p.EntType = 55
			) i
			LEFT JOIN PermQuoteRef q
				ON	q.QuotePermID = i.QuotePermID
		) aa
	WHERE aa.reRank = 1


GO







/*----------------------------------------------------------------------------------------------------------------------
	@Author:	Alessio Fiuman
	@Desc:		This view shows the detail recommendations from IBES V2.
				You can have duplicate records in case of multiple restrictions during the validity period 
				of an estimate.
	
	@IdxCols:	EffectiveDate, EstPermID, BrokerID, DomainAction, StopDate
				
	@History:
	Date		Modifier			Reason
	------		----------			---------
	2016-09-26	Alessio Fiuman		Initial creation of the view
	2018-07-14	Alessio Fiuman		Small changes on flags for confirmed records
*/----------------------------------------------------------------------------------------------------------------------


IF OBJECT_ID('[dbo].[vw_IBES2RecDet]', 'V') IS NOT NULL
    DROP VIEW [dbo].[vw_IBES2RecDet];
GO

CREATE VIEW [dbo].[vw_IBES2RecDet] AS

	SELECT			  i.IBESTicker
					, d.EstPermID
					, d.BrokerID			
					, brk.BrokerName
					, d.EffectiveDate
					, d.EffectiveOffset
					, d.DomainAction
					, da.[Description]		AS DomainAction_Desc
					, d.[ExpireDate]
					, d.ExpireOffset
					, d.AnnounceDate
					, d.AnnounceOffset
					, d.ActivationDate
					, dr.EffectiveDate		AS StopDate
					, dr.EffectiveOffset    AS StopOffset
					, dr.[ExpireDate]		AS StopExpireDate
					, dr.ExpireOffset		AS StopExpireOffset
					, dr.ActivationDate		AS StopActivationDate
					, dr.RestrExpireDate	
					, dr.RestrExpireOffset  
					, dr.RestrType
					, d.IsOpen
					, d.IsConfirmed
					, d.IsPublic
					, d.NormRecCode
					, d.NormRecText
					, d.AsContribRecCode
					, d.AsContribRecText
					, d.DocType
					, d.DocID
					, d.RegionPermID
					, r.[description]		AS Region_Desc

		FROM		(	select *
						from [dbo].[TRERecDet]		
								union all
						select aa.EstPermID
								,aa.BrokerID
								,aa.ConfirmDate AS EffectiveDate
								,aa.DomainAction
								,Null AS EffectiveOffset
								,aa.[ExpireDate]
								,aa.ExpireOffset
								,bb.AnnounceDate
								,bb.AnnounceOffset
								,aa.ActivationDate
								,aa.IsOpen
								,1 AS IsConfirmed
								,bb.IsPublic
								,bb.NormRecCode
								,bb.NormRecText
								,bb.AsContribRecCode
								,bb.AsContribRecText
								,aa.DocType
								,aa.DocID
								,aa.RegionPermID
						from [dbo].[TRERecDetConf] aa
						join [dbo].[TRERecDet] bb
							on aa.EstPermID = bb.EstPermID
							and DATEADD(mi, -(aa.RecEffectiveOffset),  aa.RecEffectiveDate)	= DATEADD(mi, -(bb.EffectiveOffset), bb.EffectiveDate)
							and aa.BrokerID = bb.BrokerID
							and aa.DomainAction = 5
							and bb.DomainAction = 4
					)AS d
		
		LEFT JOIN	[dbo].[TREInfo]			AS i
			ON		d.EstPermID				= i.EstPermID
			
		LEFT JOIN	[dbo].[TREDetRestr]		AS dr
			ON		dr.EstPermID			= d.EstPermID
			AND		dr.BrokerID				= d.BrokerID
			AND     DATEADD(mi, -(isnull(d.EffectiveOffset, 0)), d.EffectiveDate) <= isnull(DATEADD(mi, -(dr.ExpireOffset), dr.[ExpireDate]), '2079-09-09')
			AND     isnull(DATEADD(mi, -(d.ExpireOffset), d.[ExpireDate]), '2079-09-09') >= DATEADD(mi, -(dr.EffectiveOffset), dr.EffectiveDate)

		LEFT JOIN	[dbo].[TREBrokers]		AS brk
			ON		brk.BrokerID			= d.BrokerID

		LEFT JOIN	[dbo].[TRECode]			AS da		
			ON		da.CodeType				= 13
			AND		da.Code					= d.DomainAction
		
		LEFT JOIN	[dbo].[TRECode]			AS r		
			ON		r.CodeType				= 12
			AND		r.Code					= d.RegionPermID

GO







/*----------------------------------------------------------------------------------------------------------------------
	@Author:	Alessio Fiuman
	@Desc:		This view shows the summary recommendations from IBES V2.
	
	@IdxCols:	EffectiveDate, EstPermID
				
	@History:
	Date		Modifier			Reason
	------		----------			---------
	2016-09-26	Alessio Fiuman		Initial creation of the view
*/----------------------------------------------------------------------------------------------------------------------


IF OBJECT_ID('[dbo].[vw_IBES2RecSum]', 'V') IS NOT NULL
    DROP VIEW [dbo].[vw_IBES2RecSum];
GO

CREATE VIEW [dbo].[vw_IBES2RecSum] AS

	SELECT			  i.IBESTicker
					, e.*
					, r.[description]		AS Region_Desc

		FROM		[dbo].[TRERecSum]		AS e
		
		LEFT JOIN	[dbo].[TREInfo]			AS i
			ON		e.EstPermID				= i.EstPermID
		
		LEFT JOIN	[dbo].[TRECode]			AS r		
			ON		r.CodeType				= 12
			AND		r.Code					= e.RegionPermID

GO







/*----------------------------------------------------------------------------------------------------------------------
	@Author:	Alessio Fiuman
	@Desc:		This view shows the summary aperiodic estimates from IBES V2.
	
	@IdxCols:	EffectiveDate, EstPermID, Measure, IsParent, PerType
				
	@History:
	Date		Modifier			Reason
	------		----------			---------
	2016-09-26	Alessio Fiuman		Initial creation of the view
*/----------------------------------------------------------------------------------------------------------------------


IF OBJECT_ID('[dbo].[vw_IBES2SumAper]', 'V') IS NOT NULL
    DROP VIEW [dbo].[vw_IBES2SumAper];
GO

CREATE VIEW [dbo].[vw_IBES2SumAper] AS

	SELECT			  i.IBESTicker
					, e.EstPermID
					, e.IsParent
					, e.Measure
					, m.[Description] 		AS Measure_Code
					, p.[Description]		AS Measure_Desc
					, e.PerType
					, t.[Description]		AS Period_Desc
					, e.EffectiveDate
					, e.EffectiveOffset
					, e.[ExpireDate]
					, e.ExpireOffset
					, e.ActivationDate
					, e.IsRealtime
					, e.UnitType
					, e.DefStdDev
					, e.DefHighEst
					, e.DefLowEst
					, e.DefMeanEst
					, e.DefMedianEst
					, e.DefCurrPermID
					, dn.[Description]		AS DefCurr_Desc
					, e.DefScale
					, e.NormStdDev
					, e.NormHighEst
					, e.NormLowEst
					, e.NormMeanEst
					, e.NormMedianEst
					, e.NormCurrPermID
					, cn.[Description]		AS NormCurr_Desc
					, e.NormScale
					, e.NormSplitFactor
					, e.NormCurrAdj
					, e.MarginPct
					, e.NumIncEsts
					, e.NumEsts
					, e.RegionPermID
					, r.[description]		AS Region_Desc

		FROM		[dbo].[TRESumAper]		AS e
		
		LEFT JOIN	[dbo].[TREInfo]			AS i
			ON		e.EstPermID				= i.EstPermID
		
		LEFT JOIN	[dbo].[TRECode]			AS t
			ON		t.CodeType				= 2
			AND		t.Code					= e.PerType
		
		LEFT JOIN	[dbo].[TRECode]			AS cn		
			ON		cn.CodeType				= 7
			AND		cn.Code					= e.NormCurrPermID

		LEFT JOIN	[dbo].[TRECode]			AS dn		
			ON		dn.CodeType				= 7
			AND		dn.Code					= e.DefCurrPermID

		LEFT JOIN	[dbo].[TRECode]			AS m		
			ON		m.CodeType				= 4
			AND		m.Code					= e.Measure
			
		LEFT JOIN	[dbo].[TRECode]			AS p		
			ON		p.CodeType				= 5
			AND		p.Code					= e.Measure
		
		LEFT JOIN	[dbo].[TRECode]			AS r		
			ON		r.CodeType				= 12
			AND		r.Code					= e.RegionPermID

GO







/*----------------------------------------------------------------------------------------------------------------------
	@Author:	Alessio Fiuman
	@Desc:		This view shows the summary horizon estimates from IBES V2.
	
	@IdxCols:	EffectiveDate, EstPermID, Measure, IsParent, PerType, PerLength
				
	@History:
	Date		Modifier			Reason
	------		----------			---------
	2016-09-26	Alessio Fiuman		Initial creation of the view
*/----------------------------------------------------------------------------------------------------------------------


IF OBJECT_ID('[dbo].[vw_IBES2SumHzn]', 'V') IS NOT NULL
    DROP VIEW [dbo].[vw_IBES2SumHzn];
GO

CREATE VIEW [dbo].[vw_IBES2SumHzn] AS


	SELECT			  i.IBESTicker
					, e.EstPermID
					, e.IsParent
					, e.Measure
					, m.[Description] 		AS Measure_Code
					, p.[Description]		AS Measure_Desc
					, e.PerType
					, t.[Description]		AS Period_Desc
					, e.PerLength
					, e.EffectiveDate
					, e.EffectiveOffset
					, e.[ExpireDate]
					, e.ExpireOffset
					, e.ActivationDate
					, e.IsRealtime
					, e.UnitType
					, e.DefStdDev
					, e.DefHighEst
					, e.DefLowEst
					, e.DefMeanEst
					, e.DefMedianEst
					, e.DefCurrPermID
					, dn.[Description]		AS DefCurr_Desc
					, e.DefScale
					, e.NormStdDev
					, e.NormHighEst
					, e.NormLowEst
					, e.NormMeanEst
					, e.NormMedianEst
					, e.NormCurrPermID
					, cn.[Description]		AS NormCurr_Desc
					, e.NormScale
					, e.NormSplitFactor
					, e.NormCurrAdj
					, e.MarginPct
					, e.NumIncEsts
					, e.NumEsts
					, e.RegionPermID
					, r.[description]		AS Region_Desc

		FROM		[dbo].[TRESumHzn]		AS e
		
		LEFT JOIN	[dbo].[TREInfo]			AS i
			ON		e.EstPermID				= i.EstPermID

		LEFT JOIN	[dbo].[TRECode]			AS t
			ON		t.CodeType				= 2
			AND		t.Code					= e.PerType
		
		LEFT JOIN	[dbo].[TRECode]			AS cn		
			ON		cn.CodeType				= 7
			AND		cn.Code					= e.NormCurrPermID

		LEFT JOIN	[dbo].[TRECode]			AS dn		
			ON		dn.CodeType				= 7
			AND		dn.Code					= e.DefCurrPermID

		LEFT JOIN	[dbo].[TRECode]			AS m		
			ON		m.CodeType				= 4
			AND		m.Code					= e.Measure
			
		LEFT JOIN	[dbo].[TRECode]			AS p		
			ON		p.CodeType				= 5
			AND		p.Code					= e.Measure
		
		LEFT JOIN	[dbo].[TRECode]			AS r		
			ON		r.CodeType				= 12
			AND		r.Code					= e.RegionPermID

GO







/*----------------------------------------------------------------------------------------------------------------------
	@Author:	Jason Sluciak
	@Desc:		This view shows the summary periodic estimates from IBES V2
				The Fiscal Period indicator works only if there have not been Fiscal Period End Date changes,
				and it is based on the EstimateDate.

	@IdxCols:	EffectiveDate, EstPermID, Measure, IsParent, PerType, PerEndDate, FYEMonth, PerLength

	@History:
	Date		Modifier			Reason
	------		----------			---------
	2016-04-26	Jason Sluciak		Initial creation of the view
	2016-05-09	Max Mai				Update the initial query for better performance
	2016-05-12	Jason Sluciak		Decided all the output columns
	2016-05-13	Max Mai				Old version wrap up
	2016-09-26  Alessio Fiuman		Modification of the join conditions
*/----------------------------------------------------------------------------------------------------------------------


IF OBJECT_ID('[dbo].[vw_IBES2SumPer]', 'V') IS NOT NULL
    DROP VIEW [dbo].[vw_IBES2SumPer];
GO

CREATE VIEW [dbo].[vw_IBES2SumPer] AS

	SELECT			  i.IBESTicker
					, e.EstPermID
					, e.IsParent
					, e.Measure
					, m.[Description] 		AS Measure_Code
					, p.[Description]		AS Measure_Desc
					, e.PerType
					, t.[Description]		AS Period_Desc
					, pa.PerLength
					, p1.PerIndex-p0.PerIndex	AS HistoricalPeriodIndex
					, CASE e.PerType	WHEN 3 THEN 'FQ' 
										WHEN 4 THEN 'FY' 
										WHEN 5 THEN 'FS' 
										WHEN 1 THEN 'LTG' 
										WHEN 2 THEN 'FM' END
						+ CAST(p1.PerIndex-p0.PerIndex AS CHAR(3))		AS HPIShort_Desc
					, e.FYEMonth
					, e.PerEndDate
					, e.EffectiveDate
					, e.EffectiveOffset
					, e.[ExpireDate]
					, e.ExpireOffset
					, e.ActivationDate
					, e.IsRealtime
					, e.UnitType
					, e.DefStdDev
					, e.DefHighEst
					, e.DefLowEst
					, e.DefMeanEst
					, e.DefMedianEst
					, e.DefCurrPermID
					, dn.[Description]		AS DefCurr_Desc
					, e.DefScale
					, e.NormStdDev
					, e.NormHighEst
					, e.NormLowEst
					, e.NormMeanEst
					, e.NormMedianEst
					, e.NormCurrPermID
					, cn.[Description]		AS NormCurr_Desc
					, e.NormScale
					, e.NormSplitFactor
					, e.NormCurrAdj
					, e.MarginPct
					, e.NumIncEsts
					, e.NumEsts
					, e.RegionPermID
					, r.[description]		AS Region_Desc

		FROM		[dbo].[TRESumPer]		AS e
		
		LEFT JOIN	[dbo].[TREInfo]			AS i
			ON		e.EstPermID				= i.EstPermID

		LEFT JOIN	[dbo].[TREPerAdvance]	AS pa		
			ON		e.EstPermID				= pa.EstPermID	
			AND		e.PerType				= pa.PerType	
			AND		e.FYEMonth				= pa.FYEMonth
			AND		pa.Periodicity			= 3
			AND		DATEADD(mi, -(e.EffectiveOffset), e.EffectiveDate)	>=	DATEADD(mi, -(pa.EffectiveOffset), pa.EffectiveDate)
			AND		DATEADD(mi, -(e.EffectiveOffset), e.EffectiveDate)	<	isnull(DATEADD(mi, -(pa.ExpireOffset), pa.[ExpireDate]), '2079-09-09')

		LEFT JOIN	[dbo].[TREPerIndex]		AS p0		
			ON		pa.EstPermID			= p0.EstPermID
			AND		pa.PerType				= p0.PerType
			AND		pa.FYEMonth				= p0.FYEMonth
			AND		pa.PerEndDate			= p0.PerEndDate	
			AND		pa.PerLength			= p0.PerLength		
			AND		pa.Periodicity			= p0.Periodicity
			AND		DATEADD(mi, -(e.EffectiveOffset), e.EffectiveDate)	>=	DATEADD(mi, -(p0.EffectiveOffset), p0.EffectiveDate)
			AND		DATEADD(mi, -(e.EffectiveOffset), e.EffectiveDate)	<	isnull(DATEADD(mi, -(p0.ExpireOffset), p0.[ExpireDate]), '2079-09-09')

		LEFT JOIN	[dbo].[TREPerIndex]		AS p1		
			ON		e.EstPermID				= p1.EstPermID
			AND		e.PerType				= p1.PerType
			AND		e.FYEMonth				= p1.FYEMonth
			AND		e.PerEndDate			= p1.PerEndDate
			AND		pa.PerLength			= p1.PerLength	
			AND		pa.Periodicity			= p1.Periodicity
			AND		DATEADD(mi, -(e.EffectiveOffset), e.EffectiveDate)	>=	DATEADD(mi, -(p1.EffectiveOffset), p1.EffectiveDate)
			AND		DATEADD(mi, -(e.EffectiveOffset), e.EffectiveDate)	<	isnull(DATEADD(mi, -(p1.ExpireOffset), p1.[ExpireDate]), '2079-09-09')
	
		LEFT JOIN	[dbo].[TRECode]			AS t
			ON		t.CodeType				= 2
			AND		t.Code					= e.PerType
		
		LEFT JOIN	[dbo].[TRECode]			AS cn		
			ON		cn.CodeType				= 7
			AND		cn.Code					= e.NormCurrPermID

		LEFT JOIN	[dbo].[TRECode]			AS dn		
			ON		dn.CodeType				= 7
			AND		dn.Code					= e.DefCurrPermID

		LEFT JOIN	[dbo].[TRECode]			AS m		
			ON		m.CodeType				= 4
			AND		m.Code					= e.Measure	
			
		LEFT JOIN	[dbo].[TRECode]			AS p		
			ON		p.CodeType				= 5
			AND		p.Code					= e.Measure
		
		LEFT JOIN	[dbo].[TRECode]			AS r		
			ON		r.CodeType				= 12
			AND		r.Code					= e.RegionPermID

GO







-- STARMINE VIEWS


/*----------------------------------------------------------------------------------------------------------------------
	@Author:	Alessio Fiuman
	@Desc:		This view shows the mapping for the Daily records of StarMine.
	
	@IdxCols:	SecCode, Typ, Exchange
				
	@History:
	Date		Modifier			Reason
	------		----------			---------
	2017-06-08	Alessio Fiuman		Initial creation of the view
*/----------------------------------------------------------------------------------------------------------------------


if exists (select * from sys.views where object_id = object_id(N'vw_SM2MappingDaily'))
drop view vw_SM2MappingDaily
go

create view vw_SM2MappingDaily as
	with exchReRank as 
	(
		select *
				,row_number() over(partition by SecCode,typ,exchange order by rank asc) as reRank 
				from vw_securityMappingX 
				where ventype = 23
	)
	select SecCode
		,Typ
		,Rank
		,Exchange
		,VenCode 
	from exchReRank 
	where reRank = 1

go







/*----------------------------------------------------------------------------------------------------------------------
	@Author:	Alessio Fiuman
	@Desc:		This view shows the mapping for the Historical records of StarMine.
	
	@IdxCols:	SecCode, Typ, Exchange
				
	@History:
	Date		Modifier			Reason
	------		----------			---------
	2017-06-08	Alessio Fiuman		Initial creation of the view
*/----------------------------------------------------------------------------------------------------------------------


if exists (select * from sys.views where object_id = object_id(N'vw_SM2MappingHist'))
drop view vw_SM2MappingHist
go

create view vw_SM2MappingHist as
	with exchReRank as 
	(
		select *
				,row_number() over(partition by SecCode,typ,exchange order by rank asc) as reRank 
				from vw_securityMappingX 
				where ventype = 24
	)
	select SecCode
		,Typ
		,Rank
		,Exchange
		,VenCode 
	from exchReRank 
	where reRank = 1

go







/*----------------------------------------------------------------------------------------------------------------------
	@Author:	Alessio Fiuman
	@Desc:		This view show the StarMine's items and their descriptions.
	
	@IdxCols:	Item
				
	@History:
	Date		Modifier			Reason
	------		----------			---------
	2016-11-08	Alessio Fiuman		Initial creation of the view
*/----------------------------------------------------------------------------------------------------------------------


if exists (select * from sys.views where object_id = object_id(N'vw_SM2Items'))
drop view vw_SM2Items
go

create view vw_SM2Items as
	select aa.Item
			,aa.Mnemonic
			,aa.ItemName
			,bb.ItemDesc
			,aa.Model
			,cc.Desc_ as ModelDesc
			,aa.Table_
			,dd.Desc_ as TableName
			,aa.DataType 
			,ee.Desc_ as DataTypeDesc
			,aa.Category
			,ff.Desc_ as CategoryDesc
			,aa.Scalable
			,aa.Adjust
			,case aa.Adjust	when 0 then 'Not Applicable'
							when 1 then 'Split Adjust'
							when 2 then 'Dependent on Measure'
			 end as AdjustDesc
			,aa.DFlag
			,gg.Desc_ as DFlagDesc
	from Sm2Item aa
	join Sm2ItemDesc bb
		on aa.Item = bb.Item
	left join Sm2Code cc
		on cc.Code = aa.Model
		and cc.Type_ = 3
	left join Sm2Code dd
		on dd.Code = aa.Table_
		and dd.Type_ = 13
	left join Sm2Code ee
		on ee.Code = aa.DataType
		and ee.Type_ = 4
	left join Sm2Code ff
		on ff.Code = aa.Category
		and ff.Type_ = 5
	left join Sm2Code gg
		on gg.Code = aa.DFlag
		and gg.Type_ = 17

go







/*----------------------------------------------------------------------------------------------------------------------
	@Author:	Alessio Fiuman
	@Desc:		This view retrieves the data for four StarMine Historical models.
	
	@IdxCols:	SecId, Item, Date_, Model
				
	@History:
	Date		Modifier			Reason
	------		----------			---------
	2016-11-08	Alessio Fiuman		Initial creation of the view
*/----------------------------------------------------------------------------------------------------------------------


if exists (select * from sys.views where object_id = object_id(N'vw_SM2HistMulti'))
drop view vw_SM2HistMulti
go

create view vw_SM2HistMulti as
	select	aa.*
			,bb.Mnemonic
			,bb.ItemName
	from (	select	*
					,'Arm' as Model
			from Sm2HArm
				union
			select	*
					,'EQ' as Model
			from SM2HEQ
				union
			select	*
					,'VMo' as Model
			from SM2HVMo
				union
			select	*
					,'SH' as Model
			from Sm2HSH
		) aa
	join Sm2Item bb
		on aa.Item = bb.Item
		
go







/*----------------------------------------------------------------------------------------------------------------------
	@Author:	Alessio Fiuman
	@Desc:		This view retrieves the data for the StarMine Historical Intrinsic Value model.
	
	@IdxCols:	SecId, Item, Date_, FscPeriod
				
	@History:
	Date		Modifier			Reason
	------		----------			---------
	2016-11-08	Alessio Fiuman		Initial creation of the view
	2017-02-22	Alessio Fiuman		Added the scale
*/----------------------------------------------------------------------------------------------------------------------


if exists (select * from sys.views where object_id = object_id(N'vw_SM2HistIV'))
drop view vw_SM2HistIV
go

create view vw_SM2HistIV as
	select	aa.*
			,ff.Desc_ as IVProjCurrDesc
			,'IV' as Model
			,bb.Mnemonic
			,bb.ItemName
			,case	when bb.scalable = 1 then (	select gg.Desc_
												from Sm2Code gg 
												where gg.Code = aa.IVProjCurr
													and gg.Type_ = 14
											  )
					else NULL
			 end as Scale
	from SM2HIV aa
	join Sm2Item bb
		on aa.Item = bb.Item
	left join Sm2Code ff
		on ff.Code = aa.IVProjCurr
		and ff.Type_ = 2

go







/*----------------------------------------------------------------------------------------------------------------------
	@Author:	Alessio Fiuman
	@Desc:		This view retrieves the data for the daily StarMine Analyst Revision Model.
	
	@IdxCols:	Item, SecId, StartDate, FscPeriod, ChgPeriod, Measure
				
	@History:
	Date		Modifier			Reason
	------		----------			---------
	2016-11-08	Alessio Fiuman		Initial creation of the view
	2017-02-22	Alessio Fiuman		Added the scale
*/----------------------------------------------------------------------------------------------------------------------


if exists (select * from sys.views where object_id = object_id(N'vw_SM2DARM'))
drop view vw_SM2DARM
go

create view vw_SM2DARM as
	select	aa.SecId
			,aa.Item
			,bb.Mnemonic
			,bb.ItemName
			,aa.StartDate
			,aa.FscPeriod
			,cc.Desc_ as FscPeriodDesc
			,aa.ChgPeriod 
			,dd.Desc_ as ChgPeriodDesc
			,aa.Measure
			,ee.Desc_ as MeasureDesc
			,aa.FscPerDate
			,aa.LstRptDate
			,aa.ExpRptDate
			,aa.Value_
			,aa.EstCurr
			,ff.Desc_ as EstCurrDesc
			,aa.EndDate
			,aa.Reg
			,case	when bb.scalable = 1 then (	select gg.Desc_
												from Sm2Code gg 
												where gg.Code = aa.EstCurr
													and gg.Type_ = 14
											  )
					else NULL
			 end as Scale
	from (	select *
					,'AM' as Reg
			from SM2DARMAM
				union
			select *
					,'AP' as Reg
			from SM2DARMAP
				union
			select *
					,'EA' as Reg
			from SM2DARMEA
			) aa
	left join Sm2Item bb
		on aa.Item = bb.Item
	left join Sm2Code cc
		on cc.Code = aa.FscPeriod
		and cc.Type_ = 6
	left join Sm2Code dd
		on dd.Code = aa.ChgPeriod
		and dd.Type_ = 7
	left join Sm2Code ee
		on ee.Code = aa.Measure
		and ee.Type_ = 12
	left join Sm2Code ff
		on ff.Code = aa.EstCurr
		and ff.Type_ = 2

go

	





/*----------------------------------------------------------------------------------------------------------------------
	@Author:	Alessio Fiuman
	@Desc:		This view retrieves the summary data for the daily StarMine Analyst Revision Model.
	
	@IdxCols:	Item, SecId, StartDate
				
	@History:
	Date		Modifier			Reason
	------		----------			---------
	2016-11-08	Alessio Fiuman		Initial creation of the view
	2017-02-22	Alessio Fiuman		Added the scale
*/----------------------------------------------------------------------------------------------------------------------


if exists (select * from sys.views where object_id = object_id(N'vw_SM2DARMA'))
drop view vw_SM2DARMA
go

create view vw_SM2DARMA as
	select aa.SecId
			,aa.Item
			,bb.Mnemonic
			,bb.ItemName
			,aa.StartDate
			,aa.Value_
			,aa.EstCurr
			,ff.Desc_ as EstCurrDesc
			,aa.EndDate
			,aa.Reg
			,case	when bb.scalable = 1 then (	select gg.Desc_
												from Sm2Code gg 
												where gg.Code = aa.EstCurr
													and gg.Type_ = 14
											  )
					else NULL
			 end as Scale
	from (	select *
					,'AM' as Reg
			from SM2DARMAAM
				union
			select *
					,'AP' as Reg
			from SM2DARMAAP
				union
			select *
					,'EA' as Reg
			from SM2DARMAEA
			) aa
	join SM2Item bb
		on aa.Item = bb.Item
	left join Sm2Code ff
		on ff.Code = aa.EstCurr
		and ff.Type_ = 2

go







/*----------------------------------------------------------------------------------------------------------------------
	@Author:	Alessio Fiuman
	@Desc:		This view retrieves the data for the daily StarMine Credit Risk Model.
	
	@IdxCols:	Item, SecId, StartDate
				
	@History:
	Date		Modifier			Reason
	------		----------			---------
	2016-11-08	Alessio Fiuman		Initial creation of the view
*/----------------------------------------------------------------------------------------------------------------------


if exists (select * from sys.views where object_id = object_id(N'vw_SM2DCRM'))
drop view vw_SM2DCRM
go

create view vw_SM2DCRM as
	select aa.SecId
			,aa.Item
			,bb.Mnemonic
			,bb.ItemName
			,aa.StartDate
			,aa.Value_
			,aa.EndDate
			,aa.Reg
	from (	select *
					,'AM' as Reg
			from SM2DCRMAM
				union
			select *
					,'AP' as Reg
			from SM2DCRMAP
				union
			select *
					,'EA' as Reg
			from SM2DCRMEA
		 ) aa
	join SM2Item bb
		on aa.Item = bb.Item

go







/*----------------------------------------------------------------------------------------------------------------------
	@Author:	Alessio Fiuman
	@Desc:		This view retrieves the data for the daily StarMine Earnings Quality Model.
	
	@IdxCols:	Item, SecId, StartDate, FscPeriod, ChgPeriod
				
	@History:
	Date		Modifier			Reason
	------		----------			---------
	2016-11-08	Alessio Fiuman		Initial creation of the view
*/----------------------------------------------------------------------------------------------------------------------


if exists (select * from sys.views where object_id = object_id(N'vw_SM2DEQ'))
drop view vw_SM2DEQ
go

create view vw_SM2DEQ as
	select	aa.SecId
			,aa.Item
			,bb.Mnemonic
			,bb.ItemName
			,aa.StartDate
			,aa.FscPeriod
			,cc.Desc_ as FscPeriodDesc
			,aa.ChgPeriod 
			,dd.Desc_ as ChgPeriodDesc
			,aa.Value_
			,aa.LstQtrDate
			,aa.LstAnnDate
			,aa.FncCurr
			,aa.EndDate
			,aa.Reg
	from (	select *
					,'AM' as Reg
			from SM2DEQAM
				union
			select *
					,'AP' as Reg
			from SM2DEQAP
				union
			select *
					,'EA' as Reg
			from SM2DEQEA
		 ) aa
	left join Sm2Item bb
		on aa.Item = bb.Item
	left join Sm2Code cc
		on cc.Code = aa.FscPeriod
		and cc.Type_ = 6
	left join Sm2Code dd
		on dd.Code = aa.ChgPeriod
		and dd.Type_ = 7

go







/*----------------------------------------------------------------------------------------------------------------------
	@Author:	Alessio Fiuman
	@Desc:		This view retrieves the data for the daily StarMine Instrinsic Value Model.
	
	@IdxCols:	Item, SecId, StartDate, FscPeriod
				
	@History:
	Date		Modifier			Reason
	------		----------			---------
	2016-11-08	Alessio Fiuman		Initial creation of the view
	2017-02-22	Alessio Fiuman		Added the scale
*/----------------------------------------------------------------------------------------------------------------------


if exists (select * from sys.views where object_id = object_id(N'vw_SM2DIV'))
drop view vw_SM2DIV
go

create view vw_SM2DIV as
	select	aa.SecId
			,aa.Item
			,bb.Mnemonic
			,bb.ItemName
			,aa.StartDate
			,aa.FscPeriod
			,cc.Desc_ as FscPeriodDesc
			,aa.FndDate
			,aa.LstFYDate
			,aa.Value_
			,aa.IVProjCurr
			,ff.Desc_ as IVProjCurrDesc
			,aa.EndDate
			,aa.Reg
			,case	when bb.scalable = 1 then (	select gg.Desc_
												from Sm2Code gg 
												where gg.Code = aa.IVProjCurr
													and gg.Type_ = 14
											  )
					else NULL
			 end as Scale
	from (	select *
					,'AM' as Reg
			from SM2DIVAM
				union
			select *
					,'AP' as Reg
			from SM2DIVAP
				union
			select *
					,'EA' as Reg
			from SM2DIVEA
		 ) aa
	left join Sm2Item bb
		on aa.Item = bb.Item
	left join Sm2Code cc
		on cc.Code = aa.FscPeriod
		and cc.Type_ = 6
	left join Sm2Code ff
		on ff.Code = aa.IVProjCurr
		and ff.Type_ = 2

go







/*----------------------------------------------------------------------------------------------------------------------
	@Author:	Alessio Fiuman
	@Desc:		This view retrieves the data for the daily StarMine Val-Mo and Price-Mo Models.
	
	@IdxCols:	Item, SecId, StartDate
				
	@History:
	Date		Modifier			Reason
	------		----------			---------
	2016-11-08	Alessio Fiuman		Initial creation of the view
*/----------------------------------------------------------------------------------------------------------------------


if exists (select * from sys.views where object_id = object_id(N'vw_SM2DVMo'))
drop view vw_SM2DVMo
go

create view vw_SM2DVMo as
	select aa.SecId
			,aa.Item
			,bb.Mnemonic
			,bb.ItemName
			,aa.StartDate
			,aa.EndDate
			,aa.Value_
			,aa.LicFlag
			,aa.Reg
	from (	select *
					,'AM' as Reg
			from SM2DVMoAM
				union
			select *
					,'AP' as Reg
			from SM2DVMoAP
				union
			select *
					,'EA' as Reg
			from SM2DVMoEA
		 ) aa
	join SM2Item bb
		on aa.Item = bb.Item

go







/*----------------------------------------------------------------------------------------------------------------------
	@Author:	Alessio Fiuman
	@Desc:		This view retrieves the data for the daily StarMine Smart Holdings Model.
	
	@IdxCols:	Item, SecId, StartDate
				
	@History:
	Date		Modifier			Reason
	------		----------			---------
	2016-11-08	Alessio Fiuman		Initial creation of the view
*/----------------------------------------------------------------------------------------------------------------------


if exists (select * from sys.views where object_id = object_id(N'vw_SM2DSH'))
drop view vw_SM2DSH
go

create view vw_SM2DSH as
	select aa.SecId
			,aa.Item
			,bb.Mnemonic
			,bb.ItemName
			,aa.StartDate
			,aa.Value_
			,aa.EndDate
			,aa.Reg
	from (	select *
					,'AM' as Reg
			from Sm2DSHAm
				union
			select *
					,'AP' as Reg
			from Sm2DSHAp
				union
			select *
					,'EA' as Reg
			from Sm2DSHEa
		 ) aa
	join SM2Item bb
		on aa.Item = bb.Item

go







/*----------------------------------------------------------------------------------------------------------------------
	@Author:	Alessio Fiuman
	@Desc:		This view shows the historical changes in the security identifiers stored in StarMime.
	
	@IdxCols:	SecId, IdentType, Exch, StartDate
				
	@History:
	Date		Modifier			Reason
	------		----------			---------
	2016-11-15	Alessio Fiuman		Initial creation of the view
*/----------------------------------------------------------------------------------------------------------------------


if exists (select * from sys.views where object_id = object_id(N'vw_SM2HIdentChg'))
drop view vw_SM2HIdentChg
go

create view vw_SM2HIdentChg as
	select aa.*
			,bb.Desc_ as IdentDesc
			,cc.CmpName
			,cc.SecCtry
			,cc.CmpCtry
			,case cc.PermRegion	when 1 then 'AM'
								when 2 then 'AP'
								when 3 then 'EA'
			 end as PermRegionDesc
	from SM2HIdentChg aa
	join Sm2Code bb
		on aa.IdentType = bb.Code
		and bb.Type_ = 15
	join SM2HInfo cc
		on cc.SecId = aa.SecId


go







-- RDC and perm Mapping views

/*----------------------------------------------------------------------------------------------------------------------
	@Author:	Alessio Fiuman
	@Desc:		This view provide the RDC mapping for quotes.
	
	@IdxCols:	typ, SecCode, VenType, Rank
				
	@History:
	Date		Modifier			Reason
	------		----------			---------
	2018-01-18	Alessio Fiuman		Initial creation of the view
*/----------------------------------------------------------------------------------------------------------------------


if exists (select * from sys.views where object_id = object_id(N'vw_RDCQuoteMappingX'))
drop view vw_RDCQuoteMappingX
go

create view vw_RDCQuoteMappingX as
	select 1 as typ
			,aa.*
	from RDCSecMapX aa
	where aa.VenType = 55
		and aa.Rank = (	select MIN(rank)
						from RDCSecMapX
						where SecCode = aa.SecCode
							and VenType = aa.VenType
							and Exchange = aa.Exchange
					  )
			union all
	select 6 as typ
			,aa.*
	from RDCGSecMapX aa
	where VenType = 55
		and aa.Rank = (	select MIN(rank)
						from RDCGSecMapX
						where SecCode = aa.SecCode
							and VenType = aa.VenType
							and Exchange = aa.Exchange
					  )

GO







/*----------------------------------------------------------------------------------------------------------------------
	@Author:	Alessio Fiuman
	@Desc:		This view provide the RDC mapping for securities (instruments).
	
	@IdxCols:	typ, SecCode, VenType, Rank
				
	@History:
	Date		Modifier			Reason
	------		----------			---------
	2018-01-18	Alessio Fiuman		Initial creation of the view
*/----------------------------------------------------------------------------------------------------------------------


if exists (select * from sys.views where object_id = object_id(N'vw_RDCInstrMappingX'))
drop view vw_RDCInstrMappingX
go

create view vw_RDCInstrMappingX as
	select 1 as typ
			,aa.*
	from RDCSecMapX aa
	where aa.VenType = 49
		and aa.Rank = (	select MIN(rank)
						from RDCSecMapX
						where SecCode = aa.SecCode
							and VenType = aa.VenType
							and Exchange = aa.Exchange
					  )
			union all
	select 6 as typ
			,aa.*
	from RDCGSecMapX aa
	where aa.VenType = 49
		and aa.Rank = (	select MIN(rank)
						from RDCGSecMapX
						where SecCode = aa.SecCode
							and VenType = aa.VenType
							and Exchange = aa.Exchange
					  )

GO







/*----------------------------------------------------------------------------------------------------------------------
	@Author:	Alessio Fiuman
	@Desc:		This view provide the RDC mapping for companies (organizations).
	
	@IdxCols:	typ, SecCode, VenType, Rank
				
	@History:
	Date		Modifier			Reason
	------		----------			---------
	2018-01-18	Alessio Fiuman		Initial creation of the view
*/----------------------------------------------------------------------------------------------------------------------


if exists (select * from sys.views where object_id = object_id(N'vw_RDCOrgMappingX'))
drop view vw_RDCOrgMappingX
go

create view vw_RDCOrgMappingX as
	select 1 as typ
			,aa.*
	from RDCSecMapX aa
	where aa.VenType = 57
		and aa.Rank = (	select MIN(rank)
						from RDCSecMapX
						where SecCode = aa.SecCode
							and VenType = aa.VenType
							and Exchange = aa.Exchange
					  )
			union all
	select 6 as typ
			,aa.*
	from RDCGSecMapX aa
	where aa.VenType = 57
		and aa.Rank = (	select MIN(rank)
						from RDCGSecMapX
						where SecCode = aa.SecCode
							and VenType = aa.VenType
							and Exchange = aa.Exchange
					  )

GO







/*----------------------------------------------------------------------------------------------------------------------
	@Author:	Alessio Fiuman
	@Desc:		This view provide the Symbology mapping for quotes.
	
	@IdxCols:	RegCode, SecCode, EntType, Rank
				
	@History:
	Date		Modifier			Reason
	------		----------			---------
	2018-01-18	Alessio Fiuman		Initial creation of the view
*/----------------------------------------------------------------------------------------------------------------------


if exists (select * from sys.views where object_id = object_id(N'vw_PermQuoteMappingX'))
drop view vw_PermQuoteMappingX
go

create view vw_PermQuoteMappingX as
select case aa.RegCode	when 1 then 1
						when 0 then 6
		end as typ
		,aa.*
from PermSecMapX aa
where aa.EntType = 55
	and aa.Rank = (	select MIN(rank)
					from PermSecMapX
					where SecCode = aa.SecCode
						and EntType = aa.EntType
						and RegCode = aa.RegCode
				  )

GO







/*----------------------------------------------------------------------------------------------------------------------
	@Author:	Alessio Fiuman
	@Desc:		This view provide the Symbology mapping for securities (instruments).
	
	@IdxCols:	RegCode, SecCode, EntType, Rank
				
	@History:
	Date		Modifier			Reason
	------		----------			---------
	2018-01-18	Alessio Fiuman		Initial creation of the view
*/----------------------------------------------------------------------------------------------------------------------


if exists (select * from sys.views where object_id = object_id(N'vw_PermInstrMappingX'))
drop view vw_PermInstrMappingX
go

create view vw_PermInstrMappingX as
select case RegCode	when 1 then 1
					when 0 then 6
			end as typ
		,aa.*
from PermSecMapX aa
where aa.EntType = 49
	and aa.Rank = (	select MIN(rank)
						from PermSecMapX
						where SecCode = aa.SecCode
							and EntType = aa.EntType
							and RegCode = aa.RegCode
					  )

GO






-- Ownership V2 views

/*----------------------------------------------------------------------------------------------------------------------
	@Author:	Alessio Fiuman
	@Desc:		This view provides the mapping for OwnershipIDs using RDC.
	
	@IdxCols:	OwnershipId
				
	@History:
	Date		Modifier			Reason
	------		----------			---------
	2018-01-18	Alessio Fiuman		Initial creation of the view
*/----------------------------------------------------------------------------------------------------------------------


if exists (select * from sys.views where object_id = object_id(N'vw_Own2RDCMapping'))
drop view vw_Own2RDCMapping
go

create view vw_Own2RDCMapping as
select	
		aa.InstrID
		,aa.InstrStatusCode
		,aa.ComName
		,aa.InstrCatCode
		,aa.InstrType
		,aa.IssueISOCurrCode
		,aa.IsCDSConv
		,aa.MifidStatusCode
		,aa.MostReleMrkt
		,aa.RCSAssetCla
		,aa.ShortName
		,aa.OrgID
		,aa.PrimTrdQuotePI
		,aa.TMTPermId
		,aa.GemPermId
		,bb.OwnershipId
		,bb.InActInsiderDate
		,bb.AdminStatus
		,bb.EffectFromDate
		,bb.EffectToDate
		,bb.EntModDate
		,bb.EntCreateDate
		,cc.LgcyInvestorId
		,cc.InvestorId
		,cc.FullName
		,cc.InvTypeCode
		,ee.Desc_ as InvTypeDesc
		,cc.AddrLine1
		,cc.AddrLine2
		,cc.AddrLine3
		,cc.City
		,cc.StateProvId
		,cc.PostalCode
		,cc.CntryId
		,cc.Phone
		,cc.Fax
		,cc.MetroAreaId
		,cc.USRegionId
		,cc.InvStyleCode
		,ff.Desc_ as InvStyleDesc
		,cc.InvOrientation
		,cc.Website
		,cc.LtstRepDate
		,cc.PriorRepDate
		,cc.IsActiveInv
		,cc.IsNLE
		,cc.IsNLEDate	
from RDCInstrInfo aa
join Own2OwnerMap bb
	on bb.InstrId = aa.GemPermId
left join Own2InvResume cc
	on cc.LgcyInvestorId = bb.LgcyInvestorId
left join Own2Code ee
	on ee.Code = cc.InvTypeCode
	and ee.Type_ = 1
left join Own2Code ff
	on ff.Code = cc.InvStyleCode
	and ff.Type_ = 2

GO







/*----------------------------------------------------------------------------------------------------------------------
	@Author:	Alessio Fiuman
	@Desc:		This view provides the mapping for OwnershipIDs using Symbology content set.
	
	@IdxCols:	OwnershipId
				
	@History:
	Date		Modifier			Reason
	------		----------			---------
	2018-01-18	Alessio Fiuman		Initial creation of the view
*/----------------------------------------------------------------------------------------------------------------------


if exists (select * from sys.views where object_id = object_id(N'vw_Own2PermMapping'))
drop view vw_Own2PermMapping
go

create view vw_Own2PermMapping as
select	
		aa.InstrPermID
		,aa.IsPrimary
		,aa.Status
		,aa.TypeCode
		,aa.ComName
		,aa.CurrPermID
		,aa.OrgPermID
		,aa.PriTrdQuotePermID
		,aa.ValQuotePermID
		,bb.OwnershipId
		,bb.InActInsiderDate
		,bb.AdminStatus
		,bb.EffectFromDate
		,bb.EffectToDate
		,bb.EntModDate
		,bb.EntCreateDate
		,cc.LgcyInvestorId
		,cc.InvestorId
		,cc.FullName
		,cc.InvTypeCode
		,ee.Desc_ as InvTypeDesc
		,cc.AddrLine1
		,cc.AddrLine2
		,cc.AddrLine3
		,cc.City
		,cc.StateProvId
		,cc.PostalCode
		,cc.CntryId
		,cc.Phone
		,cc.Fax
		,cc.MetroAreaId
		,cc.USRegionId
		,cc.InvStyleCode
		,ff.Desc_ as InvStyleDesc
		,cc.InvOrientation
		,cc.Website
		,cc.LtstRepDate
		,cc.PriorRepDate
		,cc.IsActiveInv
		,cc.IsNLE
		,cc.IsNLEDate
from PermInstrRef aa
join Own2OwnerMap bb
	on bb.InstrId = aa.InstrPermID
left join Own2InvResume cc
	on cc.LgcyInvestorId = bb.LgcyInvestorId
left join Own2Code ee
	on ee.Code = cc.InvTypeCode
	and ee.Type_ = 1
left join Own2Code ff
	on ff.Code = cc.InvStyleCode
	and ff.Type_ = 2

GO







/*----------------------------------------------------------------------------------------------------------------------
	@Author:	Alessio Fiuman
	@Desc:		This view provides information for the records present in Own2CHoldDet table.
	
	@IdxCols:	OwnershipId, ShClaTypeCode, EffectFromDate, CalcBasisCode, StatEffectFromDate
				
	@History:
	Date		Modifier			Reason
	------		----------			---------
	2018-01-18	Alessio Fiuman		Initial creation of the view
*/----------------------------------------------------------------------------------------------------------------------


if exists (select * from sys.views where object_id = object_id(N'vw_Own2CHoldDetStat'))
drop view vw_Own2CHoldDetStat
go

create view vw_Own2CHoldDetStat as
select	
		aa.OwnershipId
		,aa.EffectFromDate
		,aa.EffectToDate
		,aa.FilingTypeCode
		,ee.Desc_ as FilingTypeDesc
		,aa.HoldDate
		,aa.RgtdHldrId
		,aa.LgcyRgtdHldrId
		,aa.DocCtrlNum
		,aa.HoldTypeCode
		,aa.ShsHld
		,aa.PctShoutHld
		,aa.ShsHldVal
		,aa.ShsHldChg
		,aa.ShsHldValChg
		,aa.ShdDspHldgs
		,aa.SoleDspHldgs
		,aa.ShsHldVASole
		,aa.ShsHldVAShd
		,aa.ShsHldVAOth
		,cc.ShClaTypeCode
		,ff.Desc_ as ShClaTypeDesc
		,dd.CalcBasisCode
		,dd.PctPortfolio
		,dd.EffectFromDate as StatEffectFromDate
		,dd.EffectToDate as StatEffectToDate
from Own2CHoldDet aa
left join Own2CHoldShCla cc
	on cc.OwnershipId = aa.OwnershipId
	and cc.EffectFromDate = aa.EffectFromDate
left join Own2InvInstrStats dd
	on dd.OwnershipId = aa.OwnershipId
	and dd.EffectFromDate <= isnull(aa.EffectToDate, '2075-05-05')
	and isnull(dd.EffectToDate, '2075-05-05') >= aa.EffectFromDate
left join Own2Code ee
	on ee.Code = aa.FilingTypeCode
	and ee.Type_ = 3
left join Own2Code ff
    on ff.Code = cc.ShClaTypeCode
    and ff.Type_ = 4

GO







/*----------------------------------------------------------------------------------------------------------------------
	@Author:	Alessio Fiuman
	@Desc:		This view shows the information present in tables Own2CHoldDet and Own2CHoldShCla.
	
	@IdxCols:	OwnershipId, ShClaTypeCode, EffectFromDate
				
	@History:
	Date		Modifier			Reason
	------		----------			---------
	2018-01-18	Alessio Fiuman		Initial creation of the view
*/----------------------------------------------------------------------------------------------------------------------


if exists (select * from sys.views where object_id = object_id(N'vw_Own2CHoldDet'))
drop view vw_Own2CHoldDet
go

create view vw_Own2CHoldDet as
select	
		aa.OwnershipId
		,aa.EffectFromDate
		,aa.EffectToDate
		,aa.FilingTypeCode
		,ee.Desc_ as FilingTypeDesc
		,aa.HoldDate
		,aa.RgtdHldrId
		,aa.LgcyRgtdHldrId
		,aa.DocCtrlNum
		,aa.HoldTypeCode
		,aa.ShsHld
		,aa.PctShoutHld
		,aa.ShsHldVal
		,aa.ShsHldChg
		,aa.ShsHldValChg
		,aa.ShdDspHldgs
		,aa.SoleDspHldgs
		,aa.ShsHldVASole
		,aa.ShsHldVAShd
		,aa.ShsHldVAOth
		,cc.ShClaTypeCode
		,ff.Desc_ as ShClaTypeDesc
from Own2CHoldDet aa
left join Own2CHoldShCla cc
	on cc.OwnershipId = aa.OwnershipId
	and cc.EffectFromDate = aa.EffectFromDate
left join Own2Code ee
	on ee.Code = aa.FilingTypeCode
	and ee.Type_ = 3
left join Own2Code ff
    on ff.Code = cc.ShClaTypeCode
    and ff.Type_ = 4

GO







/*----------------------------------------------------------------------------------------------------------------------
	@Author:	Alessio Fiuman
	@Desc:		This view provides adjusted and unadjusted values for Own2CHoldDet records.
	
	@IdxCols:	OwnershipId, EffectFromDate
				
	@History:
	Date		Modifier			Reason
	------		----------			---------
	2018-01-18	Alessio Fiuman		Initial creation of the view
*/----------------------------------------------------------------------------------------------------------------------


if exists (select * from sys.views where object_id = object_id(N'vw_Own2CAdjUnadjHoldDet'))
drop view vw_Own2CAdjUnadjHoldDet
go

create view vw_Own2CAdjUnadjHoldDet as
select 
              aa.OwnershipId
              ,aa.EffectFromDate
              ,aa.EffectToDate
              ,aa.FilingTypeCode
              ,ee.Desc_ as FilingTypeDesc
              ,aa.HoldDate
              ,aa.RgtdHldrId
              ,aa.LgcyRgtdHldrId
              ,aa.DocCtrlNum
              ,aa.HoldTypeCode
              ,aa.ShsHld as AdjShsHld
              ,aa.ShsHld / gg.CumAdjFact as UnadjShsHld
              ,aa.PctShoutHld
              ,aa.ShsHldVal
              ,aa.ShsHldChg as AdjShsHldChg
              ,aa.ShsHldChg / gg.CumAdjFact as UnadjShsHldChg
              ,aa.ShsHldValChg
              ,aa.ShdDspHldgs
              ,aa.SoleDspHldgs
              ,aa.ShsHldVASole
              ,aa.ShsHldVAShd
              ,aa.ShsHldVAOth
              ,bb.InvestorId
              ,bb.LgcyInvestorId
              ,ff.InstrId
              ,ff.Date_
              ,ff.AdjTypeCode
              ,ff.Ratio
              ,ff.CumRatio
              ,gg.CumAdjFact as CumRatio2
from Own2CHoldDet aa
left join Own2Code ee
    on ee.Code = aa.FilingTypeCode
    and ee.Type_ = 3
join Own2OwnerMap bb
    on bb.OwnershipId = aa.OwnershipId
left join Own2InstrAdjRatio ff
    on ff.InstrId = bb.InstrId
	and ff.Date_ = (select MAX(Date_)
					from Own2InstrAdjRatio
					where InstrId = ff.InstrId
						and Date_ <= aa.HoldDate
                   )
outer apply (
    select isnull(EXP(SUM(LOG(nullif(ratio, 0)))), 1) as CumAdjFact
    from Own2InstrAdjRatio
    where InstrId = ff.InstrId
		and Date_ > ff.Date_
            ) gg

go







/*----------------------------------------------------------------------------------------------------------------------
	@Author:	Alessio Fiuman
	@Desc:		This view shows the information available for as reported ownership records.
	
	@IdxCols:	OwnershipId, PositionId, FilingTypeCode, HoldDate, ShClaTypeCode, FilingId
				
	@History:
	Date		Modifier			Reason
	------		----------			---------
	2018-01-18	Alessio Fiuman		Initial creation of the view
*/----------------------------------------------------------------------------------------------------------------------


if exists (select * from sys.views where object_id = object_id(N'vw_Own2AsRepHold'))
drop view vw_Own2AsRepHold
go

create view vw_Own2AsRepHold as
select	
		aa.OwnershipId
		,aa.PositionId
		,aa.FilingTypeCode
		,ee.Desc_ as FilingTypeDesc
		,aa.HoldDate
		,aa.FundMgrId
		,aa.LgcyFundMgrId
		,aa.NomActCode
		,aa.SharesHld
		,aa.PctShoutHld
		,aa.ShsHldVal
		,aa.ShsHldChg
		,aa.ShsHldValChg
		,aa.ShdDspHldgs
		,aa.SoleDspHldgs
		,aa.ShsHldVAOth
		,aa.ShsHldVAShd
		,aa.ShsHldVASole
		,bb.ShClaTypeCode
		,ff.Desc_ as ShClaTypeDesc
		,bb.ShdVotHldgs
		,bb.SoleDspHldgs as SoleDspHldgsCla
		,bb.SoleVotHldgs
		,bb.TotalHldgs
		,dd.HoldTypeCode
		,dd.HoldStatusCode
		,gg.Desc_ as HoldStatusDesc
		,dd.BenfHldrId
		,dd.LgcyBenfHldrId
		,dd.NomId
		,dd.LgcyNomId
		,dd.DocCtrlNum
		,dd.IsLegalProcDis
		,dd.Is13fSelloutExcp
		,dd.IsNLF
		,dd.IsNLFDate
		,dd.IsPooledAct
		,dd.IsGrpFiler
		,dd.IsMultiMngd
		,dd.CreateDate
		,dd.UpdateDate
from Own2AsRepHoldPos aa
left join Own2AsRepHldgShCla bb
	on bb.OwnershipId = aa.OwnershipId
	and bb.PositionId = aa.PositionId
	and bb.FilingTypeCode = aa.FilingTypeCode
	and bb.HoldDate = aa.HoldDate
left join Own2UCHoldData dd
	on dd.OwnershipId = aa.OwnershipId
	and dd.PositionId = aa.PositionId
	and dd.HoldDate = aa.HoldDate
	and dd.FilingTypeCode = aa.FilingTypeCode
left join Own2Code ee
	on ee.Code = aa.FilingTypeCode
	and ee.Type_ = 3
left join Own2Code ff
	on ff.Code = bb.ShClaTypeCode
	and ff.Type_ = 4
left join Own2Code gg
	on gg.Code = dd.HoldStatusCode
	and gg.Type_ = 5

GO







/*----------------------------------------------------------------------------------------------------------------------
	@Author:	Alessio Fiuman
	@Desc:		This view provides adjusted and unadjusted values for the as reported ownership records.
				There are two types of adjustement: one has as base the first ownership record the second one the last record.
	
	@IdxCols:	OwnershipId, PositionId, FilingTypeCode, HoldDate
				
	@History:
	Date		Modifier			Reason
	------		----------			---------
	2018-01-23	Alessio Fiuman		Initial creation of the view
*/----------------------------------------------------------------------------------------------------------------------


if exists (select * from sys.views where object_id = object_id(N'vw_Own2AsRepAdjUnadjHold'))
drop view vw_Own2AsRepAdjUnadjHold
go

create view vw_Own2AsRepAdjUnadjHold as
select	
		aa.OwnershipId
		,aa.PositionId
		,aa.FilingTypeCode
		,ee.Desc_ as FilingTypeDesc
		,aa.HoldDate
		,aa.FundMgrId
		,aa.LgcyFundMgrId
		,aa.NomActCode
		,aa.SharesHld as UnadjSharesHld
		,aa.SharesHld / ii.CumRatio as AdjSharesHld
		,aa.SharesHld * kk.CumAdjFact as Adj2SharesHld
		,aa.PctShoutHld
		,aa.ShsHldVal
		,aa.ShsHldChg as UnadjShsHldChg
		,aa.ShsHldChg / ii.CumRatio as AdjShsHldChg
		,aa.ShsHldChg * kk.CumAdjFact as Adj2ShsHldChg
		,aa.ShsHldValChg
		,aa.ShdDspHldgs
		,aa.SoleDspHldgs
		,aa.ShsHldVAOth
		,aa.ShsHldVAShd
		,aa.ShsHldVASole
		,hh.InstrId
		,hh.LgcyInvestorId
		,ii.CumRatio
		,ii.Ratio
		,ii.Date_
		,ii.AdjTypeCode
		,kk.CumAdjFact as CumRatio2
from Own2AsRepHoldPos aa
join Own2OwnerMap hh
	on hh.OwnershipId = aa.OwnershipId
left join Own2InstrAdjRatio ii
	on ii.InstrId = hh.InstrId
	and ii.Date_ = (	select MAX(Date_)
						from Own2InstrAdjRatio
						where InstrId = ii.InstrId
							and Date_ <= aa.HoldDate
					)
left join Own2Code ee
	on ee.Code = aa.FilingTypeCode
	and ee.Type_ = 3
left join Own2InstrAdjRatio jj
    on jj.InstrId = hh.InstrId
	and jj.Date_ = (select MAX(Date_)
					from Own2InstrAdjRatio
					where InstrId = jj.InstrId
						and Date_ <= aa.HoldDate
                   )
outer apply (
    select isnull(EXP(SUM(LOG(nullif(ratio, 0)))), 1) as CumAdjFact
    from Own2InstrAdjRatio
    where InstrId = jj.InstrId
		and Date_ > jj.Date_
            ) kk

GO







/*----------------------------------------------------------------------------------------------------------------------
	@Author:	Alessio Fiuman
	@Desc:		This view shows the information about the 13F protfolios linked with an OwnershipID, using RDC.
	
	@IdxCols:	OwnershipId, Port13FEffectFromDate
				
	@History:
	Date		Modifier			Reason
	------		----------			---------
	2018-01-18	Alessio Fiuman		Initial creation of the view
*/----------------------------------------------------------------------------------------------------------------------


if exists (select * from sys.views where object_id = object_id(N'vw_Own2RDC13F'))
drop view vw_Own2RDC13F
go

create view vw_Own2RDC13F as
select	
		aa.InstrID
		,aa.InstrStatusCode
		,aa.ComName
		,aa.InstrCatCode
		,aa.InstrType
		,aa.IssueISOCurrCode
		,aa.IsCDSConv
		,aa.MifidStatusCode
		,aa.MostReleMrkt
		,aa.RCSAssetCla
		,aa.ShortName
		,aa.OrgID
		,aa.PrimTrdQuotePI
		,aa.TMTPermId
		,aa.GemPermId
		,aa.OwnershipId
		,aa.InActInsiderDate
		,aa.AdminStatus
		,aa.EffectFromDate
		,aa.EffectToDate
		,aa.EntModDate
		,aa.EntCreateDate
		,aa.LgcyInvestorId
		,aa.InvestorId
		,aa.FullName
		,aa.InvTypeCode
		,aa.InvTypeDesc
		,aa.AddrLine1
		,aa.AddrLine2
		,aa.AddrLine3
		,aa.City
		,aa.StateProvId
		,aa.PostalCode
		,aa.CntryId
		,aa.Phone
		,aa.Fax
		,aa.MetroAreaId
		,aa.USRegionId
		,aa.InvStyleCode
		,aa.InvStyleDesc
		,aa.InvOrientation
		,aa.Website
		,aa.LtstRepDate
		,aa.PriorRepDate
		,aa.IsActiveInv
		,aa.IsNLE
		,aa.IsNLEDate
		,bb.EffectFromDate as Port13FEffectFromDate
		,bb.ReportDate
from vw_Own2RDCMapping aa
join Own2Cmp13FPortFolio bb
	on bb.OwnershipId = aa.OwnershipId

GO







/*----------------------------------------------------------------------------------------------------------------------
	@Author:	Alessio Fiuman
	@Desc:		This view shows the information about the 13F protfolios linked with an OwnershipID, using Symbology.
	
	@IdxCols:	OwnershipId, Port13FEffectFromDate
				
	@History:
	Date		Modifier			Reason
	------		----------			---------
	2018-01-18	Alessio Fiuman		Initial creation of the view
*/----------------------------------------------------------------------------------------------------------------------


if exists (select * from sys.views where object_id = object_id(N'vw_Own2Perm13F'))
drop view vw_Own2Perm13F
go

create view vw_Own2Perm13F as
select	
		aa.InstrPermID
		,aa.IsPrimary
		,aa.Status
		,aa.TypeCode
		,aa.ComName
		,aa.CurrPermID
		,aa.OrgPermID
		,aa.PriTrdQuotePermID
		,aa.ValQuotePermID
		,aa.OwnershipId
		,aa.InActInsiderDate
		,aa.AdminStatus
		,aa.EffectFromDate
		,aa.EffectToDate
		,aa.EntModDate
		,aa.EntCreateDate
		,aa.LgcyInvestorId
		,aa.InvestorId
		,aa.FullName
		,aa.InvTypeCode
		,aa.InvTypeDesc
		,aa.AddrLine1
		,aa.AddrLine2
		,aa.AddrLine3
		,aa.City
		,aa.StateProvId
		,aa.PostalCode
		,aa.CntryId
		,aa.Phone
		,aa.Fax
		,aa.MetroAreaId
		,aa.USRegionId
		,aa.InvStyleCode
		,aa.InvStyleDesc
		,aa.InvOrientation
		,aa.Website
		,aa.LtstRepDate
		,aa.PriorRepDate
		,aa.IsActiveInv
		,aa.IsNLE
		,aa.IsNLEDate
		,bb.EffectFromDate as Port13FEffectFromDate
		,bb.ReportDate
from vw_Own2PermMapping aa
join Own2Cmp13FPortFolio bb
	on bb.OwnershipId = aa.OwnershipId

GO







/*----------------------------------------------------------------------------------------------------------------------
	@Author:	Alessio Fiuman
	@Desc:		This view provides the information available for funds.
	
	@IdxCols:	LgcyInvestorId, LgcyFundId, EffectFromDate
				
	@History:
	Date		Modifier			Reason
	------		----------			---------
	2018-01-18	Alessio Fiuman		Initial creation of the view
*/----------------------------------------------------------------------------------------------------------------------


if exists (select * from sys.views where object_id = object_id(N'vw_Own2Funds'))
drop view vw_Own2Funds
go

create view vw_Own2Funds as
select	
		aa.LgcyInvestorId
		,aa.LgcyFundId
		,aa.EffectFromDate
		,aa.InvestorID
		,aa.FundId
		,aa.EffectToDate
		,aa.IsPrimaryMgr
		,bb.fullName as InvestorName
		,cc.FullName
		,cc.InvTypeCode
		,dd.Desc_ as InvTypeDesc
		,cc.AddrLine1
		,cc.AddrLine2
		,cc.AddrLine3
		,cc.City
		,cc.StateProvId
		,cc.PostalCode
		,cc.CntryId
		,cc.Phone
		,cc.Fax
		,cc.MetroAreaId
		,cc.USRegionId
		,cc.InvStyleCode
		,ee.Desc_ as InvStyleDesc
		,cc.InvOrientation
		,cc.Website
		,cc.LtstRepDate
		,cc.PriorRepDate
		,cc.IsActiveInv
		,cc.IsNLE
		,cc.IsNLEDate
from Own2FundMgrRelnChg aa
join Own2InvResume bb
	on bb.LgcyInvestorId = aa.LgcyInvestorId
left join Own2InvResume cc
	on cc.LgcyInvestorId = aa.LgcyFundId
left join Own2Code dd
	on dd.Code = cc.InvTypeCode
	and dd.Type_ = 1
left join Own2Code ee
	on ee.Code = cc.InvStyleCode
	and ee.Type_ = 2

GO







/*----------------------------------------------------------------------------------------------------------------------
	@Author:	Alessio Fiuman
	@Desc:		This view provides the statistics available for a given security (instrument), using RDC. 
	
	@IdxCols:	InstrID, StatTypeCode, StatTypeVal, CalcBasisCode, EffectFromDate
				
	@History:
	Date		Modifier			Reason
	------		----------			---------
	2018-01-18	Alessio Fiuman		Initial creation of the view
*/----------------------------------------------------------------------------------------------------------------------


if exists (select * from sys.views where object_id = object_id(N'vw_Own2RDCInstrStats'))
drop view vw_Own2RDCInstrStats
go

create view vw_Own2RDCInstrStats as
select	 
		aa.InstrID
		,aa.InstrStatusCode
		,aa.ComName
		,aa.InstrCatCode
		,aa.InstrType
		,aa.IssueISOCurrCode
		,aa.IsCDSConv
		,aa.MifidStatusCode
		,aa.MostReleMrkt
		,aa.RCSAssetCla
		,aa.ShortName
		,aa.OrgID
		,aa.PrimTrdQuotePI
		,aa.TMTPermId
		,aa.GemPermId
		,bb.StatTypeCode
		,cc.Desc_ as StatTypeDesc
		,bb.StatTypeVal
		,dd.Desc_ as StatTypeValDesc
		,bb.CalcBasisCode
		,case	when bb.CalcBasisCode = 1 then 'Monthly' 
				when bb.CalcBasisCode = 2 then 'Quarterly' 
				else NULL 
		 end as CalcBasisDesc
		,bb.EffectFromDate
		,bb.EffectToDate
		,bb.InvCount
		,bb.OwnPct
		,bb.ShsHld
		,bb.ShsHldVal
from RDCInstrInfo aa
join Own2InstrStats bb
	on bb.InstrId = aa.GemPermId
left join Own2Code cc
	on cc.Code = bb.StatTypeCode
	and cc.Type_ = 15
left join Own2Code dd
	on dd.Code = bb.StatTypeVal
	and dd.Type_ = 16

GO







/*----------------------------------------------------------------------------------------------------------------------
	@Author:	Alessio Fiuman
	@Desc:		This view provides the statistics available for a given security (instrument), using Symbology. 
	
	@IdxCols:	InstrPermID, StatTypeCode, StatTypeVal, CalcBasisCode, EffectFromDate
				
	@History:
	Date		Modifier			Reason
	------		----------			---------
	2018-01-18	Alessio Fiuman		Initial creation of the view
*/----------------------------------------------------------------------------------------------------------------------


if exists (select * from sys.views where object_id = object_id(N'vw_Own2PermInstrStats'))
drop view vw_Own2PermInstrStats
go

create view vw_Own2PermInstrStats as
select	
		InstrPermID
		,aa.IsPrimary
		,aa.Status
		,aa.TypeCode
		,aa.ComName
		,aa.CurrPermID
		,aa.OrgPermID
		,aa.PriTrdQuotePermID
		,aa.ValQuotePermID
		,bb.StatTypeCode
		,cc.Desc_ as StatTypeDesc
		,bb.StatTypeVal
		,dd.Desc_ as StatTypeValDesc
		,bb.CalcBasisCode
		,case	when bb.CalcBasisCode = 1 then 'Monthly' 
				when bb.CalcBasisCode = 2 then 'Quarterly' 
				else NULL 
		 end as CalcBasisDesc
		,bb.EffectFromDate
		,bb.EffectToDate
		,bb.InvCount
		,bb.OwnPct
		,bb.ShsHld
		,bb.ShsHldVal
from PermInstrRef aa
join Own2InstrStats bb
	on bb.InstrId = aa.InstrPermID
left join Own2Code cc
	on cc.Code = bb.StatTypeCode
	and cc.Type_ = 15
left join Own2Code dd
	on dd.Code = bb.StatTypeVal
	and dd.Type_ = 16

GO







/*----------------------------------------------------------------------------------------------------------------------
	@Author:	Alessio Fiuman
	@Desc:		This view provides the information available about people linked to investors.
	
	@IdxCols:	LgcyPersonId, AddrTypeCode, BioTypeCode, LgcyInvestorId
				
	@History:
	Date		Modifier			Reason
	------		----------			---------
	2018-01-18	Alessio Fiuman		Initial creation of the view
*/----------------------------------------------------------------------------------------------------------------------


if exists (select * from sys.views where object_id = object_id(N'vw_Own2invPerson'))
drop view vw_Own2invPerson
go

create view vw_Own2invPerson as
select	
		aa.LgcyPersonId
		,aa.AddrTypeCode
		,case	when AddrTypeCode = 1 then 'Unknown'
				when AddrTypeCode = 2 then 'Location'
				when AddrTypeCode = 3 then 'Mailing'
				when AddrTypeCode = 4 then 'Nationality or Incorporation'
				else NULL
		 end as AddrTypeDesc
		,aa.PersonId
		,aa.Email
		,aa.TeleCntryId
		,aa.TeleAreaCode
		,aa.TelePhone
		,aa.Extn
		,aa.FaxCntryId
		,aa.FaxAreaCode
		,aa.Fax
		,aa.AddrLine1
		,aa.AddrLine2
		,aa.AddrLine3
		,aa.City
		,aa.StateProvId
		,aa.PostalCode
		,aa.CntryId
		,aa.MetroAreaId
		,bb.BioTypeCode
		,case	when BioTypeCode = 1 then 'Awards'
				when BioTypeCode = 2 then 'Education'
				when BioTypeCode = 3 then 'Employment history'
				when BioTypeCode = 4 then 'Funds Formerly Managed'
				when BioTypeCode = 5 then 'General Information'
				when BioTypeCode = 6 then 'Preferences'
				when BioTypeCode = 7 then 'Publications'
				else NULL
		 end as BioTypeDesc
		,bb.Bio
		,cc.FirstName
		,cc.LastName
		,cc.MiddleInitial
		,cc.Suffix
		,cc.Honorific
		,cc.Gender
		,dd.LgcyInvestorId
		,dd.InvestorId
		,dd.ContRoleId
		,dd.ContRole
		,dd.ContRank
from Own2InvContAddr aa
left join Own2InvContBio bb
	on bb.LgcyPersonId = aa.LgcyPersonId
left join Own2InvContProf cc
	on cc.LgcyPersonId = bb.LgcyPersonId
left join Own2InvContReln dd
	on dd.LgcyPersonId = cc.LgcyPersonId

GO







/*----------------------------------------------------------------------------------------------------------------------
	@Author:	Alessio Fiuman
	@Desc:		This view shows the statistincs for investor's portfolios.
	
	@IdxCols:	LgcyInvestorId, TypeId, IncWrntsCert, CalcBasisCode
				
	@History:
	Date		Modifier			Reason
	------		----------			---------
	2018-01-18	Alessio Fiuman		Initial creation of the view
*/----------------------------------------------------------------------------------------------------------------------


if exists (select * from sys.views where object_id = object_id(N'vw_Own2InvestorPortStat'))
drop view vw_Own2InvestorPortStat
go

create view vw_Own2InvestorPortStat as
select	
		aa.LgcyInvestorId
		,aa.InvestorId
		,aa.FullName
		,aa.InvTypeCode
		,aa.AddrLine1
		,aa.AddrLine2
		,aa.AddrLine3
		,aa.City
		,aa.StateProvId
		,aa.PostalCode
		,aa.CntryId
		,aa.Phone
		,aa.Fax
		,aa.MetroAreaId
		,aa.USRegionId
		,aa.InvStyleCode
		,aa.InvOrientation
		,aa.Website
		,aa.LtstRepDate
		,aa.PriorRepDate
		,aa.IsActiveInv
		,aa.IsNLE
		,aa.IsNLEDate
		,bb.TypeId
		,bb.ProfileText
		,cc.IncWrntsCert
		,cc.CalcBasisCode
		,case	when cc.CalcBasisCode = 1 then 'Monthly' 
				when cc.CalcBasisCode = 2 then 'Quarterly' 
				else NULL 
		 end as CalcBasisDesc
		,cc.EffectFromDate
		,cc.EffectToDate
		,cc.TotalAsts
		,cc.TotalEqAsts
		,cc.TotalFIAsts
		,cc.InstrBought
		,cc.InstrSold
		,cc.InstrHld
		,cc.AggHldgsVal
		,cc.AggEPS3YrAnnGR
		,cc.AggSales3YrAnnGR
		,cc.AggEPS5YrProjGR
		,cc.AggGrossPrftMrgn
		,cc.AggLTermD2E
		,cc.AggLTermD2TotCap
		,cc.AggNetInc
		,cc.AggNetMrgn
		,cc.AggOpPrftMrgn
		,cc.AggPE12mFwd
		,cc.AggPE12mTrl
		,cc.AggDivPORatioPS
		,cc.AggPE2GR
		,cc.AggP2B
		,cc.AggP2SalesPS
		,cc.AggRev
		,cc.AggROA
		,cc.AggROE
		,cc.AggDivYld
from Own2InvResume aa
join Own2InvProfile bb
	on bb.LgcyInvestorId = aa.LgcyInvestorId
left join Own2InvPortStats cc
	on cc.LgcyInvestorId = aa.LgcyInvestorId

GO







/*----------------------------------------------------------------------------------------------------------------------
	@Author:	Alessio Fiuman
	@Desc:		This view shows the statistics related to a given investor.
	
	@IdxCols:	LgcyInvestorId, TypeId, StatTypeCode, StatSubTypeId, IncWrntsCert, CalcBasisCode, EffectFromDate
				
	@History:
	Date		Modifier			Reason
	------		----------			---------
	2018-01-18	Alessio Fiuman		Initial creation of the view
*/----------------------------------------------------------------------------------------------------------------------


if exists (select * from sys.views where object_id = object_id(N'vw_Own2InvestorStat'))
drop view vw_Own2InvestorStat
go

create view vw_Own2InvestorStat as
select	
		aa.LgcyInvestorId
		,aa.InvestorId
		,aa.FullName
		,aa.InvTypeCode
		,aa.AddrLine1
		,aa.AddrLine2
		,aa.AddrLine3
		,aa.City
		,aa.StateProvId
		,aa.PostalCode
		,aa.CntryId
		,aa.Phone
		,aa.Fax
		,aa.MetroAreaId
		,aa.USRegionId
		,aa.InvStyleCode
		,aa.InvOrientation
		,aa.Website
		,aa.LtstRepDate
		,aa.PriorRepDate
		,aa.IsActiveInv
		,aa.IsNLE
		,aa.IsNLEDate
		,bb.TypeId
		,bb.ProfileText
		,cc.StatTypeCode
		,dd.Desc_ as StatTypeDesc
		,cc.StatSubTypeId
		,cc.IncWrntsCert
		,cc.CalcBasisCode
		,case	when cc.CalcBasisCode = 1 then 'Monthly' 
				when cc.CalcBasisCode = 2 then 'Quarterly' 
				else NULL 
		 end as CalcBasisDesc
		,cc.EffectFromDate
		,cc.EffectToDate
		,cc.InstrHld
		,cc.InstrBought
		,cc.InstrBuyIn
		,cc.InstrSold
		,cc.HldgsValue
		,cc.HldgsValBought
		,cc.HldgsValBuyIn
		,cc.HldgsValSold
		,cc.PctHldgs
from Own2InvResume aa
join Own2InvProfile bb
	on bb.LgcyInvestorId = aa.LgcyInvestorId
join Own2Stats cc
	on cc.LgcyInvestorId = aa.LgcyInvestorId
left join Own2Code dd
	on dd.Code = cc.StatTypeCode
	and dd.Type_ = 15

GO







/*----------------------------------------------------------------------------------------------------------------------
	@Author:	Alessio Fiuman
	@Desc:		This view provides information about the transactions using RDC.
	
	@IdxCols:	InstrID, OwnershipId, FilingTypeCode, FilingId, TransDate, TrdSeqNum, RoleTypeCode, RoleSeqNum
				
	@History:
	Date		Modifier			Reason
	------		----------			---------
	2018-01-18	Alessio Fiuman		Initial creation of the view
*/----------------------------------------------------------------------------------------------------------------------


if exists (select * from sys.views where object_id = object_id(N'vw_Own2RDCInvTransaction'))
drop view vw_Own2RDCInvTransaction
go

create view vw_Own2RDCInvTransaction as
select	
		aa.InstrID
		,aa.InstrStatusCode
		,aa.ComName
		,aa.InstrCatCode
		,aa.InstrType
		,aa.IssueISOCurrCode
		,aa.IsCDSConv
		,aa.MifidStatusCode
		,aa.MostReleMrkt
		,aa.RCSAssetCla
		,aa.ShortName
		,aa.OrgID
		,aa.PrimTrdQuotePI
		,aa.TMTPermId
		,aa.GemPermId
		,aa.OwnershipId
		,aa.InActInsiderDate
		,aa.AdminStatus
		,aa.EffectFromDate
		,aa.EffectToDate
		,aa.EntModDate
		,aa.EntCreateDate
		,aa.LgcyInvestorId
		,aa.InvestorId
		,aa.FullName
		,aa.InvTypeCode
		,aa.InvTypeDesc
		,aa.AddrLine1
		,aa.AddrLine2
		,aa.AddrLine3
		,aa.City
		,aa.StateProvId
		,aa.PostalCode
		,aa.CntryId
		,aa.Phone
		,aa.Fax
		,aa.MetroAreaId
		,aa.USRegionId
		,aa.InvStyleCode
		,aa.InvStyleDesc
		,aa.InvOrientation
		,aa.Website
		,aa.LtstRepDate
		,aa.PriorRepDate
		,aa.IsActiveInv
		,aa.IsNLE
		,aa.IsNLEDate
		,bb.FilingTypeCode
		,dd.Desc_ as FilingTypeDesc
		,bb.FilingId
		,bb.FundMgrId
		,bb.LgcyFundMgrId
		,bb.BrokerId
		,bb.LgcyBrokerId
		,bb.DocCtrlNum
		,bb.AmendId
		,bb.AcqTypeCode
		,ee.Desc_ as AcqTypeDesc
		,bb.HoldTypeCode
		,ff.Desc_ as HoldTypeDesc
		,bb.LtsHoldTypeCode
		,bb.TransDate
		,bb.TrdSeqNum
		,bb.TransTypeCode
		,gg.Desc_ as TransTypeDesc
		,bb.PctOustTrd
		,bb.TransPrc
		,bb.IsOptionExr
		,bb.IsBelowThld
		,bb.IsNLF
		,bb.IsNLFDate
		,bb.IsGrpFiler
		,bb.IsPreSaleOrPur
		,bb.DmdExecDate
		,bb.DerExerDate
		,bb.DerConvOrExrPrc
		,bb.DerExpOrMatDate
		,bb.DerTraded
		,bb.DerHld
		,bb.DerAsRepPrc
		,bb.DerUndShsHld
		,bb.PrdFeedCode
		,bb.IndBenfOwn
		,bb.InsiderDate
		,bb.CreateDate
		,bb.UpdateDate
		,bb.TableNum
		,cc.RoleTypeCode
		,ii.Desc_ as RoleTypeDesc
		,cc.RoleSeqNum
from vw_Own2RDCMapping aa
join Own2InvTransData bb
	on bb.OwnershipId = aa.OwnershipId
left join Own2InvTransRole cc
	on cc.OwnershipId = bb.OwnershipId
	and cc.FilingTypeCode = bb.FilingTypeCode
	and cc.FilingId = bb.FilingId
	and cc.TransDate = bb.TransDate
	and cc.TrdSeqNum = bb.TrdSeqNum
left join Own2Code dd
	on dd.Code = bb.FilingTypeCode
	and dd.Type_ = 3
left join Own2Code ee
	on ee.Code = bb.AcqTypeCode
	and ee.Type_ = 18
left join Own2Code ff
	on ff.Code = bb.HoldTypeCode
	and ff.Type_ = 14
left join Own2Code gg
	on gg.Code = bb.TransTypeCode
	and gg.Type_ = 27
left join Own2Code hh
	on hh.Code = cc.RoleTypeCode
	and hh.Type_ = 34
left join Own2Code ii
	on ii.Code = hh.Desc_
	and ii.Type_ = 7

GO







/*----------------------------------------------------------------------------------------------------------------------
	@Author:	Alessio Fiuman
	@Desc:		This view provides information about the transactions using Symbology.
	
	@IdxCols:	OwnershipId, FilingTypeCode, FilingId, TransDate, TrdSeqNum, RoleTypeCode, RoleSeqNum
				
	@History:
	Date		Modifier			Reason
	------		----------			---------
	2018-01-18	Alessio Fiuman		Initial creation of the view
*/----------------------------------------------------------------------------------------------------------------------


if exists (select * from sys.views where object_id = object_id(N'vw_Own2PermInvTransaction'))
drop view vw_Own2PermInvTransaction
go

create view vw_Own2PermInvTransaction as
select	
		aa.InstrPermID
		,aa.IsPrimary
		,aa.Status
		,aa.TypeCode
		,aa.ComName
		,aa.CurrPermID
		,aa.OrgPermID
		,aa.PriTrdQuotePermID
		,aa.ValQuotePermID
		,aa.OwnershipId
		,aa.InActInsiderDate
		,aa.AdminStatus
		,aa.EffectFromDate
		,aa.EffectToDate
		,aa.EntModDate
		,aa.EntCreateDate
		,aa.LgcyInvestorId
		,aa.InvestorId
		,aa.FullName
		,aa.InvTypeCode
		,aa.InvTypeDesc
		,aa.AddrLine1
		,aa.AddrLine2
		,aa.AddrLine3
		,aa.City
		,aa.StateProvId
		,aa.PostalCode
		,aa.CntryId
		,aa.Phone
		,aa.Fax
		,aa.MetroAreaId
		,aa.USRegionId
		,aa.InvStyleCode
		,aa.InvStyleDesc
		,aa.InvOrientation
		,aa.Website
		,aa.LtstRepDate
		,aa.PriorRepDate
		,aa.IsActiveInv
		,aa.IsNLE
		,aa.IsNLEDate
		,bb.FilingTypeCode
		,dd.Desc_ as FilingTypeDesc
		,bb.FilingId
		,bb.FundMgrId
		,bb.LgcyFundMgrId
		,bb.BrokerId
		,bb.LgcyBrokerId
		,bb.DocCtrlNum
		,bb.AmendId
		,bb.AcqTypeCode
		,ee.Desc_ as AcqTypeDesc
		,bb.HoldTypeCode
		,ff.Desc_ as HoldTypeDesc
		,bb.LtsHoldTypeCode
		,bb.TransDate
		,bb.TrdSeqNum
		,bb.TransTypeCode
		,gg.Desc_ as TransTypeDesc
		,bb.PctOustTrd
		,bb.TransPrc
		,bb.IsOptionExr
		,bb.IsBelowThld
		,bb.IsNLF
		,bb.IsNLFDate
		,bb.IsGrpFiler
		,bb.IsPreSaleOrPur
		,bb.DmdExecDate
		,bb.DerExerDate
		,bb.DerConvOrExrPrc
		,bb.DerExpOrMatDate
		,bb.DerTraded
		,bb.DerHld
		,bb.DerAsRepPrc
		,bb.DerUndShsHld
		,bb.PrdFeedCode
		,bb.IndBenfOwn
		,bb.InsiderDate
		,bb.CreateDate
		,bb.UpdateDate
		,bb.TableNum
		,cc.RoleTypeCode
		,ii.Desc_ as RoleTypeDesc
		,cc.RoleSeqNum
from vw_Own2PermMapping aa
join Own2InvTransData bb
	on bb.OwnershipId = aa.OwnershipId
left join Own2InvTransRole cc
	on cc.OwnershipId = bb.OwnershipId
	and cc.FilingTypeCode = bb.FilingTypeCode
	and cc.FilingId = bb.FilingId
left join Own2Code dd
	on dd.Code = bb.FilingTypeCode
	and dd.Type_ = 3
left join Own2Code ee
	on ee.Code = bb.AcqTypeCode
	and ee.Type_ = 18
left join Own2Code ff
	on ff.Code = bb.HoldTypeCode
	and ff.Type_ = 14
left join Own2Code gg
	on gg.Code = bb.TransTypeCode
	and gg.Type_ = 27
left join Own2Code hh
	on hh.Code = cc.RoleTypeCode
	and hh.Type_ = 34
left join Own2Code ii
	on ii.Code = hh.Desc_
	and ii.Type_ = 7

GO







/*----------------------------------------------------------------------------------------------------------------------
	@Author:	Alessio Fiuman
	@Desc:		This view provides information about the freefloat of the securities of a given issuer using RDC.
	
	@IdxCols:	OrgId, CalcBasisCode, EffectFromDate
				
	@History:
	Date		Modifier			Reason
	------		----------			---------
	2018-01-18	Alessio Fiuman		Initial creation of the view
*/----------------------------------------------------------------------------------------------------------------------


if exists (select * from sys.views where object_id = object_id(N'vw_Own2RDCIssuer'))
drop view vw_Own2RDCIssuer
go

create view vw_Own2RDCIssuer as
select	
		aa.OrgId
		,aa.ComName
		,aa.LegalName
		,aa.ShortName
		,aa.OrgStatus
		,aa.ContriCode
		,aa.ContriTypeCode
		,aa.ClSiteLocCode
		,aa.CntryHQISOCode
		,aa.CntryOfIncCode
		,aa.ISOCurrCode
		,aa.OrgTypeCode
		,aa.DFlag
		,aa.NDAOrgID
		,aa.TMTPermID
		,aa.GEMPermID
		,bb.CalcBasisCode
		,case	when bb.CalcBasisCode = 1 then 'Monthly' 
				when bb.CalcBasisCode = 2 then 'Quarterly' 
				else NULL 
		 end as CalcBasisDesc
		,bb.EffectFromDate
		,bb.EffectToDate
		,bb.FreeFlt
		,bb.FreeFltPct
		,bb.ShsHldStgInv
		,bb.FreeFltAdjRestShs
		,bb.FreeFltPctAdjRestShs
		,bb.NoOfRestShs
		,bb.RestPeriodStDate
		,bb.RestPeriodEndDate
		,bb.NoOfUnRestShs
		,bb.RestUnrestShsDate
		,bb.PctShsHldByStgInv
from RDCOrgInfo aa
join Own2IssuerFreeFlt bb
	on bb.IssuerID = aa.GEMPermID

GO







/*----------------------------------------------------------------------------------------------------------------------
	@Author:	Alessio Fiumano
	@Desc:		This view provides information about the freefloat of the securities of a given issuer using Symbology.
	
	@IdxCols:	OrgPermID, AddrTypeCode, CalcBasisCode, EffectFromDate
				
	@History:
	Date		Modifier			Reason
	------		----------			---------
	2018-01-18	Alessio Fiuman		Initial creation of the view
*/----------------------------------------------------------------------------------------------------------------------


if exists (select * from sys.views where object_id = object_id(N'vw_Own2PermIssuer'))
drop view vw_Own2PermIssuer
go

create view vw_Own2PermIssuer as
select	
		aa.OrgPermID
		,aa.AddrTypeCode
		,aa.IsPublic
		,aa.IPODate
		,aa.ISO2CntryCode
		,aa.LegalName
		,aa.AddrLine1
		,aa.AddrLine2
		,aa.City
		,aa.StateProv
		,aa.PostalCode
		,aa.PriTRBCIndPermID
		,aa.CntryGeoID
		,bb.CalcBasisCode
		,case	when bb.CalcBasisCode = 1 then 'Monthly' 
				when bb.CalcBasisCode = 2 then 'Quarterly' 
				else NULL 
		 end as CalcBasisDesc
		,bb.EffectFromDate
		,bb.EffectToDate
		,bb.FreeFlt
		,bb.FreeFltPct
		,bb.ShsHldStgInv
		,bb.FreeFltAdjRestShs
		,bb.FreeFltPctAdjRestShs
		,bb.NoOfRestShs
		,bb.RestPeriodStDate
		,bb.RestPeriodEndDate
		,bb.NoOfUnRestShs
		,bb.RestUnrestShsDate
		,bb.PctShsHldByStgInv
from PermOrgInfo aa
join Own2IssuerFreeFlt bb
	on bb.IssuerID = aa.OrgPermID

GO


/*----------------------------------------------------------------------------------------------------------------------
	@Author:	Yanting Yu
	@Desc:		This view uses the best-practice mapping for RKD Point In Time. QAID's are mapping using three different methodologies:
					1. Direct mapping using VenType 26
					2. Issue-Issuer Mapping using the prc.PrcIss/prc.PrcIsr TABLESPACE
					3. using hte Perm tables and the PriRptEntityCode value in PermInstrRef
	
	@License Required
		SECURITY MASTERS/MAPS ENHANCEMENT
		REUTERS POINT IN TIME 
		SYMBOLOGY-BASIC (VERSION >= 7.2)
		Datastream Equities: Datastream Equities Basic (for PRCISS table)
				
	@History:
	Date		Modifier			Reason
	------		----------			---------
	2022-03-22	Yanting Yu		    Initial creation of the view
*/----------------------------------------------------------------------------------------------------------------------


if exists (select * from sys.views where object_id = object_id(N'VW_RKDPitMapping'))
drop view VW_RKDPitMapping
go

CREATE VIEW [dbo].[VW_RKDPitMapping]

AS

WITH FULLMAP AS
(SELECT *, RANK() OVER (PARTITION BY ID ORDER BY MAPTYPE) AS RERANK
FROM  (
      -- DIRECT MAPPING
		SELECT MS.ID, SP.SECCODE, SP.TYP, SP.Rank, SP.Exchange, SP.StartDate, SP.EndDate, SP.VENCODE, I.CODE AS RKD_CODE, R.REPNO,'1-DIRECTMAP' AS MAPTYPE
		FROM VW_SECURITYMASTERX  MS
		JOIN VW_SECURITYMAPPINGX SP ON  SP.SECCODE = MS.SECCODE AND SP.TYP = MS.TYP AND SP.VENTYPE = 26 
		JOIN RKDPIT2FNDCMPREFISS  I ON I.ISSUECODE = SP.VENCODE
		JOIN RKDFNDINFO           R ON I.Code = R.CODE

    UNION 
	   -- PRIMARY ISSUE MAPPING
        SELECT
		ID,  SECCODE, TYP, Rank, Exchange, StartDate, Enddate, VENCODE, RKD_CODE, REPNO, MAPTYPE
		FROM (SELECT  DISTINCT MS.ID,  MS.SECCODE, MS.TYP, MP.Rank, MP.Exchange,MP.StartDate, MP.EndDate, ISS2.ISRCODE,ISS2.RANK as IssuerRank, NULL AS VENCODE, I.CODE AS RKD_CODE, R.REPNO, '2-PRIISSUEMAP' AS MAPTYPE
		, RANK() OVER (PARTITION BY ID,ISS2.ISRCODE ORDER BY ISS2.RANK) AS RERANK
		FROM VW_SECURITYMASTERX MS
        JOIN PRC.PRCISS         ISS ON ISS.CODE = MS.SECCODE AND ISS.TYPE_ = MS.TYP
		JOIN PRC.PRCISS        ISS2 ON ISS2.ISRCODE = ISS.ISRCODE 
		JOIN VW_SECURITYMAPPINGX MP ON MP.SECCODE = ISS2.CODE AND MP.TYP = ISS2.TYPE_ AND MP.VENTYPE = 26 
		JOIN RKDPIT2FNDCMPREFISS  I ON I.ISSUECODE = MP.VENCODE
		JOIN RKDFNDINFO           R ON I.Code = R.CODE) A WHERE RERANK = 1 
		
	UNION  
		-- PERM QUOTE LEVEL MAPPING
		SELECT  MS.ID, MP.SECCODE, MS.TYP, NULL AS Rank
			, case when I.CntryCode = 'USA' then '1'
					when I.CntryCode = 'CAN' then '2'
					else 0 
					end as Exchange
		, NULL AS StartDate, NULL AS EndDate, NULL AS VENCODE,I.CODE AS RKD_CODE, I.REPNO, '3-PERMQMAP' AS MAPTYPE
		FROM  VW_SECURITYMASTERX MS
        JOIN PERMSECMAPX    MP  ON MS.SECCODE = MP.SECCODE AND MS.TYP = CASE WHEN MP.REGCODE = 0 THEN 6 ELSE MP.REGCODE END
		JOIN PERMQUOTEREF   PQR ON MP.ENTPERMID = PQR.QUOTEPERMID and PQR.IsPrimary = '1'
		JOIN PERMINSTRREF   PIR ON PIR.INSTRPERMID = PQR.INSTRPERMID
		JOIN RKDFNDINFO       I ON I.REPNO = PIR.PRIRPTENTITYCODE
	    WHERE MP.ENTTYPE = 55 

    UNION  
		-- PERM INSTRUMENT LEVEL  MAPPING	
		SELECT  MS.ID, MP.SECCODE, MS.TYPE_ AS TYP, NULL AS Rank
		, case when I.CntryCode = 'USA' then '1'
				when I.CntryCode = 'CAN' then '2'
				else 0 
				end as Exchange
		, NULL AS StartDate, NULL AS EndDate, NULL AS VENCODE, I.CODE AS RKD_CODE, I.REPNO, '4-PERMIMAP' AS MAPTYPE
		FROM  SECMSTRX MS 
		JOIN PERMSECMAPX       MP  ON MS.SECCODE = MP.SECCODE AND MP.REGCODE = 1 AND MP.ENTTYPE = 49 AND MP.RANK = 1 
		JOIN PERMINSTRREF     PIR ON PIR.INSTRPERMID = MP.ENTPERMID
		JOIN RKDFNDINFO         I ON I.REPNO = PIR.PRIRPTENTITYCODE
			)AA
)	
, FINALMAP AS
(SELECT  ID,SECCODE, TYP, RANK, EXCHANGE, STARTDATE, ENDDATE,VENCODE, RKD_CODE, REPNO, MAPTYPE FROM FULLMAP WHERE RERANK = 1)

SELECT * from FinalMap 

GO

/*----------------------------------------------------------------------------------------------------------------------
	@Desc:		This view provides best-practice mapping logic for RKD PIT.
	
*/----------------------------------------------------------------------------------------------------------------------


if exists (select * from sys.views where object_id = object_id(N'vw_RKDPitMapping'))
drop view vw_RKDPitMapping
go

CREATE VIEW [dbo].[vw_RKDPitMapping]

AS

WITH FULLMAP AS
(SELECT *, RANK() OVER (PARTITION BY ID ORDER BY MAPTYPE) AS RERANK
FROM  (
      -- DIRECT MAPPING
		SELECT MS.ID, SP.SECCODE, SP.TYP, SP.Rank, SP.Exchange, SP.StartDate, SP.EndDate, SP.VENCODE, I.CODE AS RKD_CODE, R.REPNO,'1-DIRECTMAP' AS MAPTYPE
		FROM VW_SECURITYMASTERX  MS
		JOIN VW_SECURITYMAPPINGX SP ON  SP.SECCODE = MS.SECCODE AND SP.TYP = MS.TYP AND SP.VENTYPE = 26 
		JOIN RKDPIT2FNDCMPREFISS  I ON I.ISSUECODE = SP.VENCODE
		JOIN RKDFNDINFO           R ON I.Code = R.CODE

    UNION 
	   -- PRIMARY ISSUE MAPPING
        SELECT
		ID,  SECCODE, TYP, Rank, Exchange, StartDate, Enddate, VENCODE, RKD_CODE, REPNO, MAPTYPE
		FROM (SELECT  DISTINCT MS.ID,  MS.SECCODE, MS.TYP, MP.Rank, MP.Exchange,MP.StartDate, MP.EndDate, ISS2.ISRCODE,ISS2.RANK as IssuerRank, NULL AS VENCODE, I.CODE AS RKD_CODE, R.REPNO, '2-PRIISSUEMAP' AS MAPTYPE
		, RANK() OVER (PARTITION BY ID,ISS2.ISRCODE ORDER BY ISS2.RANK) AS RERANK
		FROM VW_SECURITYMASTERX MS
        JOIN PRC.PRCISS         ISS ON ISS.CODE = MS.SECCODE AND ISS.TYPE_ = MS.TYP
		JOIN PRC.PRCISS        ISS2 ON ISS2.ISRCODE = ISS.ISRCODE 
		JOIN VW_SECURITYMAPPINGX MP ON MP.SECCODE = ISS2.CODE AND MP.TYP = ISS2.TYPE_ AND MP.VENTYPE = 26 
		JOIN RKDPIT2FNDCMPREFISS  I ON I.ISSUECODE = MP.VENCODE
		JOIN RKDFNDINFO           R ON I.Code = R.CODE) A WHERE RERANK = 1 
		
	UNION  
		-- PERM QUOTE LEVEL MAPPING
		SELECT  MS.ID, MP.SECCODE, MS.TYP, NULL AS Rank
			, case when I.CntryCode = 'USA' then '1'
					when I.CntryCode = 'CAN' then '2'
					else 0 
					end as Exchange
		, NULL AS StartDate, NULL AS EndDate, NULL AS VENCODE,I.CODE AS RKD_CODE, I.REPNO, '3-PERMQMAP' AS MAPTYPE
		FROM  VW_SECURITYMASTERX MS
        JOIN PERMSECMAPX    MP  ON MS.SECCODE = MP.SECCODE AND MS.TYP = CASE WHEN MP.REGCODE = 0 THEN 6 ELSE MP.REGCODE END
		JOIN PERMQUOTEREF   PQR ON MP.ENTPERMID = PQR.QUOTEPERMID and PQR.IsPrimary = '1'
		JOIN PERMINSTRREF   PIR ON PIR.INSTRPERMID = PQR.INSTRPERMID
		JOIN RKDFNDINFO       I ON I.REPNO = PIR.PRIRPTENTITYCODE
	    WHERE MP.ENTTYPE = 55 

    UNION  
		-- PERM INSTRUMENT LEVEL  MAPPING	
		SELECT  MS.ID, MP.SECCODE, MS.TYPE_ AS TYP, NULL AS Rank
		, case when I.CntryCode = 'USA' then '1'
				when I.CntryCode = 'CAN' then '2'
				else 0 
				end as Exchange
		, NULL AS StartDate, NULL AS EndDate, NULL AS VENCODE, I.CODE AS RKD_CODE, I.REPNO, '4-PERMIMAP' AS MAPTYPE
		FROM  SECMSTRX MS 
		JOIN PERMSECMAPX       MP  ON MS.SECCODE = MP.SECCODE AND MP.REGCODE = 1 AND MP.ENTTYPE = 49 AND MP.RANK = 1 
		JOIN PERMINSTRREF     PIR ON PIR.INSTRPERMID = MP.ENTPERMID
		JOIN RKDFNDINFO         I ON I.REPNO = PIR.PRIRPTENTITYCODE
			)AA
)	
, FINALMAP AS
(SELECT  ID,SECCODE, TYP, RANK, EXCHANGE, STARTDATE, ENDDATE,VENCODE, RKD_CODE, REPNO, MAPTYPE FROM FULLMAP WHERE RERANK = 1)

SELECT * from FinalMap 

GO