SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
Create Procedure [fmsplus].[fms_rp_quarterly_soc_audit_internal_users_rpt]
As
Begin
-- No Lock
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED; 


select distinct 
	su.User_Id
	,su.Last_Name
	,su.First_Name
	,axo.Office_Abrev
	,ro.Role_Name
	,sec.Securable_Name
from 
	capspay.Sys_Security_Role_Securable rs
inner join 
	capspay.Sys_Security_Securable sec
		on rs.Security_Securable_Id = sec.Security_Securable_Id
		and rs.Is_Deleted = 0
		and sec.Is_Deleted = 0
inner join 
	capspay.Sys_Security_Role ro
		on rs.Security_Role_Id = ro.Security_Role_Id
		and ro.Is_Deleted = 0
inner join 
	capspay.Sys_Security_User_role ur
		on ro.Security_Role_Id = ur.Security_Role_Id 
		and ur.Is_Deleted = 0
inner join 
	capspay.Sys_Security_User su
		on ur.Security_User_Id = su.Security_User_Id
		and su.Is_Deleted = 0
		and su.Is_Active = 1
		and ur.Is_Deleted = 0
inner join 
	capspay.Ax_Office axo
		on su.Office_Id = axo.Office_Id
where 
	su.client_id is null
order by 
	su.User_Id
	,su.Last_Name
	,su.First_Name
	,axo.Office_Abrev
	,ro.Role_Name
	,sec.Securable_Name	
	
End;