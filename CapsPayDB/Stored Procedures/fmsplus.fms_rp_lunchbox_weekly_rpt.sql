SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
Create Procedure [fmsplus].[fms_rp_lunchbox_weekly_rpt]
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
DECLARE @V_Client varchar(10)
SET @V_Start = '2019-06-01' ;
SET @V_End = getdate() ;
SET @V_Client = 'LUNB01'


-- Drop Temp Tables
IF OBJECT_ID('tempdb..#temp') IS NOT NULL
		DROP TABLE #temp
IF OBJECT_ID('tempdb..#tax') IS NOT NULL
        DROP TABLE #tax;
IF OBJECT_ID('tempdb..#wc') IS NOT NULL
        DROP TABLE #wc;
IF OBJECT_ID('tempdb..#phw') IS NOT NULL
        DROP TABLE #phw;
IF OBJECT_ID('tempdb..#hf') IS NOT NULL
        DROP TABLE #hf;
IF OBJECT_ID('tempdb..#adv') IS NOT NULL
        DROP TABLE #adv;


-- ER TAXES
SELECT 
	paysht.eor_employee_id
	,tax.schedule_occupation_id
	,igrp.Project_Id
	,igrp.Invoice_Group_Id
	,SUM(CASE WHEN taxty.overhead_type = 'FICA' THEN tax.amount ELSE 0 END) fica
	,SUM(CASE WHEN taxty.overhead_type = 'MED' THEN tax.amount ELSE 0 END) medi
	,SUM(CASE WHEN taxty.overhead_type = 'FUI' THEN tax.amount ELSE 0 END) fui
	,SUM(CASE WHEN taxty.overhead_type = 'SUI' THEN tax.amount ELSE 0 END) sui
	,SUM(CASE WHEN taxty.overhead_type = 'SDI' THEN tax.amount ELSE 0 END) sdi
	,SUM(CASE WHEN taxty.overhead_type = 'OTHER' THEN tax.amount ELSE 0 END) other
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
	cli.am_customer_num = (Case when @p_Client is null then @V_Client else @p_client end)
GROUP BY 
	paysht.eor_employee_id
	,tax.schedule_occupation_id
	,igrp.Project_Id
	,igrp.Invoice_Group_Id	;


-- WC
SELECT 
	paysht.eor_employee_id
	,wc.schedule_occupation_id
	,igrp.Project_Id
	,igrp.Invoice_Group_Id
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
	cli.am_customer_num = (Case when @p_Client is null then @V_Client else @p_client end)
GROUP BY 
	paysht.eor_employee_id
	,wc.schedule_occupation_id
	,igrp.Project_Id
	,igrp.Invoice_Group_Id	;


-- PH&amp;W and Training
SELECT 
	paysht.eor_employee_id
	,tcf.schedule_occupation_id
	,igrp.Project_Id
	,igrp.Invoice_Group_Id
	,isnull(SUM(CASE WHEN fty.Fringe_Sub_Type = 'CSATF' or fty.Fringe_Sub_Type like '%IAP%'		-- provided and determined by client (health &amp; welfare only)
		or fty.Fringe_Sub_Type like '%AHP%' or fty.Fringe_Sub_Type like '%RHP%'
		THEN tcf.fringe_amount ELSE 0 END),0) hw
	,isnull(SUM(CASE WHEN fty.Fringe_Sub_Type <> 'CSATF' and fty.Fringe_Sub_Type not like '%IAP%' -- provided and determined by client (pension only)
			and fty.Fringe_Sub_Type not like '%AHP%' and fty.Fringe_Sub_Type not like '%RHP%'
			THEN tcf.fringe_amount ELSE 0 END),0) p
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
	cli.am_customer_num = (Case when @p_Client is null then @V_Client else @p_client end)
	and 
	fty.Fr_Fringe_Type_Id in 
				(
				select distinct ft.Fr_Fringe_Type_Id
				-- select distinct cli.Am_Customer_Num,cli.Client_Name,con.Contract_Name,fr.Fringe_Code,ft.Fr_Fringe_Type_Id,ft.Fringe_Type,ft.Fringe_Sub_Type,ft.Description
				from capspay.Cl_Client cli
				inner join 
					capspay.Cl_Client_Contract cc on cli.Client_Id = cc.Client_Id and cc.Is_Deleted = 0
				inner join 
					capspay.Hg_Contract con on cc.Contract_Id = con.Contract_Id and con.Is_Deleted = 0
				inner join 
					capspay.Fr_Fringe_Rule_Assignment fa on con.Contract_Id = fa.Contract_Id and fa.Is_Deleted = 0
				inner join 
					capspay.Fr_Fringe_Line fl on fl.Fr_Fringe_Rule_Id = fa.Fr_Fringe_Rule_Id and fl.Is_Deleted = 0
				inner join 
					capspay.Fr_Fringe_Rule fr on fl.Fr_Fringe_Rule_Id = fr.Fr_Fringe_Rule_Id
						and fa.Fr_Fringe_Rule_Id = fr.Fr_Fringe_Rule_Id and fr.Is_Deleted = 0
				inner join 
					capspay.Fr_Fringe_Type ft on fl.Fr_Fringe_Type_Id = ft.Fr_Fringe_Type_Id and ft.Is_Deleted = 0
				where cli.Am_Customer_Num = 'lunb01' and ft.Lia_Gl_Acct in ('2640-00-00','2650-00-00') -- per union contribution, these GL Types are the only ones used for PHW
				--order by ft.Fringe_Type,ft.Fringe_Sub_Type,ft.Description
				)
GROUP BY 
	paysht.eor_employee_id
	,tcf.schedule_occupation_id
	,igrp.Project_Id
	,igrp.Invoice_Group_Id	;


-- HF
SELECT 
	paysht.eor_employee_id
	,fee.schedule_occupation_id
	,igrp.Project_Id
	,igrp.Invoice_Group_Id
	,SUM(case when fee.Description like 'hand%' then fee.amount else 0 end) hf
	,SUM(case when fee.Description like 'post%' then fee.amount else 0 end) postage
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
	cli.am_customer_num = (Case when @p_Client is null then @V_Client else @p_client end)
	and
	(fee.Description like 'hand%'
	or
	fee.description like '%post%')
GROUP BY 
	paysht.eor_employee_id
	,fee.schedule_occupation_id
	,igrp.Project_Id
	,igrp.Invoice_Group_Id	;


-- ADV
SELECT 
	paysht.eor_employee_id
	,ded.schedule_occupation_id
	,igrp.Project_Id
	,igrp.Invoice_Group_Id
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
	cli.am_customer_num = (Case when @p_Client is null then @V_Client else @p_client end)
	and
	dedty.Description like '%adv%'
GROUP BY 
	paysht.eor_employee_id
	,ded.schedule_occupation_id
	,igrp.Project_Id
	,igrp.Invoice_Group_Id	;


-- WAGES/Final Query
select  
	inv.Invoice_Num
	,ig.Pay_Date as Inv_Date
	,ps.Pay_Date as Check_Date
	,proj.Proj_Name
	,cli.Client_Name
	,concat('xxx-xx-',right(emas.ssn ,4)) SSN
	,emas.Last_Name
	,emas.First_Name
	,case when corp.Fed_Id is null or corp.Fed_Id = '' then ''
		else concat('xxx-xx-',right(isnull(corp.Fed_Id,''),4)) 
		end as FEIN
	,isnull(corp.corp_name,'') Corp_Name
	,occ.Description as Occupation
	,occ.Wcomp_Type_Code as Pay_Type
	,sum(zz.hr) Hours_Worked
	,sum(zz.tax) Taxable_Wages
	,sum(zz.corp) Corp_Wages
	,sum(zz.non) Nontax_Wages
	,isnull(t.FICA,0) FICA
	,isnull(t.MEDI,0) MEDI
	,isnull(t.FUI,0) FUI
	,isnull(t.SUI,0) SUI
	,isnull(t.SDI,0) SDI
	,isnull(t.other,0) Other_Tax
	,(isnull(t.FICA,0) +isnull(t.MEDI,0) +isnull(t.FUI,0) +isnull(t.SUI,0) +isnull(t.SDI,0) +isnull(t.other,0) +isnull(wc.wc,0)) Total_Tax_Charge
	,isnull(wc.wc,0) Workers_Comp
	,isnull(p.P,0) Pension_Charge
	,isnull(p.hw,0) HW_Charge
	,sum(zz.vac) VACPAY
	,sum(zz.hol) HPNPEN
	,isnull(a.adv,0)  Advance
	,isnull(hf.HF,0) HF 
	,isnull(hf.Postage,0) Postage
from
(
select
	paysht.eor_employee_id 
	,tcg.schedule_occupation_id
	,igrp.Project_Id
	,igrp.Invoice_Group_Id
	,paysht.Pay_Sheet_Id
	,sum(case when tcg.is_taxable = 1 and paysht.employee_type_id <> 2 and payty.is_vacation = 0 and payty.is_holiday = 0 then tcg.g_gross else 0 end) tax
	,sum(case when tcg.is_taxable = 0 and payty.is_vacation = 0 and payty.is_holiday = 0 then tcg.g_gross else 0 end) non
	,sum(case when tcg.is_taxable = 1 and  paysht.employee_type_id = 2 and payty.is_vacation = 0 and payty.is_holiday = 0 then tcg.g_gross else 0 end) corp
	,sum(case when payty.is_vacation = 1 and payty.is_holiday = 0 then tcg.g_gross else 0 end) vac
	,sum(case when payty.is_vacation = 0 and payty.is_holiday = 1 then tcg.g_gross else 0 end) hol
	,sum(case when sch.is_exempt_ind = 1 and payty.is_worked_hours = 1 then tcg.G_Hours*8
			when sch.is_exempt_ind = 0 and payty.is_worked_hours = 1 then tcg.G_Hours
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
	capspay.hg_schedule_occupation occ 
		on tcg.schedule_occupation_id = occ.schedule_occupation_id
inner join 
	capspay.hg_schedule sch 
		on occ.schedule_id = sch.schedule_id	
inner join 
	capspay.cl_client cli
		on igrp.client_id = cli.client_id
inner join 
	capspay.pr_pay_type payty
		on tcg.pay_type_id = payty.pay_type_id
where 
	igrp.pay_date between (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
	and 
	cli.am_customer_num = (Case when @p_Client is null then @V_Client else @p_client end)
group by 
	paysht.eor_employee_id 
	,tcg.schedule_occupation_id
	,igrp.Project_Id
	,igrp.Invoice_Group_Id
	,paysht.Pay_Sheet_Id

union all 

select
	paysht.eor_employee_id 
	,tce.schedule_occupation_id
	,igrp.Project_Id
	,igrp.Invoice_Group_Id
	,paysht.Pay_Sheet_Id
	,sum(case when tce.is_taxable = 1 and paysht.employee_type_id <> 2 and payty.is_vacation = 0 and payty.is_holiday = 0 then tce.expense_amount else 0 end) tax
	,sum(case when tce.is_taxable = 0 and payty.is_vacation = 0 and payty.is_holiday = 0 then tce.expense_amount else 0 end) non
	,sum(case when tce.is_taxable = 1 and paysht.employee_type_id = 2 and payty.is_vacation = 0 and payty.is_holiday = 0 then tce.expense_amount else 0 end) corp
	,sum(case when payty.is_vacation = 1 and payty.is_holiday = 0 then tce.expense_amount else 0 end) vac
	,sum(case when payty.is_vacation = 0 and payty.is_holiday = 1 then tce.expense_amount else 0 end) hol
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
	capspay.cl_client cli
		on igrp.client_id = cli.client_id
inner join 
	capspay.pr_pay_type payty
		on tce.pay_type_id = payty.pay_type_id
where 
	igrp.pay_date between (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
	and 
	cli.am_customer_num = (Case when @p_Client is null then @V_Client else @p_client end)
group by 
	paysht.eor_employee_id 
	,tce.schedule_occupation_id
	,igrp.Project_Id
	,igrp.Invoice_Group_Id
	,paysht.Pay_Sheet_Id

union all 

select
	paysht.eor_employee_id 
	,tco.schedule_occupation_id
	,igrp.Project_Id
	,igrp.Invoice_Group_Id
	,paysht.Pay_Sheet_Id
	,sum(case when tco.is_taxable = 1 and paysht.employee_type_id <> 2 and payty.is_vacation = 0 and payty.is_holiday = 0 then tco.other_pay_total_gross else 0 end) tax
	,sum(case when tco.is_taxable = 0 and payty.is_vacation = 0 and payty.is_holiday = 0 then tco.other_pay_total_gross else 0 end) non
	,sum(case when tco.is_taxable = 1 and paysht.employee_type_id = 2 and payty.is_vacation = 0 and payty.is_holiday = 0 then tco.other_pay_total_gross else 0 end) corp
	,sum(case when payty.is_vacation = 1 and payty.is_holiday = 0 then tco.other_pay_total_gross else 0 end) vac
	,sum(case when payty.is_vacation = 0 and payty.is_holiday = 1 then tco.other_pay_total_gross else 0 end) hol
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
	cli.am_customer_num = (Case when @p_Client is null then @V_Client else @p_client end)
group by 
	paysht.eor_employee_id 
	,tco.schedule_occupation_id
	,igrp.Project_Id
	,igrp.Invoice_Group_Id
	,paysht.Pay_Sheet_Id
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
inner join
	capspay.hg_schedule_occupation occ 
		on zz.schedule_occupation_id = occ.Schedule_Occupation_Id
inner join 
	capspay.Ps_Pay_Sheet ps
		on zz.Pay_Sheet_Id = ps.Pay_Sheet_Id
inner join 
	capspay.Pr_Invoice_Group ig
		on zz.Invoice_Group_Id = ig.Invoice_Group_Id
inner join 
	capspay.Pr_Invoice inv
		on zz.Invoice_Group_Id = inv.Invoice_Group_Id
inner join 
	capspay.Cl_Project proj
		on zz.Project_Id = proj.Project_Id
inner join 
	capspay.Cl_Client cli
		on proj.Client_Id = cli.Client_Id
left join 
	#tax t
		on zz.Eor_Employee_Id = t.Eor_Employee_Id
		and zz.Schedule_Occupation_Id = t.Schedule_Occupation_Id
		and zz.Project_Id = t.Project_Id
		and zz.Invoice_Group_Id = t.Invoice_Group_Id
left join 
	#wc wc
		on zz.Eor_Employee_Id = wc.Eor_Employee_Id
		and zz.Schedule_Occupation_Id = wc.Schedule_Occupation_Id
		and zz.Project_Id = wc.Project_Id
		and zz.Invoice_Group_Id = wc.Invoice_Group_Id
left join 
	#phw p
		on zz.Eor_Employee_Id = p.Eor_Employee_Id
		and zz.Schedule_Occupation_Id = p.Schedule_Occupation_Id
		and zz.Project_Id = p.Project_Id
		and zz.Invoice_Group_Id = p.Invoice_Group_Id
left join 
	#hf hf
		on zz.Eor_Employee_Id = hf.Eor_Employee_Id
		and zz.Schedule_Occupation_Id = hf.Schedule_Occupation_Id
		and zz.Project_Id = hf.Project_Id
		and zz.Invoice_Group_Id = hf.Invoice_Group_Id
left join 
	#adv a
		on zz.Eor_Employee_Id = a.Eor_Employee_Id
		and zz.Schedule_Occupation_Id = a.Schedule_Occupation_Id
		and zz.Project_Id = a.Project_Id
		and zz.Invoice_Group_Id = a.Invoice_Group_Id
group by
	inv.Invoice_Num
	,ig.Pay_Date 
	,ps.Pay_Date
	,proj.Proj_Name
	,cli.Client_Name
	,concat('xxx-xx-',right(emas.ssn ,4)) 
	,emas.Last_Name
	,emas.First_Name
	,case when corp.Fed_Id is null or corp.Fed_Id = '' then ''
		else concat('xxx-xx-',right(isnull(corp.Fed_Id,''),4)) 
		end
	,isnull(corp.corp_name,'')
	,occ.Description 
	,occ.Wcomp_Type_Code
	,isnull(t.FICA,0) 
	,isnull(t.MEDI,0) 
	,isnull(t.FUI,0) 
	,isnull(t.SUI,0) 
	,isnull(t.SDI,0) 
	,isnull(t.other,0) 
	,(isnull(t.FICA,0) +isnull(t.MEDI,0) +isnull(t.FUI,0) +isnull(t.SUI,0) +isnull(t.SDI,0) +isnull(t.other,0) +isnull(wc.wc,0)) 
	,isnull(wc.wc,0) 
	,isnull(p.P,0) 
	,isnull(p.hw,0) 
	,isnull(a.adv,0)  
	,isnull(hf.HF,0)  
	,isnull(hf.Postage,0) 
order by
	emas.Last_Name
	,emas.First_Name
	,SSN
	,Corp_Name
	,FEIN
	,Inv_Date
	,inv.Invoice_Num
	,Check_Date
	,proj.Proj_Name
	,cli.Client_Name
	,Occupation	;

create table #temp(startdate date, enddate date, clientname varchar(100), rep_name varchar(100))
insert into #temp values(Case when @P_Start_Date is null then @V_Start else @P_Start_Date end ,
						 Case when @P_End_Date is null then @V_End else @P_End_Date end, 
						 Case when @P_Client is null then @V_Client else @P_Client end,
						 'Lunchbox Weekly Report')
select * from #temp

--Droping Temp Tabels 
IF OBJECT_ID('tempdb..#temp') IS NOT NULL
		DROP TABLE #temp
IF OBJECT_ID('tempdb..#tax') IS NOT NULL
        DROP TABLE #tax;
IF OBJECT_ID('tempdb..#wc') IS NOT NULL
        DROP TABLE #wc;
IF OBJECT_ID('tempdb..#phw') IS NOT NULL
        DROP TABLE #phw;
IF OBJECT_ID('tempdb..#hf') IS NOT NULL
        DROP TABLE #hf;
IF OBJECT_ID('tempdb..#adv') IS NOT NULL
        DROP TABLE #adv;

End