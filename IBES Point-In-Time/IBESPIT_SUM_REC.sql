/*
      I/B/E/S PIT SUMMARY RECOMMENDATIONS
      --------------------------------------------
      THIS QUERY RETURNS I/B/E/S PIT SUMMARY RECOMMENDATIONS DATA FOR A GIVEN IBESTICKER 
      
      MAINTENANCE LOG
      DATE              DEVELOPER               ACTION            NOTES
      ------------------------------------------------------------------------------
      04/2023           YANTING YU			   CREATED
      05/2023           Andrew Jacobs          Add additional example
	 
	  NOTE: IN IBES PIT, FIELDS WHERE THE VALUES HAD NOT CHANGED COMPARED WITH PREVIOUS ARE SHOWING AS NULL.
	  IN THIS QUERY, WE�VE ADDED THE LOGIC TO CARRY FORWARD VALUES WHEN THEY ARE UNCHANGED.
*/

DECLARE @IBESTICKER AS varchar(10)
SET @IBESTICKER = 'IBM'

SELECT *,
       CASE
           WHEN PIT.MEAN = 0
               THEN 'NO OPINION'
           WHEN PIT.MEAN > 0 AND PIT.MEAN <= 1.5
               THEN 'STRONG BUY'
           WHEN PIT.MEAN > 1.5 AND PIT.MEAN <= 2.5
               THEN 'BUY'
           WHEN PIT.MEAN > 2.5 AND PIT.MEAN <= 3.5
               THEN 'HOLD'
           WHEN PIT.MEAN > 3.5 AND PIT.MEAN <= 4.5
               THEN 'UNDERPERFORM'
           WHEN PIT.MEAN > 4.5
               THEN 'SELL'
       END AS IBESTEXT

FROM (
         SELECT P.IBESTicker,
                P.EstPermID,
                P.Code,
                P.PointDate,
                FIRST_VALUE(P.Mean) OVER (PARTITION BY P.Code,P.MGRP ORDER BY P.PointDate) MEAN,
                FIRST_VALUE(P.RecCount) OVER (PARTITION BY P.Code,P.RGRP ORDER BY P.PointDate) RECCOUNT,
                FIRST_VALUE(P.Up4Wk) OVER (PARTITION BY P.Code,P.UGRP ORDER BY P.PointDate) UP4WK,
                FIRST_VALUE(P.Down4Wk) OVER (PARTITION BY P.Code,P.DGRP ORDER BY P.PointDate) DOWN4WK
         FROM (
                  SELECT I.IBESTicker,
                         I.EstPermID,
                         A.Code,
                         A.PointDate,
                         A.Mean,
                         COUNT(A.Mean) OVER (PARTITION BY A.Code ORDER BY A.PointDate) MGRP,
                         A.RecCount,
                         COUNT(A.RecCount) OVER (PARTITION BY A.Code ORDER BY A.PointDate) RGRP,
                         A.Up4Wk,
                         COUNT(A.Up4Wk) OVER (PARTITION BY A.Code ORDER BY A.PointDate) UGRP,
                         A.Down4Wk,
                         COUNT(A.Down4Wk) OVER (PARTITION BY A.Code ORDER BY A.PointDate) DGRP
                  FROM IBESPITSumRec A
                  JOIN IBESPITInfo I ON A.Code = I.Code
                  WHERE 1 = 1 AND I.IBESTicker = @IBESTICKER
              ) P
     ) PIT

ORDER BY PIT.Code, PIT.PointDate DESC;

--Additional Example
SELECT *,
       CASE
           WHEN pit.Mean = 0
               THEN 'NO OPINION'
           WHEN pit.Mean > 0 AND pit.Mean <= 1.5
               THEN 'STRONG BUY'
           WHEN pit.Mean > 1.5 AND pit.Mean <= 2.5
               THEN 'BUY'
           WHEN pit.Mean > 2.5 AND pit.Mean <= 3.5
               THEN 'HOLD'
           WHEN pit.Mean > 3.5 AND pit.Mean <= 4.5
               THEN 'UNDERPERFORM'
           WHEN pit.Mean > 4.5
               THEN 'SELL'
       END AS IBESTEXT
FROM (
         SELECT rec.IBESTicker,
                rec.EstPermID,
                rec.Code,
                rec.PointDate,
                FIRST_VALUE(rec.Mean) OVER (PARTITION BY rec.Code,rec.MGRP ORDER BY rec.PointDate) Mean,
                FIRST_VALUE(rec.RecCount) OVER (PARTITION BY rec.Code,rec.RGRP ORDER BY rec.PointDate) RecCount,
                FIRST_VALUE(rec.Up4Wk) OVER (PARTITION BY rec.Code,rec.UGRP ORDER BY rec.PointDate) Up4Wk,
                FIRST_VALUE(rec.Down4Wk) OVER (PARTITION BY rec.Code,rec.DGRP ORDER BY rec.PointDate) Down4Wk
         FROM (
                  SELECT pinfo.IBESTicker,
                         pinfo.EstPermID,
                         srec.Code,
                         srec.PointDate,
                         srec.Mean,
                         COUNT(srec.Mean) OVER (PARTITION BY srec.Code ORDER BY srec.PointDate) MGRP,
                         srec.RecCount,
                         COUNT(srec.RecCount) OVER (PARTITION BY srec.Code ORDER BY srec.PointDate) RGRP,
                         srec.Up4Wk,
                         COUNT(srec.Up4Wk) OVER (PARTITION BY srec.Code ORDER BY srec.PointDate) UGRP,
                         srec.Down4Wk,
                         COUNT(srec.Down4Wk) OVER (PARTITION BY srec.Code ORDER BY srec.PointDate) DGRP
                  FROM IBESPITSumRec srec
                  JOIN IBESPITInfo pinfo ON srec.Code = pinfo.Code
                  WHERE pinfo.IBESTicker = 'AMZN'
              ) rec
     ) pit
ORDER BY pit.Code, pit.PointDate DESC