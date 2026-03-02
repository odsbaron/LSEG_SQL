/*
#### THOMSON REUTERS BUSINESS CLASSIFICATIONS (TRBC) ###

This query returns the full hierarchy of TRBC 2012.  QA Direct 6.19 and higher provides 
the 10- digit TRBC (Thomson Reuters Business Classification) 2012 codes in the RKDFndCmpInd table.  
The TRBC 2012 classification includes 3 new business sectors, 8 new industry groups, 
20 new industries and 837 activities.
    
Date_             Author                  Comments                    Edits
------------------------------------------------------------------------------------
APRIL 2013         MA_SERRAHN			CREATED						Posted Nov 25, 2013		
MAY 2013		   S_KULKARNI			Added IS NOT NULL restriction
*/


SELECT DISTINCT(Z.TRBCID), Z.TRBCGRPID, Z.STARTDATE, Z.ENDDATE, Z.ECOSECTCODE, Z.ECOSECTOR
                        , Z.BUSSECTCODE, Z.BUSSECTOR, Z.INDGRPCODE, Z.INDGROUP 
                        , Z.INDCODE, Z.INDUSTRY, Z.ACTIVITYCODE, Z.ACTIVITY
                        FROM
      (
      SELECT 

      C.TRBCID, C.STARTDATE, C.ENDDATE, C.TRBCGRPID, 
      C5.HIERARCHICALID AS ECOSECTCODE, C5.SHORTTITLE AS ECOSECTOR,
      C4.HIERARCHICALID AS BUSSECTCODE, C4.SHORTTITLE AS BUSSECTOR,
      C3.HIERARCHICALID AS INDGRPCODE, C3.SHORTTITLE AS INDGROUP,
      C2.HIERARCHICALID AS INDCODE, C2.SHORTTITLE AS INDUSTRY,
      CASE WHEN LEN(C.HIERARCHICALID) = 10 THEN C.HIERARCHICALID ELSE 0 END AS ACTIVITYCODE, 
      CASE WHEN LEN(C.HIERARCHICALID) = 10 THEN C.TITLE ELSE '0' END AS ACTIVITY
                        

      FROM 
                  RDCTRBCINFOCHG C
            JOIN RDCTRBCINFOCHG C2
                  ON LEFT(C.HIERARCHICALID, 8) = C2.HIERARCHICALID
                  AND C2.MNEMONIC IS NOT NULL
            JOIN RDCTRBCINFOCHG C3
                  ON LEFT(C.HIERARCHICALID, 6) = C3.HIERARCHICALID
                  AND C3.MNEMONIC IS NOT NULL
            JOIN RDCTRBCINFOCHG C4
                  ON LEFT(C.HIERARCHICALID, 4) = C4.HIERARCHICALID
                  AND C4.MNEMONIC IS NOT NULL                  
            JOIN RDCTRBCINFOCHG C5
                  ON LEFT(C.HIERARCHICALID, 2) = C5.HIERARCHICALID
                  AND C5.MNEMONIC IS NOT NULL
WHERE C.TRBCGRPID = 5

) Z
