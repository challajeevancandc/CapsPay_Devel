SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
Create Procedure [fmsplus].[fms_rp_caps_metrics_invoices_rpt]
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
SET @V_Start = DATEADD(wk, -1, DATEADD(DAY, 1-DATEPART(WEEKDAY, GETDATE()), DATEDIFF(dd, 0, GETDATE()))) ; -- starting sunday of previous week
SET @V_End = DATEADD(wk, 0, DATEADD(DAY, 0-DATEPART(WEEKDAY, GETDATE()), DATEDIFF(dd, 0, GETDATE()))) ; -- ending saturday of previous week

--Droping Temp Tabels 
IF OBJECT_ID('tempdb..#temp') IS NOT NULL
DROP TABLE #temp
IF OBJECT_ID('tempdb..#g') IS NOT NULL
DROP TABLE #g
IF OBJECT_ID('tempdb..#w') IS NOT NULL
DROP TABLE #w
IF OBJECT_ID('tempdb..#h') IS NOT NULL
DROP TABLE #h
IF OBJECT_ID('tempdb..#b') IS NOT NULL
DROP TABLE #b


-- Gross Wages per Invoice
select 
	eor_id
	,invoice_num 
	,sum(gross) gr
into #g
from
(
select
	igrp.eor_id
	,inv.invoice_num 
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
	capspay.pr_invoice inv
		on igrp.invoice_group_id = inv.invoice_group_id
		and inv.is_deleted = 0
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
group by 
	igrp.eor_id
	,inv.invoice_num 

union all 

select
	igrp.eor_id
	,inv.invoice_num 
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
	capspay.pr_invoice inv
		on igrp.invoice_group_id = inv.invoice_group_id
		and inv.is_deleted = 0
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
group by 
	igrp.eor_id
	,inv.invoice_num 

union all 

select
	igrp.eor_id
	,inv.invoice_num 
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
	capspay.pr_invoice inv
		on igrp.invoice_group_id = inv.invoice_group_id
		and inv.is_deleted = 0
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
group by 
	igrp.eor_id
	,inv.invoice_num 
) zz
group by 
	eor_id
	,invoice_num ;


-- WC Amount per Invoice
select
	igrp.eor_id
	,inv.invoice_num
	,sum(wc.amount) wc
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
	capspay.pr_invoice inv
		on igrp.invoice_group_id = inv.invoice_group_id
		and inv.is_deleted = 0
inner join 
	capspay.tc_timecard_header hed	
		on paysht.pay_sheet_id = hed.pay_sheet_id 
		and hed.Is_Deleted = 0
inner join 
	capspay.tc_timecard_billing_workers_comp wc
		on hed.timecard_header_id = wc.timecard_header_id 
		and wc.is_deleted = 0
where 
	igrp.pay_date between (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
group by 
	igrp.eor_id
	,inv.invoice_num	;


-- HF Amount per Invoice
select
	igrp.eor_id
	,inv.invoice_num
	,sum(fee.amount) hf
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
	capspay.pr_invoice inv
		on igrp.invoice_group_id = inv.invoice_group_id
		and inv.is_deleted = 0
inner join 
	capspay.tc_timecard_header hed	
		on paysht.pay_sheet_id = hed.pay_sheet_id 
		and hed.Is_Deleted = 0
inner join 
	capspay.tc_timecard_billing_fee fee
		on hed.timecard_header_id = fee.timecard_header_id 
		and fee.is_deleted = 0
inner join 
	capspay.cf_fee_type fty
		on fee.fee_type_id = fty.fee_type_id
where 
	igrp.pay_date between (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
	and 
	fty.description like '%hand%'
group by 
	igrp.eor_id
	,inv.invoice_num	;


-- Is ADJ
select
	igrp.eor_id
	,inv.invoice_num 
	,sum(case when bat.batch_type = 'Adjustment' then 1 else 0 end) adj
into #b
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
	capspay.pr_invoice inv
		on igrp.invoice_group_id = inv.invoice_group_id
		and inv.is_deleted = 0
inner join 
	capspay.tc_timecard_header hed
		on paysht.pay_sheet_id = hed.pay_sheet_id 
		and hed.Is_Deleted = 0
inner join
	capspay.pa_batch bat
		on hed.batch_id = bat.batch_id
		and bat.is_deleted = 0
where 
	igrp.pay_date between (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
group by 
	igrp.eor_id
	,inv.invoice_num ;


-- Distinct TC's per Invoice
select
	eor.corp_code as 'EOR'
	,tca.Major_Client_Name as 'Major Client Name'
	,tca.Major_Client_Number as 'Major Client Num'
	,pl.Product_Line as 'Prod Line'
	,aoff.process_center_name as 'Office'
	,convert(varchar,igrp.pay_date,1) as 'Sent to GL'
	,inv.invoice_num as 'Inv Num'
	,count(distinct hed.timecard_header_id) as 'TCs'
	,isnull(g.gr,0) Gross
	,isnull(w.wc,0) as 'WC Amt'
	,isnull(h.hf,0) as 'HF Amt'
	,isnull(concat(REPLACE(REPLACE(REPLACE(suser.first_name, char(10),''),char(9),''),char(44),''),' ',REPLACE(REPLACE(REPLACE(suser.last_name, char(10),''),char(9),''),char(44),'')),'') as 'Last Updated By'
	,isnull(case when b.adj <> 0 then 'Y' else 'N' end,'N') as 'Adj'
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
	capspay.pr_invoice inv
		on igrp.invoice_group_id = inv.invoice_group_id
		and inv.is_deleted = 0
inner join 
	capspay.tc_timecard_header hed	
		on paysht.pay_sheet_id = hed.pay_sheet_id 
		and hed.Is_Deleted = 0
inner join 
	capspay.pa_batch bat
		on hed.Batch_Id = bat.Batch_Id
		and bat.is_deleted = 0
inner join 
	capspay.aa_eor eor	
		on igrp.eor_id = eor.eor_id
inner join 
	capspay.cl_client cli
		on igrp.client_id = cli.client_id
left join 
	capspay.Aa_Tca_Hierarchy tca
		on cli.CC_ProdCo = tca.cc_prodco
		and tca.Is_Deleted = 0
inner join 
	capspay.ax_product_line pl
		on cli.product_line_id = pl.product_line_id
inner join 
	capspay.ax_office aoff
		on igrp.office_id = aoff.office_id
left join 
	capspay.sys_security_user suser
		on bat.updated_by = suser.security_user_id
left join 
	#g g
		on igrp.eor_id = g.eor_id
		and inv.invoice_num = g.invoice_num
left join 
	#w w
		on igrp.eor_id = g.eor_id
		and inv.invoice_num = w.invoice_num
left join 
	#h h
		on igrp.eor_id = g.eor_id
		and inv.invoice_num = h.invoice_num
left join 
	#b b
		on igrp.eor_id = b.eor_id
		and inv.invoice_num = b.invoice_num
where 
	igrp.pay_date between (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
group by 
	eor.corp_code
	,pl.Product_Line
	,tca.Major_Client_Name
	,tca.Major_Client_Number
	,aoff.process_center_name
	,convert(varchar,igrp.pay_date,1) 
	,inv.invoice_num
	,isnull(g.gr,0) 
	,isnull(w.wc,0) 
	,isnull(h.hf,0) 
	,isnull(concat(REPLACE(REPLACE(REPLACE(suser.first_name, char(10),''),char(9),''),char(44),''),' ',REPLACE(REPLACE(REPLACE(suser.last_name, char(10),''),char(9),''),char(44),'')),'')
	,isnull(case when b.adj <> 0 then 'Y' else 'N' end,'N')
order by 
	eor.corp_code
	,tca.Major_Client_Name
	,tca.Major_Client_Number
	,pl.Product_Line
	,aoff.process_center_name
	,[Sent to GL]
	,inv.invoice_num	; 

create table #temp(startdate date, enddate date, rep_name varchar(100))
insert into #temp values( Case when @P_Start_Date is null then @V_Start else @P_Start_Date end ,
					  Case when @P_End_Date is null then @V_End else @P_End_Date end, 'Caps Metrics Invoices Report')
select * from #temp

--Droping Temp Tabels 
IF OBJECT_ID('tempdb..#temp') IS NOT NULL
DROP TABLE #temp
IF OBJECT_ID('tempdb..#g') IS NOT NULL
DROP TABLE #g
IF OBJECT_ID('tempdb..#w') IS NOT NULL
DROP TABLE #w
IF OBJECT_ID('tempdb..#h') IS NOT NULL
DROP TABLE #h
IF OBJECT_ID('tempdb..#b') IS NOT NULL
DROP TABLE #b

End