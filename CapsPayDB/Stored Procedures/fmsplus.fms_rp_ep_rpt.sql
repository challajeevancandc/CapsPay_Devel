SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
Create PROCEDURE [fmsplus].[fms_rp_ep_rpt]
@P_Start_Date datetime,
@P_End_Date datetime
AS
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED; 

Begin

SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

DECLARE @V_Start DATE 
DECLARE @V_End DATE 
SET @V_Start = DATEADD(wk, -1, DATEADD(DAY, 1-DATEPART(WEEKDAY, GETDATE()), DATEDIFF(dd, 0, GETDATE()))) ; -- starting sunday of previous week
SET @V_End = DATEADD(wk, 0, DATEADD(DAY, 0-DATEPART(WEEKDAY, GETDATE()), DATEDIFF(dd, 0, GETDATE()))) ; -- ending saturday of previous week
--Droping Temp Tabels 
IF OBJECT_ID('tempdb..#temp') IS NOT NULL
DROP TABLE #temp
IF OBJECT_ID('tempdb..#hours') IS NOT NULL
DROP TABLE #hours
IF OBJECT_ID('tempdb..#days') IS NOT NULL
DROP TABLE #days
IF OBJECT_ID('tempdb..#d1') IS NOT NULL
DROP TABLE #d1
IF OBJECT_ID('tempdb..#sick') IS NOT NULL
DROP TABLE #sick
IF OBJECT_ID('tempdb..#tid') IS NOT NULL
DROP TABLE #tid
IF OBJECT_ID('tempdb..#hours1') IS NOT NULL
DROP TABLE #hours1
IF OBJECT_ID('tempdb..#days1') IS NOT NULL
DROP TABLE #days1
IF OBJECT_ID('tempdb..#d11') IS NOT NULL
DROP TABLE #d11
IF OBJECT_ID('tempdb..#sick1') IS NOT NULL
DROP TABLE #sick1
IF OBJECT_ID('tempdb..#tid1') IS NOT NULL
DROP TABLE #tid1
IF OBJECT_ID('tempdb..#tempproj') IS NOT NULL
DROP TABLE #tempproj;

CREATE TABLE #tempproj(showid INT IDENTITY(1,1),
job_number VARCHAR(40),project VARCHAR(100),client VARCHAR(30),idproject int,idclient INT)
-------------------------------------------------------------
-- Assigning Show IDs to projects without
insert into #tempproj
select 
   proj.job_number
       ,proj.proj_name AS project
       ,cli.am_customer_num AS client
       ,proj.project_id AS idproject
       ,cli.client_id AS idclient
--into #tempproj
from 
	capspay.cl_project proj
INNER JOIN
	capspay.cl_client cli
		on proj.client_id = cli.client_id
        and proj.is_deleted = 0
        and cli.is_deleted = 0
where
       proj.client_id in (10679,9701,7631,10310,10466,8177,9757,10168,8363,10057,9691,9763
						,9799,10150,10184,10188,10236,10237,8597,10431,11222,11261,11178
						,11350,11355,11697,11718,11369,11542,11020,11414,11189,11442,11195,11761,12852,12862,13001)
and
       (proj.job_number = '' or proj.job_number in ('0','00','000','0000','00000','000000','0000000') or proj.job_number is null) 
and
       proj.project_id not in (select distinct idproject from #tempproj)




--insert into #tempproj (project,client,idproject,idclient) 
--select proj_name, am_customer_num, project_id, client_id from #tempproj
--drop table #tempproj

-----------------------------------------------------------
-- All Other EP Clients

-- HOURS
select
	yy.pay_sheet_id
	,yy.client_id
	,yy.project_id
	,yy.eor_employee_id
	,yy.Schedule_Occupation_Id
	,yy.union_local_id
	,yy.work_state
	,sum(case
		when yy.Is_Exempt_Ind = 1	then yy.days * 8
		when yy.range_dates = 1		then yy.days * 8
		else yy.days end) as hrs
into #hours
from
(
select
	zz.pay_sheet_id
	,zz.client_id
	,zz.project_id
	,zz.eor_employee_id
	,zz.timecard_gross_id
	,zz.Schedule_Occupation_Id
	,zz.union_local_id
	,zz.work_state
	,sch.is_exempt_ind 
	,case 
		when sch.Is_Exempt_Ind = 1 and zz.d >= 14							then zz.d - 4 
		when sch.Is_Exempt_Ind = 1 and zz.d >= 7							then zz.d - 2 
		when zz.range_dates = 1 and sch.Is_Exempt_Ind = 1 and zz.d >= 14	then zz.d - 4  
		when zz.range_dates = 1 and sch.Is_Exempt_Ind = 1 and zz.d >= 7		then zz.d - 2 
		else zz.d end as days
	,zz.range_dates
from
(
select
	paysht.pay_sheet_id
	,igrp.client_id
	,igrp.project_id
	,paysht.eor_employee_id
	,tcg.timecard_gross_id
	,tcg.Schedule_Occupation_Id
	,tcg.union_local_id
	,tcg.work_state
	,case 
		when tcg.work_start_date <> tcg.work_end_date and tcg.g_hours = 1	then (datediff(d,tcg.work_start_date,tcg.work_end_date) + 1)
		when tcg.work_start_date <> tcg.work_end_date and tcg.g_hours < 0	then (datediff(d,tcg.work_start_date,tcg.work_end_date) + 1) * -1
		when tcg.work_start_date <> tcg.work_end_date and tcg.g_hours != 1	then (datediff(d,tcg.work_start_date,tcg.work_end_date) + 1)
		else tcg.g_hours end as d
	,tcg.work_start_date
	,tcg.work_end_date
	,case when tcg.work_start_date <> tcg.work_end_date then 1 else 0 end as range_dates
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
	capspay.pr_pay_type payty
		on tcg.pay_type_id = payty.pay_type_id
where 
	igrp.client_id IN (10679,9701,7631,10310,8597,10431,11222,11261,9701,7631,10310,11178,11350,11355,11697,11718,11369,11542,11020,11414,11189,11442,11195,11761,12852,12862,13001)
	AND
	igrp.pay_date BETWEEN (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
	and
	(payty.is_sicktime_accrual = 1 or payty.pay_type in (
	'178','179','230','262','267','268','262','267','268','327','328','347','410','815','820','PI','367','94','406','SICK',
	'365','FLH','13','145','424','94','478','346','144','60','381','382','005','423','172','372','14','242','3PS',
	'3PS','432','328','004','91','391','101','411','327','61','383','003','SICK1','704'))		
)zz
inner join 
	capspay.hg_schedule_occupation occ
		on zz.schedule_occupation_id = occ.schedule_occupation_id
inner join 
	capspay.hg_schedule sch 
		on occ.schedule_id = sch.schedule_id	
)yy
group by
	yy.pay_sheet_id
	,yy.client_id
	,yy.project_id
	,yy.eor_employee_id
	,yy.Schedule_Occupation_Id
	,yy.union_local_id
	,yy.work_state	;


-- DAYS
SELECT 
	Pay_Sheet_Id
	,Client_Id
	,Project_Id
	,Eor_Employee_Id
	,Schedule_Occupation_Id
	,Union_Local_Id
	,work_state
	,SUM(days) as days
into #days
FROM 
	(SELECT 
		Pay_Sheet_Id
		,Client_Id
		,Project_Id
		,Eor_Employee_Id
		,Schedule_Occupation_Id
		,Union_Local_Id
		,work_state
		,work_start_date
		,work_end_date
		,CASE  
			WHEN work_start_date != work_end_date 
			THEN (DATEDIFF(d,work_start_date,work_end_date) + 1) * pay_units
			ELSE 1 * pay_units 
			END AS days		
	FROM 
		(SELECT DISTINCT 
			paysht.pay_sheet_id
			,igrp.client_id
			,igrp.Project_Id
			,paysht.Eor_Employee_Id
			,tcg.Schedule_Occupation_Id
			,tcg.Union_Local_Id
			,tcg.work_state
			,CASE 
				WHEN tcg.G_Hours < 0 
				THEN -1 
				ELSE 1 
				END AS pay_units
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
			igrp.client_id IN (10679,9701,7631,10310,8597,10431,11222,11261,9701,7631,10310,11178,11350,11355,11697,11718,11369,11542,11020,11414,11189,11442,11195,11761,12852,12862,13001)
			AND
			igrp.pay_date BETWEEN (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
			and
			(payty.is_sicktime_accrual = 1 or payty.pay_type in (
			'178','179','230','262','267','268','262','267','268','327','328','347','410','815','820','PI','367','94','406','SICK',
			'365','FLH','13','145','424','94','478','346','144','60','381','382','005','423','172','372','14','242','3PS',
			'3PS','432','328','004','91','391','101','411','327','61','383','003','SICK1','704'))		
		) zz
	) yy
GROUP BY 
	Pay_Sheet_Id
	,Client_Id
	,Project_Id
	,Eor_Employee_Id
	,Schedule_Occupation_Id
	,Union_Local_Id
	,work_state
	;


-- Sick Time
select 
	paysht.pay_sheet_id 
	,igrp.Client_Id
	,igrp.Project_Id
	,paysht.eor_employee_id 
	,tcg.Schedule_Occupation_Id
	,tcg.Union_local_Id
	,tcg.work_state
	,sum(tcg.g_hours) shr
into #sick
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
	capspay.pr_pay_type payty
		on tcg.pay_type_id = payty.pay_type_id
where 
	igrp.client_id IN (10679,9701,7631,10310,8597,10431,11222,11261,9701,7631,10310
					,10466,8177,9757,10168,8363,10057,9691,9763,9799,10150,10184,10188
					,10236,10237,11178,11350,11355,11697,11718,11369,11542
					,11020,11414,11189,11442,11195,11761,12852,12862,13001)
	and
	igrp.pay_date between (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
	and 
	payty.Description like '%sick%'
group by 
	paysht.pay_sheet_id 
	,igrp.Client_Id
	,igrp.Project_Id
	,paysht.eor_employee_id 
	,tcg.Schedule_Occupation_Id
	,tcg.Union_local_id
	,tcg.work_state ;



-- Work Start and End by Pay Sheet
select
	paysht.pay_sheet_id
	,igrp.client_id
	,igrp.project_id
	,paysht.eor_employee_id
	,tcg.Schedule_Occupation_Id
	,tcg.union_local_id
	,tcg.work_state
	,igrp.pay_date
	,convert(varchar(8),min(tcg.work_start_date),112) dstart
	,convert(varchar(8),max(tcg.work_end_date),112) dend
into #d1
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
where 
	igrp.client_id IN (10679,9701,7631,10310,8597,10431,11222,11261,9701,7631,10310,11178,11350,11355,11697,11718,11369,11542,11020,11414,11189,11442,11195,11761,12852,12862,13001)
	AND
	igrp.pay_date BETWEEN (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
group by 
	paysht.pay_sheet_id
	,igrp.client_id
	,igrp.project_id
	,paysht.eor_employee_id
	,tcg.Schedule_Occupation_Id
	,tcg.union_local_id
	,tcg.work_state
	,igrp.pay_date	;



-- Transaction ID
select
	paysht.pay_sheet_id
	,igrp.client_id
	,igrp.project_id
	,paysht.eor_employee_id
	,tcg.Schedule_Occupation_Id
	,tcg.union_local_id
	,tcg.work_state
	,max(tcg.timecard_gross_id) tid
into #tid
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
where 
	igrp.client_id IN (10679,9701,7631,10310,8597,10431,11222,11261,9701,7631,10310,11178,11350,11355,11697,11718,11369,11542,11020,11414,11189,11442,11195,11761,12852,12862,13001)
	AND
	igrp.pay_date BETWEEN (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
group by 
	paysht.pay_sheet_id
	,igrp.client_id
	,igrp.project_id
	,paysht.eor_employee_id
	,tcg.Schedule_Occupation_Id
	,tcg.union_local_id
	,tcg.work_state
	,igrp.pay_date	;

------------------------------------------------------------------------------------------------------------ 
-- FINAL QUERY
--insert into ep_ssrs
SELECT DISTINCT
	ssn 
	,last_name AS lname
	,first_name AS fname
	,add1
	,isnull(add2,'') add2
	,rescity
	,resst
	,reszip
	,resctry
	,email 
	,CONVERT(VARCHAR(30),birth_date,112) AS dob
	,gender 
	,' ' AS term_date
	,' ' AS term_reas
	,' ' AS layoff_date
	,employee_type AS emp_type
	,'U' AS emp_stat
	,description AS job_title
	,'T' AS exempt_stat
	,idunion AS union_ind
	,job_number as proj_showid
	,proj_name AS proj_name
	,client_name AS cli_name
	,fein_number AS cli_fein
	,aca_id AS aca_id
	,tid AS trans_id
	,adjustment AS adj_ind
	,first_work_date
	,last_work_date
	,CONVERT(VARCHAR(30),pay_period,112) AS per_end_date
	,isnull(hrs,0) AS work_hours
	,isnull(days,0) AS work_days
	,work_state AS work_state
	,CONVERT(VARCHAR(30),pay_date,112) AS check_date
	,yr AS tax_yr
	,'F' AS ep_payrolled
	,sourceid AS source_id
	,'A' AS first_work_date_type
	,'A' AS last_work_date_type
	,'' AS work_zip
	,group_id AS cli_grp_id
	,'' AS act_work_hrs
	,'' AS act_work_days
	,sick_hours
	,union_id AS union_local
	,ISNULL(benefit_grp_id,'') AS signatory_id
	,ISNULL(benefit_group,'') AS insur_sponsor
	,isnull(fed_id,'') as fein
	,'' as aggr_level
	,'' as city_code
	,'' as psl into #ep_ssrs
	--,convert(date,getdate()) run_date
FROM
	(
SELECT
	emas.ssn
	,emas.last_name
	,emas.first_name
	,corp.fed_id
	,eadd.addr_line_1 AS add1
	,eadd.addr_line_2 AS add2
	,eadd.city AS rescity
	,case when eadd.state is null then eadd.country else eadd.state end AS resst
	,LEFT(eadd.zip,5) AS reszip
	,eadd.country AS resctry
	,ISNULL(emas.email,' ') AS email
	,emas.birth_date
	,case when emas.gender is null then 'M' else emas.gender end as gender
	,CASE 
		WHEN emp.employee_type_id = 2 THEN 'C' 
		ELSE 'E' 
		END AS employee_type
	,occ.description
	,CASE 
		WHEN tcg.union_id = 'NON' THEN 'N' 
		ELSE 'U' 
		END AS idunion
	,CASE 
		WHEN proj.job_number = '' or proj.job_number in ('0','00','000','0000','00000','000000','0000000') or proj.job_number is null
		THEN convert(varchar(20),show.showid)
		ELSE proj.job_number 
		END AS job_number
	,proj.proj_name
	,cli.client_name
	,cli.fein_number
	,#tid.tid
	,CASE
		WHEN cli.eor_id = 1 THEN '274217142' 
		WHEN cli.eor_id = 3 THEN '274217256'
		ELSE ''
		END AS sourceid
	,CASE 
		WHEN cli.client_id IN (7631,9701) THEN '104' 
		WHEN cli.client_id in (10310,11020,11414,11189,11442,11195,11761,12852,12862,13001) THEN '64'
		WHEN cli.client_id IN (1057,10466,8177,9757,10168,8363,10057,9691,9763,9799,10150,10184,10188,10236,10237) THEN '140'
		WHEN cli.client_id = 10679 THEN '13' 
		WHEN cli.client_id IN (8597,10431,11222,11261) THEN '1784'
		when cli.client_id in (11178,11697,11718,11369,11542) then '1789'
		when cli.client_id in (11350,11355) then '733'
		--when cli.client_id in (11020,11414,11189,11442,11195,11761) then '2470' 
		ELSE '1208'
		END AS aca_id
	,CASE 
		WHEN pab.batch_type = 'Adjustment' THEN 'T' 
		ELSE 'F' 
		END AS adjustment
	,#d1.dstart AS first_work_date
	,#d1.dend AS last_work_date
	,DATEADD(wk,DATEDIFF(wk,0,#d1.dend),5) AS pay_period
	,#hours.hrs
	,#days.days
	,tcg.work_state
	,igrp.pay_date
	,YEAR(igrp.pay_date) AS yr
	,CASE 
		WHEN cli.client_id IN (7631, 9701) THEN '1139' 
		WHEN cli.client_id = 10539 THEN '185'
		WHEN cli.client_id = 10057 THEN ''
		WHEN cli.client_id IN (8597,10431,11222,11261) THEN '3385'
		when cli.client_id in (10310,11350,11355,11020,11414,11189,11442,11195,11761,12852,12862,13001) then '0'
		ELSE '2580' 
		END AS group_id
	,tcg.union_id 
 	,CASE 
		WHEN tcg.union_id IN ('NON','DGA') THEN '' 
		ELSE ben.benefit_grp_id 
		END AS benefit_grp_id
	,CASE 
		WHEN tcg.union_id = 'NON' THEN '' 
		WHEN tcg.union_id = 'DGA' THEN 'DGA Pension, Health, and Welfare Fund' 
		ELSE cc.description 
		END AS benefit_group
	,isnull(#sick.shr,0) as sick_hours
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
		on paysht.pay_sheet_id = hed.pay_sheet_id
		and hed.is_deleted = 0
INNER JOIN
	CapsPay.vw_tc_timecard_gross tcg
		on hed.Timecard_Header_Id = tcg.Timecard_Header_Id
		and tcg.Is_Deleted = 0
INNER JOIN
	capspay.cl_client cli		
		ON igrp.client_id = cli.client_id 
INNER JOIN 
	capspay.cl_project proj
		on igrp.project_id = proj.project_id
INNER JOIN 
	capspay.Hg_Schedule_Occupation occ
		on tcg.schedule_occupation_id = occ.schedule_occupation_id
INNER JOIN 
	capspay.eo_eor_employee emp
		on paysht.eor_employee_id = emp.eor_employee_id 
INNER JOIN 
	capspay.eo_eor_employee_master emas
		on emp.eor_employee_master_id = emas.eor_employee_master_id
left join 
	capspay.eo_eor_loan_out_corp corp
		on emp.eor_loan_out_corp_id = corp.eor_loan_out_corp_id
inner JOIN 
	capspay.eo_eor_employee_address eadd
		on emp.eor_employee_id = eadd.eor_employee_id
		and eadd.Is_Latest = 1
		and eadd.Addr_Type = 'P'
INNER JOIN 
	capspay.pa_batch pab
		on hed.batch_id = pab.batch_id
		and pab.is_deleted = 0
LEFT JOIN
	capspay.cl_project_benefit_grp ben 	
		ON igrp.project_id = ben.project_id
LEFT JOIN
	capspay.cc_benefit_group cc 		
		ON ben.benefit_group_id = cc.benefit_group_id
LEFT JOIN 
	#tempproj show			
		ON igrp.client_id = show.idclient
		AND igrp.project_id = show.idproject
left join 
	#hours 
		on paysht.pay_sheet_id = #hours.pay_sheet_id
		and igrp.client_id = #hours.client_id
		and igrp.project_id = #hours.project_id
		and paysht.eor_employee_id = #hours.eor_employee_id
		and occ.schedule_occupation_id = #hours.Schedule_Occupation_Id
		and tcg.union_local_id = #hours.union_local_id
		and tcg.work_state = #hours.work_state
left join 
	#days 
		on paysht.pay_sheet_id = #days.pay_sheet_id
		and igrp.client_id = #days.client_id
		and igrp.project_id = #days.project_id
		and paysht.eor_employee_id = #days.eor_employee_id
		and occ.schedule_occupation_id = #days.Schedule_Occupation_Id
		and tcg.union_local_id = #days.union_local_id
		and tcg.work_state = #days.work_state
left join 
	#d1 
		on paysht.pay_sheet_id = #d1.pay_sheet_id
		and igrp.client_id = #d1.client_id
		and igrp.project_id = #d1.project_id
		and paysht.eor_employee_id = #d1.eor_employee_id
		and occ.schedule_occupation_id = #d1.Schedule_Occupation_Id
		and tcg.union_local_id = #d1.union_local_id
		and tcg.work_state = #d1.work_state
left join 
	#sick 
		on paysht.pay_sheet_id = #sick.pay_sheet_id
		and igrp.client_id = #sick.client_id
		and igrp.project_id = #sick.project_id
		and paysht.eor_employee_id = #sick.eor_employee_id
		and occ.schedule_occupation_id = #sick.Schedule_Occupation_Id
		and tcg.union_local_id = #sick.union_local_id
		and tcg.work_state = #sick.work_state
left join 
	#tid 
		on paysht.pay_sheet_id = #tid.pay_sheet_id
		and igrp.client_id = #tid.client_id
		and igrp.project_id = #tid.project_id
		and paysht.eor_employee_id = #tid.eor_employee_id
		and occ.schedule_occupation_id = #tid.Schedule_Occupation_Id
		and tcg.union_local_id = #tid.union_local_id
		and tcg.work_state = #tid.work_state
WHERE
	igrp.client_id IN (10679,9701,7631,10310,8597,10431,11222,11261,9701,7631,10310,11178,11350,11355,11697,11718,11369,11542,11020,11414,11189,11442,11195,11761,12852,12862,13001)
	AND
	igrp.pay_date BETWEEN (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
	)zz						
ORDER BY
	lname 
	,fname
	,ssn
	,emp_type
	,per_end_date 
	,first_work_date 
	,last_work_date 
	,check_date
	,work_state;











--Report-2
-------------------------------------------------------------
-- All TW Clients
-- HOURS
select
	yy.pay_sheet_id
	,yy.client_id
	,yy.project_id
	,yy.eor_employee_id
	,yy.Schedule_Occupation_Id
	,yy.union_local_id
	,sum(case
		when yy.Is_Exempt_Ind = 1	then yy.days * 8
		when yy.range_dates = 1		then yy.days * 8
		else yy.days end) as hrs
into #hours1
from
(
select
	zz.pay_sheet_id
	,zz.client_id
	,zz.project_id
	,zz.eor_employee_id
	,zz.timecard_gross_id
	,zz.Schedule_Occupation_Id
	,zz.union_local_id
	,sch.is_exempt_ind 
	,case 
		when sch.Is_Exempt_Ind = 1 and zz.d >= 14							then zz.d - 4 
		when sch.Is_Exempt_Ind = 1 and zz.d >= 7							then zz.d - 2 
		when zz.range_dates = 1 and sch.Is_Exempt_Ind = 1 and zz.d >= 14	then zz.d - 4  
		when zz.range_dates = 1 and sch.Is_Exempt_Ind = 1 and zz.d >= 7		then zz.d - 2 
		else zz.d end as days
	,zz.range_dates
from
(
select
	paysht.pay_sheet_id
	,igrp.client_id
	,igrp.project_id
	,paysht.eor_employee_id
	,tcg.timecard_gross_id
	,tcg.Schedule_Occupation_Id
	,tcg.union_local_id
	,case 
		when tcg.work_start_date <> tcg.work_end_date and tcg.g_hours = 1	then (datediff(d,tcg.work_start_date,tcg.work_end_date) + 1)
		when tcg.work_start_date <> tcg.work_end_date and tcg.g_hours < 0	then (datediff(d,tcg.work_start_date,tcg.work_end_date) + 1) * -1
		when tcg.work_start_date <> tcg.work_end_date and tcg.g_hours != 1	then (datediff(d,tcg.work_start_date,tcg.work_end_date) + 1)
		else tcg.g_hours end as d
	,tcg.work_start_date
	,tcg.work_end_date
	,case when tcg.work_start_date <> tcg.work_end_date then 1 else 0 end as range_dates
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
	capspay.pr_pay_type payty
		on tcg.pay_type_id = payty.pay_type_id
where 
	igrp.client_id IN (10466,8177,9757,10168,8363,10057,9691,9763,9799,10150,10184,10188,10236,10237)
	AND
	igrp.pay_date BETWEEN (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
	and
	(payty.is_sicktime_accrual = 1 or payty.pay_type in (
	'178','179','230','262','267','268','262','267','268','327','328','347','410','815','820','PI','367','94','406','SICK',
	'365','FLH','13','145','424','94','478','346','144','60','381','382','005','423','172','372','14','242','3PS',
	'3PS','432','328','004','91','391','101','411','327','61','383','003','SICK1','704'))		
)zz
inner join 
	capspay.hg_schedule_occupation occ
		on zz.schedule_occupation_id = occ.schedule_occupation_id
inner join 
	capspay.hg_schedule sch 
		on occ.schedule_id = sch.schedule_id	
)yy
group by
	yy.pay_sheet_id
	,yy.client_id
	,yy.project_id
	,yy.eor_employee_id
	,yy.Schedule_Occupation_Id
	,yy.union_local_id	;


-- DAYS
SELECT 
	Pay_Sheet_Id
	,Client_Id
	,Project_Id
	,Eor_Employee_Id
	,Schedule_Occupation_Id
	,Union_Local_Id
	,SUM(days) as days
into #days1
FROM 
	(SELECT 
		Pay_Sheet_Id
		,Client_Id
		,Project_Id
		,Eor_Employee_Id
		,Schedule_Occupation_Id
		,Union_Local_Id
		,work_start_date
		,work_end_date
		,CASE  
			WHEN work_start_date != work_end_date 
			THEN (DATEDIFF(d,work_start_date,work_end_date) + 1) * pay_units
			ELSE 1 * pay_units 
			END AS days		
	FROM 
		(SELECT DISTINCT 
			paysht.pay_sheet_id
			,igrp.client_id
			,igrp.Project_Id
			,paysht.Eor_Employee_Id
			,tcg.Schedule_Occupation_Id
			,tcg.Union_Local_Id
			,CASE 
				WHEN tcg.G_Hours < 0 
				THEN -1 
				ELSE 1 
				END AS pay_units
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
			igrp.client_id IN (10466,8177,9757,10168,8363,10057,9691,9763,9799,10150,10184,10188,10236,10237)
			AND
			igrp.pay_date BETWEEN (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
			and
			(payty.is_sicktime_accrual = 1 or payty.pay_type in (
			'178','179','230','262','267','268','262','267','268','327','328','347','410','815','820','PI','367','94','406','SICK',
			'365','FLH','13','145','424','94','478','346','144','60','381','382','005','423','172','372','14','242','3PS',
			'3PS','432','328','004','91','391','101','411','327','61','383','003','SICK1','704'))		
		) zz
	) yy
GROUP BY 
	Pay_Sheet_Id
	,Client_Id
	,Project_Id
	,Eor_Employee_Id
	,Schedule_Occupation_Id
	,Union_Local_Id
	;


-- Sick Time
select 
	paysht.pay_sheet_id 
	,igrp.Client_Id
	,igrp.Project_Id
	,paysht.eor_employee_id 
	,tcg.Schedule_Occupation_Id
	,tcg.Union_local_Id
	,sum(tcg.g_hours) shr
into #sick1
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
	capspay.pr_pay_type payty
		on tcg.pay_type_id = payty.pay_type_id
where 
	igrp.client_id IN (10679,9701,7631,10310,8597,10431,11222,11261,9701,7631,10310
					,10466,8177,9757,10168,8363,10057,9691,9763,9799,10150,10184,10188,10236,10237,11178)
	and
	igrp.pay_date between (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
	and 
	payty.Description like '%sick%'
group by 
	paysht.pay_sheet_id 
	,igrp.Client_Id
	,igrp.Project_Id
	,paysht.eor_employee_id 
	,tcg.Schedule_Occupation_Id
	,tcg.Union_local_id ;



-- Work Start and End by Pay Sheet
select
	paysht.pay_sheet_id
	,igrp.client_id
	,igrp.project_id
	,paysht.eor_employee_id
	,tcg.Schedule_Occupation_Id
	,tcg.union_local_id
	,igrp.pay_date
	,convert(varchar(8),min(tcg.work_start_date),112) dstart
	,convert(varchar(8),max(tcg.work_end_date),112) dend
into #d11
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
--inner join
--	capspay.tc_timecard_day tcd
--		on hed.timecard_header_id = tcd.timecard_header_id 
--		and tcd.Is_Deleted = 0
inner join
	CapsPay.vw_tc_timecard_gross tcg
		on hed.timecard_header_id = tcg.timecard_header_id 
		and tcg.Is_Deleted = 0
where 
	igrp.client_id IN (10466,8177,9757,10168,8363,10057,9691,9763,9799,10150,10184,10188,10236,10237)
	AND
	igrp.pay_date BETWEEN (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
group by 
	paysht.pay_sheet_id
	,igrp.client_id
	,igrp.project_id
	,paysht.eor_employee_id
	,tcg.Schedule_Occupation_Id
	,tcg.union_local_id
	,igrp.pay_date	;



-- Transaction ID
select
	paysht.pay_sheet_id
	,igrp.client_id
	,igrp.project_id
	,paysht.eor_employee_id
	,tcg.Schedule_Occupation_Id
	,tcg.union_local_id
	,tcg.work_state
	,max(tcg.timecard_gross_id) tid
into #tid1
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
where 
	igrp.client_id IN (10466,8177,9757,10168,8363,10057,9691,9763,9799,10150,10184,10188,10236,10237)
	AND
	igrp.pay_date BETWEEN (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
group by 
	paysht.pay_sheet_id
	,igrp.client_id
	,igrp.project_id
	,paysht.eor_employee_id
	,tcg.Schedule_Occupation_Id
	,tcg.union_local_id
	,tcg.work_state
	,igrp.pay_date	;

------------------------------------------------------------------------------------------------------------ 
-- FINAL QUERY
--insert into ep_ssrs
SELECT DISTINCT
	ssn 
	,last_name AS lname
	,first_name AS fname
	,add1
	,isnull(add2,'') add2
	,rescity
	,resst
	,reszip
	,resctry
	,email 
	,CONVERT(VARCHAR(30),birth_date,112) AS dob
	,gender 
	,' ' AS term_date
	,' ' AS term_reas
	,' ' AS layoff_date
	,employee_type AS emp_type
	,'U' AS emp_stat
	,description AS job_title
	,'T' AS exempt_stat
	,idunion AS union_ind
	,job_number as proj_showid
	,proj_name AS proj_name
	,client_name AS cli_name
	,fein_number AS cli_fein
	,aca_id AS aca_id
	,tid AS trans_id
	,adjustment AS adj_ind
	,first_work_date
	,last_work_date
	,CONVERT(VARCHAR(30),pay_period,112) AS per_end_date
	,isnull(hrs,0) AS work_hours
	,isnull(days,0) AS work_days
	,work_state AS work_state
	,CONVERT(VARCHAR(30),pay_date,112) AS check_date
	,yr AS tax_yr
	,'F' AS ep_payrolled
	,sourceid AS source_id
	,'A' AS first_work_date_type
	,'A' AS last_work_date_type
	,'' AS work_zip
	,group_id AS cli_grp_id
	,'' AS act_work_hrs
	,'' AS act_work_days
	,sick_hours
	,union_id AS union_local
	,ISNULL(benefit_grp_id,'') AS signatory_id
	,ISNULL(benefit_group,'') AS insur_sponsor
	,isnull(fed_id,'') as fein
	,'' as aggr_level
	,'' as city_code
	,'' as psl into #ep_ssrs1
	--,convert(date,getdate()) run_date
FROM
	(
SELECT
	emas.ssn
	,emas.last_name
	,emas.first_name
	,corp.fed_id
	,eadd.addr_line_1 AS add1
	,eadd.addr_line_2 AS add2
	,eadd.city AS rescity
	,case when eadd.state is null then eadd.country else eadd.state end AS resst
	,LEFT(eadd.zip,5) AS reszip
	,eadd.country AS resctry
	,ISNULL(emas.email,' ') AS email
	,emas.birth_date
	,case when emas.gender is null then 'M' else emas.gender end as gender
	,CASE 
		WHEN emp.employee_type_id = 2 THEN 'C' 
		ELSE 'E' 
		END AS employee_type
	,occ.description
	,CASE 
		WHEN tcg.union_id = 'NON' THEN 'N' 
		ELSE 'U' 
		END AS idunion
	,CASE 
		WHEN proj.job_number = '' or proj.job_number in ('0','00','000','0000','00000','000000','0000000') or proj.job_number is null
		THEN convert(varchar(20),show.showid)
		ELSE proj.job_number 
		END AS job_number
	,proj.proj_name
	,cli.client_name
	,cli.fein_number
	,#tid1.tid
	,CASE
		WHEN cli.eor_id = 1 THEN '274217142' 
		WHEN cli.eor_id = 3 THEN '274217256'
		ELSE ''
		END AS sourceid
	,CASE 
		WHEN cli.client_id IN (7631,9701) THEN '104' 
		WHEN cli.client_id = 10310 THEN '64'
		WHEN cli.client_id IN (1057,10466,8177,9757,10168,8363,10057,9691,9763,9799,10150,10184,10188,10236,10237) THEN '140'
		WHEN cli.client_id = 10679 THEN '13' 
		WHEN cli.client_id IN (8597,10431,11222,11261) THEN '1784'
		when cli.client_id = 11178 then '1789'
		ELSE '1208'
		END AS aca_id
	,CASE 
		WHEN pab.batch_type = 'Adjustment' THEN 'T' 
		ELSE 'F' 
		END AS adjustment
	,#d11.dstart AS first_work_date
	,#d11.dend AS last_work_date
	,DATEADD(wk,DATEDIFF(wk,0,#d11.dend),5) AS pay_period
	,#hours1.hrs
	,#days1.days
	,tcg.work_state
	,igrp.pay_date
	,YEAR(igrp.pay_date) AS yr
	,CASE 
		WHEN cli.client_id IN (7631, 9701) THEN '1139' 
		WHEN cli.client_id = 10539 THEN '185'
		WHEN cli.client_id = 10057 THEN ''
		WHEN cli.client_id IN (8597,10431,11222,11261) THEN '3385'
		ELSE '2580' 
		END AS group_id
	,tcg.union_id 
 	,CASE 
		WHEN tcg.union_id IN ('NON','DGA') THEN '' 
		ELSE ben.benefit_grp_id 
		END AS benefit_grp_id
	,CASE 
		WHEN tcg.union_id = 'NON' THEN '' 
		WHEN tcg.union_id = 'DGA' THEN 'DGA Pension, Health, and Welfare Fund' 
		ELSE cc.description 
		END AS benefit_group
	,isnull(#sick1.shr,0) as sick_hours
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
		on paysht.pay_sheet_id = hed.pay_sheet_id
		and hed.is_deleted = 0
INNER JOIN
	CapsPay.vw_tc_timecard_gross tcg
		on hed.Timecard_Header_Id = tcg.Timecard_Header_Id
		and tcg.Is_Deleted = 0
INNER JOIN
	capspay.cl_client cli		
		ON igrp.client_id = cli.client_id 
INNER JOIN 
	capspay.cl_project proj
		on igrp.project_id = proj.project_id
INNER JOIN 
	capspay.Hg_Schedule_Occupation occ
		on tcg.schedule_occupation_id = occ.schedule_occupation_id
INNER JOIN 
	capspay.eo_eor_employee emp
		on paysht.eor_employee_id = emp.eor_employee_id 
INNER JOIN 
	capspay.eo_eor_employee_master emas
		on emp.eor_employee_master_id = emas.eor_employee_master_id
left join 
	capspay.eo_eor_loan_out_corp corp
		on emp.eor_loan_out_corp_id = corp.eor_loan_out_corp_id
inner JOIN 
	capspay.eo_eor_employee_address eadd
		on emp.eor_employee_id = eadd.eor_employee_id
		and eadd.Is_Latest = 1
		and eadd.Addr_Type = 'P'
INNER JOIN 
	capspay.pa_batch pab
		on hed.batch_id = pab.batch_id
		and pab.is_deleted = 0
LEFT JOIN
	capspay.cl_project_benefit_grp ben 	
		ON igrp.project_id = ben.project_id
LEFT JOIN
	capspay.cc_benefit_group cc 		
		ON ben.benefit_group_id = cc.benefit_group_id
LEFT JOIN 
	#tempproj show			
		ON igrp.client_id = show.idclient
		AND igrp.project_id = show.idproject
left join 
	#hours1 
		on paysht.pay_sheet_id = #hours1.pay_sheet_id
		and igrp.client_id = #hours1.client_id
		and igrp.project_id = #hours1.project_id
		and paysht.eor_employee_id = #hours1.eor_employee_id
		and occ.schedule_occupation_id = #hours1.Schedule_Occupation_Id
		and tcg.union_local_id = #hours1.union_local_id
left join 
	#days1 
		on paysht.pay_sheet_id = #days1.pay_sheet_id
		and igrp.client_id = #days1.client_id
		and igrp.project_id = #days1.project_id
		and paysht.eor_employee_id = #days1.eor_employee_id
		and occ.schedule_occupation_id = #days1.Schedule_Occupation_Id
		and tcg.union_local_id = #days1.union_local_id
left join 
	#d11 
		on paysht.pay_sheet_id = #d11.pay_sheet_id
		and igrp.client_id = #d11.client_id
		and igrp.project_id = #d11.project_id
		and paysht.eor_employee_id = #d11.eor_employee_id
		and occ.schedule_occupation_id = #d11.Schedule_Occupation_Id
		and tcg.union_local_id = #d11.union_local_id
left join 
	#sick1 
		on paysht.pay_sheet_id = #sick1.pay_sheet_id
		and igrp.client_id = #sick1.client_id
		and igrp.project_id = #sick1.project_id
		and paysht.eor_employee_id = #sick1.eor_employee_id
		and occ.schedule_occupation_id = #sick1.Schedule_Occupation_Id
		and tcg.union_local_id = #sick1.union_local_id
left join 
	#tid1 
		on paysht.pay_sheet_id = #tid1.pay_sheet_id
		and igrp.client_id = #tid1.client_id
		and igrp.project_id = #tid1.project_id
		and paysht.eor_employee_id = #tid1.eor_employee_id
		and occ.schedule_occupation_id = #tid1.Schedule_Occupation_Id
		and tcg.union_local_id = #tid1.union_local_id
WHERE
	igrp.client_id IN (10466,8177,9757,10168,8363,10057,9691,9763,9799,10150,10184,10188,10236,10237)
	AND
	igrp.pay_date BETWEEN (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
	)zz						
ORDER BY
	lname 
	,fname
	,ssn
	,emp_type
	,per_end_date 
	,first_work_date 
	,last_work_date 
	,check_date 
	,work_state;

	select * from #ep_ssrs
	union all
	select * from #ep_ssrs1


create table #temp(startdate date, enddate date, rep_name varchar(100))
insert into #temp values( Case when @P_Start_Date is null then @V_Start else @P_Start_Date end ,
					  Case when @P_End_Date is null then @V_End else @P_End_Date end, 'EP Report')
select * from #temp;

--Droping Temp Tabels 
IF OBJECT_ID('tempdb..#temp') IS NOT NULL
DROP TABLE #temp
IF OBJECT_ID('tempdb..#hours') IS NOT NULL
DROP TABLE #hours
IF OBJECT_ID('tempdb..#days') IS NOT NULL
DROP TABLE #days
IF OBJECT_ID('tempdb..#d1') IS NOT NULL
DROP TABLE #d1
IF OBJECT_ID('tempdb..#sick') IS NOT NULL
DROP TABLE #sick
IF OBJECT_ID('tempdb..#tid') IS NOT NULL
DROP TABLE #tid
IF OBJECT_ID('tempdb..#hours1') IS NOT NULL
DROP TABLE #hours1
IF OBJECT_ID('tempdb..#days1') IS NOT NULL
DROP TABLE #days1
IF OBJECT_ID('tempdb..#d11') IS NOT NULL
DROP TABLE #d11
IF OBJECT_ID('tempdb..#sick1') IS NOT NULL
DROP TABLE #sick1
IF OBJECT_ID('tempdb..#tid1') IS NOT NULL
DROP TABLE #tid1
IF OBJECT_ID('tempdb..#tempproj') IS NOT NULL
DROP TABLE #tempproj;

end