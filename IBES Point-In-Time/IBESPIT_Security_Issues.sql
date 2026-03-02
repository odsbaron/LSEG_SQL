/*
      I/B/E/S PIT Security Issues
      -----------------------------------------------------------------------------
      These queries provide examples of IBES PIT Security Issues data with and w/o
      NULL forward filling SQL logic

      MAINTENANCE LOG
      DATE              DEVELOPER               ACTION            NOTES
      ------------------------------------------------------------------------------
      04/2023           Andrew Jacobs			   CREATED

*/

--IBESTicker and Issue information with NULL Values within table
SELECT pinfo.Code,
       pinfo.IBESTicker,
       pinfo.EstPermID,
       iss.PointDate,
       iss.CompanyName,
       iss.Ticker,
       iss.HomeMktCode,
       iss.Cusip_Sedol
FROM IBESPITInfo pinfo
JOIN IBESPITIssue iss ON iss.Code = pinfo.Code
WHERE pinfo.IBESTicker = 'AAPL'
ORDER BY iss.PointDate

-- fill the NULL value gaps
SELECT ptiss.Code,
       ptiss.IBESTicker,
       ptiss.EstPermID,
       ptiss.PointDate,
       FIRST_VALUE(ptiss.CompanyName) OVER (PARTITION BY ptiss.Code,ptiss.NmGrp ORDER BY ptiss.PointDate) CompanyName,
       FIRST_VALUE(ptiss.Ticker) OVER (PARTITION BY ptiss.Code,ptiss.tikGrp ORDER BY ptiss.PointDate) Ticker,
       FIRST_VALUE(ptiss.Cusip_Sedol)
                   OVER (PARTITION BY ptiss.Code,ptiss.cspsdlGrp ORDER BY ptiss.PointDate) Cusip_Sedol,
       FIRST_VALUE(ptiss.InstrumentType)
                   OVER (PARTITION BY ptiss.Code,ptiss.instrgrp ORDER BY ptiss.PointDate) InstrumentType,
       FIRST_VALUE(ptiss.CountryID) OVER (PARTITION BY ptiss.Code,ptiss.cidrgrp ORDER BY ptiss.PointDate) CountryID,
       FIRST_VALUE(ptiss.CountryName) OVER (PARTITION BY ptiss.Code,ptiss.cnmergrp ORDER BY ptiss.PointDate) CountryName

FROM (
         SELECT pinfo.Code,
                pinfo.IBESTicker,
                pinfo.EstPermID,
                iss.PointDate,
                iss.CompanyName,
                COUNT(iss.CompanyName) OVER ( PARTITION BY iss.Code ORDER BY iss.PointDate) NmGrp,
                iss.Ticker,
                COUNT(iss.Ticker) OVER ( PARTITION BY iss.Code ORDER BY iss.PointDate) tikGrp,
                iss.Cusip_Sedol,
                COUNT(iss.Cusip_Sedol) OVER ( PARTITION BY iss.Code ORDER BY iss.PointDate) cspsdlGrp,
                iss.InstrumentType,
                COUNT(iss.InstrumentType) OVER ( PARTITION BY iss.Code ORDER BY iss.PointDate) instrgrp,
                iss.CountryID,
                COUNT(iss.CountryID) OVER ( PARTITION BY iss.Code ORDER BY iss.PointDate) cidrgrp,
                iss.CountryName,
                COUNT(iss.CountryName) OVER ( PARTITION BY iss.Code ORDER BY iss.PointDate) cnmergrp
         FROM IBESPITInfo pinfo
         JOIN IBESPITIssue iss ON iss.Code = pinfo.Code
         WHERE pinfo.IBESTicker = 'AAPL'
     ) ptiss

-- using forward fill logic to get most recent issue information
WITH fwdfill AS (
                    SELECT ptiss.Code,
                           ptiss.IBESTicker,
                           ptiss.EstPermID,
                           ptiss.PointDate,
                           LAST_VALUE(ptiss.CompanyName)
                                      OVER (PARTITION BY ptiss.Code,ptiss.NmGrp ORDER BY ptiss.PointDate DESC) CompanyName,
                           LAST_VALUE(ptiss.Ticker)
                                      OVER (PARTITION BY ptiss.Code,ptiss.tikGrp ORDER BY ptiss.PointDate DESC) Ticker,
                           LAST_VALUE(ptiss.Cusip_Sedol)
                                      OVER (PARTITION BY ptiss.Code,ptiss.cspsdlGrp ORDER BY ptiss.PointDate DESC) Cusip_Sedol,
                           LAST_VALUE(ptiss.InstrumentType)
                                      OVER (PARTITION BY ptiss.Code,ptiss.instrgrp ORDER BY ptiss.PointDate DESC) InstrumentType,
                           LAST_VALUE(ptiss.CountryID)
                                      OVER (PARTITION BY ptiss.Code,ptiss.cidrgrp ORDER BY ptiss.PointDate DESC) CountryID,
                           LAST_VALUE(ptiss.CountryName)
                                      OVER (PARTITION BY ptiss.Code,ptiss.cnmergrp ORDER BY ptiss.PointDate DESC) CountryName

                    FROM (
                             SELECT pinfo.Code,
                                    pinfo.IBESTicker,
                                    pinfo.EstPermID,
                                    iss.PointDate,
                                    iss.CompanyName,
                                    COUNT(iss.CompanyName) OVER ( PARTITION BY iss.Code ORDER BY iss.PointDate) NmGrp,
                                    iss.Ticker,
                                    COUNT(iss.Ticker) OVER ( PARTITION BY iss.Code ORDER BY iss.PointDate) tikGrp,
                                    iss.Cusip_Sedol,
                                    COUNT(iss.Cusip_Sedol)
                                          OVER ( PARTITION BY iss.Code ORDER BY iss.PointDate) cspsdlGrp,
                                    iss.InstrumentType,
                                    COUNT(iss.InstrumentType)
                                          OVER ( PARTITION BY iss.Code ORDER BY iss.PointDate) instrgrp,
                                    iss.CountryID,
                                    COUNT(iss.CountryID) OVER ( PARTITION BY iss.Code ORDER BY iss.PointDate) cidrgrp,
                                    iss.CountryName,
                                    COUNT(iss.CountryName) OVER ( PARTITION BY iss.Code ORDER BY iss.PointDate) cnmergrp
                             FROM IBESPITInfo pinfo
                             JOIN IBESPITIssue iss ON iss.Code = pinfo.Code
                             WHERE pinfo.IBESTicker IN ('AAPL', 'TSLA', '@SNY', '@L1E')
                         ) ptiss
                )
SELECT cpd.Code,
       ffill.IBESTicker,
       ffill.EstPermID,
       ffill.PointDate,
       ffill.CompanyName,
       ffill.Ticker,
       ffill.Cusip_Sedol,
       ffill.InstrumentType,
       ffill.CountryID,
       ffill.CountryName
FROM (
         SELECT f.Code, MAX(f.PointDate) PointDate FROM fwdfill f GROUP BY f.Code
     ) cpd
JOIN fwdfill ffill ON ffill.Code = cpd.Code AND ffill.PointDate = cpd.PointDate


--alternative method to get current issue information
SELECT pinfo.Code,
       pinfo.IBESTicker,
       pinfo.EstPermID,
       cmp.CompanyName,
       tkr.Ticker,
       cspsdl.Cusip_Sedol,
       ityp.InstrumentType,
       cid.CountryID,
       cname.CountryName
FROM IBESPITInfo pinfo
LEFT JOIN IBESPITIssue cmp ON cmp.Code = pinfo.Code AND cmp.PointDate = (
                                                                            SELECT MAX(i.PointDate)
                                                                            FROM IBESPITIssue i
                                                                            WHERE i.Code = cmp.Code AND i.CompanyName IS NOT NULL
                                                                        )
LEFT JOIN IBESPITIssue tkr ON tkr.Code = pinfo.Code AND tkr.PointDate = (
                                                                            SELECT MAX(i.PointDate)
                                                                            FROM IBESPITIssue i
                                                                            WHERE i.Code = tkr.Code AND i.Ticker IS NOT NULL
                                                                        )
LEFT JOIN IBESPITIssue cspsdl ON cspsdl.Code = pinfo.Code AND cspsdl.PointDate = (
                                                                                     SELECT MAX(i.PointDate)
                                                                                     FROM IBESPITIssue i
                                                                                     WHERE i.Code = cspsdl.Code AND i.Cusip_Sedol IS NOT NULL
                                                                                 )
LEFT JOIN IBESPITIssue ityp ON ityp.Code = pinfo.Code AND ityp.PointDate = (
                                                                               SELECT MAX(i.PointDate)
                                                                               FROM IBESPITIssue i
                                                                               WHERE i.Code = ityp.Code AND i.InstrumentType IS NOT NULL
                                                                           )
LEFT JOIN IBESPITIssue cid ON cid.Code = pinfo.Code AND cid.PointDate = (
                                                                            SELECT MAX(i.PointDate)
                                                                            FROM IBESPITIssue i
                                                                            WHERE i.Code = cid.Code AND i.CountryID IS NOT NULL
                                                                        )
LEFT JOIN IBESPITIssue cname ON cname.Code = pinfo.Code AND cname.PointDate = (
                                                                                  SELECT MAX(i.PointDate)
                                                                                  FROM IBESPITIssue i
                                                                                  WHERE i.Code = cname.Code AND i.CountryName IS NOT NULL
                                                                              )
WHERE pinfo.IBESTicker IN ('AAPL', 'TSLA', '@SNY', '@L1E')