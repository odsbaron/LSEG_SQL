	/*

	ESG Scores

	---------------------------------------------------------------------------------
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

	Maintenance Log

	Date       Developer        Action         Notes
	-------------------------------------------------
	2021-9-8   Meredith Shen    Created

	*/



	SELECT 

	  O.ORGPERMID
	, O.COMNAME AS ORGANIZATION_NAME
	, S.FY
	, D.PERENDDT
	, S.ITEM
	, I.TITLE AS ITEM_NAME
	, S.VALUECALCDT
	, S.VALUE_ AS SCORE
	, S.VALUEGRADE AS GRADE

	FROM PERMORGREF O

	JOIN QAI2..ESGSCORES S
		ON O.ORGPERMID = S.ORGPERMID

	JOIN QAI2.. ESGITEM I
		ON S.ITEM = I.ITEM

	JOIN QAI2.. ESGSTMTDET D
		ON S.ORGPERMID = D.ORGPERMID
		AND S.FY = D.FY

	WHERE O.ORGPERMID = 4295905573 -- APPLE INC
		AND S.FY = 2020

	ORDER BY I.ITEM
