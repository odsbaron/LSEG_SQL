
/*
	COMPUSTAT XPRESSFEED - COMPANY FINANCIALS
	--------------------------------------------
	* This query returns the Quarterly fundamental items (IS,BS,CF & Misc) for a given ID and as on a given date.
	* CS Annual Fundamental items are split across into two tables (CSCOIFNDQ & CSCOIFNDYTD).
	* Below query utilizes the logic of converting YTD cashflow items to Quarterly values
	* Input of this query must be a MQA ID 
		
	MAINTENANCE LOG
	Date			Developer			Action		Notes
	------------------------------------------------------------------------------
	2013-09-16	    KUMAR KESHAR		CREATED
	
*/
DECLARE @ID VARCHAR(10),@DATE DATETIME,@DATAFMT INT,@CONSOL INT,@INDFMT INT
SET @ID = 'BCE'
SET @DATE='2012-09-30'
; 

SELECT      S.ID
,           K.GVKEY
,           K.DATADATE
,           A.APDEDATEQ [FISCAL PERIOD END]
--,           A.PDATEQ [PRELIM_REPORT_DATE]
,			A.RDQ [EPS_REPORT_DATE]
,           A.FDATEQ [FINAL_REPORT_DATE]
,           K.MNEMONIC
,           K.DESC_
,           K.VALUE_ 
,           CASE WHEN A.FQTR=1 THEN K.Value_ ELSE (K.Value_-K.PREV_VALUE) END AS QTRLY_VALUE  
,           CASE WHEN K.STMT=1 THEN 'BALANCE SHEET STMT' ELSE (CASE WHEN K.STMT=2 THEN 'INCOME STMT' 
ELSE (CASE WHEN K.STMT=3 THEN 'CASHFLOW STMT' ELSE 'OTHER FINANCIAL' END)END)END AS FINANCIAL_STMT
,           A.UPDQ [UPDATE_TYPE_CODE]
,           U.UPDDESC [UPDATE_DESC]
,           A.SRCQ [SOURCE_CODE]
,           R.SRCDESC [SOURCE_DESC]

FROM SECMSTRX S
JOIN  SECMAPX M 
      ON  S.SECCODE=M.SECCODE 
      AND S.TYPE_=1 ---EQUITIES
      AND M.VENTYPE=4 ---CS XF MAPPING
      AND M.RANK=1

JOIN CSVSECURITY C 
      ON C.SECINTCODE=M.VENCODE
        
JOIN (SELECT            A.DATADATE,
                    A.GVKEY,
                    N.MNEMONIC,
                    N.DESC_,
                    N.STMT,
                    A.VALUE_,
                    0 [PREV_VALUE], 
                    A.INDFMT,
                    A.DATAFMT,
                    A.CONSOL 
FROM CSCOIFNDQ A 
JOIN CSNAITEM N
      ON          A.ITEM=N.NUMBER 
      AND         N.GROUP_=218 ----QUARTERLY FUNDAMENTAL
       AND         A.DATADATE=(SELECT MAX(DATADATE) FROM CSCOIFNDQ 
                                    WHERE GVKEY=A.GVKEY 
                                    AND CONSOL=A.CONSOL 
                                    AND DATAFMT=A.DATAFMT 
                                    AND INDFMT=A.INDFMT 
                                    AND DATADATE<=@DATE) 
                                    
                                                UNION  

SELECT      A.DATADATE
,           A.GVKEY
,           N.MNEMONIC
,           N.DESC_
,           N.STMT
,           A.VALUE_
,                 B.Value_ [PREV_VALUE]
,           A.INDFMT
,           A.DATAFMT
,           A.CONSOL 

FROM CSCOIFNDYTD A 
JOIN CSCOIFNDYTD B
      ON  A.GVKEY=B.GVKEY
      
      AND A.ITEM=B.ITEM
      AND A.INDFMT=B.INDFMT
      AND A.CONSOL=B.CONSOL
      AND A.DATAFMT=B.DATAFMT 

JOIN CSNAITEM N -- FETCH ITEM DESCRIPTIONS
      ON          A.ITEM=N.NUMBER
      AND         N.GROUP_=219 ----CASHFLOW ITEMS  
      AND     N.STMT =3 ----CASH FLOW ITEMS     
      AND A.DATADATE=(SELECT MAX(DATADATE) FROM CSCOIFNDYTD 
                              WHERE GVKEY=A.GVKEY 
                              AND     CONSOL=A.CONSOL
                              AND DATAFMT=A.DATAFMT 
                              AND INDFMT=A.INDFMT 
                              AND DATADATE<=@DATE)
      AND B.DATADATE = (SELECT MAX(DATADATE) FROM CSCOIFNDYTD
                                          WHERE GVKEY=B.GVKEY 
                                           AND DATADATE<=DATEADD(M,-2,A.DATADATE)))K
ON    K.GVKEY=C.GVKEY                           

JOIN CSCOIDESIND A  -- COMPANY PERIOD LEVEL ITEMS (FISCAL YEAR, PRELIM VS FINAL INDICATOR, CURRENCY, ETC.) 
      ON  A.GVKEY=K.GVKEY 
      AND A.INDFMT=K.INDFMT
      AND A.DATAFMT=K.DATAFMT 
      AND A.CONSOL=K.CONSOL
      AND A.DATADATE=K.DATADATE

JOIN CSRUPDATES U 
      ON U.UPDCD=A.UPDQ
      
JOIN CSRDOCSRCE   R
      ON R.SRCCD = A.SRCQ                 

WHERE S.ID=@ID
AND A.INDFMT='5'
AND A.CONSOL='6'
AND A.DATAFMT='2'
ORDER BY K.STMT
				