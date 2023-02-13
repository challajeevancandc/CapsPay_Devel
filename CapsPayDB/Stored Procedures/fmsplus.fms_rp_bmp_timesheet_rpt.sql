SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
Create Procedure [fmsplus].[fms_rp_bmp_timesheet_rpt]
@P_Start_Date datetime,
@P_End_Date datetime
As
Begin
-- No Lock
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED; 

-- Declaring start and end date variables
DECLARE @V_Start DATE ;
DECLARE @V_End DATE ;
SET @V_Start = DATEADD(wk,DATEDIFF(wk,0,getdate()),-1) ;
SET @V_End = DATEADD(wk,DATEDIFF(wk,0,getdate()),5)  ;
--set @V_Start = '2019-03-17';
--set @V_End = '2019-03-23'

--Droping Temp Tabels 
IF OBJECT_ID('tempdb..#temp') IS NOT NULL
DROP TABLE #temp

select distinct
	emas.SSN
	,CONCAT(emas.Last_Name,', ',emas.First_Name) Employee_Name
	,show.Project_Show_Id
	,proj.Proj_Name
	,occ.Description as Title
	,tcd.g_date as Work_Date
	,tcd.G_Time_In as Time_In
	,tcd.g_time_m1_out as M1_Out
	,tcd.g_time_m1_in as M1_In
	,tcd.g_time_m2_out as M2_Out
	,tcd.g_time_m2_in as M2_In
	,tcd.G_Time_Out as Time_Out
	,bat.Batch_Type
	--tcd.*
	--bat.*
from 
	capspay.pr_invoice_group igrp 
inner join 
	capspay.ps_pay_sheet paysht
		on igrp.invoice_group_id = paysht.invoice_group_id
		and igrp.Is_Deleted = 0
		and igrp.Is_Error = 0
		and igrp.Is_Sent_To_Accounting = 1
		and paysht.Is_Deleted = 0
inner join 
	capspay.tc_timecard_header hed	
		on paysht.pay_sheet_id = hed.pay_sheet_id 
		and hed.Is_Deleted = 0
inner join 
	capspay.Pa_Batch bat
		on hed.Batch_Id = bat.Batch_Id
		and bat.Is_Deleted = 0
inner join 
	capspay.Tc_Timecard_Day tcd
		on hed.Timecard_Header_Id = tcd.Timecard_Header_Id
		and tcd.Is_Deleted = 0
inner join 
	CapsPay.vw_tc_timecard_gross tcg
		on hed.timecard_header_id = tcg.timecard_header_id
		and tcg.is_deleted = 0
inner join
	capspay.hg_schedule_occupation occ 
		on tcg.schedule_occupation_id = occ.schedule_occupation_id
inner join
	capspay.eo_eor_employee emp
		on paysht.eor_employee_id = emp.eor_employee_id 
inner join 
	capspay.eo_eor_employee_master emas
		on emp.eor_employee_master_id = emas.eor_employee_master_id
inner join 
	capspay.Cl_Client cli
		on igrp.Client_Id = cli.Client_Id
inner join 
	capspay.Cl_Project proj
		on igrp.Project_Id = proj.Project_Id
left join 
	capspay.Cl_Project_Show show
		on proj.Project_Id = show.Project_Id
where 
	cli.Client_Billing_Pool_Id = 94
	and
	igrp.Pay_Date between (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
	--and
	--(
	--occ.Description like '%exempt%' and
	--(tcd.G_Time_In &lt;&gt; 0.00 and tcd.g_time_m1_out &lt;&gt; 0.00 and tcd.g_time_m1_in &lt;&gt; 0.00 
	--and tcd.g_time_m2_out &lt;&gt; 0.00 and tcd.g_time_m2_in &lt;&gt; 0.00 and tcd.G_Time_Out &lt;&gt; 0.00)
	--)
order by
	emas.SSN
	,CONCAT(emas.Last_Name,', ',emas.First_Name) 
	,show.Project_Show_Id
	,proj.Proj_Name
	,occ.Description 
	,tcd.g_date	;

create table #temp(startdate date, enddate date, rep_name varchar(100))
insert into #temp values( Case when @P_Start_Date is null then @V_Start else @P_Start_Date end ,
					  Case when @P_End_Date is null then @V_End else @P_End_Date end, 'BMP Timesheet Report')
select * from #temp

--Droping Temp Tabels 
IF OBJECT_ID('tempdb..#temp') IS NOT NULL
DROP TABLE #temp

End