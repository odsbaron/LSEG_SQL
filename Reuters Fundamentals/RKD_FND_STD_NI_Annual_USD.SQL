/* 
  RKD STANDARIZED CURRENCY CONVERSION 
  -------------------------------------------- 
   THIS QUERY DISPLAYS THE FINAL UNRESTAETD NET INCOME VALUES IN USD BY APPLYING FX RATES  FROM  VW_DS2FXCROSS VIEW.
   DS2FXCROSS VIEWS REQUIRED. 
    
   AS PER RKD POLICY FOR STANDARDIZED FORMAT , IF A COMPANY CHANGES ITS REPORTING CURRENCY THEN ALL THE FINANCIALS ARE CONVERTED INTO MOST RECENT REPORTING CURRENCY FOR ALL THE PERIODS
   RKDFNDSTDPERFILING.CURRCONVTOCODE FIELD REFLECTS THE MOST RECENT CURRENCY USED TO COVERT THE HISTORY.
       
     
  MAINTENANCE LOG 
  DATE           DEVELOPER      ACTION    NOTES 
  ------------------------------------------------------------------------------ 
  AUG-2016       RAMSUNDAR GANESAN 


*/ 
SELECT RS.REPNO, 
       RS.CODE, 
       RS.NAME_, 
       D.PERENDDT, 
       D.STMTDT, 
       S.ITEM, 
       I.DESC_                AS ITEM_DESC, 
       S.VALUE_, 
       S1.CURRREPCODE, 
       S1.CURRCONVTOCODE, 
       R.DESC_                AS RKD_COMP_CURR, 
       R1.DESC_               AS RKD_COV_CURR, 
       FXC.MIDRATE            AS DS2_FX_RATE, 
       S.VALUE_ / FXC.MIDRATE AS VALUE_USD 
FROM   (SELECT MIN(STMTDT) AS STMTDT, 
               CODE, 
               PERTYPECODE, 
               STMTTYPECODE, 
               PERENDDT 
        FROM   RKDFNDSTDSTMT 
        GROUP  BY PERENDDT, 
                  CODE, 
                  PERTYPECODE, 
                  STMTTYPECODE    --ORIGINAL FINAL VALUES
       ) D 
       LEFT OUTER JOIN RKDFNDSTDFINVAL S 
                    ON D.CODE = S.CODE 
                       AND D.PERTYPECODE = S.PERTYPECODE 
                       AND D.PERENDDT = S.PERENDDT 
                       AND D.STMTTYPECODE = S.STMTTYPECODE 
                       AND D.STMTDT = S.STMTDT 
       LEFT JOIN RKDFNDINFO RS 
              ON S.CODE = RS.CODE 
       LEFT JOIN RKDFNDSTDPERFILING S1 
              ON S.CODE = S1.CODE 
                 AND S.PERENDDT = S1.PERENDDT 
                 AND S.STMTDT = S1.STMTDT 
                 AND S.PERTYPECODE = S1.PERTYPECODE 
       JOIN RKDFNDSTDITEM I 
         ON S.ITEM = I.ITEM 
       JOIN RKDFNDCODE R 
         ON S1.CURRREPCODE = R.CODE 
            AND R.TYPE_ = 58 
       JOIN RKDFNDCODE R1 
         ON S1.CURRCONVTOCODE = R1.CODE 
            AND R1.TYPE_ = 58 
       LEFT JOIN VW_DS2FXCROSS FXC 
              -- JOIN THIS VIEW TO GET FX RATES SPOT DATA FROM CURRENCY TO USD 
              ON FXC.FROMCURRCODE = R1.DESC_ 
                 AND FXC.RATETYPE = 'SPOT' 
                 AND FXC.TOCURRCODE = 'USD' 
                 AND FXC.EXRATEDATE = (SELECT MAX(EXRATEDATE) 
                                       FROM   VW_DS2FXCROSS 
                                       WHERE  FROMCURRCODE = FXC.FROMCURRCODE 
                                              AND TOCURRCODE = FXC.TOCURRCODE 
                                              AND RATETYPE = FXC.RATETYPE 
                                              AND EXRATEDATE <= S1.PERENDDT) 
WHERE  D.CODE = 22121 --DEUTSCHE BANK AG 
       AND S.ITEM = 140 --NI 
       AND S.PERTYPECODE = 1 --ANNUAL 
ORDER  BY D.PERENDDT 