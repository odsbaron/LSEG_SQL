
	/*
	ESG Diversity Ratings
	---------------------------------------------------------------------------------
		New Diversity data items in v2 provided in separate table - ESGDnIRatings

		Item	FeedFieldName			Title
		17		Score					TRDIR Score
		18		DiversityScore			TRDIR Diversity Score
		19		PeopleDevelopmentScore	TRDIR People Development Score
		20		InclusionScore			TRDIR Inclusion Score
		21		ControversiesScore		TRDIR Controversies Score
	---------------------------------------------------------------------------------
	Maintenance Log
	Date            Developer	Action         Notes
	-------------------------------------------------
	2022-08-18      J Clifford  Created
	*/

	SELECT 
	  O.ORGPERMID
	, O.COMNAME AS ORGANIZATION_NAME
	, R.FY
	, D.PERENDDT
	, D.PERISINCOMPLETE
	, R.ITEM  
	, I.TITLE AS ITEM_NAME
	, R.VALUECALCDT
	, R.VALUE_	

	FROM PERMORGREF O

	JOIN ESGDNIRATINGS R
		ON O.ORGPERMID = R.ORGPERMID
	JOIN ESGITEM I
		ON R.ITEM = I.ITEM
	JOIN ESGSTMTDET D
		ON R.ORGPERMID = D.ORGPERMID
		AND R.FY = D.FY
	LEFT JOIN ESGCODE C	-- PILLAR
		ON C.TYPE_ = 5
		AND I.PILLARITEM = C.CODE
	WHERE O.ORGPERMID = 4295905573 -- APPLE INC	
	ORDER BY R.FY, R.ITEM
