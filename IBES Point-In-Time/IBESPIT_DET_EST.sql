/*
      I/B/E/S PIT DETAILED ESTIMATES
      --------------------------------------------
      THIS QUERY RETURNS I/B/E/S PIT DETAILED ESTIMATES DATA FOR A GIVEN IBESTICKER
      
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
SET @PERTYPE = 2 --(1: ANNUAL 2: QUARTERLY 3: SEMI-ANNUAL )

DECLARE @MEASURE AS smallint
SET @MEASURE = 8

DECLARE @BROKER AS int
SET @BROKER = 1545

DECLARE @FORECASTPER AS int
SET @FORECASTPER = 12 --QUARTER3

SELECT PIT.*, C.Description AS STATUSDESC, D.Description AS ACTIONFLAGDESC

FROM (
         SELECT PA.IBESTicker,
                PA.EstPermID,
                PA.Code,
                PA.BrokerCode,
                B.BrokerName,
                PA.Measure,
                B1.Description AS MEASURECODE,
                B11.Description AS MEASUREDESC,
                PA.PerType,
                B2.Description AS PERIODTYPE,
                PA.ForecastPer,
                B33.Description AS FORECASTPERIOD,
                PA.PerEndDate,
                PA.ActivationDate,
                PA.PointDate,
                FIRST_VALUE(PA.AnalystName)
                            OVER (PARTITION BY PA.Code, PA.BrokerCode,PA.Measure, PA.PerType, PA.PerEndDate,PA.ForecastPer, PA.ActivationDate, PA.AGRP ORDER BY PA.PointDate) ANALYSTNAME,
                FIRST_VALUE(PA.AnalystStartDate)
                            OVER (PARTITION BY PA.Code, PA.BrokerCode,PA.Measure, PA.PerType, PA.PerEndDate,PA.ForecastPer, PA.ActivationDate, PA.ASGRP ORDER BY PA.PointDate) ANALYSTSTARTDATE,
                FIRST_VALUE(PA.AnalystStartTime)
                            OVER (PARTITION BY PA.Code, PA.BrokerCode,PA.Measure, PA.PerType, PA.PerEndDate,PA.ForecastPer, PA.ActivationDate, PA.AIGRP ORDER BY PA.PointDate) ANALYSTSTARTTIME,
                FIRST_VALUE(PA.Value)
                            OVER (PARTITION BY PA.Code, PA.BrokerCode,PA.Measure, PA.PerType, PA.PerEndDate,PA.ForecastPer, PA.ActivationDate, PA.VGRP ORDER BY PA.PointDate) VALUE,
                FIRST_VALUE(PA.Currency)
                            OVER (PARTITION BY PA.Code, PA.BrokerCode,PA.Measure, PA.PerType, PA.PerEndDate,PA.ForecastPer, PA.ActivationDate, PA.CGRP ORDER BY PA.PointDate) CURRENCY,
                FIRST_VALUE(PA.CompanyCurrency)
                            OVER (PARTITION BY PA.Code, PA.BrokerCode,PA.Measure, PA.PerType, PA.PerEndDate,PA.ForecastPer, PA.ActivationDate, PA.CCGRP ORDER BY PA.PointDate) COMPANYCURRENCY,
                FIRST_VALUE(PA.AnnounceDate)
                            OVER (PARTITION BY PA.Code, PA.BrokerCode,PA.Measure, PA.PerType, PA.PerEndDate,PA.ForecastPer, PA.ActivationDate, PA.ADGRP ORDER BY PA.PointDate) ANNOUNCEDATE,
                FIRST_VALUE(PA.AnnounceTime)
                            OVER (PARTITION BY PA.Code, PA.BrokerCode,PA.Measure, PA.PerType, PA.PerEndDate,PA.ForecastPer, PA.ActivationDate, PA.ATGRP ORDER BY PA.PointDate) ANNOUNCETIME,
                FIRST_VALUE(PA.ReviewDate)
                            OVER (PARTITION BY PA.Code, PA.BrokerCode,PA.Measure, PA.PerType, PA.PerEndDate,PA.ForecastPer, PA.ActivationDate, PA.RDGRP ORDER BY PA.PointDate) REVIEWDATE,
                FIRST_VALUE(PA.ReviewTime)
                            OVER (PARTITION BY PA.Code, PA.BrokerCode,PA.Measure, PA.PerType, PA.PerEndDate,PA.ForecastPer, PA.ActivationDate, PA.RTGRP ORDER BY PA.PointDate) REVIEWTIME,
                FIRST_VALUE(PA.Excluded)
                            OVER (PARTITION BY PA.Code, PA.BrokerCode,PA.Measure, PA.PerType, PA.PerEndDate,PA.ForecastPer, PA.ActivationDate, PA.EXGRP ORDER BY PA.PointDate) EXCLUDED,
                FIRST_VALUE(PA.Consolidated)
                            OVER (PARTITION BY PA.Code, PA.BrokerCode,PA.Measure, PA.PerType, PA.PerEndDate,PA.ForecastPer, PA.ActivationDate, PA.COGRP ORDER BY PA.PointDate) CONSOLIDATED,
                FIRST_VALUE(PA.Status)
                            OVER (PARTITION BY PA.Code, PA.BrokerCode,PA.Measure, PA.PerType, PA.PerEndDate,PA.ForecastPer, PA.ActivationDate, PA.STGRP ORDER BY PA.PointDate) STATUS,
                FIRST_VALUE(PA.ActionFlag)
                            OVER (PARTITION BY PA.Code, PA.BrokerCode,PA.Measure, PA.PerType, PA.PerEndDate,PA.ForecastPer, PA.ActivationDate, PA.FLGRP ORDER BY PA.PointDate) ACTIONFLAG


         FROM (
                  SELECT I.IBESTicker,
                         I.EstPermID,
                         A.Code,
                         A.BrokerCode,
                         A.Measure,
                         A.PerType,
                         A.PerEndDate,
                         A.ForecastPer,
                         A.ActivationDate,
                         A.PointDate,
                         A.AnalystName,
                         COUNT(A.AnalystName)
                               OVER (PARTITION BY A.Code, A.BrokerCode,A.Measure, A.PerType, A.PerEndDate,A.ForecastPer, A.ActivationDate ORDER BY A.PointDate) AGRP,
                         A.AnalystStartDate,
                         COUNT(A.AnalystStartDate)
                               OVER (PARTITION BY A.Code, A.BrokerCode,A.Measure, A.PerType, A.PerEndDate,A.ForecastPer, A.ActivationDate ORDER BY A.PointDate) ASGRP,
                         A.AnalystStartTime,
                         COUNT(A.AnalystStartTime)
                               OVER (PARTITION BY A.Code, A.BrokerCode,A.Measure, A.PerType, A.PerEndDate,A.ForecastPer, A.ActivationDate ORDER BY A.PointDate) AIGRP,
                         A.Value,
                         COUNT(A.Value)
                               OVER (PARTITION BY A.Code, A.BrokerCode,A.Measure, A.PerType, A.PerEndDate,A.ForecastPer, A.ActivationDate ORDER BY A.PointDate) VGRP,
                         A.Currency,
                         COUNT(A.Currency)
                               OVER (PARTITION BY A.Code, A.BrokerCode,A.Measure, A.PerType, A.PerEndDate,A.ForecastPer, A.ActivationDate ORDER BY A.PointDate) CGRP,
                         A.CompanyCurrency,
                         COUNT(A.CompanyCurrency)
                               OVER (PARTITION BY A.Code, A.BrokerCode,A.Measure, A.PerType, A.PerEndDate,A.ForecastPer, A.ActivationDate ORDER BY A.PointDate) CCGRP,
                         A.AnnounceDate,
                         COUNT(A.AnnounceDate)
                               OVER (PARTITION BY A.Code, A.BrokerCode,A.Measure, A.PerType, A.PerEndDate,A.ForecastPer, A.ActivationDate ORDER BY A.PointDate) ADGRP,
                         A.AnnounceTime,
                         COUNT(A.AnnounceTime)
                               OVER (PARTITION BY A.Code, A.BrokerCode,A.Measure, A.PerType, A.PerEndDate,A.ForecastPer, A.ActivationDate ORDER BY A.PointDate) ATGRP,
                         A.ReviewDate,
                         COUNT(A.ReviewDate)
                               OVER (PARTITION BY A.Code, A.BrokerCode,A.Measure, A.PerType, A.PerEndDate,A.ForecastPer, A.ActivationDate ORDER BY A.PointDate) RDGRP,
                         A.ReviewTime,
                         COUNT(A.ReviewTime)
                               OVER (PARTITION BY A.Code, A.BrokerCode,A.Measure, A.PerType, A.PerEndDate,A.ForecastPer, A.ActivationDate ORDER BY A.PointDate) RTGRP,
                         A.Excluded,
                         COUNT(A.Excluded)
                               OVER (PARTITION BY A.Code, A.BrokerCode,A.Measure, A.PerType, A.PerEndDate,A.ForecastPer, A.ActivationDate ORDER BY A.PointDate) EXGRP,
                         A.Consolidated,
                         COUNT(A.Consolidated)
                               OVER (PARTITION BY A.Code, A.BrokerCode,A.Measure, A.PerType, A.PerEndDate,A.ForecastPer, A.ActivationDate ORDER BY A.PointDate) COGRP,
                         A.Status,
                         COUNT(A.Status)
                               OVER (PARTITION BY A.Code, A.BrokerCode,A.Measure, A.PerType, A.PerEndDate,A.ForecastPer, A.ActivationDate ORDER BY A.PointDate) STGRP,
                         A.ActionFlag,
                         COUNT(A.ActionFlag)
                               OVER (PARTITION BY A.Code, A.BrokerCode,A.Measure, A.PerType, A.PerEndDate,A.ForecastPer, A.ActivationDate ORDER BY A.PointDate) FLGRP

                  FROM IBESPITDetEst A
                  JOIN IBESPITInfo I ON A.Code = I.Code
                  WHERE 1 = 1 AND I.IBESTicker = @IBESTICKER AND A.PerEndDate = @PERENDDT AND A.PerType = @PERTYPE
                    AND A.Measure = @MEASURE AND A.BrokerCode = @BROKER
                  --AND A.FORECASTPER = @FORECASTPER
              ) PA

         LEFT JOIN IBESPITBrokerMap B ON PA.BrokerCode = B.BrokerCode
         LEFT JOIN IBESPITCode B1 ON PA.Measure = B1.Code AND B1.CodeType = 2
         LEFT JOIN IBESPITDesc B11 ON B1.Description = B11.Code AND B11.CodeType = 1
         LEFT JOIN IBESPITCode B2 ON PA.PerType = B2.Code AND B2.CodeType = 1
         LEFT JOIN IBESPITCode B3 ON PA.ForecastPer = B3.Code AND B3.CodeType = 7
         LEFT JOIN IBESPITDesc B33 ON B3.Description = B33.Code AND B33.CodeType = 4
     ) PIT

LEFT JOIN IBESPITDesc C ON C.Code = PIT.STATUS AND C.CodeType = 5
LEFT JOIN IBESPITCode D ON D.Code = PIT.ACTIONFLAG AND D.CodeType = 6

ORDER BY PIT.Code, PIT.PerType, PIT.Measure, PIT.PerEndDate DESC, PIT.ForecastPer, PIT.ActivationDate DESC,
         PIT.PointDate DESC;

--Additional Example
SELECT pit.IBESTicker,
       pit.EstPermID,
       pit.Code,
       pit.PointDate,
       pit.PerEndDate,
       pit.PerType,
       pit.PeriodType,
       pit.ForecastPer,
       pit.ForecastPeriod,
       pit.ActivationDate,
       pit.AnnounceDate + pit.AnnounceTime AnnounceDateTime,
       pit.ReviewDate + pit.ReviewTime ReviewDateTime,
       pit.Measure,
       pit.MeasureCode,
       pit.MeasureName,
       pit.Raw_Estimate,
       valgrp,
       pit.Filled_Estimate,
       pit.Currency,
       pit.CompanyCurrency,
       pit.Status,
       stat.Description StatusDesc,
       pit.Excluded,
       pit.ActionFlag,
       act.Description Action,
       pit.BrokerCode,
       pit.BrokerName,
       pit.AnalystName
FROM (
            SELECT grps.IBESTicker,
                   grps.EstPermID,
                   grps.Code,
                   grps.PointDate,
                   grps.PerEndDate,
                   grps.PerType,
                   grps.PeriodType,
                   grps.ForecastPer,
                   grps.ForecastPeriod,
                   grps.ActivationDate,
                   FIRST_VALUE(grps.AnnounceDate)
                               OVER ( PARTITION BY grps.Code, grps.BrokerCode,grps.Measure, grps.PerType, grps.PerEndDate,grps.ForecastPer, grps.ActivationDate, grps.anndtgrp ORDER BY grps.PointDate) AnnounceDate,
                   FIRST_VALUE(grps.AnnounceTime)
                               OVER ( PARTITION BY grps.Code, grps.BrokerCode,grps.Measure, grps.PerType, grps.PerEndDate,grps.ForecastPer, grps.ActivationDate, grps.anntmgrp ORDER BY grps.PointDate) AnnounceTime,
                   FIRST_VALUE(grps.ReviewDate)
                               OVER ( PARTITION BY grps.Code, grps.BrokerCode,grps.Measure, grps.PerType, grps.PerEndDate,grps.ForecastPer, grps.ActivationDate, grps.revdtgrp ORDER BY grps.PointDate) ReviewDate,
                   FIRST_VALUE(grps.ReviewTime)
                               OVER ( PARTITION BY grps.Code, grps.BrokerCode,grps.Measure, grps.PerType, grps.PerEndDate,grps.ForecastPer, grps.ActivationDate, grps.revtmgrp ORDER BY grps.PointDate) ReviewTime,
                   grps.Measure,
                   grps.MeasureCode,
                   grps.MeasureName,
                   grps.Value Raw_Estimate,
                   valgrp,
                   FIRST_VALUE(grps.Value)
                               OVER ( PARTITION BY grps.Code, grps.BrokerCode,grps.Measure, grps.PerType, grps.PerEndDate,grps.ForecastPer, grps.ActivationDate,grps.valgrp ORDER BY grps.PointDate) Filled_Estimate,

                   FIRST_VALUE(grps.Currency)
                               OVER ( PARTITION BY grps.Code, grps.BrokerCode,grps.Measure, grps.PerType, grps.PerEndDate,grps.ForecastPer, grps.ActivationDate,grps.currgrp ORDER BY grps.PointDate) Currency,
                   FIRST_VALUE(grps.CompanyCurrency)
                               OVER ( PARTITION BY grps.Code, grps.BrokerCode,grps.Measure, grps.PerType, grps.PerEndDate,grps.ForecastPer, grps.ActivationDate,grps.cmpcurrgrp ORDER BY grps.PointDate) CompanyCurrency,
                   FIRST_VALUE(grps.Status)
                               OVER ( PARTITION BY grps.Code, grps.BrokerCode,grps.Measure, grps.PerType, grps.PerEndDate,grps.ForecastPer, grps.ActivationDate,grps.statgrp ORDER BY grps.PointDate) Status,
                   FIRST_VALUE(grps.Excluded)
                               OVER ( PARTITION BY grps.Code, grps.BrokerCode,grps.Measure, grps.PerType, grps.PerEndDate,grps.ForecastPer, grps.ActivationDate,grps.exclgrp ORDER BY grps.PointDate) Excluded,
                   FIRST_VALUE(grps.ActionFlag)
                               OVER ( PARTITION BY grps.Code, grps.BrokerCode,grps.Measure, grps.PerType, grps.PerEndDate,grps.ForecastPer, grps.ActivationDate,grps.acttgrp ORDER BY grps.PointDate) ActionFlag,
                   grps.BrokerCode,
                   grps.BrokerName,
                   FIRST_VALUE(grps.AnalystName)
                               OVER ( PARTITION BY grps.Code, grps.BrokerCode,grps.Measure, grps.PerType, grps.PerEndDate,grps.ForecastPer, grps.ActivationDate,grps.anmgrp ORDER BY grps.PointDate) AnalystName
            FROM (
                        SELECT pinfo.IBESTicker,
                               pinfo.EstPermID,
                               pdet.Code,
                               pdet.PointDate,
                               pdet.PerEndDate,
                               pdet.PerType,
                               pertyp.Description AS PeriodType,
                               pdet.ForecastPer,
                               fcst.ForecastPeriod,
                               pdet.ActivationDate,
                               CAST(pdet.AnnounceDate AS datetime) AnnounceDate,
                               COUNT(CAST(pdet.AnnounceDate AS datetime))
                                     OVER (PARTITION BY pdet.Code, pdet.BrokerCode,pdet.Measure, pdet.PerType, pdet.PerEndDate,pdet.ForecastPer, pdet.ActivationDate ORDER BY pdet.PointDate ) anndtgrp,
                               CAST(pdet.AnnounceTime AS datetime) AnnounceTime,
                               COUNT(CAST(pdet.AnnounceTime AS datetime))
                                     OVER (PARTITION BY pdet.Code, pdet.BrokerCode,pdet.Measure, pdet.PerType, pdet.PerEndDate,pdet.ForecastPer, pdet.ActivationDate ORDER BY pdet.PointDate ) anntmgrp,
                               CAST(pdet.ReviewDate AS datetime) ReviewDate,
                               COUNT(CAST(pdet.ReviewDate AS datetime))
                                     OVER (PARTITION BY pdet.Code, pdet.BrokerCode,pdet.Measure, pdet.PerType, pdet.PerEndDate,pdet.ForecastPer, pdet.ActivationDate ORDER BY pdet.PointDate ) revdtgrp,
                               CAST(pdet.ReviewTime AS datetime) ReviewTime,
                               COUNT(CAST(pdet.ReviewTime AS datetime))
                                     OVER (PARTITION BY pdet.Code, pdet.BrokerCode,pdet.Measure, pdet.PerType, pdet.PerEndDate,pdet.ForecastPer, pdet.ActivationDate ORDER BY pdet.PointDate ) revtmgrp,
                               pdet.Measure,
                               msr.MeasureCode,
                               msr.MeasureName,
                               pdet.Value,
                               COUNT(pdet.Value)
                                     OVER (PARTITION BY pdet.Code, pdet.BrokerCode,pdet.Measure, pdet.PerType, pdet.PerEndDate,pdet.ForecastPer, pdet.ActivationDate ORDER BY pdet.PointDate) valgrp,
                               pdet.Currency,
                               COUNT(pdet.Currency)
                                     OVER (PARTITION BY pdet.Code, pdet.BrokerCode,pdet.Measure, pdet.PerType, pdet.PerEndDate,pdet.ForecastPer, pdet.ActivationDate ORDER BY pdet.PointDate ) currgrp,
                               pdet.CompanyCurrency,
                               COUNT(pdet.CompanyCurrency)
                                     OVER (PARTITION BY pdet.Code, pdet.BrokerCode,pdet.Measure, pdet.PerType, pdet.PerEndDate,pdet.ForecastPer, pdet.ActivationDate ORDER BY pdet.PointDate ) cmpcurrgrp,
                               pdet.Status,
                               COUNT(pdet.Status)
                                     OVER (PARTITION BY pdet.Code, pdet.BrokerCode,pdet.Measure, pdet.PerType, pdet.PerEndDate,pdet.ForecastPer, pdet.ActivationDate ORDER BY pdet.PointDate ) statgrp,
                               pdet.Excluded,
                               COUNT(pdet.Excluded)
                                     OVER (PARTITION BY pdet.Code, pdet.BrokerCode,pdet.Measure, pdet.PerType, pdet.PerEndDate,pdet.ForecastPer, pdet.ActivationDate ORDER BY pdet.PointDate ) exclgrp,
                               pdet.BrokerCode,
                               brkmap.BrokerName,
                               pdet.AnalystName,
                               COUNT(pdet.AnalystName)
                                     OVER (PARTITION BY pdet.Code, pdet.BrokerCode,pdet.Measure, pdet.PerType, pdet.PerEndDate,pdet.ForecastPer, pdet.ActivationDate ORDER BY pdet.PointDate ) anmgrp,
                               pdet.ActionFlag,
                               COUNT(pdet.ActionFlag)
                                     OVER (PARTITION BY pdet.Code, pdet.BrokerCode,pdet.Measure, pdet.PerType, pdet.PerEndDate,pdet.ForecastPer, pdet.ActivationDate ORDER BY pdet.PointDate ) acttgrp
                        FROM IBESPITDetEst pdet
                        JOIN IBESPITInfo pinfo ON pinfo.Code = pdet.Code
                               -- Mapped Broker Name
                        JOIN IBESPITBrokerMap brkmap ON pdet.BrokerCode = brkmap.BrokerCode
                        JOIN ( --Measure details
                                    SELECT ic.Code Measure, ic.Description MeasureCode, id.Description MeasureName
                                    FROM IBESPITCode ic
                                    JOIN IBESPITDesc id ON id.Code = ic.Description AND id.CodeType = 1
                                    WHERE ic.CodeType = 2
                             ) msr ON msr.Measure = pdet.Measure
                        JOIN ( -- Forecast details
                                    SELECT ic.Code ForecastPer, d.Code ForecastCode, d.Description ForecastPeriod
                                    FROM IBESPITCode ic
                                    JOIN IBESPITDesc d ON d.Code = ic.Description AND d.CodeType = 4
                                    WHERE ic.CodeType = 7
                             ) fcst ON fcst.ForecastPer = pdet.ForecastPer
                        JOIN IBESPITCode pertyp ON pdet.PerType = pertyp.Code AND pertyp.CodeType = 1 -- Period Type
                        WHERE pinfo.IBESTicker = 'AAPL' AND pdet.PerEndDate = '2014-06-30'
                          AND pdet.PerType = 2 -- Quarterly
                          AND pdet.Measure = 8 -- EPS
                          AND pdet.BrokerCode = 883 -- Cantor Fitzgerald
                 ) grps
     ) pit
LEFT JOIN IBESPITDesc stat ON stat.Code = pit.Status AND stat.CodeType = 5 -- Status Flag
LEFT JOIN IBESPITCode act ON act.Code = pit.ActionFlag AND act.CodeType = 6 -- Action Flag
ORDER BY pit.Code, pit.BrokerCode, pit.Measure, pit.PerType, pit.PerEndDate, pit.ForecastPer, pit.ActivationDate,
         pit.PointDate