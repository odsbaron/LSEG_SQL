/*
	ESG Scores
		The query returns 16 Item Scores including:
			- ESG Combined Score
			- ESG Score
			- Controversies Score
			- 3 Pillar Scores 
					- Environmental
					- Social
					- Governance
			- 10 Categories Scores 
					- Resource Use
					- Emission
					- Environmental Innovation
					- Workforce
					- Human Rights
					- Community
					- Product Responsibility
					- Management
					- Shareholders
					- Corporate Social Responsibility (CSR) Strategy
	---------------------------------------------------------------------------------
	
	License requirements: 
		"ESG Scores" license for ESG2Scores table
	---------------------------------------------------------------------------------

	Maintenance Log

	Date         Developer        Action		Notes
	-------------------------------------------------
	2021-09-08   Meredith Shen	  Created
	2022-08-12	 J Clifford		  Added Pillar Item Description
	2024-08-05   J Clifford		  Converted to LSEG ESG Data Tables
											
	*/


SELECT
	  O.ORGPERMID
	, O.COMNAME AS ORGANIZATION_NAME
	, S.FY
	, D.PERENDDT
	, S.ITEM
	, I.TITLE AS ITEM_NAME
	, C.DESC_ AS PILLARITEM_DESC  
	, S.SCORECALCDT
	, S.SCORE
	, S.SCOREGRADE

FROM PERMORGREF O
JOIN ESG2SCORES S
	ON O.ORGPERMID = S.ORGPERMID
JOIN ESG2ITEM I
	ON S.ITEM = I.ITEM
JOIN ESG2STMTDET D
	ON S.ORGPERMID = D.ORGPERMID
	AND S.FY = D.FY
LEFT JOIN ESG2CODE C	-- PILLAR
	ON C.TYPE_ = 5
    AND I.PILLARITEM = C.CODE
WHERE S.ORGPERMID = 4295905573 -- APPLE INC
		AND S.FY = 2020
ORDER BY I.ITEM