/*
      I/B/E/S PIT SUMMARY PRICE TARGET
      --------------------------------------------
      THIS QUERY RETURNS I/B/E/S PIT SUMMARY PRICE TARGET DATA FOR A GIVEN IBESTICKER
      
      MAINTENANCE LOG
      DATE              DEVELOPER               ACTION            NOTES
      ------------------------------------------------------------------------------
      04/2023           YANTING YU			   CREATED
      05/2023           Andrew Jacobs          Add additional example
	  
	  NOTE: IN IBES PIT, FIELDS WHERE THE VALUES HAD NOT CHANGED COMPARED WITH PREVIOUS ARE SHOWING AS NULL.
	  IN THIS QUERY, WE�VE ADDED THE LOGIC TO CARRY FORWARD VALUES WHEN THEY ARE UNCHANGED.

*/

DECLARE @IBESTICKER AS varchar(10)
SET @IBESTICKER = 'AAPL'

SELECT P.IBESTicker,
       P.EstPermID,
       P.Code,
       P.PointDate,
       FIRST_VALUE(P.Mean) OVER (PARTITION BY P.Code,P.MGRP ORDER BY P.PointDate) MEAN,
       FIRST_VALUE(P.PtgCount) OVER (PARTITION BY P.Code,P.PGRP ORDER BY P.PointDate) PTGCOUNT,
       FIRST_VALUE(P.Median) OVER (PARTITION BY P.Code,P.IGRP ORDER BY P.PointDate) MEDIAN,
       FIRST_VALUE(P.StdDev) OVER (PARTITION BY P.Code,P.SGRP ORDER BY P.PointDate) STDDEV,
       FIRST_VALUE(P.High) OVER (PARTITION BY P.Code,P.HGRP ORDER BY P.PointDate) HIGH,
       FIRST_VALUE(P.Low) OVER (PARTITION BY P.Code,P.LGRP ORDER BY P.PointDate) LOW,
       FIRST_VALUE(P.Up4Wk) OVER (PARTITION BY P.Code,P.UGRP ORDER BY P.PointDate) UP4WK,
       FIRST_VALUE(P.Down4Wk) OVER (PARTITION BY P.Code,P.DGRP ORDER BY P.PointDate) DOWN4WK,
       FIRST_VALUE(P.CompanyCurrency) OVER (PARTITION BY P.Code,P.CGRP ORDER BY P.PointDate) COMPANYCURRENCY
FROM (
         SELECT I.IBESTicker,
                I.EstPermID,
                A.Code,
                A.PointDate,
                A.Mean,
                COUNT(A.Mean) OVER (PARTITION BY A.Code ORDER BY A.PointDate) MGRP,
                A.PtgCount,
                COUNT(A.PtgCount) OVER (PARTITION BY A.Code ORDER BY A.PointDate) PGRP,
                A.Median,
                COUNT(A.Median) OVER (PARTITION BY A.Code ORDER BY A.PointDate) IGRP,
                A.StdDev,
                COUNT(A.StdDev) OVER (PARTITION BY A.Code ORDER BY A.PointDate) SGRP,
                A.High,
                COUNT(A.High) OVER (PARTITION BY A.Code ORDER BY A.PointDate) HGRP,
                A.Low,
                COUNT(A.Low) OVER (PARTITION BY A.Code ORDER BY A.PointDate) LGRP,
                A.Up4Wk,
                COUNT(A.Up4Wk) OVER (PARTITION BY A.Code ORDER BY A.PointDate) UGRP,
                A.Down4Wk,
                COUNT(A.Down4Wk) OVER (PARTITION BY A.Code ORDER BY A.PointDate) DGRP,
                A.CompanyCurrency,
                COUNT(A.CompanyCurrency) OVER (PARTITION BY A.Code ORDER BY A.PointDate) CGRP
         FROM IBESPITSumPtg A
         JOIN IBESPITInfo I ON A.Code = I.Code
         WHERE 1 = 1 AND I.IBESTicker = @IBESTICKER
     ) P

ORDER BY P.Code, P.PointDate DESC;

--Additional Example
SELECT sumtgt.IBESTicker,
       sumtgt.EstPermID,
       sumtgt.Code,
       sumtgt.PointDate,
       FIRST_VALUE(sumtgt.Mean) OVER (PARTITION BY sumtgt.Code,sumtgt.MGRP ORDER BY sumtgt.PointDate) Mean,
       FIRST_VALUE(sumtgt.PtgCount) OVER (PARTITION BY sumtgt.Code,sumtgt.PGRP ORDER BY sumtgt.PointDate) PtgCount,
       FIRST_VALUE(sumtgt.Median) OVER (PARTITION BY sumtgt.Code,sumtgt.IGRP ORDER BY sumtgt.PointDate) Median,
       FIRST_VALUE(sumtgt.StdDev) OVER (PARTITION BY sumtgt.Code,sumtgt.SGRP ORDER BY sumtgt.PointDate) StdDev,
       FIRST_VALUE(sumtgt.High) OVER (PARTITION BY sumtgt.Code,sumtgt.HGRP ORDER BY sumtgt.PointDate) High,
       FIRST_VALUE(sumtgt.Low) OVER (PARTITION BY sumtgt.Code,sumtgt.LGRP ORDER BY sumtgt.PointDate) Low,
       FIRST_VALUE(sumtgt.Up4Wk) OVER (PARTITION BY sumtgt.Code,sumtgt.UGRP ORDER BY sumtgt.PointDate) Up4Wk,
       FIRST_VALUE(sumtgt.Down4Wk) OVER (PARTITION BY sumtgt.Code,sumtgt.DGRP ORDER BY sumtgt.PointDate) Down4Wk,
       FIRST_VALUE(sumtgt.CompanyCurrency)
                   OVER (PARTITION BY sumtgt.Code,sumtgt.CGRP ORDER BY sumtgt.PointDate) CompanyCurrency
FROM (
            SELECT pinfo.IBESTicker,
                   pinfo.EstPermID,
                   stgt.Code,
                   stgt.PointDate,
                   stgt.Mean,
                   COUNT(stgt.Mean) OVER (PARTITION BY stgt.Code ORDER BY stgt.PointDate) MGRP,
                   stgt.PtgCount,
                   COUNT(stgt.PtgCount) OVER (PARTITION BY stgt.Code ORDER BY stgt.PointDate) PGRP,
                   stgt.Median,
                   COUNT(stgt.Median) OVER (PARTITION BY stgt.Code ORDER BY stgt.PointDate) IGRP,
                   stgt.StdDev,
                   COUNT(stgt.StdDev) OVER (PARTITION BY stgt.Code ORDER BY stgt.PointDate) SGRP,
                   stgt.High,
                   COUNT(stgt.High) OVER (PARTITION BY stgt.Code ORDER BY stgt.PointDate) HGRP,
                   stgt.Low,
                   COUNT(stgt.Low) OVER (PARTITION BY stgt.Code ORDER BY stgt.PointDate) LGRP,
                   stgt.Up4Wk,
                   COUNT(stgt.Up4Wk) OVER (PARTITION BY stgt.Code ORDER BY stgt.PointDate) UGRP,
                   stgt.Down4Wk,
                   COUNT(stgt.Down4Wk) OVER (PARTITION BY stgt.Code ORDER BY stgt.PointDate) DGRP,
                   stgt.CompanyCurrency,
                   COUNT(stgt.CompanyCurrency) OVER (PARTITION BY stgt.Code ORDER BY stgt.PointDate) CGRP
            FROM IBESPITSumPtg stgt
            JOIN IBESPITInfo pinfo ON stgt.Code = pinfo.Code
            WHERE pinfo.IBESTicker = '@ADY' --ADIDAS
     ) sumtgt
ORDER BY Code, PointDate