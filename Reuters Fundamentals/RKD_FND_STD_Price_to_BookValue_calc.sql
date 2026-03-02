/*
      Refinitiv_Financials_Price-Book Value Extraction for Global Companies
      --------------------------------------------------------------------------
      THIS QUERY RETURNS PRICE TO BOOK VALUE RATIO ON A TIME SERIES BASIS USING 
	  REFINITIV FINANCIAL TABLES FOR GLOBAL COMPANIES
      
      MAINTENANCE LOG
      DATE              DEVELOPER               ACTION            NOTES
      ------------------------------------------------------------------------------
      03/2025           Sabarinathan			 CREATED			

	  NOTE: In Refinitiv Financials we dont have ratio's available for a time series basis. This query takes the 
	  period end close price and calculates the book value and price to book value ratio.

*/

;

WITH MAPPING AS (
                    SELECT M.Id, M.SecCode, I1.Name_, MAP.VenType, MAP.VenCode, I1.Code
                    FROM GSecMstrX M
                    JOIN GSecMapX MAP ON MAP.SecCode = M.SecCode AND MAP.VenType = 26 -----------RKD MAPPING
                        AND MAP.Rank = 1
                    JOIN RKDFndCmpRefIssue R ON R.IssueCode = MAP.VenCode AND R.IssueOrder = 1 AND R.IssueTypeCode = 'C'
                    JOIN RKDFndInfo I1 ON I1.Code = R.Code
                ),

     RKD_TOT_EQ AS (
                    SELECT F.Code, F.PerTypeCode, F.PerEndDt, F.StmtDt, F.StmtTypeCode, F.Item, F.Value_ AS TOTAL_EQUITY
                    FROM RKDFndStdFinVal F
                    WHERE F.Item = 595 AND F.StmtDt = (
                                                          SELECT MAX(StmtDt)
                                                          FROM RKDFndStdFinVal
                                                          WHERE Code = F.Code AND PerEndDt = F.PerEndDt
                                                            AND PerTypeCode = F.PerTypeCode
                                                      )
                ),

     RKD_COMM_SHARES AS (
                    SELECT F.Code, F.PerTypeCode, F.PerEndDt, F.StmtDt, F.StmtTypeCode, F.Item, F.Value_ AS COMMON_SHARES
                    FROM RKDFndStdFinVal F
                    WHERE F.Item = 601 AND F.StmtDt = (
                                                          SELECT MAX(StmtDt)
                                                          FROM RKDFndStdFinVal
                                                          WHERE Code = F.Code AND PerEndDt = F.PerEndDt
                                                            AND PerTypeCode = F.PerTypeCode
                                                      )
                )

SELECT M.Id,
       M.SecCode,
       M.Name_ AS COMPANY_NAME,
       T.Code,
       T.PerEndDt,
       T.PerTypeCode,
       C.Desc_ AS PERTYPEDESC,
       T.StmtDt,
       D.Desc_ AS UPDATE_TYPE_DESC,
       M1.StkPrcDt,
       M1.StkPrice,
       T.TOTAL_EQUITY / S.COMMON_SHARES AS BOOK_VALUE,
       (M1.StkPrice / (T.TOTAL_EQUITY / S.COMMON_SHARES)) AS P_TO_BV
FROM MAPPING M
LEFT JOIN RKD_TOT_EQ T ON T.Code = M.Code
LEFT JOIN RKD_COMM_SHARES S
          ON S.Code = T.Code AND T.PerEndDt = S.PerEndDt AND T.PerTypeCode = S.PerTypeCode AND T.StmtDt = S.StmtDt AND
             T.StmtTypeCode = S.StmtTypeCode
LEFT JOIN RKDFndStdStmt ST ON ST.Code = T.Code AND ST.PerTypeCode = T.PerTypeCode AND ST.PerEndDt = T.PerEndDt AND
                              ST.StmtDt = T.StmtDt AND ST.StmtTypeCode = T.StmtTypeCode
LEFT JOIN RKDFndStdPeriod M1 ON M1.Code = T.Code AND M1.PerEndDt = T.PerEndDt AND
                                M1.PerTypeCode = (CASE WHEN T.PerTypeCode = 1 THEN 1 ELSE 5 END)
LEFT JOIN RKDFndCode C ON C.Code = T.PerTypeCode AND C.Type_ = 44 --44 PERIOD TYPE CODES
LEFT JOIN RKDFndCode C2 ON C2.Code = T.StmtTypeCode AND C2.Type_ = 45 --45	STATEMENT TYPE CODES
LEFT JOIN RKDFndDesc D ON D.Code = ST.UpdTypeCode AND D.Type_ = 33 --UPDATE TYPE DESCRIPTIONS
WHERE M.Id = '@INFOS11'
ORDER BY M.Id, T.PerEndDt, T.PerTypeCode, S.PerEndDt, S.PerTypeCode