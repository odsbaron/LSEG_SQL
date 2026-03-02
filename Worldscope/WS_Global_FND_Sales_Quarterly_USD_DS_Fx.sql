/*
	WS CURRENCY CONVERSION
	--------------------------------------------
	
THIS QUERY TAKES A GIVEN GLOBAL ID AND RETURNS NET SALES OR REVENUE QUARTERLY DATA FROM WORLDSCOPE. 
THESE NUMBERS ARE STORED IN LOCAL CURRENCY SO THIS QUERY CONVERTS THE DATA TO US DOLLARS BY APPLYING THE DS EXCHANGE RATES.
		
	MAINTENANCE LOG
	DATE			DEVELOPER			ACTION		NOTES
	------------------------------------------------------------------------------
	2013-11-05	RAMSUNDAR GANESAN		CREATED
	2023-12-21  TOLGA SECER             SOURCECODE ADDED TO DISTINGUISH RFV OR WMR FX RATES

*/

DECLARE              @ID       VARCHAR(20)
SET         @ID       = '@SONYC16' 

SELECT  

                S.ID
                ,               S.SEDOL
                ,               S.NAME
                ,               D.DATE_
                ,               D.VALUE_
                ,   C.ISOUSED
                ,               D.VALUE_ / X.MIDRATE AS VALUE_IN_USD
FROM   GSECMSTRX S
                JOIN      GSECMAPX M
                                ON         M.SECCODE = S.SECCODE
                                AND       M.VENTYPE = 10 -- WORLDSCOPE
                                AND M.RANK='1'
                                
           LEFT     JOIN      WSNDATA D
                                ON         D.CODE = M.VENCODE
           LEFT     JOIN      WSITEM I
                                ON         I.NUMBER = D.ITEM
           LEFT     JOIN      WSIDATA N
                                ON         N.CODE = M.VENCODE
                                AND       N.ITEM = 6027 --WS CURR
  LEFT JOIN    WSCURR C
                                ON         C.NATCODE = N.VALUE_
                                  
               
 LEFT    JOIN DS2FXCODE FX
                  ON    FX.FROMCURRCODE = C.ISOUSED
                  AND FX.TOCURRCODE = 'USD'
                  AND FX.RATETYPECODE = 'SPOT'
				  AND FX.SOURCECODE=1231 --RFV RATES --861 WMR RATES

      LEFT JOIN   DS2FXRATE X
                  ON    X.EXRATEINTCODE = FX.EXRATEINTCODE
                  AND X.EXRATEDATE = (SELECT MAX(EXRATEDATE)FROM DS2FXRATE WHERE EXRATEDATE <= D.DATE_ AND EXRATEINTCODE=FX.EXRATEINTCODE)
                               
                WHERE S.ID=@ID
                AND       I.NUMBER = 1001 -- NET SALES OR REVENUE
                AND       D.FREQ = 'Q' -- QUARTERLY DATA
ORDER BY            D.YEAR_, D.SEQ




