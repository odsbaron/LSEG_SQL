/*
	RDC LOT SIZE 
	------------------------------------------------------------------------------
	--THIS QUERY RETURNS THE CURRENT LOT SIZE FOR A GIVEN GLOBAL SECURITY AND IT'S AVAILABILITY DEPENDS ON THE MARKET.
        
          		
	MAINTENANCE LOG
	DATE			DEVELOPER			ACTION		NOTES
	------------------------------------------------------------------------------
	2018-07-13		RAMSUNDAR GANESAN	      CREATED
	2023-04-11      Andrew Jacobs       Simplify SQL
*/


SELECT gsmx.Id,
       gsmx.Name,
       gsmx.Sedol,
       inst.InstrID,
       inst.GemPermId INSTRPERMID,
       qt.QuoteID,
       qt.GemPermId QUOTEPERMID,
       lotsz.Value_ LOT_SIZE
FROM RDCInstrInfo inst
LEFT JOIN RDCHistLNData hln ON hln.EntityID = inst.InstrID AND hln.Item = 27281 --Primary Quote
    AND hln.EndDate IS NULL
LEFT JOIN RDCQuoteInfo qt ON qt.InstrID = inst.InstrID AND qt.QuoteID = hln.Value_
LEFT JOIN RDCFData lotsz ON lotsz.EntityID = qt.QuoteID AND lotsz.Item = 115340 -- Current Lot Size
LEFT JOIN RDCGSecMapX rgmapx ON rgmapx.VenCode = qt.QuoteID AND rgmapx.VenType = 55
LEFT JOIN GSecMstrX gsmx ON gsmx.SecCode = rgmapx.SecCode
WHERE gsmx.Id IN ('@SAOCA1', '@HONDA9', '@NISSA15')
ORDER BY Id