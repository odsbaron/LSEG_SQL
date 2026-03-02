/* TRBC Hierarchy tree

This query returns the TRBC hierarchy tree for all TRBC Codes.

DATE_            AUTHOR                   COMMENTS
------------------------------------------------------------------------------------
12/2025     Andrew Jacobs                   Created

*/

SELECT trbcm.ActTRBCId,
       trbcd.TRBCId,
       trbcd.HierarchicalId,
       trbcd.TRBCGrpId,
       CASE trbcd.TRBCGrpId
           WHEN 1 THEN 'Economic Sector'
           WHEN 2 THEN 'Business Sector'
           WHEN 3 THEN 'Industry Group'
           WHEN 4 THEN 'Industry Sector'
           WHEN 5 THEN 'Activity'
       END AS TRBC_LEVEL,
       trbcd.StartDate,
       trbcd.EndDate,
       trbcd.Mnemonic,
       trbcd.ShortTitle,
       trbcd.Title,
       trbcd.ShortDesc,
       trbcd.LongDesc
FROM RDCTRBCMap trbcm
CROSS APPLY (
                VALUES (trbcm.ActTRBCId), (trbcm.IndTRBCId), (trbcm.IndGrpTRBCId), (trbcm.BusTRBCId), (trbcm.EcoTRBCId)
            ) AS tids(TRBCID)
JOIN RDCTRBCInfoChg trbcd ON trbcd.TRBCId = tids.TRBCID
ORDER BY trbcm.ActTRBCId, trbcd.TRBCGrpId DESC, trbcd.StartDate DESC;