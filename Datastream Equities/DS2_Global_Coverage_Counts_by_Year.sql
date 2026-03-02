/*
#### Datastream Equity Pricing ### 

Requires Datastream Global Equity pricing to feature counts for all countries.

This query fetches the counts per country per year for which Datastream has prices.  
Is used to highlight how much coverage exists for a given country and also for a given year.

This query typically runs in 1 min 30 sec.

Date_             Author                  Comments                    Edits
------------------------------------------------------------------------------------
Sept 2013         Mary Ann Serrahn		Created

*/

SELECT	B.YEAR_
	,	B.COUNTRY_CODE
	,	A.NAME_ AS [COUNTRY]
	,	B.COUNT_

FROM	DS2REGION A

JOIN	(	SELECT	YEAR(D.MARKETDATE) AS [YEAR_]
				,	I.REGION AS [COUNTRY_CODE]
				,	COUNT(DISTINCT I.INFOCODE) AS COUNT_
			FROM DS2CTRYQTINFO I
			JOIN	DS2PRIMQTPRC D
					ON	D.INFOCODE = I.INFOCODE
			GROUP BY	YEAR(D.MARKETDATE), I.REGION	
		) B
		ON	B.COUNTRY_CODE = A.REGION
		AND B.COUNTRY_CODE <> 'EUROPE'

ORDER BY	B.YEAR_ DESC, A.NAME_



/*
-- Query 2:  What are all the Regions Datastream covers in some manner?
select * from Ds2Region order by name_
*/

/*
-- Query 3:  Verify counts by seeing distinct list of companies covered.
select distinct D.MARKETDATE from ds2primqtprc d
	join ds2ctryqtinfo i
	on d.infocode = i.infocode
where i.region = 'CZ'
*/