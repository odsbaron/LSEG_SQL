/*
	DS-Rolling 52Wk High/Low
	--------------------------------------------
	 The below query calculates the rolling 52Wk High/Low of adjusted closing price in DS.
         Assumption: There are 251 trading days in a year. 
         Cross Joins using Common Table Expressions. 
		
	MAINTENANCE LOG
	Date			Developer			Action		Notes
	------------------------------------------------------------------------------
	2013-10-17	RAMSUNDAR		CREATED
	
*/



DECLARE @INFOCODE INT, @SDATE DATETIME,@EDATE DATETIME
SET @INFOCODE= '46244'

SET @SDATE = '2011-08-14'
SET @EDATE = '2013-08-22'

;WITH FIFTY_TWO_WK AS     
(
SELECT P.MARKETDATE,P.INFOCODE,P.CLOSE_ * A.CUMADJFACTOR AS ADJ_PRICE,ROW_NUMBER() OVER ( ORDER BY MARKETDATE) AS ID FROM DS2PRIMQTPRC P 
             JOIN DSADJ A
            ON    A.INFOCODE = P.INFOCODE
            AND   P.MARKETDATE BETWEEN A.ADJDATE AND ISNULL(A.ENDADJDATE, '2050-01-01') WHERE P.INFOCODE=@INFOCODE AND P.MARKETDATE>= @SDATE AND P.MARKETDATE <=@EDATE) --IBM
   
-- CROSS JOIN OF THE SAME CTE   

   SELECT INFOCODE,MARKETDATE,ADJ_PRICE,ISNULL(MAX_CLOSE,'') AS FIFTY_TWO_WK_HIGH,ISNULL(MIN_CLOSE,'') AS FIFTY_TWO_WK_LOW
   FROM FIFTY_TWO_WK AA
   LEFT OUTER JOIN 
          (SELECT ID,
       ROUND(MAX(ADJ_PRICE),2) AS MAX_CLOSE
       , ROUND(MIN(ADJ_PRICE),2) AS MIN_CLOSE
FROM (SELECT A.ID AS ID,
           B.ID AS BID, 
           B.ADJ_PRICE
      FROM FIFTY_TWO_WK A CROSS JOIN 
           FIFTY_TWO_WK B 
     WHERE B.ID BETWEEN A.ID-250 AND A.ID   -- Input the number number of trading dates in a year.
           AND A.ID>250 ) T  
GROUP BY ID
) AAA
ON AA.ID=AAA.ID 

