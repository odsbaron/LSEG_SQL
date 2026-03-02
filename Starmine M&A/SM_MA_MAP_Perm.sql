/* 
	--------------------------------------------------------------------------------------------
	STARMINE M&A TARGET MODEL - Mapping
	--------------------------------------------------------------------------------------------

	The below query shows Best Practices mapping using the Symbology tables.

	Licenses needed for this Query:
	Symbology-Basic
	Starmine Analytics - Basic
	Starmine Analytics - M&A Target Americas
	Starmine Analytics - M&A Target Asia Pacific
	Starmine Analytics - M&A Target Europe & Africa
	Security Masters/Maps Enhancement
        Symbology Basic
	

	MAINTENANCE LOG
	Date				Developer				Action		Notes
	----------------------------------------------------------------------------------------------
	February 2024		Sabarinathan     		Created


Notes: The below query connects the Seccode from Core tables to the OrgPermID. There are 2 versions, one using Perm table and other using RDC tables. This
query uses the Perm tables.
The OrgPermID can be further mapped to SMAMA* tables.The seccodes are at quote level. So, when searched using OrgpermID it should return all the seccodes for that OrgPermID. When searched using a seccode it should map to the corresponding OrgpermID along with region code indicating whether it's a global seccode or North American seccode.
The query uses Rank 1 logic and structured to map at the instrument level first and then map to the quote level for seccodes that dint map at the instrument level. If you don’t have the logic of excluding the Instrument level mapped SecCodes then you can get multiple OrgPermIDs returned. 
 
*/

/* Mapping Using Perm Tables:*/


;

WITH IMAP AS (
                 SELECT P.SecCode, P.RegCode, I.OrgPermID
                 FROM PermInstrRef I
                 JOIN PermSecMapX P ON P.EntPermID = I.InstrPermID AND P.EntType = 49 AND [RANK] = 1 ---Instrument level
                     AND P.RegCode = 1
                 WHERE I.OrgPermID IS NOT NULL
             ),
     ORGMAP AS (
                 SELECT *
                 FROM IMAP
                 UNION
                 SELECT P.SecCode, P.RegCode, I.OrgPermID
                 FROM PermInstrRef I
                 JOIN PermQuoteRef Q ON Q.InstrPermID = I.InstrPermID
                 JOIN PermSecMapX P ON P.EntPermID = Q.QuotePermID AND P.EntType = 55 AND [RANK] = 1 ----Quote level
                 WHERE I.OrgPermID IS NOT NULL AND
                       NOT EXISTS (
                                      SELECT 1
                                      FROM IMAP
                                      WHERE SecCode = P.SecCode AND RegCode = P.RegCode
                                  )

             )
SELECT *
FROM ORGMAP