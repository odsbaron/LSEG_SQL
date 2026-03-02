/*
	RDC Ord Mapped to Street Events
	------------------------------------------------------------------------------
    Map RDC Orgnaization to Street Events

	MAINTENANCE LOG
	DATE			DEVELOPER			ACTION				        NOTES
	------------------------------------------------------------------------------
	15-June-2023	A.Jacobs			CREATED

*/


SELECT cevnts.InstrID,
       cevnts.InstrPermID,
       cevnts.OrgId,
       cevnts.NDAOrgID,
       cevnts.OrgPermId,
       cevnts.CmpId,
       cevnts.CompanyName,
       cevnts.FY,
       cevnts.Qtr,
       cevnts.EventType,
       cevnts.EventId,
       cevnts.EventPermID,
       cevnts.EventName,
       cevnts.StartDt,
       cevnts.StartDtAnnounce,
       cevnts.StartDtIsEst,
       cevnts.EndDt,
       cevnts.EndDtAnnounce,
       cevnts.EndDtIsEst,
       cevnts.Source_,
       cevnts.LastUpdatedAt,
       cevnts.CreationDt,
       cevnts.TransMDStatus,
       cevnts.TransMDDelivery,
       cevnts.EventNotes,
       cevnts.BriefMDStatus
FROM (
         SELECT inst.InstrID,
                inst.GemPermId InstrPermID,
                org.OrgId,
                org.NDAOrgID,
                cinfo.OrgPermId,
                cinfo.CmpId,
                cinfo.CompanyName,
                evnt.FY,
                evnt.Qtr,
                evtyp.Desc_ EventType,
                evnt.EventId,
                evnt.SEMId EventPermID,
                evnt.EventName,
                evnt.StartDt,
                sdtyp.Desc_ StartDtAnnounce,
                evnt.StartDtIsEst,
                evnt.EndDt,
                edtyp.Desc_ EndDtAnnounce,
                evnt.EndDtIsEst,
                evnt.Source_,
                evnt.LastUpdatedAt,
                evnt.CreationDt,
                evnt.TransMDStatus,
                evnt.TransMDDelivery,
                evnt.EventNotes,
                evnt.BriefMDStatus
         FROM RDCInstrInfo inst
         JOIN RDCOrgInfo org ON org.OrgId = inst.OrgID
         JOIN SECmpInfo cinfo ON cinfo.OrgPermId = org.GEMPermID
         JOIN SEHosts hsts ON hsts.CmpId = cinfo.CmpId
         JOIN SEInfo evnt ON evnt.EventId = hsts.EventId
         LEFT JOIN SECode evtyp ON evtyp.Code = evnt.TypeId AND evtyp.Type_ = 3
         LEFT JOIN SEDesc sdtyp ON sdtyp.Code = evnt.StartDtType AND sdtyp.Type_ = 1
         LEFT JOIN SEDesc edtyp ON edtyp.Code = evnt.EndDtType AND edtyp.Type_ = 1
     ) cevnts
WHERE cevnts.InstrID = 331724 --AAPL
ORDER BY cevnts.StartDt DESC, cevnts.LastUpdatedAt DESC, cevnts.FY DESC, cevnts.EventId;