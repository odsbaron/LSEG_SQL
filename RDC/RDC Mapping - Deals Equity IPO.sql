/*
	RDC Mapping Datastream
	------------------------------------------------------------------------------
    Map RDC OrgID to Deals Equity IPO

	MAINTENANCE LOG
	DATE			DEVELOPER			ACTION				        NOTES
	------------------------------------------------------------------------------
	15-June-2023	A.Jacobs			CREATED

*/

--RDC mapped to IPO date
SELECT org.GEMPermID OrgPermID,
       org.OrgId,
       org.ComName,
       rd2.Desc_ Status,
       rd.Desc_ OrgType_,
       i.GEMPermID UltParentOrgPermID,
       i.OrgId UltParent_PI,
       phist.StartDate PermID_StartDate,
       oinfo.IsPublic,
       ipo.FilingDate,
       ipo.TransDate,
       oinfo.IPODate
FROM RDCOrgInfo org
LEFT JOIN PermOrgInfo oinfo ON oinfo.OrgPermID = org.GEMPermID AND oinfo.AddrTypeCode = 1
LEFT JOIN RDCHistLNData phist ON phist.EntityID = org.OrgId AND phist.Item = 114364 --PermID History
LEFT JOIN ( --Map to Deals for IPO Date
              SELECT i.GEMPermID, deti.TransDate, deti.FilingDate
              FROM RDCOrgInfo i
              JOIN DLPermInfo dpi ON dpi.IPermID = i.GEMPermID
              JOIN DLEqTransInfo deti ON deti.TransactionId = dpi.TransactionId AND deti.SeqNum = dpi.SeqNum
              JOIN DLEqTransData detd
                   ON detd.TransactionId = dpi.TransactionId AND detd.Item = 15 AND detd.Value_ = 'IPO' AND
                      detd.SeqNum = deti.SeqNum
          ) ipo ON ipo.GEMPermID = org.GEMPermID
JOIN RDCDesc rd ON rd.Code = org.OrgTypeCode AND rd.Type_ = 27115
JOIN RDCDesc rd2 ON rd2.Code = org.OrgStatus AND rd2.Type_ = 31137 --RoletoIssueStatus Code
LEFT JOIN RDCHistLNData rhld2 ON rhld2.EntityID = org.OrgId AND rhld2.Item = 34659 -- Ultimate Parent
    AND rhld2.EndDate IS NULL
LEFT JOIN RDCOrgInfo i ON i.OrgId = phist.Value_
WHERE org.OrgId = 27863696 --Alphabet Inc.