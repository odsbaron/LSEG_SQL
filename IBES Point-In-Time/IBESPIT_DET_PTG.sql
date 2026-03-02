/*
      I/B/E/S PIT DETAILED PRICE TARGET
      --------------------------------------------
      THIS QUERY RETURNS I/B/E/S PIT DETAILED PRICE TARGET DATA FOR A GIVEN IBES TICKER
      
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

DECLARE @BROKER AS int
SET @BROKER = 1545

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
                FIRST_VALUE(PA.Value)
                            OVER (PARTITION BY PA.Code,PA.BrokerCode, PA.ActivationDate, PA.VGRP ORDER BY PA.PointDate) VALUE,
                FIRST_VALUE(PA.Horizon)
                            OVER (PARTITION BY PA.Code,PA.BrokerCode, PA.ActivationDate, PA.HGRP ORDER BY PA.PointDate) HORIZON,
                FIRST_VALUE(PA.Currency)
                            OVER (PARTITION BY PA.Code,PA.BrokerCode, PA.ActivationDate, PA.CGRP ORDER BY PA.PointDate) CURRENCY,
                FIRST_VALUE(PA.CompanyCurrency)
                            OVER (PARTITION BY PA.Code,PA.BrokerCode, PA.ActivationDate, PA.CCGRP ORDER BY PA.PointDate) COMPANYCURRENCY,
                FIRST_VALUE(PA.AnnounceDate)
                            OVER (PARTITION BY PA.Code,PA.BrokerCode, PA.ActivationDate, PA.ADGRP ORDER BY PA.PointDate) ANNOUNCEDATE,
                FIRST_VALUE(PA.AnnounceTime)
                            OVER (PARTITION BY PA.Code,PA.BrokerCode, PA.ActivationDate, PA.ATGRP ORDER BY PA.PointDate) ANNOUNCETIME,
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
                         A.Value,
                         COUNT(A.Value)
                               OVER (PARTITION BY A.Code, A.BrokerCode, A.ActivationDate ORDER BY A.PointDate) VGRP,
                         A.Horizon,
                         COUNT(A.Horizon)
                               OVER (PARTITION BY A.Code, A.BrokerCode, A.ActivationDate ORDER BY A.PointDate) HGRP,
                         A.Currency,
                         COUNT(A.Currency)
                               OVER (PARTITION BY A.Code, A.BrokerCode, A.ActivationDate ORDER BY A.PointDate) CGRP,
                         A.CompanyCurrency,
                         COUNT(A.CompanyCurrency)
                               OVER (PARTITION BY A.Code, A.BrokerCode, A.ActivationDate ORDER BY A.PointDate) CCGRP,
                         A.AnnounceDate,
                         COUNT(A.AnnounceDate)
                               OVER (PARTITION BY A.Code, A.BrokerCode, A.ActivationDate ORDER BY A.PointDate) ADGRP,
                         A.AnnounceTime,
                         COUNT(A.AnnounceTime)
                               OVER (PARTITION BY A.Code, A.BrokerCode, A.ActivationDate ORDER BY A.PointDate) ATGRP,
                         A.Status,
                         COUNT(A.Status)
                               OVER (PARTITION BY A.Code, A.BrokerCode, A.ActivationDate ORDER BY A.PointDate) STGRP,
                         A.ActionFlag,
                         COUNT(A.ActionFlag)
                               OVER (PARTITION BY A.Code, A.BrokerCode, A.ActivationDate ORDER BY A.PointDate) FLGRP
                  FROM IBESPITDetPtg A
                  JOIN IBESPITInfo I ON A.Code = I.Code
                  WHERE 1 = 1 AND I.IBESTicker = @IBESTICKER AND A.BrokerCode = @BROKER
              ) PA

         LEFT JOIN [IBESPITBROKERMAP] B ON PA.BrokerCode = B.BrokerCode
     ) PIT

LEFT JOIN IBESPITDesc C ON C.Code = PIT.STATUS AND C.CodeType = 5
LEFT JOIN IBESPITCode D ON D.Code = PIT.ACTIONFLAG AND D.CodeType = 6

ORDER BY PIT.Code, PIT.BrokerCode, PIT.ActivationDate DESC, PIT.PointDate DESC;

--Additional Example
SELECT tgt.IBESTicker,
       tgt.EstPermID,
       tgt.Code,
       tgt.BrokerCode,
       tgt.BrokerName,
       tgt.ActivationDate,
       tgt.PointDate,
       tgt.ANALYSTNAME,
       tgt.VALUE,
       tgt.HORIZON,
       tgt.CURRENCY,
       tgt.COMPANYCURRENCY,
       tgt.AnnounceDate + COALESCE(tgt.announcetime, CAST(0 AS datetime)) AnnounceDateTime,
       tgt.STATUS,
       stat.Description STATUSDESC,
       tgt.ACTIONFLAG,
       act.Description AS Action
FROM (
            SELECT pit.IBESTicker,
                   pit.EstPermID,
                   pit.Code,
                   pit.BrokerCode,
                   brkr.BrokerName,
                   pit.ActivationDate,
                   pit.PointDate,
                   FIRST_VALUE(pit.AnalystName)
                               OVER (PARTITION BY pit.Code,pit.BrokerCode, pit.ActivationDate, pit.AGRP ORDER BY pit.PointDate) ANALYSTNAME,
                   FIRST_VALUE(pit.Value)
                               OVER (PARTITION BY pit.Code,pit.BrokerCode, pit.ActivationDate, pit.VGRP ORDER BY pit.PointDate) VALUE,
                   FIRST_VALUE(pit.Horizon)
                               OVER (PARTITION BY pit.Code,pit.BrokerCode, pit.ActivationDate, pit.HGRP ORDER BY pit.PointDate) HORIZON,
                   FIRST_VALUE(pit.Currency)
                               OVER (PARTITION BY pit.Code,pit.BrokerCode, pit.ActivationDate, pit.CGRP ORDER BY pit.PointDate) CURRENCY,
                   FIRST_VALUE(pit.CompanyCurrency)
                               OVER (PARTITION BY pit.Code,pit.BrokerCode, pit.ActivationDate, pit.CCGRP ORDER BY pit.PointDate) COMPANYCURRENCY,
                   FIRST_VALUE(pit.AnnounceDate)
                               OVER (PARTITION BY pit.Code,pit.BrokerCode, pit.ActivationDate, pit.ADTGRP ORDER BY pit.PointDate) AnnounceDate,
                   FIRST_VALUE(pit.AnnounceTime)
                               OVER (PARTITION BY pit.Code,pit.BrokerCode, pit.ActivationDate, pit.ATMGRP ORDER BY pit.PointDate) announcetime,
                   FIRST_VALUE(pit.Status)
                               OVER (PARTITION BY pit.Code,pit.BrokerCode, pit.ActivationDate, pit.STGRP ORDER BY pit.PointDate) STATUS,
                   FIRST_VALUE(pit.ActionFlag)
                               OVER (PARTITION BY pit.Code,pit.BrokerCode, pit.ActivationDate, pit.FLGRP ORDER BY pit.PointDate) ACTIONFLAG
            FROM (
                        SELECT pinfo.IBESTicker,
                               pinfo.EstPermID,
                               dtgt.Code,
                               dtgt.BrokerCode,
                               dtgt.ActivationDate,
                               dtgt.PointDate,
                               dtgt.AnalystName,
                               COUNT(dtgt.AnalystName)
                                     OVER (PARTITION BY dtgt.Code, dtgt.BrokerCode, dtgt.ActivationDate ORDER BY dtgt.PointDate) AGRP,
                               dtgt.Value,
                               COUNT(dtgt.Value)
                                     OVER (PARTITION BY dtgt.Code, dtgt.BrokerCode, dtgt.ActivationDate ORDER BY dtgt.PointDate) VGRP,
                               dtgt.Horizon,
                               COUNT(dtgt.Horizon)
                                     OVER (PARTITION BY dtgt.Code, dtgt.BrokerCode, dtgt.ActivationDate ORDER BY dtgt.PointDate) HGRP,
                               dtgt.Currency,
                               COUNT(dtgt.Currency)
                                     OVER (PARTITION BY dtgt.Code, dtgt.BrokerCode, dtgt.ActivationDate ORDER BY dtgt.PointDate) CGRP,
                               dtgt.CompanyCurrency,
                               COUNT(dtgt.CompanyCurrency)
                                     OVER (PARTITION BY dtgt.Code, dtgt.BrokerCode, dtgt.ActivationDate ORDER BY dtgt.PointDate) CCGRP,
                               CAST(dtgt.AnnounceDate AS datetime) AnnounceDate,
                               COUNT(dtgt.AnnounceDate)
                                     OVER (PARTITION BY dtgt.Code, dtgt.BrokerCode, dtgt.ActivationDate ORDER BY dtgt.PointDate) ADTGRP,
                               CAST(dtgt.AnnounceTime AS datetime) AnnounceTime,
                               COUNT(dtgt.AnnounceTime)
                                     OVER (PARTITION BY dtgt.Code, dtgt.BrokerCode, dtgt.ActivationDate ORDER BY dtgt.PointDate) ATMGRP,
                               dtgt.Status,
                               COUNT(dtgt.Status)
                                     OVER (PARTITION BY dtgt.Code, dtgt.BrokerCode, dtgt.ActivationDate ORDER BY dtgt.PointDate) STGRP,
                               dtgt.ActionFlag,
                               COUNT(dtgt.ActionFlag)
                                     OVER (PARTITION BY dtgt.Code, dtgt.BrokerCode, dtgt.ActivationDate ORDER BY dtgt.PointDate) FLGRP
                        FROM IBESPITDetPtg dtgt
                        JOIN IBESPITInfo pinfo ON dtgt.Code = pinfo.Code
                        WHERE pinfo.IBESTicker = '@ADY' --ADIDAS
                          AND dtgt.BrokerCode = 2528 --MacQuarie Research
                 ) pit
            LEFT JOIN IBESPITBrokerMap brkr ON pit.BrokerCode = brkr.BrokerCode
     ) tgt
LEFT JOIN IBESPITDesc stat ON stat.Code = tgt.STATUS AND stat.CodeType = 5
LEFT JOIN IBESPITCode act ON act.Code = tgt.ACTIONFLAG AND act.CodeType = 6
ORDER BY tgt.Code, tgt.BrokerCode, tgt.ActivationDate, PointDate