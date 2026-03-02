
/*
	IBES ACTUALS -- HISTORICAL TTM  CALCULATION FOR  A GIVEN MEASURE
	------------------------------------------------------------------------------
	THIS TEMPLATE WILL PROVIDE YOU WITH A FOUNDATION TO EXTRACT TTM(HISTORICAL)FOR A GIVEN IBES MEASURE FOR A GIVEN TQA ID.
	
	--THIS QUERY PULL HISTORICAL TTM BOOK VALUE PER SHARE. 
     
     
     NOTE: TTM CALCULATION IS NOT APPLICABLE FOR BALANCE SHEET MEASURES SUCH AS ROA,ROE & NET DEBT AND VALUATION MEASURE LIKE EV.
        
     LICENSED REQUIRED :   IBES U.S & INT LEVEL  1,2 & 3 MONTHLY SUMMARY AND IBES U.S & INT QFS SUMMARY.    
      VIEWS   USED:  VW_SECURITYMASTERX
        
        
          		
	MAINTENANCE LOG
	DATE			DEVELOPER			ACTION		NOTES
	------------------------------------------------------------------------------
	2018-04-10		JESSICA WIELOCHA	      CREATED
*/



DECLARE @STARTDATE SMALLDATETIME = '2013-01-01'  
DECLARE @MEASURE INT = '1';  -- INPUT THE MEASURE CODE

WITH 
IBESUNION AS (
               SELECT *,1 AS REGCODE FROM SECMAPX WHERE VENTYPE = 42 UNION ALL SELECT *,6 AS REGCODE FROM GSECMAPX WHERE VENTYPE = 2
),
HISTCURR AS (
               SELECT *,1 AS REGCODE FROM IBESCUR  UNION ALL SELECT *,6 AS REGCODE FROM IBGSCUR 
),
USACTUALS  AS (
                              SELECT 
                                             A.CODE,A.DATE_, A.FYDATE,
                                             (NULLIF(A.FYVALUE,-99999)/ISNULL(B.SPLITFACTOR,1))  AS FYVALUE -- CASE STATEMENT TO CONVERT PENCE TO POUNDS 
                              FROM (SELECT * FROM IBESACTL1 
                              UNION ALL SELECT * FROM IBESACTL2
                              UNION ALL SELECT * FROM IBESACTL3) A 
                              LEFT JOIN IBQSPL B  
                                             ON         B.CODE=A.CODE 
                                             AND       B.ENTRYDATE>(SELECT MAX(DATE_) FROM IBESADJ)--ONLY SPLITS ENTERED SINCE MONTHLY REFRESH 
                              WHERE                 A.DATE_ > = @STARTDATE AND A.MEASURE=@MEASURE 
) ,
GLBACTUALS  AS ( 

                              SELECT 
                                             A.CODE,A.DATE_, A.FYDATE,
                                             (NULLIF(A.FYVALUE,-99999)/ISNULL(B.SPLITFACTOR,1))  AS FYVALUE -- CASE STATEMENT TO CONVERT PENCE TO POUNDS 
                              FROM (SELECT * FROM IBGSACTL1
                              UNION ALL SELECT * FROM IBGSACTL2
                              UNION ALL SELECT * FROM IBGSACTL3) A 
                                             LEFT JOIN IBGQSPL B 
                                             ON         B.CODE=A.CODE 
                                             AND       B.ENTRYDATE>(SELECT MAX(DATE_) FROM IBGSADJ )--ONLY SPLITS ENTERED SINCE MONTHLY REFRESH 
                              WHERE                 A.DATE_ >= @STARTDATE AND A.MEASURE=@MEASURE 
) ,
ACTUALS AS (
                                             SELECT A.CODE, A.DATE_, A.FYDATE, 
                                             CASE WHEN B.CURRENCY_= 'BPN' THEN (A.FYVALUE/100) ELSE A.FYVALUE END AS FYVALUE -- CASE STATEMENT TO CONVERT PENCE TO POUNDS FOR ESTIMATES
                                             ,CASE WHEN B.CURRENCY_ = 'BPN' THEN 'GBP' ELSE B.CURRENCY_ END AS CURRENCY_ 
                                             , A.REGCODE 
                                             FROM (SELECT *,1 AS REGCODE FROM USACTUALS   UNION ALL SELECT *,6 AS REGCODE FROM GLBACTUALS  ) A
                                             OUTER APPLY ( SELECT TOP 1 B.CODE, B.CURRENCY_ 
                                                                                          FROM  HISTCURR B
                                                                                          WHERE B.CODE=A.CODE 
                                                                                           AND B.REGCODE=A.REGCODE 
                                                                                           AND B.DATE_ <= A.DATE_ 
                                                                                           ORDER BY B.DATE_ DESC ) B 
                              WHERE                 A.DATE_ > = @STARTDATE 
),

USEST  AS (
                              SELECT 
                                             A.CODE,A.MEASURE,A.ESTDATE, A.PERDATE,A.PERIOD, A.PERTYPE,(NULLIF(A.MEAN,-99999)/ISNULL(B.SPLITFACTOR,1)) AS MEAN
                              FROM (SELECT * FROM IBESESTL1
                              UNION ALL SELECT * FROM IBESESTL2
                              UNION ALL SELECT * FROM IBESESTL3) A 
                              LEFT JOIN IBQSPL B  
                                             ON         B.CODE=A.CODE 
                                             AND       B.ENTRYDATE>(SELECT MAX(DATE_) FROM IBESADJ)--ONLY SPLITS ENTERED SINCE MONTHLY REFRESH 
                              WHERE                 A.ESTDATE > = @STARTDATE AND A.MEASURE=@MEASURE AND A.PERTYPE=1
) ,
GLBEST  AS ( 

                              SELECT 
                                             A.CODE,A.MEASURE,A.ESTDATE, A.PERDATE,A.PERIOD, A.PERTYPE
                                             ,CASE WHEN C.CURRENCY_= 'BPN' THEN (NULLIF(A.MEAN,-99999)/ISNULL(B.SPLITFACTOR,1))/100 ELSE (NULLIF(A.MEAN,-99999)/ISNULL(B.SPLITFACTOR,1)) END AS MEAN -- CASE STATEMENT TO CONVERT PENCE TO POUNDS 
                              FROM (SELECT * FROM IBGSESTL1
                              UNION ALL SELECT * FROM IBGSESTL2
                              UNION ALL SELECT * FROM IBGSESTL3) A 
                                             LEFT JOIN IBGQSPL B 
                                             ON         B.CODE=A.CODE 
                                             AND       B.ENTRYDATE>(SELECT MAX(DATE_) FROM IBGSADJ )--ONLY SPLITS ENTERED SINCE MONTHLY REFRESH 
                              OUTER APPLY ( SELECT TOP 1 C.CODE, C.CURRENCY_ 
                                                                                          FROM  IBGSCUR C
                                                                             WHERE C.CODE=A.CODE 
                                                                             AND C.DATE_ <= A.ESTDATE 
                                                                             ORDER BY C.DATE_ DESC ) C
                              WHERE                 A.ESTDATE >= @STARTDATE AND A.MEASURE=@MEASURE AND A.PERTYPE=1
),
EST AS (
               SELECT *,1 AS REGCODE FROM USEST   UNION ALL SELECT *,6 AS REGCODE FROM GLBEST  
), 

T_12 AS (
               SELECT 
                                                            
                                             
                                                            U.ID,
                                                            I.ITICKER,
                                                            A1.CURRENCY_,
                                                            A1.DATE_, 
                                                            A1.FYDATE,
                                                            XZ.DESC_ AS MEASURE_DESC,
                                                            A1.FYVALUE AS ACTVALUE_,
                E1.MEAN   AS FY1_MEAN, 
                E2.MEAN   AS FY2_MEAN, 
              



                 CASE    WHEN (YEAR(E1.PERDATE) < YEAR(A1.DATE_) OR (YEAR(E1.PERDATE) = YEAR(A1.DATE_) AND MONTH(E1.PERDATE) < MONTH(A1.DATE_)))
                                             THEN     
                                                            CASE      
                                                            WHEN (MONTH(E1.PERDATE) = 12) 
                                                            THEN E1.MEAN * (12 - MONTH(A1.DATE_))/12.0 + E2.MEAN * MONTH(A1.DATE_)/12.0
                                                            WHEN ((MONTH(E1.PERDATE) <> 12) AND (MONTH(A1.DATE_) > MONTH(E1.PERDATE))) 
                                                            THEN E1.MEAN * (12 - (MONTH(A1.DATE_) - MONTH(E1.PERDATE)))/12.0 + E2.MEAN * (MONTH(A1.DATE_) - MONTH(E1.PERDATE))/12.0
                              
                                                            ELSE E1.MEAN * (MONTH(E1.PERDATE) - MONTH(A1.DATE_))/12.0 + E2.MEAN * (12 - (MONTH(E1.PERDATE) - MONTH(A1.DATE_)))/12.0
                                                            END

                                             ELSE       
                                                            CASE      
                                                            WHEN (MONTH(E1.PERDATE) = 12) 
                                                            THEN A1.FYVALUE * (12 - MONTH(A1.DATE_))/12.0 + E1.MEAN * MONTH(A1.DATE_)/12.0
                                                            WHEN (MONTH(E1.PERDATE) <> 12 AND MONTH(A1.DATE_) > MONTH(E1.PERDATE)) 
                                                            THEN A1.FYVALUE * (12 - (MONTH(A1.DATE_) - MONTH(E1.PERDATE)))/12.0 + E1.MEAN * (MONTH(A1.DATE_) - MONTH(E1.PERDATE))/12.0
                                                            
                                                            ELSE A1.FYVALUE * (MONTH(E1.PERDATE) - MONTH(A1.DATE_))/12.0 + E1.MEAN * (12 - (MONTH(E1.PERDATE) - MONTH(A1.DATE_)))/12.0
                              END
END AS IBES_T12_MONTH

FROM VW_SECURITYMASTERX U
JOIN IBESUNION P
               ON         P.SECCODE = U.SECCODE
               AND       P.REGCODE = U.TYP
               AND       P.[RANK] = (SELECT MIN([RANK]) FROM IBESUNION WHERE SECCODE = P.SECCODE AND REGCODE = P.REGCODE AND EXCHANGE = P.EXCHANGE)
JOIN (SELECT *,1 AS REGCODE FROM IBESINFO3 UNION ALL SELECT *,6 AS REGCODE FROM IBGSINFO3) I
               ON         I.CODE = P.VENCODE
               AND       I.REGCODE = CASE P.EXCHANGE WHEN 1 THEN 1 WHEN 2 THEN 6 WHEN 0 THEN 6 END 
JOIN ACTUALS  A1 
               ON A1.CODE=I.CODE 
               AND A1.REGCODE=I.REGCODE 
JOIN EST  E1 
               ON E1.CODE=I.CODE 
               AND E1.REGCODE = I.REGCODE
               AND A1.DATE_=E1.ESTDATE 
               AND E1.PERIOD = 1
JOIN EST  E2
               ON E2.CODE=I.CODE 
               AND E2.REGCODE = I.REGCODE
               AND       E2.PERIOD = 2
               AND A1.DATE_=E2.ESTDATE 
JOIN IBESMSRCODE XZ
ON @MEASURE = XZ.MEASURECODE
WHERE U.ID='IBM'
)

SELECT *
FROM T_12 
ORDER BY ID, DATE_  
