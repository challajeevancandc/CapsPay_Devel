SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
Create Procedure [fmsplus].[fms_rp_sharp_weekly_rpt]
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
DECLARE @V_Client varchar(10)	;
SET @V_Start = '2019-01-01'	;
SET @V_End = DATEADD(wk,DATEDIFF(wk,0,getdate()),5)  ; -- ending saturday of this pay week
SET @V_Client = 'SHRP01'	;

--Droping Temp Tabels 
IF OBJECT_ID('tempdb..#temp') IS NOT NULL
DROP TABLE #temp
IF OBJECT_ID('tempdb..#k') IS NOT NULL
DROP TABLE #k;
IF OBJECT_ID('tempdb..#kr') IS NOT NULL
DROP TABLE #kr;
IF OBJECT_ID('tempdb..#h') IS NOT NULL
DROP TABLE #h;
IF OBJECT_ID('tempdb..#d') IS NOT NULL
DROP TABLE #d;
IF OBJECT_ID('tempdb..#v') IS NOT NULL
DROP TABLE #v;
IF OBJECT_ID('tempdb..#tax') IS NOT NULL
DROP TABLE #tax;
IF OBJECT_ID('tempdb..#phw') IS NOT NULL
DROP TABLE #phw;
IF OBJECT_ID('tempdb..#wc') IS NOT NULL
DROP TABLE #wc;
IF OBJECT_ID('tempdb..#adv') IS NOT NULL
DROP TABLE #adv;

----------------------------------------------------------------------------------------------

-- YTD 401K's
select
	zz.eor_employee_id
	,zz.pay_sheet_id
	,zz.Check_Number
	,zz.k401
	,sum(zz.k401) over(partition by zz.eor_employee_id order by zz.Check_Number, zz.pay_sheet_id, zz.k401) YTD_401K
into #k
from
(
select 
	paysht.Eor_Employee_Id
	,paysht.pay_sheet_id
	,paysht.Check_Number
	,SUM(case when dedty.Description like '%401%' and dedty.Description not like '%roth%' and dedty.Description not like '%loan%' 
			then ded.amount else 0 end) k401
from 	
	capspay.pr_invoice_group igrp
inner join 	
	capspay.ps_pay_sheet paysht 
		ON igrp.Invoice_Group_Id = paysht.Invoice_Group_Id
		AND paysht.is_deleted = 0	
		AND igrp.is_deleted = 0	
		AND igrp.is_error = 0 
		AND igrp.is_sent_to_accounting = 1
inner join 	
	capspay.tc_timecard_header hed	
		ON paysht.Pay_Sheet_Id = hed.Pay_Sheet_Id	
		AND hed.is_deleted = 0
INNER JOIN
	capspay.tc_timecard_deduction ded 
		ON hed.timecard_header_id = ded.timecard_header_id
		AND ded.is_Deleted = 0
INNER JOIN 
	capspay.pr_deduction_type dedty 
		ON ded.Deduction_Type_Id = dedty.Deduction_Type_Id
inner join
	capspay.cl_client cli		
		on igrp.client_id = cli.client_id
where 
	igrp.pay_date between (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
	and	
	cli.am_customer_num = (Case when @P_Client is null then @V_Client else @P_Client end) 
group by
	paysht.Eor_Employee_Id
	,paysht.pay_sheet_id
	,paysht.Check_Number
) zz
order by 
	zz.eor_employee_id
	,zz.Check_Number
	,zz.pay_sheet_id	;


-- YTD 401K Roth's
select
	zz.eor_employee_id
	,zz.pay_sheet_id
	,zz.r401
	,sum(zz.r401) over(partition by zz.eor_employee_id order by zz.pay_sheet_id, zz.r401) YTD_Roth
into #kr
from
(
select 
	paysht.Eor_Employee_Id
	,paysht.pay_sheet_id
	,SUM(case when dedty.Description like '%401%' and dedty.Description like '%roth%' and dedty.Description not like '%loan%' 
			then ded.amount else 0 end) r401
from 	
	capspay.pr_invoice_group igrp
inner join 	
	capspay.ps_pay_sheet paysht 
		ON igrp.Invoice_Group_Id = paysht.Invoice_Group_Id
		AND paysht.is_deleted = 0	
		AND igrp.is_deleted = 0	
		AND igrp.is_error = 0 
		AND igrp.is_sent_to_accounting = 1
inner join 	
	capspay.tc_timecard_header hed	
		ON paysht.Pay_Sheet_Id = hed.Pay_Sheet_Id	
		AND hed.is_deleted = 0
INNER JOIN
	capspay.tc_timecard_deduction ded 
		ON hed.timecard_header_id = ded.timecard_header_id
		AND ded.is_Deleted = 0
INNER JOIN 
	capspay.pr_deduction_type dedty 
		ON ded.Deduction_Type_Id = dedty.Deduction_Type_Id
inner join
	capspay.cl_client cli		
		on igrp.client_id = cli.client_id
where 
	igrp.pay_date between (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
	and	
	cli.am_customer_num = (Case when @P_Client is null then @V_Client else @P_Client end) 
group by
	paysht.Eor_Employee_Id
	,paysht.pay_sheet_id
) zz
order by 
	zz.eor_employee_id
	,zz.pay_sheet_id	;

----------------------------------------------------------------------------------------------

-- HIRE DATE and NEW HIRE
select  
	zz.eor_employee_id
	,zz.ps
	,min(tcg.work_start_date) hd
into #h
from
(
select
	paysht.eor_employee_id 
	,min(paysht.pay_sheet_id) ps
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
		and pty.is_taxable = 1
inner join 
	capspay.cl_client cli
		on igrp.client_id = cli.client_id
where 
	cli.am_customer_num = (Case when @P_Client is null then @V_Client else @P_Client end) 
group by 
	paysht.eor_employee_id
) zz
inner join 
	capspay.ps_pay_sheet paysht
		on zz.ps = paysht.pay_sheet_id
inner join 
	capspay.pr_invoice_group igrp 
		on paysht.invoice_group_id = igrp.invoice_group_id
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
		and pty.is_taxable = 1
group by 
	zz.eor_employee_id
	,zz.ps
order by 
	zz.eor_employee_id

----------------------------------------------------------------------------------------------

-- DAYS WORKED
select  
	zz.Eor_Employee_Id
	,zz.Project_Id
	,zz.Schedule_Occupation_Id
	,zz.Union_Local_Id
	,zz.pay_sheet_id
	,sum(case when ind = -1 then -1*dys else dys end) dys
into #d
from
(
select  distinct
	paysht.Eor_Employee_Id
	,igrp.Project_Id
	,tcg.Schedule_Occupation_Id
	,tcg.Union_Local_Id
	,tcg.work_start_date
	,tcg.work_end_date
	,case when work_start_date = work_end_date then 1
		else datediff(d,work_start_date,work_end_date)+1
		end as dys
	,paysht.pay_sheet_id
	,case when tcg.g_gross < 0 then -1 else 1 end as ind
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
	capspay.Ax_Union_Local axu
		on tcg.Union_Local_Id = axu.Union_Local_Id
inner join 
	capspay.Pr_Pay_Type pty
		on tcg.Pay_Type_Id = pty.Pay_Type_Id
inner join 
	capspay.cl_client cli
		on igrp.client_id = cli.client_id
where 
	igrp.Pay_Date between (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
	and
	cli.am_customer_num = (Case when @P_Client is null then @V_Client else @P_Client end) 
	and
	pty.is_worked_hours = 1
) zz
group by 
	zz.Eor_Employee_Id
	,zz.Project_Id
	,zz.Schedule_Occupation_Id
	,zz.Union_Local_Id
	,zz.pay_sheet_id	;

----------------------------------------------------------------------------------------------

-- VAC/HOL
select  
	zz.eor_employee_id
	,zz.schedule_occupation_id
	,zz.union_local_id
	,zz.project_id
	,zz.pay_sheet_id
	,sum(vac) vac
	,sum(hol) hol
into #v
from
(
select
	paysht.eor_employee_id 
	,tcg.schedule_occupation_id
	,tcg.union_local_id
	,igrp.project_id
	,paysht.pay_sheet_id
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
	igrp.Pay_Date between (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
	and
	cli.am_customer_num = (Case when @P_Client is null then @V_Client else @P_Client end) 
group by 
	paysht.eor_employee_id 
	,tcg.schedule_occupation_id
	,tcg.union_local_id
	,igrp.Project_Id
	,paysht.pay_sheet_id

union all 

select
	paysht.eor_employee_id 
	,tce.schedule_occupation_id
	,hed.union_local_id
	,igrp.project_id
	,paysht.pay_sheet_id
	,sum(case when payty.is_vacation = 1 and payty.is_holiday = 0 then tce.expense_amount else 0 end) vac
	,sum(case when payty.is_vacation = 0 and payty.is_holiday = 1 then tce.expense_amount else 0 end) hol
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
	igrp.Pay_Date between (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
	and
	cli.am_customer_num = (Case when @P_Client is null then @V_Client else @P_Client end) 
group by 
	paysht.eor_employee_id 
	,tce.schedule_occupation_id
	,hed.union_local_id
	,igrp.project_id
	,paysht.pay_sheet_id

union all 

select
	paysht.eor_employee_id 
	,tco.schedule_occupation_id
	,hed.union_local_id
	,igrp.project_id
	,paysht.pay_sheet_id
	,sum(case when payty.is_vacation = 1 and payty.is_holiday = 0 then tco.other_pay_total_gross else 0 end) vac
	,sum(case when payty.is_vacation = 0 and payty.is_holiday = 1 then tco.other_pay_total_gross else 0 end) hol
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
	igrp.Pay_Date between (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
	and
	cli.am_customer_num = (Case when @P_Client is null then @V_Client else @P_Client end) 
group by 
	paysht.eor_employee_id 
	,tco.schedule_occupation_id
	,hed.union_local_id
	,igrp.Project_Id
	,paysht.pay_sheet_id
) zz
group by 
	zz.eor_employee_id
	,zz.schedule_occupation_id
	,zz.union_local_id
	,zz.project_id
	,zz.pay_sheet_id	;

----------------------------------------------------------------------------------------------

-- ER TAXES
SELECT 
	paysht.eor_employee_id
	,tax.schedule_occupation_id
	,hed.union_local_id
	,igrp.project_id
	,paysht.pay_sheet_id
	,sum(case when taxty.overhead_type in ('FICA','MED','FUI','SUI','OTHER','SDI') then tax.amount else 0 end) taxamt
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
	igrp.Pay_Date between (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
	and
	cli.am_customer_num = (Case when @P_Client is null then @V_Client else @P_Client end) 
GROUP BY 
	paysht.eor_employee_id
	,tax.schedule_occupation_id
	,hed.union_local_id
	,igrp.project_id
	,paysht.pay_sheet_id	;

----------------------------------------------------------------------------------------------

-- PH&amp;W and TRAINING
SELECT 
	paysht.eor_employee_id
	,tcf.schedule_occupation_id
	,hed.union_local_id
	,igrp.project_id
	,paysht.pay_sheet_id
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
		on tcf.fr_fringe_line_id = fln.fr_fringe_line_id
inner join 
	capspay.fr_fringe_type fty
		on fln.fr_fringe_type_id = fty.fr_fringe_type_id
inner join 
	capspay.cl_client cli
		on igrp.client_id = cli.client_id
WHERE 
	igrp.Pay_Date between (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
	and
	cli.am_customer_num = (Case when @P_Client is null then @V_Client else @P_Client end) 
GROUP BY 
	paysht.eor_employee_id
	,tcf.schedule_occupation_id
	,hed.union_local_id
	,igrp.project_id
	,paysht.pay_sheet_id	;

----------------------------------------------------------------------------------------------

-- WORKERS COMP
SELECT 
	paysht.eor_employee_id
	,wc.schedule_occupation_id
	,hed.union_local_id
	,igrp.project_id
	,paysht.pay_sheet_id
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
	igrp.Pay_Date between (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
	and
	cli.am_customer_num = (Case when @P_Client is null then @V_Client else @P_Client end) 
GROUP BY 
	paysht.eor_employee_id
	,wc.schedule_occupation_id
	,hed.union_local_id
	,igrp.project_id
	,paysht.pay_sheet_id	;

----------------------------------------------------------------------------------------------

-- ADVANCE
SELECT 
	paysht.eor_employee_id
	,ded.schedule_occupation_id
	,hed.union_local_id
	,igrp.project_id
	,paysht.pay_sheet_id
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
	igrp.Pay_Date between (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
	and
	cli.am_customer_num = (Case when @P_Client is null then @V_Client else @P_Client end) 
	and
	dedty.Description like '%adv%'
GROUP BY 
	paysht.eor_employee_id
	,ded.schedule_occupation_id
	,hed.union_local_id
	,igrp.project_id
	,paysht.pay_sheet_id	;

----------------------------------------------------------------------------------------------

-- FINAL QUERY
select 
	emas.SSN
	,concat(emas.Last_Name,', ',emas.First_Name) EMPLOYEE_NAME
	,axu.UNION_ID
	,cli.Client_Name as PRODUCTION_COMPANY
	,proj.Proj_Name as PROJECT_TITLE
	,emas.birth_date as DOB
	,isnull(corp.fed_id,'') TAX_ID
	,isnull(corp.corp_name,'') CORP_NAME
	,eadd.addr_line_1 as ADDRESS1
	,isnull(eadd.addr_line_2,'') ADDRESS2
	,eadd.CITY
	,eadd.state as ST
	,left(eadd.zip,5) ZIP_CODE
	,eadd.city as HOME_CITY
	,isnull(emas.email,'') EMAIL_ADDRESS
	,'' as GST_NUMBER
	,h.hd as FIRST_HIRE
	,case when zz.pay_sheet_id = h.ps then 'Y' else 'N' end as IS_NEW_HIRE --NEW COLUMN for report3
	,occ.OCC_CODE
	,occ.description as JOB_DESCRIPTION
	,'' as EPI_ID
	,cast(dateadd(wk,datediff(wk,0,max(zz.we)),5) as date) as 'W/E_DATE' --based on last work date
	,sum(zz.gr) GROSS_WAGES
	,(isnull(t.taxamt,0) + isnull(w.wc,0) + isnull(p.phw,0) 
	 + isnull(v.vac,0) + isnull(v.hol,0) + isnull(a.adv,0)) FRINGE	--fringe(excl hf)
	,sum(zz.hr) TTL_HOURS
	,isnull(d.dys,0) as DAYS
	,isnull(cast(ps.check_number as varchar),'VOIDED CHECK') CHECK_NUMBER
	,ps.pay_date as CHECK_DATE
	,isnull(k.k401,0) Curr_401K
	,isnull(k.YTD_401K,0) YTD_401K
	,isnull(kr.r401,0) Curr_Roth
	,isnull(kr.YTD_Roth,0) YTD_Roth
from
(
select
	igrp.project_id
	,paysht.eor_employee_id 
	,tcg.union_local_id
	,tcg.schedule_occupation_id
	,tcg.work_start_date as ws
	,tcg.work_end_date as we
	,paysht.pay_sheet_id
	,sum(case when sch.is_exempt_ind = 1 and pty.is_worked_hours = 1 then tcg.g_hours*8
			when sch.is_exempt_ind = 0 and pty.is_worked_hours = 1 then tcg.g_hours
			else 0 end) hr
	,sum(case when pty.is_taxable = 1 then tcg.g_gross else 0 end) gr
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
inner join 
	capspay.cl_client cli
		on igrp.client_id = cli.client_id
where 
	igrp.Pay_Date between (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
	and
	cli.am_customer_num = (Case when @P_Client is null then @V_Client else @P_Client end) 
	and 
	pty.is_taxable = 1
group by 
	igrp.project_id
	,paysht.eor_employee_id 
	,tcg.union_local_id
	,tcg.schedule_occupation_id 
	,tcg.work_start_date
	,tcg.work_end_date
	,paysht.pay_sheet_id

union all 

select
	igrp.project_id
	,paysht.eor_employee_id 
	,hed.union_local_id
	,tce.schedule_occupation_id
	,tce.expense_date as ws
	,tce.expense_date as we
	,paysht.pay_sheet_id
	,0 as hr
	,sum(case when pty.is_taxable = 1 then tce.expense_amount else 0 end) gr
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
inner join 
	capspay.cl_client cli
		on igrp.client_id = cli.client_id
where 
	igrp.Pay_Date between (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
	and
	cli.am_customer_num = (Case when @P_Client is null then @V_Client else @P_Client end) 
	and
	pty.is_taxable = 1
group by 
	igrp.project_id
	,paysht.eor_employee_id 
	,hed.union_local_id
	,tce.schedule_occupation_id
	,tce.expense_date
	,paysht.pay_sheet_id

union all 

select
	igrp.project_id
	,paysht.eor_employee_id 
	,hed.union_local_id
	,tco.schedule_occupation_id
	,tco.other_pay_date ws
	,tco.other_pay_date we
	,paysht.pay_sheet_id
	,0 as hr
	,sum(case when pty.is_taxable = 1 then tco.other_pay_total_gross else 0 end) gr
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
	capspay.cl_client cli
		on igrp.client_id = cli.client_id
where 
	igrp.Pay_Date between (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
	and
	cli.am_customer_num = (Case when @P_Client is null then @V_Client else @P_Client end) 
	and
	pty.is_taxable = 1
group by 
	igrp.project_id
	,paysht.eor_employee_id 
	,hed.union_local_id
	,tco.schedule_occupation_id
	,tco.other_pay_date
	,paysht.pay_sheet_id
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
	capspay.eo_eor_employee_address eadd
		on emp.eor_employee_id = eadd.eor_employee_id
		and eadd.Is_Latest = 1
		and eadd.Addr_Type = 'P'
inner join
	capspay.hg_schedule_occupation occ 
		on zz.schedule_occupation_id = occ.schedule_occupation_id
inner join 
	capspay.ax_union_local axu
		on zz.union_local_id = axu.union_local_id
inner join 
	capspay.cl_project proj
		on zz.project_id = proj.project_id
inner join 
	capspay.cl_client cli
		on proj.client_id = cli.client_id
inner join 
	capspay.ps_pay_sheet ps
		on zz.pay_sheet_id = ps.pay_sheet_id
left join 
	#d d
		on zz.Eor_Employee_Id = d.Eor_Employee_Id
		and zz.Project_Id = d.Project_Id
		and zz.Schedule_Occupation_Id = d.Schedule_Occupation_Id
		and zz.Union_Local_Id = d.Union_Local_Id
		and zz.pay_sheet_id = d.pay_sheet_id
left join 
	#v v
		on zz.Eor_Employee_Id = v.Eor_Employee_Id
		and zz.Project_Id = v.Project_Id
		and zz.Schedule_Occupation_Id = v.Schedule_Occupation_Id
		and zz.Union_Local_Id = v.Union_Local_Id
		and zz.pay_sheet_id = v.pay_sheet_id
left join 
	#tax t
		on zz.Eor_Employee_Id = t.Eor_Employee_Id
		and zz.Project_Id = t.Project_Id
		and zz.Schedule_Occupation_Id = t.Schedule_Occupation_Id
		and zz.Union_Local_Id = t.Union_Local_Id
		and zz.pay_sheet_id = t.pay_sheet_id
left join 
	#phw p
		on zz.Eor_Employee_Id = p.Eor_Employee_Id
		and zz.Project_Id = p.Project_Id
		and zz.Schedule_Occupation_Id = p.Schedule_Occupation_Id
		and zz.Union_Local_Id = p.Union_Local_Id
		and zz.pay_sheet_id = p.pay_sheet_id
left join 
	#wc w
		on zz.Eor_Employee_Id = w.Eor_Employee_Id
		and zz.Project_Id = w.Project_Id
		and zz.Schedule_Occupation_Id = w.Schedule_Occupation_Id
		and zz.Union_Local_Id = w.Union_Local_Id
		and zz.pay_sheet_id = w.pay_sheet_id
left join 
	#adv a
		on zz.Eor_Employee_Id = a.Eor_Employee_Id
		and zz.Project_Id = a.Project_Id
		and zz.Schedule_Occupation_Id = a.Schedule_Occupation_Id
		and zz.Union_Local_Id = a.Union_Local_Id
		and zz.pay_sheet_id = a.pay_sheet_id
left join 
	#h h
		on zz.Eor_Employee_Id = h.Eor_Employee_Id
left join 
	#k k
		on zz.Eor_Employee_Id = k.Eor_Employee_Id
		and zz.pay_sheet_id = k.pay_sheet_id
left join 
	#kr kr
		on zz.Eor_Employee_Id = kr.Eor_Employee_Id
		and zz.pay_sheet_id = kr.pay_sheet_id
group by 
	emas.SSN
	,concat(emas.Last_Name,', ',emas.First_Name) 
	,axu.UNION_ID
	,cli.Client_Name 
	,proj.Proj_Name 
	,emas.birth_date
	,isnull(corp.fed_id,'') 
	,isnull(corp.corp_name,'') 
	,eadd.addr_line_1 
	,isnull(eadd.addr_line_2,'') 
	,eadd.CITY
	,eadd.state 
	,left(eadd.zip,5) 
	,isnull(emas.email,'') 
	,h.hd
	,case when zz.pay_sheet_id = h.ps then 'Y' else 'N' end
	,occ.OCC_CODE
	,occ.description
	,isnull(d.dys,0) 
	,(isnull(t.taxamt,0) + isnull(w.wc,0) + isnull(p.phw,0) 
	 + isnull(v.vac,0) + isnull(v.hol,0) + isnull(a.adv,0))
	,isnull(cast(ps.check_number as varchar),'VOIDED CHECK')
	,ps.pay_date
	,isnull(k.k401,0) 
	,isnull(k.YTD_401K,0) 
	,isnull(kr.r401,0) 
	,isnull(kr.YTD_Roth,0) 
order by
	EMPLOYEE_NAME
	,emas.SSN
	,CHECK_NUMBER
	,YTD_401K
	,YTD_Roth
	,axu.UNION_ID
	,PRODUCTION_COMPANY
	,PROJECT_TITLE
	,DOB
	,TAX_ID
	,CORP_NAME
	,occ.OCC_CODE
	,JOB_DESCRIPTION	

create table #temp(startdate date, enddate date, clientname varchar(100), rep_name varchar(100))
insert into #temp values(Case when @P_Start_Date is null then @V_Start else @P_Start_Date end ,
						 Case when @P_End_Date is null then @V_End else @P_End_Date end, 
						 Case when @P_Client is null then @V_Client else @P_Client end,
						 'Sharp Weekly Report')
select * from #temp

--Droping Temp Tabels 
IF OBJECT_ID('tempdb..#temp') IS NOT NULL
DROP TABLE #temp
IF OBJECT_ID('tempdb..#k') IS NOT NULL
DROP TABLE #k;
IF OBJECT_ID('tempdb..#kr') IS NOT NULL
DROP TABLE #kr;
IF OBJECT_ID('tempdb..#h') IS NOT NULL
DROP TABLE #h;
IF OBJECT_ID('tempdb..#d') IS NOT NULL
DROP TABLE #d;
IF OBJECT_ID('tempdb..#v') IS NOT NULL
DROP TABLE #v;
IF OBJECT_ID('tempdb..#tax') IS NOT NULL
DROP TABLE #tax;
IF OBJECT_ID('tempdb..#phw') IS NOT NULL
DROP TABLE #phw;
IF OBJECT_ID('tempdb..#wc') IS NOT NULL
DROP TABLE #wc;
IF OBJECT_ID('tempdb..#adv') IS NOT NULL
DROP TABLE #adv;

End