SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
Create Procedure [fmsplus].[fms_rp_canda_deduction_tax_rpt]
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
SET @V_Start = DATEADD(MONTH, DATEDIFF(MONTH, 0, GETDATE()), 0) ; -- 1st day of current month
SET @V_End = DATEADD(MONTH, DATEDIFF(MONTH, 0, GETDATE()), 6) ; -- 7th day of current month
--Droping Temp Tabels 
IF OBJECT_ID('tempdb..#temp') IS NOT NULL
DROP TABLE #temp
IF OBJECT_ID('tempdb..#d') IS NOT NULL
DROP TABLE #d
------------------------------------

-- CAN Deduction
select
	paysht.eor_employee_id 
	,igrp.client_id
	,paysht.Pay_Sheet_Id
	,ded.Deduction_Type_Id
	,sum(ded.amount) camt
into #d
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
	capspay.tc_timecard_deduction ded
		on hed.timecard_header_id = ded.timecard_header_id
		and ded.is_deleted = 0
inner join 
	capspay.pr_deduction_type dty
		on ded.deduction_type_id = dty.deduction_type_id
where 
	igrp.pay_date between (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
	and 
	dty.Description like '%cana%'
group by 
	paysht.eor_employee_id 
	,igrp.client_id
	,paysht.Pay_Sheet_Id
	,ded.Deduction_Type_Id ;


-- GROSS
select 
	eor.Corp_Code as 'EOR'
	,emas.Last_Name as 'Last Name'
	,emas.First_Name as 'First Name'
	,emas.SSN
	,paysht.Pay_Date as 'Pay Date'
	,paysht.Check_Number as 'Check Number'
	,inv.Invoice_Num as 'Invoice #'
	,cli.Am_Customer_Num as 'Client ID'
	,cli.Client_Name as 'Client Name'
	,sum(gross) as 'Canadian Gross'
	,isnull(dty.Description,'') as 'Deduction Description'
	,isnull(dty.Deduction_Type,'') as 'Deduction Code'
	,isnull(d.camt,0) as 'Deduction Amount'
from
(
select
	paysht.eor_employee_id 
	,igrp.client_id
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
	capspay.su_location loc 
		on tcg.Location_Id = loc.Location_Id
where 
	igrp.pay_date between (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
	and 
	loc.Loc_Code like 'can%'
group by 
	paysht.eor_employee_id 
	,igrp.client_id
	,paysht.Pay_Sheet_Id 

union all 

select
	paysht.eor_employee_id 
	,igrp.client_id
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
	capspay.su_location loc 
		on hed.Location_Id = loc.Location_Id
where 
	igrp.pay_date between (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
	and 
	loc.Loc_Code like 'can%'
group by 
	paysht.eor_employee_id 
	,igrp.client_id
	,paysht.Pay_Sheet_Id

union all 

select
	paysht.eor_employee_id 
	,igrp.client_id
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
	capspay.su_location loc 
		on hed.Location_Id = loc.Location_Id
where 
	igrp.pay_date between (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
	and 
	loc.Loc_Code like 'can%'
group by 
	paysht.eor_employee_id 
	,igrp.client_id
	,paysht.Pay_Sheet_Id
) zz
inner join
	capspay.eo_eor_employee emp
		on zz.eor_employee_id = emp.eor_employee_id 
inner join 
	capspay.eo_eor_employee_master emas
		on emp.eor_employee_master_id = emas.eor_employee_master_id
inner join 
	capspay.cl_client cli
		on zz.client_id = cli.client_id
inner join 
	capspay.ps_pay_sheet paysht
		on zz.Pay_Sheet_Id = paysht.Pay_Sheet_Id
left join 
	capspay.pr_invoice inv
		on paysht.Invoice_Group_Id = inv.Invoice_Group_Id
		and inv.Is_Deleted = 0
inner join 
	capspay.aa_eor eor
		on cli.Eor_Id = eor.Eor_Id
left join 
	#d d
		on zz.Pay_Sheet_Id = d.Pay_Sheet_Id
		and zz.Client_Id = d.Client_Id
		and zz.Pay_Sheet_Id = d.Pay_Sheet_Id
left join 
	capspay.Pr_Deduction_Type dty
		on d.Deduction_Type_Id = dty.Deduction_Type_Id
group by 
	eor.Corp_Code 
	,emas.Last_Name
	,emas.First_Name 
	,emas.SSN
	,paysht.Pay_Date
	,paysht.Check_Number 
	,inv.Invoice_Num 
	,cli.Am_Customer_Num 
	,cli.Client_Name 
	,isnull(dty.Description,'') 
	,isnull(dty.Deduction_Type,'') 
	,isnull(d.camt,0) 
order by 
	eor.Corp_Code 
	,emas.Last_Name
	,emas.First_Name 
	,emas.SSN
	,paysht.Pay_Date
	,paysht.Check_Number 
	,inv.Invoice_Num 
	,cli.Am_Customer_Num 
	,cli.Client_Name 
	,isnull(dty.Description,'') 
	,isnull(dty.Deduction_Type,'')	;
create table #temp(startdate date, enddate date, rep_name varchar(100))
insert into #temp values( Case when @P_Start_Date is null then @V_Start else @P_Start_Date end ,
					  Case when @P_End_Date is null then @V_End else @P_End_Date end, 'Canda Deduction Tax Report')
select * from #temp

--Droping Temp Tabels 
IF OBJECT_ID('tempdb..#temp') IS NOT NULL
DROP TABLE #temp
IF OBJECT_ID('tempdb..#d') IS NOT NULL
DROP TABLE #d

End