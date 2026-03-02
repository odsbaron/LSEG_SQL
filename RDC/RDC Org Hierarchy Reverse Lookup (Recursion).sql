/*
	RDC Org Hierarchy Reverse Lookup (Recursive)
	------------------------------------------------------------------------------
    Provide an RDC OrgID, Find the Ultimate Parent, and use recursion to find all
	child org relationships to the ultimate parent Org

	NOTE: To improve performance it's recommended to add this index on RDCHistLNData
		CREATE NONCLUSTERED INDEX idx1_RDCHistLNData ON [dbo].[RDCHistLNData] ([Item],[EndDate]) INCLUDE ([Value_])

	MAINTENANCE LOG
	DATE			DEVELOPER			ACTION				        NOTES
	------------------------------------------------------------------------------
	16-June-2023    J.Sluciak           CREATED

*/
GO

DECLARE @OrgID int = 16945051; -- RDC OrgID
DECLARE @UltParent int = (-- Ultimate Parent
                             SELECT Value_
                             FROM RDCHistLNData
                             WHERE EndDate IS NULL AND Item = 34659 AND EntityID = @OrgID
                         );

WITH ChildParent AS (
                        SELECT o.OrgId, o.GEMPermID AS OrgPermID, o.ComName, i.Value_ AS ParentOrgID
                        FROM RDCOrgInfo o
                        LEFT JOIN RDCHistLNData i ON i.EntityID = o.OrgId AND i.Item = 34559 -- ImmediateParentPI
                            AND i.EndDate IS NULL
                    ),
     Hierarchy AS (
                        SELECT OrgId, OrgPermID, ComName, ParentOrgID, 0 AS GenerationNumber
                        FROM ChildParent
                        WHERE OrgId = @UltParent

                        UNION ALL

                        SELECT p.OrgId, p.OrgPermID, p.ComName, p.ParentOrgID, GenerationNumber + 1 AS GenerationNumber
                        FROM ChildParent p
                        JOIN Hierarchy c ON p.ParentOrgID = c.OrgId

                    )
SELECT hrcy.OrgId,
       hrcy.OrgPermID,
       hrcy.ComName,
       hrcy.ParentOrgID,
       prnt.ComName ParentComName,
       hrcy.GenerationNumber,
       IIF(hrcy.GenerationNumber = 0, 'Ultimate Parent', 'Subsidiary') HrcyLevel
FROM Hierarchy hrcy
LEFT JOIN RDCOrgInfo prnt ON prnt.OrgId = hrcy.ParentOrgID
ORDER BY GenerationNumber, OrgPermID, ParentComName, ComName
OPTION (MAXRECURSION 25)
GO