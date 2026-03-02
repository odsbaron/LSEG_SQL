/*	
	ESG2Item Table
		Query returns all items available.
	---------------------------------------------------------------------------------
	
	ESG2Item and ESG2Code tables are common reference tables that are availabile with any LSEG ESG v2 license (listed below)

	ESG Standardized Data
	ESG Scores
	ESG As Reported
	ESG Source Data
	ESG Source Controversy Data

	---------------------------------------------------------------------------------
	
	Maintenance Log

	Date         Developer        Action		
	-------------------------------------------------
   	2021-09-14   Meredith Shen    Created
	2022-08-10	 J Clifford		  Added additional descriptions
	2024-08-02	 J Clifford		  Converted to LSEG ESG Data Tables                                              
                                                                                
    */


SELECT 
  I.ITEM
, I.FEEDFIELDNAME
, I.TITLE
, I.DESCRIPTION
, C.DESC_ AS DATATYPE
, C2.DESC_ AS TABLE_LOC
, C3.DESC_ AS HIERARCHY
, C4.DESC_ AS PILLARITEM_DESC 
, C5.DESC_ AS CATITEM_DESC 
, I.UNITS
, I.POLARITY			-- INDICATES WHETHER HIGHER DATA MEASURE VALUE IS POSITIVE OR NEGATIVE
, I.INCLUDEDINSCORES 
, I.VALUESCOREEXISTS
, I.ASREPEXISTS
, I.SOURCEEXISTS

FROM ESG2ITEM I
LEFT JOIN ESG2CODE C
	ON C.TYPE_ = 2			-- DATATYPECODE (I.E. IF DATA IS BOOLEAN, DATE, FLOAT ETC.)
	AND I.DATATYPECODE = C.CODE
LEFT JOIN ESG2CODE C2
	ON C2.TYPE_ = 3			-- TABLECODE (I.E. IN WHICH TABLE)
	AND I.TABLECODE = C2.CODE
LEFT JOIN ESG2CODE C3 -- HIERARCHYCODE (I.E. DATA POINT, INDICATOR, CATEGORY SCORE, OR SCORE)
	ON C3.TYPE_ = 4
	AND I.HIERARCHYCODE = C3.CODE
LEFT JOIN ESG2CODE C4  -- PILLAR
	ON C4.TYPE_ = 5
	AND I.PILLARITEM = C4.CODE
LEFT JOIN ESG2CODE C5  -- CATEGORY DESCRIPTION 7 TO 16
	ON C5.TYPE_ = 6
	AND I.CATITEM = C5.CODE    
ORDER BY I.ITEM