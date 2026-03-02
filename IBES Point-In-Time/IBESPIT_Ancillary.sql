/*
      I/B/E/S PIT Ancillary Data
      -----------------------------------------------------------------------------
      These queries IBES PIT Ancillary data as well as how to create an adjustment
      table for splits.

      MAINTENANCE LOG
      DATE              DEVELOPER                   ACTION            NOTES
      ------------------------------------------------------------------------------
      04/2023           Andrew Jacobs			   CREATED

*/
-- Ancillary Company Data
SELECT pinfo.Code,
       pinfo.IBESTicker,
       pinfo.EstPermID,
       ancl.PointDate,
       ancl.Shares,
       ancl.ActEPS4QTR,
       ancl.Stability,
       ancl.Growth,
       ancl.Dividend,
       ancl.DivExDt,
       ancl.CumSplitFactor
FROM IBESPITAncl ancl
JOIN IBESPITInfo pinfo ON pinfo.Code = ancl.Code
WHERE pinfo.IBESTicker = 'MSFT'

-- Adjustment table similar to DS2Adj in Datastream
WITH IBESPITAdj AS (
                       SELECT pinfo.IBESTicker,
                              pinfo.EstPermID,
                              ancl.Code,
                              ancl.PointDate StartDate,
                              LEAD(ancl.PointDate, 1) OVER (PARTITION BY ancl.Code ORDER BY ancl.PointDate) EndDate,
                              1 / COALESCE(ancl.CumSplitFactor / LEAD(ancl.CumSplitFactor)
                                                                      OVER ( PARTITION BY ancl.Code ORDER BY ancl.PointDate),
                                           ancl.CumSplitFactor) SplitFactor,
                              1 / NULLIF(ancl.CumSplitFactor, 0) CumAdjFactor
                       FROM IBESPITAncl ancl
                       JOIN IBESPITInfo pinfo ON pinfo.Code = ancl.Code
                       WHERE ancl.CumSplitFactor IS NOT NULL
                   )
SELECT *
FROM IBESPITAdj adj
WHERE adj.IBESTicker = 'MSFT'