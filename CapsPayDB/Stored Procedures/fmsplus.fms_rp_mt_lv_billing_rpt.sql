SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [fmsplus].[fms_rp_mt_lv_billing_rpt]
AS
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED; 

Begin
print 1;
/*
SELECT * INTO #billing FROM OPENQUERY(ls_am8,'
SELECT 
	zz.ccustno
	,SUM(zz.nsalesamt) AS billing
FROM
(
	SELECT 
		capsuniv..arinvc.nsalesamt
		,capsuniv..arinvc.ccustno 
	FROM
		capsuniv..arinvc 
	INNER JOIN 
		capsuniv..arcust 
			ON capsuniv..arinvc.ccustno = capsuniv..arcust.ccustno
	WHERE 
		capsuniv..arinvc.dinvoice BETWEEN DATEADD(D,-8,GETDATE()) AND DATEADD(D,-2,GETDATE())

	UNION ALL 

	SELECT
		capsuniv..arinvch.nsalesamt
		,capsuniv..arinvch.ccustno
	FROM
		capsuniv..arinvch 
	INNER JOIN 
		capsuniv..arcust 
			ON capsuniv..arinvch.ccustno = capsuniv..arcust.ccustno
	WHERE 
		capsuniv..arinvch.dinvoice BETWEEN DATEADD(D,-8,GETDATE()) AND DATEADD(D,-2,GETDATE())
	
	UNION ALL

	SELECT 
		payroll..arinvc.nsalesamt
		,payroll..arinvc.ccustno 
	FROM
		payroll..arinvc 
	INNER JOIN 
		payroll..arcust 
			ON payroll..arinvc.ccustno = payroll..arcust.ccustno
	WHERE 
		payroll..arinvc.dinvoice BETWEEN DATEADD(D,-8,GETDATE()) AND DATEADD(D,-2,GETDATE())

	UNION ALL 

	SELECT
		payroll..arinvch.nsalesamt
		,payroll..arcust.ccompany
	FROM
		payroll..arinvch 
	INNER JOIN 
		payroll..arcust 
			ON payroll..arinvch.ccustno = payroll..arcust.ccustno
	WHERE 
		payroll..arinvch.dinvoice BETWEEN DATEADD(D,-8,GETDATE()) AND DATEADD(D,-2,GETDATE())
) zz
GROUP BY 
	zz.ccustno
ORDER BY
	zz.ccustno')


--SELECT * into #temp 

SELECT
	cli.Am_Customer_Num
	,REPLACE(cli.Client_Name, CHAR(9), '') AS client_name
	,MIN(igrp.Pay_Date) AS invdate into #temp 
FROM
	capspay.pr_invoice_group igrp
INNER JOIN
	capspay.ps_pay_sheet paysht
		ON igrp.Invoice_Group_Id = paysht.Invoice_Group_Id
		AND igrp.Is_Sent_To_Accounting = 1
		AND igrp.Is_Error = 0
		AND igrp.Is_Deleted = 0 
		AND paysht.Is_Deleted = 0
INNER JOIN
	capspay.cl_client cli
		ON igrp.Client_Id = cli.Client_Id
		AND cli.Is_Deleted = 0
INNER JOIN
	capspay.ax_product_line prod
		ON cli.Product_Line_Id = prod.Product_Line_Id
WHERE
	prod.Product_Line IN ('MT', 'LV')
GROUP BY
	cli.Am_Customer_Num
	,REPLACE(cli.Client_Name, CHAR(9), '') 
ORDER BY
	cli.Am_Customer_Num


--SELECT * INTO #main 
SELECT
	zz.product_line
	,zz.am_customer_num
	,zz.client_name
	,zz.created_on
	,DATEADD(D,-8,GETDATE()) AS startdate
	,DATEADD(D,-2,GETDATE()) AS enddate
	,SUM(zz.wages) AS wages
	,SUM(zz.corpwages) AS corpwages
	,SUM(zz.artistpay) AS artistpay INTO #main 
FROM (
SELECT
	prod.Product_Line
	,cli.Am_Customer_Num
	,REPLACE(cli.Client_Name, CHAR(9), '') AS client_name
	,cli.Created_On
	,CASE WHEN (emp.Employee_Type_Id != '2' AND tcg.Is_Taxable = '1' 
		 AND 	capspay.pr_pay_type.Is_Artist = 0)
		THEN tcg.G_Gross
		ELSE 0 END AS wages
	,CASE WHEN (emp.Employee_Type_Id = '2' AND tcg.Is_Taxable = '1' 
		 AND capspay.pr_pay_type.Is_Artist = 0)
		THEN tcg.G_Gross
		ELSE 0 END AS corpwages
	,CASE WHEN capspay.pr_pay_type.Is_Artist = '1'
		THEN tcg.G_Gross
		ELSE 0 END AS artistpay
FROM
	 capspay.pr_invoice_group igrp
INNER JOIN
	 capspay.ps_pay_sheet payshst
		ON igrp.Invoice_Group_Id = payshst.Invoice_Group_Id
		AND igrp.Is_Sent_To_Accounting = 1
		AND igrp.Is_Error = 0
		AND igrp.Is_Deleted = 0 
		AND payshst.Is_Deleted = 0
INNER JOIN
	 capspay.tc_timecard_header hed
		ON payshst.Pay_Sheet_Id = hed.Pay_Sheet_Id
		AND hed.Is_Deleted = 0
INNER JOIN
	 capspay.tc_timecard_gross tcg
		ON hed.Timecard_Header_Id = tcg.Timecard_Header_Id
		AND tcg.Is_Deleted = 0
INNER JOIN
	 capspay.cl_client cli
		ON igrp.Client_Id = cli.Client_Id
		AND cli.Is_Deleted = 0
INNER JOIN
	 capspay.ax_product_line prod
		ON cli.Product_Line_Id = prod.Product_Line_Id
INNER JOIN
	 capspay.eo_eor_employee emp
		ON emp.Eor_Employee_Id = payshst.Eor_Employee_Id
		AND emp.Is_Deleted = 0
INNER JOIN
	 capspay.eo_eor_employee_master emas
		ON emas.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id
		AND emas.Is_Deleted = 0 
INNER JOIN
	 capspay.pr_pay_type 
		ON capspay.Pr_Pay_Type.Pay_Type_Id = tcg.Pay_Type_Id
WHERE
	prod.Product_Line IN ('MT', 'LV')
	AND
	igrp.Pay_Date BETWEEN DATEADD(D,-8,GETDATE()) AND DATEADD(D,-2,GETDATE())

UNION ALL 

SELECT
	prod.Product_Line
	,cli.Am_Customer_Num
	,REPLACE(cli.Client_Name, CHAR(9), '') AS client_name
	,cli.Created_On
	,CASE WHEN (emp.Employee_Type_Id != '2' AND tce.Is_Taxable = '1'
		 AND 	capspay.pr_pay_type.Is_Artist = 0)
		THEN tce.Expense_Amount
		ELSE 0 END AS wages
	,CASE WHEN (emp.Employee_Type_Id = '2' AND tce.Is_Taxable = '1' 
		 AND capspay.pr_pay_type.Is_Artist = 0)
		THEN tce.Expense_Amount
		ELSE 0 END AS corpwages
	,CASE WHEN capspay.pr_pay_type.Is_Artist = '1'
		THEN tce.Expense_Amount
		ELSE 0 END AS artistpay
FROM
	 capspay.pr_invoice_group igrp
INNER JOIN
	 capspay.ps_pay_sheet payshst
		ON igrp.Invoice_Group_Id = payshst.Invoice_Group_Id
		AND igrp.Is_Sent_To_Accounting = 1
		AND igrp.Is_Error = 0
		AND igrp.Is_Deleted = 0 
		AND payshst.Is_Deleted = 0
INNER JOIN
	 capspay.tc_timecard_header hed
		ON payshst.Pay_Sheet_Id = hed.Pay_Sheet_Id
		AND hed.Is_Deleted = 0
INNER JOIN
	 capspay.tc_expense tce
		ON hed.Timecard_Header_Id = tce.Timecard_Header_Id
		AND tce.Is_Deleted = 0
INNER JOIN
	 capspay.cl_client cli
		ON igrp.Client_Id = cli.Client_Id
		AND cli.Is_Deleted = 0
INNER JOIN
	 capspay.ax_product_line prod
		ON cli.Product_Line_Id = prod.Product_Line_Id
INNER JOIN
	 capspay.eo_eor_employee emp
		ON emp.Eor_Employee_Id = payshst.Eor_Employee_Id
		AND emp.Is_Deleted = 0
INNER JOIN
	 capspay.eo_eor_employee_master emas
		ON emas.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id
		AND emas.Is_Deleted = 0 
INNER JOIN
	 capspay.pr_pay_type 
		ON capspay.Pr_Pay_Type.Pay_Type_Id = tce.Pay_Type_Id
WHERE
	prod.Product_Line IN ('MT', 'LV')
	AND
	igrp.Pay_Date BETWEEN DATEADD(D,-8,GETDATE()) AND DATEADD(D,-2,GETDATE())

UNION ALL 

SELECT
	prod.Product_Line
	,cli.Am_Customer_Num
	,REPLACE(cli.Client_Name, CHAR(9), '') AS client_name
	,cli.Created_On
	,CASE WHEN (emp.Employee_Type_Id != '2' AND tco.Is_Taxable = '1' 
		 AND 	capspay.pr_pay_type.Is_Artist = 0)
		THEN tco.Other_Pay_Total_Gross
		ELSE 0 END AS wages
	,CASE WHEN (emp.Employee_Type_Id = '2' AND tco.Is_Taxable = '1' 
		 AND capspay.pr_pay_type.Is_Artist = 0)
		THEN tco.Other_Pay_Total_Gross
		ELSE 0 END AS corpwages
	,CASE WHEN capspay.pr_pay_type.Is_Artist = '1'
		THEN tco.Other_Pay_Total_Gross
		ELSE 0 END AS artistpay
FROM
	 capspay.pr_invoice_group igrp
INNER JOIN
	 capspay.ps_pay_sheet payshst
		ON igrp.Invoice_Group_Id = payshst.Invoice_Group_Id
		AND igrp.Is_Sent_To_Accounting = 1
		AND igrp.Is_Error = 0
		AND igrp.Is_Deleted = 0 
		AND payshst.Is_Deleted = 0
INNER JOIN
	 capspay.tc_timecard_header hed
		ON payshst.Pay_Sheet_Id = hed.Pay_Sheet_Id
		AND hed.Is_Deleted = 0
INNER JOIN
	 capspay.tc_other_pay tco
		ON hed.Timecard_Header_Id = tco.Timecard_Header_Id
		AND tco.Is_Deleted = 0
INNER JOIN
	 capspay.cl_client cli
		ON igrp.Client_Id = cli.Client_Id
		AND cli.Is_Deleted = 0
INNER JOIN
	 capspay.ax_product_line prod
		ON cli.Product_Line_Id = prod.Product_Line_Id
INNER JOIN
	 capspay.eo_eor_employee emp
		ON emp.Eor_Employee_Id = payshst.Eor_Employee_Id
		AND emp.Is_Deleted = 0
INNER JOIN
	 capspay.eo_eor_employee_master emas
		ON emas.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id
		AND emas.Is_Deleted = 0 
INNER JOIN
	 capspay.pr_pay_type 
		ON capspay.Pr_Pay_Type.Pay_Type_Id = tco.Pay_Type_Id
WHERE
	prod.Product_Line IN ('MT', 'LV')
	AND
	igrp.Pay_Date BETWEEN DATEADD(D,-8,GETDATE()) AND DATEADD(D,-2,GETDATE())
) zz
GROUP BY
	zz.product_line
	,zz.am_customer_num
	,zz.client_name
	,zz.created_on


--INSERT INTO mt_lv_billing
SELECT
	#main.product_line 
	,#main.am_customer_num 
	,#main.Client_Name 
	,#main.created_on as create_date
	,CONCAT(CONVERT(VARCHAR,#main.startdate,101),' - ',CONVERT(VARCHAR,#main.enddate,101)) AS date_range
	,#temp.invdate
	,#main.wages
	,#main.corpwages
	,#main.artistpay
	,#billing.billing
	,CONVERT(DATE,GETDATE()) AS report_date
FROM #main
INNER JOIN 
	#temp ON #main.am_customer_num = #temp.am_customer_num
INNER JOIN 
	#billing ON #main.am_customer_num = #billing.ccustno
ORDER BY 
	#main.Client_Name
	,#main.am_customer_num
	;

--Droping Temp Tabels 
IF OBJECT_ID('tempdb..#billing') IS NOT NULL
DROP TABLE #billing
IF OBJECT_ID('tempdb..#temp') IS NOT NULL
DROP TABLE #temp
IF OBJECT_ID('tempdb..#main') IS NOT NULL
DROP TABLE #main
*/
End