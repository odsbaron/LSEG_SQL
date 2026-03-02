/* 
  IBES NA- 12 MONTH FWD VALUES 
  -------------------------------------------- 
 THIS CALCULATES A 12 MONTH FORWARD EPS,SALES,EBITDA,DPS FOR A  GIVEN U.S SECURITY ON A MONTHLY BASIS.
 IT USES A COMBINATION OF FY1, FY2, AND FY3 VALUES TO CALCULATE THE 12 MONTH MEAN NUMBER. 
     
 THIS QUERY RETURNS I/B/E/S INTL MONTHLY CONSENSUS ESTIMATES.
 IBES ESTDATES ARE THURSDAY BEFORE THE THIRD FRIDAY OF THE MONTH.     
     
  MAINTENANCE LOG 
  DATE      DEVELOPER      ACTION    NOTES 
  ------------------------------------------------------------------------------ 
  AUG-2016       RAMSUNDAR GANESAN 


*/ 
DECLARE @ID      VARCHAR(15), 
        @START   SMALLDATETIME, 
        @END     SMALLDATETIME, 
        @MEASURE INT 

SELECT @ID = 'MSFT', 
       @START = '01/30/2011', 
       @END = '12/31/2015'; 

WITH M 
     AS (SELECT M.ID, 
                P1.VENCODE AS CODE, 
                D.DATE_ 
         FROM   SECMSTRX M 
                LEFT JOIN SECMAPX P1 
                       ON P1.VENTYPE = 2 -- IBES DOMESTIC 
                          AND P1.SECCODE = M.SECCODE 
                          AND M.TYPE_ = '1' 
                          AND P1.RANK = 1 
                JOIN SDDATES_V D 
                  ON D.CODE = '283' 
                     AND D.DATE_ >= @START 
                     AND D.DATE_ <= @END), 
     X 
     AS ( 
        -- LVL 1 
        SELECT M.ID, 
               E1.ESTDATE, 
               M.DATE_ AS MON_END_DATE, 
               E1.PERDATE, 
               E1.MEASURE, 
               E1.MEAN AS FY1_MEAN, 
               E2.MEAN AS FY2_MEAN, 
               E3.MEAN AS FY3_MEAN 
        FROM   M 
               LEFT JOIN IBESESTL1 E1 
                      ON E1.CODE = M.CODE 
                         AND E1.MEASURE = '8' 
                         AND E1.PERTYPE = 1 
                         AND E1.PERIOD = 1 -- FY1 VALUES 
                         AND E1.ESTDATE = (SELECT MAX(ESTDATE) 
                                           FROM   IBESESTL1 
                                           WHERE  CODE = E1.CODE 
                                                  AND MEASURE = E1.MEASURE 
                                                  AND PERTYPE = E1.PERTYPE 
                                                  AND PERIOD = E1.PERIOD 
                                                  AND ESTDATE <= M.DATE_) 
               LEFT JOIN IBESESTL1 E2 
                      ON E2.CODE = E1.CODE 
                         AND E2.MEASURE = E1.MEASURE 
                         AND E2.PERTYPE = 1 
                         AND E2.PERIOD = 2 -- FY2 VALUES 
                         AND E2.ESTDATE = E1.ESTDATE 
               LEFT JOIN IBESESTL1 E3 
                      ON E3.CODE = E1.CODE 
                         AND E3.MEASURE = E1.MEASURE 
                         AND E3.PERTYPE = 1 
                         AND E3.PERIOD = 3 -- FY3 VALUES 
                         AND E3.ESTDATE = E1.ESTDATE 
        UNION 
        --LVL 2             
        SELECT M.ID, 
               E1.ESTDATE, 
               M.DATE_ AS MON_END_DATE, 
               E1.PERDATE, 
               E1.MEASURE, 
               E1.MEAN AS FY1_MEAN, 
               E2.MEAN AS FY2_MEAN, 
               E3.MEAN AS FY3_MEAN 
        FROM   M 
               LEFT JOIN IBESESTL2 E1 
                      ON E1.CODE = M.CODE 
                         AND E1.MEASURE = '13' --SALES 
                         AND E1.PERTYPE = 1 
                         AND E1.PERIOD = 1 -- FY1 VALUES 
                         AND E1.ESTDATE = (SELECT MAX(ESTDATE) 
                                           FROM   IBESESTL2 
                                           WHERE  CODE = E1.CODE 
                                                  AND MEASURE = E1.MEASURE 
                                                  AND PERTYPE = E1.PERTYPE 
                                                  AND PERIOD = E1.PERIOD 
                                                  AND ESTDATE <= M.DATE_) 
               LEFT JOIN IBESESTL2 E2 
                      ON E2.CODE = E1.CODE 
                         AND E2.MEASURE = E1.MEASURE 
                         AND E2.PERTYPE = 1 
                         AND E2.PERIOD = 2 -- FY2 VALUES 
                         AND E2.ESTDATE = E1.ESTDATE 
               LEFT JOIN IBESESTL2 E3 
                      ON E3.CODE = E1.CODE 
                         AND E3.MEASURE = E1.MEASURE 
                         AND E3.PERTYPE = 1 
                         AND E3.PERIOD = 3 -- FY3 VALUES 
                         AND E3.ESTDATE = E1.ESTDATE 
        UNION 
        --LVL 3 
        SELECT M.ID, 
               E1.ESTDATE, 
               M.DATE_ AS MON_END_DATE, 
               E1.PERDATE, 
               E1.MEASURE, 
               E1.MEAN AS FY1_MEAN, 
               E2.MEAN AS FY2_MEAN, 
               E3.MEAN AS FY3_MEAN 
        FROM   M 
               LEFT JOIN IBESESTL3 E1 
                      ON E1.CODE = M.CODE 
                         AND E1.MEASURE = ( '1' ) 
                         AND E1.PERTYPE = 1 
                         AND E1.PERIOD = 1 -- FY1 VALUES 
                         AND E1.ESTDATE = (SELECT MAX(ESTDATE) 
                                           FROM   IBESESTL3 
                                           WHERE  CODE = E1.CODE 
                                                  AND MEASURE = E1.MEASURE 
                                                  AND PERTYPE = E1.PERTYPE 
                                                  AND PERIOD = E1.PERIOD 
                                                  AND ESTDATE <= M.DATE_) 
               LEFT JOIN IBESESTL3 E2 
                      ON E2.CODE = E1.CODE 
                         AND E2.MEASURE = E1.MEASURE 
                         AND E2.PERTYPE = 1 
                         AND E2.PERIOD = 2 -- FY2 VALUES 
                         AND E2.ESTDATE = E1.ESTDATE 
               LEFT JOIN IBESESTL3 E3 
                      ON E3.CODE = E1.CODE 
                         AND E3.MEASURE = E1.MEASURE 
                         AND E3.PERTYPE = 1 
                         AND E3.PERIOD = 3 -- FY3 VALUES 
                         AND E3.ESTDATE = E1.ESTDATE 
         UNION 
         --LVL 3 
         SELECT M.ID, 
                E1.ESTDATE, 
                M.DATE_ AS MON_END_DATE, 
                E1.PERDATE, 
                E1.MEASURE, 
                E1.MEAN AS FY1_MEAN, 
                E2.MEAN AS FY2_MEAN, 
                E3.MEAN AS FY3_MEAN 
         FROM   M 
                LEFT JOIN IBESESTL3 E1 
                       ON E1.CODE = M.CODE 
                          AND E1.MEASURE = ( '21' ) 
                          AND E1.PERTYPE = 1 
                          AND E1.PERIOD = 1 -- FY1 VALUES 
                          AND E1.ESTDATE = (SELECT MAX(ESTDATE) 
                                            FROM   IBESESTL3 
                                            WHERE  CODE = E1.CODE 
                                                   AND MEASURE = E1.MEASURE 
                                                   AND PERTYPE = E1.PERTYPE 
                                                   AND PERIOD = E1.PERIOD 
                                                   AND ESTDATE <= M.DATE_) 
                LEFT JOIN IBESESTL3 E2 
                       ON E2.CODE = E1.CODE 
                          AND E2.MEASURE = E1.MEASURE 
                          AND E2.PERTYPE = 1 
                          AND E2.PERIOD = 2 -- FY2 VALUES 
                          AND E2.ESTDATE = E1.ESTDATE 
                LEFT JOIN IBESESTL3 E3 
                       ON E3.CODE = E1.CODE 
                          AND E3.MEASURE = E1.MEASURE 
                          AND E3.PERTYPE = 1 
                          AND E3.PERIOD = 3 -- FY3 VALUES 
                          AND E3.ESTDATE = E1.ESTDATE) 
SELECT ID, 
       MON_END_DATE, 
       ESTDATE, 
       PERDATE, 
       X.MEASURE 
       --,   FY1_MEAN 
       --,   FY2_MEAN 
       --,   FY3_MEAN 
       , 
       CASE 
         WHEN ( YEAR(X.PERDATE) < YEAR(X.MON_END_DATE) 
                 OR ( YEAR(X.PERDATE) = YEAR(X.MON_END_DATE) 
                      AND MONTH(X.PERDATE) < MONTH(MON_END_DATE) ) ) THEN 
           CASE 
             WHEN ( MONTH(X.PERDATE) = 12 ) THEN 
             X.FY2_MEAN * 
             ( 12 - MONTH(X.MON_END_DATE) ) / 12.0 
             + 
             X.FY3_MEAN * MONTH(X.MON_END_DATE) / 12.0 
             WHEN ( ( MONTH(X.PERDATE) <> 12 ) 
                    AND ( MONTH(X.MON_END_DATE) > MONTH(X.PERDATE) ) ) THEN 
             X.FY2_MEAN * ( 12 - ( MONTH(X.MON_END_DATE) - 
             MONTH(X.PERDATE) ) ) / 12.0 
             + 
             X.FY3_MEAN * 
             ( 
             MONTH(X.MON_END_DATE) - MONTH(X.PERDATE) ) / 12.0 
             ELSE X.FY2_MEAN * ( MONTH(X.PERDATE) - 
                  MONTH(X.MON_END_DATE) ) / 12.0 + 
                  X.FY3_MEAN * ( 12 - ( MONTH(X.PERDATE) - 
                  MONTH(X.MON_END_DATE) ) ) / 12.0 
           END 
         ELSE 
           CASE 
             WHEN ( MONTH(X.PERDATE) = 12 ) THEN 
             X.FY1_MEAN * 
             ( 12 - MONTH(X.MON_END_DATE) ) / 12.0 
             + 
             X.FY2_MEAN * MONTH(X.MON_END_DATE) / 12.0 
             WHEN ( MONTH(X.PERDATE) <> 12 
                    AND MONTH(X.MON_END_DATE) > MONTH(X.PERDATE) ) THEN 
             X.FY1_MEAN * ( 12 - ( MONTH(X.MON_END_DATE) - 
             MONTH(X.PERDATE) ) ) / 12.0 
             + 
             X.FY2_MEAN * 
             ( 
             MONTH(X.MON_END_DATE) - MONTH(X.PERDATE) ) / 12.0 
             ELSE X.FY1_MEAN * ( MONTH(X.PERDATE) - 
                  MONTH(X.MON_END_DATE) ) / 12.0 + 
                  X.FY2_MEAN * ( 12 - ( MONTH(X.PERDATE) - 
                  MONTH(X.MON_END_DATE) ) ) / 12.0 
           END 
       END AS IBES_12_MONTH, 
       Y.DESC_ 
FROM   X 
       JOIN IBESMSRCODE Y 
         ON X.MEASURE = Y.MEASURECODE 
WHERE  ID = @ID 
       AND ESTDATE IS NOT NULL 
ORDER  BY MON_END_DATE, 
          MEASURE 