SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
Create Procedure fmsplus.fms_rp_sony_aca_tuesday_rpt
-- Report is run every Tuesday, due by 10am
-- This report does not have a date range. Just run it.
-- Output is pipe delimtied text file 

-----------------------------------------------------------------------------------------
As
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED; 

-- TEMP TABLE - start date
Begin

--DROP TEMP TABLE
IF OBJECT_ID('tempdb..#hdate') IS NOT NULL
DROP TABLE #hdate

SELECT 
	eor_employee_id
	,min(startdate) hire_date
INTO #hdate
FROM
(
SELECT DISTINCT
	paysht.eor_employee_id
	,min(tcg.work_start_date) startdate
FROM
	capspay.pr_invoice_group igrp
INNER JOIN
	capspay.ps_pay_sheet paysht
		ON igrp.invoice_group_id = paysht.Invoice_group_id
		AND igrp.is_Deleted = 0
		AND igrp.is_sent_to_accounting = 1
		AND igrp.is_error = 0
		AND paysht.is_Deleted = 0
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
	cli.Client_Name LIKE '%columbia%'
	AND 
	paysht.employee_type_id <> 2
group by
	paysht.eor_employee_id

UNION ALL 

SELECT DISTINCT
	paysht.eor_employee_id
	,emp.eor_hire_date AS startdate
FROM
	capspay.pr_invoice_group igrp
INNER JOIN
	capspay.ps_pay_sheet paysht
		ON igrp.invoice_group_id = paysht.Invoice_group_id
		AND igrp.is_Deleted = 0
		AND igrp.is_sent_to_accounting = 1
		AND igrp.is_error = 0
		AND paysht.is_Deleted = 0
inner join 
	capspay.eo_eor_employee emp
		on paysht.eor_employee_id = emp.eor_employee_id
INNER JOIN
	capspay.cl_client cli
		ON igrp.client_id = cli.client_id
WHERE
	cli.Client_Name LIKE '%columbia%'
	AND 
	paysht.employee_type_id <> 2
) zz
group by 
	eor_employee_id
	;
	
-------------------------------------------------------------------------------------------------
	

-- FINAL QUERY
SELECT DISTINCT
	empm.ssn
	,empm.Last_Name
	,empm.First_Name
	,eadd.Addr_Line_1 as 'Address_1'
	,eadd.Addr_Line_2 as 'Address_2'
	,eadd.City
	,eadd.state
	,left(eadd.zip,5) Zip
	,replace(empm.birth_date, '-', '') Birthdate
	,empm.Gender
	,'133265777' AS 'Policy_Holder_FEIN'
	,cli.Client_Name AS 'Production_Company_Name'
	,'58-1755413' AS 'Production_Company_FEIN'
	,proj.Proj_Name AS 'Project_Show'
	,occ.description AS 'Job_Title'
	,replace(#hdate.hire_date, '-', '') Hire_Date
	,isnull(empm.email,'') Email
	,'' AS 'Termination_Date'
	,CASE axu.union_id WHEN 'NON' THEN 'F' ELSE 'T' END AS Union_Flag	
	,replace(MAX(igrp.pay_date), '-', '') AS Last_Date_Paid
FROM
	capspay.pr_invoice_group igrp
INNER JOIN
	capspay.ps_pay_sheet paysht
		ON igrp.Invoice_group_id = paysht.Invoice_group_id
		AND igrp.is_Deleted = 0
		AND igrp.is_sent_to_accounting = 1
		AND igrp.is_error = 0
		AND paysht.is_Deleted = 0
inner join 
	capspay.tc_timecard_header hed
		on paysht.pay_sheet_id = hed.pay_sheet_id
		and hed.is_deleted = 0
inner join 
	CapsPay.vw_tc_timecard_gross tcg
		on hed.timecard_header_id = tcg.timecard_header_id
		and tcg.is_deleted = 0
inner join 
	capspay.hg_schedule_occupation occ
		on tcg.schedule_occupation_id = occ.schedule_occupation_id
INNER JOIN
	capspay.eo_eor_employee emp
		ON paysht.eor_employee_id = emp.eor_employee_id
inner join 
	capspay.eo_eor_employee_master empm
		on emp.eor_employee_master_id = empm.eor_employee_master_id
inner join 
	capspay.eo_eor_employee_address eadd
		on emp.eor_employee_id = eadd.eor_employee_id
		and eadd.is_latest = 1
		and eadd.addr_type = 'p'
INNER JOIN
	capspay.cl_client cli
		ON igrp.client_id = cli.client_id
INNER JOIN
	capspay.cl_project proj
		ON igrp.project_id = proj.project_id
INNER JOIN
	capspay.ax_union_local axu
		ON tcg.Union_Local_id = axu.Union_Local_id
LEFT JOIN
	#hdate ON paysht.eor_employee_id = #hdate.eor_employee_id
WHERE
	igrp.eor_id = '1'
	AND 
	cli.Client_Name LIKE '%columbia%'
	AND 
	emp.employee_type_id <> '2'
GROUP BY
	empm.ssn
	,empm.Last_Name
	,empm.First_Name
	,eadd.Addr_Line_1 
	,eadd.Addr_Line_2 
	,eadd.City
	,eadd.state
	,left(eadd.zip,5) 
	,replace(empm.birth_date, '-', '') 
	,empm.Gender
	,cli.Client_Name 
	,proj.Proj_Name 
	,occ.description 
	,replace(#hdate.hire_date, '-', '')
	,isnull(empm.email,'') 
	,CASE axu.union_id WHEN 'NON' THEN 'F' ELSE 'T' END 
ORDER BY
	empm.Last_Name
	,empm.First_Name
	,empm.ssn
	,cli.Client_Name 
	,proj.Proj_Name 
	,occ.description 
	,Union_Flag	
	,Last_Date_Paid

--DROP TEMP TABLE
IF OBJECT_ID('tempdb..#hdate') IS NOT NULL
DROP TABLE #hdate

End;


