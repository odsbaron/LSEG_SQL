/* TRBC History for a given RDC ORGID

This query pulls out all the TRBC history for a given RDC ORGID.

* Note: 5th level of granularity began around 2012

DATE_            AUTHOR                   COMMENTS
------------------------------------------------------------------------------------
2025-02-26      Andrew Jacobs             Refactor SQL to make less complex

*/
WITH trbc_hist AS (
                      SELECT pvt.OrgId,
                             pvt.NDAOrgID,
                             pvt.OrgPermID,
                             pvt.ComName,
                             pvt.StartDate,
                             pvt.EndDate,
                             pvt.TRBCId,
                             pvt.HierarchicalId,
                             pvt."1" Economic_Sector,
                             pvt."2" Business_Sector,
                             pvt."3" Industry_Group,
                             pvt."4" Industry_Sector,
                             pvt."5" Activity
                      FROM (
                               SELECT upvt.OrgId,
                                      upvt.NDAOrgID,
                                      upvt.OrgPermID,
                                      upvt.ComName,
                                      upvt.StartDate,
                                      upvt.EndDate,
                                      upvt.TRBCId,
                                      upvt.HierarchicalId,
                                      d.TRBCGrpId,
                                      d.Title
                               FROM (
                                        SELECT org.OrgId,
                                               org.NDAOrgID,
                                               org.GEMPermID OrgPermID,
                                               org.ComName,
                                               trbc.StartDate,
                                               trbc.EndDate,
                                               trbc.TRBCId,
                                               trbcd.TRBCGrpId,
                                               trbcd.HierarchicalId,
                                               IIF(trbcd.TRBCGrpId = 5, HierarchicalId, NULL) ActHrchyID,
                                               CAST(LEFT(trbcd.HierarchicalId, 8) AS bigint) IndHrcyID,
                                               CAST(LEFT(trbcd.HierarchicalId, 6) AS bigint) IndGrpHrcyID,
                                               CAST(LEFT(trbcd.HierarchicalId, 4) AS bigint) BusHrcyID,
                                               CAST(LEFT(trbcd.HierarchicalId, 2) AS bigint) EcoHrcyID,
                                               trbcd.Title
                                        FROM RDCOrgInfo org
                                        JOIN RDCTRBCData trbc ON trbc.OrgId = org.OrgId
                                        LEFT JOIN RDCTRBCInfoChg trbcd
                                                  ON trbcd.TRBCId = trbc.TRBCId AND trbcd.StartDate <= trbc.StartDate
                                    ) hrcy UNPIVOT (TRBCHrchy FOR TRBCLVL IN (ActHrchyID, IndHrcyID, IndGrpHrcyID, BusHrcyID, EcoHrcyID)) upvt
                               LEFT JOIN RDCTRBCInfoChg d
                                         ON d.HierarchicalId = upvt.TRBCHrchy AND d.StartDate <= upvt.StartDate
                           ) tr PIVOT ( MAX(Title) FOR TRBCGrpId IN ([1], [2], [3], [4], [5])) pvt
                  )
SELECT *
FROM trbc_hist
WHERE trbc_hist.OrgId = 6093 -- Thomson Reuters Corp.
ORDER BY StartDate;