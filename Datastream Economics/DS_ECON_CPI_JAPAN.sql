
/*
	DS ECONOMINCS --Japan CPI
	--------------------------------------------
	This query returns returns both adjustment types of CPI for Japan.  
		
	MAINTENANCE LOG
	Date			Developer			Action		Notes
	------------------------------------------------------------------------------
	2010-07-27  RAMSUNDAR GANESAN    CREATED
	2014-11		M_SERRAHN			Modified for showing seasonal adjustment indicator


*/


SELECT 

 E.ECOSERIESID
, E.DSMNEMONIC
,E.DESC_ENGLISH	
, E.MKTCODE
, C1.DESCRIPTION AS COUNTRY
, D.PERIODDATE
, D.CHANGESEQ
, D.ANNOUNCEDDATE
, C3.DESCRIPTION AS CURRENCY
, E.ADJCODE
, C2.DESCRIPTION AS SEASONAL_ADJ_TYPE
, D.VALUE_  

 FROM ECOINFO E

JOIN ECOCODE C1
ON C1.CODE = E.MKTCODE AND C1.TYPE_ = 5

LEFT JOIN ECOCODE C2
ON C2.CODE = E.ADJCODE AND C2.TYPE_ = 1

LEFT JOIN ECOCODE C3
ON C3.CODE = E.CURRCODE AND C3.TYPE_ = 3

JOIN ECODATA D
ON E.ECOSERIESID = D.ECOSERIESID
--AND D.CHANGESEQ = 0

WHERE  

E.MKTCODE = '31' -- JAPAN
and DSMNEMONIC LIKE '%CONPRC%'  -- 2.E. Use AUGDP...B for an example of Australia GDP
and E.ECOSERIESID IN (138067, 138813)


ORDER BY D.PERIODDATE



