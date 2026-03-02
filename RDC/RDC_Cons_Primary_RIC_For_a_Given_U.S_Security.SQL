/*
	PRIMARY & CONSOLIDATED RIC FOR U.S SECURITIES
	------------------------------------------------------------------------------
	--THIS QUERY RETURNS BOTH PRIMARY AND CONSILIDATED RIC FOR A GIVEN QAID FOR U.S COMPANIES.
        
          		
	MAINTENANCE LOG
	DATE			DEVELOPER			ACTION		NOTES
	------------------------------------------------------------------------------
	2018-07-23		RAM GANESAN	      CREATED
	2023-04-11		Andrew Jacobs	  Simplified SQL

*/


SELECT smx.Id,
       smx.Name,
       inst.InstrID,
       inst.GemPermId InstrPermID,
       qt.QuoteID,
       qt.GemPermId QuotePermID,
       ric.StartDate,
       ric.EndDate,
       ric.RIC,
       CAST(IIF(hln.Item = 27315, 1, 0) AS bit) is_Valutaion,
       CAST(IIF(hln.Item = 82975, 1, 0) AS bit) is_Primary_Traded
FROM RDCInstrInfo inst
LEFT JOIN RDCHistLNData hln ON hln.EntityID = inst.InstrID AND hln.Item IN (27315, 82975)--ValuationQuotePI, PrimaryTradedQuotePI
    AND hln.EndDate IS NULL
LEFT JOIN RDCQuoteInfo qt ON qt.QuoteID = hln.Value_ AND qt.InstrID = inst.InstrID
LEFT JOIN RDCRICData ric ON ric.QuoteID = qt.QuoteID
LEFT JOIN RDCSecMapX rmapx ON rmapx.VenCode = qt.QuoteID AND rmapx.VenType = 55
LEFT JOIN SecMstrX smx ON smx.SecCode = rmapx.SecCode
WHERE smx.Id IN ('IBM', 'MSFT', 'CSCO', 'AAPL')
ORDER BY Id, StartDate