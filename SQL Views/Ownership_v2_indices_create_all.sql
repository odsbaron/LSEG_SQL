

-- Own2CHoldDet
CREATE NONCLUSTERED INDEX [Own2CHoldDet_idx1]
ON [dbo].[Own2CHoldDet] ([OwnershipId],[EffectFromDate],[FilingTypeCode])
INCLUDE ([EffectToDate],[HoldDate],[RgtdHldrId],[LgcyRgtdHldrId],[DocCtrlNum],[HoldTypeCode],[ShsHld],[PctShoutHld],[ShsHldVal],[ShsHldChg],[ShsHldValChg],[ShdDspHldgs],[SoleDspHldgs],[ShsHldVASole],[ShsHldVAShd],[ShsHldVAOth])


-- Own2AsRepHoldPos
CREATE NONCLUSTERED INDEX [Own2AsRepHoldPos_idx1]
ON [dbo].[Own2AsRepHoldPos] ([OwnershipId],[HoldDate],[FilingTypeCode],[PositionId])
INCLUDE ([FundMgrId],[LgcyFundMgrId],[NomActCode],[SharesHld],[PctShoutHld],[ShsHldVal],[ShsHldChg],[ShsHldValChg],[ShdDspHldgs],[SoleDspHldgs],[ShsHldVAOth],[ShsHldVAShd],[ShsHldVASole])


-- Own2OwnerMap
CREATE NONCLUSTERED INDEX [Own2OwnerMap_idx1]
ON [dbo].[Own2OwnerMap] ([LgcyInvestorId],[OwnershipId])
INCLUDE ([InvestorId],[InstrId],[InActInsiderDate],[AdminStatus],[EffectFromDate],[EffectToDate],[EntModDate],[EntCreateDate])


CREATE NONCLUSTERED INDEX [Own2OwnerMap_idx2]
ON [dbo].[Own2OwnerMap] ([InstrId],[OwnershipId])
INCLUDE ([InvestorId],[LgcyInvestorId],[InActInsiderDate],[AdminStatus],[EffectFromDate],[EffectToDate],[EntModDate],[EntCreateDate])


-- Own2FundMgrRelnChg
CREATE NONCLUSTERED INDEX [Own2FundMgrRelnChg_idx1]
ON [dbo].[Own2FundMgrRelnChg] ([LgcyInvestorId],[EffectFromDate])
INCLUDE ([LgcyFundId],[InvestorID],[FundId],[EffectToDate],[IsPrimaryMgr])


-- Own2InvMap
CREATE NONCLUSTERED INDEX [Own2InvMap_idx1]
ON [dbo].[Own2InvMap] ([LgcyInvestorId])
INCLUDE ([Id],[InvestorId],[InvestorName],[OwnerCode],[CIK])


-- Own2InstrStats
CREATE NONCLUSTERED INDEX [Own2InstrStats_idx1]
ON [dbo].[Own2InstrStats] ([InstrId],[StatTypeCode],[CalcBasisCode],[StatTypeVal])
INCLUDE ([EffectFromDate],[EffectToDate],[InvCount],[OwnPct],[ShsHld],[ShsHldVal])


























