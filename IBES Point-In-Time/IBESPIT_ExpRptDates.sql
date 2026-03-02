/*
      I/B/E/S PIT Expected Report Dates
      -----------------------------------------------------------------
      THIS QUERY RETURNS I/B/E/S PIT Expected Report Dates

      MAINTENANCE LOG
      DATE              DEVELOPER               ACTION            NOTES
      ------------------------------------------------------------------------------
      04/2023           Andrew Jacobs		   CREATED


*/

SELECT rpt.IBESTicker,
       rpt.EstPermID,
       rpt.Code,
       rpt.PerType,
       rpt.PeriodType,
       rpt.PerEndDate,
       rpt.PointDate,
       rpt.ExpRptDate + rpt.ExpRptTime2 ExpRptDateTime
FROM (
         SELECT pit.IBESTicker,
                pit.EstPermID,
                pit.Code,
                pit.PerType,
                pit.PeriodType,
                pit.PerEndDate,
                pit.PointDate,
                CAST(FIRST_VALUE(pit.ExpRptDate)
                                 OVER (PARTITION BY pit.Code,pit.PerType,pit.PerEndDate, pit.dtgrp ORDER BY pit.PointDate) AS datetime) ExpRptDate,
                COALESCE(FIRST_VALUE(pit.ExpRptTime)
                                     OVER (PARTITION BY pit.Code,pit.PerType,pit.PerEndDate, pit.tmgrp ORDER BY pit.PointDate),
                         CAST(0 AS datetime)) ExpRptTime2
         FROM (
                  SELECT pinfo.IBESTicker,
                         pinfo.EstPermID,
                         perpt.Code,
                         perpt.PerType,
                         per.Description PeriodType,
                         perpt.PerEndDate,
                         perpt.PointDate,
                         perpt.ExpRptDate,
                         COUNT(perpt.ExpRptDate)
                               OVER (PARTITION BY perpt.Code,perpt.PerType,perpt.PerEndDate ORDER BY perpt.PointDate) dtgrp,
                         perpt.ExpRptTime,
                         COUNT(perpt.ExpRptTime)
                               OVER (PARTITION BY perpt.Code,perpt.PerType,perpt.PerEndDate ORDER BY perpt.PointDate) tmgrp
                  FROM IBESPITExpRptDate perpt
                  JOIN IBESPITInfo pinfo ON pinfo.Code = perpt.Code
                  JOIN IBESPITCode per ON per.Code = perpt.PerType AND per.CodeType = 1 -- PerType
                  WHERE pinfo.IBESTicker = 'ELY' -- Topgolf Callaway Brands Corp
                    AND YEAR(perpt.PerEndDate) = 2021
              ) pit
     ) rpt
ORDER BY Code, PerType, PerEndDate, PointDate