SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE procedure [CapsPay].[rp_prudential] 

(
@cinvno CHAR(10) 
)
AS

BEGIN
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
DECLARE @cFileCreationDate CHAR(8), @cFileCreationTime CHAR(8);
DECLARE @nLoanRecords INT, @nDetailRecords INT;
DECLARE @nTotalContributionAmount NUMERIC(9, 2), @nLoanRepaymentAmount NUMERIC(9, 2);
DECLARE @nERMatchAmount NUMERIC(9, 2);
SET @cFileCreationDate = LEFT(CONVERT(CHAR(8), GETDATE(), 112), 8);
SET @cFileCreationTime = LEFT(REPLACE(CONVERT(CHAR(8), GETDATE(), 114), ':',''), 8);

SELECT '001' AS record_type,
	LEFT('COMBINED' + SPACE(20), 10) AS file_type,
	LEFT('764543'  + SPACE(20), 10) AS client_identifier,
	@cFileCreationDate AS file_creation_date,
	@cFileCreationTime AS file_creation_time,
	'C' AS sender,
	SPACE(633) AS filler
INTO #header;


-- GROSS
SELECT 
	cempno
	,SUM(tcg.g_hours) work_units
	,sum(npaid) npaid
	,cpayperiod
	,zz.pay_frequency
	,tcg.union_id AS cunionno
	,cchkno
	,dcheck
	,MAX(tcg.work_end_date) dend
	,SUM(tcg.g_hours) regular_hours
into #gross
from
(
select
	paysht.eor_employee_id AS cempno
	,paysht.pay_sheet_id
	,cast(SUM(tcg.g_gross) as decimal(30,2)) npaid
	,paysht.pay_frequency AS cpayperiod
	,CASE paysht.pay_frequency 
		WHEN 'BW' THEN 6 
		WHEN 'MO' THEN 4 
		WHEN 'W' THEN 7 
		WHEN 'SM' THEN 5 
		WHEN 'D' THEN 3 
		ELSE 7 END AS pay_frequency
	,paysht.check_number AS cchkno
	,igrp.pay_date AS dcheck
FROM
	capspay.pr_invoice_group igrp
INNER JOIN
	capspay.ps_pay_sheet paysht	
		ON igrp.invoice_group_id = paysht.invoice_group_id
		AND paysht.is_deleted = 0
		AND igrp.is_deleted = 0
		AND igrp.is_error = 0
		AND igrp.is_sent_to_accounting = 1
INNER JOIN
	capspay.tc_timecard_header hed	
		ON paysht.pay_sheet_id = hed.pay_sheet_id
		AND hed.is_deleted = 0
inner join 
	capspay.tc_timecard_gross tcg
		on hed.timecard_header_id = tcg.timecard_header_id
		and tcg.is_deleted = 0
WHERE
	igrp.invoice_group_id = @cinvno
GROUP BY
	paysht.eor_employee_id 
	,paysht.pay_sheet_id
	,paysht.pay_frequency 
	,CASE paysht.pay_frequency 
		WHEN 'BW' THEN 6 
		WHEN 'MO' THEN 4 
		WHEN 'W' THEN 7 
		WHEN 'SM' THEN 5 
		WHEN 'D' THEN 3 
		ELSE 7 END 
	,paysht.check_number 
	,igrp.pay_date 

union all 

select
	paysht.eor_employee_id AS cempno
	,paysht.pay_sheet_id
	,cast(SUM(tco.other_pay_total_gross) as decimal(30,2)) npaid
	,paysht.pay_frequency AS cpayperiod
	,CASE paysht.pay_frequency 
		WHEN 'BW' THEN 6 
		WHEN 'MO' THEN 4 
		WHEN 'W' THEN 7 
		WHEN 'SM' THEN 5 
		WHEN 'D' THEN 3 
		ELSE 7 END AS pay_frequency
	,paysht.check_number AS cchkno
	,igrp.pay_date AS dcheck
FROM
	capspay.pr_invoice_group igrp
INNER JOIN
	capspay.ps_pay_sheet paysht	
		ON igrp.invoice_group_id = paysht.invoice_group_id
		AND paysht.is_deleted = 0
		AND igrp.is_deleted = 0
		AND igrp.is_error = 0
		AND igrp.is_sent_to_accounting = 1
INNER JOIN
	capspay.tc_timecard_header hed	
		ON paysht.pay_sheet_id = hed.pay_sheet_id
		AND hed.is_deleted = 0
inner join 
	capspay.tc_other_pay tco
		on hed.timecard_header_id = tco.timecard_header_id
		and tco.is_deleted = 0
WHERE
	igrp.invoice_group_id = @cinvno
GROUP BY
	paysht.eor_employee_id 
	,paysht.pay_sheet_id
	,paysht.pay_frequency 
	,CASE paysht.pay_frequency 
		WHEN 'BW' THEN 6 
		WHEN 'MO' THEN 4 
		WHEN 'W' THEN 7 
		WHEN 'SM' THEN 5 
		WHEN 'D' THEN 3 
		ELSE 7 END 
	,paysht.check_number 
	,igrp.pay_date 

union all 

select
	paysht.eor_employee_id AS cempno
	,paysht.pay_sheet_id
	,cast(SUM(tce.expense_amount) as decimal(30,2)) npaid
	,paysht.pay_frequency AS cpayperiod
	,CASE paysht.pay_frequency 
		WHEN 'BW' THEN 6 
		WHEN 'MO' THEN 4 
		WHEN 'W' THEN 7 
		WHEN 'SM' THEN 5 
		WHEN 'D' THEN 3 
		ELSE 7 END AS pay_frequency
	,paysht.check_number AS cchkno
	,igrp.pay_date AS dcheck
FROM
	capspay.pr_invoice_group igrp
INNER JOIN
	capspay.ps_pay_sheet paysht	
		ON igrp.invoice_group_id = paysht.invoice_group_id
		AND paysht.is_deleted = 0
		AND igrp.is_deleted = 0
		AND igrp.is_error = 0
		AND igrp.is_sent_to_accounting = 1
INNER JOIN
	capspay.tc_timecard_header hed	
		ON paysht.pay_sheet_id = hed.pay_sheet_id
		AND hed.is_deleted = 0
inner join 
	capspay.tc_expense tce
		on hed.timecard_header_id = tce.timecard_header_id
		and tce.is_deleted = 0
WHERE
	igrp.invoice_group_id = @cinvno
GROUP BY
	paysht.eor_employee_id 
	,paysht.pay_sheet_id
	,paysht.pay_frequency 
	,CASE paysht.pay_frequency 
		WHEN 'BW' THEN 6 
		WHEN 'MO' THEN 4 
		WHEN 'W' THEN 7 
		WHEN 'SM' THEN 5 
		WHEN 'D' THEN 3 
		ELSE 7 END 
	,paysht.check_number 
	,igrp.pay_date 
) zz
INNER JOIN
	capspay.ps_pay_sheet paysht	
		ON zz.pay_sheet_id = paysht.pay_sheet_id
		AND paysht.is_deleted = 0
INNER JOIN
	capspay.tc_timecard_header hed	
		ON paysht.pay_sheet_id = hed.pay_sheet_id
		AND hed.is_deleted = 0
inner join 
	capspay.tc_timecard_gross tcg
		on hed.timecard_header_id = tcg.timecard_header_id
		and tcg.is_deleted = 0
group by 
	cempno
	,cpayperiod
	,zz.pay_frequency
	,tcg.union_id 
	,cchkno
	,dcheck
	;


-- 401K DED
SELECT 
	igrp.invoice_group_id AS ctrsno
	,paysht.eor_employee_id AS cempno
	,paysht.ssn AS cpempno
	,ded.deduction_type_id AS cdedcode
	,SUM(case when igrp.project_id = 17840 then 0 else ded.amount end) AS ndedtrfamt
into #deductions
FROM
	capspay.pr_invoice_group igrp
INNER JOIN
	capspay.ps_pay_sheet paysht 	
		ON igrp.invoice_group_id = paysht.invoice_group_id
		AND igrp.is_deleted = 0
		AND paysht.is_deleted = 0
		AND igrp.is_error = 0
		AND igrp.is_sent_to_accounting = 1
INNER JOIN
	capspay.tc_timecard_header hed	
		ON paysht.pay_sheet_id = hed.pay_sheet_id
		AND hed.is_deleted = 0
INNER JOIN
	capspay.tc_timecard_deduction ded	
		ON hed.timecard_header_id = ded.timecard_header_id
		AND ded.is_deleted = 0
INNER JOIN
	capspay.pr_deduction_type payty		
		ON ded.deduction_type_id = payty.deduction_type_id
WHERE
	payty.description LIKE '%401%'
AND
	igrp.invoice_group_id = @cinvno
GROUP BY
	igrp.invoice_group_id 
	,paysht.eor_employee_id 
	,paysht.ssn 
	,ded.deduction_type_id 
	;


-- FRINGES
SELECT
	paysht.eor_employee_id AS cempno
	,fty.fringe_type AS cfeetype
	,SUM(tcf.fringe_amount) AS er_match
into #er_match
FROM
	capspay.pr_invoice_group igrp
INNER JOIN
	capspay.ps_pay_sheet paysht	
		ON igrp.invoice_group_id = paysht.invoice_group_id	
		AND paysht.is_deleted = 0
		AND igrp.is_deleted = 0
		AND igrp.is_error = 0
		AND igrp.is_sent_to_accounting = 1
INNER JOIN
	capspay.tc_timecard_header hed	
		ON paysht.pay_sheet_id = hed.pay_sheet_id				
		AND hed.is_deleted = 0
INNER JOIN
	capspay.tc_fringe tcf			
		ON hed.timecard_header_id = tcf.timecard_header_id
		AND tcf.is_deleted = 0
INNER JOIN
	capspay.fr_fringe_line fln		
		ON tcf.fr_fringe_line_id = fln.fr_fringe_line_id
		AND fln.is_bill_to_client = 1
INNER JOIN
	capspay.fr_fringe_type fty		
		ON fln.fr_fringe_type_id = fty.fr_fringe_type_id
INNER JOIN 
	capspay.tc_timecard_day tcd		
		ON tcf.timecard_day_id = tcd.timecard_day_id
		AND tcd.is_Deleted = 0
WHERE
	igrp.invoice_group_id = @cinvno
	AND
	fln.fr_fringe_type_id = '144'
GROUP BY
	paysht.eor_employee_id 
	,fty.fringe_type

union all

SELECT
	paysht.eor_employee_id AS cempno
	,cff.fee_type AS cfeetype
	,SUM(cast(tcfee.amount as decimal(32,2))) AS er_match
FROM
	capspay.pr_invoice_group igrp
INNER JOIN
	capspay.ps_pay_sheet paysht 
		ON igrp.invoice_group_id = paysht.invoice_group_id
		AND paysht.is_deleted = 0
		AND igrp.is_deleted = 0
		AND igrp.is_error = 0
		AND igrp.is_sent_to_accounting = 1
INNER JOIN
	capspay.tc_timecard_header hed 
		ON paysht.pay_sheet_id = hed.pay_sheet_id
		AND hed.is_deleted = 0
INNER JOIN
	capspay.tc_timecard_billing_fee tcfee
		ON hed.timecard_header_id = tcfee.timecard_header_id
		AND tcfee.is_deleted = 0
INNER JOIN
	capspay.cf_fee_type cff 
		ON tcfee.fee_type_id = cff.fee_type_id
WHERE
	igrp.invoice_group_id = @cinvno
	AND 
	cff.fee_type_id IN (4637,4669)
GROUP BY
	paysht.eor_employee_id 
	,cff.fee_type 

UNION ALL

SELECT
	1283141 AS cempno
	,cff.fee_type AS cfeetype
	,SUM(bfee.rate) AS er_match
FROM
	capspay.pr_invoice_group igrp
inner join 
	capspay.pr_invoice inv
		on igrp.invoice_group_id = inv.invoice_group_id
		and inv.is_deleted = 0
		and igrp.is_deleted = 0
		and igrp.is_error = 0
		and igrp.is_sent_to_accounting = 1
INNER JOIN
	capspay.pa_batch pab 		
		ON inv.invoice_id = pab.invoice_id 
		AND pab.is_deleted = 0
INNER JOIN
	capspay.pa_batch_fee bfee
		ON pab.batch_id = bfee.batch_id
		AND bfee.is_deleted = 0
INNER JOIN
	capspay.cf_fee_type cff 	
		ON bfee.fee_type_id = cff.fee_type_id
WHERE
	igrp.invoice_group_id = @cinvno
	AND
	cff.fee_type_id = 4669
GROUP BY
	cff.fee_type
	;

-- EMP INFO
select
	cempno
	,clname
	,cfname
	,cssn
	,eadd.addr_line_1 as caddr1
	,eadd.addr_line_2 as caddr2
	,eadd.city as ccity
	,eadd.state as cstate
	,eadd.zip as czip
	,dbirth
	,dhire
	,cmarry
	,cemail
	,csex
	,cstatus
	,chomediv
	,chomedept
	,subplan
	,tmss_dept_number
into #ppempy
from
(
select 
	emp.eor_employee_id as cempno
	,empm.last_name as clname
	,empm.first_name as cfname
	,empm.ssn as cssn
	,empm.birth_date as dbirth
	,CASE WHEN emp.eor_hire_date <= '2013-07-01' then '2013-07-01' ELSE emp.eor_hire_date END AS dhire
	,'N/A' AS cmarry
	,empm.email as cemail
	,empm.gender as csex
	,emp.status as cstatus
	,empm.home_division as chomediv
	,empm.home_department as chomedept
	,CASE empm.home_department when '003' then '006' when '044' then '006' else '005' end as subplan
	,case empm.home_department when '003' then 'R1003' when '005' then 'R1005' when '011' then 'R1011' 
		when '014' then 'R1014' when '041' then 'R1041' when '042' then 'R1042' 
		when '043' then 'R1043' when '044' then 'R1044' else 'R1000' end as tmss_dept_number
	,max(paysht.eor_employee_address_res_id) as idadd
FROM
	capspay.pr_invoice_group igrp
inner JOIN
	capspay.ps_pay_sheet paysht	
		ON igrp.invoice_group_id = paysht.invoice_group_id	
		AND paysht.is_deleted = 0
		AND igrp.is_deleted = 0
		AND igrp.is_error = 0
		AND igrp.is_sent_to_accounting = 1	
INNER JOIN
	capspay.eo_eor_employee	emp
		ON paysht.eor_employee_id = emp.eor_employee_id
		AND emp.is_deleted = 0 
inner join
	capspay.eo_eor_employee_master empm
		on emp.eor_employee_master_id = empm.eor_employee_master_id
		and empm.is_deleted = 0
where
	igrp.invoice_group_id = @cinvno
group by
	emp.eor_employee_id 
	,empm.last_name 
	,empm.first_name 
	,empm.ssn 
	,empm.birth_date 
	,emp.eor_hire_date 
	,empm.email 
	,empm.gender 
	,emp.status 
	,empm.home_division 
	,empm.home_department
	,CASE empm.home_department when '003' then '006' when '044' then '006' else '005' end 
	,case empm.home_department when '003' then 'R1003' when '005' then 'R1005' when '011' then 'R1011' 
		when '014' then 'R1014' when '041' then 'R1041' when '042' then 'R1042' 
		when '043' then 'R1043' when '044' then 'R1044' else 'R1000' end 
)zz
INNER JOIN
	capspay.eo_eor_employee_address eadd		
		on zz.idadd = eadd.eor_employee_address_id
		;


SELECT '114' AS transaction_code,
	'01' as sequence_code,
	'764543' as plan_number,
	'A' AS source_1_deferral_catchup,
	'**' AS investment_1_deferral_catchup,
	'6' AS source_2_match,
	'**' AS investment_2_match,
	ISNULL(er_match, 00000.00) AS source_2_er_match,
	' ' AS source_3_non_elective,
	'**' AS investment_3_non_elective,
	ISNULL(#ppempy.subplan, SPACE(10)) as sub_plan_number,
	#gross.cempno, 
	#gross.cpayperiod,
	#gross.pay_frequency AS payroll_frequency,
	CASE #gross.cunionno WHEN 'NON' THEN 'N' ELSE 'Y' END AS union_employee,
	#ppempy.clname, #ppempy.cfname,
	LTRIM(RTRIM(#ppempy.clname)) + ', ' + LTRIM(RTRIM(#ppempy.cfname)) AS employee_name,
	#ppempy.cssn, #ppempy.caddr1, #ppempy.caddr2, #ppempy.ccity, #ppempy.cstate, #ppempy.czip,
	LEFT(CONVERT(CHAR(8), #ppempy.dbirth, 112), 8) birth_date,
	LEFT(CONVERT(CHAR(8), #ppempy.dhire, 112), 8) payroll_company_hired_on,
	#ppempy.cmarry, 
	CASE #ppempy.cmarry WHEN 'M' THEN '2' ELSE '1' END AS marital_status,
	#ppempy.csex as gender,
	CASE #ppempy.csex WHEN 'M' THEN '1' ELSE '2' END AS gender_code,
	CASE #ppempy.cstatus WHEN 'A' THEN '00' WHEN 'T' THEN '32' ELSE '00' END AS ee_status,
	LEFT(CONVERT(CHAR(8), #ppempy.dhire, 112), 8) as effective_date,
	#ppempy.chomediv, #ppempy.chomedept, 
	LEFT(CONVERT(CHAR(8), #ppempy.dhire, 112), 8) rehired_on,
	#gross.cchkno, 
	LEFT(CONVERT(CHAR(8), #gross.dcheck, 112), 8) as check_date,
	LEFT(CONVERT(CHAR(8), #gross.dend, 112), 8) as pay_period_end_date,
	#gross.npaid, 
	ISNULL(#deductions.cdedcode, SPACE(10)) AS cdedcode, ISNULL(#deductions.ndedtrfamt, 0) ndedtrfamt, #ppempy.cemail, #gross.work_units, #gross.regular_hours,
	CONVERT(VARCHAR(10),#ppempy.dhire,112) er_hired_on,
	#gross.npaid as gross_pay_415_hce_414_compensation,
	ISNULL(#ppempy.tmss_dept_number, SPACE(10)) AS tmss_dept_number
INTO #detail_record
FROM #gross JOIN #ppempy ON #gross.cempno = #ppempy.cempno 
	LEFT OUTER JOIN #deductions ON #gross.cempno = #deductions.cempno 
	LEFT OUTER JOIN #er_match ON #gross.cempno = #er_match.cempno 
 

SELECT #ppempy.cssn, #deductions.cpempno, 
	#deductions.ctrsno, #deductions.cdedcode, #deductions.ndedtrfamt,
	'385' AS transaction_code,
	'764543' AS plan_number,
	'1' as date_expected_override,
	'   ' as loan_number,
	'000000000' as loan_repayment_amount,
	'2' as loan_payment_override,
	'PDED' AS loan_payroll_code,
	ISNULL(#ppempy.subplan, SPACE(10)) as sub_plan_number
INTO #loan_record
FROM #deductions JOIN #ppempy ON #deductions.cempno = #ppempy.cempno

SELECT @nDetailRecords = COUNT(*) FROM #detail_record;
SELECT @nLoanRecords = COUNT(*) FROM #loan_record;
-- SELECT @nTotalContributionAmount = SUM(ndedtrfamt) FROM #detail_record;
-- SELECT @nLoanRepaymentAmount = SUM(ndedtrfamt) FROM #loan_record;

SELECT @nTotalContributionAmount = SUM(ISNULL(ndedtrfamt, 0)) FROM #deductions;
IF @nTotalContributionAmount IS NULL
	SET @nTotalContributionAmount = 0;

SELECT @nERMatchAmount = SUM(ISNULL(er_match, 0)) FROM #er_match;
IF @nERMatchAmount IS NULL
	SET @nERMatchAmount = 0;

SELECT @nLoanRepaymentAmount = 0.00;


SELECT '999' AS record_type,
	'COMBINED' AS file_type,
	'764543' AS client_identifier,
	@cFileCreationDate AS file_creation_date,
	@cFileCreationTime AS file_creation_time,
	@nDetailRecords + @nLoanRecords AS detail_record_count,
	@nTotalContributionAmount + @nERMatchAmount AS total_contribution_amount,
	@nLoanRepaymentAmount AS loan_repayment_amount
INTO #trailer;

SELECT * FROM #header;
SELECT * FROM #detail_record;
SELECT * FROM #loan_record;
SELECT * FROM #trailer;

-- DROP TABLES
drop table #gross
drop table #deductions
drop table #er_match
drop table #ppempy

drop table #header
drop table #detail_record
drop table #loan_record
drop table #trailer


end






GO
