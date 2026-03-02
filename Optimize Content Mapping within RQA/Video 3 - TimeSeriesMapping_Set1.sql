USE	qai_master
GO

/*
	Time-Series Mapping
	Topics Covered Include:
		- SEDOL changes resulting in new QAIDs in Core Tables
		- SEDOL changes under the same instrument in MSCI Tables
		- Time-Series mapping feature benefits
*/

--	New QAID creation based on new SEDOL availability (RQA Core Tables)

SELECT	MX.ID, MX.SecCode, MX.Name, MX.Sedol, MX.PrevSedol, SDL.StartDate, SDL.EndDate, SDL.Sedol
FROM	GSecMstrX MX
JOIN	GSecSdlChg SDL			ON	SDL.SecCode = MX.SecCode
WHERE	MX.ID IN ('@FIATI3','@CNHIN1')
ORDER BY SDL.StartDate desc


--	SEDOL changes recorded under the same SecID (MSCI Tables)

SELECT	INF.SecID, CHG.Name_, SDL.StartDate, SDL.EndDate, SDL.SEDOL
FROM	MS2SecInfo INF
JOIN	MS2SecInfoChg CHG		ON	CHG.SecID = INF.SecID
JOIN	MS2SecSed SDL			ON	SDL.SecID = INF.SecID and SDL.StartDate = CHG.StartDate
WHERE	INF.SecID = 23400
ORDER BY SDL.EndDate


--	Time-Series mapping

SELECT	MX.SecCode, MX.ID, MX.Name, MP.VenType, VT.VenName, MP.VenCode AS 'SecID', DL.Date_, DL.Value_ AS 'UnadjustedMarketCap', MP.StartDate AS 'MapStartDt', MP.EndDate AS 'MapEndDt'
FROM	GSecMstrX MX
JOIN	GSecMapX MP				ON	MP.SecCode = MX.SecCode AND MP.VenType = 48														--	MSCI
JOIN	SecVenType VT			ON	VT.VenType = MP.VenType
JOIN	MS2SecFDly DL			ON	DL.SecID = MP.VenCode AND DL.Date_ BETWEEN MP.StartDate and MP.EndDate AND DL.Item = 713		--	Daily unadjusted Market Cap
WHERE	MX.ID IN ('@FIATI3','@CNHIN1')
	AND	DL.Date_ BETWEEN '2013-09-01' AND '2013-12-31'
ORDER BY MP.EndDate