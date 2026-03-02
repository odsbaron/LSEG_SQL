/*
	RDC CONSOLIDATED RICS
	--------------------------------------------
		Map RDC to EJV using NDAOrgID and EJVAssetID

	MAINTENANCE LOG
	DATE			DEVELOPER			ACTION				NOTES
	------------------------------------------------------------------------------
	3-Nov-2023		A.Jacobs			CREATED				

*/
--Using NDAOrgID
SELECT org.OrgId,
       org.GEMPermID OrgPermID,
       org.ComName Issuer,
       org.NDAOrgID,
       sinfo.InstrCode,
       sinfo.IssName,
       stat.Desc_ Issue_Status,
       itype.Desc_ Issue_Type, --Broader Issue Type Classification
       dbtityp.Desc_ Debt_Issue_Type, --Securty Type Classification
       CAST(sinfo.MatDate AS date) MatDate,
       sinfo.CurrCpnRate Cpn_Rate,
       sinfo.DebtISOCurCode,
       trc.Desc_ Trace_Eligble,
       dflng.Desc_ Debt_Filing_Status,
       offmkt.Desc_ Offg_Mkt_Type,
       sinfo.InstrCode,
       sinfo.EJVAssetID,
       sinfo.GEMInstrID Ejv_Instrpermid,
       mdys.Desc_ Moodys_Snrty,
       src.Desc_ Debt_Source,
       prog.Desc_ Program_Type,
       phy.Desc_ Phys_Form_Trade, --Form in which trades in Secondary Market
       sinfo.WithhldgTaxRate,
       nyld.Desc_ Ntv_Yld_Type, --formula for price/yld calculations
       syld.Desc_ Std_Yld_Type, -- formula for standardized price/yld calcs across diff security types
       CAST(sinfo.IssStatusEffDate AS date) Issue_Status_Effdate,
       CAST(sinfo.InitAccDate AS date) Init_Acc_Date, -- Date in which interest on bond begins accruing
       CAST(sinfo.IsDeleted AS bit) Is_Deleted,
       CAST(sinfo.DelDate AS date) Delete_Date,
       sinfo.DelTime
FROM RDCOrgInfo org
JOIN FIEJVOrgIdent oid ON oid.Value_ = org.NDAOrgID AND oid.Item = 5 --RDCOrgID (NDAOrgID)
JOIN FIEJVOrgInfo oinfo ON oinfo.OrgCode = oid.OrgCode
JOIN FIEJVSecInfo sinfo ON sinfo.IssrGEMOrgId = oinfo.GemOrgID
    --Decipher Static Codes
LEFT JOIN FIEJVDesc offmkt ON offmkt.Code = sinfo.OffgMktCode AND offmkt.Type_ = 6
LEFT JOIN FIEJVDesc itype ON itype.Code = sinfo.IssTypeCode AND itype.Type_ = 29
LEFT JOIN FIEJVDesc mdys ON mdys.Code = sinfo.MoodysSnrtyCode AND mdys.Type_ = 41
LEFT JOIN FIEJVDesc trc ON trc.Code = sinfo.TraceEligCode AND trc.Type_ = 72
LEFT JOIN FIEJVCode dflng ON dflng.Code = sinfo.DebtFlngStaCode AND dflng.Type_ = 11
LEFT JOIN FIEJVDesc dbtityp ON dbtityp.Code = sinfo.DebtIssTypeCode AND dbtityp.Type_ = 39
LEFT JOIN FIEJVDesc prog ON prog.Code = sinfo.ProTypeCode AND prog.Type_ = 51
LEFT JOIN FIEJVDesc phy ON phy.Code = sinfo.PhyFormCode AND phy.Type_ = 27
LEFT JOIN FIEJVDesc src ON src.Code = sinfo.DebtSrcCode AND src.Type_ = 71
LEFT JOIN FIEJVDesc nyld ON nyld.Code = sinfo.NtvYldTypeCode AND nyld.Type_ = 80
LEFT JOIN FIEJVDesc syld ON syld.Code = sinfo.StdYldTypeCode AND syld.Type_ = 80
LEFT JOIN FIEJVDesc stat ON stat.Code = sinfo.IssStatusCode AND stat.Type_ = 5
WHERE org.OrgId = 27564-- Honda Motors
ORDER BY sinfo.MatDate DESC, sinfo.IssStatusEffDate DESC, sinfo.InitAccDate DESC, sinfo.DelDate DESC, sinfo.InstrCode;


--Using EJVAssetID
SELECT sinfo.InstrCode AS EJVInstrCode,
       sinfo.IssName AS EJVIssueName,
       CAST(sinfo.MatDate AS date) MaturityDate,
       sinfo.IssTypeCode,
       sinfo.EJVAssetID,
       org.GEMPermID AS OrgPermID,
       org.ComName AS CompanyName
FROM FIEJVSecInfo sinfo
JOIN RDCHistMSData ejvid ON ejvid.Value_ = sinfo.EJVAssetID AND ejvid.Item = 28184 -- EJV Asset ID
JOIN RDCInstrInfo inst ON inst.InstrID = ejvid.EntityID
JOIN RDCOrgInfo org ON org.OrgId = inst.OrgID
WHERE org.OrgId = 27564 -- Honda Motors
ORDER BY sinfo.MatDate DESC, sinfo.InstrCode;