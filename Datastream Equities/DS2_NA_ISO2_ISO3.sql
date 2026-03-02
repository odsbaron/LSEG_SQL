/*
	DATASTREAM
	--------------------------------------------
	This query returns the datastream ISO 2 country code and convertes it into the ISO 3 country code. 
	
			
	MAINTENANCE LOG
	Date			Developer			Action		Notes
	------------------------------------------------------------------------------
	2013-10-17		JPAUNICKA		CREATED
	

*/



SELECT 
	A.ID,
	A.NAME,
	A.SEDOL,
	C.REGION [ISO2 CTRY CODE],
	D.NAME_ [ISO2 CTRY DESC],
	E.DESC_ [ISO3 CTRY CODE],
	F.DESC_ [ISO3 CTRY DESC]
FROM SECMSTRX A
JOIN SECMAPX B 
    ON A.SECCODE=B.SECCODE 
    AND VENTYPE=33   --DS2 MAPPING
    AND B.RANK='1'
    AND A.TYPE_='1'  --EQUITIES
JOIN DS2CTRYQTINFO C 
    ON B.VENCODE=C.INFOCODE
JOIN DS2REGION D 
     ON C.REGION=D.REGION 
     AND D.REGCODETYPEID=1 ---ISO REGION
JOIN DS2XREF E 
     ON D.REGION=E.CODE 
     AND E.TYPE_=1006   --- ISO2 TO ISO3
JOIN DS2XREF F 
     ON E.DESC_=F.CODE AND F.TYPE_=1004	 --- ISO3 COUNTRY DESCRIPTION
WHERE A.ID='IBM'

