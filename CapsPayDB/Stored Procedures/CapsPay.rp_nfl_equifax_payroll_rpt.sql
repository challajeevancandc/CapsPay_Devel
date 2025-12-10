SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
Create Procedure [Capspay].[rp_nfl_equifax_payroll_rpt]
As
Begin
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

-- PAYROLL INFORMATION

--exec [Capspay].[rp_nfl_equifax_payroll_rpt]

--Droping Temp Tables 
IF OBJECT_ID('tempdb..#baseinfo') IS NOT NULL
DROP TABLE #baseinfo
IF OBJECT_ID('tempdb..#strate') IS NOT NULL
DROP TABLE #strate
IF OBJECT_ID('tempdb..#othrate') IS NOT NULL
DROP TABLE #othrate
IF OBJECT_ID('tempdb..#netinfo') IS NOT NULL
DROP TABLE #netinfo
IF OBJECT_ID('tempdb..#grossinfo') IS NOT NULL
DROP TABLE #grossinfo
IF OBJECT_ID('tempdb..#hrsinfo') IS NOT NULL
DROP TABLE #hrsinfo
IF OBJECT_ID('tempdb..#payrolldetail') IS NOT NULL
DROP TABLE #payrolldetail

SELECT DISTINCT
	ps_ps.Eor_employee_id
	,mast.SSN
	,pr_ig.pay_date
	,inv.Invoice_Num
	,ps_ps.check_number
	,MIN(tcgross.work_start_date) AS workstart
	,MAX(tcgross.work_end_date) AS workend
	,CASE
		WHEN eo_emp.pay_frequency = 'W' THEN 'WY'
		WHEN eo_emp.pay_frequency = 'M' THEN 'MY'
		WHEN eo_emp.pay_frequency = 'BW' THEN 'BW'
		WHEN eo_emp.pay_frequency = 'SM' THEN 'SM'
		WHEN eo_emp.pay_frequency = 'D' THEN 'WY'
		WHEN eo_emp.pay_frequency = 'Q' THEN 'QY'
		WHEN eo_emp.pay_frequency = 'SM' THEN 'SM'
		ELSE 'WY'
		END AS pay_frequency
	,CASE
		WHEN tched.Timecard_Header_Adjusted_From_Id IS NULL
		THEN 'N'
		ELSE 'Y'
		END AS adjstat
	,ps_ps.Pay_Sheet_Id
into #baseinfo
FROM
	CapsPay.Pr_Invoice_Group pr_ig
INNER JOIN CapsPay.Pr_Invoice inv ON inv.Invoice_Group_Id = pr_ig.Invoice_Group_Id and inv.Is_Deleted = 0
INNER JOIN
	CapsPay.Ps_Pay_Sheet ps_ps ON pr_ig.Invoice_Group_Id = ps_ps.Invoice_Group_Id
		AND ps_ps.Is_Deleted = 0
		AND pr_ig.is_error = 0
		AND pr_ig.is_sent_to_accounting = 1
INNER JOIN
	CapsPay.Tc_Timecard_Header tched ON ps_ps.Pay_Sheet_id = tched.Pay_Sheet_Id
										and tched.Is_Deleted = 0
INNER JOIN
	CapsPay.vw_tc_timecard_gross tcgross ON tched.Timecard_Header_Id = tcgross.Timecard_Header_Id
										and tcgross.is_deleted = 0
INNER JOIN
	CapsPay.Cl_Client cl_c ON pr_ig.Client_Id = cl_c.Client_Id
		AND cl_c.Is_Deleted = 0
INNER JOIN
	CapsPay.eo_eor_employee eo_emp ON ps_ps.Eor_Employee_Id = eo_emp.Eor_Employee_Id AND eo_emp.Is_Deleted =0
INNER JOIN
	CapsPay.Eo_Eor_employee_master mast	ON eo_emp.eor_employee_master_id = mast.eor_employee_master_id AND mast.Is_Deleted =0
WHERE  pr_ig.Is_Deleted = 0 AND
	(cl_c.Client_Parent_Id = 17203 or cl_c.am_customer_num = 'TTC513')
	--AND tcgross.work_start_date BETWEEN dateadd(d,-60,cast(getdate()as date)) and cast(getdate() as date)
	--AND tcgross.work_end_date BETWEEN dateadd(d,-60,cast(getdate()as date)) and cast(getdate() as date)
	AND pr_ig.Pay_Date BETWEEN dateadd(d,-7,cast(getdate()as date)) and dateadd(d,-1,cast(getdate() as date))
GROUP BY
	ps_ps.Eor_Employee_Id
	,mast.SSN
	,pr_ig.pay_date
	,inv.Invoice_Num
	,ps_ps.check_number
	,CASE
		WHEN eo_emp.pay_frequency = 'W' THEN 'WY'
		WHEN eo_emp.pay_frequency = 'M' THEN 'MY'
		WHEN eo_emp.pay_frequency = 'BW' THEN 'BW'
		WHEN eo_emp.pay_frequency = 'SM' THEN 'SM'
		WHEN eo_emp.pay_frequency = 'D' THEN 'WY'
		WHEN eo_emp.pay_frequency = 'Q' THEN 'QY'
		WHEN eo_emp.pay_frequency = 'SM' THEN 'SM'
		ELSE 'WY'
		END 
	,CASE
		WHEN tched.Timecard_Header_Adjusted_From_Id IS NULL
		THEN 'N'
		ELSE 'Y'
		END
		,ps_ps.Pay_Sheet_Id
	;
	


SELECT
	ps_ps.Eor_Employee_Id
	,ps_ps.Pay_Sheet_Id
 	,MAX(tcgross.G_Calc_Pay_Rate) AS payrate
	,pr_pt.description
  	,CASE 
		WHEN tched.rate_units = 'H' THEN 'HY' 
		WHEN tched.rate_units = 'D' THEN 'DY'
		WHEN tched.rate_units = 'W' THEN 'WY'
		ELSE ''
		END AS paytype
into #strate
FROM
	CapsPay.Pr_Invoice_Group pr_ig
INNER JOIN
	CapsPay.Ps_Pay_Sheet ps_ps ON pr_ig.Invoice_Group_Id = ps_ps.Invoice_Group_Id
		AND ps_ps.Is_Deleted = 0
		AND pr_ig.is_error = 0
		AND pr_ig.is_sent_to_accounting = 1
INNER JOIN
	CapsPay.Tc_Timecard_Header tched ON ps_ps.Pay_Sheet_id = tched.Pay_Sheet_Id
										and tched.Is_Deleted = 0
INNER JOIN
	CapsPay.vw_tc_timecard_gross tcgross ON tched.Timecard_Header_Id = tcgross.Timecard_Header_Id
										and tcgross.is_deleted = 0
INNER JOIN
	CapsPay.Pr_Pay_Type pr_pt ON tcgross.Pay_Type_id = pr_pt.Pay_Type_Id AND pr_pt.Is_Deleted = 0
INNER JOIN
	CapsPay.cl_client cl_c ON pr_ig.Client_id = cl_c.Client_id AND cl_c.Is_Deleted = 0
WHERE pr_ig.Is_Deleted = 0 AND
	(cl_c.Client_Parent_Id = 17203 or cl_c.am_customer_num = 'TTC513')
	--AND tcgross.work_start_date BETWEEN dateadd(d,-60,cast(getdate()as date)) and cast(getdate() as date)
	--AND tcgross.work_end_date BETWEEN dateadd(d,-60,cast(getdate()as date)) and cast(getdate() as date)
	AND pr_ig.Pay_Date BETWEEN dateadd(d,-7,cast(getdate()as date)) and dateadd(d,-1,cast(getdate() as date))
 	AND pr_pt.Pay_Type_Id IN (1535,1680,1853)
GROUP BY
	ps_ps.Eor_Employee_Id
	,ps_ps.Pay_Sheet_Id
	,pr_pt.description
  	,CASE 
		WHEN tched.rate_units = 'H' THEN 'HY' 
		WHEN tched.rate_units = 'D' THEN 'DY'
		WHEN tched.rate_units = 'W' THEN 'WY'
		ELSE ''
		END
	;
	
--	

SELECT
	ps_ps.Eor_Employee_Id
	,ps_ps.Pay_Sheet_Id
 	,MAX(tcgross.G_Calc_Pay_Rate) AS payrate
  	,CASE 
		WHEN tched.rate_units = 'H' THEN 'HY' 
		WHEN tched.rate_units = 'D' THEN 'DY'
		WHEN tched.rate_units = 'W' THEN 'WY'
		ELSE ''
		END AS paytype
into #othrate
FROM
	CapsPay.Pr_Invoice_Group pr_ig
INNER JOIN
	CapsPay.Ps_Pay_Sheet ps_ps ON pr_ig.Invoice_Group_Id = ps_ps.Invoice_Group_Id
		AND ps_ps.Is_Deleted = 0
		AND pr_ig.is_error = 0
		AND pr_ig.is_sent_to_accounting = 1
INNER JOIN
	CapsPay.Tc_Timecard_Header tched	ON ps_ps.Pay_Sheet_id = tched.Pay_Sheet_Id
										and tched.Is_Deleted = 0
INNER JOIN
	CapsPay.vw_tc_timecard_gross tcgross	ON tched.Timecard_Header_Id = tcgross.Timecard_Header_Id
										and tcgross.is_deleted = 0
INNER JOIN
	CapsPay.Pr_Pay_Type pr_pt ON tcgross.Pay_Type_id = pr_pt.Pay_Type_Id AND pr_pt.Is_Deleted = 0
INNER JOIN
	CapsPay.cl_client cl_c ON pr_ig.Client_id = cl_c.Client_id AND cl_c.Is_Deleted = 0
WHERE pr_ig.Is_Deleted = 0 AND
	(cl_c.Client_Parent_Id = 17203 or cl_c.am_customer_num = 'TTC513')
	--AND tcgross.work_start_date BETWEEN dateadd(d,-60,cast(getdate()as date)) and cast(getdate() as date)
	--AND tcgross.work_end_date BETWEEN dateadd(d,-60,cast(getdate()as date)) and cast(getdate() as date)
	AND pr_ig.Pay_Date BETWEEN dateadd(d,-7,cast(getdate()as date)) and dateadd(d,-1,cast(getdate() as date))
	AND
	(pr_pt.is_sicktime_accrual = 1 OR pr_pt.pay_type IN (
	'178','179','230','262','267','268','262','267','268','327','328','347','410','815','820','PI','367','94','406','SICK',
	'365','FLH','13','145','424','94','478','346','144','60','381','382','005','423','172','372','14','242','3PS',
	'3PS','432','328','004','91','391','101','411','327','61','383','003','SICK1','704'))	
 	AND ps_ps.Pay_Sheet_Id NOT IN
		(SELECT DISTINCT Pay_Sheet_Id FROM #strate	)
GROUP BY
	ps_ps.Eor_Employee_Id
	,ps_ps.Pay_Sheet_Id
  	,CASE 
		WHEN tched.rate_units = 'H' THEN 'HY' 
		WHEN tched.rate_units = 'D' THEN 'DY'
		WHEN tched.rate_units = 'W' THEN 'WY'
		ELSE ''
		END

-- Net per check
SELECT
	Eor_Employee_id
	,Pay_Sheet_Id
	,SUM(amount) AS netpay
INTO #netinfo
FROM
(
SELECT DISTINCT
	ps_ps.Eor_Employee_id
	,ps_ps.Pay_Sheet_Id
	,ps_pay.amount
FROM
	CapsPay.Pr_Invoice_Group pr_ig
INNER JOIN
	CapsPay.Ps_Pay_Sheet ps_ps ON pr_ig.Invoice_Group_Id = ps_ps.Invoice_Group_Id
		AND ps_ps.Is_Deleted = 0
		AND pr_ig.is_error = 0
		AND pr_ig.is_sent_to_accounting = 1
INNER JOIN
	CapsPay.Tc_Timecard_Header tched	ON ps_ps.Pay_Sheet_id = tched.Pay_Sheet_Id
										AND tched.Is_Deleted = 0
INNER JOIN
	CapsPay.vw_tc_timecard_gross tcgross	ON tched.Timecard_Header_Id = tcgross.Timecard_Header_Id
										AND tcgross.is_deleted = 0
INNER JOIN
	CapsPay.Ps_Payment ps_pay			ON ps_ps.Pay_Sheet_Id = ps_pay.Pay_Sheet_Id
										AND ps_pay.Is_Deleted = 0
INNER JOIN
	CapsPay.Cl_Client cl_c		ON pr_ig.Client_Id = cl_c.Client_Id AND cl_c.Is_Deleted = 0
WHERE pr_ig.Is_Deleted = 0 AND
	(cl_c.Client_Parent_Id = 17203 OR cl_c.am_customer_num = 'TTC513')
	--AND tcgross.work_start_date BETWEEN DATEADD(d,-60,CAST(GETDATE()AS DATE)) AND CAST(GETDATE() AS DATE)
	--AND tcgross.work_end_date BETWEEN DATEADD(d,-60,CAST(GETDATE()AS DATE)) AND CAST(GETDATE() AS DATE)
	AND pr_ig.Pay_Date BETWEEN dateadd(d,-7,cast(getdate()as date)) and dateadd(d,-1,cast(getdate() as date))
 ) zz
GROUP BY
	Eor_Employee_Id
	,Pay_Sheet_Id;

	
	
-- Gross per check
SELECT 
	Eor_Employee_Id
	,Pay_Sheet_Id
	,SUM(pay_amount) AS grosspay
into #grossinfo
FROM
(
SELECT
	ps_ps.Eor_Employee_Id
	,ps_ps.Pay_Sheet_Id
	,tcgross.g_gross as pay_amount
FROM
	CapsPay.Pr_Invoice_Group pr_ig
INNER JOIN
	CapsPay.Ps_Pay_Sheet ps_ps ON pr_ig.Invoice_Group_Id = ps_ps.Invoice_Group_Id
		AND ps_ps.Is_Deleted = 0
		AND pr_ig.is_error = 0
		AND pr_ig.is_sent_to_accounting = 1
INNER JOIN
	CapsPay.Tc_Timecard_Header tched	ON ps_ps.Pay_Sheet_id = tched.Pay_Sheet_Id
										and tched.Is_Deleted = 0
INNER JOIN
	CapsPay.vw_tc_timecard_gross tcgross	ON tched.Timecard_Header_Id = tcgross.Timecard_Header_Id
										and tcgross.is_deleted = 0
INNER JOIN
	CapsPay.Pr_Pay_Type pr_pt ON tcgross.Pay_Type_id = pr_pt.Pay_Type_Id AND pr_pt.Is_Deleted = 0
INNER JOIN
	CapsPay.cl_client cl_c ON pr_ig.Client_id = cl_c.Client_id AND cl_c.Is_Deleted = 0
WHERE pr_ig.Is_Deleted = 0 AND
	(cl_c.Client_Parent_Id = 17203 or cl_c.am_customer_num = 'TTC513')
	--AND tcgross.work_start_date BETWEEN dateadd(d,-60,cast(getdate()as date)) and cast(getdate() as date)
	--AND tcgross.work_end_date BETWEEN dateadd(d,-60,cast(getdate()as date)) and cast(getdate() as date)
	AND pr_ig.Pay_Date BETWEEN dateadd(d,-7,cast(getdate()as date)) and dateadd(d,-1,cast(getdate() as date))
UNION ALL
SELECT
	ps_ps.Eor_Employee_Id
	,ps_ps.Pay_Sheet_Id
	,tcgross.Expense_Amount as pay_amount
FROM
	CapsPay.Pr_Invoice_Group pr_ig
INNER JOIN
	CapsPay.Ps_Pay_Sheet ps_ps ON pr_ig.Invoice_Group_Id = ps_ps.Invoice_Group_Id
		AND ps_ps.Is_Deleted = 0
		AND pr_ig.is_error = 0
		AND pr_ig.is_sent_to_accounting = 1
INNER JOIN
	CapsPay.Tc_Timecard_Header tched	ON ps_ps.Pay_Sheet_id = tched.Pay_Sheet_Id
										and tched.Is_Deleted = 0
INNER JOIN
	CapsPay.vw_tc_expense tcgross		ON tched.Timecard_Header_Id = tcgross.Timecard_Header_Id
										and tcgross.is_deleted = 0
INNER JOIN
	CapsPay.Pr_Pay_Type pr_pt ON tcgross.Pay_Type_id = pr_pt.Pay_Type_Id AND pr_pt.Is_Deleted = 0
INNER JOIN
	CapsPay.cl_client cl_c ON pr_ig.Client_id = cl_c.Client_id AND cl_c.Is_Deleted = 0
WHERE pr_ig.Is_Deleted = 0 AND
	(cl_c.Client_Parent_Id = 17203 or cl_c.am_customer_num = 'TTC513')
	--AND tcgross.Expense_Date BETWEEN dateadd(d,-60,cast(getdate()as date)) and cast(getdate() as date)
	--AND tcgross.Expense_Date BETWEEN dateadd(d,-60,cast(getdate()as date)) and cast(getdate() as date)
	AND pr_ig.Pay_Date BETWEEN dateadd(d,-7,cast(getdate()as date)) and dateadd(d,-1,cast(getdate() as date))
)zz
 GROUP BY
	Eor_Employee_Id
	,Pay_Sheet_Id
	;		

-- Hours worked per check
SELECT
	ps_ps.Eor_Employee_Id
	,ps_ps.Pay_Sheet_Id
	,sum(CASE WHEN
		tcgross.G_Hours = 1
		AND hg.Description LIKE '%exempt%'
		AND hg.Description NOT LIKE '%non-exempt%'
		THEN tcgross.G_Hours * 8
		ELSE tcgross.G_Hours
		END) AS hrsworked
into #hrsinfo
FROM
	CapsPay.Pr_Invoice_Group pr_ig
INNER JOIN
	CapsPay.Ps_Pay_Sheet ps_ps ON pr_ig.Invoice_Group_Id = ps_ps.Invoice_Group_Id
		AND ps_ps.Is_Deleted = 0
		AND pr_ig.is_error = 0
		AND pr_ig.is_sent_to_accounting = 1
INNER JOIN
	CapsPay.Tc_Timecard_Header tched	ON ps_ps.Pay_Sheet_id = tched.Pay_Sheet_Id
										and tched.Is_Deleted = 0
INNER JOIN
	CapsPay.vw_tc_timecard_gross tcgross	ON tched.Timecard_Header_Id = tcgross.Timecard_Header_Id
										and tcgross.is_deleted = 0
INNER JOIN
	CapsPay.Pr_Pay_Type pr_pt ON tcgross.Pay_Type_id = pr_pt.Pay_Type_Id AND pr_pt.Is_Deleted = 0
INNER JOIN
	CapsPay.cl_client cl_c ON pr_ig.Client_id = cl_c.Client_id AND cl_c.Is_Deleted = 0
INNER JOIN
	CapsPay.Hg_Schedule_Occupation hg	on tcgross.Schedule_Occupation_Id = hg.Schedule_Occupation_Id
WHERE pr_ig.Is_Deleted = 0 AND
	(cl_c.Client_Parent_Id = 17203 or cl_c.am_customer_num = 'TTC513')
	--AND tcgross.work_start_date BETWEEN dateadd(d,-60,cast(getdate()as date)) and cast(getdate() as date)
	--AND tcgross.work_end_date BETWEEN dateadd(d,-60,cast(getdate()as date)) and cast(getdate() as date)
	AND pr_ig.Pay_Date BETWEEN dateadd(d,-7,cast(getdate()as date)) and dateadd(d,-1,cast(getdate() as date))
	AND
	(pr_pt.is_sicktime_accrual = 1 or pr_pt.pay_type in (
	'178','179','230','262','267','268','262','267','268','327','328','347','410','815','820','PI','367','94','406','SICK',
	'365','FLH','13','145','424','94','478','346','144','60','381','382','005','423','172','372','14','242','3PS',
	'3PS','432','328','004','91','391','101','411','327','61','383','003','SICK1','704'))	
 GROUP BY
	ps_ps.Eor_Employee_Id
	,ps_ps.Pay_Sheet_Id
 	;

-- FINAL QUERY
SELECT
	replicate('0',7 - len(baseinfo.Eor_Employee_Id)) + cast(baseinfo.Eor_Employee_Id as varchar)AS ideor_employee
	,baseinfo.SSN
	,baseinfo.pay_date
	,baseinfo.check_number AS checknum
	,CONCAT('CAPS',replicate('0',9 - len(baseinfo.check_number)) + cast(baseinfo.check_number as varchar)) AS check_number
	,baseinfo.workstart
	,baseinfo.workend
	,baseinfo.pay_frequency
	,baseinfo.adjstat
	,isnull(strate.payrate,0.00) AS stpayrate
	,isnull(strate.paytype,'') AS stpaytype	
	,isnull(othrate.payrate,0.00) AS othpayrate
	,isnull(othrate.paytype,'') AS othpaytype 	
  	,netinfo.netpay  	
	,grossinfo.grosspay	
	,hrsinfo.hrsworked	
	,'' as billingcode
	,baseinfo.Invoice_Num
into #payrolldetail
FROM
	#baseinfo baseinfo
-- LEFT JOIN
-- 	payinfo ON baseinfo.ideor_employee = payinfo.ideor_employee
-- 		AND baseinfo.check_number = payinfo.check_number
LEFT JOIN
	#strate strate ON baseinfo.Eor_Employee_Id = strate.Eor_Employee_Id
		AND baseinfo.Pay_Sheet_Id = strate.Pay_Sheet_Id
LEFT JOIN
	#othrate othrate ON baseinfo.Eor_Employee_Id = othrate.Eor_Employee_Id
		AND baseinfo.Pay_Sheet_Id = othrate.Pay_Sheet_Id
LEFT JOIN
	#netinfo netinfo ON baseinfo.Eor_Employee_Id = netinfo.Eor_Employee_Id
		AND baseinfo.Pay_Sheet_Id = netinfo.Pay_Sheet_Id
LEFT JOIN
	#grossinfo grossinfo ON baseinfo.Eor_Employee_Id = grossinfo.Eor_Employee_Id
		AND baseinfo.Pay_Sheet_Id = grossinfo.Pay_Sheet_Id
LEFT JOIN
	#hrsinfo hrsinfo ON baseinfo.Eor_Employee_Id = hrsinfo.Eor_Employee_Id
		AND baseinfo.Pay_Sheet_Id = hrsinfo.Pay_Sheet_Id

	;
	



-- CSV FORMATTING
SELECT
	'119' AS 'COCODE'
	--,'CAPS' AS 'DataSource'
	,ssn AS 'SSN'
	,'320047964' AS 'FEIN' -- Equifax to provide code
	,check_number AS 'PayrollSystemID'
	,pay_date AS 'PayDate'
	,workstart AS 'PayPeriodStartDate'
	,workend AS 'PayPeriodEndDate'
	,case when stpayrate = 0.00 then othpayrate else stpayrate end AS 'PayRate' --left(case when stpayrate = 0.00 then othpayrate else stpayrate end,5)
	,case when stpayrate = 0.00 then pay_frequency else stpaytype end AS 'PayType'
	,pay_frequency AS 'PayCycleFrequency'	
	--,ideor_employee AS 'EmployeeID'	
	--,'' AS 'AssignmentId'
	--,billingcode AS 'BillingCode'
	,'' AS 'CompensationType'
	,adjstat AS 'AdjustmentKey'
	,hrsworked AS 'HoursWorked'
	,grosspay AS 'GrossPay'
	--,'' AS 'W2Box1Deductions'
	--,'' AS 'ACASecurityKey'
	,netpay AS 'NetPay'
	--,'' AS 'WorkNumberDivision'
	,Invoice_Num AS Invoice
FROM
	#payrolldetail
	;


--Droping Temp Tables 
IF OBJECT_ID('tempdb..#baseinfo') IS NOT NULL
DROP TABLE #baseinfo
IF OBJECT_ID('tempdb..#strate') IS NOT NULL
DROP TABLE #strate
IF OBJECT_ID('tempdb..#othrate') IS NOT NULL
DROP TABLE #othrate
IF OBJECT_ID('tempdb..#netinfo') IS NOT NULL
DROP TABLE #netinfo
IF OBJECT_ID('tempdb..#grossinfo') IS NOT NULL
DROP TABLE #grossinfo
IF OBJECT_ID('tempdb..#hrsinfo') IS NOT NULL
DROP TABLE #hrsinfo
IF OBJECT_ID('tempdb..#payrolldetail') IS NOT NULL
DROP TABLE #payrolldetail

End
