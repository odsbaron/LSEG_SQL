/*
	RDC: PRIMARY TRADING RIC VS REUTERS EDITORIAL PRIMARY RIC (EDCO)
	------------------------------------------------------------------------------
	--THIS QUERY RETURNS PRIMARY TRADING RIC AND REUTERS EDITORIAL PRIMARY RIC (EDCO) FOR A GIVEN INSTRID.
        
          		
	MAINTENANCE LOG
	DATE			DEVELOPER			ACTION		NOTES
	------------------------------------------------------------------------------
	2018-07-25		RAM GANESAN	      CREATED
	2024-01-26      Andrew Jacobs     Refactor and Simplify
*/
GO
DECLARE @instrid bigint=66042413;

SELECT rics.InstrID,
       rics.InstrPermID,
       rics.ComName,
       rics.QuoteID,
       rics.QuotePermID,
       rics.RIC,
       rics.ITEM,
       rics.Desc_
FROM (
         SELECT mlt2.InstrID,
                mlt2.InstrPermID,
                mlt2.ComName,
                mlt2.QuoteID,
                mlt2.QuotePermID,
                mlt2.RIC,
                mlt2.ITEM,
                itm.Desc_,
                ROW_NUMBER() OVER (PARTITION BY mlt2.InstrPermID,mlt2.ITEM ORDER BY mlt2.ITEM) RN
         FROM (
                  SELECT melt.InstrID,
                         melt.InstrPermID,
                         melt.ComName,
                         melt.QuoteID,
                         melt.QuotePermID,
                         melt.Prim_Trd_RIC,
                         melt.Editorial_Prim_RIC,
                         melt.ITEM
                  FROM (
                           SELECT inst.InstrID,
                                  qt.GemPermId InstrPermID,
                                  inst.ComName,
                                  qt.QuoteID,
                                  qt.GemPermId QuotePermID,
                                  CAST(ric.RIC AS nvarchar(max)) Prim_Trd_RIC,
                                  CAST(hms.Value_ AS nvarchar(max)) Editorial_Prim_RIC,
                                  hln.Item Trd,
                                  hms.Item Edit
                           FROM RDCInstrInfo inst
                           LEFT JOIN RDCHistLNData hln
                                     ON hln.EntityID = inst.InstrID AND hln.Item = 27315 AND hln.EndDate IS NULL
                           LEFT JOIN RDCQuoteInfo qt ON qt.InstrID = inst.InstrID AND qt.QuoteID = hln.Value_
                           LEFT JOIN RDCRICData ric ON ric.QuoteID = qt.QuoteID AND
                                                       GETDATE() BETWEEN hln.StartDate AND ISNULL(hln.EndDate, GETDATE())
                           LEFT JOIN RDCHistMSData hms
                                     ON hms.EntityID = inst.OrgID AND hms.Item = 27051 AND hms.EndDate IS NULL
                           WHERE inst.InstrID = @instrid
                       ) rics UNPIVOT ( ITEM FOR ItemType IN (Trd,Edit) ) melt
              ) rics UNPIVOT ( RIC FOR RICTYPE IN (Prim_Trd_RIC,Editorial_Prim_RIC)) mlt2
         JOIN RDCItem itm ON itm.Item = mlt2.ITEM
     ) rics
WHERE rics.RN = 1