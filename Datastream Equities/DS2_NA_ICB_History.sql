/*
############# DATASTREAM ICB History ##################

Requires an ICB license through FTSE.

This query pulls out the ICB change history based on a QAID via DS2ICBCHG table.

Date			Author				comments                edits
----------------------------------------------------------------------
Nov 2013        Tri Nguyen			Created
Nov 2013		Mary Ann Serrahn	Added TQA ID and posted to library
2013-11-12		Alfred Lam			Code has been completely rewritten so that any QAID (global/na) can be used
									Rewriting of the code is also necessary as there are major flaws
									in the ICB conversion method used simple digit extraction will not work (see notes below)


Notes
------------------------------------------------------------------------------													
*1	Mapping of Oil and Gas supersector to industry needs to be treated as a 
	special case as the padded digit '0' in supersector code needs to be 
	represented as '1' (not 0 or 1000) to map to the correct industry
*2	Mapping of 8980 and 8990 needs to be treated as a special case as 
	the supersector code 8900 for the 2 sectors does not exist under the 
	ICB definition (at the time of writing on 08/11/2013) and is classified
	as 8700 instead	

*/


DECLARE @ID VARCHAR(20) = 'IBM'

SELECT		A.Id, A.Name, CI.InfoCode, CI.DsCode, ICB.StartDate, ICB.EndDate
		,	INDUSTRY.Code		AS [INDUSTRY CODE]
		,	INDUSTRY.Desc_		AS [INDUSTRY]
		,	SUPERSECTOR.Code	AS [SUPERSECTOR CODE]
		,	SUPERSECTOR.Desc_	AS [SUPERSECTOR]
		,	SECTOR.Code			AS [SECTOR CODE]
		,	SECTOR.Desc_		AS [SECTOR]
		,	SUBSECTOR.Code		AS [SUBSECTOR CODE]
		,	SUBSECTOR.Desc_		AS [SUBSECTOR]
FROM 
	(
		SELECT GX.SecCode,GX.ID,GX.Sedol,GX.ISIN,GX.Name, GM.VenCode	--Global
		FROM GSecMstrX GX
		JOIN GSecMapX GM
		ON GX.SecCode = GM.SecCode
		AND GM.VenType = 33
		AND GM.Rank = 1
		WHERE GX.Type_=10 
		UNION
		SELECT X.SecCode,X.ID,X.Sedol,X.ISIN,X.Name,M.VenCode			--North America
		FROM SecMstrX X
		JOIN SecMapX M
		ON X.SecCode = M.SecCode
		AND M.VenType = 33
		AND M.Rank = 1
		WHERE X.Type_=1 
	) A
JOIN DS2CtryQtInfo CI
ON CI.InfoCode = A.VenCode
JOIN DS2Security S
ON CI.DsSecCode = S.DsSecCode
JOIN DS2ICBChg ICB
ON ICB.DsCmpyCode = S.DsCmpyCode
JOIN	DS2XRef	INDUSTRY
ON INDUSTRY.Code = ISNULL(NULLIF(ICB.ICBCode/1000*1000,0),1)			--SEE *1 ABOVE
AND INDUSTRY.Type_ = 1007
JOIN	DS2XRef	SUPERSECTOR
ON SUPERSECTOR.Code = ISNULL(NULLIF(ICB.ICBCode/100*100,8900),8700)		--SEE *2 ABOVE
AND	SUPERSECTOR.Type_ = 1008
JOIN	DS2XRef	SECTOR
ON SECTOR.Code = ICB.ICBCode/10*10
AND SECTOR.Type_ = 1009
JOIN	DS2XRef	SUBSECTOR
ON SUBSECTOR.Code = ICB.ICBCode
AND SUBSECTOR.Type_ = 1
WHERE A.Id = @ID


---historical code created by previous authors, for reference only---
--SELECT 
--		S.ID
--,		S.NAME
--,		I.INFOCODE
--,		DSQTNAME
----,		DSSECNAME
--,		DSCODE	
--,		ICB.STARTDATE
--,		ICB.ENDDATE

--,		X4.CODE AS ICB_INDUSTRY
--,		X4.DESC_ AS INDUSTRY
--,		X3.CODE AS ICB_SUPERSECTOR	
--,		X3.DESC_ AS SUPER_SECTOR
--,		X2.CODE AS ICB_SECTOR
--,		X2.DESC_ AS SECTOR
--,		X.CODE AS ICB_SUBSECTOR
--,		X.DESC_ AS	SUBSECTOR


--FROM	DS2ICBCHG ICB --DSCOMPANY CODE

--JOIN	DS2SECURITY SEC  --DSCMPYCODE
--	ON	SEC.DSCMPYCODE = ICB.DSCMPYCODE

--JOIN	DS2CTRYQTINFO I
--	ON	I.DSSECCODE = SEC.DSSECCODE 

---- NORTH AMERICAN MAPPING ONLY
----JOIN	SECMAPX M
----	ON  M.VENCODE = I.INFOCODE
----	AND RANK = 1
----	AND M.VENTYPE = 33

----JOIN	SECMSTRX S
----	ON  S.SECCODE = M.SECCODE
----	AND S.TYPE_ = 1 -- EQUITIES
	
---- GLOBAL MAPPING ONLY
--JOIN	GSECMAPX M
--	ON  M.VENCODE = I.INFOCODE
--	AND RANK = 1
--	AND M.VENTYPE = 33

--JOIN	GSECMSTRX S
--	ON  S.SECCODE = M.SECCODE
	
--LEFT JOIN	DS2XREF X --SUBSECTOR
--	ON		X.CODE = ICB.ICBCODE
--	AND		X.TYPE_ = 1

--LEFT JOIN	DS2XREF X2 --SECTOR
--	--ON		X2.CODE = ICB.ICBCODE
--	ON		X2.TYPE_ = 1009
--	AND		X2.CODE = LEFT(ICB.ICBCODE, 3) + '0'

--LEFT JOIN	DS2XREF X3 --SUPERSECTOR
--	ON		X3.TYPE_ = 1008
--		AND		X3.CODE = LEFT(ICB.ICBCODE, 2) + '00'
		
--LEFT JOIN	DS2XREF X4 --INDUSTRY
--	ON		X4.TYPE_ = 1007
--		AND		X4.CODE = LEFT(ICB.ICBCODE, 1) + '000'
			
----where	SEC.dscmpycode = 136749
----WHERE	I.INFOCODE = 218744
----WHERE S.ID IN ( 
----'EIEP.V'
----,'01908710'
----,'03239310'
----,'12490K10'
----,'17119610'
----,'29647010'
----,'36985610'
----,'69076810'
----,'74158710'
----,'AA'
----,'AIG'
----,'AXP'
----,'BA'
----,'BAC'
----,'BS'
----,'C'
----,'CAT'
----,'CHV'
----,'CMB'
----,'DD'
----,'DIS'
----,'EFX'
----,'EK'
----,'FO'
----,'GE'
----,'GM'
----,'GT'
----,'HD'
----,'HON'
----,'HWP'
----,'IBM'
----)

--WHERE	S.ID in (

--'@SMITH20'
--,'@IGROU1'
--,'@SMITH33'
--,'@BABCO9'
--,'@RYANA3'
--,'@INTER47'
--,'@ICAPO2'
--,'@ATLAS11'
--,'@CHRIS8'
--,'@ATLAS13'
--,'@EONAG3'
--,'@CELES1'
--,'@LUFTH3'
--,'@SAMPO1'
--,'@ALLIA45'
--,'@ROYAL3'
--,'@ASSOC4'
--,'@BOWAT2'
--,'@AVIVA8'
--,'@CRODA2'
--,'@BBCBR3'
--,'@COCAC13'
--,'@INVIK2'
--,'@KYMME3'
--,'@HANNO2'
--,'@MEDIO1'
--,'@MICHE8'
--,'@DANSK23'
--,'@STOLT4'
--,'@MODER3'
--,'@DASSA5'
--,'@ACSAC1'
--,'@BARRY3'
--,'@CNPAS1'
--,'@SECUR32'
--,'@IBERD2'
--,'@IMERY1'
--,'@PAKHO3'
--,'@KERRY5'
--,'@WARTS4'
--,'@ANTOF1'
--,'@LVMHM9'
--,'@EMGPN1'
--,'@MGTEC1'
--,'@AXAFF4'
--,'@DEUTS29'
--,'@MUENC3'
--,'@BICEU1'
--,'@NORDE21'
--,'@UCBNP1'
--)


--ORDER BY S.ID, ICB.STARTDATE

