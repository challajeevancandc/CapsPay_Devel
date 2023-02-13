SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
Create Procedure [fmsplus].[fms_rp_bmp_sick_balance_rpt]
@P_Start_Date_ytd datetime,
@P_Start_Date datetime,
@P_End_Date datetime
As
Begin
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED; 

DECLARE @V_Start_Date_ytd DATE ;
DECLARE @V_Start DATE ;
DECLARE @V_End DATE ;
SET @V_Start_Date_ytd = '2019-01-01'
SET @V_Start = DATEADD(wk,DATEDIFF(wk,0,getdate()),-1) ; -- starting sunday of current week
SET @V_End = DATEADD(wk,DATEDIFF(wk,0,getdate()),5)  ; -- ending saturday of current week

--Droping Temp Tabels 
IF OBJECT_ID('tempdb..#temp') IS NOT NULL
DROP TABLE #temp
IF OBJECT_ID('tempdb..#sick') IS NOT NULL
DROP TABLE #sick
IF OBJECT_ID('tempdb..#cs') IS NOT NULL
DROP TABLE #cs
IF OBJECT_ID('tempdb..#l') IS NOT NULL
DROP TABLE #l
-----------------------------------------------------------

-- YTD SICK BALANCE
SELECT
	paysht.Eor_Employee_Id
	,80-sum(case when sch.is_exempt_ind = 1 then tcg.g_hours*8
		else tcg.g_hours end) sick
into #sick
FROM
	capspay.pr_invoice_group igrp
INNER JOIN
	capspay.ps_pay_sheet paysht 
		ON igrp.Invoice_Group_Id = paysht.Invoice_Group_Id
		AND paysht.is_deleted = 0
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
inner join
	capspay.hg_schedule_occupation occ 
		on tcg.schedule_occupation_id = occ.schedule_occupation_id
inner join 
	capspay.hg_schedule sch 
		on occ.schedule_id = sch.schedule_id	
INNER JOIN
	capspay.pr_pay_type payty
		ON tcg.pay_type_id = payty.pay_type_id
INNER JOIN
	capspay.cl_client cli 
		ON igrp.client_id = cli.client_id
WHERE
	cli.Client_Sick_Time_Pool_Id = 5 -- BMP Sick Time Pool
	AND 
	payty.description LIKE '%sick%'
	AND 
	igrp.pay_date BETWEEN (Case when @P_Start_Date_ytd is null then @V_Start_Date_ytd else @P_Start_Date_ytd end) AND (Case when @P_End_Date is null then @V_End else @P_End_Date end)
group by 
	paysht.Eor_Employee_Id;


-- CURRENT PERIOD SICK TAKEN
SELECT
	paysht.Eor_Employee_Id
	,sum(case when sch.is_exempt_ind = 1 then tcg.g_hours*8
		else tcg.g_hours end) sick
into #cs
FROM
	capspay.pr_invoice_group igrp
INNER JOIN
	capspay.ps_pay_sheet paysht 
		ON igrp.Invoice_Group_Id = paysht.Invoice_Group_Id
		AND paysht.is_deleted = 0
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
inner join
	capspay.hg_schedule_occupation occ 
		on tcg.schedule_occupation_id = occ.schedule_occupation_id
inner join 
	capspay.hg_schedule sch 
		on occ.schedule_id = sch.schedule_id	
INNER JOIN
	capspay.pr_pay_type payty
		ON tcg.pay_type_id = payty.pay_type_id
INNER JOIN
	capspay.cl_client cli 
		ON igrp.client_id = cli.client_id
WHERE
	cli.Client_Sick_Time_Pool_Id = 5 -- BMP Sick Time Pool
	AND 
	payty.description LIKE '%sick%'
	AND 
	igrp.Pay_Date BETWEEN (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
group by 
	paysht.Eor_Employee_Id	;


-- Last Sick Date Taken and Client
select distinct 
	zz.Eor_Employee_Id
	,tcg.Work_Start_Date as ld
	,cli.Client_Name
into #l
from
(
SELECT
	paysht.Eor_Employee_Id
	,max(tcg.timecard_gross_id) id
FROM
	capspay.pr_invoice_group igrp
INNER JOIN
	capspay.ps_pay_sheet paysht 
		ON igrp.Invoice_Group_Id = paysht.Invoice_Group_Id
		AND paysht.is_deleted = 0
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
	capspay.pr_pay_type payty
		ON tcg.pay_type_id = payty.pay_type_id
INNER JOIN
	capspay.cl_client cli 
		ON igrp.client_id = cli.client_id
WHERE
	cli.Client_Sick_Time_Pool_Id = 5 -- BMP Sick Time Pool
	AND 
	payty.description LIKE '%sick%'
	AND 
	igrp.Pay_Date BETWEEN (Case when @P_Start_Date_ytd is null then @V_Start_Date_ytd else @P_Start_Date_ytd end) AND (Case when @P_End_Date is null then @V_End else @P_End_Date end)
group by 
	paysht.Eor_Employee_Id
) zz
inner join 
	CapsPay.vw_tc_timecard_gross tcg
		on zz.id = tcg.Timecard_Gross_Id
inner join 
	capspay.tc_timecard_header hed
		on tcg.Timecard_Header_Id = hed.Timecard_Header_Id
inner join 
	capspay.Pa_Batch bat
		on bat.Batch_Id = hed.Batch_Id
inner join 
	capspay.Cl_Project proj
		on bat.Project_Id = proj.Project_Id
inner join 
	capspay.Cl_Client cli
		on proj.Client_Id = cli.Client_Id	;


-- FINAL QUERY
select distinct 
	emas.SSN
	,emas.Last_Name
	,emas.First_Name
	,isnull(s.sick,80) Sick_Balance
	,isnull(cs.sick,0) Sick_Taken_This_Period
	,isnull(convert(varchar,l.ld,101),'') Last_Sick_Date_Taken
	,isnull(l.Client_Name,'') Last_Client_Sick_Taken
from 
	capspay.pr_invoice_group igrp 
inner join 
	capspay.ps_pay_sheet paysht
		on igrp.invoice_group_id = paysht.invoice_group_id
		and igrp.Is_Deleted = 0
		and igrp.Is_Error = 0
		and igrp.Is_Sent_To_Accounting = 1
		and paysht.Is_Deleted = 0
INNER JOIN
	capspay.cl_client cli 
		ON igrp.client_id = cli.client_id
inner join
	capspay.eo_eor_employee emp
		on paysht.eor_employee_id = emp.eor_employee_id 
inner join 
	capspay.eo_eor_employee_master emas
		on emp.eor_employee_master_id = emas.eor_employee_master_id
left join 
	#sick s
		on paysht.Eor_Employee_Id = s.Eor_Employee_Id
left join 
	#cs cs
		on paysht.Eor_Employee_Id = cs.Eor_Employee_Id
left join 
	#l l
		on paysht.Eor_Employee_Id = l.Eor_Employee_Id
WHERE
	cli.Client_Sick_Time_Pool_Id = 5 -- BMP Sick Time Pool
	and
	igrp.pay_date BETWEEN (Case when @P_Start_Date_ytd is null then @V_Start_Date_ytd else @P_Start_Date_ytd end) AND (Case when @P_End_Date is null then @V_End else @P_End_Date end)
order by 
	emas.Last_Name
	,emas.First_Name
	,emas.SSN	

create table #temp(startyear date,startdate date, enddate date, rep_name varchar(100))
insert into #temp values(Case when @P_Start_Date_ytd is null then @V_Start_Date_ytd else @P_Start_Date_ytd end, 
						 Case when @P_Start_Date is null then @V_Start else @P_Start_Date end ,
						 Case when @P_End_Date is null then @V_End else @P_End_Date end, 'BMP- Sick balance Report')
select * from #temp

--Droping Temp Tabels 
IF OBJECT_ID('tempdb..#temp') IS NOT NULL
DROP TABLE #temp
IF OBJECT_ID('tempdb..#sick') IS NOT NULL
DROP TABLE #sick
IF OBJECT_ID('tempdb..#cs') IS NOT NULL
DROP TABLE #cs
IF OBJECT_ID('tempdb..#l') IS NOT NULL
DROP TABLE #l

End