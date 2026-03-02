/* Own v2 Institution vs. Insider Ownership Stats

This query calculates ownership statistics for a given InstrID.  It compares Institutional vs. Insider ownership

DATE_            AUTHOR                   COMMENTS
------------------------------------------------------------------------------------
2025-02-26      Andrew Jacobs             Created


*/
WITH OWN_UNIV AS (
                     SELECT o2omap.InstrId,
                            o2omap.OwnershipId,
                            ires.LgcyInvestorId,
                            ires.InvTypeCode,
                            IIF(ires.InvTypeCode IN ('101', '102', '103', '104', '106', '107', '108', '110',
                                                     '112', '113', '114', '116', '117', '201', '202'), 'Institution',
                                'Strategic-Insider') INVESTOR_CATEGORY
                     FROM Own2OwnerMap o2omap
                     JOIN Own2InvResume ires ON ires.LgcyInvestorId = o2omap.LgcyInvestorId
                     WHERE ires.InvTypeCode IN
                           ('101', '102', '103', '104', '106', '107', '108', '110', '111', '112', '113', '114', '116',
                            '117', '201', '202', '301', '302', '303', '304', '305', '306')
                 ),
     OWN_STATS AS (
                     SELECT ocso.AS_OF_DATE,
                            ocso.INSTRPERMID,
                            ocso.INVESTOR_CATEGORY,
                            ocso.NUM_HOLDERS,
                            ocso.TOTAL_SHARES_HELD,
                            ocso.TOTAL_PERCENT_HELD,
                            ocso.TOTAL_PERCENT_FFLT_HELD
                     FROM (
                              SELECT GETDATE() AS_OF_DATE,
                                     ouniv.InstrId INSTRPERMID,
                                     ouniv.INVESTOR_CATEGORY,
                                     COUNT(ouniv.LgcyInvestorId)
                                           OVER (PARTITION BY ouniv.InstrId, ouniv.INVESTOR_CATEGORY) AS NUM_HOLDERS,
                                     SUM(consh.ShsHld)
                                         OVER (PARTITION BY ouniv.InstrId, ouniv.INVESTOR_CATEGORY) AS TOTAL_SHARES_HELD,
                                     ((SUM(consh.ShsHld) OVER (PARTITION BY ouniv.InstrId, ouniv.INVESTOR_CATEGORY)) /
                                      CAST(shrsout.NumOfShOut AS float)) * 100 AS TOTAL_PERCENT_HELD,
                                     ((SUM(consh.ShsHld) OVER (PARTITION BY ouniv.InstrId, ouniv.INVESTOR_CATEGORY)) /
                                      (shrsout.NumOfShOut * (offlt.FreeFltPct / 100))) * 100 AS TOTAL_PERCENT_FFLT_HELD,
                                     ROW_NUMBER() OVER (PARTITION BY ouniv.InstrId,ouniv.INVESTOR_CATEGORY ORDER BY ouniv.InstrId) rn
                              FROM OWN_UNIV ouniv
                              JOIN Own2CHoldDet consh
                                   ON consh.OwnershipId = ouniv.OwnershipId AND consh.EffectToDate >= GETDATE() AND
                                      consh.ShsHld != 0
                              LEFT JOIN Own2InstrShOut shrsout
                                        ON shrsout.InstrId = ouniv.InstrId AND shrsout.EffectToDate > GETDATE() AND
                                           GETDATE() >= shrsout.ShOutDate
                              LEFT JOIN Own2InstrFreeFlt offlt ON offlt.InstrId = ouniv.InstrId AND
                                                                  GETDATE() BETWEEN offlt.EffectFromDate AND offlt.EffectToDate AND
                                                                  offlt.CalcBasisCode = 1
                          ) ocso
                     WHERE rn = 1
                 )

SELECT *
FROM OWN_STATS ostat
WHERE INSTRPERMID = 8590928394 -- NVIDIA
;