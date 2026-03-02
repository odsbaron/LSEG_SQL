--Example SQL queries used for Rank Based Mapping video - 6605

--The first query example demonstrates the mapping of a North American QA ID to Datastream, Ventype 33:

-- QUERY 1:  NORTH AMERICAN MAPPING
SELECT
	M.Id
,	M.[Name]
,	M.CUSIP
,	P.*
FROM SECMSTRX M
JOIN SECMAPX P
	ON	M.SECCODE = P.SECCODE
	AND M.TYPE_ = 1
	AND P.VENTYPE = 33 --Datastream
WHERE M.ID = 'GE'


--Our 2nd query shows the use of fields Rank & Exchange for a dual listed security in North America When mapping to Datastream for exchange level data. 

-- QUERY 2:  MAPPING IN NORTH AMERICA FOR A DUAL LISTED QA ID USING DATASTREAM
SELECT
	M.Id
,	M.[Name]
,	M.CUSIP
,	M.SEDOL
,	M.SEDOL2
,	P.VenType
,	P.VenCode
,	P.Rank
,	P.Exchange
,   D.InfoCode
,	D.Region
,	Q.ExchIntCode
,	Q.ISOCurrCode
,	Q.IsPrimExchQt
,	E.ExchMnem
,	E.ExchName
,	E.ExchCtryCode
FROM SecMstrX M
JOIN SecMapX P
	ON	M.SecCode = P.SecCode
	AND M.Type_ = 1
	AND P.VenType = 33 --Datastream
JOIN DS2CtryQtInfo D
	ON P.VenCode = D.InfoCode
JOIN DS2ExchQtInfo Q
	ON D.InfoCode = Q.InfoCode
	AND Q.IsPrimExchQt = 'Y'
JOIN DS2Exchange E
	ON Q.ExchIntCode = E.ExchIntCode
WHERE M.ID = 'TOC' 


--For our third query, we use global QA ID’s to map to Worldscope, a fundamentals Ventype 

--QUERY 3	MAPPING A GLOABL QA ID FOR FUNDAMENTALS USING WORLDSCOPE
SELECT
	S.Id
,	S.Sedol
,	M.VenType
,	M.VenCode
,	M.Rank
,	M.Exchange
,	W.Code
,	W.WsId
,	W.Sedol
,	W.Name
,	W.Entity
,	W.IsoCtry
FROM GSecMstrX S
JOIN GSecMapX M
	ON S.SecCode = M.SecCode
	AND S.Type_ = 10
	AND M.VenType = 10
JOIN WSInfo W
	ON M.VenCode = W.Code
	--AND W.Entity = 'C'	--C for Company level mapping, S for security level mapping
WHERE S.Id IN ('@HONDA9','@SIEME18')



--The fourth query demonstrates mapping to Datastream and Worldscope using North American and Global QA IDs. 

-- 4	MAPPING NORTH AMERICAN AND GLOBAL QA IDs TO DATASTREAM AND WORLDSCOPE MAPPING
SELECT
	S.ID
,	S.NAME
,	S.CUSIP
,	S.SEDOL
,	S.SEDOL2
,	DI.INFOCODE
,	DI.DSQTNAME AS DS_NAME
,	DI.REGION	AS DS_REGION
,	D.RANK
,	D.EXCHANGE
,	W.VENCODE AS CODE
,	WI.NAME AS WS_NAME
,	WI.ENTITY
,	W.typ AS EXCHANGE

FROM VW_SECURITYMASTERX S 

JOIN VW_DS2MAPPING D		-- selects lowest rank per exchange
	ON S.SECCODE = D.SECCODE
	AND S.TYP = D.TYP

JOIN DS2CTRYQTINFO DI
	ON DI.INFOCODE = D.VENCODE

LEFT JOIN VW_WSCOMPANYMAPPING W -- if no direct mapping exists, primary issue of company is used
	ON S.SECCODE = W.seccode
	AND S.typ = W.typ

LEFT JOIN WSINFO WI
	ON W.VENCODE = WI.CODE

WHERE S.ID IN ('@HONDA9','@SIEME18','GE','TOC')	
	ORDER BY S.iD, D.RANK


--For our final query example, we leverage the security master and mapping views to see the different vendor coverage offered for a given QAID or identifier.

-- 5	MAPPING OR COVERAGE CHECK FOR VENTYPES USING QA ID OR OTHER IDENTIFIER
SELECT	M.ID, M.SECCODE, M.SEDOL, M.NAME, MP.RANK, MP.VENCODE ,MP.VENTYPE, V.VENNAME, MP.STARTDATE, MP.ENDDATE

FROM VW_SECURITYMASTERX M
JOIN VW_SECURITYMAPPINGX MP
	ON MP.SECCODE = M.SECCODE
	AND M.TYP = MP.TYP
JOIN SECVENTYPE V
	ON V.VENTYPE = MP.VENTYPE

WHERE M.SEDOL = '643514' AND MP.VENTYPE != 30
