SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
Create Procedure [fmsplus].[fms_rp_quarterly_pitts_payroll_tx_rpt]
@P_Start_Date datetime,
@P_End_Date datetime
As
Begin
-- No Lock
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED; 

DECLARE @V_Start DATE ;
DECLARE @V_End DATE ;
SET @V_Start = DATEADD(qq, DATEDIFF(qq, 0, GETDATE()) - 1, 0) ; -- first of previous month OR beginning of quarter
SET @V_End = DATEADD(dd, -1, DATEADD(qq, DATEDIFF(qq, 0, GETDATE()), 0)) ; -- end of previous month OR end of quarter

--Droping Temp Tabels 
IF OBJECT_ID('tempdb..#temp') IS NOT NULL
DROP TABLE #temp 
IF OBJECT_ID('tempdb..#t') IS NOT NULL
DROP TABLE #t 

-- Pittsburgh Sports Facility Tax
select
	paysht.Eor_Employee_Id
	,sum(tax.taxable_amount) taxable
	,sum(tax.Amount) tax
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
	igrp.Pay_Date between (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
	and 
	tax.Tax_Type_Id = 6370 -- Pittsburg Payroll Tax
group by 
	paysht.Eor_Employee_Id;


-- Gross
select 
	case when emp.eor_id = 1 then 'CAPS' when emp.eor_id = 3 then 'PAI' else '' end as EOR
	,emas.last_name
	,emas.first_name
	,emas.SSN
	,eadd.addr_line_1
	,isnull(eadd.addr_line_2,'') al2
	,eadd.city
	,eadd.state
	,eadd.zip
	,sum(gross) gross
	,isnull(t.taxable,0)taxable
	,isnull(t.tax,0) tax
from
(
select
	paysht.eor_employee_id 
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
	capspay.Su_Location loc
		on tcg.Location_Id = loc.Location_Id 
inner join 
	capspay.cl_client cli
		on igrp.client_id = cli.client_id
where 
	igrp.pay_date between (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
	and 
	loc.city like 'Pittsburgh'
group by 
	paysht.eor_employee_id 

union all 

select
	paysht.eor_employee_id 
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
	capspay.Su_Location loc
		on hed.Location_Id = loc.Location_Id 
inner join 
	capspay.cl_client cli
		on igrp.client_id = cli.client_id
where 
	igrp.pay_date between (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
	and 
	loc.city like 'Pittsburgh'
group by 
	paysht.eor_employee_id 

union all 

select
	paysht.eor_employee_id 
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
	capspay.Su_Location loc
		on hed.Location_Id = loc.Location_Id 
inner join 
	capspay.cl_client cli
		on igrp.client_id = cli.client_id
where 
	igrp.pay_date between (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
	and 
	loc.city like 'Pittsburgh'
group by 
	paysht.eor_employee_id 
) zz
inner join
	capspay.eo_eor_employee emp
		on zz.eor_employee_id = emp.eor_employee_id 
inner join 
	capspay.eo_eor_employee_master emas
		on emp.eor_employee_master_id = emas.eor_employee_master_id
inner join
	capspay.eo_eor_employee_address eadd
		on emp.eor_employee_id = eadd.eor_employee_id
		and eadd.Is_Latest = 1
		and eadd.Addr_Type = 'P'
left join 
	#t t
		on zz.Eor_Employee_Id = t.Eor_Employee_Id
group by 
	case when emp.eor_id = 1 then 'CAPS' when emp.eor_id = 3 then 'PAI' else '' end 
	,emas.last_name
	,emas.first_name
	,emas.SSN
	,eadd.addr_line_1
	,isnull(eadd.addr_line_2,'') 
	,eadd.city
	,eadd.state
	,eadd.zip
	,isnull(t.taxable,0)
	,isnull(t.tax,0) 
order by 
	EOR
	,emas.last_name
	,emas.first_name
	,emas.SSN	;

create table #temp(startdate date, enddate date, rep_name varchar(100))
insert into #temp values( Case when @P_Start_Date is null then @V_Start else @P_Start_Date end ,
					  Case when @P_End_Date is null then @V_End else @P_End_Date end, 'Quarterly Pitts Payroll Tax Report')
select * from #temp

--Droping Temp Tabels 
IF OBJECT_ID('tempdb..#temp') IS NOT NULL
DROP TABLE #temp 
IF OBJECT_ID('tempdb..#t') IS NOT NULL
DROP TABLE #t 

End