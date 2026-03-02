/*
	Top 20 U.S Market Cap securities for for each year starting from 1979
	--------------------------------------------
	This query returns Market cap of top 20 U.S companies going back to 1979 on daily basis.
     PARTITION command used for segregating the top 20 companies by the Yearly Window. 
     CTE is created to store the TOP 20 Market cap companies decending order tagged with ranks.
		
	MAINTENANCE LOG
	Date			Developer			Action		Notes
	------------------------------------------------------------------------------
	2013-10-25	      RAMSUNDAR		     CREATED
	
*/

WITH TOPN AS
(
SELECT     
            O.INFOCODE
,           O.DSQTNAME
,           P.MARKETDATE
,           P.CLOSE_ * S.NUMSHRS AS MARKETCAP
,ROW_NUMBER()  OVER (PARTITION BY P.MARKETDATE ORDER BY P.CLOSE_ * S.NUMSHRS DESC) AS MCAP_RANK
 
FROM  DS2CTRYQTINFO O
JOIN  DS2PRIMQTPRC P
      ON    P.INFOCODE = O.INFOCODE
        AND	P.MARKETDATE		IN	(
						SELECT 	MAX(P1.MARKETDATE) 
						FROM 	DS2PRIMQTPRC P1
						WHERE  P1.INFOCODE = '46244' -- Returns the max of Trading dates of IBM Grouped by Year.
						GROUP  BY YEAR(P1.MARKETDATE))
JOIN  DS2NUMSHARES S
      ON    S.INFOCODE = O.INFOCODE
      AND   S.EVENTDATE = 
                  (SELECT MAX(EVENTDATE) FROM DS2NUMSHARES WHERE 
                  INFOCODE = O.INFOCODE AND EVENTDATE <= P.MARKETDATE)
                  
WHERE O.REGION = 'US'  --U.S Equities
AND O.TYPECODE ='EQ'   --Equities
AND  P.MARKETDATE BETWEEN '1979-01-01'AND '2012-12-31' 		
 )

SELECT* FROM TOPN WHERE MCAP_RANK<=20 ORDER BY MARKETDATE,MCAP_RANK ASC

