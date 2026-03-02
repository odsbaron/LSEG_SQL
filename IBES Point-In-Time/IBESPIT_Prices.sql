/*
      I/B/E/S PIT Prices
      ------------------------------------------------------------------------------
      This query provides IBES PIT pricing, beta, and total return data

      MAINTENANCE LOG
      DATE              DEVELOPER               ACTION            NOTES
      ------------------------------------------------------------------------------
      04/2023           Andrew Jacobs		   CREATED

*/
-- Price Data Example
SELECT pinfo.IBESTicker,
       pinfo.EstPermID,
       prc.Code,
       prc.PointDate,
       prc.PriceDate,
       prc.Price,
       prc.TotRet1Day,
       prc.Beta
FROM IBESPITInfo pinfo
JOIN IBESPITPrice prc ON prc.Code = pinfo.Code
WHERE pinfo.IBESTicker = 'TSLA'
ORDER BY PointDate