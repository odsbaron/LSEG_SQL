-- 1) North American PermID Mapping (C)
SELECT smx.Id, smx.Name, psmx.*
FROM SecMstrX smx
JOIN PermSecMapX psmx ON psmx.SecCode = smx.SecCode AND psmx.RegCode = 1 --NA
WHERE smx.Id = 'C'
ORDER BY EntType, Rank

--2) Global PermID Mapping (@HONDA9)
SELECT gsmx.Id, gsmx.Name, psmx.*
FROM GSecMstrX gsmx
JOIN PermSecMapX psmx ON psmx.SecCode = gsmx.SecCode AND psmx.RegCode = 0 -- Global
WHERE gsmx.Id = '@HONDA9'

--3) The Rank in PermSecMapX (EntType 49)
SELECT smx.SecCode,
       smx.Id,
       smx.Cusip,
       smx.Sedol,
       smx.Isin,
       smx.Name,
       smx.Country,
       psmx.RegCode,
       psmx.EntType,
       psmx.Rank,
       psmx.EntPermID,
       psmx.StartDate,
       psmx.EndDate
FROM SecMstrX smx
JOIN PermSecMapX psmx ON psmx.SecCode = smx.SecCode AND psmx.RegCode = 1 AND psmx.EntType = 49
WHERE smx.Id = 'LMT'

--4) Deriving the Ranking from PermCusipData for QAID LMT
SELECT RANK() OVER ( ORDER BY pcd.EndDate DESC ,pcd.StartDate DESC ,pcd.InstrPermID DESC ) Rnk, *
FROM PermCusipData pcd
WHERE pcd.InstrPermID IN (8590933196, 8590964755)

--5) Hierarchy mapping and 3rd party identifiers (Cusip/Sedol/ISIN) for a given QAID in Symbology
SELECT ms.ID AS QAID,
       IIF(mp.RegCode = 0, 'Global', 'North America') Sec_Region,
       por.ComName,
       i.OrgPermID,
       q.InstrPermID,
       q.QuotePermID,
       rc.Desc_ AssetClass,
       C.Cusip,
       S.Sedol,
       i2.ISIN,
       prd.RIC
FROM vw_SecurityMasterX ms
JOIN PermSecMapX mp ON mp.SecCode = ms.SecCode AND mp.EntType = 55 -- Quote Level Mapping
    AND mp.RegCode = IIF(ms.typ = 1, 1, 0) AND mp.Rank = (
                                                             SELECT MIN(psmx.Rank)
                                                             FROM PermSecMapX psmx
                                                             WHERE psmx.SecCode = mp.SecCode AND
                                                                   psmx.EntType = mp.EntType AND
                                                                   psmx.EntPermID = mp.EntPermID
                                                         ) -- traverse up hierarchy
--Starting at Quote level for primary quote
JOIN PermQuoteRef q ON q.QuotePermID = mp.EntPermID AND q.IsPrimary = 1
    --Retrieve Refinitiv Classification Scheme
JOIN PermQuoteInfo pqi ON pqi.QuotePermID = q.QuotePermID
    --move up to Instrument level
JOIN PermInstrRef i ON i.InstrPermID = q.InstrPermID
    --Move up to Organization Level
JOIN PermOrgRef por ON por.OrgPermID = i.OrgPermID
    -- extract identifers
LEFT JOIN PermCusipData c -- Cusip
          ON i.InstrPermID = c.InstrPermID AND GETDATE() BETWEEN c.StartDate AND ISNULL(c.EndDate, GETDATE())
LEFT JOIN PermSedolData s -- Sedol
          ON q.QuotePermID = s.QuotePermID AND GETDATE() BETWEEN s.StartDate AND ISNULL(s.EndDate, GETDATE())
LEFT JOIN PermISINData i2 -- ISIN
          ON i.InstrPermID = i2.InstrPermID AND GETDATE() BETWEEN i2.StartDate AND ISNULL(i2.EndDate, GETDATE())
LEFT JOIN PermRICData prd -- RIC
          ON prd.QuotePermID = q.QuotePermID AND GETDATE() BETWEEN prd.StartDate AND ISNULL(prd.EndDate, GETDATE())
JOIN RDCDesc rc ON rc.Code = pqi.RSCAssetCla AND rc.Type_ = 60
WHERE ms.ID IN ('C', 'TOC', '@SIEME18', '@HONDA9')
ORDER BY por.ComName

/*
Combining PermID and other content sets
*/
--6) PermID & Ownership Top Owner for each QAID primary instrument
SELECT hold.Id,
       hold.ComName,
       hold.RIC,
       hold.OrgPermID,
       hold.InstrPermID,
       hold.InvestorId,
       hold.FullName,
       hold.InvTypeCode,
       hold.InvestorType,
       hold.LtstRepDate,
       hold.HoldDate,
       hold.ShsHld,
       hold.PctShoutHld,
       hold.ShsHldVal
FROM (
         SELECT vsmx.Id,
                por.ComName,
                prd.RIC,
                pir.OrgPermID,
                pir.InstrPermID,
                o2ir.InvestorId,
                o2ir.FullName,
                o2ir.InvTypeCode,
                o2c.Desc_ InvestorType,
                o2ir.LtstRepDate,
                d.HoldDate,
                d.ShsHld,
                d.PctShoutHld,
                d.ShsHldVal,
                ROW_NUMBER() OVER (PARTITION BY vsmx.id,o.InstrId ORDER BY d.PctShoutHld DESC ) RN
         FROM vw_SecurityMasterX vsmx
         JOIN PermSecMapX psmx
              ON psmx.SecCode = vsmx.SecCode AND psmx.RegCode = IIF(vsmx.typ = 1, 1, 0) AND psmx.EntType = 55
         JOIN PermQuoteRef pqr ON pqr.QuotePermID = psmx.EntPermID AND pqr.IsPrimary = 1
         JOIN PermRICData prd ON prd.QuotePermID = pqr.QuotePermID AND GETDATE() BETWEEN prd.StartDate AND prd.EndDate
         JOIN PermInstrRef pir ON pir.InstrPermID = pqr.InstrPermID
         JOIN PermOrgRef por ON por.OrgPermID = pir.OrgPermID
         LEFT JOIN Own2OwnerMap o ON o.InstrId = pir.InstrPermID
         LEFT JOIN Own2InvResume o2ir ON o2ir.LgcyInvestorId = o.LgcyInvestorId
         LEFT JOIN Own2CHoldDet d
                   ON d.OwnershipId = o.OwnershipId AND d.HoldDate <= GETDATE() AND d.EffectToDate >= GETDATE()
         LEFT JOIN Own2Code o2c ON o2c.Code = o2ir.InvTypeCode AND o2c.Type_ = 1
         WHERE vsmx.Id IN ('C', 'TOC', '@SIEME18', '@HONDA9') and d.HoldDate is not NULL
     ) hold
WHERE hold.rn = 1
ORDER BY ShsHldVal DESC


-- SELECT vsmx.Id,
--        por.ComName,
--        prd.RIC,
--        pir.OrgPermID,
--        pir.InstrPermID,
--        hold.InvestorId,
--        hold.FullName Investor,
--        hold.InvestorType,
--        hold.LtstRepDate,
--        hold.HoldDate,
--        hold.ShsHld,
--        hold.PctShoutHld,
--        hold.ShsHldVal
-- FROM vw_SecurityMasterX vsmx
-- JOIN PermSecMapX psmx
--      ON psmx.SecCode = vsmx.SecCode AND psmx.RegCode = IIF(vsmx.typ = 1, 1, 0) AND psmx.EntType = 55 AND psmx.Rank = (
--                                                                                                                          SELECT MIN(mp.Rank)
--                                                                                                                          FROM PermSecMapX mp
--                                                                                                                          WHERE mp.SecCode = psmx.SecCode AND
--                                                                                                                                mp.EntType = psmx.EntType AND
--                                                                                                                                mp.EntPermID = psmx.EntPermID
--                                                                                                                      )
-- JOIN PermQuoteRef pqr ON pqr.QuotePermID = psmx.EntPermID AND pqr.IsPrimary = 1
-- JOIN PermRICData prd ON prd.QuotePermID = pqr.QuotePermID AND GETDATE() BETWEEN prd.StartDate AND prd.EndDate
-- JOIN PermInstrRef pir ON pir.InstrPermID = pqr.InstrPermID
-- JOIN PermOrgRef por ON por.OrgPermID = pir.OrgPermID
-- OUTER APPLY ( -- Top Holder for each Instrument
--                 SELECT TOP 1 o.OwnershipId,
--                              o2ir.LgcyInvestorId,
--                              o2ir.InvestorId,
--                              o2ir.FullName,
--                              o2c.Desc_ InvestorType,
--                              o2ir.LtstRepDate,
--                              D.HoldDate,
--                              D.ShsHld,
--                              D.PctShoutHld,
--                              D.ShsHldVal
--                 FROM Own2OwnerMap o
--                 JOIN Own2InvResume o2ir ON o2ir.LgcyInvestorId = o.LgcyInvestorId
--                 JOIN Own2CHoldDet D
--                      ON D.OwnershipId = o.OwnershipId AND D.HoldDate <= GETDATE() AND D.EffectToDate >= GETDATE()
--                 JOIN Own2Code o2c ON o2c.Code = o2ir.InvTypeCode AND o2c.Type_ = 1
--                 WHERE o.InstrId = pir.InstrPermID AND D.PctShoutHld IS NOT NULL
--                 ORDER BY o.InstrId, PctShoutHld DESC
--             ) hold
-- WHERE vsmx.Id IN ('C', 'TOC', '@SIEME18', '@HONDA9')
-- ORDER BY ShsHldVal DESC

