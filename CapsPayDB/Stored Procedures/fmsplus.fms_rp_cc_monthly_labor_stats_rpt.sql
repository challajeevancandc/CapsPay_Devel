SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
Create Procedure [fmsplus].[fms_rp_cc_monthly_labor_stats_rpt]
@P_Start_Date datetime,
@P_End_Date datetime

As
Begin
-- No Lock
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED; 

--Droping Temp Tabels 
IF OBJECT_ID('tempdb..#temp') IS NOT NULL
DROP TABLE #temp

-- Declaring start and end date variables
DECLARE @V_Start DATE ;
DECLARE @V_End DATE ;

SET @V_Start = dateadd(wk,datediff(wk,0,
				dateadd(day,11,dateadd(month,datediff(month,0,getdate())-1,0))
				),-1) ;
SET @V_End = dateadd(wk,datediff(wk,0,
				dateadd(day,11,dateadd(month,datediff(month,0,getdate())-1,0))
				),5)  ;


select 
	zz.Work_State as State
	,count(distinct zz.eor_employee_id) Emp_Count
	,sum(case when emas.Gender = 'F' then 1 else 0 end) Female_Count
	,sum(g) Payroll_exc_comm
	,sum(c) Commission
	,sum(hr) Hours
from
(
select  
	paysht.eor_employee_id 
	,tcg.work_state
	,sum(case when pty.description like '%COMMISSION%' then tcg.G_Gross else 0 end) c
	,sum(case when pty.description not like '%COMMISSION%' then tcg.G_Gross else 0 end) g
	,sum(case when pty.is_worked_hours = 1 and igrp.eor_id = 1 and sch.Is_Exempt_Ind = 1 then tcg.G_Hours*8
			when pty.is_worked_hours = 1 and igrp.eor_id = 1 and sch.Is_Exempt_Ind = 0 then tcg.G_Hours
			when pty.is_worked_hours = 1 and igrp.eor_id = 3 then tcg.G_Hours*8
			else 0 end) hr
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
	capspay.pr_pay_type pty
		on tcg.pay_type_id = pty.pay_type_id
inner join
	capspay.hg_schedule_occupation occ 
		on tcg.schedule_occupation_id = occ.schedule_occupation_id
inner join 
	capspay.hg_schedule sch 
		on occ.schedule_id = sch.schedule_id
where 
	igrp.pay_date between (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
	and 
	tcg.Work_State in ('mi','al','ca','fl','id','il','ia','la','me','mn','nj','ny','or','ut','vt','wi')
group by
	paysht.eor_employee_id 
	,tcg.work_state

union all

select  
	paysht.eor_employee_id 
	,tce.work_state
	,sum(case when pty.description like '%COMMISSION%' then tce.Expense_Amount else 0 end) c
	,sum(case when pty.description not like '%COMMISSION%' then tce.Expense_Amount else 0 end) g
	,0 as hr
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
	capspay.pr_pay_type pty
		on tce.pay_type_id = pty.pay_type_id
where 
	igrp.pay_date between (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
	and
	tce.Work_State in ('mi','al','ca','fl','id','il','ia','la','me','mn','nj','ny','or','ut','vt','wi')
group by 
	paysht.eor_employee_id 
	,tce.work_state

union  all

select  
	paysht.eor_employee_id 
	,tco.work_state
	,sum(case when pty.description like '%COMMISSION%' then tco.Other_Pay_Total_Gross else 0 end) c
	,sum(case when pty.description not like '%COMMISSION%' then tco.Other_Pay_Total_Gross else 0 end) g
	,sum(case when pty.is_worked_hours = 1 and igrp.eor_id = 1 and sch.Is_Exempt_Ind = 1 then tco.Other_Pay_Quantity*8
			when pty.is_worked_hours = 1 and igrp.eor_id = 1 and sch.Is_Exempt_Ind = 0 then tco.Other_Pay_Quantity
			when pty.is_worked_hours = 1 and igrp.eor_id = 3 then tco.Other_Pay_Quantity*8
			else 0 end) hr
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
	CapsPay.vw_Tc_Other_Pay tco
		on hed.timecard_header_id = tco.timecard_header_id 
		and tco.Is_Deleted = 0
inner join 
	capspay.pr_pay_type pty
		on tco.pay_type_id = pty.pay_type_id
inner join
	capspay.hg_schedule_occupation occ 
		on tco.schedule_occupation_id = occ.schedule_occupation_id
inner join 
	capspay.hg_schedule sch 
		on occ.schedule_id = sch.schedule_id
where 
	igrp.pay_date between (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
	and 
	tco.Work_State in ('mi','al','ca','fl','id','il','ia','la','me','mn','nj','ny','or','ut','vt','wi')
group by 
	paysht.eor_employee_id 
	,tco.work_state
) zz	
inner join
	capspay.eo_eor_employee emp
		on zz.eor_employee_id = emp.eor_employee_id 
inner join 
	capspay.eo_eor_employee_master emas
		on emp.eor_employee_master_id = emas.eor_employee_master_id
group by 
	zz.Work_State
order by 
	zz.Work_State	;

create table #temp(startdate date, enddate date, rep_name varchar(100))
insert into #temp values( Case when @P_Start_Date is null then @V_Start else @P_Start_Date end ,
					  Case when @P_End_Date is null then @V_End else @P_End_Date end, 'CC Monthly Labor Stats Report')
select * from #temp

--Droping Temp Tabels 
IF OBJECT_ID('tempdb..#temp') IS NOT NULL
DROP TABLE #temp

End