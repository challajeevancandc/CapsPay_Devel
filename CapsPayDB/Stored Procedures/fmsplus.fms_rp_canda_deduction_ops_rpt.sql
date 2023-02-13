SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
Create Procedure [fmsplus].[fms_rp_canda_deduction_ops_rpt]
@P_Start_Date datetime,
@P_End_Date datetime
As
Begin

SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED; 

-- Declaring start and end date variables
DECLARE @V_Start DATE ;
DECLARE @V_End DATE ;

SET @V_Start = DATEADD(MONTH, DATEDIFF(MONTH, 0, GETDATE())-1, 21) ; -- 22nd day of previous month
SET @V_End = DATEADD(MONTH, DATEDIFF(MONTH, -1, GETDATE())-1, -1) ; -- last day of previous month

--Droping Temp Tabels 
IF OBJECT_ID('tempdb..#temp') IS NOT NULL
DROP TABLE #temp
IF OBJECT_ID('tempdb..#can') IS NOT NULL
DROP TABLE #can
IF OBJECT_ID('tempdb..#b') IS NOT NULL
DROP TABLE #b
IF OBJECT_ID('tempdb..#d') IS NOT NULL
DROP TABLE #d

-------------------------------------------------------------------------

-- Batch Info
SELECT DISTINCT
	paysht.Eor_Employee_Id
	,paysht.Pay_Sheet_Id
	,hed.Batch_Id
	,case when bat.Is_Cfwt_Exempt = 1 then 'YES' else 'NO' end as cfwt
	,sut.Comment
INTO #b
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
	capspay.pa_batch bat
		on hed.Batch_Id = bat.Batch_Id
		and bat.Is_Deleted = 0
left join 
	capspay.Su_Text sut
		on hed.Batch_Id = sut.Parent_Key
		and sut.Parent_Table = 'BAT'
		and sut.Is_Deleted = 0
WHERE
    igrp.pay_date between (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)	;


-- Canada EE Deduction
SELECT
	paysht.Eor_Employee_Id
	,paysht.Pay_Sheet_Id
	,SUM(tax.Amount_Calculated_On) calc_on
	,SUM(tax.Amount) can_amt
INTO #can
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
WHERE  
	igrp.pay_date between (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)         
	AND
    tax.Tax_Type_Id = '9074' -- Canadian FWT
GROUP BY
	paysht.Eor_Employee_Id
	,paysht.Pay_Sheet_Id	;


-- Date Count
select
	paysht.eor_employee_id 
	,paysht.Pay_Sheet_Id
	,min(tcg.work_start_date) ws
	,max(tcg.work_end_date) we
	,count(distinct tcg.work_start_date) dy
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
	CapsPay.vw_tc_timecard_gross tcg
		on hed.timecard_header_id = tcg.timecard_header_id 
		and tcg.Is_Deleted = 0
inner join 
	capspay.su_location loc 
		on tcg.Location_Id = loc.Location_Id
where 
	igrp.pay_date between (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
	and 
	loc.Country = 'CA'
group by 
	paysht.eor_employee_id 
	,paysht.Pay_Sheet_Id


-- Gross
select 
	paysht.Check_Number as 'Check #'
	,paysht.Pay_Date as 'Check Date'
	,emas.SSN
	,corp.Corp_Name as 'Corp Name'
	,b.CFWT
	,'' AS 'Canada ITN'
	,'' AS 'Canada BN'
	,concat(emas.Last_Name,', ',emas.First_Name) as 'Employee Name'
	,concat(eadd.Addr_Line_1,' ',isnull(eadd.Addr_Line_2,'')) Address
	,eadd.City
	,eadd.State
	,eadd.Zip
	,eadd.Country
	,sum(gross) as 'Taxable Gross Income'
	,c.can_amt as 'Amount Withheld'
	,d.ws as 'First Work Date'
	,d.we as 'Last Work Date'
	,d.dy as 'Total Days in Canada'
	,' ' AS 'Work City'
	,loc.Loc_Code as 'Work Province'
	,'' AS Waiver
	,'' AS Notes
	,b.Batch_Id as 'Batch #'
	,REPLACE(REPLACE(isnull(b.Comment,''), char(10), ''),char(9),'') as 'Batch Notes'
from
(
select
	paysht.eor_employee_id 
	,paysht.Pay_Sheet_Id
	,loc.location_id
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
		and tcg.Is_Taxable = 1
inner join 
	capspay.su_location loc 
		on tcg.Location_Id = loc.Location_Id
where 
	igrp.pay_date between (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
	and 
	loc.Country = 'CA'
group by 
	paysht.eor_employee_id 
	,paysht.Pay_Sheet_Id
	,loc.location_id

union all 

select
	paysht.eor_employee_id 
	,paysht.Pay_Sheet_Id
	,loc.location_id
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
		and tce.Is_Taxable = 1
inner join 
	capspay.su_location loc 
		on tce.Location_Id = loc.Location_Id
where 
	igrp.pay_date between (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
	and 
	loc.Country = 'CA'
group by 
	paysht.eor_employee_id 
	,paysht.Pay_Sheet_Id
	,loc.location_id

union all 

select
	paysht.eor_employee_id 
	,paysht.Pay_Sheet_Id
	,loc.location_id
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
		and tco.Is_Taxable = 1
inner join 
	capspay.su_location loc 
		on hed.Location_Id = loc.Location_Id
where 
	igrp.pay_date between (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
	and 
	loc.Country = 'CA'
group by 
	paysht.eor_employee_id 
	,paysht.Pay_Sheet_Id
	,loc.location_id
) zz
inner join
	capspay.eo_eor_employee emp
		on zz.eor_employee_id = emp.eor_employee_id 
inner join 
	capspay.eo_eor_employee_master emas
		on emp.eor_employee_master_id = emas.eor_employee_master_id
inner join 
	capspay.eo_eor_loan_out_corp corp
		on emp.eor_loan_out_corp_id = corp.eor_loan_out_corp_id
inner join
	capspay.eo_eor_employee_address eadd
		on emp.eor_employee_id = eadd.eor_employee_id
		and eadd.Is_Latest = 1
		and eadd.Addr_Type = 'P'
inner join 
	capspay.Ps_Pay_Sheet paysht
		on zz.Pay_Sheet_Id = paysht.Pay_Sheet_Id
inner join 
	capspay.su_location loc 
		on zz.Location_Id = loc.Location_Id
left join 
	#can c
		on zz.Pay_Sheet_Id = c.Pay_Sheet_Id
		and zz.Eor_Employee_Id = c.Eor_Employee_Id
left join 
	#b b
		on zz.Pay_Sheet_Id = b.Pay_Sheet_Id
		and zz.Eor_Employee_Id = b.Eor_Employee_Id
left join 
	#d d
		on zz.Pay_Sheet_Id = d.Pay_Sheet_Id
		and zz.Eor_Employee_Id = d.Eor_Employee_Id
group by 
	paysht.Check_Number
	,paysht.Pay_Date
	,emas.SSN
	,corp.Corp_Name
	,b.cfwt
	,concat(emas.Last_Name,', ',emas.First_Name) 
	,concat(eadd.Addr_Line_1,' ',isnull(eadd.Addr_Line_2,'')) 
	,eadd.City
	,eadd.State
	,eadd.Zip
	,eadd.Country
	,c.can_amt
	,d.ws
	,d.we
	,d.dy
	,loc.Loc_Code
	,b.Batch_Id
	,REPLACE(REPLACE(isnull(b.Comment,''), char(10), ''),char(9),'')
order by 
	[Employee Name]
	,SSN
	,[Check Date]
	,[Check #]	
	,[Work Province]	;
	
create table #temp(startdate date, enddate date, rep_name varchar(100))
insert into #temp values( Case when @P_Start_Date is null then @V_Start else @P_Start_Date end ,
					  Case when @P_End_Date is null then @V_End else @P_End_Date end, 'Canda Deduction - Ops Report')
select * from #temp	

--Droping Temp Tabels 
IF OBJECT_ID('tempdb..#temp') IS NOT NULL
DROP TABLE #temp
IF OBJECT_ID('tempdb..#can') IS NOT NULL
DROP TABLE #can
IF OBJECT_ID('tempdb..#b') IS NOT NULL
DROP TABLE #b
IF OBJECT_ID('tempdb..#d') IS NOT NULL
DROP TABLE #d

End