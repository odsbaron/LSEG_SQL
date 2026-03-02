/* Current TRBC Hierarchal Tree for given OrgID

This query provides the current TRBC hierarchal code granularity breakdown for a given RDC OrgID.

DATE_            AUTHOR                   COMMENTS
------------------------------------------------------------------------------------
2025-02-26      Andrew Jacobs             Created

*/
SELECT ctrbc.OrgId,
       ctrbc.OrgPermID,
       ctrbc.ComName,
       ctrbc.TRBCLVL,
       CASE info.TRBCGrpId
           WHEN 1
               THEN 'Economic Sector'
           WHEN 2
               THEN 'Business Sector'
           WHEN 3
               THEN 'Industry Group'
           WHEN 4
               THEN 'Industry Sector'
           WHEN 5
               THEN 'Activity'
       END TRBC_LEVEL,
       info.TRBCId,
       info.TRBCGrpId,
       info.HierarchicalId,
       info.Title,
       info.ShortDesc
FROM (
         SELECT *
         FROM (
                  SELECT org.OrgId, org.GEMPermID OrgPermID, org.ComName, trmap.*
                  FROM RDCOrgInfo org
                  JOIN RDCTRBCData trbc ON trbc.OrgId = org.OrgId AND trbc.EndDate IS NULL
                  LEFT JOIN RDCTRBCMap trmap ON trmap.ActTRBCId = trbc.TRBCId
              ) i UNPIVOT ( TRBCID FOR TRBCLVL IN (ActTRBCId,IndTRBCId,IndGrpTRBCId,BusTRBCId,EcoTRBCId) ) upvt
     ) ctrbc
LEFT JOIN RDCTRBCInfo info ON info.TRBCId = ctrbc.TRBCID
WHERE ctrbc.OrgId = 41815 -- Apple
ORDER BY TRBCGrpId DESC;