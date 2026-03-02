/*
	TOYO KEIZAI - ESTIMATES
	--------------------------------------------
This query uses the new table introduced in 6.23, TK2CumAdjFactor. Toyo Keizai adjusts for future 
corporate actions that occur before the fiscal year end in question. 
The query below applies the newly added cumulative adjustment factor table to 
display the data as known at that historical point-in-time.  

		
	MAINTENANCE LOG
	Date			Developer			Action		Notes
	------------------------------------------------------------------------------
	2014 - 10			BRAD WALLER			CREATED
	2014 - 11			SERRAHN				POSTED
*/


select        
            o.sic as 'TSE code'
,      d.perStartDate
,      d.perenddate
,      d.srccode
,      d.filingdate
,      d.item
,      d.Value_
,           d.value_ * ISNULL(EXP(SUM(
              CASE
                     WHEN f.payDate < d.[perenddate]
                     AND    f.exDate > d.FilingDate THEN LOG(f.Factor)
                     WHEN f.payDate >= d.[perenddate]
                     AND    f.exDate <= d.FilingDate THEN -LOG(f.Factor)
                     ELSE 0.0
              END
       )),1.0) AS adjValue
,      d.seqNum
,      ISNULL(EXP(SUM(
              CASE
                     WHEN f.payDate < d.[perenddate]
                     AND    f.exDate > d.FilingDate THEN LOG(f.Factor)
                     WHEN f.payDate >= d.[perenddate]
                     AND    f.exDate <= d.FilingDate THEN -LOG(f.Factor)
                     ELSE 0.0
              END
       )),1.0) AS adjReFactor
,      ISNULL(c.CumAdjFactor,1.0) AS cumulatedAdjFactor
from TK2Info o
join TK2CJData d 
      on o.securityid = d.securityid
join TK2AdjFactor f
on f.SecurityID = d.SecurityID
AND    d.FilingDate >= f.StartDate 
--and d.FilingDate <= ISNULL(f.EndDate, '99991231')
AND    (      f.payDate < d.[perenddate]
       OR     f.exDate <= d.FilingDate
       )
left join TK2CumAdjFactor c
on c.SecurityID = d.SecurityID
and GETDATE()/*'20140925'*/ >= c.obsstartdate
and GETDATE()/*'20140925'*/ < c.obsenddate
and    d.filingdate >= c.evalstartdate
and    d.filingdate < c.evalenddate
where d.securityid in (
221,
1538,
2165,
3560,
3686,
4066,
4952
)
and d.item = 14 and d.srccode = 156 and d.filingdate > '11/1/2013'
and d.filingdate = (select max(filingdate) from TK2CJData where securityid = d.securityid and item = d.item
                                    and srccode = d.srccode)
and d.perenddate = '3/31/2016'
group by o.sic
,      d.perStartDate
,      d.perenddate
,      d.srccode
,      d.filingdate
,      d.item
,      d.Value_
,      d.seqNum
,      c.CumAdjFactor
ORDER BY
            o.sic
,       d.perenddate
,      d.filingdate
