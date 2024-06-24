SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
Create Procedure [fmsplus].[fms_rp_bigb03_fringe_recap_rpt]
@P_Start_Date datetime,
@P_End_Date datetime,
@P_Client Varchar(100)
As
Begin
-- No Lock
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED; 
-- Declaring start and end date variables
DECLARE @V_Start DATE ;
DECLARE @V_End DATE ;
DECLARE @V_Client varchar(100)
SET @V_Start = DATEADD(wk, -2, DATEADD(DAY, 6-DATEPART(WEEKDAY, GETDATE()), DATEDIFF(dd, 0, GETDATE()))) ;
SET @V_End = DATEADD(wk,DATEDIFF(wk,0,getdate()),3) ;
SET @V_Client = 'BIGB03'

--Droping Temp Tabels 
IF OBJECT_ID('tempdb..#temp') IS NOT NULL
DROP TABLE #temp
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

-- WAGES
select  
	zz.eor_employee_id
	,zz.schedule_occupation_id
	,zz.union_local_id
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
	,tcg.schedule_occupation_id
	,tcg.union_local_id
	,sum(case when tcg.is_taxable = 1 and paysht.employee_type_id <> 2 and payty.is_vacation = 0 and payty.is_holiday = 0 then tcg.g_gross else 0 end) tax
	,sum(case when tcg.is_taxable = 0 and paysht.employee_type_id <> 2 and payty.is_vacation = 0 and payty.is_holiday = 0 then tcg.g_gross else 0 end) non
	,sum(case when paysht.employee_type_id = 2 and payty.is_vacation = 0 and payty.is_holiday = 0 then tcg.g_gross else 0 end) corp
	,sum(case when payty.is_vacation = 1 and payty.is_holiday = 0 then tcg.g_gross else 0 end) vac
	,sum(case when payty.is_vacation = 0 and payty.is_holiday = 1 then tcg.g_gross else 0 end) hol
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
	cli.am_customer_num = (Case when @P_Client is null then @V_Client else @P_Client end) 
group by 
	paysht.eor_employee_id 
	,tcg.schedule_occupation_id
	,tcg.union_local_id

union all 

select
	paysht.eor_employee_id 
	,tce.schedule_occupation_id
	,hed.union_local_id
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
	capspay.pr_pay_type payty
		on tce.pay_type_id = payty.pay_type_id
where 
	igrp.pay_date between (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
	and 
	cli.am_customer_num = (Case when @P_Client is null then @V_Client else @P_Client end) 
group by 
	paysht.eor_employee_id 
	,tce.schedule_occupation_id
	,hed.union_local_id

union all 

select
	paysht.eor_employee_id 
	,tco.schedule_occupation_id
	,hed.union_local_id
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
	capspay.pr_pay_type payty
		on tco.pay_type_id = payty.pay_type_id
where 
	igrp.pay_date between (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
	and 
	cli.am_customer_num = (Case when @P_Client is null then @V_Client else @P_Client end) 
group by 
	paysht.eor_employee_id 
	,tco.schedule_occupation_id
	,hed.union_local_id
) zz
group by 
	zz.eor_employee_id
	,zz.schedule_occupation_id
	,zz.union_local_id	;


-- WORK DATES
SELECT distinct
	paysht.eor_employee_id
	,tcg.schedule_occupation_id
	,tcg.union_local_id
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
	cli.am_customer_num = (Case when @P_Client is null then @V_Client else @P_Client end) 
group by 
	paysht.eor_employee_id
	,tcg.schedule_occupation_id
	,tcg.union_local_id	;


-- ER TAXES
SELECT 
	paysht.eor_employee_id
	,tax.schedule_occupation_id
	,hed.union_local_id
	,SUM(CASE WHEN taxty.overhead_type = 'FICA' THEN tax.amount ELSE 0 END) fica
	,SUM(CASE WHEN taxty.overhead_type = 'MED' THEN tax.amount ELSE 0 END) medi
	,SUM(CASE WHEN taxty.tax_type = '00-000-0000-ER_FUTA-000' THEN tax.amount ELSE 0 END) onlyfui
	,SUM(CASE WHEN taxty.tax_type = '00-000-0000-ER_FUTA-SUP' THEN tax.amount ELSE 0 END) supfui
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
WHERE 
	igrp.pay_date between (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
	and 
	cli.am_customer_num = (Case when @P_Client is null then @V_Client else @P_Client end) 
GROUP BY 
	paysht.eor_employee_id
	,tax.schedule_occupation_id
	,hed.union_local_id	;


-- PH&amp;W and Training
SELECT 
	paysht.eor_employee_id
	,tcf.schedule_occupation_id
	,hed.union_local_id
	,isnull(SUM(CASE 
		WHEN fty.Lia_Gl_Acct in ('2640-00-00','2650-00-00')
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
WHERE 
	igrp.pay_date between (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
	and 
	cli.am_customer_num = (Case when @P_Client is null then @V_Client else @P_Client end) 
GROUP BY 
	paysht.eor_employee_id
	,tcf.schedule_occupation_id
	,hed.union_local_id	;


-- WC
SELECT 
	paysht.eor_employee_id
	,wc.schedule_occupation_id
	,hed.union_local_id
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
	capspay.cl_client cli
		on igrp.client_id = cli.client_id
WHERE 
	igrp.pay_date between (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
	and 
	cli.am_customer_num = (Case when @P_Client is null then @V_Client else @P_Client end) 
GROUP BY 
	paysht.eor_employee_id
	,wc.schedule_occupation_id
	,hed.union_local_id	;


-- HF
SELECT 
	paysht.eor_employee_id
	,fee.schedule_occupation_id
	,hed.union_local_id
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
	capspay.cl_client cli
		on igrp.client_id = cli.client_id
WHERE 
	igrp.pay_date between (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
	and 
	cli.am_customer_num = (Case when @P_Client is null then @V_Client else @P_Client end) 
	and
	(fee.Description like 'hand%'
	or
	fee.description like '%post%')
GROUP BY 
	paysht.eor_employee_id
	,fee.schedule_occupation_id
	,hed.union_local_id	;


-- ADV
SELECT 
	paysht.eor_employee_id
	,ded.schedule_occupation_id
	,hed.union_local_id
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
	capspay.cl_client cli
		on igrp.client_id = cli.client_id
WHERE 
	igrp.pay_date between (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
	and 
	cli.am_customer_num = (Case when @P_Client is null then @V_Client else @P_Client end) 
	and
	dedty.Description like '%adv%'
GROUP BY 
	paysht.eor_employee_id
	,ded.schedule_occupation_id
	,hed.union_local_id	;


-- TEMP FINAL QUERY
select
	concat(emas.last_name,', ',emas.first_name) emp_name
	,concat('xxx-xx-',right(emas.ssn ,4)) SSN
	,occ.Occ_Code 
	,occ.Description as job
	,concat(convert(varchar,d.wsd,101),' - ',convert(varchar,d.wed,101)) work_dates
	,axu.Union_Id
	,gr.taxable
	,gr.nontax
	,gr.corp
	,isnull(t.fica,0) fica
	,isnull(t.medi,0) medi
	,isnull(t.onlyfui,0) fui
	,isnull(t.supfui,0) supfui
	,isnull(t.sui,0) sui
	,isnull(wc.wc,0) wc
	,isnull(p.phw,0) phw
	,gr.vac
	,gr.hol
	,isnull(a.adv,0) adv
	,isnull(t.other,0) other
	,isnull(h.hf,0) hf
into #final
from 
	#wages gr
left join 
	#wed d
		on gr.Eor_Employee_Id = d.Eor_Employee_Id
		and gr.Schedule_Occupation_Id = d.Schedule_Occupation_Id
		and gr.Union_Local_Id = d.Union_Local_Id
left join 
	#tax t
		on gr.Eor_Employee_Id = t.Eor_Employee_Id
		and gr.Schedule_Occupation_Id = t.Schedule_Occupation_Id
		and gr.Union_Local_Id = t.Union_Local_Id
left join 
	#phw p
		on gr.Eor_Employee_Id = p.Eor_Employee_Id
		and gr.Schedule_Occupation_Id = p.Schedule_Occupation_Id
		and gr.Union_Local_Id = p.Union_Local_Id
left join 
	#wc wc
		on gr.Eor_Employee_Id = wc.Eor_Employee_Id
		and gr.Schedule_Occupation_Id = wc.Schedule_Occupation_Id
		and gr.Union_Local_Id = wc.Union_Local_Id
left join 
	#hf h
		on gr.Eor_Employee_Id = h.Eor_Employee_Id
		and gr.Schedule_Occupation_Id = h.Schedule_Occupation_Id
		and gr.Union_Local_Id = h.Union_Local_Id
left join 
	#adv a
		on gr.Eor_Employee_Id = a.Eor_Employee_Id
		and gr.Schedule_Occupation_Id = a.Schedule_Occupation_Id
		and gr.Union_Local_Id = a.Union_Local_Id
inner join
	capspay.eo_eor_employee emp
		on gr.eor_employee_id = emp.eor_employee_id 
inner join 
	capspay.eo_eor_employee_master emas
		on emp.eor_employee_master_id = emas.eor_employee_master_id 
inner join
	capspay.hg_schedule_occupation occ 
		on gr.schedule_occupation_id = occ.schedule_occupation_id
inner join 
	capspay.ax_union_local axu
		on gr.union_local_id = axu.union_local_id	;


-- FINAL QUERY
select
	(Case when @P_Client is null then @V_Client else @P_Client end)  as 'Client'
	,emp_name as 'Employee Name'
	,SSN
	,Occ_Code
	,job as 'Title'
	,work_dates as 'Work Dates'
	,Union_Id as 'Union'
	,taxable as 'Taxable'
	,nontax as 'Non-Taxable'
	,Corp
	,FICA
	,medi as MED
	,FUI
	,SupFUI
	,SUI
	,WC
	,PHW
	,Vac
	,Hol
	,Adv
	,Other	
	,HF as 'Hand Fee'
	,(taxable + nontax + corp + fica + medi + fui + supfui + sui + wc + phw + vac + hol + adv + other + hf) Total
from 
	#final
order by
	emp_name 
	,ssn
	,job 
	,work_dates
	,union_id;	
create table #temp(startdate date, enddate date, clientname varchar(100), rep_name varchar(100))
insert into #temp values(Case when @P_Start_Date is null then @V_Start else @P_Start_Date end ,
						 Case when @P_End_Date is null then @V_End else @P_End_Date end, 
						 Case when @P_Client is null then @V_Client else @P_Client end,
						 'BIGB03 Fringe Recap Report')
select * from #temp

--Droping Temp Tabels 
IF OBJECT_ID('tempdb..#temp') IS NOT NULL
DROP TABLE #temp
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

End