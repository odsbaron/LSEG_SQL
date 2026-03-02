/*
      I/B/E/S PIT ACTUAL
      --------------------------------------------
      THIS QUERY RETURNS I/B/E/S PIT ACUTAL DATA FOR A GIVEN IBESTICKER
      
      MAINTENANCE LOG
      DATE              DEVELOPER               ACTION            NOTES
      ------------------------------------------------------------------------------
      04/2023           YANTING YU		         CREATED
      05/2023           Andrew Jacobs          Add additional example

	  NOTE: IN IBES PIT, FIELDS WHERE THE VALUES HAD NOT CHANGED COMPARED WITH PREVIOUS ARE SHOWING AS NULL.
	  IN THIS QUERY, WE�VE ADDED THE LOGIC TO CARRY FORWARD VALUES WHEN THEY ARE UNCHANGED.

*/

DECLARE @IBESTICKER AS varchar(10)
SET @IBESTICKER = 'AAPL'

DECLARE @ACTTYPE AS tinyint
SET @ACTTYPE = '1'

DECLARE @PERENDDT AS date
SET @PERENDDT = '2022-09-30'

DECLARE @PERTYPE AS int
SET @PERTYPE = 1 --(1: ANNUAL, 2: QUARTERLY, 3: SEMI-ANNUAL, 4: TTM )

DECLARE @MEASURE AS smallint
SET @MEASURE = 8

SELECT PA.IBESTicker,
       PA.EstPermID,
       PA.Code,
       PA.ActType,
       B.Description AS ACTUALTYPE,
       PA.Measure,
       B1.Description AS MEASURECODE,
       B11.Description AS MEASUREDESC,
       PA.PerType,
       B2.Description AS PERIODTYPE,
       PA.PerEndDate,
       PA.ActivationDate,
       PA.PointDate,
       FIRST_VALUE(PA.Value)
                   OVER (PARTITION BY PA.Code, PA.ActType, PA.Measure, PA.PerType, PA.PerEndDate, PA.ActivationDate, PA.VAGRP ORDER BY PA.PointDate) VALUE,
       FIRST_VALUE(PA.Currency)
                   OVER (PARTITION BY PA.Code, PA.ActType, PA.Measure, PA.PerType, PA.PerEndDate, PA.ActivationDate, PA.CUGRP ORDER BY PA.PointDate) CURRENCY,
       FIRST_VALUE(PA.AnnounceDate)
                   OVER (PARTITION BY PA.Code, PA.ActType, PA.Measure, PA.PerType, PA.PerEndDate, PA.ActivationDate, PA.ADGRP ORDER BY PA.PointDate) ANNOUNCEDATE,
       FIRST_VALUE(PA.AnnounceTime)
                   OVER (PARTITION BY PA.Code, PA.ActType, PA.Measure, PA.PerType, PA.PerEndDate, PA.ActivationDate, PA.ATGRP ORDER BY PA.PointDate) ANNOUNCETIME

FROM (
         SELECT I.IBESTicker,
                I.EstPermID,
                A.Code,
                A.ActType,
                A.Measure,
                A.PerType,
                A.PerEndDate,
                A.ActivationDate,
                A.PointDate,
                A.Value,
                COUNT(A.Value)
                      OVER (PARTITION BY A.Code, A.ActType, A.Measure, A.PerType, A.PerEndDate, A.ActivationDate ORDER BY A.PointDate) VAGRP,
                A.Currency,
                COUNT(A.Currency)
                      OVER (PARTITION BY A.Code, A.ActType, A.Measure, A.PerType, A.PerEndDate, A.ActivationDate ORDER BY A.PointDate) CUGRP,
                A.AnnounceDate,
                COUNT(A.AnnounceDate)
                      OVER (PARTITION BY A.Code, A.ActType, A.Measure, A.PerType, A.PerEndDate, A.ActivationDate ORDER BY A.PointDate) ADGRP,
                A.AnnounceTime,
                COUNT(A.AnnounceTime)
                      OVER (PARTITION BY A.Code, A.ActType, A.Measure, A.PerType, A.PerEndDate, A.ActivationDate ORDER BY A.PointDate) ATGRP
         FROM IBESPITAct A
         JOIN IBESPITInfo I ON A.Code = I.Code
         WHERE 1 = 1 AND I.IBESTicker = @IBESTICKER
           --AND A.PERENDDATE = @PERENDDT
           AND A.PerType = @PERTYPE AND A.Measure = @MEASURE AND A.ActType = @ACTTYPE
     ) PA

LEFT JOIN IBESPITCode B ON PA.ActType = B.Code AND B.CodeType = 5
LEFT JOIN IBESPITCode B1 ON PA.Measure = B1.Code AND B1.CodeType = 2
LEFT JOIN IBESPITDesc B11 ON B1.Description = B11.Code AND B11.CodeType = 1
LEFT JOIN IBESPITCode B2 ON PA.PerType = B2.Code AND B2.CodeType = 1

ORDER BY PA.Code, PA.PerEndDate DESC, PA.Measure, PA.PerType, PA.PointDate DESC;

--Additional Example
SELECT pit.IBESTicker,
       pit.EstPermID,
       pit.Code,
       pit.PerEndDate,
       pit.ActivationDate,
       pit.PointDate,
       pit.PerType,
       per.Description PeriodType,
       pit.Measure,
       msr.MeasureName,
       FIRST_VALUE(pit.Value)
                   OVER (PARTITION BY pit.Code, pit.ActType, pit.Measure, pit.PerType, pit.PerEndDate, pit.ActivationDate, pit.VAGRP ORDER BY pit.PointDate) Value,
       FIRST_VALUE(pit.Currency)
                   OVER (PARTITION BY pit.Code, pit.ActType, pit.Measure, pit.PerType, pit.PerEndDate, pit.ActivationDate, pit.CUGRP ORDER BY pit.PointDate) Currency,
       FIRST_VALUE(pit.AnnounceDate)
                   OVER (PARTITION BY pit.Code, pit.ActType, pit.Measure, pit.PerType, pit.PerEndDate, pit.ActivationDate, pit.ADGRP ORDER BY pit.PointDate) AnnounceDate,
       FIRST_VALUE(pit.AnnounceTime)
                   OVER (PARTITION BY pit.Code, pit.ActType, pit.Measure, pit.PerType, pit.PerEndDate, pit.ActivationDate, pit.ATGRP ORDER BY pit.PointDate) AnnounceTime,
       pit.ActType,
       act.Description AS ActualTypeDesc
FROM (
            SELECT pinfo.IBESTicker,
                   pinfo.EstPermID,
                   pact.Code,
                   pact.ActType,
                   pact.Measure,
                   pact.PerType,
                   pact.PerEndDate,
                   pact.ActivationDate,
                   pact.PointDate,
                   pact.Value,
                   COUNT(pact.Value)
                         OVER (PARTITION BY pact.Code, pact.ActType, pact.Measure, pact.PerType, pact.PerEndDate, pact.ActivationDate ORDER BY pact.PointDate) VAGRP,
                   pact.Currency,
                   COUNT(pact.Currency)
                         OVER (PARTITION BY pact.Code, pact.ActType, pact.Measure, pact.PerType, pact.PerEndDate, pact.ActivationDate ORDER BY pact.PointDate) CUGRP,
                   CAST(pact.AnnounceDate AS datetime) AnnounceDate,
                   COUNT(pact.AnnounceDate)
                         OVER (PARTITION BY pact.Code, pact.ActType, pact.Measure, pact.PerType, pact.PerEndDate, pact.ActivationDate ORDER BY pact.PointDate) ADGRP,
                   CAST(pact.AnnounceTime AS datetime) AnnounceTime,
                   COUNT(pact.AnnounceTime)
                         OVER (PARTITION BY pact.Code, pact.ActType, pact.Measure, pact.PerType, pact.PerEndDate, pact.ActivationDate ORDER BY pact.PointDate) ATGRP
            FROM IBESPITAct pact
            JOIN IBESPITInfo pinfo ON pact.Code = pinfo.Code
            WHERE pinfo.IBESTicker = 'NTIQ'--NetiQ Corp
              AND pact.PerType = 2 -- Quarterly
              AND Measure = 13 -- Sales
              AND pact.PerEndDate = '2004-09-30'
     ) pit
JOIN (
            SELECT ic.Code Measure, ic.Description MeasureCode, id.Description MeasureName
            FROM IBESPITCode ic
            JOIN IBESPITDesc id ON id.Code = ic.Description AND id.CodeType = 1
            WHERE ic.CodeType = 2
     ) msr ON msr.Measure = pit.Measure
JOIN IBESPITCode act ON pit.ActType = act.Code AND act.CodeType = 5 --Actual Type
JOIN IBESPITCode per ON per.Code = pit.PerType AND per.CodeType = 1 -- PerType
ORDER BY pit.Code, pit.ActType, pit.Measure, pit.PerType, pit.PerEndDate, pit.ActivationDate, pit.PointDate