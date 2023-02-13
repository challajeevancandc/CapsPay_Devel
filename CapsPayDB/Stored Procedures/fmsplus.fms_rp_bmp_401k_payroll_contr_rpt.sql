SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
Create Procedure [fmsplus].[fms_rp_bmp_401k_payroll_contr_rpt]
@P_Start_Date_ytd Datetime,
@P_Start_Date datetime,
@P_End_Date datetime
As
Begin
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED; 

DECLARE @V_Start_Date_ytd DATE ;
DECLARE @V_Start DATE ;
DECLARE @V_End DATE ;
SET @V_Start_Date_ytd = DATEADD(yy, DATEDIFF(yy, 0, GETDATE()), 0) ; -- start of current year
SET @V_Start = DATEADD(wk,DATEDIFF(wk,0,GETDATE()),-1) ; -- starting sunday of this pay week
SET @V_End = DATEADD(wk,DATEDIFF(wk,0,GETDATE()),5) ; -- ending saturday of this pay week

--Droping Temp Tabels 
IF OBJECT_ID('tempdb..#temp') IS NOT NULL
DROP TABLE #temp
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
IF OBJECT_ID('tempdb..#ytd_hours') IS NOT NULL
DROP TABLE #ytd_hours
IF OBJECT_ID('tempdb..#tempocc') IS NOT NULL
DROP TABLE #tempocc
IF OBJECT_ID('tempdb..#tempocc2') IS NOT NULL
DROP TABLE #tempocc2
IF OBJECT_ID('tempdb..#main') IS NOT NULL
DROP TABLE #main
IF OBJECT_ID('tempdb..#tempfinal') IS NOT NULL
DROP TABLE #tempfinal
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
		igrp.pay_date BETWEEN (Case when @P_Start_Date_ytd is null then @V_Start_Date_ytd else @P_Start_Date_ytd end) AND (Case when @P_End_Date is null then  @V_End else @P_End_Date end)  -- ytd
		AND 
		(cli.client_billing_pool_id = 94 and cli.am_customer_num <> 'bcon01')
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
		igrp.pay_date BETWEEN (Case when @P_Start_Date_ytd is null then @V_Start_Date_ytd else @P_Start_Date_ytd end) AND (Case when @P_End_Date is null then  @V_End else @P_End_Date end)  -- ytd
		AND 
		(cli.client_billing_pool_id = 94 and cli.am_customer_num <> 'bcon01')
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
		igrp.pay_date BETWEEN (Case when @P_Start_Date_ytd is null then @V_Start_Date_ytd else @P_Start_Date_ytd end) AND (Case when @P_End_Date is null then  @V_End else @P_End_Date end)  -- ytd
		AND 
		(cli.client_billing_pool_id = 94 and cli.am_customer_num <> 'bcon01')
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
			WHEN non_qual <= 255000 -- Annual Compensation Limit (minus) (Annual 401K Limit + Catch-up)
			THEN non_qual
			ELSE 255000 -- Annual Compensation Limit (minus) (Annual 401K Limit + Catch-up)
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
		igrp.pay_date BETWEEN (Case when @P_Start_Date_ytd is null then @V_Start_Date_ytd else @P_Start_Date_ytd end) AND (Case when @P_End_Date is null then  @V_End else @P_End_Date end)  -- ytd
		AND 
		(cli.client_billing_pool_id = 94 and cli.am_customer_num <> 'bcon01')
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
		WHEN #ytdded.ytd_curr_gross > 280000 -- Annual Compensation Limit
		THEN 280000 -- Annual Compensation Limit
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
	cli.client_billing_pool_id = 94
	AND 
	igrp.pay_date BETWEEN (Case when @P_Start_Date_ytd is null then @V_Start_Date_ytd else @P_Start_Date_ytd end) AND (Case when @P_End_Date is null then  @V_End else @P_End_Date end)  -- ytd
	AND 
	paysht.Employee_Type_Id <> 2
GROUP BY
	paysht.Eor_Employee_Id
	;
	



-- ---------------------------------------------------------------------------------------------------------------------------------
-- start current 401k deduction query
SELECT
	paysht.eor_employee_id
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
	(cli.client_billing_pool_id = 94 and cli.am_customer_num <> 'bcon01')
	AND 
	igrp.pay_date BETWEEN (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
	AND 
	paysht.Employee_Type_Id <> 2
GROUP BY
	paysht.eor_employee_id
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
				igrp.pay_date BETWEEN (Case when @P_Start_Date_ytd is null then @V_Start_Date_ytd else @P_Start_Date_ytd end) AND (case when @P_End_Date is null then @V_End else @P_End_Date end)
				AND
				((payty.is_fringeable = 1 AND payty.is_overtime_pay = 0) OR payty.pay_type IN 
					('178','179','230','262','267','268','262','267','268','327','328','347','388','410','815','820','PI','367','94','406','SICK'))	
				AND
				(cli.client_billing_pool_id = 94 and cli.am_customer_num <> 'bcon01')
				AND 
				paysht.Employee_Type_Id <> 2
			)zz
		)yy
	)ss
GROUP BY
	eor_employee_id
	;



-- ---------------------------------------------------------------------------------------------------------------------------------
-- start occuapation query
SELECT DISTINCT 
	paysht.eor_employee_id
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
	(cli.client_billing_pool_id = 94 and cli.am_customer_num <> 'bcon01')
ORDER BY 
	paysht.eor_employee_id
	,occ.schedule_occupation_id
	,occ.description
	;



SELECT DISTINCT 
	paysht.eor_employee_id
	,job_title = STUFF((
              select ',' + REPLACE(#tempocc.description, char(10), '')
              from #tempocc
              where paysht.eor_employee_id = #tempocc.eor_employee_id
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
	(cli.client_billing_pool_id = 94 and cli.am_customer_num <> 'bcon01')
	AND 
	paysht.employee_type_id <> 2
	;



-- ---------------------------------------------------------------------------------------------------------------------------------
-- start employee query
SELECT distinct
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
	,emp.eor_hire_date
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
	(cli.client_billing_pool_id = 94 and cli.am_customer_num <> 'bcon01')
	AND 
	paysht.employee_type_id <> 2
	;




-- ---------------------------------------------------------------------------------------------------------------------------------
-- start final query
SELECT 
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
	,#tempocc2.job_title
	,#main.eor_hire_date
	,ISNULL(#curr_401.current_401k,0) AS current_401K
	,ISNULL(#ytd_401k.ytd_401k,0) AS ytd_401K
	,#gross_ytd.ytd_curr_gross AS ytd_gross
	,#ytd_hours.YTD_hours_worked
INTO #tempfinal
FROM 	
	#ytd_401k
INNER JOIN
	#main 
		ON #ytd_401k.eor_employee_id = #main.eor_employee_id
LEFT JOIN
	#curr_401 
		ON #ytd_401k.eor_employee_id = #curr_401.eor_employee_id
LEFT JOIN
	#ytd_gross 
		ON #main.eor_employee_id = #ytd_gross.eor_employee_id
LEFT JOIN
	#ytd_hours 
		ON #main.eor_employee_id = #ytd_hours.eor_employee_id
LEFT JOIN
	#gross_ytd 
		ON #main.eor_employee_id = #gross_ytd.eor_employee_id
LEFT JOIN 
	#tempocc2 
		ON #main.eor_employee_id = #tempocc2.eor_employee_id
ORDER BY
	#main.Full_Name
	,#main.ssn
	;


-- ---------------------------------------------------------------------------------------------------------------------------------	
SELECT DISTINCT 
	'' AS location
	,ssn 
	,job_title
	,first_name
	,middle_initial
	,last_name
	,'' AS suffix
	,Full_Name
	,current_401K
	,'' AS ee_roth
	,'' AS ee_post_tax
	,'' AS ee_mand
	,'' AS er_match
	,'' AS er_nonmatch
	,'' AS er_safmatch
	,'' AS er_safenonmatch
	,'' AS er_money
	,'' AS er_vested
	,'' AS er_prevail 
	,'' AS qmac
	,'' AS qnec 
	,'' AS er_qacanon
	,'' AS er_qacamatch
	,'' AS loanpayoff 
	,ytd_gross
	,'' AS excludedytd
	,YTD_hours_worked
	,addr_line_1
	,addr_line_2
	,city 
	,state 
	,zip 
	,'' AS intl_city
	,'' AS intl_zip
	,'' AS intl_country
	,birth_date
	,eor_hire_date 
	,'' AS term_date
	,'' AS rehire_date
FROM 
	#tempfinal 
WHERE 
	current_401k <> 0.00 
	OR (
		current_401k = 0 
		AND ytd_401k >= 19000 -- Annual 401K Contribution Limit
	)
ORDER BY
	last_name
	,first_name
	,ssn
	;
create table #temp(startyear date,startdate date, enddate date, rep_name varchar(100))
insert into #temp values(Case when @P_Start_Date_ytd is null then @V_Start_Date_ytd else @P_Start_Date_ytd end, 
						 Case when @P_Start_Date is null then @V_Start else @P_Start_Date end ,
						 Case when @P_End_Date is null then @V_End else @P_End_Date end, 'BMP 401K Payroll Contr Report')
select * from #temp

-- ---------------------------------------------------------------------------------------------------------------------------------

--Droping Temp Tabels 
IF OBJECT_ID('tempdb..#temp') IS NOT NULL
DROP TABLE #temp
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
IF OBJECT_ID('tempdb..#ytd_hours') IS NOT NULL
DROP TABLE #ytd_hours
IF OBJECT_ID('tempdb..#tempocc') IS NOT NULL
DROP TABLE #tempocc
IF OBJECT_ID('tempdb..#tempocc2') IS NOT NULL
DROP TABLE #tempocc2
IF OBJECT_ID('tempdb..#main') IS NOT NULL
DROP TABLE #main
IF OBJECT_ID('tempdb..#tempfinal') IS NOT NULL
DROP TABLE #tempfinal

End