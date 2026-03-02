/*
	--------------------------------------------------------------------------------------------
	STARMINE M&A TARGET MODEL - Mapping
	--------------------------------------------------------------------------------------------

	The below query shows mapping from a QAID to Starmine M&A OrgPermid using RDC tables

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
	-------------------------------------------------------------------
	February 2024		Sabarinathan     				Created

*/
GO
DECLARE @qaid varchar(31) ='IBM';

WITH SECMSTR AS (
                    SELECT smx.SecCode, smx.Id, smx.Name, 1 RegCode
                    FROM SecMstrX smx
                    WHERE smx.Type_ = 1
                    UNION ALL
                    SELECT gsmx.SecCode, gsmx.Id, gsmx.Name, 0 RegCode
                    FROM GSecMstrX gsmx
                ),
     RDCMAP AS (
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
                    FROM OMAP map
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

SELECT mstr.SecCode, mstr.Id, mstr.[Name], univ.ORGPERMID, ma.*
FROM SECMSTR mstr
JOIN UNIVERSE univ ON univ.SecCode = mstr.SecCode AND univ.RegCode = mstr.RegCode
JOIN SMAMAAm ma ON ma.OrgPermID = univ.ORGPERMID
WHERE mstr.Id = @qaid
ORDER BY ma.TgtAsOfDate DESC;