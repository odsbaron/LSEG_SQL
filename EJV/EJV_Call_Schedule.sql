/*
 ####  EJV FIXED INCOME ####
 --------------------------------------------------------------------
 THIS QUERY DISPLAYS THE CALL SCHEDULE FOR A BOND. 
 
 THE STARTDATE IN TABLE FIEJVCALL CONTAINS THE EFFECTIVE CALL SCHEDULE DATES.  OPTCODE IN FIEJVCALLHDR 
 HELPS IN INTERPRETING THE STARTDATE VALUES.  AMERICAN (AMR) STYLE CALL OPTIONS ARE 
 CONTINUOUS AND THEREFORE CALLABLE ANYTIME AFTER THE FIRST CALL SCHEDULE DATE.  
 ENDDATE CAN BE NULL OR POPULATED, BUT THE FOCUS SHOULD BE ON STARTDATE AND 
 NOT WHETHER ENDDATE IS POPULATED OR NOT.  
 
 	MAINTENANCE LOG
	DATE			DEVELOPER			ACTION		NOTES
	------------------------------------------------------------------------------
	SEPT 2013		H_SHIRATORI			CREATED
	OCT 2013		M_SERRAHN			ADDED CUSIP AS INPUT VARIABLE ALONG WITH SOME T&C'S
*/
DECLARE @CUSIP varchar(9) = '00508XAD';


SELECT N.OrgName,
       O.OrgCode,
       I.InstrCode,
       I.IssName,
       S.Value_ AS ISIN,
       S2.Value_ AS CUSIP6,
       I.CurrCpnRate,
       H.FrstCpnDate,
       H.LastCpnDate,
       ISS.DelyDate AS SETTLEMENT_DATE,
       ISS.AmtIssd,
       I.MatDate,
       C.StartDate,
       C.EndDate,
       C.CallPrc,
       C.CallSettTypeCode,
       R.OptCode,
       OPT.Desc_ AS OPTDESC
FROM FIEJVSecInfo I
JOIN FIEJVOrgInfo O ON I.IssrGEMOrgId = O.GemOrgID
LEFT JOIN FIEJVOrgName N
          ON N.OrgCode = O.OrgCode AND GETDATE() BETWEEN N.NameStartDate AND ISNULL(N.NameEndDate, '99991231') AND
             N.OrgNameTypeCode = 5 --LEGAL NAME
LEFT JOIN FIEJVSecIssInfo ISS ON ISS.InstrCode = I.InstrCode
LEFT JOIN FIEJVSecIdent S ON S.InstrCode = I.InstrCode AND S.Item = 35 -- ISIN
    AND S.SeqNum = (
                       SELECT MAX(SeqNum) FROM FIEJVSecIdent WHERE InstrCode = I.InstrCode AND Item = 35
                   ) -- ADDED SEQNUM RESTRICTION TO FETCH LAST ISIN IF A HISTORICAL CHAIN EXISTS
LEFT JOIN FIEJVSecIdent S2 -- CUSIP
          ON S2.InstrCode = I.InstrCode AND S2.Item = 21 AND LEFT(S2.Value_, 8) = @CUSIP
LEFT JOIN FIEJVCall C ON C.InstrCode = I.InstrCode
LEFT JOIN FIEJVCallHdr R ON R.InstrCode = C.InstrCode AND R.CallSettTypeCode = C.CallSettTypeCode
LEFT JOIN FIEJVCpnHdr H ON H.InstrCode = C.InstrCode
LEFT JOIN FIEJVDesc OPT ON OPT.Code = R.OptCode AND OPT.Type_ = 9
--WHERE       STARTDATE > GETDATE()
--WHERE		S.VALUE_ LIKE '%US00508XAD66%' -- ISIN
WHERE LEFT(S2.Value_, 8) = @CUSIP -- CUSIP6
ORDER BY EndDate DESC;