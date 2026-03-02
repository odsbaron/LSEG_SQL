/*
    RDC Various Identifiers
    ------------------------------------------------------------------------------
    Pull various identifier details (current valutes only) availabe in RDC for a
    list of QAID's

    NOTE* IBES Ticker can be mapped from either the InstrID or QuoteID
    
    If mapping directly to IBES v2 content, using this SQL query, it is
    recommended to maping using the OrgPermID, InstrPermID, IBESTicker or 
    combo thereof.

    MAINTENANCE LOG
    DATE            DEVELOPER           ACTION                      NOTES
    ------------------------------------------------------------------------------
    15-June-2023    J.Sluciak           CREATED
    2-Feb-2024      J.Sluciak           UPDATE                      Quote will be either ValQuotePI or PrimTrdQtPI.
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
               ),
     RDCData AS (
                   SELECT m.SecCode,
                          m.Id,
                          o.ComName AS [Name],
                          REPLACE(itm.Name_, 'PI', '') QuoteType,
                          qt.QuoteID,
                          qt.GemPermId AS QuotePermID,
                          i.InstrID,
                          i.GemPermId AS InstrPermID,
                          o.OrgId,
                          o.GEMPermID AS OrgPermID,
                          o.NDAOrgID,
                          ric.RIC,
                          sedol.Sedol,
                          cusip.Value_ AS CUSIP,
                          isin.Value_ AS ISIN,
                          ibes.Value_ AS IBESTicker,
                          ws.Value_ AS WsID,
                          ticker.Value_ AS Ticker,
                          repno.Value_ AS RepNo,
                          ds.Value_ AS DsCode,
                          lei.Value_ AS LEI,
                          ROW_NUMBER() OVER (PARTITION BY i.InstrID ORDER BY ibes.Value_ DESC,qtpi.Item DESC) AS [Rank]
                   FROM SecurtyMaster m
                   JOIN RDCMap p ON p.SecCode = m.SecCode AND p.RegCode = m.RegCode AND p.VenType = 55 AND p.[Rank] = 1
                   JOIN RDCQuoteInfo q ON q.QuoteID = p.VenCode
                   JOIN RDCInstrInfo i ON i.InstrID = q.InstrID
                   JOIN RDCHistLNData qtpi ON qtpi.EntityID = i.InstrID AND qtpi.Item IN (27315, 82975) AND
                                              qtpi.EndDate IS NULL --ValuationQuotePI, PrimaryTradedQuotePI
                   JOIN RDCItem itm ON itm.Item = qtpi.Item
                   JOIN RDCQuoteInfo qt ON qt.QuoteID = qtpi.Value_ AND qt.InstrID = i.InstrID
                   JOIN RDCOrgInfo o ON o.OrgId = i.OrgID
                       -- RIC
                   LEFT JOIN RDCRICData ric ON ric.QuoteID = qt.QuoteID AND ric.EndDate IS NULL
                       -- SEDOL
                   LEFT JOIN RDCSedolData sedol ON sedol.QuoteID = qt.QuoteID AND sedol.EndDate IS NULL
                       -- CUSIP
                   LEFT JOIN RDCCusipData cusip
                             ON cusip.InstrID = i.InstrID AND cusip.Item IN (27211, 27203) AND cusip.EndDate IS NULL
                       -- ISIN
                   JOIN RDCIsinData isin ON isin.InstrID = i.InstrID AND isin.Item = 27229 AND isin.EndDate IS NULL
                       -- Worldscope
                   LEFT JOIN RDCHistSSData ws ON ws.EntityID = i.InstrID AND ws.Item = 82952 AND ws.EndDate IS NULL
                       -- Ticker
                   LEFT JOIN RDCHistMLData ticker
                             ON ticker.EntityID = qt.QuoteID AND ticker.Item = 32970 AND ticker.EndDate IS NULL
                       -- DsCode
                   LEFT JOIN RDCHistSSData ds ON ds.EntityID = i.InstrID AND ds.Item = 114805 AND ds.EndDate IS NULL
                       -- RepNo
                   LEFT JOIN RDCSSData repno ON repno.EntityID = o.OrgId AND repno.Item = 110608
                       -- LEI
                   LEFT JOIN RDCHistMSData lei
                             ON lei.EntityID = o.OrgId AND lei.Item = 135394 AND lei.EndDate IS NULL -- CIDGen (Deals)
                       -- IBES Ticker
                   OUTER APPLY (
                                   SELECT TOP 1 *
                                   FROM (
                                            SELECT *
                                            FROM RDCEntityMap map
                                            WHERE EntityTypeCode1 = 1 -- Org
                                              AND EntityTypeCode2 = 10 -- Estimate
                                              AND EntityId1 = o.OrgId
                                            UNION
                                            SELECT *
                                            FROM RDCEntityMap map
                                            WHERE EntityTypeCode1 = 2 -- Instr
                                              AND EntityTypeCode2 = 10 -- Estimate
                                              AND EntityId1 = i.InstrID
                                            UNION
                                            SELECT *
                                            FROM RDCEntityMap map
                                            WHERE EntityTypeCode1 = 3 -- Quote
                                              AND EntityTypeCode2 = 10 -- Estimate
                                              AND EntityId1 = qt.QuoteID
                                        ) map
                               ) est
                   LEFT JOIN RDCSSData ibes ON ibes.EntityID = est.EntityId2 AND ibes.Item = 111645
                   WHERE m.Id IN ('IBM', 'C', '@HONDA9', 'MSFT', 'AAPL', 'TOC', 'AMZN', '@LONDO53')
               )

SELECT *
FROM RDCData
WHERE [Rank] = 1;