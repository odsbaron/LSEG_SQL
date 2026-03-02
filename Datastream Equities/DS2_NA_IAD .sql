/*
	DS2 Inidicated Annual Dividend (IAD)
	--------------------------------------------
    This query calculates the IAD for a given security in DS.  It is helpful as it is more timely 
    than using for example Compustat or Worldscope.Access to CS* table requires Compustat licensing.
		
	MAINTENANCE LOG
	Date			Developer			Action		Notes
	------------------------------------------------------------------------------
	2013-10-28	     Steve Talken              	CREATED
	

*/


SELECT A.ID,A.NAME,C.GVKEY,DIV.EFFECTIVEDATE,
(DIV.DIVRATE * 4)* ADJ.CUMADJFACTOR AS DS2IAD
FROM SECMSTRX A
JOIN SECMAPX B
     ON A.SECCODE=B.SECCODE
     AND A.TYPE_='1' 
     AND B.VENTYPE=4    -- CS MAPPING
     AND B.RANK = 1
JOIN CSVSECURITY C
       ON B.VENCODE=C.SECINTCODE 
JOIN SECMAPX B1
      ON B.SECCODE=B1.SECCODE
      AND B1.VENTYPE='33' -- DS MAPPING FOR PULLING OUT THE CURRENT MARKET PRICE
      AND B1.RANK='1'
LEFT JOIN DS2DIV DIV
       ON DIV.INFOCODE = B1.VENCODE
       AND DIV.EFFECTIVEDATE = (SELECT MAX(EFFECTIVEDATE) FROM DS2DIV WHERE INFOCODE = DIV.INFOCODE)
       AND DIV.DIVTYPECODE = 'QTR'
JOIN DS2ADJ ADJ     
       ON DIV.INFOCODE =ADJ.INFOCODE
       AND DIV.EFFECTIVEDATE BETWEEN ADJ.ADJDATE AND ISNULL(ADJ.ENDADJDATE,'2025-01-01')
       AND ADJ.ADJTYPE = 2
WHERE A.ID= 'CGI.TO'
ORDER BY A.ID

