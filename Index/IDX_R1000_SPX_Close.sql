
/*
	IDX -INDEX PRICING
	--------------------------------------------
	
-- THIS QUERY TAKES A GIVEN INDEX AND RETURNS ITS PRICING HISTORY

	
	MAINTENANCE LOG
	DATE			DEVELOPER			ACTION		NOTES
	------------------------------------------------------------------------------
	2009-09-17	GREG MONEGRO		CREATED
       2013-11-11       RAMSUNDAR GANESAN       POSTED 
	2014-02-28		T. NGUYEN		ADDED S&P QUERY
	2021-06-09		J. Sluciak		Updated query for new IdxRDaily table
*/


DECLARE @TICKER	VARCHAR(20)
SET	@TICKER = 'RUI_IDX' -- RUSSELL 1000

SELECT 		I.NAME
	,	D.*
FROM 		 DBO.IDXINFO I
	JOIN	 (SELECT * FROM dbo.IDXDAILY UNION SELECT * FROM dbo.IdxRDaily) D
		ON	D.CODE = I.CODE
	
WHERE		I.TICKER = @TICKER


-----------------------------------------------
/* 
DECLARE @TICKER   VARCHAR(20)
SET   @TICKER = 'SPX_IDX' -- S&P

SELECT            I.NAME
      ,     D.*
FROM         DBO.IDXINFO I
      JOIN   (SELECT * FROM dbo.IDXDAILY UNION SELECT * FROM dbo.IdxRDaily) D
            ON    D.CODE = I.CODE
      
WHERE       I.TICKER = @TICKER

*/