/*
	RDC Mapping Datastream
	------------------------------------------------------------------------------
    Map RDC Quote to Datastream DSCode

	MAINTENANCE LOG
	DATE			DEVELOPER			ACTION				        NOTES
	------------------------------------------------------------------------------
	12-July-2023	J.Sluciak			CREATED
*/

GO
--RDC Quote to Datastream DSCode using RDC History tables
SELECT qt.QuoteID,
       qt.GemPermId AS QuotePermID,
       qt.Ticker,
       qt.Mic,
       hml.Item,
       t.Name_ AS ItemName,
       hml.SeqNo,
       hml.LangCode,
       hml.StartDate,
       hml.EndDate,
       hml.Value_ AS DsCode,
       di.*
FROM RDCQuoteInfo qt
JOIN RDCHistMLData hml ON hml.EntityID = qt.QuoteID AND hml.Item = 114811 -- DsCode
JOIN RDCItem t ON t.Item = hml.Item
JOIN DS2CtryQtInfo di ON di.DsCode = hml.Value_
WHERE qt.QuoteID = 1090370;
GO


-- Datastream Mapping using mapping tables
WITH RDCMap AS (
                   SELECT SecCode, VenCode, Rank, Exchange, StartDate, EndDate, 1 AS RegCode
                   FROM RDCSecMapX
                   WHERE VenType = 55
                   UNION
                   SELECT SecCode, VenCode, Rank, Exchange, StartDate, EndDate, 0 AS RegCode
                   FROM RDCGSecMapX
                   WHERE VenType = 55
               ),
     SecurtyMaster AS (
                   SELECT smx.SecCode, smx.Id, 1 RegCode
                   FROM SecMstrX smx
                   WHERE smx.Type_ = 1
                   UNION ALL
                   SELECT gsmx.SecCode, gsmx.Id, 0 RegCode
                   FROM GSecMstrX gsmx
               ),
     SecurityMap AS (
                   SELECT smapx.SecCode,
                          smapx.VenCode,
                          smapx.Rank,
                          smapx.Exchange,
                          smapx.StartDate,
                          smapx.EndDate,
                          1 RegCode
                   FROM SecMapX smapx
                   WHERE smapx.VenType = 33
                   UNION ALL
                   SELECT gmapx.SecCode,
                          gmapx.VenCode,
                          gmapx.Rank,
                          gmapx.Exchange,
                          gmapx.StartDate,
                          gmapx.EndDate,
                          0 RegCode
                   FROM GSecMapX gmapx
                   WHERE gmapx.VenType = 33
               ),
     DSMap AS (
                   SELECT mapx.SecCode,
                          mapx.VenCode,
                          mapx.Rank,
                          mapx.Exchange,
                          mapx.StartDate,
                          mapx.EndDate,
                          mapx.RegCode
                   FROM (
                            SELECT *, ROW_NUMBER() OVER (PARTITION BY SecCode,RegCode,Exchange ORDER BY Rank) AS reRank
                            FROM SecurityMap mapx
                        ) mapx
                   WHERE mapx.reRank = 1

               )
SELECT mstr.SecCode,
       mstr.Id,
       mstr.RegCode,
       rdcmap.VenCode RDCMAP_VENCODE,
       rdcmap.Rank RDCMAP_RANK,
       rdcmap.Exchange RDCMAP_EXCHANGE,
       rdcmap.StartDate RDCMAP_STARTDATE,
       rdcmap.EndDate RDCMAP_ENDDATE,
       qt.QuoteID,
       qt.GemPermId AS QuotePermID,
       qt.InstrID,
       qt.ComName AS CompanyName,
       qt.QuoteISOCurrCode,
       cat.Desc_ QuoteCategory,
       stat.Desc_ QuoteStatus,
       qt.Ticker,
       qt.Mic,
       qt.Opol,
       ds.VenCode DSMAP_VENCODE,
       ds.Rank DSMAP_RANK,
       ds.Exchange DSMAP_EXCHANGE,
       ds.StartDate DSMAP_STARTDATE,
       ds.EndDate DSMAP_ENDDATE,
       info.InfoCode,
       info.DsCode,
       info.DsSecCode,
       info.Region,
       info.IsPrimQt,
       info.DsQtName,
       info.DsMnem,
       info.StatusCode,
       info.TypeCode,
       info.PrimISOCurrCode
FROM SecurtyMaster mstr
JOIN RDCMap rdcmap ON rdcmap.SecCode = mstr.SecCode AND rdcmap.RegCode = mstr.RegCode
JOIN RDCQuoteInfo qt ON qt.QuoteID = rdcmap.VenCode
JOIN RDCDesc cat ON cat.Code = TRIM(qt.QuoteCatCode) AND cat.Type_ = 59
JOIN RDCDesc stat ON stat.Code = qt.QuoteStatusCode AND stat.Type_ = 52
JOIN DSMap ds ON ds.SecCode = mstr.SecCode AND ds.RegCode = mstr.RegCode AND ds.Exchange = rdcmap.Exchange
JOIN DS2CtryQtInfo info ON info.InfoCode = ds.VenCode
WHERE mstr.Id = '@VODAF1'
ORDER BY rdcmap.Rank