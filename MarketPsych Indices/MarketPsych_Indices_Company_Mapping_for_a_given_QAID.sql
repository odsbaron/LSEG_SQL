/*
	--------------------------------------------------------------------------------
	MARKETPSYCH INDICES (RMI) 
	--------------------------------------------------------------------------------

	THIS QUERY PROVIDES MAPPING OF COMPANY FOR A GIVEN QAID

	MAINTENANCE LOG
	DATE			DEVELOPER				ACTION			NOTES
	--------------------------------------------------------------------------------
	JAN 2021		BRIAN LEUNG			CREATED

*/


WITH SECTOORG AS (
                     SELECT m.SecCode,
                            m.Id,
                            m.Sedol,
                            m.Cusip,
                            m.[NAME],
                            COALESCE(qq.OrgPermID, ii.OrgPermID) AS ORGPERMID
                     FROM (
                              SELECT *, 1 AS REGCODE
                              FROM SecMstrX
                              WHERE Type_ = 1
                              UNION
                              SELECT *, 0 AS REGCODE
                              FROM GSecMstrX
                              WHERE Type_ = 10
                          ) m
                     OUTER APPLY (
                                     SELECT TOP 1 I.OrgPermID, Q.IsPrimary
                                     FROM PermSecMapX P
                                     JOIN PermQuoteRef Q ON Q.QuotePermID = P.EntPermID AND P.EntType = 55
                                     JOIN PermInstrRef I ON I.InstrPermID = Q.InstrPermID
                                     --AND   Q.ISPRIMARY = 1
                                     WHERE P.SecCode = m.SecCode AND P.RegCode = m.REGCODE
                                     ORDER BY Q.IsPrimary DESC, I.IsPrimary DESC, I.OrgPermID, P.[RANK] -- PRIORITIZE ORGPERMID FOR THE PRIMARY QUOTE, THEN MAPPING RANK (WHICH IS BASED ON SEDOL START DATES)
                                 ) qq
                     OUTER APPLY (
                                     SELECT TOP 1 I.OrgPermID, I.IsPrimary
                                     FROM PermSecMapX P
                                     JOIN PermInstrRef I ON I.InstrPermID = P.EntPermID AND P.EntType = 49
                                     --AND   I.ISPRIMARY = 1
                                     WHERE P.SecCode = m.SecCode AND P.RegCode = m.REGCODE
                                     ORDER BY I.IsPrimary DESC, I.OrgPermID, P.[RANK] ASC -- PRIORITIZE ORGPERMID FOR THE PRIMARY INSTRUMENT, THEN MAPPING RANK (WHICH IS BASED ON CUSIP START DATES)
                                 ) ii
                 )

SELECT mp.Id,
       mp.SecCode,
       mp.Sedol,
       mp.Cusip,
       mp.Name,
       ci.OrgPermID,
       ci.OrgName,
       ci.DomISOCntryCode,
       d1.Desc_ AS CountryOfDomicile,
       ci.TRBCEcoSector,
       ci.TrackingStatus,
       ci.RIC,
       ci.Ticker,
       ci.RegionCode,
       c.Desc_ Region_Code,
       d.Desc_ AS Region_Desc,
       ci.AltOrgPermID
FROM SECTOORG mp
JOIN MPICmpInfo ci ON ci.OrgPermID = mp.ORGPERMID
JOIN MPICode c ON c.Code = ci.RegionCode AND c.Type_ = 1 -- Company Region Code
JOIN MPIDesc d ON d.Code = c.Desc_ AND d.Type_ = 2 -- Region Code
JOIN MPIDesc d1 ON d1.Code = ci.DomISOCntryCode AND d1.Type_ = 3 -- Domicile Country Code
WHERE mp.Id IN ('BAC', 'TOC', 'JNJ', 'SBUX', '@HONDA9')
ORDER BY Id