/*
	--------------------------------------------------------------------------------
	MARKETPSYCH INDICES (RMI) 
	--------------------------------------------------------------------------------

	THIS QUERY SET PROVIDES COMPANY GROUP ASSET SAMPLE QUERY

	MAINTENANCE LOG
	DATE			DEVELOPER				ACTION			NOTES
	--------------------------------------------------------------------------------
	JAN 2021		BRIAN LEUNG			CREATED

*/

-- Company Group index scores
select GI.AstID, GI.AstCode, GI.AstDesc as Asset_Description, GI.AstDomCls as Domicile_Classification, GI.AstCat as Asset_Categorization
, C.Desc_ as DataType_Desc
, GD.*
from MPICmpGrpInfo GI
join MPICmpGrpData GD
	on GD.AstId = GI.AstId
join MPICode C
	on C.Code = GD.DataType -- News / Social / News_Social
	and C.Type_ = 2
where
GD.Date_ >= '20210101'
order by GI.AstID, GD.DataType, GD.Date_