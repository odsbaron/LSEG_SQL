/*
-- THIS QUERY TAKES A GIVEN ID AND RETURNS ITS SPLIT ADJUSTED PRICING ON A MONTH END DATES USING SPECIAL DATES.

MAINTENANCE LOG
				DEVELOPER			ACTION		NOTES
	------------------------------------------------------------------------------
		GREG MONEGRO		CREATED
*/



DECLARE     @ID   VARCHAR(20)
SET   @ID   = 'MSFT' -- MICROSOFT

SELECT      S.ID
      ,     S.CUSIP
      ,     S.NAME
      ,     SD.DATE_ AS MONTH_END
      ,     D.CLOSE_ * A.FACTOR AS ADJUSTED_PRICE
FROM         DBO.SECMSTRX S
      JOIN  DBO.SECMAPX M
            ON    M.SECCODE = S.SECCODE
            AND   M.VENTYPE = 1 -- DOMESTIC PRICING
            AND   M.EXCHANGE = 1 -- US PRICING
            AND S.TYPE_='1'
      JOIN  DBO.SDDATES_V SD
            ON    SD.CODE = 283 -- MONTH END DATES
            AND   SD.DATE_ <= GETDATE()
      JOIN  PRC.PRCDLY D
            ON    D.CODE = M.VENCODE
            AND   D.DATE_ =(  SELECT      MAX(DATE_)
                              FROM  PRC.PRCDLY
                              WHERE CODE = D.CODE
                              AND   DATE_ <= SD.DATE_ )
            
            AND   D.DATE_ BETWEEN M.STARTDATE AND M.ENDDATE
            
      JOIN  PRC.PRCADJ A
            ON    A.CODE = D.CODE
            AND   D.DATE_ BETWEEN A.STARTDATE AND A.ENDDATE
            AND   A.ADJTYPE = 1 -- ADJUSTED FOR SPLITS ONLY
WHERE       S.ID = @ID
ORDER BY SD.DATE_