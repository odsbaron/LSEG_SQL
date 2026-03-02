

	/*
	
	ESGItem Table

	---------------------------------------------------------------------------------
	The query returns all items available.

	---------------------------------------------------------------------------------

	Maintenance Log

	Date       Developer        Action         Notes
	-------------------------------------------------
	2021-9-14   Meredith Shen    Created

	*/

	SELECT 
	  I.ITEM
	, I.FEEDFIELDNAME
	, I.TITLE
	, C2.DESC_ AS IN_TABLE
	, C3.DESC_ AS HIERARCHY
	, C.DESC_ AS DATATYPE
	, I.UNITS
	, I.POLARITY -- A HIGHER VALUE IS POSITIVE OR NEGATIVE
	, I.VALUESCOREEXISTS
	, I.ASREPEXISTS
	, I.SOURCEEXISTS

	FROM QAI2..ESGITEM I

	JOIN QAI2..ESGCODE C 
	ON C.TYPE_ = 2 -- DATATYPECODE (I.E. IF DATA IS BOOLEAN, DATE, FLOAT ETC.)
	AND I.DATATYPECODE = C.CODE

	JOIN QAI2..ESGCODE C2
	ON C2.TYPE_ = 3-- TABLECODE (I.E. IN WHICH TABLE)
	AND I.TABLECODE = C2.CODE

	JOIN QAI2..ESGCODE C3 -- HEIRARCHYCODE (I.E. DATA POINT, INDICATOR, CATEGORY SCORE, OR SCORE)
	ON C3.TYPE_ = 4
	AND I.HEIRARCHYCODE = C3.CODE
