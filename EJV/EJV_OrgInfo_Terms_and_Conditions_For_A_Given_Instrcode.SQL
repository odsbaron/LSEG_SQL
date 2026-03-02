/*
#### EJV FIXED INCOME ###

REQUIRES EJV FIXED INCOME CORPORATES AND GOVERNMENTS LICENSE.  MOODYS RATINGS REQUIRE A MOODY'S LICENSE.

THIS QUERY FETCHES ORGANIZATION AND INSTRUMENT INFORMATION FOR A GIVEN LIST OF INSTRUMENTS.

DATE_             AUTHOR                  COMMENTS                    EDITS
------------------------------------------------------------------------------------
NOV 2011         HIROSHI SHIRATORI		CREATED
JULY 2016		VFUENTES				UPDATED
												- ADDING INDEX AND MARGIN FOR FLOATING OVER INDEX COUPONS
												- ADDING OUTSTANDING AMOUNT AND TRANSLATING AMOUNT TO UNIT I/O "K UNIT"
												- ADDING FIRST CALLABLE DATE
												- ADDING SPREAD AT ISSUANCE AND MAKE WHOLE SPREAD
*/

SELECT GEM.GemOrgID,
       IDEN.Value_ AS CUSIP6,
       N.OrgName,
       GEM.ISOCtryCode,
       ISOCTRY.Desc_ AS ISOCTRYDESC,
       I.InstrCode,
       ISIN.Value_ AS ISIN,
       I.IssName,
       I.IssTypeCode,
       ITYPE.Desc_ AS ISSTYPEDESC,
       ISS.DelyDate AS SETTLEMENTDATE,
       I.MatDate,
       ISS.AmtIssd * 1000 AS AMOUNT_ISSUED_UNIT, --*
       AMT.value_ AS AMOUNT_OUTSTANDING, --*
       I.InitAccDate,
       CAL.StartDate AS FIRSTCALLDATE, --*
       I.DebtISOCurCode,
       ISOCUR.Desc_ AS DEBTISOCURDESC,
       ISS.SnrtyCode,
       SEN.Desc_ AS SNRTYDESC,
       I.SecInfoDFlag,
       SEC.Desc_ AS SECINFODDESC,
       CPN.CpnSubTypeCode,
       SUBTYPE.Desc_ AS CPNSUBTYPEDESC,
       I.OffgMktCode,
       OFMKT.Desc_ AS OFFGMKTCODEDESC,
       ISS.IssPrc,
       MIS.Value_ AS SPREAD_AT_ISSUANCE, --*
       ISS.IssYTM,
       ISS.AvgLifeAtOffr,
       ISS.SeasngDate,
       I.IssStatusCode,
       STAT.Desc_ AS ISSSTATUSDESC,
       I.IssStatusEffDate,
       I.DebtIssTypeCode,
       ISSTYPE.Desc_ AS DEBTISSTYPEDESC,
       I.NtvYldTypeCode,
       NTVYLD.Desc_ AS NTVYLDTYPEDESC,
       I.StdYldTypeCode,
       STDYLD.Desc_ AS STDYLDTYPEDESC,
       ISS.IssDFlag,
       ISSD.Desc_ AS ISSDDESC,
       I.ProsDflag,
       PROS.Desc_ AS PROSDDESC,
       I.MoodysSnrtyCode,
       MOO.Desc_ AS MOODYSSNRTYDESC,
       I.TraceEligCode,
       TRA.Desc_ AS TRACEELIGDESC,
       I.DebtFlngStaCode,
       STADOC.Desc_ AS DEBTFLNGSTADESC,
       I.PhyFormCode,
       DENOM.Desc_ AS PHYFORMDESC,
       I.DebtSrcCode,
       SRC.Desc_ AS DEBTSRCDESC,
       ISS.EuroCenBnkCode,
       ECB.Desc_ AS EUROCENBNKDESC,
       ISS.OverallotDays,
       ISS.PrcQuoteConvtCode,
       CONV.Desc_ AS PRCQUOTECONVTDESC,
       ISS.PrcQuoteRndCode,
       ROU.Desc_ AS PRCQUOTERNDDESC,
       ISS.DebtInsOffrCode,
       CHR.Desc_ AS DEBTINSOFFRDESC,
       ISS.PurAmtToPub, --Price at which the public may purchase the offered security from the underwriters
       ISS.ValuationDateCode,
       VAL.Desc_ AS VALUATIONDATEDESC,
       ISS.IniPhyFormCode, --Represents the form in which the security is originally issued
       DEN.Desc_ AS INIPHYFORMDESC
FROM FIEJVOrgInfo GEM
JOIN FIEJVSecInfo I ON I.IssrGEMOrgId = GEM.GemOrgID
LEFT JOIN FIEJVOrgName N
          ON N.OrgCode = GEM.OrgCode AND GETDATE() BETWEEN N.NameStartDate AND ISNULL(N.NameEndDate, '99991231') AND
             N.OrgNameTypeCode = 5 --LEGAL NAME
LEFT JOIN FIEJVCode ORGTYPE ON ORGTYPE.Code = N.OrgNameTypeCode AND ORGTYPE.Type_ = 13
LEFT JOIN FIEJVOrgIdent IDEN
          ON IDEN.OrgCode = GEM.OrgCode AND GETDATE() BETWEEN IDEN.StartDate AND ISNULL(IDEN.EndDate, '99991231') AND
             IDEN.Item = 2 --CUSIP6
              AND SeqNum = (
                               SELECT MAX(SeqNum) FROM FIEJVOrgIdent WHERE OrgCode = IDEN.OrgCode AND Item = IDEN.Item
                           )
LEFT JOIN FIEJVSecIssInfo ISS ON ISS.InstrCode = I.InstrCode
LEFT JOIN FIEJVSecIdent ISIN ON ISIN.InstrCode = I.InstrCode AND ISIN.Item = 35
LEFT JOIN FIEJVDesc ISOCTRY ON ISOCTRY.Code = GEM.ISOCtryCode AND ISOCTRY.Type_ = 12
LEFT JOIN FIEJVDesc ITYPE ON ITYPE.Code = I.IssTypeCode AND ITYPE.Type_ = 29
LEFT JOIN FIEJVDesc OFMKT ON OFMKT.Code = I.OffgMktCode AND OFMKT.Type_ = 6
LEFT JOIN FIEJVDesc ISOCUR ON ISOCUR.Code = I.DebtISOCurCode AND ISOCUR.Type_ = 23
LEFT JOIN FIEJVDesc MOO ON MOO.Code = I.MoodysSnrtyCode AND MOO.Type_ = 41
LEFT JOIN FIEJVDesc TRA ON TRA.Code = I.TraceEligCode AND TRA.Type_ = 72
LEFT JOIN FIEJVCode STADOC ON STADOC.Code = I.DebtFlngStaCode AND STADOC.Type_ = 11
LEFT JOIN FIEJVDesc ISSTYPE ON ISSTYPE.Code = I.DebtIssTypeCode AND ISSTYPE.Type_ = 39
LEFT JOIN FIEJVDesc PROG ON PROG.Code = I.ProTypeCode AND PROG.Type_ = 51
LEFT JOIN FIEJVDesc DENOM ON DENOM.Code = I.PhyFormCode AND DENOM.Type_ = 27
LEFT JOIN FIEJVDesc SRC ON SRC.Code = I.DebtSrcCode AND SRC.Type_ = 69
LEFT JOIN FIEJVDesc NTVYLD ON NTVYLD.Code = I.NtvYldTypeCode AND NTVYLD.Type_ = 80
LEFT JOIN FIEJVDesc STDYLD ON STDYLD.Code = I.StdYldTypeCode AND STDYLD.Type_ = 80
LEFT JOIN FIEJVDesc STAT ON STAT.Code = I.IssStatusCode AND STAT.Type_ = 5
LEFT JOIN FIEJVCode PROS ON PROS.Code = I.ProsDflag AND PROS.Type_ = 16
LEFT JOIN FIEJVCode SEC ON SEC.Code = I.SecInfoDFlag AND SEC.Type_ = 14
LEFT JOIN FIEJVDesc ECB ON ECB.Code = ISS.EuroCenBnkCode AND ECB.Type_ = 81
LEFT JOIN FIEJVDesc CONV ON CONV.Code = ISS.PrcQuoteConvtCode AND CONV.Type_ = 53
LEFT JOIN FIEJVDesc ROU ON ROU.Code = ISS.PrcQuoteRndCode AND ROU.Type_ = 62
LEFT JOIN FIEJVCode CHR ON CHR.Code = ISS.DebtInsOffrCode AND CHR.Type_ = 9
LEFT JOIN FIEJVDesc SEN ON SEN.Code = ISS.SnrtyCode AND SEN.Type_ = 64
LEFT JOIN FIEJVDesc VAL ON VAL.Code = ISS.ValuationDateCode AND VAL.Type_ = 76
LEFT JOIN FIEJVDesc DEN ON DEN.Code = ISS.IniPhyFormCode AND DEN.Type_ = 27
LEFT JOIN FIEJVCode ISSD ON ISSD.Code = ISS.IssDFlag AND ISSD.Type_ = 15
LEFT JOIN FIEJVCpnHdr CPN ON CPN.InstrCode = I.InstrCode
LEFT JOIN FIEJVDesc SUBTYPE ON SUBTYPE.Code = CPN.CpnSubTypeCode AND SUBTYPE.Type_ = 22
LEFT JOIN FIEJVSecInfo BHK -- Added - bond benchmark general information
          ON BHK.GEMInstrID = ISS.BnhmrkAtIssGemId
LEFT JOIN FIEJVSecIssInfo ISSBHK ON ISSBHK.InstrCode = BHK.InstrCode
LEFT JOIN FIEJVCall CAL ON I.InstrCode = CAL.InstrCode AND CAL.StartDate = (
                                                                               SELECT MIN(StartDate)
                                                                               FROM FIEJVCall
                                                                               WHERE I.InstrCode = InstrCode
                                                                           ) AND CAL.CallSettTypeCode = 1
LEFT JOIN FIEJVCallHdr HDR
          ON HDR.InstrCode = I.InstrCode AND CAL.CallSettTypeCode = HDR.CallSettTypeCode --LEFT JOIN	FIEJVCPNHDR CPNH
--	ON CPNH.INSTRCODE=I.INSTRCODE
--LEFT JOIN FIEJVDESC DSC
--	ON CPNH.CPNSUBTYPECODE=DSC.CODE
--	AND DSC.TYPE_= 22
LEFT JOIN FIEJVMiscFInfo MIS ON MIS.InstrCode = I.InstrCode AND MIS.Item = 218
LEFT JOIN FIEJVCpn CP2 ON CP2.InstrCode = I.InstrCode AND CP2.Item = 142
LEFT JOIN FIEJVFormulaHdr FHDR_I ON FHDR_I.FmlID = CP2.Value_ AND FHDR_I.PayFmlSeqNum = 1
LEFT JOIN FIEJVFormulaHdr FHDR_M ON FHDR_M.FmlID = CP2.Value_ AND FHDR_M.PayFmlSeqNum = 2
LEFT JOIN FIEJVFormulaHdr FHDR_S ON FHDR_S.FmlID = CP2.Value_ AND FHDR_S.PayFmlSeqNum = 3
LEFT JOIN FIEJVSecAmt AMT ON AMT.InstrCode = I.InstrCode AND AMT.Item = 191 AND AMT.AmtDate = (
                                                                                                  SELECT MAX(AmtDate)
                                                                                                  FROM FIEJVSecAmt
                                                                                                  WHERE InstrCode = I.InstrCode AND Item = 191 AND AmtDate <= GETDATE()
                                                                                              )
WHERE I.InstrCode IN
      (75729, 134144, 44409, 87838, 114430, 119384, 614764, 166772, 17297, 136849, 57440)
ORDER BY I.IssTypeCode, MatDate DESC