

	/*

	Mapping between ESG V2 and other content sets
	--------------------------------------------------
	Starting from
	-- 1. IBES V2 (EstPermID)
	-- 2. WorldScope (Code)

	Mapping to ESG V2
	--------------------------------------------------

	Maintenance Log

	Date       Developer        Action         Notes
	--------------------------------------------------
	2021-9-7   Meredith Shen    Created

	*/



	-- QUERY 1.
	-- STARTING FROM IBES V2 (ESTPERMID)

		SELECT 
		  I.ESTPERMID
		, I.IBESTICKER
		, C.ORGPERMID

		FROM TREINFO I

		JOIN QAI2..ESGORGINDCLS C
			ON I.ORGPERMID = C.ORGPERMID

		WHERE I.ESTPERMID = 30064826814



	-- QUERY 2.
	-- STARTING FROM WORLDSCOPE (CODE)

		SELECT 
		  I.CODE AS CODE_IN_WORLDSCOPE
		, I.[NAME]
		, R.WORLDSCOPECMPID
		, C.ORGPERMID

		FROM WSINFO I

		JOIN PERMORGREF R
			ON I.WSID = R.WORLDSCOPECMPID

		JOIN QAI2..ESGORGINDCLS C
			ON R.ORGPERMID = C.ORGPERMID

		WHERE I.CODE = 29833




