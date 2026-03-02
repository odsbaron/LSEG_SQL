/*
#### Datastream Equity Pricing ### 

Requires Datastream Global Equity pricing and Sedol license from LSE to feature counts for all countries.

This query fetches the start date per country for which Datastream has Sedol history.  

Date_             Author                  Comments                    Edits
------------------------------------------------------------------------------------
Sept 2013         Mary Ann Serrahn		Created

*/


SELECT
	R.NAME_ AS COUNTRY
,	MIN(C.STARTDATE) as SEDOL_START_DATE

-- PERFORM UNION SUCH THAT REG = 6 REPRESENTS THE GLOBAL SECCODE
-- AND REG = 1 REPRESENTS NORTH AMERICA SECCODE
FROM (SELECT *,6 AS REG FROM GSECMSTRX 
			UNION SELECT *,1 AS REG FROM SECMSTRX WHERE TYPE_ = 1) A
			
JOIN (SELECT *,6 AS REG FROM GSECMAPX WHERE VENTYPE = 33 
			UNION SELECT *,1 AS REG FROM SECMAPX WHERE VENTYPE = 33) B
	ON	B.SECCODE = A.SECCODE -- MAP TO BOTH NEW KEYS
    AND	B.REG = A.REG
    
JOIN  DS2SEDOLCHG C
	ON	C.INFOCODE = B.VENCODE    
    AND B.VENTYPE = 33 
JOIN DS2CTRYQTINFO I
	ON I.INFOCODE = B.VENCODE
JOIN	DS2REGION R
	ON I.REGION = R.REGION

WHERE C.STARTDATE > '1962-01-02'  -- to remove some 1960 defaults
GROUP BY R.NAME_
ORDER BY R.NAME_
