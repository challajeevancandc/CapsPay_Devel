SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
Create Procedure [fmsplus].[fms_rp_bmp_massive_rpt]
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
SET @V_Start = DATEADD(wk,DATEDIFF(wk,0,getdate()),-1) ; -- Sunday of current workweek
SET @V_End = DATEADD(wk,DATEDIFF(wk,0,getdate()),5)	; -- Saturday of current workweek

-- DROP TEMP TABLES
IF OBJECT_ID('tempdb..#f') IS NOT NULL
        DROP TABLE #f;
IF OBJECT_ID('tempdb..#temp') IS NOT NULL
        DROP TABLE #temp;

select
	year(igrp.pay_date) as 'Tax Year'
	,zz.tk2_val as 'Show ID'
	,proj.proj_name as 'Production Name'
	,cli.client_name as 'Client Name'
	,emas.last_name as 'Last Name'
	,emas.first_name as 'First Name'
	,emas.SSN
	,isnull(corp.corp_name,'') as 'Corporation Name'
	,isnull(corp.fed_id,'') as 'Corporation Tax ID'
	,occ.occ_code as 'Job Code'
	,occ.description as 'Job Title'
	,inv.invoice_num as 'Invoice Number'
	,eadd.state as 'Resident Tax Region'
	,loc.Loc_State as 'Work Tax Region'
	,'' as 'Comments'
	,cast(DATEADD(wk,DATEDIFF(wk,0,zz.work_end),5) as date) AS 'Week End Date'
	,ps.check_number as 'Check Number'
	,igrp.Pay_Date as 'Check Date'
	,zz.work_end as 'Last Worked Date'
	,zz.work_start as 'Work Start Date'
	,zz.work_end as 'Work End Date'
	,payty.pay_type as 'Pay Code'
	,payty.description as 'Pay Code Description'
	,sum(zz.hrs) as 'Work Hours'
	,case 
		when payty.Description like '%vacation%' and payty.Description like '%payout%'
		then datediff(d,zz.work_start,zz.work_end)+1 
		when payty.Description like '%meal%' and payty.Description like '%penalty%'
		then datediff(d,zz.work_start,zz.work_end)+1 
		when zz.is_exempt_ind = 1 
			and (payty.is_worked_hours = 1 
				or payty.Description like '%exempt day%' 
				or payty.Description like '%holiday%' 
				or payty.Description like '%vacation%' 
				or payty.Description like '%sick%'
				or payty.Description = 'VOLUNTEER DAY OFF'
				or payty.Description like '%jury%') 
			and payty.Description not like '%payout%'
		then zz.hrs/8
		when zz.Is_Exempt_Ind = 0 
			and (payty.is_worked_hours = 1 
				or payty.Description like '%exempt day%' 
				or payty.Description like '%holiday%' 
				or payty.Description like '%vacation%' 
				or payty.Description like '%sick%'
				or payty.Description = 'VOLUNTEER DAY OFF'
				or payty.Description like '%jury%')
			and payty.Description not like '%payout%'
		then datediff(d,zz.work_start,zz.work_end)+1 
		else 0 end as 'Total Days Worked'
	,sum(zz.gross) as 'Amount'
	,emp.eor_hire_date as 'Project Hire Date'
	,'' as 'Date Added'
	,case when is_exempt_ind = 1 then 'SALARY' else 'HOURLY' end as 'Hour Salary'
into #f
from 
(
-- TC Gross
SELECT
	igrp.Invoice_Group_Id -- pay date and inv num
	,igrp.Project_Id -- client and proj
	,paysht.Pay_Sheet_Id -- check num
	,paysht.eor_employee_id
	,tcg.schedule_occupation_id
	,sch.Is_Exempt_Ind
	,tcg.tk2_val -- show id
	,tcg.Location_Id -- work state
	,tcg.work_start_date as work_start
	,tcg.work_end_date as work_end
	,tcg.pay_type_id
	,payty.is_worked_hours
	,sum(case 
		when payty.Description like '%vacation%' and payty.Description like '%payout%'
		then tcg.G_Hours
		when payty.Description like '%meal%' and payty.Description like '%penalty%'
		then tcg.G_Hours
		when sch.is_exempt_ind = 1 
			and (payty.is_worked_hours = 1
				or payty.Description like '%exempt day%' 
				or payty.Description like '%holiday%' 
				or payty.Description like '%vacation%' 
				or payty.Description like '%sick%'
				or payty.Description = 'VOLUNTEER DAY OFF'
				or payty.Description like '%jury%')
			and payty.Description not like '%payout%'
		then tcg.G_Hours*8
		when sch.is_exempt_ind = 0 
			and (payty.is_worked_hours = 1 
				or payty.Description like '%exempt day%' 
				or payty.Description like '%holiday%' 
				or payty.Description like '%vacation%' 
				or payty.Description like '%sick%'
				or payty.Description = 'VOLUNTEER DAY OFF'
				or payty.Description like '%jury%')
			and payty.Description not like '%payout%' 
		then tcg.G_Hours
		else 0 end) as hrs
	,sum(tcg.g_gross) gross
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
	CapsPay.vw_tc_timecard_gross tcg
		on hed.timecard_header_id = tcg.timecard_header_id 
		and tcg.Is_Deleted = 0
inner join 
	capspay.pr_pay_type payty
		on tcg.pay_type_id = payty.pay_type_id
inner join 
	capspay.cl_client cli
		on igrp.client_id = cli.client_id
inner join
	capspay.hg_schedule_occupation occ 
		on tcg.schedule_occupation_id = occ.schedule_occupation_id
inner join 
	capspay.hg_schedule sch 
		on occ.schedule_id = sch.schedule_id
WHERE
	cli.Client_Billing_Pool_Id = '94'
	AND 
	igrp.pay_date between (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
group by 
	igrp.Invoice_Group_Id -- pay date and inv num
	,igrp.Project_Id -- client and proj
	,paysht.Pay_Sheet_Id -- check num
	,paysht.eor_employee_id
	,tcg.schedule_occupation_id
	,sch.Is_Exempt_Ind
	,tcg.tk2_val -- show id
	,tcg.Location_Id -- work state
	,tcg.work_start_date 
	,tcg.work_end_date 
	,tcg.pay_type_id
	,payty.is_worked_hours

union all

SELECT
	igrp.Invoice_Group_Id -- pay date and inv num
	,igrp.Project_Id -- client and proj
	,paysht.Pay_Sheet_Id -- check num
	,paysht.eor_employee_id
	,tce.schedule_occupation_id
	,sch.Is_Exempt_Ind
	,tce.tk2_val -- show id
	,hed.Location_Id -- work state
	,tce.Expense_Date as work_start
	,tce.Expense_Date as work_end
	,tce.pay_type_id
	,payty.is_worked_hours
	,0 as hrs
	,sum(tce.Expense_Amount) gross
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
	CapsPay.vw_tc_expense tce
		on hed.timecard_header_id = tce.timecard_header_id 
		and tce.Is_Deleted = 0
inner join 
	capspay.pr_pay_type payty
		on tce.pay_type_id = payty.pay_type_id
inner join 
	capspay.cl_client cli
		on igrp.client_id = cli.client_id
inner join
	capspay.hg_schedule_occupation occ 
		on tce.schedule_occupation_id = occ.schedule_occupation_id
inner join 
	capspay.hg_schedule sch 
		on occ.schedule_id = sch.schedule_id
WHERE
	cli.Client_Billing_Pool_Id = '94'
	AND 
	igrp.pay_date between (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
group by 
	igrp.Invoice_Group_Id -- pay date and inv num
	,igrp.Project_Id -- client and proj
	,paysht.Pay_Sheet_Id -- check num
	,paysht.eor_employee_id
	,tce.schedule_occupation_id
	,sch.Is_Exempt_Ind
	,tce.tk2_val -- show id
	,hed.Location_Id -- work state
	,tce.Expense_Date 
	,tce.Expense_Date 
	,tce.pay_type_id
	,payty.is_worked_hours
) zz
inner join 
	capspay.Pr_Invoice_Group igrp
		on zz.Invoice_Group_Id = igrp.Invoice_Group_Id
inner join 
	capspay.Pr_Invoice inv
		on zz.Invoice_Group_Id = inv.Invoice_Group_Id
inner join 
	capspay.Ps_Pay_Sheet ps
		on zz.Pay_Sheet_Id = ps.Pay_Sheet_Id
inner join 
	capspay.cl_project proj
		on zz.project_id = proj.project_id
inner join 
	capspay.Cl_Client cli
		on proj.Client_Id = cli.Client_Id
inner join
	capspay.eo_eor_employee emp
		on zz.eor_employee_id = emp.eor_employee_id 
inner join 
	capspay.eo_eor_employee_master emas
		on emp.eor_employee_master_id = emas.eor_employee_master_id
left join 
	capspay.eo_eor_loan_out_corp corp
		on emp.eor_loan_out_corp_id = corp.eor_loan_out_corp_id
inner join
	capspay.eo_eor_employee_address eadd
		on emp.eor_employee_id = eadd.eor_employee_id
		and eadd.Is_Latest = 1
		and eadd.Addr_Type = 'P'
inner join
	capspay.hg_schedule_occupation occ 
		on zz.schedule_occupation_id = occ.schedule_occupation_id
inner join 
	capspay.pr_pay_type payty
		on zz.pay_type_id = payty.pay_type_id
inner join 
	capspay.Su_Location loc
		on zz.Location_Id = loc.Location_Id
group by 
	year(igrp.pay_date)
	,zz.tk2_val
	,proj.proj_name
	,cli.client_name
	,emas.last_name
	,emas.first_name
	,emas.SSN
	,isnull(corp.corp_name,'') 
	,isnull(corp.fed_id,'') 
	,occ.occ_code 
	,occ.description 
	,inv.invoice_num 
	,eadd.state 
	,loc.Loc_State 
	,cast(DATEADD(wk,DATEDIFF(wk,0,zz.work_end),5) as date)
	,ps.check_number 
	,igrp.Pay_Date 
	,zz.work_start 
	,zz.work_end 
	,payty.pay_type 
	,payty.description 
	,case 
		when payty.Description like '%vacation%' and payty.Description like '%payout%'
		then datediff(d,zz.work_start,zz.work_end)+1 
		when payty.Description like '%meal%' and payty.Description like '%penalty%'
		then datediff(d,zz.work_start,zz.work_end)+1 
		when zz.is_exempt_ind = 1 
			and (payty.is_worked_hours = 1 
				or payty.Description like '%exempt day%' 
				or payty.Description like '%holiday%' 
				or payty.Description like '%vacation%' 
				or payty.Description like '%sick%'
				or payty.Description = 'VOLUNTEER DAY OFF'
				or payty.Description like '%jury%')
			and payty.Description not like '%payout%' 
		then zz.hrs/8
		when zz.Is_Exempt_Ind = 0 
			and (payty.is_worked_hours = 1
				or payty.Description like '%exempt day%' 
				or payty.Description like '%holiday%' 
				or payty.Description like '%vacation%' 
				or payty.Description like '%sick%'
				or payty.Description = 'VOLUNTEER DAY OFF'
				or payty.Description like '%jury%')
			and payty.Description not like '%payout%'
		then datediff(d,zz.work_start,zz.work_end)+1 
		else 0 end
	,emp.eor_hire_date 
	,case when is_exempt_ind = 1 then 'SALARY' else 'HOURLY' end ;


-- Final Query
select
	[Tax Year]
	,[Show ID]
	,[Production Name]
	,[Client Name]
	,[Last Name]
	,[First Name]
	,[SSN]
	,[Corporation Name]
	,[Corporation Tax ID] 
	,[Job Code] 
	,[Job Title]
	,[Invoice Number]
	,[Resident Tax Region]
	,[Work Tax Region]
	,[Comments] 
	,[Week End Date] 
	,[Check Number] 
	,[Check Date] 
	,[Last Worked Date] 
	,[Work Start Date] 
	,[Work End Date]
	,[Pay Code] 
	,[Pay Code Description] 
	,[Work Hours]
	,[Total Days Worked]
	,[Amount] 
	,[Project Hire Date] 
	,[Date Added]
	,[Hour Salary]
from 
	#f 
order by 
	[Last Name]
	,[First Name]
	,[SSN]
	,[Corporation Name]
	,[Corporation Tax ID] 
	,[Client Name]
	,[Production Name]
	,[Check Date] 
	,[Work Start Date] 
	,[Work End Date]
	,[Pay Code] 
	,[Pay Code Description]	;
create table #temp(startdate date, enddate date, rep_name varchar(100))
insert into #temp values( Case when @P_Start_Date is null then @V_Start else @P_Start_Date end ,
					  Case when @P_End_Date is null then @V_End else @P_End_Date end, 'BMP Massive Report')
select * from #temp
	-- DROP TEMP TABLES
IF OBJECT_ID('tempdb..#f') IS NOT NULL
        DROP TABLE #f;
IF OBJECT_ID('tempdb..#temp') IS NOT NULL
        DROP TABLE #temp;

End