/*
	Symbology Training Queries
	--------------------------------------------
	The following queries illustrate the hierarchy available with the PermID and mapping to the Security Master universe. 

		* Query Example 1 - North American Quote Level
		* Query Example 2 - PermID to Vendor Mapping
		* Query Example 3 - Identifier data
*/



-- Query Example 1 - North American Quote Level  

SELECT MS.ID as QAID, MS.Name, MP.EntType, I.TypeCode, I.OrgPermID, I.InstrPermID, MP.EntPermID as QuotePermID, Q.Status, Q.IsPrimary, Q.MIC, Q.ExchCode
FROM vw_SecurityMasterX MS
JOIN PermSecMapX MP
	ON MP.SecCode = MS.SecCode
    AND MP.EntType = 55				-- Quote Level Mapping
	AND MP.RegCode = (CASE WHEN MS.typ = 1 THEN 1 WHEN MS.typ = 6 THEN 0 END)
	AND MP.Rank = (SELECT MIN(Rank) FROM PermSecMapX WHERE SecCode = MP.SecCode AND EntType = MP.EntType AND RegCode = MP.RegCode AND EntPermID = MP.EntPermID)
JOIN PermQuoteRef Q
	ON Q.QuotePermID = MP.EntPermID
	--AND Q.IsPrimary = 1			-- Include filter to identify only the primary quote
JOIN PermInstrRef I
	ON I.InstrPermID = Q.InstrPermID
WHERE MS.ID = 'DIS'
ORDER BY Q.IsPrimary DESC



-- Query Example 2 - PermID to Vendor Mapping

Declare @Date as DATETIME
Declare @ID as VARCHAR(10)   

Set @Date = getdate()
Set @ID = 'DIS'

SELECT MS.ID AS QAID, MS.Name, I.OrgPermID, Q.InstrPermID, Q.QuotePermID, MSCI.TsCode as MSCI_TsCode, IBES.IBESTicker
FROM vw_SecurityMasterX MS
JOIN PermSecMapX MP
	ON MP.SecCode = MS.SecCode
    AND MP.EntType = 55				-- Quote Level Mapping
	AND MP.RegCode = (CASE WHEN MS.typ = 1 THEN 1 WHEN MS.typ = 6 THEN 0 END)
	AND MP.Rank = (SELECT MIN(Rank) FROM PermSecMapX WHERE SecCode = MP.SecCode AND EntType = MP.EntType AND RegCode = MP.RegCode AND EntPermID = MP.EntPermID)
JOIN PermQuoteRef Q
	ON Q.QuotePermID = MP.EntPermID
	AND Q.IsPrimary = 1
JOIN PermInstrRef I
	ON I.InstrPermID = Q.InstrPermID
LEFT JOIN vw_SecurityMappingX MP2
	ON MS.SecCode = MP2.SecCode
	AND MP2.VenType = 48				-- MSCI Mapping
	AND @Date between MP2.StartDate and MP2.EndDate
LEFT JOIN MS2SecInfo MSCI
	ON MP2.VenCode = MSCI.SecID
LEFT JOIN TREInfo IBES
	ON Q.QuotePermID = IBES.QuotePermID
WHERE MS.ID = @ID



-- Query Example 3 - Identifier data

Declare @Date as DATETIME
Declare @ID as VARCHAR(10)   

Set @Date = getdate()
Set @ID = 'DIS'

SELECT MS.ID AS QAID, MS.Name, I.OrgPermID, Q.InstrPermID, Q.QuotePermID, Q.ComName, C.Cusip, S.Sedol, I2.ISIN, R.RIC
FROM vw_SecurityMasterX MS
JOIN PermSecMapX MP
	ON MP.SecCode = MS.SecCode
    AND MP.EntType = 55				-- Quote Level Mapping
	AND MP.RegCode = (CASE WHEN MS.typ = 1 THEN 1 WHEN MS.typ = 6 THEN 0 END)
	AND MP.Rank = (SELECT MIN(Rank) FROM PermSecMapX WHERE SecCode = MP.SecCode AND EntType = MP.EntType AND RegCode = MP.RegCode AND EntPermID = MP.EntPermID)
JOIN PermQuoteRef Q
	ON Q.QuotePermID = MP.EntPermID
	AND Q.IsPrimary = 1
JOIN PermInstrRef I
	ON I.InstrPermID = Q.InstrPermID
LEFT JOIN PermCusipData C
	ON I.InstrPermID = C.InstrPermID
	AND C.StartDate <= @Date AND C.EndDate > @Date
LEFT JOIN PermSedolData S
	ON Q.QuotePermID = S.QuotePermID
	AND S.StartDate <= @Date AND S.EndDate > @Date
LEFT JOIN PermISINData I2
	ON I.InstrPermID = I2.InstrPermID
	AND I2.StartDate <= @Date AND I2.EndDate > @Date
LEFT JOIN PermRICData R
	ON Q.QuotePermID = R.QuotePermID
	AND R.StartDate <= @Date AND R.EndDate > @Date
WHERE MS.ID = @ID


