SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
Create Procedure [fmsplus].[fms_rp_ny_pfl_quarterly_rpt]
@P_Start_Date datetime,
@P_End_Date datetime
As
Begin
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED; 

DECLARE @V_Start DATE ;
DECLARE @V_End DATE ;
SET @V_Start = DATEADD(qq, DATEDIFF(qq, 0, GETDATE()) - 1, 0) ; -- first of previous month OR beginning of quarter
SET @V_End = DATEADD(dd, -1, DATEADD(qq, DATEDIFF(qq, 0, GETDATE()), 0)) ; -- end of previous month OR end of quarter

--Droping Temp Tabels 
IF OBJECT_ID('tempdb..#temp') IS NOT NULL
DROP TABLE #temp
IF OBJECT_ID('tempdb..#nye') IS NOT NULL
DROP TABLE #nye
IF OBJECT_ID('tempdb..#g') IS NOT NULL
DROP TABLE #g
IF OBJECT_ID('tempdb..#t') IS NOT NULL
DROP TABLE #t

-- Emps paid in NY
select distinct
	paysht.eor_employee_id
into #nye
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
where 
	igrp.pay_date between (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
	and 
	tcg.work_state = 'NY'

union 

select distinct
	paysht.eor_employee_id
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
where 
	igrp.pay_date between (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
	and 
	tce.work_state = 'NY'

union 

select distinct
	paysht.eor_employee_id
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
where 
	igrp.pay_date between (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
	and
	tco.work_state = 'NY'	;


-- Checks with No Taxable Gross
select 
	eor_employee_id 
	,Pay_Sheet_Id
	,sum(gross) gross
into #g
from
(
select
	paysht.eor_employee_id 
	,paysht.Pay_Sheet_Id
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
	capspay.pr_pay_type pty
		on tcg.pay_type_id = pty.pay_type_id
where 
	igrp.pay_date between (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
	and 
	tcg.work_state = 'NY'
	and 
	pty.Is_Taxable = 1
group by 
	paysht.eor_employee_id 
	,paysht.Pay_Sheet_Id

union all 

select
	paysht.eor_employee_id 
	,paysht.Pay_Sheet_Id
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
	capspay.pr_pay_type pty
		on tce.pay_type_id = pty.pay_type_id
where 
	igrp.pay_date between (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
	and 
	tce.work_state = 'NY'
	and 
	pty.Is_Taxable = 1
group by 
	paysht.eor_employee_id 
	,paysht.Pay_Sheet_Id

union all 

select
	paysht.eor_employee_id 
	,paysht.Pay_Sheet_Id 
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
	capspay.pr_pay_type pty
		on tco.pay_type_id = pty.pay_type_id
where 
	igrp.pay_date between (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
	and 
	tco.work_state = 'NY'
	and 
	pty.Is_Taxable = 1
group by 
	paysht.eor_employee_id 
	,paysht.Pay_Sheet_Id
) zz
group by 
	eor_employee_id
	,Pay_Sheet_Id
having
	sum(gross) <> 0	;


-- NY Paid Family Leave
select
	igrp.pay_date
	,paysht.check_number
	,paysht.Pay_Sheet_Id
	,paysht.eor_employee_id
	,sum(tax.Amount) pfl
into #t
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
	capspay.ps_eor_tax tax
		on hed.timecard_header_id = tax.timecard_header_id
		and tax.is_deleted = 0
where 
	igrp.pay_date between (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
	and
	tax.Tax_Type_Id = 13192 -- NY Paid Family Leave
group by 
	igrp.pay_date
	,paysht.check_number
	,paysht.Pay_Sheet_Id
	,paysht.eor_employee_id	;


-- NY PFL Waiver
Select
	eor.corp_code as EOR
	,emas.Last_Name 
	,emas.First_Name 
	,emas.SSN 
	,isnull(t.pfl,0) NY_PFL
	,isnull(convert(varchar,t.pay_date,101),'') Pay_Date
	,isnull(cast(t.check_number as varchar),'') Check_Num
	,case when convert(varchar,opt.effective_date,101) is null then 'N' else 'Y' end as Opt_Out
	,isnull(convert(varchar,opt.effective_date,101),'') as Opt_Out_Eff_Date
	,isnull(opt.notes,'') Opt_Out_Notes
from 
	#nye e
left join 
	capspay.Eo_Eor_Employee_Head_Tax_Opt_Out opt
		on e.Eor_Employee_Id = opt.Eor_Employee_Id
		and opt.Is_Deleted = 0
left join 
	#t t
		on e.eor_employee_id = t.eor_employee_id
inner join
	capspay.eo_eor_employee emp
		on e.eor_employee_id = emp.eor_employee_id 
inner join 
	capspay.eo_eor_employee_master emas
		on emp.eor_employee_master_id = emas.eor_employee_master_id
inner join 
	capspay.aa_eor eor
		on emp.eor_id = eor.eor_id
inner join 
	#g g
		on t.Eor_Employee_Id = g.Eor_Employee_Id
		and t.Pay_Sheet_Id = g.Pay_Sheet_Id
where 
	emp.Employee_Type_Id <> 2 -- no corps
order by 
	eor.corp_code
	,emas.last_name
	,emas.first_name
	,emas.SSN
	,t.pay_date
	,t.check_number	;

create table #temp(startdate date, enddate date, rep_name varchar(100))
insert into #temp values( Case when @P_Start_Date is null then @V_Start else @P_Start_Date end ,
					  Case when @P_End_Date is null then @V_End else @P_End_Date end, 'NY PFL - Quarterly Report')
select * from #temp

--Droping Temp Tabels 
IF OBJECT_ID('tempdb..#temp') IS NOT NULL
DROP TABLE #temp
IF OBJECT_ID('tempdb..#nye') IS NOT NULL
DROP TABLE #nye
IF OBJECT_ID('tempdb..#g') IS NOT NULL
DROP TABLE #g
IF OBJECT_ID('tempdb..#t') IS NOT NULL
DROP TABLE #t

End