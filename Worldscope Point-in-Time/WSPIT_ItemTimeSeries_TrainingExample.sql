/*
#### WORLDSCOPE POINT-IN-TIME###

Worldscope Point-in-Time stores item values when they were first initiated.  They get updated in the form of new
records which may also reflect a via new frequency types.  When a value does not change ever, then you may just see
a single record from the original Quarterly frequency type.  However, if a value gets restated, corrected or updated
for other reasons, you may see multiple records per item per fiscal period.  This value history is stored
in the WSPitFinVal table.

Licenses Required:  Worldscope Point-in-Time

Date_             Author                  Comments                    Edits
------------------------------------------------------------------------------------
2012 AUG			MARY ANN SERRAHN
*/


SELECT I.CODE, I.WSID, I.NAMESHORT, V.POINTDATE, --V.FISCALPRD,
		CASE
		WHEN FREQCODE IN (3, 4, 8, 9)
			THEN 'Q' + CONVERT(CHAR(1), (FISCALPRD%4) + 1) + 'Y' + SUBSTRING(CONVERT(CHAR(4), (FISCALPRD / 4)), 3, 2)
		WHEN FREQCODE IN (1, 2)
			THEN 'Y' + SUBSTRING(CONVERT(CHAR(4), FISCALPRD), 3, 2)
		WHEN FREQCODE IN (5, 10)
			THEN 'S' + CONVERT(CHAR(1), (FISCALPRD%2) + 1) + 'Y' + SUBSTRING(CONVERT(CHAR(4), (FISCALPRD / 2)), 3, 2)
		WHEN FREQCODE IN (6, 7, 11, 12)
			THEN 'T' + CONVERT(CHAR(1), (FISCALPRD%3) + 1) + 'Y' + SUBSTRING(CONVERT(CHAR(4), (FISCALPRD / 3)), 3, 2)
		ELSE NULL
		END AS FISCALPRD_DESC
 , V.CALPRDENDDATE
 --, V. FREQCODE
 , DES.CODE AS FREQCODESHORT
 , DES.DESC_ AS FREQCODEDESC
 , V.ITEM
 , T.NAME_
 , V.VALUE_
FROM WSPITINFO I
JOIN WSPITFINVAL V -- ITEM LEVEL DATA
ON I.CODE = V.CODE
JOIN WSPITCODE CD -- DESCRIBE THE FREQUENCY CODE AS A LETTER CODE
ON	V.FREQCODE = CD.CODE
	AND CD.TYPE_ = 11
	JOIN WSPITDESC DES
ON	CD.DESC_ = DES.CODE -- DESCRIBE THE FREQUENCY BY FULL TEXT (RESTATED - QUARTERLY, ETC)
	AND DES.TYPE_ = 5
JOIN WSPITITEM T -- DESCRIBE THE ITEM MNEMONIC WITH ITEM NAME
ON V.ITEM = T.ITEM
WHERE I.CODE = 6751 --APPLE INC
AND V.ITEM = 1001 --NET SALES or REVENUES
ORDER BY CALPRDENDDATE, FISCALPRD_DESC, POINTDATE 