SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
Create Procedure [fmsplus].[fms_rp_bmp_401k_scott_rpt]
@P_Start_Date_ytd datetime,
@P_Start_Date datetime,
@P_End_Date datetime
As
begin
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

DECLARE @V_Start_Date_ytd DATE ;
DECLARE @V_Start DATE ;
DECLARE @V_End DATE ;
SET @V_Start_Date_ytd = DATEADD(yy, DATEDIFF(yy, 0, GETDATE()), 0) ; -- start of current year
SET @V_Start = DATEADD(day,-5,GETDATE()) ; -- starting sunday of this pay week
SET @V_End = DATEADD(day,1,GETDATE()) ; -- ending saturday of this pay week

--Droping Temp Tabels 
IF OBJECT_ID('tempdb..#curr_gross') IS NOT NULL
DROP TABLE #curr_gross
IF OBJECT_ID('tempdb..#nonqual_ded') IS NOT NULL
DROP TABLE #nonqual_ded
IF OBJECT_ID('tempdb..#401k_gross') IS NOT NULL
DROP TABLE #401k_gross
IF OBJECT_ID('tempdb..#ytd_gross') IS NOT NULL
DROP TABLE #ytd_gross
IF OBJECT_ID('tempdb..#nonqual_ded2') IS NOT NULL
DROP TABLE #nonqual_ded2
IF OBJECT_ID('tempdb..#ytdded') IS NOT NULL
DROP TABLE #ytdded
IF OBJECT_ID('tempdb..#gross_ytd') IS NOT NULL
DROP TABLE #gross_ytd
IF OBJECT_ID('tempdb..#ytd_401k') IS NOT NULL
DROP TABLE #ytd_401k
IF OBJECT_ID('tempdb..#curr_401') IS NOT NULL
DROP TABLE #curr_401
IF OBJECT_ID('tempdb..#ytd_days') IS NOT NULL
DROP TABLE #ytd_days
IF OBJECT_ID('tempdb..#ytd_hours') IS NOT NULL
DROP TABLE #ytd_hours
IF OBJECT_ID('tempdb..#temprate') IS NOT NULL
DROP TABLE #temprate
IF OBJECT_ID('tempdb..#401k_perc') IS NOT NULL
DROP TABLE #401k_perc
IF OBJECT_ID('tempdb..#tempocc') IS NOT NULL
DROP TABLE #tempocc
IF OBJECT_ID('tempdb..#tempocc2') IS NOT NULL
DROP TABLE #tempocc2
IF OBJECT_ID('tempdb..#main') IS NOT NULL
DROP TABLE #main
IF OBJECT_ID('tempdb..#tempfinal') IS NOT NULL
DROP TABLE #tempfinal
-- ---------------------------------------------------------------------------------------------------------------------------------
-- start current gross subject to 401k queries (2 subqueries joined in a 3rd query)
	-- (1) Gross subject to 401K
	select
		eor_employee_id
		,project_id
		,sum(gross401) gross401
	INTO #curr_gross
	from
	(
	SELECT 
		paysht.eor_employee_id
		,igrp.project_id
		,SUM(tcg.G_Gross) AS gross401
	FROM 
		capspay.pr_invoice_group igrp
	INNER JOIN
		capspay.ps_pay_sheet paysht 
			ON igrp.invoice_group_id = paysht.invoice_group_id
			AND paysht.is_Deleted = 0
			AND igrp.is_Deleted = 0
			AND igrp.is_error = 0
			AND igrp.is_sent_to_accounting = 1
	inner join 
		capspay.tc_timecard_header hed
			on paysht.pay_sheet_id = hed.pay_sheet_id
			and hed.is_deleted = 0
	inner join 
		CapsPay.vw_tc_timecard_gross tcg
			on hed.timecard_header_id = tcg.timecard_header_id
			and tcg.is_deleted = 0
	INNER JOIN
		capspay.cl_client cli 
			ON igrp.client_id = cli.client_id
	WHERE
		igrp.pay_date BETWEEN (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
		AND 
		cli.am_customer_num = 'bcon01'
		AND 
		paysht.employee_type_id <> 2
		and
		tcg.is_taxable = 1
	GROUP BY
		paysht.eor_employee_id 
		,igrp.project_id

	union all 

	SELECT 
		paysht.eor_employee_id
		,igrp.project_id
		,SUM(tco.Other_Pay_Total_Gross) AS gross401
	FROM 
		capspay.pr_invoice_group igrp
	INNER JOIN
		capspay.ps_pay_sheet paysht 
			ON igrp.invoice_group_id = paysht.invoice_group_id
			AND paysht.is_Deleted = 0
			AND igrp.is_Deleted = 0
			AND igrp.is_error = 0
			AND igrp.is_sent_to_accounting = 1
	inner join 
		capspay.tc_timecard_header hed
			on paysht.pay_sheet_id = hed.pay_sheet_id
			and hed.is_deleted = 0
	inner join 
		CapsPay.vw_Tc_Other_Pay tco
			on hed.timecard_header_id = tco.timecard_header_id
			and tco.is_deleted = 0
	INNER JOIN
		capspay.cl_client cli 
			ON igrp.client_id = cli.client_id
	WHERE
		igrp.pay_date BETWEEN (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
		AND 
		cli.am_customer_num = 'bcon01'
		AND 
		paysht.employee_type_id <> 2
		and
		tco.is_taxable = 1
	GROUP BY
		paysht.eor_employee_id 
		,igrp.project_id

	union all 

	SELECT 
		paysht.eor_employee_id
		,igrp.project_id
		,SUM(tce.expense_amount) AS gross401
	FROM 
		capspay.pr_invoice_group igrp
	INNER JOIN
		capspay.ps_pay_sheet paysht 
			ON igrp.invoice_group_id = paysht.invoice_group_id
			AND paysht.is_Deleted = 0
			AND igrp.is_Deleted = 0
			AND igrp.is_error = 0
			AND igrp.is_sent_to_accounting = 1
	inner join 
		capspay.tc_timecard_header hed
			on paysht.pay_sheet_id = hed.pay_sheet_id
			and hed.is_deleted = 0
	inner join 
		CapsPay.vw_tc_expense tce
			on hed.timecard_header_id = tce.timecard_header_id
			and tce.is_deleted = 0
	INNER JOIN
		capspay.cl_client cli 
			ON igrp.client_id = cli.client_id
	WHERE
		igrp.pay_date BETWEEN (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
		AND 
		cli.am_customer_num = 'bcon01'
		AND 
		paysht.employee_type_id <> 2
		and
		tce.is_taxable = 1
	GROUP BY
		paysht.eor_employee_id 
		,igrp.project_id
	) zz
	group by 
		eor_employee_id
		,project_id
		;
		
		-- (2) Any Non-Qualified Deductions taken
	SELECT
		Eor_Employee_Id
		,project_id
		,CASE 
			WHEN non_qual <= 235000
			THEN non_qual
			ELSE '235000' 
			END	AS non_qual
	INTO #nonqual_ded
	FROM
	(
	SELECT
		paysht.eor_employee_id
		,igrp.project_id
		,SUM(ded.amount) AS non_qual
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
		capspay.tc_timecard_header hed 
			ON paysht.pay_sheet_id = hed.pay_sheet_id
			AND hed.is_deleted = 0
	INNER JOIN
		capspay.tc_timecard_deduction ded 
			ON hed.timecard_header_id = ded.Timecard_Header_Id
			AND ded.is_deleted = 0
	INNER JOIN
		capspay.cl_client cli 
			ON igrp.client_id = cli.client_id
	WHERE
		igrp.pay_date BETWEEN (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
		AND 
		cli.am_customer_num = 'bcon01'
		AND 
		ded.Deduction_Type_Id = 1237
		AND 
		paysht.Employee_Type_Id <> 2
	GROUP BY
		paysht.Eor_Employee_Id
		,igrp.Project_Id 
	)zz
	;

-- (3) Gross subject to 401K (minus) any Non-Qualified Deductions taken (USE IN FINAL QUERY)
SELECT
	#curr_gross.Eor_Employee_Id
	,#curr_gross.Project_Id
	,CASE 
		WHEN #nonqual_ded.non_qual <> 0 
		THEN #curr_gross.gross401 - #nonqual_ded.non_qual
		ELSE #curr_gross.gross401 
		END AS ytd_curr_gross
INTO #401k_gross
FROM
	#curr_gross
LEFT JOIN
	#nonqual_ded 
		ON #curr_gross.eor_employee_id = #nonqual_ded.eor_employee_id
		AND #curr_gross.project_id = #nonqual_ded.Project_Id
	;


-- ---------------------------------------------------------------------------------------------------------------------------------
-- start ytd gross query (2 subqueries joined in a 3rd query)
	-- (1) Gross subject to 401K
	select
		eor_employee_id
		,sum(ytdgross) ytdgross
	INTO #ytd_gross
	from
	(
	SELECT 
		paysht.eor_employee_id
		,SUM(tcg.G_Gross) AS ytdgross
	FROM 
		capspay.pr_invoice_group igrp
	INNER JOIN
		capspay.ps_pay_sheet paysht 
			ON igrp.invoice_group_id = paysht.invoice_group_id
			AND paysht.is_Deleted = 0
			AND igrp.is_Deleted = 0
			AND igrp.is_error = 0
			AND igrp.is_sent_to_accounting = 1
	inner join 
		capspay.tc_timecard_header hed
			on paysht.pay_sheet_id = hed.pay_sheet_id
			and hed.is_deleted = 0
	inner join 
		CapsPay.vw_tc_timecard_gross tcg
			on hed.timecard_header_id = tcg.timecard_header_id
			and tcg.is_deleted = 0
	INNER JOIN
		capspay.cl_client cli 
			ON igrp.client_id = cli.client_id
	WHERE
		igrp.pay_date BETWEEN @V_Start_Date_ytd AND (case when @P_End_Date is null then @V_End else @P_End_Date end)  -- ytd
		AND 
		cli.am_customer_num = 'bcon01'
		AND 
		paysht.employee_type_id <> 2
	GROUP BY
		paysht.eor_employee_id 

	union all 

	SELECT 
		paysht.eor_employee_id
		,SUM(tco.Other_Pay_Total_Gross) AS ytdgross
	FROM 
		capspay.pr_invoice_group igrp
	INNER JOIN
		capspay.ps_pay_sheet paysht 
			ON igrp.invoice_group_id = paysht.invoice_group_id
			AND paysht.is_Deleted = 0
			AND igrp.is_Deleted = 0
			AND igrp.is_error = 0
			AND igrp.is_sent_to_accounting = 1
	inner join 
		capspay.tc_timecard_header hed
			on paysht.pay_sheet_id = hed.pay_sheet_id
			and hed.is_deleted = 0
	inner join 
		CapsPay.vw_Tc_Other_Pay tco
			on hed.timecard_header_id = tco.timecard_header_id
			and tco.is_deleted = 0
	INNER JOIN
		capspay.cl_client cli 
			ON igrp.client_id = cli.client_id
	WHERE
		igrp.pay_date BETWEEN @V_Start_Date_ytd AND (case when @P_End_Date is null then @V_End else @P_End_Date end)  -- ytd
		AND 
		cli.am_customer_num = 'bcon01'
		AND 
		paysht.employee_type_id <> 2
	GROUP BY
		paysht.eor_employee_id 

	union all 

	SELECT 
		paysht.eor_employee_id
		,SUM(tce.expense_amount) AS ytdgross
	FROM 
		capspay.pr_invoice_group igrp
	INNER JOIN
		capspay.ps_pay_sheet paysht 
			ON igrp.invoice_group_id = paysht.invoice_group_id
			AND paysht.is_Deleted = 0
			AND igrp.is_Deleted = 0
			AND igrp.is_error = 0
			AND igrp.is_sent_to_accounting = 1
	inner join 
		capspay.tc_timecard_header hed
			on paysht.pay_sheet_id = hed.pay_sheet_id
			and hed.is_deleted = 0
	inner join 
		CapsPay.vw_tc_expense tce
			on hed.timecard_header_id = tce.timecard_header_id
			and tce.is_deleted = 0
	INNER JOIN
		capspay.cl_client cli 
			ON igrp.client_id = cli.client_id
	WHERE
		igrp.pay_date BETWEEN @V_Start_Date_ytd AND (case when @P_End_Date is null then @V_End else @P_End_Date end)  -- ytd
		AND 
		cli.am_customer_num = 'bcon01'
		AND 
		paysht.employee_type_id <> 2
	GROUP BY
		paysht.eor_employee_id 
	) zz
	group by 
		eor_employee_id
		;
		
		-- (2) Any Non-Qualified Deductions taken
	SELECT
		Eor_Employee_Id
		,CASE 
			WHEN non_qual <= 235000
			THEN non_qual
			ELSE '235000' 
			END	AS non_qual
	INTO #nonqual_ded2
	FROM
	(
	SELECT
		paysht.eor_employee_id
		,SUM(ded.amount) AS non_qual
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
		capspay.tc_timecard_header hed 
			ON paysht.pay_sheet_id = hed.pay_sheet_id
			AND hed.is_deleted = 0
	INNER JOIN
		capspay.tc_timecard_deduction ded 
			ON hed.timecard_header_id = ded.Timecard_Header_Id
			AND ded.is_deleted = 0
	INNER JOIN
		capspay.cl_client cli 
			ON igrp.client_id = cli.client_id
	WHERE
		igrp.pay_date BETWEEN @V_Start_Date_ytd AND (case when @P_End_Date is null then @V_End else @P_End_Date end)  -- ytd
		AND 
		cli.am_customer_num = 'bcon01'
		AND 
		ded.Deduction_Type_Id = 1237
		AND 
		paysht.Employee_Type_Id <> 2
	GROUP BY
		paysht.Eor_Employee_Id
	)zz
	;

-- Ytd gross (minus) ytd Non-Qualified Deductions taken	
SELECT
	#ytd_gross.eor_employee_id
	,CASE 
		WHEN #nonqual_ded2.non_qual <> 0 
		THEN #ytd_gross.ytdgross - #nonqual_ded2.non_qual
		ELSE #ytd_gross.ytdgross 
		END	AS ytd_curr_gross
INTO #ytdded
FROM
	#ytd_gross
LEFT JOIN
	#nonqual_ded2 
		ON #ytd_gross.eor_employee_id = #nonqual_ded2.eor_employee_id
	;	

-- Ytd gross cap out at 270000 (USE IN FINAL QUERY)	
SELECT
	#ytdded.eor_employee_id
	,CASE 
		WHEN #ytdded.ytd_curr_gross > 270000
		THEN '270000'
		ELSE #ytdded.ytd_curr_gross
		END AS ytd_curr_gross
INTO #gross_ytd
FROM
	#ytdded
	;	

	


-- ---------------------------------------------------------------------------------------------------------------------------------
-- start ytd 401k deduction query
SELECT
	paysht.Eor_Employee_Id
	,SUM(ded.amount) AS ytd_401k
INTO #ytd_401k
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
	capspay.pr_deduction_type dedty
		on ded.Deduction_Type_Id = dedty.Deduction_Type_Id 
inner join 
	capspay.cl_client cli
		on igrp.client_id = cli.client_id
WHERE
	dedty.description LIKE '%401%'
	AND 
	cli.am_customer_num = 'bcon01'
	AND 
	igrp.pay_date BETWEEN @V_Start_Date_ytd AND (case when @P_End_Date is null then @V_End else @P_End_Date end)  -- ytd
	AND 
	paysht.Employee_Type_Id <> 2
GROUP BY
	paysht.Eor_Employee_Id
	;
	



-- ---------------------------------------------------------------------------------------------------------------------------------
-- start current 401k deduction query
SELECT
	paysht.eor_employee_id
	,igrp.project_id
	,ded.tk2_val AS project_show_id
	,SUM(ded.amount) AS current_401k
	,MAX(igrp.pay_date) AS pay_date
INTO #curr_401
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
	capspay.pr_deduction_type dedty
		on ded.Deduction_Type_Id = dedty.Deduction_Type_Id 
inner join 
	capspay.cl_client cli
		on igrp.client_id = cli.client_id
WHERE
	dedty.description LIKE '%401%'
	AND 
	cli.am_customer_num = 'bcon01'
	AND 
	igrp.pay_date BETWEEN (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
	AND 
	paysht.Employee_Type_Id <> 2
GROUP BY
	paysht.eor_employee_id
	,igrp.project_id
	,ded.tk2_val
	;

	


-- ---------------------------------------------------------------------------------------------------------------------------------
-- start days worked query
SELECT 
	Eor_Employee_Id
	,project_id
	,SUM(days) as work_days
INTO  #ytd_days
FROM 
	(SELECT 
		Eor_Employee_Id
		,project_id
		,pay_units
		,pay_sheet_id
		,work_start_date
		,work_end_date
		,CASE  
			WHEN work_start_date != work_end_date 
			THEN (DATEDIFF(d,work_start_date,work_end_date) + 1) * pay_units
			ELSE 1 * pay_units 
			END AS days		
	FROM 
		(SELECT DISTINCT 
			paysht.Eor_Employee_Id
			,igrp.Project_Id
			,CASE 
				WHEN tcg.G_Hours < 0 
				THEN -1 
				ELSE 1 
				END AS pay_units
			,paysht.pay_sheet_id
			,tcg.work_start_date
			,tcg.work_end_date
		FROM 
			capspay.pr_invoice_group igrp
		INNER JOIN
			capspay.ps_pay_sheet paysht			
				ON igrp.invoice_group_id = paysht.Invoice_Group_Id
				AND paysht.is_deleted = 0
				AND igrp.is_deleted = 0
				AND igrp.is_error = 0
				AND igrp.is_sent_to_accounting = 1
		INNER JOIN
			capspay.tc_timecard_header hed
				on paysht.pay_sheet_id = hed.pay_sheet_id
				and hed.is_deleted = 0
		inner join 
			CapsPay.vw_tc_timecard_gross tcg
				on hed.Timecard_Header_Id = tcg.Timecard_Header_Id
				and tcg.Is_Deleted = 0
		INNER JOIN
			capspay.cl_client cli				
				ON igrp.Client_Id = cli.client_id
		INNER JOIN	
			capspay.hg_schedule_occupation occ	
				ON tcg.schedule_occupation_id = occ.schedule_occupation_id
		INNER JOIN	
			capspay.pr_pay_type payty		
				ON tcg.pay_type_id = payty.pay_type_id
		WHERE 
			igrp.pay_date BETWEEN (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
			AND
			((payty.is_fringeable = 1 AND payty.is_overtime_pay = 0) OR payty.pay_type IN 
				('178','179','230','262','267','268','262','267','268','327','328','347','388','410','815','820','PI','367','94','406','SICK'))	
			AND
			cli.am_customer_num = 'bcon01'
			AND 
			paysht.Employee_Type_Id <> 2
		) zz
	) yy
GROUP BY 
	Eor_Employee_Id
	,project_id
	;

-- ---------------------------------------------------------------------------------------------------------------------------------
-- YTD Hours Worked (USE IN FINAL QUERY)
SELECT 
	eor_employee_id
	,SUM(CASE
		WHEN description LIKE '%EXEMPT%' and description NOT LIKE '%NON-EXEMPT%'
		THEN days * 8
		WHEN description LIKE '% F' and description NOT LIKE '%NON-EXEMPT%' 
		THEN days * 8
		ELSE days END) AS YTD_hours_worked
INTO #ytd_hours
FROM
	(SELECT
		eor_employee_id
		,description
		,CASE 
			WHEN d > 30 
			THEN 1 
			WHEN d IN (12,13) 
			THEN d -2 
			WHEN d >= 14 
			THEN d - 4 
			ELSE d 
			END AS days
	FROM
		(SELECT
			eor_employee_id
			,description
			,pay_sheet_id
			,CASE 
				WHEN work_start_date != work_end_date AND pay_units = 1 
				THEN (DATEDIFF(d,work_start_date,work_end_date) + 1)*
					(CASE 
						WHEN pay_units > 10 
						THEN 1 
						ELSE pay_units END)
				WHEN work_start_date != work_end_date AND pay_units < -10 
				THEN (DATEDIFF(d,work_start_date,work_end_date) + 1) * -1
				WHEN work_start_date != work_end_date AND pay_units < 0 
				THEN (DATEDIFF(d,work_start_date,work_end_date) + 1) * -1
				WHEN work_start_date != work_end_date AND pay_units != 1
				THEN (DATEDIFF(d,work_start_date,work_end_date) + 1)
				WHEN work_start_date != work_end_date AND pay_units > 14
				THEN (DATEDIFF(d,work_start_date,work_end_date) + 1)
				WHEN work_start_date = work_end_date AND description LIKE '%Exempt%' AND pay_units != 1
				THEN 1
				ELSE pay_units 
				END AS d
		FROM
			(SELECT DISTINCT 
				paysht.eor_employee_id
				,paysht.pay_sheet_id
				,occ.description
				,tcg.work_start_date
				,tcg.work_end_date
				,tcg.g_hours as pay_units
			FROM 
				capspay.pr_invoice_group igrp
			INNER JOIN
				capspay.ps_pay_sheet paysht			
					ON igrp.invoice_group_id = paysht.Invoice_Group_Id
					AND paysht.is_deleted = 0
					AND igrp.is_deleted = 0
					AND igrp.is_error = 0
					AND igrp.is_sent_to_accounting = 1
			INNER JOIN
				capspay.tc_timecard_header hed
					on paysht.pay_sheet_id = hed.pay_sheet_id
					and hed.is_deleted = 0
			inner join 
				CapsPay.vw_tc_timecard_gross tcg
					on hed.Timecard_Header_Id = tcg.Timecard_Header_Id
					and tcg.Is_Deleted = 0
			INNER JOIN
				capspay.cl_client cli				
					ON igrp.Client_Id = cli.client_id
			INNER JOIN	
				capspay.hg_schedule_occupation occ	
					ON tcg.schedule_occupation_id = occ.schedule_occupation_id
			INNER JOIN	
				capspay.pr_pay_type payty		
					ON tcg.pay_type_id = payty.pay_type_id
			WHERE 
				igrp.pay_date BETWEEN @V_Start_Date_ytd AND (case when @P_End_Date is null then @V_End else @P_End_Date end)
				AND
				((payty.is_fringeable = 1 AND payty.is_overtime_pay = 0) OR payty.pay_type IN 
					('178','179','230','262','267','268','262','267','268','327','328','347','388','410','815','820','PI','367','94','406','SICK'))	
				AND
				cli.am_customer_num = 'bcon01'
				AND 
				paysht.Employee_Type_Id <> 2
			)zz
		)yy
	)ss
GROUP BY
	eor_employee_id
	;



-- ---------------------------------------------------------------------------------------------------------------------------------	
-- max calc rate
SELECT
	eded.eor_employee_id
	,dedty.deduction_type
	,MAX(eded.eor_employee_deduction_id) eor_employee_deduction_id
INTO #temprate
FROM
	capspay.eo_eor_employee_deduction eded
INNER JOIN
	capspay.pr_deduction_type dedty 		
		ON eded.Deduction_Type_Id = dedty.Deduction_Type_Id
		AND eded.is_deleted = 0
WHERE
	eded.eor_employee_id IN 
		(SELECT DISTINCT
			paysht.eor_employee_id 
		FROM
			capspay.pr_invoice_group irgp 
		INNER JOIN
			capspay.ps_pay_sheet paysht 		
				ON irgp.Invoice_Group_Id = paysht.invoice_group_id 
				AND paysht.is_deleted = 0
				AND irgp.is_deleted = 0
				AND irgp.is_error = 0
				AND irgp.is_sent_to_accounting = 1
		INNER JOIN 
			capspay.tc_timecard_header hed
				on paysht.pay_sheet_id = hed.pay_sheet_id
				and hed.is_deleted = 0
		inner join 
			CapsPay.vw_tc_timecard_gross tcg
				on hed.timecard_header_id = tcg.timecard_header_id
				and tcg.is_deleted = 0
		INNER JOIN
			capspay.cl_client cli 
				ON irgp.client_id = cli.client_id
		WHERE
			cli.am_customer_num = 'bcon01'
			AND 
			paysht.Employee_Type_Id <> 2 )
	AND
	dedty.Deduction_Type LIKE '%401%'
	AND
	dedty.calc_by = 'P'
GROUP BY
	eded.eor_employee_id
	,dedty.deduction_type
	;
	
	
-- ---------------------------------------------------------------------------------------------------------------------------------
-- start 401k_perc query
SELECT DISTINCT
	paysht.eor_employee_id
	,igrp.Project_Id
	,#temprate.deduction_type
	,eded.calc_rate AS percentage
INTO #401k_perc
FROM 
	capspay.pr_invoice_group igrp
INNER JOIN
	capspay.ps_pay_sheet paysht
		ON igrp.Invoice_Group_Id = paysht.Invoice_Group_Id
		AND paysht.is_Deleted = 0
		AND igrp.is_Deleted = 0
		AND igrp.is_error = 0
		AND igrp.is_sent_to_accounting = 1
INNER JOIN
	#temprate	
		ON paysht.eor_employee_id = #temprate.eor_employee_id
INNER JOIN
	capspay.eo_eor_employee_deduction eded
		ON #temprate.eor_employee_deduction_id = eded.eor_employee_deduction_id
INNER JOIN
	capspay.tc_timecard_header hed
		ON paysht.pay_sheet_id = hed.pay_sheet_id
		AND hed.is_Deleted = 0
INNER JOIN
	capspay.tc_timecard_billing_deduction ded
		ON hed.Timecard_Header_Id = ded.Timecard_Header_Id
		AND ded.is_Deleted = 0
INNER JOIN
	capspay.cl_client cli 
		ON igrp.client_id = cli.client_id
WHERE
	igrp.pay_date BETWEEN (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
	AND 
	cli.am_customer_num = 'bcon01'
	AND 
	paysht.employee_type_id <> 2
	;




-- ---------------------------------------------------------------------------------------------------------------------------------
-- start occuapation query
SELECT DISTINCT 
	paysht.eor_employee_id
	,igrp.project_id
	,occ.schedule_occupation_id
	,occ.description
INTO #tempocc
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
	capspay.cl_client cli
		on igrp.client_id = cli.client_id
WHERE 
	igrp.pay_date BETWEEN (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
	AND 
	cli.am_customer_num = 'bcon01'
ORDER BY 
	paysht.eor_employee_id
	,igrp.project_id
	,occ.schedule_occupation_id
	,occ.description
	;



SELECT DISTINCT 
	paysht.eor_employee_id
	,igrp.project_id
	,job_title = STUFF((
              select ',' + REPLACE(#tempocc.description, char(10), '')
              from #tempocc
              where paysht.eor_employee_id = #tempocc.eor_employee_id
                                  and igrp.project_id = #tempocc.project_id
              FOR XML PATH(''), TYPE).value('.', 'NVARCHAR(MAX)'), 1, 1, '')
INTO #tempocc2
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
WHERE
	igrp.pay_date BETWEEN (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
	AND 
	cli.am_customer_num = 'bcon01'
	AND 
	paysht.employee_type_id <> 2
	;



-- ---------------------------------------------------------------------------------------------------------------------------------
-- start employee query
SELECT
	paysht.eor_employee_id
	,emas.SSN
	,emas.first_name
	,isnull(emas.middle_initial,'') middle_initial
	,emas.last_name
	,CONCAT(emas.last_name,', ',emas.first_name,' ',emas.middle_initial) Full_Name
	,emas.birth_date
	,eadd.addr_line_1
	,isnull(eadd.addr_line_2,'') addr_line_2
	,eadd.city
	,eadd.state
	,eadd.zip
	,proj.Proj_Name
	,igrp.project_id
	,MAX(tcg.tk2_val) project_show_id
	,emp.eor_hire_date
	,MAX(tcg.work_end_date) last_worked_date
	,dateadd(wk,datediff(wk,0,MAX(tcg.work_end_date)),5) WeDate
into #main
FROM 
	capspay.pr_invoice_group igrp
INNER JOIN
	capspay.ps_pay_sheet paysht
		ON igrp.invoice_group_id = paysht.invoice_group_id
		AND paysht.is_Deleted = 0
		AND igrp.is_Deleted = 0
		AND igrp.is_error = 0
		AND igrp.is_sent_to_accounting = 1
inner join 
	capspay.tc_timecard_header hed
		on paysht.pay_sheet_id = hed.pay_sheet_id 
		and hed.Is_Deleted = 0		
inner join
	CapsPay.vw_tc_timecard_gross tcg
		on hed.timecard_header_id = tcg.timecard_header_id 
		and tcg.Is_Deleted = 0
INNER JOIN
	capspay.eo_eor_employee emp
		ON paysht.eor_employee_id = emp.eor_employee_id
inner join 
	capspay.eo_eor_employee_master emas
		on emp.eor_employee_master_id = emas.eor_employee_master_id
INNER JOIN
	capspay.eo_eor_employee_address eadd
		ON emp.eor_employee_id = eadd.eor_employee_id
		AND eadd.is_Deleted = 0
		and eadd.is_latest = 1
		and eadd.addr_type = 'P'
INNER JOIN
	capspay.hg_schedule_occupation occ
		ON tcg.Schedule_Occupation_id = occ.Schedule_Occupation_id
INNER JOIN
	capspay.cl_project proj
		ON igrp.project_id = proj.project_id
LEFT JOIN
	capspay.cl_project_show 
		ON proj.project_id = cl_project_show.project_id
INNER JOIN
	capspay.cl_client cli 
		ON igrp.client_id = cli.client_id
WHERE
	igrp.pay_date BETWEEN (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
	AND 
	cli.am_customer_num = 'bcon01'
	AND 
	paysht.employee_type_id <> 2
GROUP BY
	paysht.eor_employee_id
	,emas.SSN
	,emas.first_name
	,isnull(emas.middle_initial,'')
	,emas.last_name
	,CONCAT(emas.last_name,', ',emas.first_name,' ',emas.middle_initial)
	,emas.birth_date
	,eadd.addr_line_1
	,isnull(eadd.addr_line_2,'')
	,eadd.city
	,eadd.state
	,eadd.zip
	,proj.Proj_Name
	,igrp.project_id
	,emp.eor_hire_date
	;




-- ---------------------------------------------------------------------------------------------------------------------------------
-- start final query
SELECT 
	ssn
	,first_name
	,middle_initial
	,last_name
	,Full_Name
	,birth_date
	,addr_line_1
	,addr_line_2
	,city
	,state
	,zip
	,Proj_Name
	,project_show_id
	,job_title
	,eor_hire_date
	,last_worked_date
	,CONVERT(VARCHAR,WeDate,101) WeDate
	,work_days
	,ytd_curr_gross
	,(current_401K) as current_401K
	,curr_401K_paydate
	,(ytd_401K) as ytd_401k
	,ytd_gross
	,YTD_hours_worked
	,SUM(percentage) percentage401
	,SUM(catchup) catchup401
INTO #tempfinal
FROM
	(SELECT 
		#main.ssn
		,#main.first_name
		,#main.middle_initial
		,#main.last_name
		,#main.Full_Name
		,#main.birth_date
		,#main.addr_line_1
		,#main.addr_line_2
		,#main.city
		,#main.state
		,#main.zip
		,#main.Proj_Name
		,CASE 
			WHEN #curr_401.project_show_id IS NULL
			THEN #main.project_show_id
			ELSE #curr_401.project_show_id
			END AS project_show_id
		,#tempocc2.job_title
		,#main.eor_hire_date
		,#main.last_worked_date
		,#main.WeDate
		,ISNULL(#ytd_days.work_days,'0') work_days
		,#401k_gross.ytd_curr_gross
		,ISNULL(#curr_401.current_401k,0) AS current_401K
		,ISNULL(#curr_401.pay_date,'') AS curr_401K_paydate
		,ISNULL(#ytd_401k.ytd_401k,0) AS ytd_401K
		,#gross_ytd.ytd_curr_gross AS ytd_gross
		,#ytd_hours.YTD_hours_worked
		,CASE 
			WHEN #401k_perc.deduction_type LIKE '%401k%' 
			THEN ISNULL(#401k_perc.percentage,0) 
			ELSE 0 
			END AS percentage
		,CASE 
			WHEN #401k_perc.deduction_type LIKE '%M401%' 
			THEN ISNULL(#401k_perc.percentage,0) 
			ELSE 0 
			END AS catchup
	FROM 	
		#ytd_401k
	INNER JOIN
		#main 
			ON #ytd_401k.eor_employee_id = #main.eor_employee_id
	LEFT JOIN
		#curr_401 
			ON #ytd_401k.eor_employee_id = #curr_401.eor_employee_id
			AND #main.project_id = #curr_401.project_id
	LEFT JOIN
		#ytd_gross 
			ON #main.eor_employee_id = #ytd_gross.eor_employee_id
	LEFT JOIN
		#401k_gross 
			ON #main.eor_employee_id = #401k_gross.eor_employee_id
			AND #main.project_id = #401k_gross.project_id
	LEFT JOIN
		#ytd_hours 
			ON #main.eor_employee_id = #ytd_hours.eor_employee_id
	LEFT JOIN
		#gross_ytd 
			ON #main.eor_employee_id = #gross_ytd.eor_employee_id
	LEFT JOIN
		#401k_perc 
			ON #main.eor_employee_id = #401k_perc.eor_employee_id
			AND #main.project_id = #401k_perc.project_id
	LEFT JOIN
		#ytd_days 
			ON #main.eor_employee_id = #ytd_days.eor_employee_id
			AND #main.project_id = #ytd_days.project_id
	LEFT JOIN 
		#tempocc2 
			ON #main.eor_employee_id = #tempocc2.eor_employee_id
			AND #main.project_id = #tempocc2.project_id
	)zz
GROUP BY
	ssn
	,first_name
	,middle_initial
	,last_name
	,Full_Name
	,birth_date
	,addr_line_1
	,addr_line_2
	,city
	,state
	,zip
	,Proj_Name
	,project_show_id
	,job_title
	,eor_hire_date
	,last_worked_date
	,WeDate
	,work_days
	,ytd_curr_gross
	,(current_401K)
	,curr_401K_paydate
	,(ytd_401K)
	,ytd_gross
	,YTD_hours_worked
ORDER BY
	last_name
	,first_name
	,SSN
	;


-- ---------------------------------------------------------------------------------------------------------------------------------	
SELECT
*
FROM 
	#tempfinal 
WHERE 
	current_401k <> 0.00 
	OR (
		current_401k = 0 
		AND ytd_401k >= 18500
	)
ORDER BY
	last_name
	,first_name
	,ssn
	,proj_name
	,project_show_id
	,job_title
	;
	
create table #temp(startyear date,startdate date, enddate date, rep_name varchar(100))
insert into #temp values(Case when @P_Start_Date_ytd is null then @V_Start_Date_ytd else @P_Start_Date_ytd end, 
						 Case when @P_Start_Date is null then @V_Start else @P_Start_Date end ,
						 Case when @P_End_Date is null then @V_End else @P_End_Date end, 'BMP 401K Scott Report')
select * from #temp
-- ---------------------------------------------------------------------------------------------------------------------------------
--Droping Temp Tabels 
IF OBJECT_ID('tempdb..#curr_gross') IS NOT NULL
DROP TABLE #curr_gross
IF OBJECT_ID('tempdb..#nonqual_ded') IS NOT NULL
DROP TABLE #nonqual_ded
IF OBJECT_ID('tempdb..#401k_gross') IS NOT NULL
DROP TABLE #401k_gross
IF OBJECT_ID('tempdb..#ytd_gross') IS NOT NULL
DROP TABLE #ytd_gross
IF OBJECT_ID('tempdb..#nonqual_ded2') IS NOT NULL
DROP TABLE #nonqual_ded2
IF OBJECT_ID('tempdb..#ytdded') IS NOT NULL
DROP TABLE #ytdded
IF OBJECT_ID('tempdb..#gross_ytd') IS NOT NULL
DROP TABLE #gross_ytd
IF OBJECT_ID('tempdb..#ytd_401k') IS NOT NULL
DROP TABLE #ytd_401k
IF OBJECT_ID('tempdb..#curr_401') IS NOT NULL
DROP TABLE #curr_401
IF OBJECT_ID('tempdb..#ytd_days') IS NOT NULL
DROP TABLE #ytd_days
IF OBJECT_ID('tempdb..#ytd_hours') IS NOT NULL
DROP TABLE #ytd_hours
IF OBJECT_ID('tempdb..#temprate') IS NOT NULL
DROP TABLE #temprate
IF OBJECT_ID('tempdb..#401k_perc') IS NOT NULL
DROP TABLE #401k_perc
IF OBJECT_ID('tempdb..#tempocc') IS NOT NULL
DROP TABLE #tempocc
IF OBJECT_ID('tempdb..#tempocc2') IS NOT NULL
DROP TABLE #tempocc2
IF OBJECT_ID('tempdb..#main') IS NOT NULL
DROP TABLE #main
IF OBJECT_ID('tempdb..#tempfinal') IS NOT NULL
DROP TABLE #tempfinal

End