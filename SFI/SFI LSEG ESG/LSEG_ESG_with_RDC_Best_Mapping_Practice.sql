
	/*

	ESG Best Mapping Practice with RDC

	-------------------------------------------------------------------------------------------------------
	Given a QAID, this query returns OrgPermID, which is the Organization Identifier used by LSEG ESG.

	-------------------------------------------------------------------------------------------------------
	License requirements: 
		Reference Data Convergence (RDC)
		"ESG Scores" for ESG2Scores table

	-------------------------------------------------------------------------------------------------------
	Maintenance Log

	Date       Developer			Action         Notes
	-------------------------------------------------------
	XXXX-XX-XX  Sabarinathan S K	Created
	2024-10-04	J Clifford			Modified to LSEG ESG

	*/


WITH 
RDCMAP AS (
    SELECT *,1 AS TYP FROM RDCSECMAPX
    UNION
    SELECT *,6 AS TYP FROM RDCGSECMAPX
)
,
OMAP AS (
    SELECT P.SECCODE,P.TYP,O.GEMPERMID AS ORGPERMID
    FROM RDCORGINFO O
    JOIN RDCMAP P ON P.VENCODE = O.ORGID AND P.VENTYPE = 57 AND P.RANK =1
)
,
IMAP AS (
    SELECT * FROM OMAP
    
    UNION

    SELECT P.SECCODE,P.TYP,O.GEMPERMID AS ORGPERMID
    FROM RDCINSTRINFO I
    JOIN RDCORGINFO O ON O.ORGID = I.ORGID
    JOIN RDCMAP P ON P.VENCODE  = I.INSTRID AND P.VENTYPE = 49 AND P.RANK = 1   -- Instrument level
    WHERE O.GEMPERMID IS NOT NULL AND NOT EXISTS (SELECT * FROM OMAP WHERE SECCODE = P.SECCODE AND TYP = P.TYP)  -- Organizational level
)
,

UNIVERSE AS (
    SELECT * FROM IMAP
    
    UNION
    
    SELECT P.SECCODE,P.TYP,O.GEMPERMID AS ORGPERMID
    FROM RDCINSTRINFO I
    JOIN RDCORGINFO O ON O.ORGID = I.ORGID
    JOIN RDCQUOTEINFO Q ON Q.INSTRID = I.INSTRID
    JOIN RDCMAP P ON P.VENCODE = Q.QUOTEID AND P.VENTYPE = 55 AND P.RANK = 1   -- Quote level
    WHERE O.GEMPERMID IS NOT NULL AND NOT EXISTS (SELECT * FROM IMAP WHERE SECCODE = P.SECCODE AND TYP = P.TYP)

)

SELECT M.SECCODE, M.ID, M.NAME, U.ORGPERMID, T.ITEM, T.TITLE, T.DESCRIPTION, S.FY, S.SCORECALCDT, S.SCOREGRADE

FROM VW_SECURITYMASTERX M
JOIN UNIVERSE U ON U.SECCODE = M.SECCODE AND U.TYP = M.TYP
LEFT JOIN ESG2SCORES S
    ON U.ORGPERMID = S.ORGPERMID
	AND S.FY = 2020
	AND S.ITEM = 1
LEFT JOIN ESG2ITEM T
	ON S.ITEM = T.ITEM
WHERE M.ID IN  ('MSFT', 'AAPL', '@TOYOT17', '@NOKIA1')
ORDER BY M.ID