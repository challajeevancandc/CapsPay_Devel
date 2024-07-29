SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
Create PROCEDURE [fmsplus].[fms_rp_prod02_fringe_recap_rpt]
@P_Start_Date datetime,
@P_End_Date datetime
AS
-- No Lock
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED; 
Begin
-- Declaring start and end date variables
DECLARE @V_Start DATE ;
DECLARE @V_End DATE ;
DECLARE @V_Client varchar(10)
SET @V_Start = DATEADD(wk, -1, DATEADD(DAY, 1-DATEPART(WEEKDAY, GETDATE()), DATEDIFF(dd, 0, GETDATE()))) ; -- starting sunday of previous week
SET @V_End = DATEADD(wk, 0, DATEADD(DAY, 0-DATEPART(WEEKDAY, GETDATE()), DATEDIFF(dd, 0, GETDATE()))) ; -- ending saturday of previous week
SET @V_Client = 'PROD02'

-- DROP TEMP TABLES
IF OBJECT_ID('tempdb..#wages') IS NOT NULL
DROP TABLE #wages
IF OBJECT_ID('tempdb..#wed') IS NOT NULL
DROP TABLE #wed
IF OBJECT_ID('tempdb..#tax') IS NOT NULL
DROP TABLE #tax
IF OBJECT_ID('tempdb..#phw') IS NOT NULL
DROP TABLE #phw
IF OBJECT_ID('tempdb..#wc') IS NOT NULL
DROP TABLE #wc
IF OBJECT_ID('tempdb..#hf') IS NOT NULL
DROP TABLE #hf
IF OBJECT_ID('tempdb..#adv') IS NOT NULL
DROP TABLE #adv
IF OBJECT_ID('tempdb..#final') IS NOT NULL
DROP TABLE #final
IF OBJECT_ID('tempdb..#rate') IS NOT NULL
DROP TABLE #rate
IF OBJECT_ID('tempdb..#hour') IS NOT NULL
DROP TABLE #hour

-- WAGES
select  
	zz.eor_employee_id
	,zz.pay_sheet_id
	,zz.project_id
	,zz.schedule_occupation_id
	,zz.union_id
	,zz.tk1_val
	,sum(tax) taxable
	,sum(non) nontax
	,sum(corp) corp
	,sum(vac) vac
	,sum(hol) hol
into #wages
from
(
select
	paysht.eor_employee_id 
	,paysht.pay_sheet_id
	,igrp.project_id
	,tcg.schedule_occupation_id
	,tcg.union_id
	,isnull(tcg.tk1_val,'') tk1_val
	,sum(case when tcg.is_taxable = 1 and paysht.employee_type_id <> 2 and payty.is_vacation = 0 and payty.is_holiday = 0 then tcg.g_gross else 0 end) tax
	,sum(case when tcg.is_taxable = 0 and paysht.employee_type_id <> 2 and payty.is_vacation = 0 and payty.is_holiday = 0 then tcg.g_gross else 0 end) non
	,sum(case when paysht.employee_type_id = 2 and payty.is_vacation = 0 and payty.is_holiday = 0 then tcg.g_gross else 0 end) corp
	,sum(case when paysht.employee_type_id <> 2 and payty.is_vacation = 1 and payty.is_holiday = 0 then tcg.g_gross else 0 end) vac
	,sum(case when paysht.employee_type_id <> 2 and payty.is_vacation = 0 and payty.is_holiday = 1 then tcg.g_gross else 0 end) hol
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
inner join 
	capspay.pr_pay_type payty
		on tcg.pay_type_id = payty.pay_type_id
where 
	igrp.pay_date between (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
	and 
	cli.am_customer_num = @V_Client
group by 
	paysht.eor_employee_id 
	,paysht.pay_sheet_id
	,igrp.project_id
	,tcg.schedule_occupation_id
	,tcg.union_id
	,isnull(tcg.tk1_val,'')

union all 

select
	paysht.eor_employee_id 
	,paysht.pay_sheet_id
	,igrp.project_id
	,tce.schedule_occupation_id
	,axu.union_id
	,isnull(tce.tk1_val,'') tk1_val
	,sum(case when tce.is_taxable = 1 and paysht.employee_type_id <> 2 and payty.is_vacation = 0 and payty.is_holiday = 0 then tce.expense_amount else 0 end) tax
	,sum(case when tce.is_taxable = 0 and paysht.employee_type_id <> 2 and payty.is_vacation = 0 and payty.is_holiday = 0 then tce.expense_amount else 0 end) non
	,sum(case when paysht.employee_type_id = 2 and payty.is_vacation = 0 and payty.is_holiday = 0 then tce.expense_amount else 0 end) corp
	,sum(case when paysht.employee_type_id <> 2 and payty.is_vacation = 1 and payty.is_holiday = 0 then tce.expense_amount else 0 end) vac
	,sum(case when paysht.employee_type_id <> 2 and payty.is_vacation = 0 and payty.is_holiday = 1 then tce.expense_amount else 0 end) hol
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
	capspay.cl_client cli
		on igrp.client_id = cli.client_id
inner join 
	capspay.ax_union_local axu
		on hed.union_local_id = axu.union_local_id
inner join 
	capspay.pr_pay_type payty
		on tce.pay_type_id = payty.pay_type_id
where 
	igrp.pay_date between (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
	and 
	cli.am_customer_num = @V_Client
group by 
	paysht.eor_employee_id 
	,paysht.pay_sheet_id
	,igrp.project_id
	,tce.schedule_occupation_id
	,axu.union_id
	,isnull(tce.tk1_val,'')

union all 

select
	paysht.eor_employee_id 
	,paysht.pay_sheet_id
	,igrp.project_id
	,tco.schedule_occupation_id
	,axu.union_id
	,isnull(tco.tk1_val,'') tk1_val
	,sum(case when tco.is_taxable = 1 and paysht.employee_type_id <> 2 and payty.is_vacation = 0 and payty.is_holiday = 0 then tco.other_pay_total_gross else 0 end) tax
	,sum(case when tco.is_taxable = 0 and paysht.employee_type_id <> 2 and payty.is_vacation = 0 and payty.is_holiday = 0 then tco.other_pay_total_gross else 0 end) non
	,sum(case when paysht.employee_type_id = 2 and payty.is_vacation = 0 and payty.is_holiday = 0 then tco.other_pay_total_gross else 0 end) corp
	,sum(case when paysht.employee_type_id <> 2 and payty.is_vacation = 1 and payty.is_holiday = 0 then tco.other_pay_total_gross else 0 end) vac
	,sum(case when paysht.employee_type_id <> 2 and payty.is_vacation = 0 and payty.is_holiday = 1 then tco.other_pay_total_gross else 0 end) hol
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
	capspay.cl_client cli
		on igrp.client_id = cli.client_id
inner join 
	capspay.ax_union_local axu
		on hed.union_local_id = axu.union_local_id
inner join 
	capspay.pr_pay_type payty
		on tco.pay_type_id = payty.pay_type_id
where 
	igrp.pay_date between (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
	and 
	cli.am_customer_num = @V_Client
group by 
	paysht.eor_employee_id 
	,paysht.pay_sheet_id
	,igrp.project_id
	,tco.schedule_occupation_id
	,axu.union_id
	,isnull(tco.tk1_val,'')
) zz
group by 
	zz.eor_employee_id
	,zz.pay_sheet_id
	,zz.project_id
	,zz.schedule_occupation_id
	,zz.union_id
	,zz.tk1_val	;


-- WORK DATES
SELECT distinct
	paysht.pay_sheet_id
	,paysht.eor_employee_id
	,igrp.project_id
	,tcg.schedule_occupation_id
	,tcg.union_id
	,isnull(tcg.tk1_val,'') tk1_val
	,min(tcg.work_start_date) wsd
	,max(tcg.work_end_date) wed
into #wed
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
	igrp.pay_date between (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
	and 
	cli.am_customer_num = @V_Client
group by 
	paysht.pay_sheet_id
	,paysht.eor_employee_id
	,igrp.project_id
	,tcg.schedule_occupation_id
	,tcg.union_id
	,isnull(tcg.tk1_val,'')	;


-- ER TAXES
SELECT 
	paysht.eor_employee_id
	,paysht.pay_sheet_id
	,igrp.project_id
	,tax.schedule_occupation_id
	,axu.union_id
	,isnull(tax.tk1_val,'') tk1_val
	,SUM(CASE WHEN taxty.overhead_type = 'FICA' THEN tax.amount ELSE 0 END) fica
	,SUM(CASE WHEN taxty.overhead_type = 'MED' THEN tax.amount ELSE 0 END) medi
	,SUM(CASE WHEN taxty.overhead_type = 'FUI' THEN tax.amount ELSE 0 END) fui
	,SUM(CASE WHEN taxty.overhead_type = 'SUI' THEN tax.amount ELSE 0 END)sui
	,SUM(CASE WHEN taxty.overhead_type = 'OTHER' or taxty.overhead_type = 'SDI' THEN tax.amount ELSE 0 END) other
into #tax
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
	capspay.tc_timecard_billing_tax tax
		on hed.timecard_header_id = tax.timecard_header_id 
		and tax.is_deleted = 0
inner JOIN
	capspay.pr_tax_type taxty
		on tax.tax_type_id = taxty.tax_type_id
inner join 
	capspay.cl_client cli
		on igrp.client_id = cli.client_id
inner join 
	capspay.ax_union_local axu
		on hed.union_local_id = axu.union_local_id
WHERE 
	igrp.pay_date between (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
	and 
	cli.am_customer_num = @V_Client
GROUP BY 
	paysht.eor_employee_id
	,paysht.pay_sheet_id
	,igrp.project_id
	,tax.schedule_occupation_id
	,axu.union_id
	,isnull(tax.tk1_val,'')	;


-- PH&amp;W and Training
SELECT 
	paysht.eor_employee_id
	,paysht.pay_sheet_id
	,igrp.project_id
	,tcf.schedule_occupation_id
	,axu.union_id
	,isnull(tcf.tk1_val,'') tk1_val
	,isnull(SUM(CASE 
		WHEN fty.fringe_type like 'PH&amp;W%' or fty.fringe_sub_type like 'training%'
		THEN tcf.fringe_amount
		ELSE 0 END),0) phw
into #phw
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
	capspay.tc_fringe tcf
		on hed.timecard_header_id = tcf.timecard_header_id 
		and tcf.is_deleted = 0
inner join
	capspay.fr_fringe_line fln
		on tcf.fr_fringe_line_id = fln.fr_fringe_line_id AND fln.Is_Info_Only=0
inner join 
	capspay.fr_fringe_type fty
		on fln.fr_fringe_type_id = fty.fr_fringe_type_id
inner join 
	capspay.cl_client cli
		on igrp.client_id = cli.client_id
inner join 
	capspay.ax_union_local axu
		on hed.union_local_id = axu.union_local_id
WHERE 
	igrp.pay_date between (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
	and 
	cli.am_customer_num = @V_Client
GROUP BY 
	paysht.eor_employee_id
	,paysht.pay_sheet_id
	,igrp.project_id
	,tcf.schedule_occupation_id
	,axu.union_id
	,isnull(tcf.tk1_val,'')	;


-- WC
SELECT 
	paysht.eor_employee_id
	,paysht.pay_sheet_id
	,igrp.project_id
	,wc.schedule_occupation_id
	,axu.union_id
	,isnull(wc.tk1_val,'') tk1_val
	,SUM(wc.amount) wc
into #wc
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
	capspay.tc_timecard_billing_workers_comp wc
		on hed.timecard_header_id = wc.timecard_header_id 
		and wc.is_deleted = 0
inner join 
	capspay.ax_union_local axu
		on hed.union_local_id = axu.union_local_id
inner join 
	capspay.cl_client cli
		on igrp.client_id = cli.client_id
WHERE 
	igrp.pay_date between (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
	and 
	cli.am_customer_num = @V_Client
GROUP BY 
	paysht.eor_employee_id
	,paysht.pay_sheet_id
	,igrp.project_id
	,wc.schedule_occupation_id
	,axu.union_id
	,isnull(wc.tk1_val,'')	;


-- HF
SELECT 
	paysht.eor_employee_id
	,paysht.pay_sheet_id
	,igrp.project_id
	,fee.schedule_occupation_id
	,axu.union_id
	,isnull(fee.tk1_val,'') tk1_val
	,SUM(fee.amount) hf
into #hf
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
	capspay.tc_timecard_billing_fee fee
		on hed.timecard_header_id = fee.timecard_header_id 
		and fee.is_deleted = 0
inner join 
	capspay.ax_union_local axu
		on hed.union_local_id = axu.union_local_id
inner join 
	capspay.cl_client cli
		on igrp.client_id = cli.client_id
WHERE 
	igrp.pay_date between (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
	and 
	cli.am_customer_num = @V_Client
	and
	(fee.Description like 'hand%'
	or
	fee.description like '%post%')
GROUP BY 
	paysht.eor_employee_id
	,paysht.pay_sheet_id
	,igrp.project_id
	,fee.schedule_occupation_id
	,axu.union_id
	,isnull(fee.tk1_val,'')	;


-- ADV
SELECT 
	paysht.eor_employee_id
	,paysht.pay_sheet_id
	,igrp.project_id
	,ded.schedule_occupation_id
	,axu.union_id
	,isnull(ded.tk1_val,'') tk1_val
	,SUM(ded.amount) adv
into #adv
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
	capspay.tc_timecard_billing_deduction ded
		on hed.timecard_header_id = ded.timecard_header_id 
		and ded.is_deleted = 0
inner join
	capspay.pr_deduction_type dedty
		on ded.deduction_type_id = dedty.deduction_type_id
inner join 
	capspay.ax_union_local axu
		on hed.union_local_id = axu.union_local_id
inner join 
	capspay.cl_client cli
		on igrp.client_id = cli.client_id
WHERE 
	igrp.pay_date between (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
	and 
	cli.am_customer_num = @V_Client
	and
	dedty.Description like '%adv%'
GROUP BY 
	paysht.eor_employee_id
	,paysht.pay_sheet_id
	,igrp.project_id
	,ded.schedule_occupation_id
	,axu.union_id
	,isnull(ded.tk1_val,'')	;


-- RATE
SELECT   
	paysht.Eor_Employee_Id
	,paysht.Pay_Sheet_Id
	,igrp.Project_Id
	,tcg.Schedule_Occupation_Id
	,tcg.Union_Id
	,isnull(tcg.tk1_val,'') tk1_val
	,max(tcg.G_Calc_Pay_Rate) rate
into #rate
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
	capspay.Pr_Pay_Type payty
		on tcg.Pay_Type_Id = payty.Pay_Type_Id
inner join 
	capspay.cl_client cli
		on igrp.client_id = cli.client_id
WHERE
	cli.am_customer_num = @V_Client
	and
	payty.Is_taxable = 1 
	and 
	(payty.Is_Regular_Pay = 1 or payty.Is_Overtime_Pay = 1) 
	and 
	payty.Is_Fringeable = 1
group by 
	paysht.Eor_Employee_Id
	,paysht.Pay_Sheet_Id
	,igrp.Project_Id
	,tcg.Schedule_Occupation_Id
	,tcg.Union_Id
	,isnull(tcg.tk1_val,'')	;

-- HOURS
SELECT   
	paysht.Eor_Employee_Id
	,paysht.Pay_Sheet_Id
	,igrp.Project_Id
	,tcg.Schedule_Occupation_Id
	,tcg.Union_Id
	,isnull(tcg.tk1_val,'') tk1_val
	,sum(case 
		when sch.is_exempt_ind = 1 and payty.description not like '%sick%' 
		--then (datediff(d,tcg.work_start_date,tcg.work_end_date)+1)*8
		then tcg.G_Hours*8
		when sch.is_exempt_ind = 0 and payty.description not like '%sick%' 
		then tcg.g_hours 
		else 0 end) hrs
into #hour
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
	capspay.hg_schedule_occupation occ 
		on tcg.schedule_occupation_id = occ.schedule_occupation_id
inner join 
	capspay.hg_schedule sch 
		on occ.schedule_id = sch.schedule_id
inner join 
	capspay.Pr_Pay_Type payty
		on tcg.Pay_Type_Id = payty.Pay_Type_Id
inner join 
	capspay.cl_client cli
		on igrp.client_id = cli.client_id
WHERE
	cli.am_customer_num = @V_Client
	and
	((payty.Is_taxable = 1 
	and 
	(payty.Is_Regular_Pay = 1 or payty.Is_Overtime_Pay = 1) 
	and 
	payty.Is_Fringeable = 1)
	or
	payty.description like '%GUARANTEE%')
group by 
	paysht.Eor_Employee_Id
	,paysht.Pay_Sheet_Id
	,igrp.Project_Id
	,tcg.Schedule_Occupation_Id
	,tcg.Union_Id
	,isnull(tcg.tk1_val,'')	;


-- TEMP FINAL QUERY
select
	paysht.Pay_Date
	,inv.Invoice_Num
	,proj.Proj_Name
	,gr.Tk1_Val
	,concat(emas.last_name,', ',emas.first_name) emp_name
	,concat('xxx-xx-',right(emas.ssn ,4)) ssn
	,occ.Description as job
	,concat(d.wsd,' - ',d.wed) work_dates
	,gr.Union_Id
	,hr.hrs
	,gr.taxable
	,gr.nontax
	,gr.corp
	,isnull(t.fica,0) fica
	,isnull(t.medi,0) medi
	,isnull(t.fui,0) fui
	,isnull(t.sui,0) sui
	,isnull(wc.wc,0) wc
	,isnull(p.phw,0) phw
	,gr.vac
	,gr.hol
	,isnull(a.adv,0) adv
	,isnull(t.other,0) other
	,isnull(h.hf,0) hf
	,r.rate
into #final
from 
	#wages gr
left join 
	#wed d
		on gr.Eor_Employee_Id = d.Eor_Employee_Id
		and gr.Pay_Sheet_Id = d.Pay_Sheet_Id
		and gr.Project_Id = d.Project_Id
		and gr.Schedule_Occupation_Id = d.Schedule_Occupation_Id
		and gr.Union_Id = d.Union_Id
		and gr.tk1_val = d.Tk1_Val
left join 
	#tax t
		on gr.Eor_Employee_Id = t.Eor_Employee_Id
		and gr.Pay_Sheet_Id = t.Pay_Sheet_Id
		and gr.Project_Id = t.Project_Id
		and gr.Schedule_Occupation_Id = t.Schedule_Occupation_Id
		and gr.Union_Id = t.Union_Id
		and gr.tk1_val = t.Tk1_Val
left join 
	#phw p
		on gr.Eor_Employee_Id = p.Eor_Employee_Id
		and gr.Pay_Sheet_Id = p.Pay_Sheet_Id
		and gr.Project_Id = p.Project_Id
		and gr.Schedule_Occupation_Id = p.Schedule_Occupation_Id
		and gr.Union_Id = p.Union_Id
		and gr.tk1_val = p.Tk1_Val
left join 
	#wc wc
		on gr.Eor_Employee_Id = wc.Eor_Employee_Id
		and gr.Pay_Sheet_Id = wc.Pay_Sheet_Id
		and gr.Project_Id = wc.Project_Id
		and gr.Schedule_Occupation_Id = wc.Schedule_Occupation_Id
		and gr.Union_Id = wc.Union_Id
		and gr.tk1_val = wc.Tk1_Val
left join 
	#hf h
		on gr.Eor_Employee_Id = h.Eor_Employee_Id
		and gr.Pay_Sheet_Id = h.Pay_Sheet_Id
		and gr.Project_Id = h.Project_Id
		and gr.Schedule_Occupation_Id = h.Schedule_Occupation_Id
		and gr.Union_Id = h.Union_Id
		and gr.tk1_val = h.Tk1_Val
left join 
	#adv a
		on gr.Eor_Employee_Id = a.Eor_Employee_Id
		and gr.Pay_Sheet_Id = a.Pay_Sheet_Id
		and gr.Project_Id = a.Project_Id
		and gr.Schedule_Occupation_Id = a.Schedule_Occupation_Id
		and gr.Union_Id = a.Union_Id
		and gr.tk1_val = a.Tk1_Val
left join 
	#rate r
		on gr.Eor_Employee_Id = r.Eor_Employee_Id
		and gr.Pay_Sheet_Id = r.Pay_Sheet_Id
		and gr.Project_Id = r.Project_Id
		and gr.Schedule_Occupation_Id = r.Schedule_Occupation_Id
		and gr.Union_Id = r.Union_Id
		and gr.tk1_val = r.Tk1_Val
left join 
	#hour hr
		on gr.Eor_Employee_Id = hr.Eor_Employee_Id
		and gr.Pay_Sheet_Id = hr.Pay_Sheet_Id
		and gr.Project_Id = hr.Project_Id
		and gr.Schedule_Occupation_Id = hr.Schedule_Occupation_Id
		and gr.Union_Id = hr.Union_Id
		and gr.tk1_val = hr.Tk1_Val
inner join
	capspay.eo_eor_employee emp
		on gr.eor_employee_id = emp.eor_employee_id 
inner join 
	capspay.eo_eor_employee_master emas
		on emp.eor_employee_master_id = emas.eor_employee_master_id 
inner join 
	capspay.cl_project proj
		on gr.project_id = proj.project_id
inner join
	capspay.hg_schedule_occupation occ 
		on gr.schedule_occupation_id = occ.schedule_occupation_id
inner join 
	capspay.ps_pay_sheet paysht
		on gr.pay_sheet_id = paysht.pay_sheet_id
inner join 
	capspay.pr_invoice inv
		on paysht.Invoice_Group_Id = inv.Invoice_group_Id	;


-- FINAL QUERY
select
	Pay_Date as 'Invoice Date'
	,Invoice_Num as 'Invoice Number'
	,Proj_Name as 'Project Name'
	,Tk1_Val as 'Cost Code'
	,emp_name as 'Employee Name'
	,SSN
	,job as 'Job Description'
	,work_dates as 'Work Dates'
	,isnull(hrs,0) as 'Hours Worked'
	,Union_Id as 'Union'
	,taxable as 'Taxable Gross'
	,nontax as 'Non Taxable Gross'
	,Corp
	,FICA
	,medi as MED
	,FUI
	,SUI
	,WC
	,PHW
	,Vac
	,Hol
	,Adv
	,Other	
	,HF as Fee
	,(taxable + nontax + corp + fica + medi + fui + sui + wc + phw + vac + hol + adv + other + hf) Total
	,isnull(Rate,0) as Rate
from 
	#final
order by
	emp_name 
	,ssn
	,proj_name 
	,pay_date 
	,invoice_num
	,job 
	,work_dates
	,union_id	
	
create table #temp(startdate date, enddate date, rep_name varchar(100))
insert into #temp values( Case when @P_Start_Date is null then @V_Start else @P_Start_Date end ,
					      Case when @P_End_Date is null then @V_End else @P_End_Date end, 'Prod02 FringeRecap Report')
select * from #temp;

-- DROP TEMP TABLES
IF OBJECT_ID('tempdb..#wages') IS NOT NULL
DROP TABLE #wages
IF OBJECT_ID('tempdb..#wed') IS NOT NULL
DROP TABLE #wed
IF OBJECT_ID('tempdb..#tax') IS NOT NULL
DROP TABLE #tax
IF OBJECT_ID('tempdb..#phw') IS NOT NULL
DROP TABLE #phw
IF OBJECT_ID('tempdb..#wc') IS NOT NULL
DROP TABLE #wc
IF OBJECT_ID('tempdb..#hf') IS NOT NULL
DROP TABLE #hf
IF OBJECT_ID('tempdb..#adv') IS NOT NULL
DROP TABLE #adv
IF OBJECT_ID('tempdb..#final') IS NOT NULL
DROP TABLE #final
IF OBJECT_ID('tempdb..#rate') IS NOT NULL
DROP TABLE #rate
IF OBJECT_ID('tempdb..#hour') IS NOT NULL
DROP TABLE #hour

End;


      