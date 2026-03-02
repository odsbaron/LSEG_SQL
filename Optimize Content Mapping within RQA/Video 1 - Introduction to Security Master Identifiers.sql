USE qai_master;
GO
/*
	Introduction to Security Master Identifiers
	Topics Covered Include:
		- Security Master Tables
		- QAID
		- Major Identifiers: SEDOL, CUSIP, RIC, ISIN, PermID
*/	

--QAID AND ISSUER
SELECT 'CORE MASTER' AS Vendor, MS.ID, MS.Name, MS.SecCode, MS.Typ, MS.Sedol, MS.Cusip, MS.ISIN, MS.Country
FROM vw_SecurityMasterX MS
WHERE ID IN (
'C'				--Citigroup
,'@ROYAL3'		--ROYAL DUTCH SHELL 'A'SHS EUR0.07(GBP)
,'@ROYAL47'		--ROYAL DUTCH SHELL 'A'SHS EUR0.07 --(DUTCH LISTING)
,'TWX'			--TIME WARNER INC COM
,'AOL'			--TIME WARNER INC COM NEW
,'LEH'			--LEHMAN BROS HLDGS INC COM
,'TOC'			--THOMSON REUTERS CORP. COM NEW
			)
ORDER BY NAME


--CORE SEDOL CHANGES GLOBAL
SELECT 'CORE SEDOLS' AS Vendor, MS.ID, MS.Name, 6 AS Typ, S.* 
FROM vw_SecurityMasterX MS 
JOIN GSecSdlChg S 
ON MS.SecCode = S.SecCode AND MS.Typ = 6 --GLOBAL EQUITIES
WHERE MS.SecCode IN (52330, 703) 
ORDER BY MS.SecCode, S.StartDate

--CORE CUSIP CHANGES NORTH AMERICA
SELECT 'CORE CUSIPS' AS Vendor, MS.ID, MS.Name, 1 AS Typ, S.*
FROM vw_SecurityMasterX MS 
JOIN SecCspChgX S 
ON MS.SecCode = S.SecCode AND MS.Typ = 1 --NA EQUITIES 
WHERE MS.SecCode IN (75775, 75783, 14360, 41791, 75538) 
ORDER BY MS.SecCode, S.StartDate

-- CORE SEDOL CHANGES NORTH AMERICA
SELECT 'CORE SEDOLS' AS Vendor, MS.ID, MS.Name, 6 AS Typ, S.* 
FROM vw_SecurityMasterX MS 
JOIN SecSdlChgX S 
ON MS.SecCode = S.SecCode AND MS.Typ = 1 --NORTH AMERICA EQUITIES
WHERE MS.SecCode IN (75538) 
ORDER BY MS.SecCode, S.StartDate

SELECT 'CORE SEDOLS' AS Vendor, MS.ID, MS.Name, 6 AS Typ, S.* 
FROM vw_SecurityMasterX MS 
JOIN SecSdl2ChgX S 
ON MS.SecCode = S.SecCode AND MS.Typ = 1 --NORTH AMERICA EQUITIES
WHERE MS.SecCode IN (75538) 
ORDER BY MS.SecCode, S.StartDate;


--SYMBOLOGY (PERMID)
SELECT DISTINCT 'SYMBOLOGY' AS SOURCE, POR.OrgPermID, POR.ComName AS PermOrgName, PIR.InstrPermID, PIR.ComName AS PermInstrName, PIR.IsPrimary AS IsPrimInstr, PQR.QuotePermID, PQR.ComName AS PermQuoteName, PQR.Status, PQR.IsPrimary AS IsPrimQuote, PQR.ExchCode, PQR.Ticker, R.RIC
, MS.ID, MS.Name
FROM PermOrgRef POR
JOIN PermInstrRef PIR ON PIR.OrgPermID = POR.OrgPermID AND PIR.IsPrimary =  1
JOIN PermQuoteRef PQR ON PQR.InstrPermID = PIR.InstrPermID AND PQR.IsPrimary =  1
JOIN PermSecMapX MP ON MP.EntPermID = PQR.QuotePermID AND MP.[Rank] = (SELECT MIN([Rank]) FROM PermSecMapX WHERE SecCode = MP.SecCode AND RegCode = MP.RegCode AND EntType = MP.EntType AND EntPermID = mp.EntPermID)
JOIN vw_SecurityMasterX MS ON MS.SecCode = MP.SecCode AND MS.Typ = CASE WHEN MP.RegCode = 0 THEN 6 ELSE MP.RegCode END AND MP.EntType = 55 --QUOTE LEVEL
OUTER APPLY (SELECT TOP 1 RIC FROM PermRICData WHERE QuotePermID = PQR.QuotePermID ORDER BY StartDate DESC) R
WHERE MS.ID IN (
'C'				--Citigroup
,'@ROYAL3'		--ROYAL DUTCH SHELL 'A'SHS EUR0.07(GBP)
,'@ROYAL47'		--ROYAL DUTCH SHELL 'A'SHS EUR0.07(GBP)
,'@ROYAL140'	--ROYAL DUTCH PETROL EUR0.56
,'TWX'			--TIME WARNER INC COM
,'AOL'			--TIME WARNER INC COM NEW
,'LEH'			--LEHMAN BROS HLDGS INC COM
			)
ORDER BY POR.OrgPermID, PIR.InstrPermID, PQR.QuotePermID


--PERM SEDOLS
SELECT 'PERM SEDOLS' AS Source, PQR.InstrPermID, PQR.QuotePermID, MS.ID, PQR.ComName AS QuoteName, PQR.Status, PQR.IsPrimary, PQR.ExchCode, PQR.Ticker, S.*
FROM PermQuoteRef PQR
JOIN PermSedolData S ON S.QuotePermID = PQR.QuotePermID
JOIN PermSecMapX MP ON MP.EntPermID = PQR.QuotePermID AND MP.[Rank] = (SELECT MIN([Rank]) FROM PermSecMapX WHERE SecCode = MP.SecCode AND RegCode = MP.RegCode AND EntType = MP.EntType AND EntPermID = mp.EntPermID)
JOIN vw_SecurityMasterX MS ON MS.SecCode = MP.SecCode AND MS.Typ = CASE WHEN MP.RegCode = 0 THEN 6 ELSE MP.RegCode END AND MP.EntType = 55 --QUOTE LEVEL
WHERE PQR.QuotePermID IN 
(
55838222441		--ROYAL DUTCH SHELL CL A ORD
,55838326299	--TIME WARNER ORD
,55838323755	--LEHMAN BROS HLDG ORD
,21475428338	--ROYAL DUTCH STK
,21475301987	--TIME WARNER STK
,55838320467	--CITIGROUP ORD
)
ORDER BY ComName, StartDate



--PERM CUSIPS
SELECT 'PERM CUSIPS' AS Source, PQR.InstrPermID, PQR.ValQuotePermID AS QuotePermID, MS.ID, PQR.ComName AS QuoteName, PQR.Status, PQR.IsPrimary, S.*
FROM PermInstrRef PQR
JOIN PermCusipData S ON S.InstrPermID = PQR.InstrPermID
JOIN PermSecMapX MP ON MP.EntPermID = PQR.ValQuotePermID AND MP.[Rank] = (SELECT MIN([Rank]) FROM PermSecMapX WHERE SecCode = MP.SecCode AND RegCode = MP.RegCode AND EntType = MP.EntType AND EntPermID = mp.EntPermID)
JOIN vw_SecurityMasterX MS ON MS.SecCode = MP.SecCode AND MS.Typ = CASE WHEN MP.RegCode = 0 THEN 6 ELSE MP.RegCode END AND MP.EntType = 55 --QUOTE LEVEL
WHERE s.CUSIP IN 
(
 '00184A105'	--TIME WARNER ORD
,'524908100'	--LEHMAN BROS HLDG ORD
,'887315109'	--TIME WARNER STK
,'172967101'	--CITIGROUP ORD
)
ORDER BY ComName, StartDate





--PERM RIC
SELECT 'PERM SEDOLS' AS Source, PQR.InstrPermID, PQR.QuotePermID, MS.ID, PQR.ComName AS QuoteName, PQR.Status, PQR.IsPrimary, PQR.ExchCode, PQR.Ticker, R.*
FROM PermQuoteRef PQR
JOIN PermRICData R ON R.QuotePermID = PQR.QuotePermID
JOIN PermSecMapX MP ON MP.EntPermID = PQR.QuotePermID AND MP.[Rank] = (SELECT MIN([Rank]) FROM PermSecMapX WHERE SecCode = MP.SecCode AND RegCode = MP.RegCode AND EntType = MP.EntType AND EntPermID = mp.EntPermID)
JOIN vw_SecurityMasterX MS ON MS.SecCode = MP.SecCode AND MS.Typ = CASE WHEN MP.RegCode = 0 THEN 6 ELSE MP.RegCode END AND MP.EntType = 55 --QUOTE LEVEL
WHERE PQR.QuotePermID IN 
(
55838222441		--ROYAL DUTCH SHELL CL A ORD
,55838326299	--TIME WARNER ORD
,55838323755	--LEHMAN BROS HLDG ORD
,21475428338	--ROYAL DUTCH STK
,21475301987	--TIME WARNER STK
,55838320467	--CITIGROUP ORD
)
ORDER BY ComName, StartDate

--PERM ISINS
SELECT 'PERM ISINS' AS Source, PQR.InstrPermID, PQR.QuotePermID, MS.ID, PQR.ComName AS QuoteName, PQR.Status, PQR.IsPrimary, PQR.ExchCode, PQR.Ticker, S.*
FROM PermQuoteRef PQR
JOIN PermISINData S ON S.InstrPermID = PQR.InstrPermID
JOIN PermSecMapX MP ON MP.EntPermID = PQR.QuotePermID AND MP.[Rank] = (SELECT MIN([Rank]) FROM PermSecMapX WHERE SecCode = MP.SecCode AND RegCode = MP.RegCode AND EntType = MP.EntType AND EntPermID = mp.EntPermID)
JOIN vw_SecurityMasterX MS ON MS.SecCode = MP.SecCode AND MS.Typ = CASE WHEN MP.RegCode = 0 THEN 6 ELSE MP.RegCode END AND MP.EntType = 55 --QUOTE LEVEL
WHERE PQR.QuotePermID IN 
(
55838222441		--ROYAL DUTCH SHELL CL A ORD
,55838326299	--TIME WARNER ORD
,55838323755	--LEHMAN BROS HLDG ORD
,21475428338	--ROYAL DUTCH STK
,21475301987	--TIME WARNER STK
,55838320467	--CITIGROUP ORD
)
ORDER BY ComName, StartDate






--PERM CUSIPS
SELECT 'PERM CUSIPS' AS Source, PQR.InstrPermID, PQR.QuotePermID, MS.ID, PQR.ComName AS QuoteName, PQR.Status, PQR.IsPrimary, PQR.ExchCode, PQR.Ticker, S.*
FROM PermQuoteRef PQR
JOIN PermCusipData S ON S.InstrPermID = PQR.InstrPermID
JOIN PermSecMapX MP ON MP.EntPermID = PQR.QuotePermID AND MP.[Rank] = (SELECT MIN([Rank]) FROM PermSecMapX WHERE SecCode = MP.SecCode AND RegCode = MP.RegCode AND EntType = MP.EntType AND EntPermID = mp.EntPermID)
JOIN vw_SecurityMasterX MS ON MS.SecCode = MP.SecCode AND MS.Typ = CASE WHEN MP.RegCode = 0 THEN 6 ELSE MP.RegCode END AND MP.EntType = 55 --QUOTE LEVEL
WHERE PQR.QuotePermID IN 
(
 55838326299	--TIME WARNER ORD
,55838323755	--LEHMAN BROS HLDG ORD
,21475301987	--TIME WARNER STK
,55838320467	--CITIGROUP ORD
)
ORDER BY ComName, StartDate