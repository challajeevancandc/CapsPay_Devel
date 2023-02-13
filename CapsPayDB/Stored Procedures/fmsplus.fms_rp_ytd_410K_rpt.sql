SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
Create PROCEDURE [fmsplus].[fms_rp_ytd_410K_rpt]
@P_Start_Date datetime,
@P_End_Date datetime
AS
-- No Lock
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED; 

Begin
DECLARE @V_Start DATE
DECLARE @V_End DATE 
SET @V_Start = DATEADD(yy, DATEDIFF(yy, 0, GETDATE()), 0) -- first date of current year
SET @V_End = DATEADD(wk,DATEDIFF(wk,0,getdate()),5)  -- ending saturday of this pay week

--Droping Temp Tabels 
IF OBJECT_ID('tempdb..#temp') IS NOT NULL
DROP TABLE #temp;
IF OBJECT_ID('tempdb..#gr') IS NOT NULL
DROP TABLE #gr;
IF OBJECT_ID('tempdb..#nq') IS NOT NULL
DROP TABLE #nq;

---------------------------------------------------------------------------------------------------------------------------------

-- start ytd gross query 
select
	eor_employee_id
	,sum(ytdgross) g
into #gr
from 
(
SELECT
	paysht.eor_employee_id
	,SUM(tcg.g_gross) AS ytdgross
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
	capspay.cl_client cli 
		ON igrp.client_id = cli.client_id
WHERE
	igrp.pay_date BETWEEN (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
	AND 
	paysht.employee_type_id <> 2
GROUP BY
	paysht.eor_employee_id

union all 

SELECT
	paysht.eor_employee_id
	,SUM(tco.other_pay_total_gross) AS ytdgross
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
	CapsPay.vw_Tc_Other_Pay tco
		on hed.timecard_header_id = tco.timecard_header_id 
		and tco.Is_Deleted = 0
INNER JOIN
	capspay.cl_client cli 
		ON igrp.client_id = cli.client_id
WHERE
	igrp.pay_date BETWEEN (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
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
		and hed.Is_Deleted = 0
inner join
	CapsPay.vw_tc_expense tce
		on hed.timecard_header_id = tce.timecard_header_id 
		and tce.Is_Deleted = 0
INNER JOIN
	capspay.cl_client cli 
		ON igrp.client_id = cli.client_id
WHERE
	igrp.pay_date BETWEEN (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
	AND 
	paysht.employee_type_id <> 2
GROUP BY
	paysht.eor_employee_id
) zz
group by 
	eor_employee_id	;


-- Any Non-Qualified Deductions taken
SELECT
	paysht.eor_employee_id
	,SUM(tcd.amount) nqdc
into #nq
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
INNER JOIN
	capspay.tc_timecard_billing_deduction tcd 
		ON hed.timecard_header_id = tcd.timecard_header_id
		AND tcd.is_deleted = 0
INNER JOIN
	capspay.cl_client cli 
		ON igrp.client_id = cli.client_id
WHERE
	igrp.pay_date BETWEEN (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
	AND 
	tcd.deduction_type_id like '%NQDC%'
	AND 
	paysht.employee_type_id <> 2
GROUP BY
	paysht.eor_employee_id	;


-- start ytd 401k deduction query
SELECT
	eor.corp_code as EOR
	,concat(empm.last_name,', ',empm.first_name,' ',empm.middle_initial) Employee_Name
	,empm.SSN
	,dedty.deduction_type as Ded_Type
	,SUM(ded.amount) YTD_401K
	,gr.g as Gross
	,isnull(nq.nqdc,0) NQDC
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
	capspay.tc_timecard_header hed 
		ON paysht.Pay_Sheet_Id = hed.Pay_Sheet_Id
		AND hed.is_Deleted = 0
INNER JOIN
	capspay.tc_timecard_deduction ded 
		ON hed.timecard_header_id = ded.timecard_header_id
		AND ded.is_Deleted = 0
inner join 
	capspay.eo_eor_employee emp
		on paysht.eor_employee_id = emp.eor_employee_id
inner join 
	capspay.eo_eor_employee_master empm
		on emp.eor_employee_master_id = empm.eor_employee_master_id
INNER JOIN 
	capspay.pr_deduction_type dedty 
		ON ded.Deduction_Type_Id = dedty.Deduction_Type_Id
inner join 
	capspay.Aa_Eor eor
		on igrp.eor_id = eor.eor_id
left join 
	#gr gr
		on paysht.eor_employee_id = gr.eor_employee_id
left join 
	#nq nq
		on paysht.eor_employee_id = nq.eor_employee_id
WHERE
	dedty.description LIKE '%401%'
	AND 
	igrp.pay_date BETWEEN (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
	AND 
	paysht.Employee_Type_Id <> 2
GROUP BY
	eor.corp_code
	,concat(empm.last_name,', ',empm.first_name,' ',empm.middle_initial) 
	,empm.SSN
	,dedty.deduction_type
	,gr.g
	,isnull(nq.nqdc,0)
order by 
	EOR
	,Employee_Name
	,empm.SSN
	,Ded_Type	


create table #temp(startdate date, enddate date, rep_name varchar(100))
insert into #temp values( Case when @P_Start_Date is null then @V_Start else @P_Start_Date end ,
					      Case when @P_End_Date is null then @V_End else @P_End_Date end, 'YTD 410K Report')
select * from #temp

--Droping Temp Tabels 
IF OBJECT_ID('tempdb..#temp') IS NOT NULL
DROP TABLE #temp;
IF OBJECT_ID('tempdb..#gr') IS NOT NULL
DROP TABLE #gr;
IF OBJECT_ID('tempdb..#nq') IS NOT NULL
DROP TABLE #nq;

End;


