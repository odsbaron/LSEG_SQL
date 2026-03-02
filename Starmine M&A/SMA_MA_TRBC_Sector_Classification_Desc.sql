
/* 
	--------------------------------------------------------------------------------------------
	STARMINE M&A TARGET MODEL - SECTOR & INDUSTRY CLASSIFICATION DESC USING RDC TRBC
	--------------------------------------------------------------------------------------------

	The below query shows getting TRBC Sector and Industry classification using RDC TRBC tables

	Licenses needed for this Query:
	Symbology-Basic
	Starmine Analytics - Basic
	Starmine Analytics - M&A Target Americas
	Starmine Analytics - M&A Target Asia Pacific
	Starmine Analytics - M&A Target Europe & Africa
	Security Masters/Maps Enhancement
    RDC TRBC
	
	 
	MAINTENANCE LOG
	Date				Developer				Action		Notes
	-------------------------------------------------------------------
	February 2024		Sabarinathan     				Created

*/

SELECT
d.OrgPermID,
(SELECT ComName FROM PermOrgRef WHERE OrgPermID = d.OrgPermID) AS CompanyName,
d.TgtAsOfDate,
d.TgtDataThroughDate,
d.TgtGlobalScore,
d.TgtRegionName,d.TgtRegionScore,
d.HQCountryID,ctry.[Description] AS Country,d.TgtCountryScore,
d.SectClassCode,sect.Title AS Sector,d.TgtSectorScore,
d.IndClassCode,ind.Title AS Industry,d.TgtIndustryScore
FROM
	(   SELECT * FROM SMAMAAM
		UNION 
		SELECT * FROM SMAMAAP
		UNION 
		SELECT * FROM SMAMAEA ) D 
JOIN RDCTRBCInfoChg sect ON sect.HierarchicalID = d.SectClassCode AND d.TgtAsOfDate BETWEEN sect.StartDate AND COALESCE(sect.EndDate,GETDATE())
JOIN RDCTRBCInfoChg ind ON ind.HierarchicalID = d.IndClassCode AND d.TgtAsOfDate BETWEEN ind.StartDate AND COALESCE(ind.EndDate,GETDATE())
JOIN PermCOde ctry ON ctry.Code = d.HQCountryID AND ctry.CodeType = 2
WHERE d.OrgPermID = 4295856150
AND d.TgtAsOfDate = '2013-12-17'
ORDER BY sect.StartDate ASC
