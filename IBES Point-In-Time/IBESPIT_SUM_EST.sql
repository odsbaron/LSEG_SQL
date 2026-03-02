/*
      I/B/E/S PIT DETAILED ESTIMATES
      --------------------------------------------
      THIS QUERY RETURNS I/B/E/S PIT SUMMARY ESTIMATES DATA FOR A GIVEN IBESTICKER
      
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

DECLARE @PERENDDT AS date
SET @PERENDDT = '2023-06-30'

DECLARE @PERTYPE AS int
SET @PERTYPE = 2 --(1: ANNUAL, 2: QUARTERLY, 3: SEMI-ANNUAL, 4: TTM )

DECLARE @MEASURE AS smallint
SET @MEASURE = 8

SELECT PIT.IBESTicker,
       PIT.EstPermID,
       PIT.Code,
       PIT.Measure,
       PIT.MEASURECODE,
       PIT.PERIODTYPE,
       B.Description AS FORECASTPERIOD,
       PIT.PerEndDate,
       PIT.PointDate,
       PIT.MEAN,
       PIT.ESTCOUNT,
       PIT.MEDIAN,
       PIT.STDDEV,
       PIT.HIGH,
       PIT.LOW,
       PIT.UP1MON,
       PIT.DOWN1WK,
       PIT.UP4WK,
       PIT.DOWN4WK,
       PIT.UP1MON,
       PIT.DOWN1MON,
       PIT.FLASHMEAN,
       PIT.FLASHCOUNT,
       PIT.FLASHSTDDEV,
       PIT.COMPANYCURRENCY
FROM (
         SELECT PA.IBESTicker,
                PA.EstPermID,
                PA.Code,
                PA.Measure,
                B1.Description AS MEASURECODE,
                B11.Description AS MEASUREDESC,
                PA.PerType,
                B2.Description AS PERIODTYPE,
                PA.PerEndDate,
                PA.PointDate,
                FIRST_VALUE(PA.Mean)
                            OVER (PARTITION BY PA.Code,PA.Measure, PA.PerType, PA.PerEndDate, PA.MGRP ORDER BY PA.PointDate) MEAN,
                FIRST_VALUE(PA.EstCount)
                            OVER (PARTITION BY PA.Code,PA.Measure, PA.PerType, PA.PerEndDate, PA.EGRP ORDER BY PA.PointDate) ESTCOUNT,
                FIRST_VALUE(PA.Median)
                            OVER (PARTITION BY PA.Code,PA.Measure, PA.PerType, PA.PerEndDate, PA.IGRP ORDER BY PA.PointDate) MEDIAN,
                FIRST_VALUE(PA.StdDev)
                            OVER (PARTITION BY PA.Code,PA.Measure, PA.PerType, PA.PerEndDate, PA.SGRP ORDER BY PA.PointDate) STDDEV,
                FIRST_VALUE(PA.High)
                            OVER (PARTITION BY PA.Code,PA.Measure, PA.PerType, PA.PerEndDate, PA.HGRP ORDER BY PA.PointDate) HIGH,
                FIRST_VALUE(PA.Low)
                            OVER (PARTITION BY PA.Code,PA.Measure, PA.PerType, PA.PerEndDate, PA.LGRP ORDER BY PA.PointDate) LOW,
                FIRST_VALUE(PA.Up1Wk)
                            OVER (PARTITION BY PA.Code,PA.Measure, PA.PerType, PA.PerEndDate, PA.U1GRP ORDER BY PA.PointDate) UP1WK,
                FIRST_VALUE(PA.Down1Wk)
                            OVER (PARTITION BY PA.Code,PA.Measure, PA.PerType, PA.PerEndDate, PA.D1GRP ORDER BY PA.PointDate) DOWN1WK,
                FIRST_VALUE(PA.Up4Wk)
                            OVER (PARTITION BY PA.Code,PA.Measure, PA.PerType, PA.PerEndDate, PA.U4GRP ORDER BY PA.PointDate) UP4WK,
                FIRST_VALUE(PA.Down4Wk)
                            OVER (PARTITION BY PA.Code,PA.Measure, PA.PerType, PA.PerEndDate, PA.D4GRP ORDER BY PA.PointDate) DOWN4WK,
                FIRST_VALUE(PA.Up1Mon)
                            OVER (PARTITION BY PA.Code,PA.Measure, PA.PerType, PA.PerEndDate, PA.U1MGRP ORDER BY PA.PointDate) UP1MON,
                FIRST_VALUE(PA.Down1Mon)
                            OVER (PARTITION BY PA.Code,PA.Measure, PA.PerType, PA.PerEndDate, PA.D1MGRP ORDER BY PA.PointDate) DOWN1MON,
                FIRST_VALUE(PA.FlashMean)
                            OVER (PARTITION BY PA.Code,PA.Measure, PA.PerType, PA.PerEndDate, PA.FMGRP ORDER BY PA.PointDate) FLASHMEAN,
                FIRST_VALUE(PA.FlashCount)
                            OVER (PARTITION BY PA.Code,PA.Measure, PA.PerType, PA.PerEndDate, PA.FCGRP ORDER BY PA.PointDate) FLASHCOUNT,
                FIRST_VALUE(PA.FlashStdDev)
                            OVER (PARTITION BY PA.Code,PA.Measure, PA.PerType, PA.PerEndDate, PA.FSGRP ORDER BY PA.PointDate) FLASHSTDDEV,
                FIRST_VALUE(PA.ForecastPer)
                            OVER (PARTITION BY PA.Code,PA.Measure, PA.PerType, PA.PerEndDate, PA.FPGRP ORDER BY PA.PointDate) FORECASTPER,
                FIRST_VALUE(PA.CompanyCurrency)
                            OVER (PARTITION BY PA.Code,PA.Measure, PA.PerType, PA.PerEndDate, PA.CGRP ORDER BY PA.PointDate) COMPANYCURRENCY
         FROM (
                  SELECT I.IBESTicker,
                         I.EstPermID,
                         A.Code,
                         A.Measure,
                         A.PerType,
                         A.PerEndDate,
                         A.PointDate,
                         A.Mean,
                         COUNT(A.Mean)
                               OVER (PARTITION BY A.Code, A.Measure, A.PerType, A.PerEndDate ORDER BY A.PointDate) MGRP,
                         A.EstCount,
                         COUNT(A.EstCount)
                               OVER (PARTITION BY A.Code, A.Measure, A.PerType, A.PerEndDate ORDER BY A.PointDate) EGRP,
                         A.Median,
                         COUNT(A.Median)
                               OVER (PARTITION BY A.Code, A.Measure, A.PerType, A.PerEndDate ORDER BY A.PointDate) IGRP,
                         A.StdDev,
                         COUNT(A.StdDev)
                               OVER (PARTITION BY A.Code, A.Measure, A.PerType, A.PerEndDate ORDER BY A.PointDate) SGRP,
                         A.High,
                         COUNT(A.High)
                               OVER (PARTITION BY A.Code, A.Measure, A.PerType, A.PerEndDate ORDER BY A.PointDate) HGRP,
                         A.Low,
                         COUNT(A.Low)
                               OVER (PARTITION BY A.Code, A.Measure, A.PerType, A.PerEndDate ORDER BY A.PointDate) LGRP,
                         A.Up1Wk,
                         COUNT(A.Up1Wk)
                               OVER (PARTITION BY A.Code, A.Measure, A.PerType, A.PerEndDate ORDER BY A.PointDate) U1GRP,
                         A.Down1Wk,
                         COUNT(A.Down1Wk)
                               OVER (PARTITION BY A.Code, A.Measure, A.PerType, A.PerEndDate ORDER BY A.PointDate) D1GRP,
                         A.Up4Wk,
                         COUNT(A.Up4Wk)
                               OVER (PARTITION BY A.Code, A.Measure, A.PerType, A.PerEndDate ORDER BY A.PointDate) U4GRP,
                         A.Down4Wk,
                         COUNT(A.Down4Wk)
                               OVER (PARTITION BY A.Code, A.Measure, A.PerType, A.PerEndDate ORDER BY A.PointDate) D4GRP,
                         A.Up1Mon,
                         COUNT(A.Up1Mon)
                               OVER (PARTITION BY A.Code, A.Measure, A.PerType, A.PerEndDate ORDER BY A.PointDate) U1MGRP,
                         A.Down1Mon,
                         COUNT(A.Down1Mon)
                               OVER (PARTITION BY A.Code, A.Measure, A.PerType, A.PerEndDate ORDER BY A.PointDate) D1MGRP,
                         A.FlashMean,
                         COUNT(A.FlashMean)
                               OVER (PARTITION BY A.Code, A.Measure, A.PerType, A.PerEndDate ORDER BY A.PointDate) FMGRP,
                         A.FlashCount,
                         COUNT(A.FlashCount)
                               OVER (PARTITION BY A.Code, A.Measure, A.PerType, A.PerEndDate ORDER BY A.PointDate) FCGRP,
                         A.FlashStdDev,
                         COUNT(A.FlashStdDev)
                               OVER (PARTITION BY A.Code, A.Measure, A.PerType, A.PerEndDate ORDER BY A.PointDate) FSGRP,
                         A.ForecastPer,
                         COUNT(A.ForecastPer)
                               OVER (PARTITION BY A.Code, A.Measure, A.PerType, A.PerEndDate ORDER BY A.PointDate) FPGRP,
                         A.CompanyCurrency,
                         COUNT(A.CompanyCurrency)
                               OVER (PARTITION BY A.Code, A.Measure, A.PerType, A.PerEndDate ORDER BY A.PointDate) CGRP
                  FROM IBESPITSumEst A
                  JOIN IBESPITInfo I ON A.Code = I.Code
                  WHERE 1 = 1 AND I.IBESTicker = @IBESTICKER AND A.PerEndDate = @PERENDDT AND A.PerType = @PERTYPE
                    AND A.Measure = @MEASURE
              ) PA
         LEFT JOIN IBESPITCode B1 ON PA.Measure = B1.Code AND B1.CodeType = 2
         LEFT JOIN IBESPITDesc B11 ON B1.Description = B11.Code AND B11.CodeType = 1
         LEFT JOIN IBESPITCode B2 ON PA.PerType = B2.Code AND B2.CodeType = 1
     ) PIT
LEFT JOIN IBESPITDesc B ON PIT.FORECASTPER = B.Code AND B.CodeType = 4

ORDER BY PIT.Code, PIT.Measure, PIT.PerType, PIT.PerEndDate DESC, PIT.PointDate DESC;

--Additional Example
SELECT smry.IBESTicker,
       smry.EstPermID,
       smry.Code,
       smry.Measure,
       smry.MeasureName,
       smry.PerType,
       smry.ForecastPer,
       fcst.ForecastPeriod,
       smry.PointDate,
       smry.PerEndDate,
       smry.CompanyCurrency,
       smry.EstCount,
       smry.Mean,
       smry.Median,
       smry.StdDev,
       smry.High,
       smry.Low,
       smry.Up4Wk,
       smry.Down4Wk,
       smry.FlashMean,
       smry.FlashCount,
       smry.FlashStdDev
FROM (
            SELECT pit.IBESTicker,
                   pit.EstPermID,
                   pit.Code,
                   pit.Measure,
                   pit.MeasureName,
                   pit.PerType,
                   FIRST_VALUE(pit.ForecastPer)
                               OVER (PARTITION BY pit.Code,pit.Measure, pit.PerType, pit.PerEndDate,pit.FcstGrp ORDER BY pit.PointDate) ForecastPer,
                   pit.PointDate,
                   pit.PerEndDate,
                   FIRST_VALUE(pit.CompanyCurrency)
                               OVER (PARTITION BY pit.Code,pit.Measure, pit.PerType, pit.PerEndDate, pit.CurrGrp ORDER BY pit.PointDate) CompanyCurrency,
                   FIRST_VALUE(pit.EstCount)
                               OVER (PARTITION BY pit.Code,pit.Measure, pit.PerType, pit.PerEndDate,pit.EstcntGrp ORDER BY pit.PointDate) EstCount,
                   FIRST_VALUE(pit.Mean)
                               OVER (PARTITION BY pit.Code,pit.Measure, pit.PerType, pit.PerEndDate,pit.MnGrp ORDER BY pit.PointDate) Mean,
                   FIRST_VALUE(pit.Median)
                               OVER (PARTITION BY pit.Code,pit.Measure, pit.PerType, pit.PerEndDate,pit.MedGrp ORDER BY pit.PointDate) Median,
                   FIRST_VALUE(pit.StdDev)
                               OVER (PARTITION BY pit.Code,pit.Measure, pit.PerType, pit.PerEndDate,pit.StdGrp ORDER BY pit.PointDate) StdDev,
                   FIRST_VALUE(pit.High)
                               OVER (PARTITION BY pit.Code,pit.Measure, pit.PerType, pit.PerEndDate,pit.HighGrp ORDER BY pit.PointDate) High,
                   FIRST_VALUE(pit.Low)
                               OVER (PARTITION BY pit.Code,pit.Measure, pit.PerType, pit.PerEndDate,pit.LowGrp ORDER BY pit.PointDate) Low,
                   FIRST_VALUE(pit.Up4Wk)
                               OVER (PARTITION BY pit.Code,pit.Measure, pit.PerType, pit.PerEndDate,pit.UpGrp ORDER BY pit.PointDate) Up4Wk,
                   FIRST_VALUE(pit.Down4Wk)
                               OVER (PARTITION BY pit.Code,pit.Measure, pit.PerType, pit.PerEndDate,pit.DwnGrp ORDER BY pit.PointDate) Down4Wk,
                   FIRST_VALUE(pit.FlashMean)
                               OVER (PARTITION BY pit.Code,pit.Measure, pit.PerType, pit.PerEndDate,pit.flshmnGrp ORDER BY pit.PointDate) FlashMean,
                   FIRST_VALUE(pit.FlashCount)
                               OVER (PARTITION BY pit.Code,pit.Measure, pit.PerType, pit.PerEndDate,pit.flshcntGrp ORDER BY pit.PointDate) FlashCount,
                   FIRST_VALUE(pit.FlashStdDev)
                               OVER (PARTITION BY pit.Code,pit.Measure, pit.PerType, pit.PerEndDate,pit.flshstdGrp ORDER BY pit.PointDate) FlashStdDev
            FROM (
                        SELECT pinfo.IBESTicker,
                               pinfo.EstPermID,
                               psest.Code,
                               psest.Measure,
                               msr.MeasureName,
                               psest.PerType,
                               psest.ForecastPer,
                               COUNT(psest.ForecastPer)
                                     OVER ( PARTITION BY psest.Code, psest.Measure,psest.PerType, psest.PerEndDate ORDER BY psest.PointDate) FcstGrp,
                               psest.PerEndDate,
                               psest.PointDate,
                               psest.CompanyCurrency,
                               COUNT(psest.CompanyCurrency)
                                     OVER ( PARTITION BY psest.Code, psest.Measure,psest.PerType, psest.PerEndDate ORDER BY psest.PointDate) CurrGrp,
                               psest.EstCount,
                               COUNT(psest.EstCount)
                                     OVER ( PARTITION BY psest.Code, psest.Measure,psest.PerType, psest.PerEndDate ORDER BY psest.PointDate) EstcntGrp,
                               psest.Mean,
                               COUNT(psest.Mean)
                                     OVER ( PARTITION BY psest.Code, psest.Measure,psest.PerType, psest.PerEndDate ORDER BY psest.PointDate) MnGrp,
                               psest.Median,
                               COUNT(psest.Median)
                                     OVER ( PARTITION BY psest.Code, psest.Measure,psest.PerType, psest.PerEndDate ORDER BY psest.PointDate) MedGrp,
                               psest.StdDev,
                               COUNT(psest.StdDev)
                                     OVER ( PARTITION BY psest.Code, psest.Measure,psest.PerType, psest.PerEndDate ORDER BY psest.PointDate) StdGrp,
                               psest.High,
                               COUNT(psest.High)
                                     OVER ( PARTITION BY psest.Code, psest.Measure,psest.PerType, psest.PerEndDate ORDER BY psest.PointDate) HighGrp,
                               psest.Low,
                               COUNT(psest.Low)
                                     OVER ( PARTITION BY psest.Code, psest.Measure,psest.PerType, psest.PerEndDate ORDER BY psest.PointDate) LowGrp,
                               psest.Up4Wk,
                               COUNT(psest.Up4Wk)
                                     OVER ( PARTITION BY psest.Code, psest.Measure,psest.PerType, psest.PerEndDate ORDER BY psest.PointDate) UpGrp,
                               psest.Down4Wk,
                               COUNT(psest.Down4Wk)
                                     OVER ( PARTITION BY psest.Code, psest.Measure,psest.PerType, psest.PerEndDate ORDER BY psest.PointDate) DwnGrp,
                               psest.FlashMean,
                               COUNT(psest.FlashMean)
                                     OVER ( PARTITION BY psest.Code, psest.Measure,psest.PerType, psest.PerEndDate ORDER BY psest.PointDate) flshmnGrp,
                               psest.FlashCount,
                               COUNT(psest.FlashCount)
                                     OVER ( PARTITION BY psest.Code, psest.Measure,psest.PerType, psest.PerEndDate ORDER BY psest.PointDate) flshcntGrp,
                               psest.FlashStdDev,
                               COUNT(psest.FlashStdDev)
                                     OVER ( PARTITION BY psest.Code, psest.Measure,psest.PerType, psest.PerEndDate ORDER BY psest.PointDate) flshstdGrp
                        FROM IBESPITSumEst psest
                        JOIN IBESPITInfo pinfo ON pinfo.Code = psest.Code
                        LEFT JOIN ( --Measure details
                                         SELECT ic.Code Measure, ic.Description MeasureCode, id.Description MeasureName
                                         FROM IBESPITCode ic
                                         JOIN IBESPITDesc id ON id.Code = ic.Description AND id.CodeType = 1
                                         WHERE ic.CodeType = 2
                                  ) msr ON msr.Measure = psest.Measure
                        WHERE pinfo.IBESTicker = '@L1E' AND psest.Measure = 8 AND psest.PerType = 3 --Semi Annual
                 ) pit
     ) smry
LEFT JOIN ( -- Forecase details
                 SELECT ic.Code ForecastPer, d.Code ForecastCode, d.Description ForecastPeriod
                 FROM IBESPITCode ic
                 JOIN IBESPITDesc d ON d.Code = ic.Description AND d.CodeType = 4
                 WHERE ic.CodeType = 7
          ) fcst ON fcst.ForecastCode = smry.ForecastPer
ORDER BY Code, Measure, PerType, PerEndDate, PointDate