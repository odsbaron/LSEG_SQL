/*--------------- CS ADJUSTED VALUES FOR ANNUAL----------------
-- BY DEFAULT, CS VALUES ARE UNADJUSTED.
-- THE BELOW QUERY RETURNS THE AJUSTED BOOK VALUE PER SHARE FROM CS
	
	MAINTENANCE LOG
	DATE			DEVELOPER			ACTION		NOTES
	------------------------------------------------------------------------------
	2013-07-03	RAMSUNDAR		CREATED
	
*/


SELECT 
      S.ID
,     S.NAME
,     A.GVKEY
,     A.DATADATE
,     IT.DESC_ AS 'DESC'
,     A.VALUE_
,     IT.ADJUST AS ADJMETHOD
,     I.AJEX AS 'ADJFACTOR'
,     CASE 
            WHEN IT.ADJUST = 0 THEN A.VALUE_
            WHEN IT.ADJUST = 2 THEN (A.VALUE_ * I.AJEX) 
            WHEN IT.ADJUST = 3 THEN (A.VALUE_ / I.AJEX) 
            ELSE (A.VALUE_ / I.AJEX)
      END AS ADJVALUE

FROM        
                  SECMSTRX S
      JOIN  SECMAPX M
            ON    M.SECCODE = S.SECCODE
            AND   M.VENTYPE = 4  --CS XF
           AND   S.TYPE_='1'
            AND M.RANK = 1
      
      JOIN  CSVSECURITY C
            ON    C.SECINTCODE = M.VENCODE

      JOIN  CSCOAFND1 A
            ON    A.GVKEY = C.GVKEY
            AND A.ITEM = 74  --BOOK VALUE PER SHARE 
            AND A.INDFMT = 5  -- INDUSTRAIL
            AND A.DATAFMT = 2  --UNRESTATED
            AND A.CONSOL = 6  --CONSOLIDATED

      JOIN  CSCOADESIND I
            ON    I.GVKEY = A.GVKEY
            AND I.DATADATE = A.DATADATE
            AND I.INDFMT = A.INDFMT
            AND I.CONSOL = A.CONSOL
            AND I.DATAFMT = A.DATAFMT
      
      JOIN  CSNAITEM IT
            ON    IT.NUMBER = A.ITEM
            AND IT.GROUP_ = 204 

WHERE S.ID = 'DUK'
