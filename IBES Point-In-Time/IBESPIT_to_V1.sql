/*
      I/B/E/S PIT to V1
      -----------------------------------------------------------------------------
      THIS query maps AAPL's Detailed IBES PIT Estimates to IBES v1

      MAINTENANCE LOG
      DATE              DEVELOPER               ACTION            NOTES
      ------------------------------------------------------------------------------
      04/2023           Andrew Jacobs			   CREATED

*/

SELECT pit.IBESTicker,
       pit.EstPermID,
       pit.pit_Code,
       pit.v1_Code,
       pit.PointDate,
       pit.pit_PerEndDate,
       v1est.PerDate v1_PerEndDate,
       pit.PerType,
       pit.pit_PeriodType,
       pit.pit_ForecastPer,
       pit.v1_ForecastPer,
       pit.pit_ForecastCode,
       pit.v1_ForecastCode,
       pit.pit_ForecastPeriod,
       pit.v1_ForecastPeriod,
       pit.pit_ActivationDate,
       v1est.EstDate v1_ActivationDate,
       pit.AnnounceDate + COALESCE(pit.AnnounceTime, CAST(0 AS datetime)) AnnounceDateTime,
       pit.ReviewDate + COALESCE(pit.ReviewTime, CAST(0 AS datetime)) ReviewDateTime,
       v1est.RevDate v1_ReviewDate,
       pit.Measure,
       pit.MeasureCode,
       pit.MeasureName,
       pit.pit_Estimate,
       v1est.Value_ v1_Estimate,
       v1est.Value_ / pit.CumAdjFactor v1_AdjEst,
       pit.Currency,
       pit.CompanyCurrency,
       pit.Status,
       stat.Description StatusDesc,
       pit.Excluded,
       pit.ActionFlag,
       act.Description Action,
       pit.pit_BrokerCode,
       pit.v1_BrokerCode,
       pit.BrokerName,
       pit.AnalystName
FROM (
         SELECT grps.IBESTicker,
                grps.EstPermID,
                grps.pit_Code,
                grps.v1_Code,
                grps.PointDate,
                grps.pit_PerEndDate,
                grps.PerType,
                grps.pit_PeriodType,
                grps.pit_ForecastPer,
                grps.v1_ForecastPer,
                grps.pit_ForecastCode,
                grps.v1_ForecastCode,
                grps.pit_ForecastPeriod,
                grps.v1_ForecastPeriod,
                grps.pit_ActivationDate,
                FIRST_VALUE(grps.AnnounceDate)
                            OVER ( PARTITION BY grps.pit_Code, grps.pit_BrokerCode,grps.Measure, grps.PerType, grps.pit_PerEndDate,grps.pit_ForecastPer, grps.pit_ActivationDate, grps.anndtgrp ORDER BY grps.PointDate) AnnounceDate,
                FIRST_VALUE(grps.AnnounceTime)
                            OVER ( PARTITION BY grps.pit_Code, grps.pit_BrokerCode,grps.Measure, grps.PerType, grps.pit_PerEndDate,grps.pit_ForecastPer, grps.pit_ActivationDate, grps.anntmgrp ORDER BY grps.PointDate) AnnounceTime,
                FIRST_VALUE(grps.ReviewDate)
                            OVER ( PARTITION BY grps.pit_Code, grps.pit_BrokerCode,grps.Measure, grps.PerType, grps.pit_PerEndDate,grps.pit_ForecastPer, grps.pit_ActivationDate, grps.revdtgrp ORDER BY grps.PointDate) ReviewDate,
                FIRST_VALUE(grps.ReviewTime)
                            OVER ( PARTITION BY grps.pit_Code, grps.pit_BrokerCode,grps.Measure, grps.PerType, grps.pit_PerEndDate,grps.pit_ForecastPer, grps.pit_ActivationDate, grps.revtmgrp ORDER BY grps.PointDate) ReviewTime,
                grps.Measure,
                grps.MeasureCode,
                grps.MeasureName,
                FIRST_VALUE(grps.Value)
                            OVER ( PARTITION BY grps.pit_Code, grps.pit_BrokerCode,grps.Measure, grps.PerType, grps.pit_PerEndDate,grps.pit_ForecastPer, grps.pit_ActivationDate,grps.valgrp ORDER BY grps.PointDate) pit_Estimate,
                FIRST_VALUE(grps.Currency)
                            OVER ( PARTITION BY grps.pit_Code, grps.pit_BrokerCode,grps.Measure, grps.PerType, grps.pit_PerEndDate,grps.pit_ForecastPer, grps.pit_ActivationDate,grps.currgrp ORDER BY grps.PointDate) Currency,
                grps.CumAdjFactor,
                FIRST_VALUE(grps.CompanyCurrency)
                            OVER ( PARTITION BY grps.pit_Code, grps.pit_BrokerCode,grps.Measure, grps.PerType, grps.pit_PerEndDate,grps.pit_ForecastPer, grps.pit_ActivationDate,grps.cmpcurrgrp ORDER BY grps.PointDate) CompanyCurrency,
                FIRST_VALUE(grps.Status)
                            OVER ( PARTITION BY grps.pit_Code, grps.pit_BrokerCode,grps.Measure, grps.PerType, grps.pit_PerEndDate,grps.pit_ForecastPer, grps.pit_ActivationDate,grps.statgrp ORDER BY grps.PointDate) Status,
                FIRST_VALUE(grps.Excluded)
                            OVER ( PARTITION BY grps.pit_Code, grps.pit_BrokerCode,grps.Measure, grps.PerType, grps.pit_PerEndDate,grps.pit_ForecastPer, grps.pit_ActivationDate,grps.exclgrp ORDER BY grps.PointDate) Excluded,
                FIRST_VALUE(grps.ActionFlag)
                            OVER ( PARTITION BY grps.pit_Code, grps.pit_BrokerCode,grps.Measure, grps.PerType, grps.pit_PerEndDate,grps.pit_ForecastPer, grps.pit_ActivationDate,grps.acttgrp ORDER BY grps.PointDate) ActionFlag,
                grps.pit_BrokerCode,
                grps.v1_BrokerCode,
                grps.BrokerName,
                FIRST_VALUE(grps.AnalystName)
                            OVER ( PARTITION BY grps.pit_Code, grps.pit_BrokerCode,grps.Measure, grps.PerType, grps.pit_PerEndDate,grps.pit_ForecastPer, grps.pit_ActivationDate,grps.anmgrp ORDER BY grps.PointDate) AnalystName
         FROM (
                  SELECT tkr.IBESTicker,
                         tkr.EstPermID,
                         tkr.pit_Code,
                         tkr.v1_Code,
                         pdet.PointDate,
                         pdet.PerEndDate pit_PerEndDate,
                         pdet.PerType,
                         pertyp.Description pit_PeriodType,
                         pdet.ForecastPer pit_ForecastPer,
                         ipc.Period v1_ForecastPer,
                         fcst.ForecastCode pit_ForecastCode,
                         ipc.ForecastCode v1_ForecastCode,
                         fcst.ForecastPeriod pit_ForecastPeriod,
                         ipc.Desc_ v1_ForecastPeriod,
                         pdet.ActivationDate pit_ActivationDate,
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
                         adj.CumAdjFactor,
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
                         pdet.ActionFlag,
                         COUNT(pdet.ActionFlag)
                               OVER (PARTITION BY pdet.Code, pdet.BrokerCode,pdet.Measure, pdet.PerType, pdet.PerEndDate,pdet.ForecastPer, pdet.ActivationDate ORDER BY pdet.PointDate ) acttgrp,
                         brkr.pit_BrokerCode,
                         brkr.v1_BrokerCode,
                         brkr.BrokerName,
                         pdet.AnalystName,
                         COUNT(pdet.AnalystName)
                               OVER (PARTITION BY pdet.Code, pdet.BrokerCode,pdet.Measure, pdet.PerType, pdet.PerEndDate,pdet.ForecastPer, pdet.ActivationDate ORDER BY pdet.PointDate ) anmgrp
                  FROM IBESPITDetEst pdet
                  JOIN ( --map PIT to v1 through IBES Ticker
                           SELECT ib1inf.Name,
                                  ib1inf.Code v1_Code,
                                  pinfo.Code pit_Code,
                                  pinfo.IBESTicker,
                                  pinfo.EstPermID
                           FROM IBESInfo3 ib1inf
                           JOIN IBESPITInfo pinfo ON pinfo.IBESTicker = ib1inf.ITicker
                       ) tkr ON tkr.pit_Code = pdet.Code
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
                  LEFT JOIN ( -- cumulative adjustment factor
                                SELECT ancl.Code,
                                       ancl.PointDate StartDate,
                                       LEAD(ancl.PointDate, 1)
                                            OVER (PARTITION BY ancl.Code ORDER BY ancl.PointDate) EndDate,
                                       1 / COALESCE(ancl.CumSplitFactor / LEAD(ancl.CumSplitFactor)
                                                                               OVER ( PARTITION BY ancl.Code ORDER BY ancl.PointDate),
                                                    ancl.CumSplitFactor) SplitFactor,
                                       1 / NULLIF(ancl.CumSplitFactor, 0) CumAdjFactor
                                FROM IBESPITAncl ancl
                                WHERE ancl.CumSplitFactor IS NOT NULL
                            ) adj ON adj.Code = pdet.Code AND pdet.PointDate > adj.StartDate AND
                                     pdet.PointDate <= ISNULL(adj.EndDate, pdet.PointDate)
                  LEFT JOIN ( --Pit to v1 Broker Mapping
                                SELECT brkmap.BrokerCode pit_BrokerCode, brk.Code v1_BrokerCode, brkmap.BrokerName
                                FROM IBESPITBrokerMap brkmap
                                LEFT JOIN IBDBrk brk ON brk.ID = brkmap.BrokerID
                            ) brkr ON brkr.pit_BrokerCode = pdet.BrokerCode
                      -- Pit to v1 Period mapping
                  LEFT JOIN IBESPerCode ipc
                      ON ipc.PeriodType = pdet.PerType AND ipc.ForecastCode = fcst.ForecastCode AND ipc.Flag = 'D'
                  WHERE tkr.IBESTicker = 'AAPL' AND pdet.PerEndDate = '2014-06-30' AND pdet.PerType = 2 -- Quarterly
                    AND pdet.Measure = 8 -- EPS
                    AND pdet.BrokerCode = 883-- Cantor Fitzgerald
              ) grps
     ) pit
LEFT JOIN IBESPITDesc stat ON stat.Code = pit.Status AND stat.CodeType = 5 -- Status Flag
LEFT JOIN IBESPITCode act ON act.Code = pit.ActionFlag AND act.CodeType = 6 -- Action Flag
-- map to v1 detailed estimates
LEFT JOIN IBDEstL1 v1est
    ON v1est.Code = pit.v1_Code AND v1est.Measure = pit.Measure AND v1est.Broker = pit.v1_BrokerCode AND
       v1est.EstDate = CAST(pit.pit_ActivationDate AS date) AND v1est.PerDate = pit.pit_PerEndDate AND
       v1est.PerType = pit.PerType AND v1est.Period = pit.v1_ForecastPer
ORDER BY pit.pit_Code, pit_BrokerCode, Measure, PerType, pit_PerEndDate, pit_ForecastPer, pit_ActivationDate,
         pit.PointDate
;