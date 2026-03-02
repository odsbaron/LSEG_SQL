/*
	STARMINE COMBINED ALPHA MODEL (CAM) BEST MAPPING PRACTICE:
--------------------------------------------------------------------------------------------------------------------------------
THE QUERY BELOW PROVIDES THE BEST MAPPING PRACTICE FOR CAM. THE FIRST LEVEL LOOKS FOR QUOTEPERMID MATCHES.
WHERE NO QUOTEPERMID MATCHES EXIST, THE SECID WILL THEN BE UTILIZED TO FIND MATCHES.
FINALLY, IF NO MATCHES EXIST USING QUOTEPERMID OR SECID, THE INSTRUMENT PERMID** WILL BE USED.

MATCHES ARE THEN RE-RANKED BASED ON THE MAPPING METHOD (QUOTE, SECID, INSTRUMENT) AND THE STARTDATE OF THE SECCODE,
IN DESCENDING ORDER, SO THAT THE MOST RECENT SECCODE IS APPLIED.

** ONLY SEARCH NA INSTRUMENTS BECAUSE THERE IS NO MAPPING FOR GLOBAL INSTRUMENTS IN PERMSECMAPX
	

	
	MAINTENANCE LOG
	DATE			   DEVELOPER			ACTION						NOTES
	---------------------------------------------------------------------------------------------------------------------------------
	OCT 2020		ANDREW JACOBS		    CREATED
    MAR 2024        ANDREW JACOBS           REFACTOR                    Refactored for better readability
*/


WITH SM_IDENT_PERMSECID AS ( -- QuotePermIDs and corresponding SECIDs where there is a valid Instrument
                               SELECT ident.QuotePermID, M.SecID
                               FROM SMAIdent ident
                               LEFT JOIN SMAMap M ON M.QuotePermID = ident.QuotePermID
                               WHERE ident.InstrumentPermID IS NOT NULL
                           ),
     SECURITYMAP AS ( -- Starmine Security Master Mapping Ventype 23
                               SELECT SecCode, VenType, VenCode, Rank, Exchange, StartDate, EndDate, 1 AS REGCODE
                               FROM SecMapX
                               WHERE VenType = 23 -- Starmine
                               UNION ALL
                               SELECT SecCode, VenType, VenCode, Rank, Exchange, StartDate, EndDate, 0 AS REGCODE
                               FROM GSecMapX
                               WHERE VenType = 23 -- Starmine
                           ),
     NO_SECCODE_SM_IDENT_PERMSECID
         AS ( -- Starmine SECIDs/QuotePermIDs where SECID mapping does not exist to Security Master
                               SELECT smmap.SecID, smmap.QuotePermID
                               FROM SMAMap smmap
                               LEFT JOIN SECURITYMAP V ON V.VenCode = smmap.SecID AND V.SecCode IS NULL
                           ),
     NO_SECCODE_SYM_MAP AS ( -- MAP MISSING QUOTEPERMID SECCODES THROUGH STARMINE SECID SECCODES
                               SELECT ident.QuotePermID,
                                      ident.InstrumentPermID,
                                      ident.OrgPermID,
                                      ident.RIC,
                                      ident.EstimatePermID,
                                      ident.CmpCtry
                               FROM SMAIdent ident
                               LEFT JOIN PermSecMapX pmapx ON pmapx.EntPermID = ident.QuotePermID AND pmapx.EntType = 55
                               WHERE pmapx.SecCode IS NULL
                           ),

     INST_NO_PERMSECID AS (-- MAP MISSING QUOTEPERMID AND SECID SECCODES USING INSTRUMENT PERMID (LIMIT INSTRUMENT TO ONLY NA)
                               SELECT NQ2.QuotePermID,
                                      NQ2.InstrumentPermID,
                                      NQ2.OrgPermID,
                                      NQ2.RIC,
                                      NQ2.EstimatePermID,
                                      NQ2.CmpCtry,
                                      nscd.SecID
                               FROM NO_SECCODE_SYM_MAP NQ2
                               LEFT JOIN NO_SECCODE_SM_IDENT_PERMSECID nscd ON nscd.QuotePermID = NQ2.QuotePermID
                           ),
     QUOTEPERMID_MAP AS ( -- 1ST LEVEL MAPPING -> QUOTEPERMIDS MAPPED TO SECCODES
                            SELECT ident.QuotePermID,
                                   ident.InstrumentPermID,
                                   ident.OrgPermID,
                                   ident.RIC,
                                   ident.EstimatePermID,
                                   ident.CmpCtry,
                                   sipsid.SecID,
                                   pmapx.RegCode,
                                   pmapx.SecCode,
                                   pmapx.EntType,
                                   pmapx.StartDate,
                                   1 MAP_RANK
                            FROM SMAIdent ident
                            JOIN PermSecMapX pmapx
                                 ON pmapx.EntPermID = ident.QuotePermID AND EntType = 55 AND pmapx.Rank = (
                                                                                                              SELECT MIN(p.Rank)
                                                                                                              FROM PermSecMapX p
                                                                                                              WHERE p.SecCode = pmapx.SecCode AND
                                                                                                                    p.RegCode = pmapx.RegCode AND
                                                                                                                    p.EntType = pmapx.EntType AND
                                                                                                                    p.EntPermID = pmapx.EntPermID
                                                                                                          )
                            LEFT JOIN SM_IDENT_PERMSECID sipsid ON sipsid.QuotePermID = ident.QuotePermID
                            WHERE ident.InstrumentPermID IS NOT NULL
                        ),
     SM_SECID_MAP AS ( -- 2ND LEVEL MAPPING -> SECIDS MAPPED TO SECCODES
                            SELECT NQ.QuotePermID,
                                   NQ.InstrumentPermID,
                                   NQ.OrgPermID,
                                   NQ.RIC,
                                   NQ.EstimatePermID,
                                   NQ.CmpCtry,
                                   smmap.SecID,
                                   secmap.REGCODE,
                                   secmap.SecCode,
                                   NULL ENTTYPE,
                                   secmap.StartDate SECMAP_START,
                                   2 MAP_RANK
                            FROM NO_SECCODE_SYM_MAP NQ
                            JOIN SMAMap smmap ON smmap.QuotePermID = NQ.QuotePermID
                            JOIN SECURITYMAP secmap ON secmap.VenCode = smmap.SecID
                        ),
     INSTRUMENT_MAP AS ( -- 3RD LEVEL MAPPING -> INSTRUMENT PERMID MAPPED TO SECCODES
                            SELECT nsid.QuotePermID,
                                   nsid.InstrumentPermID,
                                   nsid.OrgPermID,
                                   nsid.RIC,
                                   nsid.EstimatePermID,
                                   nsid.CmpCtry,
                                   nsid.SecID,
                                   pmapx.RegCode,
                                   pmapx.SecCode,
                                   pmapx.EntType,
                                   pmapx.StartDate,
                                   3 MAP_RANK
                            FROM INST_NO_PERMSECID nsid
                            JOIN PermSecMapX pmapx ON pmapx.EntPermID = nsid.InstrumentPermID AND pmapx.EntType = 49 AND
                                                      pmapx.RegCode = 1 AND pmapx.Rank = (
                                                                                             SELECT MIN(p.Rank)
                                                                                             FROM PermSecMapX p
                                                                                             WHERE p.SecCode = pmapx.SecCode AND
                                                                                                   p.RegCode = pmapx.RegCode AND
                                                                                                   p.EntType = pmapx.EntType AND
                                                                                                   p.EntPermID = pmapx.EntPermID
                                                                                         )
                        )


SELECT map.QuotePermID,
       map.InstrumentPermID,
       map.OrgPermID,
       map.RIC,
       map.EstimatePermID,
       map.CmpCtry,
       map.SecID,
       map.RegCode,
       map.SecCode,
       map.EntType,
       map.MAP_RANK,
       CASE map.MAP_RANK
           WHEN 1
               THEN 'QuotePermID'
           WHEN 2
               THEN 'SECID'
           WHEN 3
               THEN 'InstrumentPermID'
       END MAPPING
FROM (
         SELECT *, ROW_NUMBER() OVER (PARTITION BY m.QuotePermID,m.RegCode, m.SecCode ORDER BY m.MAP_RANK) rn
         FROM (
                  SELECT *
                  FROM QUOTEPERMID_MAP qtmap
                  UNION
                  SELECT *
                  FROM SM_SECID_MAP sidmap
                  UNION
                  SELECT *
                  FROM INSTRUMENT_MAP instmap
              ) m
     ) map
WHERE map.rn = 1