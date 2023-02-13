SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
Create Procedure [fmsplus].[fms_rp_bmp_insurance_ded_quarterly_rpt]
@P_Start_Date datetime,
@P_End_Date datetime
As

-------------------------------------------------------------------------------

-- 1st Quarter: check dates ranging from January 1 to March 31
-- 2st Quarter: check dates ranging from April 1 to June 30
-- 3rd Quarter: check dates ranging from July 1 to September30
-- 4th Quarter: check dates ranging from October 1 to December 31

-------------------------------------------------------------------------------
begin
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED; 

DECLARE @V_Start DATE ;
DECLARE @V_End DATE ;
SET @V_Start = DATEADD(qq, DATEDIFF(qq, 0, GETDATE()) - 1, 0) ; -- first of previous month OR beginning of quarter
SET @V_End = DATEADD(dd, -1, DATEADD(qq, DATEDIFF(qq, 0, GETDATE()), 0)) ; -- end of previous month OR end of quarter


-- Deduction total per pay sheet
SELECT  
	paysht.Eor_Employee_Id
	,emas.ssn
	,emas.last_name 
	,emas.first_name
	,paysht.Pay_Sheet_Id
	,paysht.pay_date
	,paysht.check_number
	,proj.Proj_Name
	,ded.tk2_val AS showid
	,SUM(ded.amount) dedamt
INTO #dedinfo
FROM 
	capspay.pr_invoice_group igrp
INNER JOIN 
	capspay.ps_pay_sheet paysht
		ON igrp.Invoice_Group_Id = paysht.Invoice_Group_Id
		AND igrp.is_Deleted = 0 
		AND igrp.is_error = 0
		AND igrp.is_sent_to_accounting = 1
		AND paysht.is_Deleted = 0
INNER JOIN 
	capspay.tc_timecard_header hed
		ON paysht.Pay_Sheet_Id = hed.Pay_Sheet_Id
		AND hed.is_Deleted = 0
INNER JOIN 
	capspay.tc_timecard_deduction ded
		ON hed.timecard_header_id = ded.Timecard_Header_Id
		AND ded.is_Deleted = 0
INNER JOIN 
	capspay.pr_deduction_type dedty
		ON ded.Deduction_Type_Id = dedty.Deduction_Type_Id
INNER JOIN 
	capspay.cl_client cli 
		ON igrp.Client_Id = cli.Client_Id
inner join 
	capspay.cl_project proj
		on igrp.project_id = proj.project_id
inner join
	capspay.eo_eor_employee emp
		on paysht.eor_employee_id = emp.eor_employee_id 
inner join 
	capspay.eo_eor_employee_master emas
		on emp.eor_employee_master_id = emas.eor_employee_master_id
WHERE 
	cli.Client_Billing_Pool_Id = 94
	and 
	cli.Am_Customer_Num != 'bcon01'
	AND 
	(dedty.deduction_type like 'VIS%'
	or
	dedty.Deduction_Type like 'MED%'
	or
	dedty.Deduction_Type like 'DENT%')
	AND 
	igrp.pay_date BETWEEN (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
	AND 
	ded.is_not_taken = 0
GROUP BY 
	paysht.Eor_Employee_Id
	,emas.ssn
	,emas.last_name 
	,emas.first_name
	,paysht.Pay_Sheet_Id
	,paysht.pay_date
	,paysht.check_number
	,proj.Proj_Name
	,ded.tk2_val 
	;


-- Gross per check
select
	zz.Eor_Employee_Id
	,zz.Pay_Sheet_Id
	,zz.Project_Id
	,emas.last_name
	,emas.first_name
	,emas.SSN
	,zz.pay_date 
	,zz.Check_Number
	,zz.Invoice_Num
	,zz.Tk2_Val as showid
	,proj.proj_name
	,sum(zz.gross) gross
into #gross
from
(
SELECT  
	paysht.Eor_Employee_Id
	,paysht.pay_sheet_id
	,paysht.pay_date
	,inv.Invoice_Num
	,paysht.check_number 
	,igrp.project_id
	,tcg.Tk2_Val
	,sum(tcg.g_gross) gross
FROM 
	capspay.pr_invoice_group igrp
INNER JOIN
	capspay.ps_pay_sheet paysht 
		ON igrp.invoice_group_id = paysht.invoice_group_id
		AND paysht.is_Deleted = 0
		AND igrp.is_Deleted = 0
		AND igrp.is_error = 0
		AND igrp.is_sent_to_accounting = 1
INNER JOIN 
	capspay.pr_invoice inv
		ON igrp.Invoice_Group_Id = inv.Invoice_Group_Id
		AND inv.is_Deleted = 0
INNER JOIN
	capspay.tc_timecard_header hed
		on paysht.Pay_Sheet_Id = hed.Pay_Sheet_Id
		and hed.Is_Deleted = 0
inner join 
	CapsPay.vw_tc_timecard_gross tcg
		on hed.timecard_header_id = tcg.timecard_header_id
		and tcg.is_deleted = 0
INNER JOIN
	capspay.cl_client cli 
		ON igrp.Client_Id = cli.Client_Id
WHERE
	cli.Client_Billing_Pool_Id = 94
	and 
	cli.Am_Customer_Num != 'bcon01'
	AND 
	igrp.pay_date BETWEEN (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
GROUP BY 
	paysht.Eor_Employee_Id
	,paysht.pay_sheet_id
	,paysht.pay_date
	,inv.Invoice_Num
	,paysht.check_number 
	,igrp.project_id
	,tcg.Tk2_Val

union all 

SELECT  
	paysht.Eor_Employee_Id
	,paysht.pay_sheet_id
	,paysht.pay_date
	,inv.Invoice_Num
	,paysht.check_number 
	,igrp.project_id
	,tce.Tk2_Val
	,sum(tce.Expense_Amount) gross
FROM 
	capspay.pr_invoice_group igrp
INNER JOIN
	capspay.ps_pay_sheet paysht 
		ON igrp.invoice_group_id = paysht.invoice_group_id
		AND paysht.is_Deleted = 0
		AND igrp.is_Deleted = 0
		AND igrp.is_error = 0
		AND igrp.is_sent_to_accounting = 1
INNER JOIN 
	capspay.pr_invoice inv
		ON igrp.Invoice_Group_Id = inv.Invoice_Group_Id
		AND inv.is_Deleted = 0
INNER JOIN
	capspay.tc_timecard_header hed
		on paysht.Pay_Sheet_Id = hed.Pay_Sheet_Id
		and hed.Is_Deleted = 0
inner join 
	CapsPay.vw_tc_expense tce
		on hed.timecard_header_id = tce.timecard_header_id
		and tce.is_deleted = 0
INNER JOIN
	capspay.cl_client cli 
		ON igrp.Client_Id = cli.Client_Id
WHERE
	cli.Client_Billing_Pool_Id = 94
	and 
	cli.Am_Customer_Num != 'bcon01'
	AND 
	igrp.pay_date BETWEEN (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
GROUP BY 
	paysht.Eor_Employee_Id
	,paysht.pay_sheet_id
	,paysht.pay_date
	,inv.Invoice_Num
	,paysht.check_number 
	,igrp.project_id
	,tce.Tk2_Val

union all 

SELECT  
	paysht.Eor_Employee_Id
	,paysht.pay_sheet_id
	,paysht.pay_date
	,inv.Invoice_Num
	,paysht.check_number 
	,igrp.project_id
	,tco.Tk2_Val
	,sum(tco.Other_Pay_Total_Gross) gross
FROM 
	capspay.pr_invoice_group igrp
INNER JOIN
	capspay.ps_pay_sheet paysht 
		ON igrp.invoice_group_id = paysht.invoice_group_id
		AND paysht.is_Deleted = 0
		AND igrp.is_Deleted = 0
		AND igrp.is_error = 0
		AND igrp.is_sent_to_accounting = 1
INNER JOIN 
	capspay.pr_invoice inv
		ON igrp.Invoice_Group_Id = inv.Invoice_Group_Id
		AND inv.is_Deleted = 0
INNER JOIN
	capspay.tc_timecard_header hed
		on paysht.Pay_Sheet_Id = hed.Pay_Sheet_Id
		and hed.Is_Deleted = 0
inner join 
	CapsPay.vw_Tc_Other_Pay tco
		on hed.timecard_header_id = tco.timecard_header_id
		and tco.is_deleted = 0
INNER JOIN
	capspay.cl_client cli 
		ON igrp.Client_Id = cli.Client_Id
WHERE
	cli.Client_Billing_Pool_Id = 94
	and 
	cli.Am_Customer_Num != 'bcon01'
	AND 
	igrp.pay_date BETWEEN (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
GROUP BY 
	paysht.Eor_Employee_Id
	,paysht.pay_sheet_id
	,paysht.pay_date
	,inv.Invoice_Num
	,paysht.check_number 
	,igrp.project_id
	,tco.Tk2_Val
) zz
inner join 
	capspay.Eo_Eor_Employee emp
		on zz.eor_employee_id = emp.eor_employee_id
inner join 
	capspay.eo_eor_employee_master emas
		on emp.eor_employee_master_id = emas.eor_employee_master_id
inner join 
	capspay.cl_project proj 
		on zz.project_id = proj.project_id
group by 
	zz.Eor_Employee_Id
	,zz.Pay_Sheet_Id
	,zz.Project_Id
	,emas.last_name
	,emas.first_name
	,emas.SSN
	,zz.pay_date 
	,zz.Check_Number
	,zz.Invoice_Num
	,zz.Tk2_Val 
	,proj.proj_name
	,Tk2_Val
	;


-- Last date worked by pay sheet
select
	Eor_Employee_Id
	,Pay_Sheet_Id
	,Tk2_Val
	,max(edate) workenddate
into #days
from
(
SELECT  
	paysht.Eor_Employee_Id
	,paysht.pay_sheet_id
	,tcg.Tk2_Val
	,max(tcg.Work_End_Date) edate
FROM 
	capspay.pr_invoice_group igrp
INNER JOIN
	capspay.ps_pay_sheet paysht 
		ON igrp.invoice_group_id = paysht.invoice_group_id
		AND paysht.is_Deleted = 0
		AND igrp.is_Deleted = 0
		AND igrp.is_error = 0
		AND igrp.is_sent_to_accounting = 1
INNER JOIN 
	capspay.pr_invoice inv
		ON igrp.Invoice_Group_Id = inv.Invoice_Group_Id
		AND inv.is_Deleted = 0
INNER JOIN
	capspay.tc_timecard_header hed
		on paysht.Pay_Sheet_Id = hed.Pay_Sheet_Id
		and hed.Is_Deleted = 0
inner join 
	CapsPay.vw_tc_timecard_gross tcg
		on hed.timecard_header_id = tcg.timecard_header_id
		and tcg.is_deleted = 0
INNER JOIN
	capspay.cl_client cli 
		ON igrp.Client_Id = cli.Client_Id
WHERE
	cli.Client_Billing_Pool_Id = 94
	and 
	cli.Am_Customer_Num != 'bcon01'
	AND 
	igrp.pay_date BETWEEN (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
GROUP BY 
	paysht.Eor_Employee_Id
	,paysht.pay_sheet_id
	,tcg.Tk2_Val

union all 

SELECT  
	paysht.Eor_Employee_Id
	,paysht.pay_sheet_id
	,tce.Tk2_Val
	,max(tce.Expense_Date) edate
FROM 
	capspay.pr_invoice_group igrp
INNER JOIN
	capspay.ps_pay_sheet paysht 
		ON igrp.invoice_group_id = paysht.invoice_group_id
		AND paysht.is_Deleted = 0
		AND igrp.is_Deleted = 0
		AND igrp.is_error = 0
		AND igrp.is_sent_to_accounting = 1
INNER JOIN 
	capspay.pr_invoice inv
		ON igrp.Invoice_Group_Id = inv.Invoice_Group_Id
		AND inv.is_Deleted = 0
INNER JOIN
	capspay.tc_timecard_header hed
		on paysht.Pay_Sheet_Id = hed.Pay_Sheet_Id
		and hed.Is_Deleted = 0
inner join 
	CapsPay.vw_tc_expense tce
		on hed.timecard_header_id = tce.timecard_header_id
		and tce.is_deleted = 0
INNER JOIN
	capspay.cl_client cli 
		ON igrp.Client_Id = cli.Client_Id
WHERE
	cli.Client_Billing_Pool_Id = 94
	and 
	cli.Am_Customer_Num != 'bcon01'
	AND 
	igrp.pay_date BETWEEN (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
GROUP BY 
	paysht.Eor_Employee_Id
	,paysht.pay_sheet_id
	,tce.Tk2_Val

union all 

SELECT  
	paysht.Eor_Employee_Id
	,paysht.pay_sheet_id
	,tco.Tk2_Val
	,max(tco.Other_Pay_Date) edate
FROM 
	capspay.pr_invoice_group igrp
INNER JOIN
	capspay.ps_pay_sheet paysht 
		ON igrp.invoice_group_id = paysht.invoice_group_id
		AND paysht.is_Deleted = 0
		AND igrp.is_Deleted = 0
		AND igrp.is_error = 0
		AND igrp.is_sent_to_accounting = 1
INNER JOIN 
	capspay.pr_invoice inv
		ON igrp.Invoice_Group_Id = inv.Invoice_Group_Id
		AND inv.is_Deleted = 0
INNER JOIN
	capspay.tc_timecard_header hed
		on paysht.Pay_Sheet_Id = hed.Pay_Sheet_Id
		and hed.Is_Deleted = 0
inner join 
	CapsPay.vw_Tc_Other_Pay tco
		on hed.timecard_header_id = tco.timecard_header_id
		and tco.is_deleted = 0
INNER JOIN
	capspay.cl_client cli 
		ON igrp.Client_Id = cli.Client_Id
WHERE
	cli.Client_Billing_Pool_Id = 94
	and 
	cli.Am_Customer_Num != 'bcon01'
	AND 
	igrp.pay_date BETWEEN (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
GROUP BY 
	paysht.Eor_Employee_Id
	,paysht.pay_sheet_id
	,tco.Tk2_Val
) zz
group by 
	Eor_Employee_Id
	,Pay_Sheet_Id
	,Tk2_Val
	;


-- FINAL QUERY
SELECT
	ded.last_name AS 'Last Name'
	,ded.first_name AS 'First Name'
	,ded.SSN 
	,ded.Proj_Name AS 'Project Name'
	,ded.showid AS 'Show ID'
	,d.workenddate 'Work Ending Date'
	,CONVERT(DATE,DATEADD(wk,DATEDIFF(wk,0,d.workenddate),5),110) AS 'Week Ending Date'
	,gr.gross AS 'Gross'
	,ded.dedamt AS 'Ded Amt'
	,ded.check_number AS 'Check #'
	,ded.pay_date AS 'Pay Date'
FROM 
	#dedinfo ded
LEFT JOIN 
	#gross gr
		ON ded.Eor_Employee_Id = gr.Eor_Employee_Id
		AND ded.Pay_Sheet_Id = gr.Pay_Sheet_Id 
		AND ded.showid = gr.showid
left join 
	#days d
		on ded.Eor_Employee_Id = d.Eor_Employee_Id
		and ded.Pay_Sheet_Id = d.Pay_Sheet_Id
		and ded.showid = d.Tk2_Val
ORDER BY 
	ded.last_name
	,ded.first_name
	,ded.SSN
	,ded.Proj_Name
	,ded.pay_date
	,ded.check_number
	,gr.showid
	,d.workenddate
	,CONVERT(DATE,DATEADD(wk,DATEDIFF(wk,0,d.workenddate),5),110)
	,gr.gross
	,ded.dedamt
	;


create table #temp(startdate date, enddate date, rep_name varchar(100))
insert into #temp values( Case when @P_Start_Date is null then @V_Start else @P_Start_Date end ,
					  Case when @P_End_Date is null then @V_End else @P_End_Date end, 'BMP Insurance Ded Quarterly Report')
select * from #temp

--Droping Temp Tabels 
IF OBJECT_ID('tempdb..#temp') IS NOT NULL
DROP TABLE #temp
IF OBJECT_ID('tempdb..#dedinfo') IS NOT NULL
DROP TABLE #dedinfo
IF OBJECT_ID('tempdb..#gross') IS NOT NULL
DROP TABLE #gross
IF OBJECT_ID('tempdb..#days') IS NOT NULL
DROP TABLE #days

End;