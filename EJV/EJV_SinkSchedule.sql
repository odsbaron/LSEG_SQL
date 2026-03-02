/*
 ####  EJV FIXED INCOME ####
 --------------------------------------------------------------------
 THIS QUERY DISPLAYS THE SINK SCHEDULE FOR A BOND. 
 

 	MAINTENANCE LOG
	DATE			DEVELOPER			ACTION		NOTES
	------------------------------------------------------------------------------
	OCT 2013		M_SERRAHN			CREATED
*/


DECLARE @ISIN varchar(13) = 'US00104BAC46';

SELECT N.OrgName,
       O.OrgCode,
       I.InstrCode,
       I.IssName,
       S.Value_ AS ISIN,
       S2.Value_ AS CUSIP,
       I.CurrCpnRate,
       ISS.DelyDate AS SETTLEMENT_DATE,
       ISS.AmtIssd,
       I.MatDate,
       C.SinkTypeCode,
       D2.Desc_ AS SINKTYPEDESC,
       C.EffDate,
       C.SinkAmt,
       C.SinkPrc
       --     ,		    R.ITEM
       --     ,			R.VALUE_
       --     ,           D3.DESC_ AS ITEMDESC
        ,
       D4.Desc_ AS PYMTFREQDESC
FROM FIEJVSecInfo I
JOIN FIEJVOrgInfo O ON I.IssrGEMOrgId = O.GemOrgID
LEFT JOIN FIEJVOrgName N
          ON N.OrgCode = O.OrgCode AND GETDATE() BETWEEN N.NameStartDate AND ISNULL(N.NameEndDate, '99991231') AND
             N.OrgNameTypeCode = 5 --LEGAL NAME
LEFT JOIN FIEJVSecIssInfo ISS ON ISS.InstrCode = I.InstrCode
LEFT JOIN FIEJVSecIdent S ON S.InstrCode = I.InstrCode AND S.Item = 35 -- ISIN
    AND S.Value_ = @ISIN -- ADD SEQNUM RESTRICTION TO FETCH LAST ISIN IF A HISTORICAL CHAIN EXISTS
LEFT JOIN FIEJVSecIdent S2 ON S2.InstrCode = I.InstrCode AND S2.Item = 21 AND S2.SeqNum = (
                                                                                              SELECT MAX(F.SeqNum)
                                                                                              FROM FIEJVSecIdent F
                                                                                              WHERE F.InstrCode = I.InstrCode AND F.Item = 21
                                                                                          ) -- CUSIP  -- ADDED SEQNUM RESTRICTION TO FETCH LAST CUSIP IF A HISTORICAL CHAIN EXISTS
LEFT JOIN FIEJVSink C ON C.InstrCode = I.InstrCode
LEFT JOIN FIEJVCode D -- SINK TYPE CODE
          ON D.Code = C.SinkTypeCode AND D.Type_ = 24
LEFT JOIN FIEJVDesc D2 -- SINK TYPE CODE DESC
          ON D2.Code = D.Desc_ AND D2.Type_ = 33
LEFT JOIN FIEJVSinkHdr R
          ON R.InstrCode = C.InstrCode AND R.SinkTypeCode = C.SinkTypeCode AND R.Item = 161 -- FREQUENCY CODE
LEFT JOIN FIEJVItem D3
          ON D3.Item = 161 -- FREQUENCY DESCRIPTION OF SINK FUND PAYMENTS. OBLIGATION AND PAYMENT FREQUENCY ARE USUALLY, BUT NOT ALWAYS, THE SAME. SEE THE FIEJVCODE TABLE (FREQUENCY CODE) FOR COMPLETE LIST OF CODES.
LEFT JOIN FIEJVCode D4 -- SINK TYPE CODE
          ON D4.Code = R.Value_ AND D4.Type_ = 4 AND R.Item = 161
--WHERE       STARTDATE > GETDATE()
WHERE S.Value_ = @ISIN -- ISIN
--WHERE		S2.VALUE_ = @CUSIP6 -- CUSIP6
--AND			I.CURRCPNRATE = @COUPON
ORDER BY C.EffDate