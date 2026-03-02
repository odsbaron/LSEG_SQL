/*
	Datastream Free Float
	--------------------------------------------
	This query returns free float shares by using the multiplier found in ds2sharehldgs.
		
	MAINTENANCE LOG
	Date			Developer		Action		Notes
	------------------------------------------------------------------------------
	2014-03-11		BWALLER			CREATED

*/


declare @sdate as smalldatetime
declare @edate as smalldatetime
set @sdate = '1/1/2014'
set @edate = getdate()

select	mr.id
,		o.dsqtname
,		o.region
,		o.primisocurrcode
,		p.marketdate
,		p.close_
,		s.numshrs as 'total shares'
,		f.freefloatpct
,		s.numshrs * (f.freefloatpct/100) as 'free float'
,		o.infocode
from	secmstrx mr
join	secmapx mp
	on	mp.seccode = mr.seccode
	and mr.type_ = 1
	and mp.ventype = 33
	and mp.rank = 1	
join	ds2ctryqtinfo o
	on	o.infocode = mp.vencode 
join	ds2primqtprc p
	on	p.infocode = o.infocode
	and p.marketdate between @sdate and @edate
join	ds2numshares s
	on	s.infocode = o.infocode
	and s.eventdate = (select max(eventdate) from ds2numshares where infocode = o.infocode and eventdate <= p.marketdate)
join	ds2sharehldgs f
	on	f.infocode = o.infocode
	and f.valdate = (select max(valdate) from ds2sharehldgs where infocode = o.infocode and valdate <= p.marketdate)
where mr.id = 'LPSN'


