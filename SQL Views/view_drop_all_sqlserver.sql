/*----------------------------------------------------------------------------------------------------------------------
	@Author:	Jason Sluciak
	@Desc:		This script will drop all core mapping views
*/----------------------------------------------------------------------------------------------------------------------
if exists (select * from sys.views where object_id = object_id(N'vw_SecurityMasterX'))
drop view vw_SecurityMasterX
go 

if exists (select * from sys.views where object_id = object_id(N'vw_SecurityMappingX'))
drop view vw_SecurityMappingX
go 

/*----------------------------------------------------------------------------------------------------------------------
	@Author:	Jason Sluciak
	@Desc:		This script will drop all S&P GICS views
*/----------------------------------------------------------------------------------------------------------------------
if exists (select * from sys.views where object_id = object_id(N'vw_SPGICSCompanyMapping'))
drop view vw_SPGICSCompanyMapping
go 

if exists (select * from sys.views where object_id = object_id(N'vw_SPGICSD'))
drop view vw_SPGICSD
go

if exists (select * from sys.views where object_id = object_id(N'vw_SPGICSH'))
drop view vw_SPGICSH
go

if exists (select * from sys.views where object_id = object_id(N'vw_SPGICSList'))
drop view vw_SPGICSList
go

if exists (select * from sys.views where object_id = object_id(N'vw_SPGICSTree'))
drop view vw_SPGICSTree
go

if exists (select * from sys.views where object_id = object_id(N'vw_SPCIGSSecInfo'))
drop view vw_SPCIGSSecInfo
go

if exists (select * from sys.views where object_id = object_id(N'vw_SPCIGSCmpInfo'))
drop view vw_SPCIGSCmpInfo
go

/*----------------------------------------------------------------------------------------------------------------------
	@Author:	Jason Sluciak
	@Desc:		This script will drop all Worldscope views
*/----------------------------------------------------------------------------------------------------------------------
if exists (select * from sys.views where object_id = object_id(N'vw_WsCompanyMapping'))
drop view vw_WsCompanyMapping
go 

if exists (select * from sys.views where object_id = object_id(N'vw_WSItemUnits'))
drop view vw_WSItemUnits
go 

if exists (select * from sys.views where object_id = object_id(N'vw_WSItemData'))
drop view vw_WSItemData
go 

if exists (select * from sys.views where object_id = object_id(N'vw_WSCompanyInfo'))
drop view vw_WSCompanyInfo
go

if exists (select * from sys.views where object_id = object_id(N'vw_WsFXAdjustment'))
drop view vw_WsFXAdjustment
go 

/*----------------------------------------------------------------------------------------------------------------------
	@Author:	Andrew Breton
	@Desc:		This script will drop all Datastream views
*/----------------------------------------------------------------------------------------------------------------------
if exists (select * from sys.views where object_id = object_id(N'vw_Ds2Mapping'))
drop view vw_Ds2Mapping
go

if exists (select * from sys.views where object_id = object_id(N'vw_Ds2SecInfo'))
drop view vw_Ds2SecInfo
go 

if exists (select * from sys.views where object_id = object_id(N'vw_Ds2Pricing'))
drop view vw_Ds2Pricing
go 

if exists (select * from sys.views where object_id = object_id(N'vw_ds2TotalReturn'))
drop view vw_ds2TotalReturn
go 

if exists (select * from sys.views where object_id = object_id(N'vw_Ds2FxCross'))
drop view vw_Ds2FxCross
go 

if exists (select * from sys.views where object_id = object_id(N'vw_Ds2DPS'))
drop view vw_Ds2DPS
go 

if exists (select * from sys.views where object_id = object_id(N'vw_Ds2DivYield'))
drop view vw_Ds2DivYield
go 

go
if exists (select * from sys.views where object_id = object_id(N'vw_Ds2MktCap'))
drop view vw_Ds2MktCap
go 

if exists (select * from sys.views where object_id = object_id(N'vw_Ds2FreeFloatMktCap'))
drop view vw_Ds2FreeFloatMktCap
go 

if exists (select * from sys.views where object_id = object_id(N'vw_Ds2ConsolidatedMktCap'))
drop view vw_Ds2ConsolidatedMktCap
go 


/*----------------------------------------------------------------------------------------------------------------------
	@Author:	Andrew Breton
	@Desc:		This script will drop the TRBC Views
*/----------------------------------------------------------------------------------------------------------------------
if exists (select * from sys.views where object_id = object_id(N'vw_TRBCMapping'))
 drop view vw_TRBCMapping
GO

if exists (select * from sys.views where object_id = object_id(N'vw_TRBCHistory')) 
 drop view vw_TRBCHistory
GO

if exists (select * from sys.views where object_id = object_id(N'vw_TRBCOrgInfo')) 
  drop view vw_TRBCOrgInfo
GO

if exists (select * from sys.views where object_id = object_id(N'vw_TRBCInstrInfo')) 
  drop view vw_TRBCInstrInfo
 GO
 
 
/*----------------------------------------------------------------------------------------------------------------------
	@Author:	Alessio Fiumano'
	@Desc:		This script will drop the IBES v2 views
*/----------------------------------------------------------------------------------------------------------------------
IF OBJECT_ID('[dbo].[vw_IBES2Mapping]', 'V') IS NOT NULL
DROP VIEW [dbo].[vw_IBES2Mapping]
GO

IF OBJECT_ID('[dbo].[vw_IBES2ActSurpr]', 'V') IS NOT NULL
    DROP VIEW [dbo].[vw_IBES2ActSurpr];
GO

IF OBJECT_ID('[dbo].[vw_IBES2Actuals]', 'V') IS NOT NULL
    DROP VIEW [dbo].[vw_IBES2Actuals];
GO

IF OBJECT_ID('[dbo].[vw_IBES2DetAper]', 'V') IS NOT NULL
    DROP VIEW [dbo].[vw_IBES2DetAper];
GO

IF OBJECT_ID('[dbo].[vw_IBES2DetHzn]', 'V') IS NOT NULL
    DROP VIEW [dbo].[vw_IBES2DetHzn];
GO

IF OBJECT_ID('[dbo].[vw_IBES2DetPer]', 'V') IS NOT NULL
    DROP VIEW [dbo].[vw_IBES2DetPer];
GO

IF OBJECT_ID('[dbo].[vw_IBES2DetPerSurpr]', 'V') IS NOT NULL
    DROP VIEW [dbo].[vw_IBES2DetPerSurpr];
GO

IF OBJECT_ID('[dbo].[vw_IBES2RecDet]', 'V') IS NOT NULL
    DROP VIEW [dbo].[vw_IBES2RecDet];
GO

IF OBJECT_ID('[dbo].[vw_IBES2RecSum]', 'V') IS NOT NULL
    DROP VIEW [dbo].[vw_IBES2RecSum];
GO

IF OBJECT_ID('[dbo].[vw_IBES2SumAper]', 'V') IS NOT NULL
    DROP VIEW [dbo].[vw_IBES2SumAper];
GO

IF OBJECT_ID('[dbo].[vw_IBES2SumHzn]', 'V') IS NOT NULL
    DROP VIEW [dbo].[vw_IBES2SumHzn];
GO

IF OBJECT_ID('[dbo].[vw_IBES2SumPer]', 'V') IS NOT NULL
    DROP VIEW [dbo].[vw_IBES2SumPer];
GO

/*----------------------------------------------------------------------------------------------------------------------
	@Author:	Alessio Fiumano'
	@Desc:		This script will drop the Starmine Views
*/----------------------------------------------------------------------------------------------------------------------
if exists (select * from sys.views where object_id = object_id(N'vw_SM2MappingDaily'))
drop view vw_SM2MappingDaily
go

if exists (select * from sys.views where object_id = object_id(N'vw_SM2MappingHist'))
drop view vw_SM2MappingHist
go

if exists (select * from sys.views where object_id = object_id(N'vw_SM2Items'))
drop view vw_SM2Items
go

if exists (select * from sys.views where object_id = object_id(N'vw_SM2HistMulti'))
drop view vw_SM2HistMulti
go

if exists (select * from sys.views where object_id = object_id(N'vw_SM2HistIV'))
drop view vw_SM2HistIV
go

if exists (select * from sys.views where object_id = object_id(N'vw_SM2DARM'))
drop view vw_SM2DARM
go

if exists (select * from sys.views where object_id = object_id(N'vw_SM2DARMA'))
drop view vw_SM2DARMA
go

if exists (select * from sys.views where object_id = object_id(N'vw_SM2DCRM'))
drop view vw_SM2DCRM
go

if exists (select * from sys.views where object_id = object_id(N'vw_SM2DEQ'))
drop view vw_SM2DEQ
go

if exists (select * from sys.views where object_id = object_id(N'vw_SM2DIV'))
drop view vw_SM2DIV
go

if exists (select * from sys.views where object_id = object_id(N'vw_SM2DVMo'))
drop view vw_SM2DVMo
go

if exists (select * from sys.views where object_id = object_id(N'vw_SM2DSH'))
drop view vw_SM2DSH
go

if exists (select * from sys.views where object_id = object_id(N'vw_SM2HIdentChg'))
drop view vw_SM2HIdentChg
go

/*----------------------------------------------------------------------------------------------------------------------
	@Author:	Alessio Fiumano'
	@Desc:		This script will drop the RDC and Perm Mapping views
*/----------------------------------------------------------------------------------------------------------------------
if exists (select * from sys.views where object_id = object_id(N'vw_RDCQuoteMappingX'))
drop view vw_RDCQuoteMappingX
go

if exists (select * from sys.views where object_id = object_id(N'vw_RDCInstrMappingX'))
drop view vw_RDCInstrMappingX
go

if exists (select * from sys.views where object_id = object_id(N'vw_RDCOrgMappingX'))
drop view vw_RDCOrgMappingX
go

if exists (select * from sys.views where object_id = object_id(N'vw_PermQuoteMappingX'))
drop view vw_PermQuoteMappingX
go

if exists (select * from sys.views where object_id = object_id(N'vw_PermInstrMappingX'))
drop view vw_PermInstrMappingX
go

/*----------------------------------------------------------------------------------------------------------------------
	@Author:	Alessio Fiumano'
	@Desc:		This script will drop the Ownership v2 views
*/----------------------------------------------------------------------------------------------------------------------
if exists (select * from sys.views where object_id = object_id(N'vw_Own2RDCMapping'))
drop view vw_Own2RDCMapping
go

if exists (select * from sys.views where object_id = object_id(N'vw_Own2PermMapping'))
drop view vw_Own2PermMapping
go

if exists (select * from sys.views where object_id = object_id(N'vw_Own2CHoldDetStat'))
drop view vw_Own2CHoldDetStat
go

if exists (select * from sys.views where object_id = object_id(N'vw_Own2CHoldDet'))
drop view vw_Own2CHoldDet
go

if exists (select * from sys.views where object_id = object_id(N'vw_Own2CAdjUnadjHoldDet'))
drop view vw_Own2CAdjUnadjHoldDet
go

if exists (select * from sys.views where object_id = object_id(N'vw_Own2AsRepHold'))
drop view vw_Own2AsRepHold
go

if exists (select * from sys.views where object_id = object_id(N'vw_Own2AsRepAdjUnadjHold'))
drop view vw_Own2AsRepAdjUnadjHold
go

if exists (select * from sys.views where object_id = object_id(N'vw_Own2RDC13F'))
drop view vw_Own2RDC13F
go

if exists (select * from sys.views where object_id = object_id(N'vw_Own2Perm13F'))
drop view vw_Own2Perm13F
go

if exists (select * from sys.views where object_id = object_id(N'vw_Own2Funds'))
drop view vw_Own2Funds
go

if exists (select * from sys.views where object_id = object_id(N'vw_Own2RDCInstrStats'))
drop view vw_Own2RDCInstrStats
go

if exists (select * from sys.views where object_id = object_id(N'vw_Own2PermInstrStats'))
drop view vw_Own2PermInstrStats
go

if exists (select * from sys.views where object_id = object_id(N'vw_Own2invPerson'))
drop view vw_Own2invPerson
go

if exists (select * from sys.views where object_id = object_id(N'vw_Own2InvestorPortStat'))
drop view vw_Own2InvestorPortStat
go

if exists (select * from sys.views where object_id = object_id(N'vw_Own2InvestorStat'))
drop view vw_Own2InvestorStat
go

if exists (select * from sys.views where object_id = object_id(N'vw_Own2RDCInvTransaction'))
drop view vw_Own2RDCInvTransaction
go

if exists (select * from sys.views where object_id = object_id(N'vw_Own2PermInvTransaction'))
drop view vw_Own2PermInvTransaction
go

if exists (select * from sys.views where object_id = object_id(N'vw_Own2RDCIssuer'))
drop view vw_Own2RDCIssuer
go

if exists (select * from sys.views where object_id = object_id(N'vw_Own2PermIssuer'))
drop view vw_Own2PermIssuer
go

/*----------------------------------------------------------------------------------------------------------------------
	@Desc:		This script will drop the RKD PIT mapping view
*/----------------------------------------------------------------------------------------------------------------------
if exists (select * from sys.views where object_id = object_id(N'vw_RKDPitMapping'))
drop view vw_RKDPitMapping
go