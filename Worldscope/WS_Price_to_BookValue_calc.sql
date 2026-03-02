/*
     Worldscope_Price-Book Value Extraction for Global Companies
      --------------------------------------------------------------------------
      THIS QUERY RETURNS PRICE TO BOOK VALUE RATIO ON A TIME SERIES BASIS USING 
	  WORLDSCOPE TABLES FOR GLOBAL COMPANIES
      
      MAINTENANCE LOG
      DATE              DEVELOPER               ACTION            NOTES
      ------------------------------------------------------------------------------
      03/2025           Sabarinathan		   CREATED
      12/2025           A.JACOBS			   UPDATED        Optimize performance using PIVOT

	  NOTE: The Query uses the period end close price to calculate the Price to Book value ratio

*/
WITH MAPPING AS (
                    SELECT M.Id, M.SecCode, M.Name, MAP.VenType, W.Code
                    FROM GSecMstrX M
                    JOIN GSecMapX MAP ON M.SecCode = MAP.SecCode AND MAP.VenType = 10 AND MAP.Rank = 1
                    JOIN WSInfo W ON W.Code = MAP.VenCode
                    WHERE M.Id = '@INFOS11'
                ),

     FINANCIAL AS (
                    SELECT M.Id,
                           M.SecCode,
                           M.Name,
                           M.VenType,
                           M.Code,
                           fpe.Value_ FISCAL_PERIOD_END_DATE,
                           f.Year_,
                           f.Freq,
                           f.Seq,
                           f.BOOK_VALUE_PS,
                           f.PRICE_TO_BOOK
                    FROM MAPPING M
                    JOIN (
                             SELECT fpvt.Code,
                                    fpvt.Freq,
                                    fpvt.Year_,
                                    fpvt.Seq,
                                    fpvt.Date_,
                                    fpvt."5491" BOOK_VALUE_PS,
                                    fpvt."9304" PRICE_TO_BOOK
                             FROM (
                                      SELECT fin.Code, fin.Item, fin.Freq, fin.Year_, fin.Seq, fin.Date_, fin.Value_
                                      FROM WSNData fin
                                      WHERE fin.Item IN (5491, 9304) AND
                                            EXISTS(
                                                      SELECT 1
                                                      FROM MAPPING
                                                      WHERE Code = fin.Code
                                                  )
                                  ) f PIVOT ( MAX(f.Value_) FOR Item IN ("5491", "9304") ) fpvt
                         ) f ON f.Code = M.Code
                    JOIN WSDData fpe
                         ON fpe.Code = f.Code AND fpe.Year_ = f.Year_ AND fpe.Seq = f.Seq AND fpe.Freq = f.Freq AND
                            fpe.Item = 5350
                )

SELECT *
FROM FINANCIAL F
ORDER BY F.Id, F.Year_, F.Freq, F.Seq;