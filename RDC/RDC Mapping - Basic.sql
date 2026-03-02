/*
	RDC Mapping Basic
	------------------------------------------------------------------------------
    RDC Org/Inst/Quote Mapping

	MAINTENANCE LOG
	DATE			DEVELOPER			ACTION				        NOTES
	------------------------------------------------------------------------------
	15-June-2023    J.Sluciak           CREATED
*/
GO
WITH RDCMap AS (
                   SELECT *, 1 AS RegCode FROM RDCSecMapX UNION SELECT *, 0 AS RegCode FROM RDCGSecMapX
               ),
     SecurtyMaster AS (-- QAID Security Master (combining all regions)
                   SELECT smx.SecCode, smx.Id, 1 RegCode
                   FROM SecMstrX smx
                   WHERE smx.Type_ = 1
                   UNION ALL
                   SELECT gsmx.SecCode, gsmx.Id, 0 RegCode
                   FROM GSecMstrX gsmx
               )
SELECT m.SecCode,
       m.Id,
       p.*,
       o.OrgId,
       o.ComName AS CompanyName,
       o.GEMPermID AS OrgPermID,
       (
           SELECT Desc_
           FROM RDCDesc
           WHERE Code = o.CntryOfIncCode AND Type_ = 30986
       ) AS CountryOfInc,
       (
           SELECT Desc_
           FROM RDCDesc
           WHERE Code = o.OrgTypeCode AND Type_ = 27115
       ) AS OrgType
FROM SecurtyMaster m
JOIN RDCMap p ON p.SecCode = m.SecCode AND p.RegCode = m.RegCode AND p.VenType = 57
JOIN RDCOrgInfo o ON o.OrgId = p.VenCode
WHERE m.Id IN ('C', '@HONDA9');
GO


/*
	RDC Instr Mapping
*/

WITH RDCMap AS (
                   SELECT *, 1 AS RegCode FROM RDCSecMapX UNION SELECT *, 0 AS RegCode FROM RDCGSecMapX
               ),
     SecurtyMaster AS (-- QAID Security Master (combining all regions)
                   SELECT smx.SecCode, smx.Id, 1 RegCode
                   FROM SecMstrX smx
                   WHERE smx.Type_ = 1
                   UNION ALL
                   SELECT gsmx.SecCode, gsmx.Id, 0 RegCode
                   FROM GSecMstrX gsmx
               )
SELECT mstr.SecCode,
       mstr.Id,
       rdcmap.*,
       inst.InstrID,
       inst.GemPermId AS InstrPermID,
       inst.ComName AS CompanyName,
       inst.InstrType,
       cat.Desc_ InstrCategory,
       stat.Desc_ InstrStatus,
       DATEADD(SS, csp.StartTime, csp.StartDate) AS CUSIP_Start,
       DATEADD(SS, csp.EndTime, csp.EndDate) AS CUSIP_End,
       csp.Value_ AS CUSIP
FROM SecurtyMaster mstr
JOIN RDCMap rdcmap ON rdcmap.SecCode = mstr.SecCode AND rdcmap.RegCode = mstr.RegCode AND rdcmap.VenType = 49
JOIN RDCInstrInfo inst ON inst.InstrID = rdcmap.VenCode
JOIN RDCCusipData csp
     ON csp.InstrID = inst.InstrID AND csp.Item IN (1, 2) -- 1: CusipWithOutChkDgt, 2: CinCusipWithOutChkDgt
JOIN RDCDesc cat ON cat.Code = inst.InstrCatCode AND cat.Type_ = 59
JOIN RDCDesc stat ON stat.Code = inst.InstrStatusCode AND stat.Type_ = 52
WHERE mstr.Id IN ('C', '@HONDA9');
GO


/*
	RDC Quote Mapping
*/
WITH RDCMap AS (
                   SELECT *, 1 AS RegCode FROM RDCSecMapX UNION SELECT *, 0 AS RegCode FROM RDCGSecMapX
               ),
     SecurtyMaster AS (-- QAID Security Master (combining all regions)
                   SELECT smx.SecCode, smx.Id, 1 RegCode
                   FROM SecMstrX smx
                   WHERE smx.Type_ = 1
                   UNION ALL
                   SELECT gsmx.SecCode, gsmx.Id, 0 RegCode
                   FROM GSecMstrX gsmx
               )
SELECT mstr.SecCode,
       mstr.Id,
       rdcmap.*,
       qt.QuoteID,
       qt.GemPermId AS QuotePermID,
       qt.InstrID,
       qt.ComName AS CompanyName,
       qt.QuoteISOCurrCode,
       cat.Desc_ QuoteCategory,
       stat.Desc_ QuoteStatus,
       qt.Ticker,
       qt.Mic,
       qt.Opol
FROM SecurtyMaster mstr
JOIN RDCMap rdcmap ON rdcmap.SecCode = mstr.SecCode AND rdcmap.RegCode = mstr.RegCode AND rdcmap.VenType = 55
JOIN RDCQuoteInfo qt ON qt.QuoteID = rdcmap.VenCode
JOIN RDCDesc cat ON cat.Code = TRIM(qt.QUOTECATCODE) AND cat.Type_ = 59
JOIN RDCDesc stat ON stat.Code = qt.QUOTESTATUSCODE AND stat.Type_ = 52
WHERE mstr.Id IN ('C', '@HONDA9');
GO

/*
    RIC History
*/
SELECT * FROM RDCRICData WHERE QuoteID = 723859; -- Honda
SELECT * FROM RDCRICData WHERE QuoteID = 1093400; -- Citigroup


/*
    SEDOL History
*/
SELECT * FROM RDCSedolData WHERE QuoteID = 723859; -- Honda
SELECT * FROM RDCSedolData WHERE QuoteID = 1093400;-- Citigroup