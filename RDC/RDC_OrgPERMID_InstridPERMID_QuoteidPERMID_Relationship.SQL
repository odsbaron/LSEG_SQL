/*
	PermID Relationship
	------------------------------------------------------------------------------
	--THIS QUERY SHOWS THE 3 -TIER HIREARCHICAL DESIGN OF RDC STRUCTURE
    --THIS QUERY NAVIGATES THROUGH DIFFERENT INSTR IDS AND QUOTE IDS FOR A GIVEN ORGID.


	MAINTENANCE LOG
	DATE			DEVELOPER			ACTION		NOTES
	------------------------------------------------------------------------------
	2023-04-11      Andrew Jacobs       Created
*/
DECLARE @orgid bigint=55482;

SELECT *
FROM (
         SELECT 'Organization' Hierarchy,
                org.OrgId RDC_ID,
                org.ComName Name_,
                stat.Desc_ Status,
                typ.Desc_ Type_,
                org.ISOCurrCode,
                org.GEMPermID PermID,
                hln.StartDate,
                hln.EndDate
         FROM RDCOrgInfo org
         LEFT JOIN RDCHistLNData hln ON hln.EntityID = OrgId AND hln.Item = 114364 --OrgPermID History
         JOIN RDCDesc stat ON stat.Code = org.OrgStatus AND stat.Type_ = 31137
         JOIN RDCDesc typ ON typ.Code = org.OrgTypeCode AND typ.Type_ = 27115
         WHERE org.OrgId = @orgid
         UNION ALL
         SELECT 'Instrument' Hierarchy,
                inst.InstrID RDC_ID,
                inst.ComName Name_,
                stat.Desc_ Status,
                inst.InstrType Type_,
                inst.IssueISOCurrCode ISOCurrCode,
                inst.GemPermId PermID,
                hln.StartDate,
                hln.EndDate
         FROM RDCOrgInfo org
         JOIN RDCInstrInfo inst ON inst.OrgID = org.OrgId
         LEFT JOIN RDCHistLNData hln ON hln.EntityID = inst.InstrID AND hln.Item = 114807 --InstrPermID History
         LEFT JOIN RDCDesc stat ON stat.Code = inst.InstrStatusCode AND stat.Type_ = 52 --Quote/Instr Status
         WHERE org.OrgId = @orgid AND inst.GemPermId IS NOT NULL
         UNION ALL
         SELECT 'Quote' Hierarchy,
                qt.QuoteID RDC_ID,
                qt.ComName Name_,
                stat.Desc_ Status,
                qt.QuoteType Type_,
                qt.QuoteISOCurrCode ISOCurrCode,
                qt.GemPermId PermID,
                hms.StartDate,
                hms.EndDate
         FROM RDCOrgInfo org
         JOIN RDCInstrInfo inst ON inst.OrgID = org.OrgId
         JOIN RDCQuoteInfo qt ON qt.InstrID = inst.InstrID
         LEFT JOIN RDCHistMSData hms ON hms.EntityID = qt.QuoteID AND hms.Item = 114815 --QuotePermID History
         LEFT JOIN RDCDesc stat ON stat.Code = qt.QuoteStatusCode AND stat.Type_ = 52 --Quote/Instr Status
         WHERE org.OrgId = @orgid AND qt.GemPermId IS NOT NULL
     ) ph
ORDER BY Type_, StartDate, RDC_ID