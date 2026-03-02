/*
      I/B/E/S PIT DETAILED RECOMENDATIONS
      --------------------------------------------
      THIS QUERY RETURNS I/B/E/S PIT DETAILED RECOMENDATIONS DATA 
      
      MAINTENANCE LOG
      DATE              DEVELOPER               ACTION            NOTES
      ------------------------------------------------------------------------------
      04/2023           YANTING YU			   CREATED
      05/2023           Andrew Jacobs          Add additional example

	  NOTE: IN IBES PIT, FIELDS WHERE THE VALUES HAD NOT CHANGED COMPARED WITH PREVIOUS ARE SHOWING AS NULL.
	  IN THIS QUERY, WE�VE ADDED THE LOGIC TO CARRY FORWARD VALUES WHEN THEY ARE UNCHANGED.

*/

DECLARE @IBESTICKER AS varchar(10)
SET @IBESTICKER = '@SNY'

DECLARE @BROKER AS int
SET @BROKER = 2568

SELECT PIT.*, C.Description AS STATUSDESC, D.Description AS ACTIONFLAGDESC
FROM (
         SELECT PA.IBESTicker,
                PA.EstPermID,
                PA.Code,
                PA.BrokerCode,
                B.BrokerName,
                PA.ActivationDate,
                PA.PointDate,
                FIRST_VALUE(PA.AnalystName)
                            OVER (PARTITION BY PA.Code,PA.BrokerCode, PA.ActivationDate, PA.AGRP ORDER BY PA.PointDate) ANALYSTNAME,
                FIRST_VALUE(PA.AnalystStartDate)
                            OVER (PARTITION BY PA.Code,PA.BrokerCode, PA.ActivationDate, PA.ASGRP ORDER BY PA.PointDate) ANALYSTSTARTDATE,
                FIRST_VALUE(PA.AnalystStartTime)
                            OVER (PARTITION BY PA.Code,PA.BrokerCode, PA.ActivationDate, PA.ATGRP ORDER BY PA.PointDate) ANALYSTSTARTTIME,
                FIRST_VALUE(PA.BrokerValue)
                            OVER (PARTITION BY PA.Code,PA.BrokerCode, PA.ActivationDate, PA.BVGRP ORDER BY PA.PointDate) BROKERVALUE,
                FIRST_VALUE(PA.BrokerText)
                            OVER (PARTITION BY PA.Code,PA.BrokerCode, PA.ActivationDate, PA.BTGRP ORDER BY PA.PointDate) BROKERTEXT,
                FIRST_VALUE(PA.IBESCode)
                            OVER (PARTITION BY PA.Code,PA.BrokerCode, PA.ActivationDate, PA.ICGRP ORDER BY PA.PointDate) IBESCODE,
                FIRST_VALUE(PA.IBESText)
                            OVER (PARTITION BY PA.Code,PA.BrokerCode, PA.ActivationDate, PA.ITGRP ORDER BY PA.PointDate) IBESTEXT,
                FIRST_VALUE(PA.AnnounceDate)
                            OVER (PARTITION BY PA.Code,PA.BrokerCode, PA.ActivationDate, PA.ADGRP ORDER BY PA.PointDate) ANNOUNCEDATE,
                FIRST_VALUE(PA.AnnounceTime)
                            OVER (PARTITION BY PA.Code,PA.BrokerCode, PA.ActivationDate, PA.ATGRP ORDER BY PA.PointDate) ANNOUNCETIME,
                FIRST_VALUE(PA.ReviewDate)
                            OVER (PARTITION BY PA.Code,PA.BrokerCode, PA.ActivationDate, PA.RDGRP ORDER BY PA.PointDate) REVIEWDATE,
                FIRST_VALUE(PA.ReviewTime)
                            OVER (PARTITION BY PA.Code,PA.BrokerCode, PA.ActivationDate, PA.RTGRP ORDER BY PA.PointDate) REVIEWTIME,
                FIRST_VALUE(PA.Status)
                            OVER (PARTITION BY PA.Code,PA.BrokerCode, PA.ActivationDate, PA.STGRP ORDER BY PA.PointDate) STATUS,
                FIRST_VALUE(PA.ActionFlag)
                            OVER (PARTITION BY PA.Code,PA.BrokerCode, PA.ActivationDate, PA.FLGRP ORDER BY PA.PointDate) ACTIONFLAG

         FROM (
                  SELECT I.IBESTicker,
                         I.EstPermID,
                         A.Code,
                         A.BrokerCode,
                         A.ActivationDate,
                         A.PointDate,
                         A.AnalystName,
                         COUNT(A.AnalystName)
                               OVER (PARTITION BY A.Code, A.BrokerCode, A.ActivationDate ORDER BY A.PointDate) AGRP,
                         A.AnalystStartDate,
                         COUNT(A.AnalystStartDate)
                               OVER (PARTITION BY A.Code, A.BrokerCode, A.ActivationDate ORDER BY A.PointDate) ASGRP,
                         A.AnalystStartTime,
                         COUNT(A.AnalystStartTime)
                               OVER (PARTITION BY A.Code, A.BrokerCode, A.ActivationDate ORDER BY A.PointDate) AIGRP,
                         A.BrokerValue,
                         COUNT(A.BrokerValue)
                               OVER (PARTITION BY A.Code, A.BrokerCode, A.ActivationDate ORDER BY A.PointDate) BVGRP,
                         A.BrokerText,
                         COUNT(A.BrokerText)
                               OVER (PARTITION BY A.Code, A.BrokerCode, A.ActivationDate ORDER BY A.PointDate) BTGRP,
                         A.IBESCode,
                         COUNT(A.IBESCode)
                               OVER (PARTITION BY A.Code, A.BrokerCode, A.ActivationDate ORDER BY A.PointDate) ICGRP,
                         A.IBESText,
                         COUNT(A.IBESText)
                               OVER (PARTITION BY A.Code, A.BrokerCode, A.ActivationDate ORDER BY A.PointDate) ITGRP,
                         A.AnnounceDate,
                         COUNT(A.AnnounceDate)
                               OVER (PARTITION BY A.Code, A.BrokerCode, A.ActivationDate ORDER BY A.PointDate) ADGRP,
                         A.AnnounceTime,
                         COUNT(A.AnnounceTime)
                               OVER (PARTITION BY A.Code, A.BrokerCode, A.ActivationDate ORDER BY A.PointDate) ATGRP,
                         A.ReviewDate,
                         COUNT(A.ReviewDate)
                               OVER (PARTITION BY A.Code, A.BrokerCode, A.ActivationDate ORDER BY A.PointDate) RDGRP,
                         A.ReviewTime,
                         COUNT(A.ReviewTime)
                               OVER (PARTITION BY A.Code, A.BrokerCode, A.ActivationDate ORDER BY A.PointDate) RTGRP,
                         A.Status,
                         COUNT(A.Status)
                               OVER (PARTITION BY A.Code, A.BrokerCode, A.ActivationDate ORDER BY A.PointDate) STGRP,
                         A.ActionFlag,
                         COUNT(A.ActionFlag)
                               OVER (PARTITION BY A.Code, A.BrokerCode, A.ActivationDate ORDER BY A.PointDate) FLGRP
                  FROM IBESPITDetRec A
                  JOIN IBESPITInfo I ON A.Code = I.Code
                  WHERE 1 = 1 AND I.IBESTicker = @IBESTICKER AND A.BrokerCode = @BROKER
              ) PA

         LEFT JOIN [IBESPITBROKERMAP] B ON PA.BrokerCode = B.BrokerCode
     ) PIT

LEFT JOIN IBESPITDesc C ON C.Code = PIT.STATUS AND C.CodeType = 5
LEFT JOIN IBESPITCode D ON D.Code = PIT.ACTIONFLAG AND D.CodeType = 6

ORDER BY PIT.Code, PIT.BrokerCode, PIT.ActivationDate DESC, PIT.PointDate DESC;

--Additional Example
SELECT pit.IBESTicker,
       pit.EstPermID,
       pit.Code,
       pit.PointDate,
       pit.ActivationDate,
       pit.BrokerCode,
       pit.BrokerName,
       pit.BrokerValue,
       pit.BrokerText,
       pit.IBESCode,
       pit.IBESText,
       pit.Status,
       stat.Description StatusDesc,
       pit.ActionFlag,
       act.Description Action,
       pit.AnalystName,
       pit.AnalystStartDateTime,
       pit.AnnounceDate + pit.AnnounceTime AnnounceDateTime,
       pit.ReviewDate + pit.ReviewTime ReviewDateTime
FROM (
            SELECT rec.IBESTicker,
                   rec.EstPermID,
                   rec.Code,
                   rec.BrokerCode,
                   brkrmap.BrokerName,
                   rec.ActivationDate,
                   rec.PointDate,
                   FIRST_VALUE(rec.AnalystName)
                               OVER (PARTITION BY rec.Code,rec.BrokerCode, rec.ActivationDate, rec.AGRP ORDER BY rec.PointDate) AnalystName,
                   FIRST_VALUE(rec.AnalystStartDateTime)
                               OVER (PARTITION BY rec.Code,rec.BrokerCode, rec.ActivationDate, rec.AGRP ORDER BY rec.PointDate) AnalystStartDateTime,
                   FIRST_VALUE(rec.BrokerValue)
                               OVER (PARTITION BY rec.Code,rec.BrokerCode, rec.ActivationDate, rec.BVGRP ORDER BY rec.PointDate) BrokerValue,
                   FIRST_VALUE(rec.BrokerText)
                               OVER (PARTITION BY rec.Code,rec.BrokerCode, rec.ActivationDate, rec.BTGRP ORDER BY rec.PointDate) BrokerText,
                   FIRST_VALUE(rec.IBESCode)
                               OVER (PARTITION BY rec.Code,rec.BrokerCode, rec.ActivationDate, rec.ICGRP ORDER BY rec.PointDate) IBESCode,
                   FIRST_VALUE(rec.IBESText)
                               OVER (PARTITION BY rec.Code,rec.BrokerCode, rec.ActivationDate, rec.ITGRP ORDER BY rec.PointDate) IBESText,
                   FIRST_VALUE(rec.AnnounceDate)
                               OVER (PARTITION BY rec.Code,rec.BrokerCode, rec.ActivationDate, rec.ADGRP ORDER BY rec.PointDate) AnnounceDate,
                   FIRST_VALUE(rec.AnnounceTime)
                               OVER (PARTITION BY rec.Code,rec.BrokerCode, rec.ActivationDate, rec.ATGRP ORDER BY rec.PointDate) AnnounceTime,
                   FIRST_VALUE(rec.ReviewDate)
                               OVER (PARTITION BY rec.Code,rec.BrokerCode, rec.ActivationDate, rec.RDGRP ORDER BY rec.PointDate) ReviewDate,
                   FIRST_VALUE(rec.ReviewTime)
                               OVER (PARTITION BY rec.Code,rec.BrokerCode, rec.ActivationDate, rec.RTGRP ORDER BY rec.PointDate) ReviewTime,
                   FIRST_VALUE(rec.Status)
                               OVER (PARTITION BY rec.Code,rec.BrokerCode, rec.ActivationDate, rec.STGRP ORDER BY rec.PointDate) Status,
                   FIRST_VALUE(rec.ActionFlag)
                               OVER (PARTITION BY rec.Code,rec.BrokerCode, rec.ActivationDate, rec.FLGRP ORDER BY rec.PointDate) ActionFlag
            FROM (
                        SELECT pinfo.IBESTicker,
                               pinfo.EstPermID,
                               pinfo.Code,
                               drec.BrokerCode,
                               drec.ActivationDate,
                               drec.PointDate,
                               drec.AnalystName,
                               COUNT(drec.AnalystName)
                                     OVER (PARTITION BY drec.Code, drec.BrokerCode, drec.ActivationDate ORDER BY drec.PointDate) AGRP,
                               CAST(drec.AnalystStartDate AS datetime) +
                               CAST(drec.AnalystStartTime AS datetime) AnalystStartDateTime,
                               drec.BrokerValue,
                               COUNT(drec.BrokerValue)
                                     OVER (PARTITION BY drec.Code, drec.BrokerCode, drec.ActivationDate ORDER BY drec.PointDate) BVGRP,
                               drec.BrokerText,
                               COUNT(drec.BrokerText)
                                     OVER (PARTITION BY drec.Code, drec.BrokerCode, drec.ActivationDate ORDER BY drec.PointDate) BTGRP,
                               drec.IBESCode,
                               COUNT(drec.IBESCode)
                                     OVER (PARTITION BY drec.Code, drec.BrokerCode, drec.ActivationDate ORDER BY drec.PointDate) ICGRP,
                               drec.IBESText,
                               COUNT(drec.IBESText)
                                     OVER (PARTITION BY drec.Code, drec.BrokerCode, drec.ActivationDate ORDER BY drec.PointDate) ITGRP,
                               CAST(drec.AnnounceDate AS datetime) AnnounceDate,
                               COUNT(drec.AnnounceDate)
                                     OVER (PARTITION BY drec.Code, drec.BrokerCode, drec.ActivationDate ORDER BY drec.PointDate) ADGRP,
                               CAST(drec.AnnounceTime AS datetime) AnnounceTime,
                               COUNT(drec.AnnounceTime)
                                     OVER (PARTITION BY drec.Code, drec.BrokerCode, drec.ActivationDate ORDER BY drec.PointDate) ATGRP,
                               CAST(drec.ReviewDate AS datetime) ReviewDate,
                               COUNT(drec.ReviewDate)
                                     OVER (PARTITION BY drec.Code, drec.BrokerCode, drec.ActivationDate ORDER BY drec.PointDate) RDGRP,
                               CAST(drec.ReviewTime AS datetime) ReviewTime,
                               COUNT(drec.ReviewTime)
                                     OVER (PARTITION BY drec.Code, drec.BrokerCode, drec.ActivationDate ORDER BY drec.PointDate) RTGRP,
                               drec.Status,
                               COUNT(drec.Status)
                                     OVER (PARTITION BY drec.Code, drec.BrokerCode, drec.ActivationDate ORDER BY drec.PointDate) STGRP,
                               drec.ActionFlag,
                               COUNT(drec.ActionFlag)
                                     OVER (PARTITION BY drec.Code, drec.BrokerCode, drec.ActivationDate ORDER BY drec.PointDate) FLGRP
                        FROM IBESPITDetRec drec
                        JOIN IBESPITInfo pinfo ON pinfo.Code = drec.Code
                        WHERE pinfo.IBESTicker = '@SNY' -- Sony Group
                          AND drec.BrokerCode = 2694 -- Mito Securities
                 ) rec
            LEFT JOIN IBESPITBrokerMap brkrmap ON rec.BrokerCode = brkrmap.BrokerCode
     ) pit
LEFT JOIN IBESPITDesc stat ON stat.Code = pit.Status AND stat.CodeType = 5
LEFT JOIN IBESPITCode act ON act.Code = pit.ActionFlag AND act.CodeType = 6
ORDER BY pit.Code, pit.BrokerCode, pit.ActivationDate, pit.PointDate