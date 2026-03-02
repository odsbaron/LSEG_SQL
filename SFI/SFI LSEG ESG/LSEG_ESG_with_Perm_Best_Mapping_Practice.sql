/*
	ESG Best Mapping Practice with Permanent IDs (Symbology)

	-------------------------------------------------------------------------------------------------------
	Given a QAID, this query returns OrgPermID, which is Organization Identifier used by LSEG ESG.

	-------------------------------------------------------------------------------------------------------
	License requirements: 
		Symbology
		"ESG Scores" for ESG2Scores table

	-------------------------------------------------------------------------------------------------------
	Maintenance Log

	Date       Developer			Action         Notes
	-------------------------------------------------------
	XXXX-XX-XX  Sabarinathan S K	Created
	2024-10-04	J Clifford			Modified to LSEG ESG

	*/


;WITH 
IMAP AS (
       SELECT P.SECCODE,P.REGCODE,I.ORGPERMID
       FROM PERMINSTRREF I
       JOIN PERMSECMAPX P ON P.ENTPERMID = I.INSTRPERMID AND P.ENTTYPE = 49 AND RANK = 1  -- Instrument level
       WHERE I.ORGPERMID IS NOT NULL
)
,
ORGMAP AS (
       SELECT * FROM IMAP

    UNION 

       SELECT P.SECCODE,P.REGCODE,I.ORGPERMID
       FROM PERMINSTRREF I
       JOIN PERMQUOTEREF Q ON Q.INSTRPERMID = I.INSTRPERMID
       JOIN PERMSECMAPX P ON P.ENTPERMID = Q.QUOTEPERMID AND P.ENTTYPE = 55 AND RANK = 1  -- Quote level
       WHERE I.ORGPERMID IS NOT NULL AND NOT EXISTS (SELECT * FROM IMAP WHERE SECCODE = P.SECCODE AND REGCODE = P.REGCODE)       
        
)

SELECT M.SECCODE, M.ID, M.NAME, U.ORGPERMID, T.ITEM, T.TITLE, T.DESCRIPTION, S.FY, S.SCORECALCDT, S.SCOREGRADE
FROM VW_SECURITYMASTERX M
JOIN ORGMAP U ON U.SECCODE = M.SECCODE 
    AND M.TYP = (CASE U.REGCODE WHEN 1 THEN 1 WHEN 0 THEN 6 END)
LEFT JOIN ESG2SCORES S
    ON U.ORGPERMID = S.ORGPERMID
	AND S.FY = 2020
	AND S.ITEM = 1
LEFT JOIN ESG2ITEM T
	ON S.ITEM = T.ITEM
WHERE M.ID IN  ('MSFT', 'AAPL', '@TOYOT17', '@NOKIA1')
ORDER BY M.ID

