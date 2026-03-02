/*----------------------------------------------------------------------------------------------------------------------
	@Author:	Alessio Fiuman
	@Desc:		This query links Onwership V2 with Ownership V1 and shows information about the investor and its funds.
	
	@IdxCols:	LgcyInvestorId, Id, EffectFromDate, LgcyFundId 
				
	@History:
	Date		Modifier			Reason
	------		----------			---------
	2018-01-18	Alessio Fiuman		Initial creation of the query
*/----------------------------------------------------------------------------------------------------------------------


select	
		aa.LgcyInvestorId
		,aa.InvestorId
		,aa.FullName
		,aa.InvTypeCode
		,gg.Desc_ as InvTypeDesc
		,aa.AddrLine1
		,aa.AddrLine2
		,aa.AddrLine3
		,aa.City
		,aa.StateProvId
		,aa.PostalCode
		,aa.CntryId
		,aa.Phone
		,aa.Fax
		,aa.MetroAreaId
		,aa.USRegionId
		,aa.InvStyleCode
		,hh.Desc_ as InvStyleDesc
		,aa.InvOrientation
		,aa.Website
		,aa.LtstRepDate
		,aa.PriorRepDate
		,aa.IsActiveInv
		,aa.IsNLE
		,aa.IsNLEDate
		,bb.Id
		,bb.InvestorName
		,bb.CIK
		,cc.OwnerName
		,cc.BuySellSide
		,cc.OwnerPermid
		,cc.P_OwnerCode
		,dd.RelnRepDate
		,ee.LgcyFundId
		,ee.EffectFromDate
		,ee.FundId
		,ee.EffectToDate
		,ee.IsPrimaryMgr
		,ff.AstAllocReg
		,ff.EqAstAlloc
		,ff.FIAstAlloc
		,ff.CashAstAlloc
		,ff.TotAstAlloc
from Own2InvResume aa
join Own2InvMap bb
	on bb.LgcyInvestorId = aa.LgcyInvestorId
left join OwnInfo cc
	on cc.OwnerCode = bb.OwnerCode
left join Own2CikInvReln dd
	on dd.LgcyInvestorId = bb.LgcyInvestorId
	and dd.CIK = bb.CIK
left join Own2FundMgrRelnChg ee
	on ee.LgcyInvestorId = bb.LgcyInvestorId
left join Own2InvAstAlloc ff
	on ff.LgcyInvestorId = bb.LgcyInvestorId
left join Own2Code gg
	on gg.Code = aa.InvTypeCode
	and gg.Type_ = 1
left join Own2Code hh
	on hh.Code = aa.InvStyleCode
	and hh.Type_ = 2


