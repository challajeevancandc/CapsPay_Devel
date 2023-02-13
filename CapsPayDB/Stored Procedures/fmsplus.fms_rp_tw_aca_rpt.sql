SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
Create Procedure [fmsplus].[fms_rp_tw_aca_rpt]
@P_Start_Date datetime,
@P_End_Date datetime
As
Begin
-------------------------------------------------------------------------------------
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

DECLARE @V_Start DATE 
DECLARE @V_End DATE 
SET @V_Start = DATEADD(day,-11,GETDATE()) -- previous Sunday
SET @V_End = DATEADD(day,-5,GETDATE()) -- previous Saturday

--Droping Temp Tabels 
IF OBJECT_ID('tempdb..#temp') IS NOT NULL
DROP TABLE #temp
IF OBJECT_ID('tempdb..#tempfr') IS NOT NULL
DROP TABLE #tempfr
IF OBJECT_ID('tempdb..#gr') IS NOT NULL
DROP TABLE #gr
IF OBJECT_ID('tempdb..#rate') IS NOT NULL
DROP TABLE #rate

-------------------------------------------------------------------------------------

-- TEMP TABLE - fringes
select
	zz.eor_employee_id
	,emas.Last_Name
	,emas.First_Name
	,emas.SSN
	,pay_sheet_id 
	,client_id
	,project_id
	,schedule_occupation_id
	,sum(amt) fringe
into #tempfr
from
(
SELECT
	emp.eor_employee_id
	,paysht.pay_sheet_id
	,cli.client_id
	,proj.project_id
	,tax.schedule_occupation_id
	,sum(tax.amount) amt
FROM
	capspay.pr_invoice_group igrp
JOIN
	capspay.ps_pay_sheet paysht		
		ON igrp.invoice_group_id = paysht.invoice_group_id
		AND paysht.is_deleted = 0
		AND igrp.is_deleted = 0
		AND igrp.is_error = 0
		AND igrp.is_sent_to_accounting = 1
JOIN
	capspay.tc_timecard_header hed	
		ON paysht.pay_sheet_id = hed.pay_sheet_id		
		AND hed.is_deleted = 0
JOIN
	capspay.tc_timecard_billing_tax tax	
		ON hed.timecard_header_id = tax.timecard_header_id
		AND tax.is_deleted = 0
JOIN
	capspay.eo_eor_employee emp		
		ON paysht.eor_employee_id = emp.eor_employee_id
JOIN
	capspay.cl_client cli			
		ON igrp.client_id = cli.client_id
JOIN
	capspay.cl_project proj			
		ON igrp.project_id = proj.project_id
WHERE
	cli.client_id IN (8363,11464,9691,9763,9799,10150,10184,10188,10236,10237,8177,9757,10168,10466,10057)
	AND
	tax.description NOT like '%HANDLING FEE%'
	AND
	igrp.pay_date BETWEEN (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
GROUP BY 
	emp.eor_employee_id
	,paysht.pay_sheet_id
	,cli.client_id
	,proj.project_id
	,tax.schedule_occupation_id

union all 

SELECT
	emp.eor_employee_id
	,paysht.pay_sheet_id
	,cli.client_id
	,proj.project_id
	,wc.schedule_occupation_id
	,sum(wc.amount) amt
FROM
	capspay.pr_invoice_group igrp
JOIN
	capspay.ps_pay_sheet paysht		
		ON igrp.invoice_group_id = paysht.invoice_group_id
		AND paysht.is_deleted = 0
		AND igrp.is_deleted = 0
		AND igrp.is_error = 0
		AND igrp.is_sent_to_accounting = 1
JOIN
	capspay.tc_timecard_header hed	
		ON paysht.pay_sheet_id = hed.pay_sheet_id		
		AND hed.is_deleted = 0
JOIN
	capspay.tc_timecard_billing_workers_comp wc	
		ON hed.timecard_header_id = wc.timecard_header_id
		AND wc.is_deleted = 0
JOIN
	capspay.eo_eor_employee emp		
		ON paysht.eor_employee_id = emp.eor_employee_id
JOIN
	capspay.cl_client cli			
		ON igrp.client_id = cli.client_id
JOIN
	capspay.cl_project proj			
		ON igrp.project_id = proj.project_id
WHERE
	cli.client_id IN (8363,11464,9691,9763,9799,10150,10184,10188,10236,10237,8177,9757,10168,10466,10057)
	AND
	wc.description NOT like '%HANDLING FEE%'
	AND
	igrp.pay_date BETWEEN (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
GROUP BY 
	emp.eor_employee_id
	,paysht.pay_sheet_id
	,cli.client_id
	,proj.project_id
	,wc.schedule_occupation_id

union all 

SELECT
	emp.eor_employee_id
	,paysht.pay_sheet_id
	,cli.client_id
	,proj.project_id
	,fee.schedule_occupation_id
	,sum(fee.amount) amt
FROM
	capspay.pr_invoice_group igrp
JOIN
	capspay.ps_pay_sheet paysht		
		ON igrp.invoice_group_id = paysht.invoice_group_id
		AND paysht.is_deleted = 0
		AND igrp.is_deleted = 0
		AND igrp.is_error = 0
		AND igrp.is_sent_to_accounting = 1
JOIN
	capspay.tc_timecard_header hed	
		ON paysht.pay_sheet_id = hed.pay_sheet_id		
		AND hed.is_deleted = 0
JOIN
	capspay.tc_timecard_billing_fee fee	
		ON hed.timecard_header_id = fee.timecard_header_id
		AND fee.is_deleted = 0
JOIN
	capspay.eo_eor_employee emp		
		ON paysht.eor_employee_id = emp.eor_employee_id
JOIN
	capspay.cl_client cli			
		ON igrp.client_id = cli.client_id
JOIN
	capspay.cl_project proj			
		ON igrp.project_id = proj.project_id
WHERE
	cli.client_id IN (8363,11464,9691,9763,9799,10150,10184,10188,10236,10237,8177,9757,10168,10466,10057)
	AND
	fee.description like '%postage%'
	AND
	igrp.pay_date BETWEEN (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
GROUP BY 
	emp.eor_employee_id
	,paysht.pay_sheet_id
	,cli.client_id
	,proj.project_id
	,fee.schedule_occupation_id
) zz
inner JOIN
	capspay.eo_eor_employee emp		
		ON zz.Eor_Employee_Id = emp.Eor_Employee_Id
		and emp.is_deleted = 0
inner join 
	capspay.eo_eor_employee_master emas
		on emp.eor_employee_master_id = emas.eor_employee_master_id
		and emas.is_deleted = 0
group by 
	zz.eor_employee_id
	,emas.Last_Name
	,emas.First_Name
	,emas.SSN
	,pay_sheet_id 
	,client_id
	,project_id
	,schedule_occupation_id
order by 
	emas.Last_Name
	,emas.First_Name
	,emas.SSN
	,pay_sheet_id 
	,client_id
	,project_id
	,schedule_occupation_id
	;


select
	zz.eor_employee_id
	,emas.last_name
	,emas.first_name
	,emas.ssn
	,client_id
	,project_id
	,schedule_occupation_id
	,sum(gross) gross
into #gr
from
(
SELECT
	paysht.eor_employee_id
	,igrp.client_id
	,igrp.project_id
	,occ.schedule_occupation_id
	,SUM(tcg.g_gross) AS gross
FROM
	capspay.pr_invoice_group igrp
inner JOIN
	capspay.ps_pay_sheet paysht		
		ON igrp.Invoice_Group_Id = paysht.Invoice_Group_Id
		AND paysht.is_deleted = 0
		AND igrp.is_deleted = 0
		AND igrp.is_error = 0
		AND igrp.is_sent_to_accounting = 1
inner JOIN
	capspay.tc_timecard_header hed
		on paysht.pay_sheet_id = hed.pay_sheet_id
		and hed.is_deleted = 0
inner join 
	CapsPay.vw_tc_timecard_gross tcg
		on hed.timecard_header_id = tcg.timecard_header_id
		and tcg.is_deleted = 0
INNER JOIN 
	capspay.pr_pay_type payty
		ON tcg.Pay_type_id = payty.Pay_type_id
inner join 
	capspay.hg_schedule_occupation occ
		on tcg.schedule_occupation_id = occ.schedule_occupation_id
WHERE
	igrp.client_id IN (8363,11464,9691,9763,9799,10150,10184,10188,10236,10237,8177,9757,10168,10466,10057)
AND
	igrp.pay_date BETWEEN (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
AND 
	occ.description NOT LIKE '%extra%'
AND 
	(payty.is_fringeable = 1 or payty.pay_type in 
	('178','179','230','262','267','268','262','267','268','327','328','347','410','815','820','PI','367','94','406','SICK'))
AND
	paysht.Employee_Type_Id <> 2
GROUP BY
	paysht.eor_employee_id
	,igrp.client_id
	,igrp.project_id
	,occ.schedule_occupation_id

union all 

SELECT
	paysht.eor_employee_id
	,igrp.client_id
	,igrp.project_id
	,occ.schedule_occupation_id
	,SUM(tce.expense_amount) AS gross
FROM
	capspay.pr_invoice_group igrp
inner JOIN
	capspay.ps_pay_sheet paysht		
		ON igrp.Invoice_Group_Id = paysht.Invoice_Group_Id
		AND paysht.is_deleted = 0
		AND igrp.is_deleted = 0
		AND igrp.is_error = 0
		AND igrp.is_sent_to_accounting = 1
inner JOIN
	capspay.tc_timecard_header hed
		on paysht.pay_sheet_id = hed.pay_sheet_id
		and hed.is_deleted = 0
inner join 
	CapsPay.vw_tc_expense tce
		on hed.timecard_header_id = tce.timecard_header_id
		and tce.is_deleted = 0
INNER JOIN 
	capspay.pr_pay_type payty
		ON tce.Pay_type_id = payty.Pay_type_id
inner join 
	capspay.tc_timecard_day tcd
		on hed.timecard_header_id = tcd.timecard_header_id
		and tcd.is_deleted = 0
inner join 
	capspay.hg_schedule_occupation occ
		on tcd.schedule_occupation_id = occ.schedule_occupation_id
WHERE
	igrp.client_id IN (8363,11464,9691,9763,9799,10150,10184,10188,10236,10237,8177,9757,10168,10466,10057)
AND
	igrp.pay_date BETWEEN (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
AND 
	occ.description NOT LIKE '%extra%'
AND 
	(payty.is_fringeable = 1 or payty.pay_type in 
	('178','179','230','262','267','268','262','267','268','327','328','347','410','815','820','PI','367','94','406','SICK'))
AND
	paysht.Employee_Type_Id <> 2
GROUP BY
	paysht.eor_employee_id
	,igrp.client_id
	,igrp.project_id
	,occ.schedule_occupation_id

union all 

SELECT
	paysht.eor_employee_id
	,igrp.client_id
	,igrp.project_id
	,occ.schedule_occupation_id
	,SUM(tco.other_pay_total_gross) AS gross
FROM
	capspay.pr_invoice_group igrp
inner JOIN
	capspay.ps_pay_sheet paysht		
		ON igrp.Invoice_Group_Id = paysht.Invoice_Group_Id
		AND paysht.is_deleted = 0
		AND igrp.is_deleted = 0
		AND igrp.is_error = 0
		AND igrp.is_sent_to_accounting = 1
inner JOIN
	capspay.tc_timecard_header hed
		on paysht.pay_sheet_id = hed.pay_sheet_id
		and hed.is_deleted = 0
inner join 
	CapsPay.vw_Tc_Other_Pay tco
		on hed.timecard_header_id = tco.timecard_header_id
		and tco.is_deleted = 0
INNER JOIN 
	capspay.pr_pay_type payty
		ON tco.Pay_type_id = payty.Pay_type_id
inner join 
	capspay.tc_timecard_day tcd
		on hed.timecard_header_id = tcd.timecard_header_id
		and tcd.is_deleted = 0
inner join 
	capspay.hg_schedule_occupation occ
		on tcd.schedule_occupation_id = occ.schedule_occupation_id
WHERE
	igrp.client_id IN (8363,11464,9691,9763,9799,10150,10184,10188,10236,10237,8177,9757,10168,10466,10057)
AND
	igrp.pay_date BETWEEN (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
AND 
	occ.description NOT LIKE '%extra%'
AND 
	(payty.is_fringeable = 1 or payty.pay_type in 
	('178','179','230','262','267','268','262','267','268','327','328','347','410','815','820','PI','367','94','406','SICK'))
AND
	paysht.Employee_Type_Id <> 2
GROUP BY
	paysht.eor_employee_id
	,igrp.client_id
	,igrp.project_id
	,occ.schedule_occupation_id
) zz
inner JOIN
	capspay.eo_eor_employee emp		
		ON zz.Eor_Employee_Id = emp.Eor_Employee_Id
		and emp.is_deleted = 0
inner join 
	capspay.eo_eor_employee_master emas
		on emp.eor_employee_master_id = emas.eor_employee_master_id
		and emas.is_deleted = 0
group by 
	zz.eor_employee_id
	,emas.last_name
	,emas.first_name
	,emas.ssn
	,client_id
	,project_id
	,schedule_occupation_id
order by 
	emas.last_name
	,emas.first_name
	,emas.ssn
	,client_id
	,project_id
	,schedule_occupation_id
	;


SELECT
	paysht.Eor_Employee_Id
	,tcg.union_id
	,igrp.client_id
	,igrp.project_id
	,occ.schedule_occupation_id
	,DATEADD(wk,DATEDIFF(wk,0,tcg.work_start_date),5) wedate
	,SUM(tcg.g_hours) AS units
	,COUNT(DISTINCT tcg.work_start_date) days
	,tcg.g_calc_pay_rate as pay_rate
into #rate
FROM
	capspay.pr_invoice_group igrp
inner JOIN
	capspay.ps_pay_sheet paysht		
		ON igrp.Invoice_Group_Id = paysht.Invoice_Group_Id
		AND paysht.is_deleted = 0
		AND igrp.is_deleted = 0
		AND igrp.is_error = 0
		AND igrp.is_sent_to_accounting = 1
inner JOIN
	capspay.tc_timecard_header hed
		on paysht.pay_sheet_id = hed.pay_sheet_id
		and hed.is_deleted = 0
inner join 
	CapsPay.vw_tc_timecard_gross tcg
		on hed.timecard_header_id = tcg.timecard_header_id
		and tcg.is_deleted = 0
INNER JOIN 
	capspay.pr_pay_type payty
		ON tcg.Pay_type_id = payty.Pay_type_id
inner join 
	capspay.hg_schedule_occupation occ
		on tcg.schedule_occupation_id = occ.schedule_occupation_id
WHERE
	igrp.client_id IN (8363,11464,9691,9763,9799,10150,10184,10188,10236,10237,8177,9757,10168,10466,10057)
AND
	igrp.pay_date BETWEEN (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
AND 
	occ.description NOT LIKE '%extra%'
AND 
	(payty.is_fringeable = 1 or payty.pay_type in 
	('178','179','230','262','267','268','262','267','268','327','328','347','410','815','820','PI','367','94','406','SICK'))
AND
	paysht.Employee_Type_Id <> 2
GROUP BY
	paysht.Eor_Employee_Id
	,tcg.union_id
	,igrp.client_id
	,igrp.project_id
	,occ.schedule_occupation_id
	,DATEADD(wk,DATEDIFF(wk,0,tcg.work_start_date),5) 
	,tcg.g_calc_pay_rate
	;


select
	emas.ssn AS 'SSN'
	,CONCAT(emas.last_name,', ',emas.first_name) AS 'Employee Name'
	,rate.union_id AS 'Union ID'
	,cli.client_name AS 'Client Name'
	,proj.proj_name AS 'Project Name'
	,CASE 
		WHEN cli.client_name LIKE '%stz%'
		THEN 'Full-time'
		ELSE 'Variable'
		END AS 'Employee Type'
	,emas.gender AS 'Gender'
	,CONVERT(CHAR(10),emas.birth_date,126) AS 'Birth Date'
	,'' AS 'Tax ID'
	,ISNULL(corp.corp_name,'') AS 'Corp Name'
	,eadd.addr_line_1 AS 'Address 1'
	,isnull(eadd.addr_line_2,'') AS 'Address 2'
	,eadd.city AS 'City'
	,eadd.state AS 'State'
	,eadd.zip AS 'Zip'
	,eadd.city AS 'Home City'
	,emas.phone1 AS 'Phone'
	,emas.email AS 'Email'
	,'' AS 'GST'
	,CONVERT(CHAR(10),emp.eor_hire_date,126) AS 'Hire Date'
	,occ.occ_code AS 'Occupation Code'
	,occ.description AS 'Occupation Description'
	,'' AS 'EPIID'
	,CONVERT(CHAR(10),rate.wedate,126) AS 'Wk End Date'
	,gr.gross AS 'Gross'
	,ISNULL(fr.fringe,'0') AS 'Fringe'
	,rate.units AS 'Units'
	,rate.days AS 'Days'
	,cli.client_name AS 'Division'
	,rate.pay_rate AS 'Pay Rate'
from
	#gr gr
inner join 
	#rate rate
		on gr.Eor_Employee_Id = rate.Eor_Employee_Id
		and gr.Client_Id = rate.Client_Id
		and gr.Project_Id = rate.Project_Id
		and gr.schedule_occupation_id = rate.schedule_occupation_id
left join 
	#tempfr fr
		on gr.Eor_Employee_Id = fr.Eor_Employee_Id
		and gr.Client_Id = fr.Client_Id
		and gr.Project_Id = fr.Project_Id
		and gr.schedule_occupation_id = fr.schedule_occupation_id
inner join 
	capspay.eo_eor_employee emp
		on gr.Eor_Employee_Id = emp.eor_employee_id
inner join 
	capspay.eo_eor_employee_master emas
		on emp.eor_employee_master_id = emas.eor_employee_master_id
left join 
	capspay.Eo_Eor_Loan_Out_Corp corp
		on emp.eor_loan_out_corp_id = corp.eor_loan_out_corp_id
left join 
	capspay.Eo_Eor_Employee_Address eadd
		on emp.eor_employee_id = eadd.eor_employee_id
		and eadd.is_latest = 1
		and eadd.addr_type = 'p'
left join 
	capspay.cl_client cli
		on gr.client_id = cli.client_id
left join 
	capspay.cl_project proj
		on gr.project_id = proj.project_id
left join 
	capspay.Hg_Schedule_Occupation occ
		on gr.schedule_occupation_id = occ.schedule_occupation_id
order by 
	CONCAT(emas.last_name,', ',emas.first_name) 
	,emas.ssn
	,rate.union_id 
	,cli.client_name 
	,proj.proj_name 
	,occ.occ_code 
	,occ.description 
	,CONVERT(CHAR(10),rate.wedate,126) 
	,rate.pay_rate 
create table #temp(startdate date, enddate date, rep_name varchar(100))
insert into #temp values( Case when @P_Start_Date is null then @V_Start else @P_Start_Date end ,
					  Case when @P_End_Date is null then @V_End else @P_End_Date end, 'TW ACA Report')
select * from #temp

--Droping Temp Tabels 
IF OBJECT_ID('tempdb..#temp') IS NOT NULL
DROP TABLE #temp
IF OBJECT_ID('tempdb..#tempfr') IS NOT NULL
DROP TABLE #tempfr
IF OBJECT_ID('tempdb..#gr') IS NOT NULL
DROP TABLE #gr
IF OBJECT_ID('tempdb..#rate') IS NOT NULL
DROP TABLE #rate
End