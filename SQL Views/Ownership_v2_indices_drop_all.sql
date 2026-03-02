-- Own2CHoldDet
IF EXISTS (SELECT * FROM sys.indexes WHERE object_id=OBJECT_ID('[dbo].[Own2CHoldDet]') AND name='Own2CHoldDet_idx1')
	DROP INDEX [Own2CHoldDet_idx1] ON [dbo].[Own2CHoldDet] 


-- Own2AsRepHoldPos
IF EXISTS (SELECT * FROM sys.indexes WHERE object_id=OBJECT_ID('[dbo].[Own2AsRepHoldPos]') AND name='Own2AsRepHoldPos_idx1')
	DROP INDEX [Own2AsRepHoldPos_idx1] ON [dbo].[Own2AsRepHoldPos] 


-- Own2OwnerMap
IF EXISTS (SELECT * FROM sys.indexes WHERE object_id=OBJECT_ID('[dbo].[Own2OwnerMap]') AND name='Own2OwnerMap_idx1')
	DROP INDEX [Own2OwnerMap_idx1] ON [dbo].[Own2OwnerMap] 

IF EXISTS (SELECT * FROM sys.indexes WHERE object_id=OBJECT_ID('[dbo].[Own2OwnerMap]') AND name='Own2OwnerMap_idx2')
	DROP INDEX [Own2OwnerMap_idx2] ON [dbo].[Own2OwnerMap] 


-- Own2FundMgrRelnChg
IF EXISTS (SELECT * FROM sys.indexes WHERE object_id=OBJECT_ID('[dbo].[Own2FundMgrRelnChg]') AND name='Own2FundMgrRelnChg_idx1')
	DROP INDEX [Own2FundMgrRelnChg_idx1] ON [dbo].[Own2FundMgrRelnChg] 


-- Own2InvMap
IF EXISTS (SELECT * FROM sys.indexes WHERE object_id=OBJECT_ID('[dbo].[Own2InvMap]') AND name='Own2InvMap_idx1')
	DROP INDEX [Own2InvMap_idx1] ON [dbo].[Own2InvMap] 


-- Own2InstrStats
IF EXISTS (SELECT * FROM sys.indexes WHERE object_id=OBJECT_ID('[dbo].[Own2InstrStats]') AND name='Own2InstrStats_idx1')
	DROP INDEX [Own2InstrStats_idx1] ON [dbo].[Own2InstrStats] 