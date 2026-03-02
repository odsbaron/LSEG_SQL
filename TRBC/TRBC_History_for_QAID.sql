/*
############# TRBC History ##################

This query pulls out the ICB change history based on a QAID via DS2ICBCHG table.

Date			Author				comments                edits
----------------------------------------------------------------------
2014-12-27		Alfred Lam			There is an issue with the TRBCMAP table partly
									due to updates and reclassification in 2012.
									The current methodology bypass the RDCTRBCMAP
									and uses the Hierachy ID as defined by TRBC.
2014-01-23		Alfred Lam			New logic is used to create the reference table
									RDCTRBCINFOCHG is used instead of RDCTRBCINFO as
									it includes old definition for some items before 2008.

Notes
------------------------------------------------------------------------------													
*1	The hierachy id reference table is generated using digit extraction/comparison based on the Hierachy ID.
*2	The RDCTRBCINFOCHG tables contains all the TRBCId and Hierachy ID but it is not a one-to-one mapping.
	When there are multiple entries for the same HierachyId, the one with a higher TRBCId (more up to date
	description and potentially inclusion of mnemonic) is selected. Nonetheless, this will not have any effect
	on the HierachyID reference table.
*/

DECLARE @ID VARCHAR(10) = 'gle';
--UNIVERSE CREATION
WITH UNIVERSE AS
(SELECT * FROM (
SELECT X.*, M.VenCode, M.VenType, M.Exchange
FROM SecMstrX X join RDCSecMapX M
ON X.SecCode = M.SecCode
AND X.Type_ = 1
AND M.Rank = 1
UNION
SELECT GX.*, GM.VenCode, GM.VenType, GM.Exchange
FROM GSecMstrX GX join RDCGSecMapX  GM
ON GX.SecCode = GM.SecCode
AND GX.Type_ = 10
AND GM.Rank = 1
) U), 
--TRBC REFERENCE TABLE CREATION
TRBC AS (
SELECT * FROM RDCTRBCInfoChg I
WHERE TRBCId = (SELECT TRBCId FROM RDCTRBCInfoChg I1 
WHERE I.HierarchicalId = I1.HierarchicalId
AND I1.StartDate = (SELECT MAX(StartDate) FROM RDCTRBCInfoChg I2 WHERE I1.HierarchicalId = I2.HierarchicalId)))
--MAIN QUERY
SELECT U.Id, U.SecCode, U.NAME, D.OrgId,D.TRBCId, act.StartDate,
CASE WHEN LEN(ECON.HIERARCHICALID) = 2 THEN ECON.HIERARCHICALID ELSE NULL END AS EconID,
CASE WHEN LEN(ECON.HIERARCHICALID) = 2 THEN ECON.Title ELSE NULL END AS EconDesc,
CASE WHEN LEN(BUS.HIERARCHICALID) = 4 THEN BUS.HIERARCHICALID ELSE NULL END AS BusID,
CASE WHEN LEN(BUS.HIERARCHICALID) = 4 THEN BUS.Title ELSE NULL END AS BusDesc,
CASE WHEN LEN(GRP.HIERARCHICALID) = 6 THEN GRP.HIERARCHICALID ELSE NULL END AS GrpID,
CASE WHEN LEN(GRP.HIERARCHICALID) = 6 THEN GRP.Title ELSE NULL END AS GrpDesc,
CASE WHEN LEN(IND.HIERARCHICALID) = 8 THEN IND.HIERARCHICALID ELSE NULL END AS IndID,
CASE WHEN LEN(IND.HIERARCHICALID) = 8 THEN IND.Title ELSE NULL END AS IndDesc,
CASE WHEN LEN(ACT.HIERARCHICALID) = 10 THEN ACT.HIERARCHICALID ELSE NULL END AS ActID,
CASE WHEN LEN(ACT.HIERARCHICALID) = 10 THEN ACT.Title ELSE NULL END AS ActDesc
FROM UNIVERSE U
JOIN RDCInstrInfo I ON U.VenCode = I.InstrID AND U.VenType = 49
JOIN RDCTRBCData D ON I.OrgID = D.OrgId
JOIN RDCTRBCInfoChg ACT ON D.TRBCId = ACT.TRBCId
AND (D.StartDate BETWEEN ACT.StartDate AND ISNULL(ACT.EndDate,'2050-01-01')
OR ACT.StartDate BETWEEN D.StartDate AND ISNULL(D.EndDate,'2050-01-01'))
JOIN TRBC ECON ON LEFT(ACT.HierarchicalId,2) = ECON.HierarchicalId
JOIN TRBC BUS ON LEFT(ACT.HierarchicalId,4) = BUS.HierarchicalId
JOIN TRBC GRP ON LEFT(ACT.HierarchicalId,6) = GRP.HierarchicalId
JOIN TRBC IND ON LEFT(ACT.HierarchicalId,8) = IND.HierarchicalId
WHERE  U.Id = @ID
ORDER BY StartDate