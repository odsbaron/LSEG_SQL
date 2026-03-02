/*
	RDC Org Hierarchy (Recursive)
	------------------------------------------------------------------------------
	Provide an RDC OrgID and use recursion to find all immeidate parent relationships up to the ultimate parent Org

	NOTE: To improve performance it's recommended to add this index on RDCHistLNData
		CREATE NONCLUSTERED INDEX idx1_RDCHistLNData ON [dbo].[RDCHistLNData] ([Item],[EndDate]) INCLUDE ([Value_])

	MAINTENANCE LOG
	DATE			DEVELOPER			ACTION				        NOTES
	------------------------------------------------------------------------------
	16-June-2023    J.Sluciak           CREATED

*/

GO
DECLARE @OrgID int = 16945051; -- RDC OrgID
WITH ChildParent AS (
                        SELECT o.OrgID, o.GEMPermID AS OrgPermID, o.ComName, i.Value_ AS ParentOrgID
                        FROM RDCOrgInfo o
                        LEFT JOIN RDCHistLNData i ON i.EntityID = o.OrgID AND i.Item = 34559 -- ImmediateParentPI
                            AND i.EndDate IS NULL
                    ),
     Hierarchy AS (
                       SELECT OrgID, OrgPermID, ComName, ParentOrgID, 0 AS GenerationNumber
                       FROM ChildParent
                       WHERE OrgID = @OrgID

                       UNION ALL

                       SELECT p.OrgID, p.OrgPermID, p.ComName, p.ParentOrgID, GenerationNumber + 1 AS GenerationNumber
                       FROM ChildParent p
                       JOIN Hierarchy c ON p.OrgID = c.ParentOrgID

     )
SELECT hrcy.OrgID,
       hrcy.OrgPermID,
       hrcy.ComName,
       hrcy.ParentOrgID,
       hrcy.GenerationNumber,
       CASE
           WHEN hrcy.GenerationNumber = 0
               THEN 'Subsidiary'
           WHEN hrcy.GenerationNumber = MAX(hrcy.GenerationNumber) OVER (ORDER BY hrcy.GenerationNumber DESC )
               THEN 'Ultimate Parent'
           ELSE 'Immediate Parent'
       END HrcyLevel
FROM Hierarchy hrcy
LEFT JOIN RDCOrgInfo prnt ON prnt.OrgId = hrcy.ParentOrgID
ORDER BY GenerationNumber
OPTION (MAXRECURSION 25);
GO