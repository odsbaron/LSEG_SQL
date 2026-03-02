/*
    -------------------------------------------------------------------
	DEALS EQ ORGPERMID MAPPING FOR A GIVEN QAID
	-------------------------------------------------------------------

	THIS QUERY CAN BE USED TO FIND THE ORGPERMID FOR A QAID, AND ALL
    RELATED DEALS EQUITY IPO TRANSACTION ID'S FOR THAT ORGINIZATION

	MAINTENANCE LOG
	DATE			DEVELOPER			ACTION		            NOTES
	-------------------------------------------------------------------
	Sept 2020		JSLUCIAK		    CREATED
*/


WITH SECTOORG AS (
                     SELECT M.SecCode,
                            M.Id,
                            M.Sedol,
                            M.Cusip,
                            M.[NAME],
                            COALESCE(QQ.OrgPermID, II.OrgPermID) AS ORGPERMID
                     FROM (
                              SELECT *, 1 AS REGCODE
                              FROM SecMstrX
                              WHERE Type_ = 1
                              UNION
                              SELECT *, 0 AS REGCODE
                              FROM GSecMstrX
                              WHERE Type_ = 10
                          ) M
                     OUTER APPLY (
                                     SELECT TOP 1 I.OrgPermID, Q.IsPrimary
                                     FROM PermSecMapX P
                                     JOIN PermQuoteRef Q ON Q.QuotePermID = P.EntPermID AND P.EntType = 55
                                     JOIN PermInstrRef I ON I.InstrPermID = Q.InstrPermID
                                     --AND   Q.ISPRIMARY = 1
                                     WHERE P.SecCode = M.SecCode AND P.RegCode = M.REGCODE
                                     ORDER BY Q.IsPrimary DESC, I.IsPrimary DESC, I.OrgPermID, P.[RANK] ASC -- PRIORITIZE ORGPERMID FOR THE PRIMARY QUOTE, THEN MAPPING RANK (WHICH IS BASED ON SEDOL START DATES)
                                 ) QQ
                     OUTER APPLY (
                                     SELECT TOP 1 I.OrgPermID, I.IsPrimary
                                     FROM PermSecMapX P
                                     JOIN PermInstrRef I ON I.InstrPermID = P.EntPermID AND P.EntType = 49
                                     --AND   I.ISPRIMARY = 1
                                     WHERE P.SecCode = M.SecCode AND P.RegCode = M.REGCODE
                                     ORDER BY I.IsPrimary DESC, I.OrgPermID, P.[RANK] ASC -- PRIORITIZE ORGPERMID FOR THE PRIMARY INSTRUMENT, THEN MAPPING RANK (WHICH IS BASED ON CUSIP START DATES)
                                 ) II
                 )
SELECT *
FROM SECTOORG MAP
JOIN DLPermInfo DP ON DP.IPermID = MAP.ORGPERMID
WHERE MAP.Id = '@HONDA9';