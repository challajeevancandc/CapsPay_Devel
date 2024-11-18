SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
Create Procedure [fmsplus].[fms_rp_ripc01_quarterly_or_sick_time_rpt]
As
BEGIN
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
--Droping Temp Tabels 
IF OBJECT_ID('tempdb..#h') IS NOT NULL
DROP TABLE #h
IF OBJECT_ID('tempdb..#f16') IS NOT NULL
DROP TABLE #f16
IF OBJECT_ID('tempdb..#a16') IS NOT NULL
DROP TABLE #a16
IF OBJECT_ID('tempdb..#f17') IS NOT NULL
DROP TABLE #f17
-- HIRE DATE
select
	paysht.Eor_Employee_Id
	,min(tcg.work_start_date) dh
into #h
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
	capspay.cl_client cli
		on igrp.client_id = cli.client_id
where 
	cli.am_customer_num = 'ripc01'
group by 
	paysht.Eor_Employee_Id ;


-- OR SICK TIME (2016)
select
	emas.Last_Name
	,emas.First_Name
	,emas.ssn
	,paysht.eor_employee_id
	,sum(case 
		when sch.is_exempt_ind = 1 and payty.description not like '%sick%' 
		then (datediff(d,tcg.work_start_date,tcg.work_end_date)+1)*8
		when sch.is_exempt_ind = 0 and payty.description not like '%sick%' 
		then tcg.g_hours 
		else 0 end) hrs
	,((sum(case 
		when sch.is_exempt_ind = 1 and payty.description not like '%sick%' 
		then (datediff(d,tcg.work_start_date,tcg.work_end_date)+1)*8
		when sch.is_exempt_ind = 0 and payty.description not like '%sick%' 
		then tcg.g_hours 
		else 0 end))/30) accr
	,sum(case 
		when sch.is_exempt_ind = 1 and payty.description like '%sick%' 
		then tcg.g_hours * 8
		when sch.is_exempt_ind = 0 and payty.description like '%sick%' 
		then tcg.g_hours
		else 0 end) sick_time
	,sch.Is_Exempt_Ind
	,h.dh
	,case when datediff(d,h.dh,getdate())+1 < 90 then 'Yes' else 'No' end as elig
into #f16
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
	capspay.hg_schedule_occupation occ 
		on tcg.schedule_occupation_id = occ.schedule_occupation_id
inner join 
	capspay.hg_schedule sch 
		on occ.schedule_id = sch.schedule_id	
inner join 
	capspay.cl_client cli
		on igrp.client_id = cli.client_id
inner join
	capspay.eo_eor_employee emp
		on paysht.eor_employee_id = emp.eor_employee_id 
inner join 
	capspay.eo_eor_employee_master emas
		on emp.eor_employee_master_id = emas.eor_employee_master_id
left join 
	#h h
		on paysht.Eor_Employee_Id = h.Eor_Employee_Id
where 
	igrp.pay_date between '2016-01-01' and '2016-12-31'
	and 
	cli.am_customer_num = 'ripc01'
	and 
	tcg.Work_State = 'OR'
	and
	(payty.Is_Sicktime_Accrual = 1
	OR 
	payty.pay_type like '%Sick%')
	and 
	occ.description like '%stage%'
group by 
	emas.Last_Name
	,emas.First_Name
	,emas.ssn
	,paysht.eor_employee_id
	,sch.Is_Exempt_Ind
	,h.dh
	,case when datediff(d,h.dh,getdate())+1 < 90 then 'Yes' else 'No' end 
order by 
	emas.Last_Name
	,emas.First_Name
	,emas.ssn	;


-- OR Accrual (2016)
select
	last_name
	,first_name
	,SSN
	,eor_employee_id
	,hrs
	,accr
	,sick_time
	,(accr - sick_time) as balance
	,dh
	,elig
into #a16
from #f16
order by 
	last_name
	,first_name
	,SSN	;


-- OR SICK TIME (2017)
select
	emas.Last_Name
	,emas.First_Name
	,emas.ssn
	,paysht.eor_employee_id
	,sum(case 
		when sch.is_exempt_ind = 1 and payty.description not like '%sick%' 
		then (datediff(d,tcg.work_start_date,tcg.work_end_date)+1)*8
		when sch.is_exempt_ind = 0 and payty.description not like '%sick%' 
		then tcg.g_hours 
		else 0 end) hrs
	,((sum(case 
		when sch.is_exempt_ind = 1 and payty.description not like '%sick%' 
		then (datediff(d,tcg.work_start_date,tcg.work_end_date)+1)*8
		when sch.is_exempt_ind = 0 and payty.description not like '%sick%' 
		then tcg.g_hours 
		else 0 end))/30) accr
	,sum(case 
		when sch.is_exempt_ind = 1 and payty.description like '%sick%' 
		then tcg.g_hours * 8
		when sch.is_exempt_ind = 0 and payty.description like '%sick%' 
		then tcg.g_hours
		else 0 end) sick_time
	,sch.Is_Exempt_Ind
	,h.dh
	,case when datediff(d,h.dh,getdate())+1 < 90 then 'Yes' else 'No' end as elig
into #f17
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
	capspay.hg_schedule_occupation occ 
		on tcg.schedule_occupation_id = occ.schedule_occupation_id
inner join 
	capspay.hg_schedule sch 
		on occ.schedule_id = sch.schedule_id	
inner join 
	capspay.cl_client cli
		on igrp.client_id = cli.client_id
inner join
	capspay.eo_eor_employee emp
		on paysht.eor_employee_id = emp.eor_employee_id 
inner join 
	capspay.eo_eor_employee_master emas
		on emp.eor_employee_master_id = emas.eor_employee_master_id
left join 
	#h h
		on paysht.Eor_Employee_Id = h.Eor_Employee_Id
where 
	igrp.pay_date between '2017-01-01' and '2017-12-31'
	and 
	cli.am_customer_num = 'ripc01'
	and 
	tcg.Work_State = 'OR'
	and
	(payty.Is_Sicktime_Accrual = 1
	OR 
	payty.pay_type like '%Sick%')
	and 
	occ.description like '%stage%'
group by 
	emas.Last_Name
	,emas.First_Name
	,emas.ssn
	,paysht.eor_employee_id
	,sch.Is_Exempt_Ind
	,h.dh
	,case when datediff(d,h.dh,getdate())+1 < 90 then 'Yes' else 'No' end 
order by 
	emas.Last_Name
	,emas.First_Name
	,emas.ssn	;


-- OR Accrual (2017)
select
	f.last_name as 'Last Name'
	,f.first_name as 'First Name'
	,f.SSN
	,'OR' as State
	,f.hrs as 'Hours Worked'
	,f.accr as 'Sick Accrual'
	,f.sick_time as 'Sick Pai'
	,isnull(a.balance,0) as Rollover
	,(f.accr - f.sick_time + isnull(a.balance,0)) as Balance
	,f.dh as 'Hire Date'
	,f.elig as Eligible
from #f17 f
left join 
	#a16 a
		on f.eor_employee_id = a.eor_employee_id
order by 
	f.last_name
	,f.first_name
	,f.SSN	;

--Droping Temp Tabels 
IF OBJECT_ID('tempdb..#h') IS NOT NULL
DROP TABLE #h
IF OBJECT_ID('tempdb..#f16') IS NOT NULL
DROP TABLE #f16
IF OBJECT_ID('tempdb..#a16') IS NOT NULL
DROP TABLE #a16
IF OBJECT_ID('tempdb..#f17') IS NOT NULL
DROP TABLE #f17

End