/*


	STARMINE M&A TARGET MODEL

	------------------------------------------------------------------------------------------------

	USE THE STARMINE M&A TARGET MODEL, PULL DATASTREAM EQUITY PRICING AND CALCULATE THE FORWARD PERCENTAGE PRICE CHANGE

	**NOTE TABLE NAMES ARE REGIONAL SPECIFIC WITH SEPARATE LICENSING.  
	
	CREDIT CREDIT COMBINED
		USE SMAMAAM FOR AMERICAS.  
		USE SMAMAEA FOR EUROPE/MIDDLE EAST/AFRICA
		USE SMAMAAP FOR ASIA PACIFIC

	LICENSES NEEDED FOR THIS QUERY:
		SYMBOLOGY-BASIC
		STARMINE ANALYTICS - BASIC
		STARMINE ANALYTICS - M&A TARGET AMERICAS
		STARMINE ANALYTICS - M&A TARGET ASIA PACIFIC
		STARMINE ANALYTICS - M&A TARGET EUROPE & AFRICA
		SECURITY MASTERS/MAPS ENHANCEMENT
		DATASTREAM EQUITY

	DATE_             AUTHOR	                 COMMENTS                    EDITS
	------------------------------------------------------------------------------------
	FEB 2024         BRIAN LEUNG

	Reference:
	https://www.broadcom.com/company/news/financial-releases/60271
	Broadcom to Acquire VMware for Approximately $61 Billion in Cash and Stock

*/

DECLARE @QAID VARCHAR(10)
DECLARE @PSTART SMALLDATETIME
DECLARE @PEND SMALLDATETIME
SET @PSTART = '2022-05-20'
SET @PEND = '2024-02-06'
SET @QAID = 'VMW' -- 'Y0486S10' -- 'VMW'
;


WITH 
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
    UNION​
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
-- select * from UNIVERSE
,
DS_Map as (​
SELECT 
	--MX.SecCode, MX.Id, MX.Name
	MX.ID, MX.Name
	, OrgU.*
	, DI.InfoCode, DI.DsCode, DI.DSMnem
from vw_SecurityMasterX MX
join Universe OrgU
	on OrgU.SecCode = MX.SecCode
	and OrgU.Typ = MX.Typ
left join vw_Ds2Mapping MP
	on MP.SecCode = MX.SecCode
	and MP.Typ = MX.Typ
left join Ds2CtryQtInfo DI
	on DI.InfoCode = MP.VenCode
where MX.ID = @QAID
)

--select * from DS_Map

, DS_Price AS (
select 
	DM.* 
	, cast(PP.MarketDate as date) as MarketDate, PP.Close_
	, ROW_NUMBER() OVER(PARTITION BY PP.InfoCode ORDER BY PP.MARKETDATE) AS RN
from DS_Map DM
join vw_Ds2Pricing PP
	on PP.InfoCode = DM.InfoCode
    and PP.IsPrimExchQt = 'Y'
    and PP.AdjType = 2
WHERE
PP.MARKETDATE between @PSTART and @PEND
)

​
SELECT 
	DP.SecCode, DP.Id, DP.Name
	--, DP.InfoCode, DP.DsCode, DP.DSMnem
	, DP.OrgPermID
	, DP.MarketDate, DP.Close_
	, round((((DP2.CLOSE_- DP.CLOSE_) / DP.CLOSE_) * 100), 4) AS Mth1ForwardPctChg
	, round((((DP3.CLOSE_- DP.CLOSE_) / DP.CLOSE_) * 100), 4) AS Mth3ForwardPctChg
	, cast(MA.TgtAsOfDate as date) as TgtAsOfDate, cast(MA.TgtDataThroughDate as date) as TgtDataThroughDate
	, MA.TgtGlobalScore, MA.TgtRegionScore, MA.TgtCountryScore, MA.TgtSectorScore, MA.TgtIndustryScore
FROM DS_Price DP
join SMAMAAm MA
	ON MA.OrgPermID = DP.OrgPermID
left join DS_Price DP2
	on DP2.InfoCode = DP.InfoCode
    and DP.RN+20 = DP2.RN  -- 1 MONTH FORWARD PRICE
left join DS_Price DP3
	on DP3.InfoCode = DP.InfoCode
    and DP.RN+60 = DP3.RN  -- 3 MONTH FORWARD PRICE
WHERE 
 MA.TgtAsOfDate = DP.MarketDate

​