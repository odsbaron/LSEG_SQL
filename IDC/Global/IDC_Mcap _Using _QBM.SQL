
/*
-- -- THIS QUERY TAKES A GIVEN ID AND CALCULATES THE MARKET CAP USING THE QUOTE BASIS MARKER FIELD.  THE QBM FIELD SIGNIFIES
-- WHEN THE PRICES IN GPRCVAL ARE LISTED IN SOME FORMAT OTHER THAN PRICE PER SINGLE SHARE.  THIS MUST BE ACCOUNTED FOR
-- WHEN CALCULATING MARKET CAPS, ESPECIALLY FOR BRAZILIAN COMPANIES.

MAINTENANCE LOG

	DEVELOPER			ACTION		NOTES
	------------------------------------------------------------------------------
	GREG MONEGRO		CREATED

*/

SELECT     V.DATE_
,          S.ID
,          S.SEDOL
,          V.CLOSE_ [UNADJ_CLOSE]
,          A.FACTOR [ADJ_FACTOR]
,              C.DESC_ [QBM]
,          ROUND((V.CLOSE_/C.DESC_),6) [QBM ADJ_CLOSE]
,          ROUND((V.CLOSE_*A.FACTOR/C.DESC_),6) [ADJ CLOSE]
,              SHR.SHARES
,              ROUND((V.CLOSE_/C.DESC_)*SHR.SHARES,2)/1000000 AS MCAP_MN
,          V.CURRENCY_


FROM  GSECMSTRX S
      JOIN  GSECMAPX M
            ON    M.SECCODE = S.SECCODE
            AND   M.VENTYPE = 1  -- GLOBAL PRICING
            
      JOIN  GPRCVAL V
            ON    V.CODE = M.VENCODE
                 JOIN  GPRCADJ A 
                        ON A.CODE=V.CODE 
                        AND V.DATE_ BETWEEN A.STARTDATE AND A.ENDDATE  
       LEFT JOIN   GPRCQBM Q
                  ON    Q.CODE = V.CODE
              
      JOIN  GPRCCODE C 
                          ON C.CODE=Q.QBM 
                          AND C.TYPE_=166 
      JOIN  GPRCSHR SHR
                        ON SHR.CODE=V.CODE
                        AND SHR.DATE_=(SELECT MAX(DATE_) FROM GPRCSHR WHERE CODE=V.CODE AND DATE_<=V.DATE_)                          
WHERE   S.ID='@PETRO13'
ORDER BY V.DATE_
