SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
Create Procedure [fmsplus].[fms_rp_aso_union_rpt]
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
IF OBJECT_ID('tempdb..#phw') IS NOT NULL
DROP TABLE #phw
IF OBJECT_ID('tempdb..#gr') IS NOT NULL
DROP TABLE #gr
IF OBJECT_ID('tempdb..#dates') IS NOT NULL
DROP TABLE #dates
IF OBJECT_ID('tempdb..#days') IS NOT NULL
DROP TABLE #days
IF OBJECT_ID('tempdb..#hours') IS NOT NULL
DROP TABLE #hours

-- Declaring start and end date variables
DECLARE @V_Start DATE ;
DECLARE @V_End DATE ;
SET @V_Start = DATEADD(wk, -1, DATEADD(DAY, 1-DATEPART(WEEKDAY, GETDATE()), DATEDIFF(dd, 0, GETDATE()))) ;
SET @V_End = DATEADD(wk, 0, DATEADD(DAY, 0-DATEPART(WEEKDAY, GETDATE()), DATEDIFF(dd, 0, GETDATE()))) ;


-- PH&amp;W and Training
SELECT 
	paysht.eor_employee_id
	,igrp.client_id
	,igrp.project_id
	,occ.schedule_occupation_id
	,isnull(SUM(CASE 
		WHEN frty.fringe_type like 'PH&amp;W%' or frty.fringe_sub_type like 'training%'
		THEN tcfr.fringe_amount
		ELSE 0 END),0) phw
into #phw
FROM 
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
left join 
	capspay.tc_fringe tcfr
		on hed.timecard_header_id = tcfr.timecard_header_id
		and tcfr.is_deleted = 0
LEFT JOIN 
	capspay.fr_fringe_line frln
		ON tcfr.Fr_fringe_line_id = frln.fr_fringe_line_id
		AND frln.is_Deleted = 0 AND frln.Is_Info_Only=0
LEFT JOIN 
	capspay.fr_fringe_type frty
		ON frln.fr_fringe_type_id = frty.fr_fringe_type_id
		AND frty.is_Deleted = 0
inner join
	capspay.hg_schedule_occupation occ 
		on tcfr.schedule_occupation_id = occ.schedule_occupation_id
WHERE 
	igrp.pay_date between (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
	and 
	(occ.occ_code like '%phbp%'
	or
	occ.description like '%phbp%')
GROUP BY 
	paysht.eor_employee_id
	,igrp.client_id
	,igrp.project_id
	,occ.schedule_occupation_id		;


-- GROSS
select 
	eor_employee_id
	,client_id 
	,project_id
	,schedule_occupation_id
	,sum(gross) gross
into #gr
from
(
select
	paysht.eor_employee_id 
	,igrp.client_id
	,igrp.project_id
	,occ.schedule_occupation_id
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
	capspay.hg_schedule_occupation occ 
		on tcg.schedule_occupation_id = occ.schedule_occupation_id
where 
	igrp.pay_date between (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
	and 
	(occ.occ_code like '%phbp%'
	or
	occ.description like '%phbp%')
	and 
	payty.is_fringeable = 1
group by 
	paysht.eor_employee_id 
	,igrp.client_id
	,igrp.project_id
	,occ.schedule_occupation_id

union all 

select
	paysht.eor_employee_id 
	,igrp.client_id
	,igrp.project_id
	,occ.schedule_occupation_id 
	,sum(tce.expense_amount) gross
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
	capspay.hg_schedule_occupation occ 
		on tce.schedule_occupation_id = occ.schedule_occupation_id
where 
	igrp.pay_date between (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
	and 
	(occ.occ_code like '%phbp%'
	or
	occ.description like '%phbp%')
	and 
	payty.is_fringeable = 1
group by 
	paysht.eor_employee_id 
	,igrp.client_id
	,igrp.project_id
	,occ.schedule_occupation_id 

union all 

select
	paysht.eor_employee_id 
	,igrp.client_id
	,igrp.project_id
	,occ.schedule_occupation_id 
	,sum(tco.Other_Pay_total_gross) gross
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
	capspay.pr_pay_type payty
		on tco.pay_type_id = payty.pay_type_id
inner join
	capspay.hg_schedule_occupation occ 
		on tco.schedule_occupation_id = occ.schedule_occupation_id
where 
	igrp.pay_date between (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
	and 
	(occ.occ_code like '%phbp%'
	or
	occ.description like '%phbp%')
	and 
	payty.is_fringeable = 1
group by 
	paysht.eor_employee_id 
	,igrp.client_id
	,igrp.project_id
	,occ.schedule_occupation_id
) zz
group by 
	eor_employee_id
	,client_id 
	,project_id
	,schedule_occupation_id		;


-- Work Start and Work End
select
	paysht.eor_employee_id 
	,igrp.client_id
	,igrp.project_id
	,occ.schedule_occupation_id
	,min(tcg.work_start_date) dstart
	,max(tcg.work_end_date) dend
into #dates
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
where 
	igrp.pay_date between (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
	and 
	(occ.occ_code like '%phbp%'
	or
	occ.description like '%phbp%')
	and 
	payty.is_fringeable = 1
group by 
	paysht.eor_employee_id 
	,igrp.client_id
	,igrp.project_id
	,occ.schedule_occupation_id		;


-- Days Worked
select
	eor_employee_id 
	,client_id 
	,project_id 
	,schedule_occupation_id 
	,sum(dwork) dwork 
into #days
from 
(
select
	paysht.eor_employee_id 
	,igrp.client_id
	,igrp.project_id
	,occ.schedule_occupation_id
	,count(distinct tcg.work_start_date) dwork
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
where 
	igrp.pay_date between (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
	and 
	(occ.occ_code like '%phbp%'
	or
	occ.description like '%phbp%')
	and 
	payty.is_fringeable = 1
	and 
	tcg.Work_Start_Date = tcg.Work_End_Date
group by 
	paysht.eor_employee_id 
	,igrp.client_id
	,igrp.project_id
	,occ.schedule_occupation_id

union all 

select
	paysht.eor_employee_id 
	,igrp.client_id
	,igrp.project_id
	,occ.schedule_occupation_id
	,datediff(d,tcg.Work_Start_Date,tcg.Work_End_Date) dwork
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
where 
	igrp.pay_date between (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
	and 
	(occ.occ_code like '%phbp%'
	or
	occ.description like '%phbp%')
	and 
	payty.is_fringeable = 1
	and 
	tcg.Work_Start_Date <> tcg.Work_End_Date
) zz
group by 
	eor_employee_id 
	,client_id 
	,project_id 
	,schedule_occupation_id ;


-- Hours Worked
select
	eor_employee_id 
	,client_id 
	,project_id 
	,schedule_occupation_id 
	,sum(hrs) hrs 
into #hours
from 
(
-- Exempt: single days
select
	paysht.eor_employee_id 
	,igrp.client_id
	,igrp.project_id
	,occ.schedule_occupation_id
	,count(distinct tcg.work_start_date) * 8 as hrs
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
where 
	igrp.pay_date between (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
	and 
	(occ.occ_code like '%phbp%'
	or
	occ.description like '%phbp%')
	and 
	payty.is_fringeable = 1
	and 
	tcg.Work_Start_Date = tcg.Work_End_Date
	and 
	sch.is_exempt_ind = 1
group by 
	paysht.eor_employee_id 
	,igrp.client_id
	,igrp.project_id
	,occ.schedule_occupation_id

union all 

-- Exempt: range dates
select
	paysht.eor_employee_id 
	,igrp.client_id
	,igrp.project_id
	,occ.schedule_occupation_id
	,datediff(d,tcg.Work_Start_Date,tcg.Work_End_Date) * 8 as hrs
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
where 
	igrp.pay_date between (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
	and 
	(occ.occ_code like '%phbp%'
	or
	occ.description like '%phbp%')
	and 
	payty.is_fringeable = 1
	and 
	tcg.Work_Start_Date <> tcg.Work_End_Date
	and 
	sch.is_exempt_ind = 1

union all 

-- Non-exempt
select
	paysht.eor_employee_id 
	,igrp.client_id
	,igrp.project_id
	,occ.schedule_occupation_id
	,sum(tcg.g_hours) as hrs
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
where 
	igrp.pay_date between (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
	and 
	(occ.occ_code like '%phbp%'
	or
	occ.description like '%phbp%')
	and 
	payty.is_fringeable = 1
	and 
	tcg.Work_Start_Date = tcg.Work_End_Date
	and 
	sch.is_exempt_ind = 0
group by 
	paysht.eor_employee_id 
	,igrp.client_id
	,igrp.project_id
	,occ.schedule_occupation_id
) zz
group by 
	eor_employee_id 
	,client_id 
	,project_id 
	,schedule_occupation_id ;


-- FINAL QUERY
select
	case when cli.eor_id = 1 then 'CAPS' when cli.eor_id = 3 then 'PAI' else '' end as eor
	,cli.am_customer_num 
	,cli.client_name 
	,proj.proj_name
	,emas.last_name 
	,emas.first_name 
	,isnull(emas.middle_initial,'') middle_initial
	,emas.ssn 
	,emas.birth_date
	,eadd.addr_line_1
	,isnull(eadd.addr_line_2,'') addr_line_2
	,eadd.city 
	,eadd.state 
	,left(eadd.zip,5) zip
	,eadd.zip as zip4
	,occ.occ_code
	,occ.description
	,dates.dstart
	,dates.dend
	,gr.gross
	,phw.phw
	,hours.hrs
	,days.dwork
from 
	#gr gr
left join 
	#phw phw
		on gr.Eor_Employee_Id = phw.Eor_Employee_Id
		and gr.Client_Id = phw.Client_Id
		and gr.Project_Id = phw.Project_Id
		and gr.Schedule_Occupation_Id = phw.Schedule_Occupation_Id
left join 
	#dates dates
		on gr.Eor_Employee_Id = dates.Eor_Employee_Id
		and gr.Client_Id = dates.Client_Id
		and gr.Project_Id = dates.Project_Id
		and gr.Schedule_Occupation_Id = dates.Schedule_Occupation_Id
left join 
	#days days
		on gr.Eor_Employee_Id = days.Eor_Employee_Id
		and gr.Client_Id = days.Client_Id
		and gr.Project_Id = days.Project_Id
		and gr.Schedule_Occupation_Id = days.Schedule_Occupation_Id
left join 
	#hours hours
		on gr.Eor_Employee_Id = hours.Eor_Employee_Id
		and gr.Client_Id = hours.Client_Id
		and gr.Project_Id = hours.Project_Id
		and gr.Schedule_Occupation_Id = hours.Schedule_Occupation_Id
inner join
	capspay.eo_eor_employee emp
		on gr.eor_employee_id = emp.eor_employee_id 
inner join 
	capspay.eo_eor_employee_master emas
		on emp.eor_employee_master_id = emas.eor_employee_master_id
inner join
	capspay.eo_eor_employee_address eadd
		on emp.eor_employee_id = eadd.eor_employee_id
		and eadd.Is_Latest = 1
		and eadd.Addr_Type = 'P'
inner join 
	capspay.cl_client cli
		on gr.client_id = cli.client_id
inner join 
	capspay.cl_project proj
		on gr.project_id = proj.project_id
inner join
	capspay.hg_schedule_occupation occ 
		on gr.schedule_occupation_id = occ.schedule_occupation_id
order by 
	eor
	,cli.am_customer_num 
	,cli.client_name 
	,proj.proj_name
	,emas.last_name 
	,emas.first_name 
	,emas.ssn 
	,occ.occ_code
	,occ.description
	,dates.dstart
	,dates.dend
	,gr.gross
	,phw.phw
	,hours.hrs
	,days.dwork	;

create table #temp(startdate date, enddate date, rep_name varchar(100))
insert into #temp values( Case when @P_Start_Date is null then @V_Start else @P_Start_Date end ,
					  Case when @P_End_Date is null then @V_End else @P_End_Date end, 'ASO Union Report')
select * from #temp

--Droping Temp Tabels 
IF OBJECT_ID('tempdb..#temp') IS NOT NULL
DROP TABLE #temp
IF OBJECT_ID('tempdb..#phw') IS NOT NULL
DROP TABLE #phw
IF OBJECT_ID('tempdb..#gr') IS NOT NULL
DROP TABLE #gr
IF OBJECT_ID('tempdb..#dates') IS NOT NULL
DROP TABLE #dates
IF OBJECT_ID('tempdb..#days') IS NOT NULL
DROP TABLE #days
IF OBJECT_ID('tempdb..#hours') IS NOT NULL
DROP TABLE #hours

End