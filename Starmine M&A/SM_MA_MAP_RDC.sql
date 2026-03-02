/*
	--------------------------------------------------------------------------------------------
	STARMINE M&A TARGET MODEL - Mapping
	--------------------------------------------------------------------------------------------

	The below query shows Best Practices mapping using the RDC tables.

	Licenses needed for this Query:
	Symbology-Basic
	Starmine Analytics - Basic
	Starmine Analytics - M&A Target Americas
	Starmine Analytics - M&A Target Asia Pacific
	Starmine Analytics - M&A Target Europe & Africa
	Security Masters/Maps Enhancement
        RDC Basic
	

	MAINTENANCE LOG
	Date				Developer				Action		Notes
	---------------------------------------------------------------------------------------------
	February 2024		Sabarinathan     		Created

Notes: 
The below query connects the Seccode from Core tables to the OrgPermID. There are 2 versions, one 
using Perm table and other using RDC tables. This query uses the RDC tables. 
	
The OrgPermID can be further mapped to SMAMA* tables.The seccodes are at quote level. So, when 
searched using OrgpermID it should return all the seccodes for that OrgPermID. When searched 
using a seccode it should map to the corresponding OrgpermID along with region code indicating
whether it's a global seccode or North American seccode.

The query uses Rank 1 logic and structured to map at the instrument level first and then map to the 
quote level for seccodes that dint map at the instrument level. If you don’t have the logic of 
excluding the Instrument level mapped SecCodes then you can get multiple OrgPermIDs returned. 
 */
;

WITH RDCMAP AS (
                   SELECT SecCode, VenType, VenCode, Rank, 1 AS RegCode
                   FROM RDCSecMapX rmapx
                   UNION
                   SELECT SecCode, VenType, VenCode, Rank, 0 AS RegCode
                   FROM RDCGSecMapX rgmapx
               ),
     OMAP AS (
                   SELECT map.SecCode, map.RegCode, org.GEMPermID AS ORGPERMID
                   FROM RDCOrgInfo org
                   JOIN RDCMAP map ON map.VenCode = org.OrgId AND map.VenType = 57 AND map.Rank = 1
               ),
     IMAP AS (
                   SELECT *
                   FROM OMAP
                   UNION
                   SELECT map.SecCode, map.RegCode, org.GEMPermID AS ORGPERMID
                   FROM RDCInstrInfo inst
                   JOIN RDCOrgInfo org ON org.OrgId = inst.OrgID
                   JOIN RDCMAP map
                        ON map.VenCode = inst.InstrID AND map.VenType = 49 AND map.Rank = 1 ---Instrument level
                   WHERE org.GEMPermID IS NOT NULL AND
                         NOT EXISTS (
                                        SELECT 1
                                        FROM OMAP
                                        WHERE SecCode = map.SecCode AND RegCode = map.RegCode
                                    ) ------Organizational level
               ),

     UNIVERSE AS (
                   SELECT *
                   FROM IMAP
                   UNION
                   SELECT map.SecCode, map.RegCode, org.GEMPermID AS ORGPERMID
                   FROM RDCInstrInfo inst
                   JOIN RDCOrgInfo org ON org.OrgId = inst.OrgID
                   JOIN RDCQuoteInfo qt ON qt.InstrID = inst.InstrID
                   JOIN RDCMAP map
                        ON map.VenCode = qt.QuoteID AND map.VenType = 55 AND map.Rank = 1 -------------Quote level
                   WHERE org.GEMPermID IS NOT NULL AND
                         NOT EXISTS (
                                        SELECT 1
                                        FROM IMAP
                                        WHERE SecCode = map.SecCode AND RegCode = map.RegCode
                                    )

               )

SELECT univ.SecCode, univ.RegCode, univ.ORGPERMID
FROM UNIVERSE univ