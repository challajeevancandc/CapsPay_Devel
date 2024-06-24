SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
Create Procedure [fmsplus].[fms_rp_bmp_hris2_rpt]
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
SET @V_End = DATEADD(wk,DATEDIFF(wk,0,getdate()),5) 	; -- Saturday of current workweek

--------------------------------------------------------------------------------
-- DROP TEMP TABLES
IF OBJECT_ID('tempdb..#temp') IS NOT NULL
        DROP TABLE #temp;
IF OBJECT_ID('tempdb..#d2') IS NOT NULL
        DROP TABLE #d2;
IF OBJECT_ID('tempdb..#ee') IS NOT NULL
        DROP TABLE #ee;
IF OBJECT_ID('tempdb..#vh') IS NOT NULL
        DROP TABLE #vh;
IF OBJECT_ID('tempdb..#tax') IS NOT NULL
        DROP TABLE #tax;
IF OBJECT_ID('tempdb..#adv') IS NOT NULL
        DROP TABLE #adv;
IF OBJECT_ID('tempdb..#hf') IS NOT NULL
        DROP TABLE #hf;
IF OBJECT_ID('tempdb..#phw') IS NOT NULL
        DROP TABLE #phw;
IF OBJECT_ID('tempdb..#wc') IS NOT NULL
        DROP TABLE #wc;
IF OBJECT_ID('tempdb..#w') IS NOT NULL
        DROP TABLE #w;

--------------------------------------------------------------------------------

-- Deductions BROKEN OUT
select 
	paysht.eor_employee_id 
	,paysht.Pay_Sheet_Id
	,sum(case when dty.Deduction_Type like '401%' then ded.Amount else 0 end) as k401
	,sum(case when dty.Deduction_Type like 'm401%' then ded.Amount else 0 end) as m401
	,sum(case when dty.Deduction_Type like '%nqdc%' then ded.Amount else 0 end) as nqdc
	,sum(case when dty.Deduction_Type like '%dent%' then ded.Amount else 0 end) as dent
	,sum(case when dty.Deduction_Type like '%med%' then ded.Amount else 0 end) as med
	,sum(case when dty.Deduction_Type like '%vis%' then ded.Amount else 0 end) as vis
	,sum(case when dty.Deduction_Type like '%can%' then ded.Amount else 0 end) as can
	,sum(case when dty.Deduction_Type like '%adv%' then ded.Amount else 0 end) as adv
	,sum(case when dty.Deduction_Type like '%pen%' then ded.Amount else 0 end) as pen	
	,sum(case when dty.Deduction_Type like '%wire%' then ded.Amount else 0 end) as wire
	,sum(case when dty.Deduction_Type not like '%401%' and dty.Deduction_Type not like '%nqdc%'
				and dty.Deduction_Type not like '%dent%' and dty.Deduction_Type not like '%med%'
				and dty.Deduction_Type not like '%vis%' and dty.Deduction_Type not like '%can%'
				and dty.Deduction_Type not like '%adv%' and dty.Deduction_Type not like '%pen%'
				and dty.Deduction_Type not like '%wire%'
			then ded.Amount else 0 end) as misc
into #d2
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
	capspay.Tc_Timecard_Header hed
		on paysht.Pay_Sheet_Id = hed.Pay_Sheet_Id 
		and hed.Is_Deleted = 0
inner join 
	capspay.Tc_Timecard_Deduction ded
		on hed.Timecard_Header_Id = ded.Timecard_Header_Id
		and ded.Is_Deleted = 0
inner join 
	capspay.Pr_Deduction_Type dty
		on ded.Deduction_Type_Id = dty.Deduction_Type_Id
inner join 
	capspay.cl_client cli
		on igrp.client_id = cli.client_id
where 
	cli.Client_Billing_Pool_Id = '94'
	AND 
	igrp.pay_date between (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
group by 
	paysht.eor_employee_id
	,paysht.Pay_Sheet_Id;


-- EE Taxes BROKEN OUT
select 
	paysht.eor_employee_id 
	,paysht.Pay_Sheet_Id
	,sum(case when tty.Tax_Type = '00-000-0000-FICA-000' then tax.Amount else 0 end) as fica
	,sum(case when tty.Tax_Type = '00-000-0000-FIT-000' then tax.Amount else 0 end) as fit
	,sum(case when tty.Tax_Type = '00-000-0000-MEDI-000' then tax.Amount else 0 end) as medi
	,sum(case when tty.Tax_Type = '00-000-0000-MEDI2-000' then tax.Amount else 0 end) as medi2
	,sum(case when tty.Tax_Type like '%-SIT-%' then tax.Amount else 0 end) as st
	,sum(case when tty.Tax_Type like '%-CITY-%' then tax.Amount else 0 end) as city
	,sum(case when tty.Tax_Type not like '%-SIT-%' and tty.Tax_Type not like '%-CITY-%'
				and tty.Tax_Type not in ('00-000-0000-FICA-000','00-000-0000-FIT-000','00-000-0000-MEDI-000','00-000-0000-MEDI2-000')
			then tax.Amount else 0 end) as oth
into #ee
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
	capspay.Tc_Timecard_Header hed
		on paysht.Pay_Sheet_Id = hed.Pay_Sheet_Id 
		and hed.Is_Deleted = 0
inner join 
	capspay.Ps_Eor_Tax tax
		on hed.Timecard_Header_Id = tax.Timecard_Header_Id
		and tax.Is_Deleted = 0
inner join 
	capspay.Pr_Tax_Type tty
		on tax.Tax_Type_Id = tty.Tax_Type_Id
		and tty.Is_Employer = 0
inner join 
	capspay.cl_client cli
		on igrp.client_id = cli.client_id
where 
	cli.Client_Billing_Pool_Id = '94'
	AND 
	igrp.pay_date between (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
group by 
	paysht.eor_employee_id
	,paysht.Pay_Sheet_Id	;


--------------------------------------------------------------------------------------------
-----------------------ER FRINGES------------------------------------------------------------

-- Vac/Hol
select
	paysht.eor_employee_id 
	,paysht.Pay_Sheet_Id
	,sum(case when payty.is_vacation = 1 and payty.is_holiday = 0 then tcg.g_gross else 0 end) vac
	,sum(case when payty.is_vacation = 0 and payty.is_holiday = 1 then tcg.g_gross else 0 end) hol
into #vh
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
	cli.Client_Billing_Pool_Id = '94'
	AND 
	igrp.pay_date between (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
group by 
	paysht.eor_employee_id
	,paysht.Pay_Sheet_Id	;


-- ER TAXES
SELECT 
	paysht.eor_employee_id
	,paysht.Pay_Sheet_Id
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
	cli.Client_Billing_Pool_Id = '94'
	AND 
	igrp.pay_date between (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
GROUP BY 
	paysht.eor_employee_id
	,paysht.Pay_Sheet_Id;


-- PH&amp;W and Training
SELECT 
	paysht.eor_employee_id
	,paysht.Pay_Sheet_Id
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
	cli.Client_Billing_Pool_Id = '94'
	AND 
	igrp.pay_date between (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
GROUP BY 
	paysht.eor_employee_id
	,paysht.Pay_Sheet_Id;


-- WC
SELECT 
	paysht.eor_employee_id
	,paysht.Pay_Sheet_Id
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
	cli.Client_Billing_Pool_Id = '94'
	AND 
	igrp.pay_date between (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
GROUP BY 
	paysht.eor_employee_id
	,paysht.Pay_Sheet_Id;


-- HF
SELECT 
	paysht.eor_employee_id
	,paysht.Pay_Sheet_Id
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
	cli.Client_Billing_Pool_Id = '94'
	AND 
	igrp.pay_date between (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
	and
	(fee.Description like 'hand%'
	or
	fee.description like '%post%')
GROUP BY 
	paysht.eor_employee_id
	,paysht.Pay_Sheet_Id;


-- ADV
SELECT 
	paysht.eor_employee_id
	,paysht.Pay_Sheet_Id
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
	cli.Client_Billing_Pool_Id = '94'
	AND 
	igrp.pay_date between (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
	and
	dedty.Description like '%adv%'
GROUP BY 
	paysht.eor_employee_id
	,paysht.Pay_Sheet_Id;


-- CHECK INFO
SELECT 
	paysht.eor_employee_id
	,paysht.Pay_Sheet_Id
	,paysht.Check_Number
	,cast(DATEADD(wk,DATEDIFF(wk,0,min(tcg.work_start_date)),-1) as date) ws
	,cast(DATEADD(wk,DATEDIFF(wk,0,max(tcg.work_end_date)),5) as date) we
into #w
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
		on hed.Timecard_Header_Id = tcg.Timecard_Header_Id
		and tcg.Is_Deleted = 0
inner join 
	capspay.cl_client cli
		on igrp.client_id = cli.client_id
WHERE 
	cli.Client_Billing_Pool_Id = '94'
	AND 
	igrp.pay_date between (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
GROUP BY 
	paysht.eor_employee_id
	,paysht.Pay_Sheet_Id
	,paysht.Check_Number	;

------------------------------------------------------------------------------------------


-- FINAL
select
	emas.last_name as 'Last Name'
	,emas.first_name as 'First Name'
	,emas.SSN
	,isnull(corp.corp_name,'') 'Corp Name'
	,isnull(corp.fed_id,'') FEIN
	,w.Check_Number
	,w.ws as Period_Start
	,w.we as Period_End
	-----------------------------------------------
	,isnull(ee.fica,0) as 'EE Tax - FICA'
	,isnull(ee.fit,0) as 'EE Tax - FIT'
	,isnull(ee.medi,0) as 'EE Tax - MEDI'
	,isnull(ee.medi2,0) as 'EE Tax - MEDI2'
	,isnull(ee.st,0) as 'EE Tax - State Taxes'
	,isnull(ee.city,0) as 'EE Tax - City Taxes'
	,isnull(ee.oth,0) as 'EE Tax - Other Taxes'
	-----------------------------------------------
	,isnull(d2.k401,0) as 'EE Ded - 401K'
	,isnull(d2.m401,0) as 'EE Ded - Catch-up'
	,isnull(d2.nqdc,0) as 'EE Ded - NQDC'
	,isnull(d2.dent,0) as 'EE Ded - Dent'
	,isnull(d2.med,0) as 'EE Ded - Med'
	,isnull(d2.vis,0) as 'EE Ded - Vis'
	,isnull(d2.can,0) as 'EE Ded - Canada'
	,isnull(d2.adv,0) as 'EE Ded - Advance'
	,isnull(d2.pen,0) as 'EE Ded - Pension'
	,isnull(d2.wire,0) as 'EE Ded - Wire'
	,isnull(d2.misc,0) as 'EE Ded - Misc'
	-----------------------------------------------
	,isnull(tax.fica,0) as 'ER Fringe - FICA'
	,isnull(tax.medi,0) as 'ER Fringe - MEDI'
	,isnull(tax.onlyfui,0) as 'ER Fringe - FUI'
	,isnull(tax.supfui,0) as 'ER Fringe - SuppFUI'
	,isnull(tax.sui,0) as 'ER Fringe - SUI'
	,isnull(tax.other,0) as 'ER Fringe - Other Tax'
	,isnull(vh.hol,0) as 'ER Fringe - Holiday'
	,isnull(vh.vac,0) as 'ER Fringe - Vacation'
	,isnull(adv.adv,0) as 'ER Fringe - Advance'
	,isnull(wc.wc,0) as 'ER Fringe - WC'
	,isnull(phw.phw,0) as 'ER Fringe - PHW'
	,isnull(hf.hf,0) as 'ER Fringe - HF'
from 
(
	SELECT distinct 
		paysht.eor_employee_id
		,paysht.Pay_Sheet_Id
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
		capspay.cl_client cli
			on igrp.client_id = cli.client_id
	WHERE
		cli.Client_Billing_Pool_Id = '94'
		AND 
		igrp.pay_date between (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)

) zz
inner join
	capspay.eo_eor_employee emp
		on zz.eor_employee_id = emp.eor_employee_id 
inner join 
	capspay.eo_eor_employee_master emas
		on emp.eor_employee_master_id = emas.eor_employee_master_id
left join 
	capspay.eo_eor_loan_out_corp corp
		on emp.eor_loan_out_corp_id = corp.eor_loan_out_corp_id
left join 
	#d2 d2
		on zz.Eor_Employee_Id = d2.Eor_Employee_Id
		and zz.Pay_Sheet_Id = d2.Pay_Sheet_Id
left join 
	#ee ee
		on zz.Eor_Employee_Id = ee.Eor_Employee_Id
		and zz.Pay_Sheet_Id = ee.Pay_Sheet_Id
-----------------------------------------------------
left join 
	#vh vh
		on zz.Eor_Employee_Id = vh.Eor_Employee_Id
		and zz.Pay_Sheet_Id = vh.Pay_Sheet_Id
left join 
	#tax tax
		on zz.Eor_Employee_Id = tax.Eor_Employee_Id
		and zz.Pay_Sheet_Id = tax.Pay_Sheet_Id
left join 
	#phw phw
		on zz.Eor_Employee_Id = phw.Eor_Employee_Id
		and zz.Pay_Sheet_Id = phw.Pay_Sheet_Id
left join 
	#wc wc
		on zz.Eor_Employee_Id = wc.Eor_Employee_Id
		and zz.Pay_Sheet_Id = wc.Pay_Sheet_Id
left join 
	#hf hf
		on zz.Eor_Employee_Id = hf.Eor_Employee_Id
		and zz.Pay_Sheet_Id = hf.Pay_Sheet_Id
left join 
	#adv adv
		on zz.Eor_Employee_Id = adv.Eor_Employee_Id
		and zz.Pay_Sheet_Id = adv.Pay_Sheet_Id
left join 
	#w w
		on zz.Eor_Employee_Id = w.Eor_Employee_Id
		and zz.Pay_Sheet_Id = w.Pay_Sheet_Id
order by 
	emas.Last_Name
	,emas.First_Name
	,emas.SSN
	,isnull(corp.corp_name,'')
	,isnull(corp.fed_id,'')
	,w.Check_Number	;
create table #temp(startdate date, enddate date, rep_name varchar(100))
insert into #temp values( Case when @P_Start_Date is null then @V_Start else @P_Start_Date end ,
					  Case when @P_End_Date is null then @V_End else @P_End_Date end, 'BMP-HRIS2 Report')
select * from #temp

	-- DROP TEMP TABLES
IF OBJECT_ID('tempdb..#temp') IS NOT NULL
        DROP TABLE #temp;
IF OBJECT_ID('tempdb..#d2') IS NOT NULL
        DROP TABLE #d2;
IF OBJECT_ID('tempdb..#ee') IS NOT NULL
        DROP TABLE #ee;
IF OBJECT_ID('tempdb..#vh') IS NOT NULL
        DROP TABLE #vh;
IF OBJECT_ID('tempdb..#tax') IS NOT NULL
        DROP TABLE #tax;
IF OBJECT_ID('tempdb..#adv') IS NOT NULL
        DROP TABLE #adv;
IF OBJECT_ID('tempdb..#hf') IS NOT NULL
        DROP TABLE #hf;
IF OBJECT_ID('tempdb..#phw') IS NOT NULL
        DROP TABLE #phw;
IF OBJECT_ID('tempdb..#wc') IS NOT NULL
        DROP TABLE #wc;
IF OBJECT_ID('tempdb..#w') IS NOT NULL
        DROP TABLE #w;
End