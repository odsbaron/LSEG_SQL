/*
	DEALS M&A - SDC DEALS MERGERS & ACQUISITIONS
	--------------------------------------------
This query displays a the items for a repurchases event.    
		
	MAINTENANCE LOG
	Date			Developer			Action		Notes
	------------------------------------------------------------------------------
	2014-10	        MSERRAHN		CREATED		Version 6.23
	2023-12         AJacobs         Updated     Concatenates data items with multiple SEQNUMs into single row, delimited by either ' ' or ', '
	
*/

DECLARE @transactionid bigint = 1923572020;

WITH DealFloatDataInfo AS (
                              SELECT dfd.TransactionId,
                                     dfd.Item,
--                                      dfd.SEQNUM,
                                     cast(dfd.value_ as varchar) Value_,
                                     dfd.AnnDate,
                                     dfd.UpdateDate
                              FROM DLFloatData dfd
                              WHERE dfd.TransactionId = @transactionid
                          ),
     DealIntDataInfo AS (
                            SELECT dint.TransactionId,
                                   dint.Item,
--                                    dint.SEQNUM,
                                   STRING_AGG(dint.Value_, ', ') WITHIN GROUP ( ORDER BY dint.Item,dint.SeqNum ) VALUE_,
--                                            OVER (PARTITION BY dint.TransactionId,dint.Item ORDER BY dint.SeqNum ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING) VALUE_,
                                   dint.AnnDate,
                                   dint.UpdateDate
                            FROM (
                                     SELECT did.TransactionId,
                                            did.Item,
                                            did.SeqNum,
                                            COALESCE(acqtech.Desc_, consid.Desc_, sfund.Desc_,
                                                     CAST(did.value_ AS varchar)) Value_,
                                            did.AnnDate,
                                            did.UpdateDate
                                     FROM DLIntData did
                                         --acquisition technique
                                     LEFT JOIN DLCode acqtech
                                               ON acqtech.Code = did.Value_ AND acqtech.Type_ = 4 AND did.Item = 220
                                     LEFT JOIN DLCode consid --consideration offered/sought
                                               ON consid.Code = did.Value_ AND consid.Type_ = 5 AND did.Item IN (236, 237)
                                     LEFT JOIN DLCode sfund -- source of funds
                                               ON sfund.Code = did.Value_ AND sfund.Type_ = 6 AND did.Item = 235
                                     WHERE did.TransactionId = @transactionid
                                 ) dint
                            GROUP BY dint.TransactionId, dint.Item,dint.AnnDate,dint.UpdateDate
     ),
     DealStrDataInfo AS (
                            SELECT dv.TransactionId,
                                   dv.Item,
                                   -- Combine multiple SEQUENCE Numbers into single line of text
                                   CASE
                                       WHEN dv.Item IN (330, 331)
                                           THEN STRING_AGG(dv.Value_, ' ') WITHIN GROUP ( ORDER BY dv.Item,dv.SeqNum )
--                                                         OVER (PARTITION BY dv.TransactionId,dv.Item ORDER BY dv.SeqNum ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING)
                                       ELSE STRING_AGG(dv.Value_, ', ') WITHIN GROUP ( ORDER BY dv.Item,dv.SeqNum )
--                                                     OVER (PARTITION BY dv.TransactionId,dv.Item ORDER BY dv.SeqNum ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING)
                                   END VALUE_,
                                   dv.AnnDate,
                                   dv.UpdateDate
                            FROM (
                                     SELECT dvd.TransactionId,
                                            dvd.Item,
                                            dvd.SeqNum,
                                            COALESCE(sic.Desc_, naic.Desc_, midind.Desc_, macind.Desc_, pubstat.Desc_,
                                                     pubmid.Desc_, dltyp.Desc_, src.Desc_, dvd.Value_) Value_,
                                            dvd.AnnDate,
                                            dvd.UpdateDate
                                     FROM DLVarcharData dvd
                                         --SIC Code
                                     LEFT JOIN DLDesc sic
                                               ON sic.Code = dvd.Value_ AND sic.Type_ = 27 AND dvd.Item IN (219, 280, 320)
                                         --NAIC Code
                                     LEFT JOIN DLDesc naic ON naic.Code = dvd.Value_ AND naic.Type_ = 12 AND
                                                              dvd.Item IN (272, 295, 296, 297, 298, 360, 388, 410)
                                         -- Mid Industry
                                     LEFT JOIN DLDesc midind ON midind.Code = dvd.Value_ AND midind.Type_ = 25 AND
                                                                dvd.Item IN (268, 287, 311, 312, 313, 358, 383, 407)
                                         --Macro Industry
                                     LEFT JOIN DLDesc macind ON macind.Code = dvd.Value_ AND macind.Type_ = 24 AND
                                                                dvd.Item IN (267, 286, 314, 315, 316, 357, 382, 406)
                                     LEFT JOIN DLDesc pubstat -- pubstatus
                                               ON pubstat.Code = dvd.Value_ AND pubstat.Type_ = 18 AND
                                                  dvd.Item IN (261, 294, 299, 350, 416, 422, 423)
                                     LEFT JOIN DLDesc pubmid -- pubmid code
                                               ON pubmid.Code = dvd.Value_ AND pubmid.Type_ = 17 AND dvd.Item = 337
                                     LEFT JOIN DLDesc dltyp -- pubmid code
                                               ON dltyp.Code = dvd.Value_ AND dltyp.Type_ = 26 AND dvd.Item = 367
                                     LEFT JOIN DLDesc src ON src.Code = dvd.Value_ AND src.Type_ = 21 AND dvd.Item = 391 -- Source Code
                                     WHERE dvd.TransactionId = @transactionid
                                 ) dv
                            GROUP BY dv.TransactionId, dv.Item, dv.AnnDate, dv.UpdateDate
     ),
     AcqTgt AS (
                   SELECT pvt.TransactionId, pvt."288" ACQUIROR_FULLNAME, pvt."308" TARGET_FULLNAME
                   FROM (
                            SELECT dlstr.TransactionId, dlstr.Item, dlstr.VALUE_
                            FROM DealStrDataInfo dlstr
                            WHERE dlstr.Item IN (288, 308)
                        ) d PIVOT ( MAX(VALUE_) FOR Item IN ([288],[308]) ) pvt
     ),
     DealInfo AS (
                     SELECT DISTINCT dldta.TransactionId,
                                     acqtgt.ACQUIROR_FULLNAME,
                                     acqtgt.TARGET_FULLNAME,
                                     dldta.Item,
                                     itm.Description ITEM_DESC,
                                     TRIM(dldta.Value_) VALUE_,
                                     dldta.AnnDate,
                                     dlinfo.EffDate,
                                     dldta.UpdateDate,
                                     itm.DataType,
                                     trans.Desc_ TransForm,
                                     dltyp.Desc_ DealType,
                                     matyp.Desc_ MAType,
                                     stat.Desc_ Status,
                                     substat.Desc_ SubStatus,
                                     curr.Desc_ Currency,
                                     att.Desc_ DealAtt,
                                     recep.Desc_ InitRecept,
                                     otcm.Desc_ OutCome,
                                     vctyp.Desc_ VCType,
                                     dlinfo.NumBid,
                                     dlinfo.NumInv,
                                     dlinfo.WithdrawDate,
                                     dldescr.DealDesc
                     FROM (
                              SELECT *
                              FROM DealFloatDataInfo dlflt
                              UNION ALL
                              SELECT *
                              FROM DealIntDataInfo dlint
                              UNION ALL
                              SELECT *
                              FROM DealStrDataInfo dlstr
                              WHERE dlstr.Item NOT IN (288, 308)
                          ) dldta
                     JOIN DLTransInfo dlinfo ON dlinfo.TransactionId = dldta.TransactionId
                     JOIN DLItem itm ON itm.Item = dldta.Item
                     JOIN DLDealDesc dldescr ON dldescr.TransactionId = dldta.TransactionId
                     JOIN AcqTgt acqtgt ON acqtgt.TransactionId = dldta.TransactionId
                     LEFT JOIN DLDesc curr ON curr.Code = dlinfo.CurrCode AND curr.Type_ = 5 --Currency
                     LEFT JOIN DLDesc att ON att.Code = dlinfo.DealAttCode AND att.Type_ = 2
                     LEFT JOIN DLDesc substat ON substat.Code = dlinfo.SubStatusCode AND substat.Type_ = 22
                     LEFT JOIN DLDesc stat ON stat.Code = dlinfo.StatusCode AND stat.Type_ = 23
                     LEFT JOIN DLDesc recep ON recep.Code = dlinfo.InitReceptCode AND recep.Type_ = 10
                     LEFT JOIN DLDesc otcm ON otcm.Code = dlinfo.OutcomeCode AND otcm.Type_ = 16
                     LEFT JOIN DLDesc matyp ON matyp.Code = dlinfo.MATypeCode AND matyp.Type_ = 11
                     LEFT JOIN DLCode vctyp ON vctyp.Code = dlinfo.VCTypeCode AND vctyp.Type_ = 7
                     LEFT JOIN DLDesc dltyp ON dltyp.Code = dlinfo.DealTypeCode AND dltyp.Type_ = 26
                     LEFT JOIN DLDesc trans ON trans.Code = dlinfo.TransformCode AND trans.Type_ = 9
     )
SELECT *
FROM DealInfo dlinfo
-- WHERE dlinfo.TRANSACTIONID = 1923572020
ORDER BY Item

GO