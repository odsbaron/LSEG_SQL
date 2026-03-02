/* 
	--------------------------------------------------------------------------------------------
	STARMINE M&A TARGET MODEL - MODEL RANK RETRIEVAL FOR FTSE 100 CONSTITUENTS FOR A GIVEN DATE
	--------------------------------------------------------------------------------------------

	The below query shows model ranks of FTSE 100 constituents for a given date, with respect to StarMine M&A Target Model 

	Licenses needed for this Query:
	Symbology-Basic
	RDC ALL
	Starmine Analytics - Basic
	Starmine Analytics - M&A Target Americas
	Starmine Analytics - M&A Target Asia Pacific
	Starmine Analytics - M&A Target Europe & Africa
	Security Masters/Maps Enhancement
	Datastream Indices
	Datastream Index Constituents Mthly - Base



	MAINTENANCE LOG
	Date				Developer				Action		Notes
	-------------------------------------------------------------------
	April 2024		    L BI    				Created

*/

use qai_master
Declare @Date datetime
set @Date = '1/31/2024'

--- Retrieve FTSE 100 constituents as of inputted date
;With IndexList As 
(select b.DSIndexMnem, c.SecCode, a.InfoCode, c.Typ
from Ds2ConstMth a
join DS2EquityIndex b on a.IndexListIntCode=b.IndexListCode
join vw_SecurityMappingX c on c.vencode=a.InfoCode
						   and c.ventype=33 --- Datastream
						   and @Date between c.StartDate and c.EndDate --- applicable for Datastream Global only
						   and @Date between a.StartDate and a.EndDate
where a.IndexListIntCode=3670 --- FTSE 100
),


--- Apply best mapping practice for the entire StarMine universe
RDCMAP AS (
    SELECT *,1 AS TYP FROM RDCSECMAPX
    UNION
    SELECT *,6 AS TYP FROM RDCGSECMAPX
)
,
OMAP AS (
    SELECT P.SECCODE,P.TYP,O.GEMPERMID AS ORGPERMID
    FROM RDCORGINFO O
    JOIN RDCMAP P ON P.VENCODE = O.ORGID AND P.VENTYPE = 57 AND P.RANK =1
)
,
IMAP AS (
    SELECT * FROM OMAP
    
    UNION
​
    SELECT P.SECCODE,P.TYP,O.GEMPERMID AS ORGPERMID
    FROM RDCINSTRINFO I
    JOIN RDCORGINFO O ON O.ORGID = I.ORGID
    JOIN RDCMAP P ON P.VENCODE  = I.INSTRID AND P.VENTYPE = 49 AND P.RANK = 1 ---Instrument level
    WHERE O.GEMPERMID IS NOT NULL AND NOT EXISTS (SELECT * FROM OMAP WHERE SECCODE = P.SECCODE AND TYP = P.TYP) ------Organizational level
)
,
UNIVERSE AS (
    SELECT * FROM IMAP
    UNION
    SELECT P.SECCODE,P.TYP,O.GEMPERMID AS ORGPERMID
    FROM RDCINSTRINFO I
    JOIN RDCORGINFO O ON O.ORGID = I.ORGID
    JOIN RDCQUOTEINFO Q ON Q.INSTRID = I.INSTRID
    JOIN RDCMAP P ON P.VENCODE = Q.QUOTEID AND P.VENTYPE = 55 AND P.RANK = 1 -------------Quote level
    WHERE O.GEMPERMID IS NOT NULL AND NOT EXISTS (SELECT * FROM IMAP WHERE SECCODE = P.SECCODE AND TYP = P.TYP)
)

--- Retrieve model ranks for FTSE 100 constituents 
select
@Date as [IndexDate],
list.DSIndexMnem,
ms.[Name],
univ.SecCode,
univ.OrgPermID, 
dsc.Description as [CmpCountry],
sect.Title as [Sector],
ind.Title as [Industry],
ma.TgtAsOfDate,
ma.TgtGlobalScore, 
ma.TgtRegionScore, 
ma.TgtCountryScore,
ma.TgtSectorScore,
ma.TgtIndustryScore
from      IndexList list 
left join Universe univ on univ.SecCode=list.SecCode and univ.typ=list.typ
left join 
			(	select * from SMAMAAm
				union 
				select * from SMAMAAp
				union
				select * from SMAMAEa ) ma on ma.OrgPermID=univ.OrgPermID and ma.TgtAsOfDate=@Date
left join RDCTRBCInfoChg sect ON sect.HierarchicalID = ma.SectClassCode AND ma.TgtAsOfDate BETWEEN sect.StartDate AND COALESCE(sect.EndDate,GETDATE())
left join  RDCTRBCInfoChg ind ON ind.HierarchicalID = ma.IndClassCode AND ma.TgtAsOfDate BETWEEN ind.StartDate AND COALESCE(ind.EndDate,GETDATE())
left join vw_SecurityMasterX ms on ms.SecCode=list.SecCode and ms.typ=list.typ
left join PermCode dsc on dsc.Code = ma.HQCountryID and dsc.CodeType = 2
where ma.TgtGlobalScore is not null
order by ma.TgtGlobalScore desc

