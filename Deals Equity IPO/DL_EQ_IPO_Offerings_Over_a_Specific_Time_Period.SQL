/*
    -------------------------------------------------------------------
	DEALS EQUITY IPO OFFERINGS OVER A SPEFICIC TIME PERIOD
	-------------------------------------------------------------------
	
	THE BELOW QUERY SHOW COVERAGE CHECK FOR DEALS EQUITY IPO
	LICENSES NEEDED FOR THIS QUERY: 
		DEALS EQUITY GLOBAL
		DEALS IPO GLOBAL
	QUERY PROVIDES EQUITY DEALS OVER SPECIFIC TIME PERIOD
	QUERY CAN BE CONSTRAINED TO SPECIFIC EQUITY ISSUE TYPE
	ORDER CAN BE BY ISSUE DATE, ISSUER/BORROWER’S NATION OF HEADQUARTERS, ISSUER/BORROWER MACRO INDUSTRY, PROCEEDS ALL MKTS ($ MIL.)
	MAINTENANCE LOG
		DATE			DEVELOPER			ACTION		NOTES
		-------------------------------------------------------------------
		AUG 2020		J CLIFFORD			CREATED
*/

DECLARE @DATE smalldatetime = DATEADD(DAY, -100, GETDATE())

SELECT eqdta.Value_ AS EQUITYISSUETYPE,
       CASE
           WHEN eqdta.Value_ = 'AB'
               THEN 'ASSET-BACKED'
           WHEN eqdta.Value_ = 'AS'
               THEN 'AGENCY, SUPRANATIONAL, AND SOVEREIGN'
           WHEN eqdta.Value_ = 'CVT'
               THEN 'CONVERTIBLE'
           WHEN eqdta.Value_ = 'EM'
               THEN 'EMERGING MARKET CORPORATE'
           WHEN eqdta.Value_ = 'FC'
               THEN 'FEDERAL CREDIT AGENCY'
           WHEN eqdta.Value_ = 'FO'
               THEN 'FOLLOW-ON'
           WHEN eqdta.Value_ = 'HY'
               THEN 'HIGH YIELD CORPORATE'
           WHEN eqdta.Value_ = 'IG'
               THEN 'INVESTMENT GRADE CORPORATE'
           WHEN eqdta.Value_ = 'IPO'
               THEN 'INTITAL PUBLIC OFFERING'
           WHEN eqdta.Value_ = 'MB'
               THEN 'MORTGAGE-BACKED'
       END AS EQUITYISSUE,
       eqinfo.TransactionId,
       eqinfo.IssuerName,
       eqinfo.SeqNum,
       eqinfo.TransDate,
       dltyp.Desc_ AS TRANSTYPEDESC,
       eqinfo.FilingDate,
       shrtyp.Desc_ AS SHARETYPEDESC,
       isstyp.Desc_ AS ISSUETYPEDESC,
       invtyp.Desc_ AS INVTYPEDESC,
       eqinfo.ProceedsOverSold,
       eqinfo.TotProceedsOverSold,
       natcd.Desc_ AS DOMNATIONDESC,
       mcroind.Desc_ AS MACROINDDESC
FROM DLEqTransInfo eqinfo
JOIN DLEqTransData eqdta ON eqinfo.TransactionId = eqdta.TransactionId AND eqdta.Item = 15 -- ISSUETYPE
LEFT JOIN DLCode trnstyp ON eqinfo.TransTypeCode = trnstyp.Code AND trnstyp.Type_ = 26 -- TRANSTYPECODE
LEFT JOIN DLDesc dltyp ON trnstyp.Desc_ = dltyp.Code AND dltyp.Type_ = 26 -- DEALTYPECODE
LEFT JOIN DLCode shrtyp ON eqinfo.ShareTypeCode = shrtyp.Code AND shrtyp.Type_ = 17 -- SHARETYPECODE
LEFT JOIN DLCode isstyp ON eqinfo.IssueTypeCode = isstyp.Code AND isstyp.Type_ = 18 -- ISSUETYPECODE
LEFT JOIN DLCode invtyp ON eqinfo.InvTypeCode = invtyp.Code AND invtyp.Type_ = 22 -- INVTYPECODE
LEFT JOIN DLCode domcd ON eqinfo.DomNationCode = domcd.Code AND domcd.Type_ = 16 -- DOMNATIONCODE
LEFT JOIN DLDesc natcd ON domcd.Desc_ = natcd.Code AND natcd.Type_ = 14 -- NATIONCODE
LEFT JOIN DLCode macind ON eqinfo.IssuerMacroIndCode = macind.Code AND macind.Type_ = 24 -- MACINDCODE
LEFT JOIN DLDesc mcroind ON macind.Desc_ = mcroind.Code AND mcroind.Type_ = 24 -- MACROINDCODE
WHERE eqinfo.TransDate >= @DATE
--AND Z.VALUE_ = @EQUITYISSUETYPE  
/* DIFFERENT METRICS OT ORDER BY */
ORDER BY eqdta.Value_, eqinfo.TransDate, eqinfo.TransactionId, eqinfo.IssuerName
-- ORDER BY ISSUE DATE
--ORDER BY N2.DESC_, A.ISSUERNAME --  ORDER BY ISSUER/BORROWER’S NATION OF HEADQUARTERS		
--ORDER BY O2.DESC_, A.ISSUERNAME --  ORDER BY ISSUER/BORROWER MACRO INDUSTRY
--ORDER BY A.TOTPROCEEDSOVERSOLD DESC, A.ISSUERNAME -- ORDER BY PROCEEDS AMOUNT INCLUDING OVERALLOTMENT SOLD - SUM OF ALL MKTS ($ MIL.)