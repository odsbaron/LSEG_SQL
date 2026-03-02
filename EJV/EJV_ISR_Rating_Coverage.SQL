/*
	FI EJV ISSUER RATING COVERAGE
	------------------------------------------------------------------------------
	--THIS QUERY RETURNS THE RATING COVERAGE AT ISSUER LEVEL.
        
         CURRENT: THE NUMBER OF RATINGS THAT ARE EFFECTIVE AND LIVE
   
         HISTORY: THE NUMBER OF RATINGS THAT ARE NOT EFFECTIVE BUT ARE AVAILABLE IN THE DATABASE FOR HISTORICAL REFERENCE.					
    
          		
	MAINTENANCE LOG
	DATE			DEVELOPER			ACTION		NOTES
	------------------------------------------------------------------------------
	2018-03-14		RAMSUNDAR GANESAN	      CREATED
*/

WITH CTE AS (
                SELECT C.Desc_ AS AGENCY, CASE WHEN EndDate IS NULL THEN 'CURRENT' ELSE 'HISTORY' END AS FLAG
                FROM FIEJVIsrRtng A
                JOIN FIEJVCode B ON A.RtngAgcyCode = B.Code AND B.Type_ = '22'
                JOIN FIEJVDesc C ON B.Desc_ = C.Code AND C.Type_ = '56' --AGENCY DESC
            ),

     CTE1 AS (
                SELECT COUNT(AGENCY) AS CNT, FLAG, AGENCY
                FROM CTE
                GROUP BY FLAG, AGENCY
            ),
     CTE2 AS (
                SELECT P.*
                FROM (
                         SELECT *
                         FROM CTE1
                     ) AS R PIVOT (MAX(R.CNT) FOR R.FLAG IN ([CURRENT],[HISTORY])) AS P
            )

SELECT *
FROM CTE2
ORDER BY AGENCY