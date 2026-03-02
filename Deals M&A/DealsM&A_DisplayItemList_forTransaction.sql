/*
	DEALS M&A - SDC DEALS MERGERS & ACQUISITIONS
	--------------------------------------------
This query displays a list of all items describing a transaction. 
Utilizing the optional WHERE clauses, this query creates a sample of transactions 
involving a US company (NATION CODE) or US listed company (EXCHCODE) given a specific 
Year when the deals were announced. If license is for US data only, deals included
in the license are only those where US is Target Nation.  
		
	MAINTENANCE LOG
	Date			Developer			Action		Notes
	------------------------------------------------------------------------------
	2012-08	MSERRAHN		CREATED
	2012-11	PHOWERTER		EDITED		Converted Value_ for Float and Int data types to VarChar for Union
	2023-03 AJacobs         Edited      Updated SQL Query
*/


DECLARE @transactionid bigint= 2408090020;

SELECT *
FROM (
         SELECT DISTINCT dd.TransactionId,
                         dd.Item,
                         dd.Description,
                         dd.Value_,
                         dd.AnnDate,
                         dti.EffDate,
                         dd.UpdateDate,
                         dd.DataType,
                         d9.Desc_ TransForm,
                         d8.Desc_ DealType,
                         d7.Desc_ MAType,
                         d4.Desc_ Status,
                         d3.Desc_ SubStatus,
                         d.Desc_ Currency,
                         d2.Desc_ DealAtt,
                         d5.Desc_ InitRecept,
                         d6.Desc_ OutCome,
                         dc.Desc_ VCType,
                         dti.NumBid,
                         dti.NumInv,
                         dti.WithdrawDate
         FROM (
                  SELECT dfd.TransactionId,
                         dfd.Item,
                         di.Description,
                         CAST(dfd.Value_ AS varchar) Value_,
                         dfd.AnnDate,
                         dfd.UpdateDate,
                         di.DataType
                  FROM DLFloatData dfd
                  JOIN DLItem di ON di.Item = dfd.Item
                  UNION ALL
                  SELECT did.TransactionId,
                         did.Item,
                         di.Description,
                         CAST(did.Value_ AS varchar) Value_,
                         did.AnnDate,
                         did.UpdateDate,
                         di.DataType
                  FROM DLIntData did
                  JOIN DLItem di ON di.Item = did.Item
                  UNION ALL
                  SELECT dvd.TransactionId,
                         dvd.Item,
                         di.Description,
                         dvd.Value_,
                         dvd.AnnDate,
                         dvd.UpdateDate,
                         di.DataType
                  FROM DLVarcharData dvd
                  JOIN DLItem di ON di.Item = dvd.Item
              ) dd
         JOIN DLTransInfo dti ON dti.TransactionId = dd.TransactionId
         LEFT JOIN DLDesc d ON d.Code = dti.CurrCode AND d.Type_ = 5 --Currency
         LEFT JOIN DLDesc d2 ON d2.Code = dti.DealAttCode AND d2.Type_ = 2
         LEFT JOIN DLDesc d3 ON d3.Code = dti.SubStatusCode AND d3.Type_ = 22
         LEFT JOIN DLDesc d4 ON d4.Code = dti.StatusCode AND d4.Type_ = 23
         LEFT JOIN DLDesc d5 ON d5.Code = dti.InitReceptCode AND d5.Type_ = 10
         LEFT JOIN DLDesc d6 ON d6.Code = dti.OutcomeCode AND d6.Type_ = 16
         LEFT JOIN DLDesc d7 ON d7.Code = dti.MATypeCode AND d7.Type_ = 11
         LEFT JOIN DLCode dc ON dc.Code = dti.VCTypeCode AND dc.Type_ = 7
         LEFT JOIN DLDesc d8 ON d8.Code = dti.DealTypeCode AND d8.Type_ = 26
         LEFT JOIN DLDesc d9 ON d9.Code = dti.TransformCode AND d9.Type_ = 9
     ) deal
WHERE deal.TransactionId = @transactionid
ORDER BY deal.Item