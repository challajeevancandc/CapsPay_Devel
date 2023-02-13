SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
Create Procedure [fmsplus].[fms_rp_spotify_quarterly_rpt]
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
SET @V_Start = DATEADD(qq, DATEDIFF(qq, 0, GETDATE()) - 1, 0) ; -- first of previous quarter
SET @V_End = DATEADD(dd, -1, DATEADD(qq, DATEDIFF(qq, 0, GETDATE()), 0)) ; -- end of previous quarter


-- ER TAXES
SELECT 
	paysht.eor_employee_id
	,tax.schedule_occupation_id
	,igrp.project_id
	,tax.work_date
	,case when tax.tk2_val is null or tax.tk2_val = '' then tax.tk1_val
		else concat(tax.tk1_val,'|',tax.tk2_val) end as AICP_Code
	,SUM(CASE WHEN taxty.overhead_type in ('FICA','MED','FUI','SUI','OTHER','SDI') THEN tax.amount ELSE 0 END) taxes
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
	cli.am_customer_num in ('spfy01','spfy02')
GROUP BY 
	paysht.eor_employee_id
	,tax.schedule_occupation_id
	,igrp.project_id
	,tax.work_date
	,case when tax.tk2_val is null or tax.tk2_val = '' then tax.tk1_val
		else concat(tax.tk1_val,'|',tax.tk2_val) end	;


-- WC
SELECT 
	paysht.eor_employee_id
	,wc.schedule_occupation_id
	,igrp.project_id
	,wc.work_date
	,case when wc.tk2_val is null or wc.tk2_val = '' then wc.tk1_val
		else concat(wc.tk1_val,'|',wc.tk2_val) end as AICP_Code
	,SUM(wc.amount) wc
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
	capspay.tc_timecard_billing_workers_comp wc
		on hed.timecard_header_id = wc.timecard_header_id 
		and wc.is_deleted = 0
inner join 
	capspay.cl_client cli
		on igrp.client_id = cli.client_id
WHERE 
	igrp.pay_date between (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
	and 
	cli.am_customer_num in ('spfy01','spfy02')
GROUP BY 
	paysht.eor_employee_id
	,wc.schedule_occupation_id
	,igrp.project_id
	,wc.work_date
	,case when wc.tk2_val is null or wc.tk2_val = '' then wc.tk1_val
		else concat(wc.tk1_val,'|',wc.tk2_val) end 	;


-- HF
SELECT 
	paysht.eor_employee_id
	,fee.schedule_occupation_id
	,igrp.project_id
	,fee.work_date
	,case when fee.tk2_val is null or fee.tk2_val = '' then fee.tk1_val
		else concat(fee.tk1_val,'|',fee.tk2_val) end as AICP_Code
	,SUM(fee.amount) hf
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
	capspay.tc_timecard_billing_fee fee
		on hed.timecard_header_id = fee.timecard_header_id 
		and fee.is_deleted = 0
inner join 
	capspay.cl_client cli
		on igrp.client_id = cli.client_id
WHERE 
	igrp.pay_date between (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
	and 
	cli.am_customer_num in ('spfy01','spfy02')
	and
	(fee.Description like 'hand%'
	or
	fee.description like '%post%')
GROUP BY 
	paysht.eor_employee_id
	,fee.schedule_occupation_id
	,igrp.project_id
	,fee.work_date
	,case when fee.tk2_val is null or fee.tk2_val = '' then fee.tk1_val
		else concat(fee.tk1_val,'|',fee.tk2_val) end	;


-- GROSS
select 
	cli.Am_Customer_Num
	,emas.Last_Name
	,emas.First_Name
	,emas.SSN
	,isnull(corp.corp_name,'') Corp_Name
	,isnull(corp.fed_id,'') FEIN
	,proj.job_number as Job_Code
	,zz.ws as Work_Start
	,zz.we as Work_End
	,occ.Occ_Code
	,occ.Description as Occupation
	,zz.AICP_Code
	,sum(zz.gr) Daily_Labor_Total
	,(isnull(t.taxes,0) + isnull(w.wc,0) +isnull(h.hf,0)) Daily_Fringe_Total
	,(sum(zz.gr) + isnull(t.taxes,0) + isnull(w.wc,0) +isnull(h.hf,0)) Line_Total
from
(
select
	paysht.eor_employee_id 
	,tcg.schedule_occupation_id
	,igrp.project_id
	,case when tcg.tk2_val is null or tcg.tk2_val = '' then tcg.tk1_val
		else concat(tcg.tk1_val,'|',tcg.tk2_val) end as AICP_Code
	,tcg.work_start_date as ws
	,tcg.work_end_date as we
	,sum(tcg.g_gross) gr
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
	cli.am_customer_num in ('spfy01','spfy02')
group by 
	paysht.eor_employee_id 
	,tcg.schedule_occupation_id
	,igrp.project_id
	,case when tcg.tk2_val is null or tcg.tk2_val = '' then tcg.tk1_val
		else concat(tcg.tk1_val,'|',tcg.tk2_val) end 
	,tcg.work_start_date 
	,tcg.work_end_date 

union all 

select
	paysht.eor_employee_id 
	,tce.schedule_occupation_id
	,igrp.project_id
	,case when tce.tk2_val is null or tce.tk2_val = '' then tce.tk1_val
		else concat(tce.tk1_val,'|',tce.tk2_val) end as AICP_Code
	,tce.expense_date as ws
	,tce.expense_date as we
	,sum(tce.expense_amount) gr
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
where 
	igrp.pay_date between (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
	and
	cli.am_customer_num in ('spfy01','spfy02')
group by 
	paysht.eor_employee_id 
	,tce.schedule_occupation_id
	,igrp.project_id
	,case when tce.tk2_val is null or tce.tk2_val = '' then tce.tk1_val
		else concat(tce.tk1_val,'|',tce.tk2_val) end 
	,tce.expense_date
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
		on zz.schedule_occupation_id = occ.schedule_occupation_id
inner join 
	capspay.Cl_Project proj
		on zz.project_id = proj.project_id
inner join 
	capspay.cl_client cli
		on proj.Client_Id = cli.Client_Id
left join 
	#t t
		on zz.eor_employee_id = t.eor_employee_id
		and zz.project_id = t.project_id
		and zz.Schedule_Occupation_Id = t.schedule_occupation_id
		and zz.AICP_Code = t.AICP_Code
		and zz.we = t.work_date
left join 
	#w w
		on zz.eor_employee_id = w.eor_employee_id
		and zz.project_id = w.project_id
		and zz.Schedule_Occupation_Id = w.schedule_occupation_id
		and zz.AICP_Code = w.AICP_Code
		and zz.we = w.work_date
left join 
	#h h
		on zz.eor_employee_id = h.eor_employee_id
		and zz.project_id = h.project_id
		and zz.Schedule_Occupation_Id = h.schedule_occupation_id
		and zz.AICP_Code = h.AICP_Code
		and zz.we = h.work_date
group by 
	cli.Am_Customer_Num
	,emas.Last_Name
	,emas.First_Name
	,emas.SSN
	,isnull(corp.corp_name,'') 
	,isnull(corp.fed_id,'') 
	,proj.job_number
	,zz.ws 
	,zz.we
	,occ.Occ_Code
	,occ.Description 
	,zz.AICP_Code
	---
	,isnull(t.taxes,0)
	,isnull(w.wc,0)
	,isnull(h.hf,0)
order by 
	emas.Last_Name
	,emas.First_Name
	,emas.SSN
	,Corp_Name
	,FEIN
	,Work_Start
	,Work_End
	,Job_Code
	,occ.Occ_Code
	,Occupation
	,zz.AICP_Code	;

create table #temp(startdate date, enddate date, rep_name varchar(100))
insert into #temp values(Case when @P_Start_Date is null then @V_Start else @P_Start_Date end ,
						 Case when @P_End_Date is null then @V_End else @P_End_Date end, 'Spotify Quarterly Report')
select * from #temp

--Droping Temp Tabels 
IF OBJECT_ID('tempdb..#temp') IS NOT NULL
DROP TABLE #temp
IF OBJECT_ID('tempdb..#t') IS NOT NULL
DROP TABLE #t
IF OBJECT_ID('tempdb..#w') IS NOT NULL
DROP TABLE #w
IF OBJECT_ID('tempdb..#h') IS NOT NULL
DROP TABLE #h

End