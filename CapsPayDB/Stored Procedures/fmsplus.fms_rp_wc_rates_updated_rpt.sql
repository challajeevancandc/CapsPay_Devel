SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [fmsplus].[fms_rp_wc_rates_updated_rpt]
@P_Start_Date datetime,
@P_End_Date datetime
AS
-- No Lock
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED; 

Begin
-- Declaire Variables
DECLARE @V_Start DATE ;
DECLARE @V_End DATE ;
SET @V_Start = DATEADD(wk, -1, DATEADD(DAY, 1-DATEPART(WEEKDAY, GETDATE()), DATEDIFF(dd, 0, GETDATE()))) ;
SET @V_End = DATEADD(wk, 0, DATEADD(DAY, 0-DATEPART(WEEKDAY, GETDATE()), DATEDIFF(dd, 0, GETDATE())));

--Droping Temp Tabels 
IF OBJECT_ID('tempdb..#temp') IS NOT NULL
DROP TABLE #temp

select distinct
	grp.wc_group as 'WC Group'
	,grp.description as 'Grp Descript'
	,code.wc_code as 'WC Code'
	,isnull(st.sub_wc_code,'') as 'Sub WC Code'
	,code.description as 'WC Code Descript'
	,st.State
	,st.effective_date as 'Eff Date'
	,st.Rate
	,st.Limit
	,st.updated_on as 'Updated On'
	,concat(suser.First_Name,' ',suser.Last_Name) as 'Updated By'
from 
	capspay.cf_wc_group grp
inner join 
	capspay.cf_wc_state st
		on grp.wc_group_id = st.wc_group_id
		and grp.is_active = 1
		and grp.is_deleted = 0
		and st.is_deleted = 0
inner join 
	capspay.cf_wc_code	code
		on st.wc_code_id = code.wc_code_id
		and code.is_deleted = 0
left join 
	capspay.Sys_Security_User suser
		on st.Updated_By = suser.Security_User_Id
where 
	st.Updated_On between --'2018-12-28' and '2018-12-31'
		(case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
order by 
	grp.wc_group
	,[Grp Descript]
	,code.wc_code
	,[WC Code Descript]
	,st.state
	,st.effective_date
	,st.rate	


create table #temp(startdate date, enddate date, rep_name varchar(100))
insert into #temp values( Case when @P_Start_Date is null then @V_Start else @P_Start_Date end ,
					      Case when @P_End_Date is null then @V_End else @P_End_Date end, 'WC Rates Updated Report')
select * from #temp

--Droping Temp Tabels 
IF OBJECT_ID('tempdb..#temp') IS NOT NULL
DROP TABLE #temp

End;

