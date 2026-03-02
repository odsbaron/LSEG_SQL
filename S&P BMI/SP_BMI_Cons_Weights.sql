/* 
----------- BMI INDEX MEMBER LIST & WEIGHTS----------------------------------------------------
THIS QUERY OUTPUTS THE MEMBERLIST AND IT'S WEIGHTS,SHARES FOR THE GIVEN SP BMI INDEX

MAINTENANCE LOG
	Date			Developer			Action		Notes
	------------------------------------------------------------------------------
	2013-09-24	RAMSUNDAR GANESAN		CREATED
	

*/

DECLARE @DATE AS SMALLDATETIME
SET @DATE = '4/1/11'


SELECT                    @DATE AS DATE
                ,                               I.INDEXMNEM
                ,                               I.NAME_ AS INDEXNAME
                ,                               S.SEDOL
                ,                               S.NAME_
                ,                               S.CTRYCODE
                ,                               C.*
                ,                               W.DATE_ AS INDEXWGTDATE
                ,                               W.INDEXWEIGHT
                ,                               W.INDEXNUMSHARES
                ,                               W.INDEXFAMCODE
FROM        IDXBMIINFO I
LEFT JOIN                IDXBMICONST C
ON                                           C.IDXCODE = I.IDXCODE
LEFT JOIN                IDXBMISECINFO S
ON                                           S.SECCODE = C.SECCODE

LEFT JOIN                IDXBMISECWEIGHTS W
ON                                           W.SECCODE = S.SECCODE
AND                                        W.DATE_ = @DATE
AND                                        W.INDEXFAMCODE = 0 -- 0 = BMI, 1 = PROP

WHERE                   I.INDEXMNEM = 'SPCBMIRGLUSD' --S&P GLOBAL BMI (US DOLLAR)
AND                                        @DATE BETWEEN C.STARTDATE AND ISNULL(C.ENDDATE,'2079-01-01')
