SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
Create Procedure [fmsplus].[fms_rp_wsay01_monthly_aca_rpt]
@P_Start_Date datetime,
@P_End_Date datetime,
@P_Client Varchar(100)
As
Begin
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED; 

declare @V_Start date
declare @V_End date
declare @V_Client varchar(10)
set @V_Start = '2019-01-01'
set @V_End = DATEADD(MONTH, DATEDIFF(MONTH, -1, GETDATE())-1, -1)
set @V_Client = 'WSAY01'

------------------------------------------------------------
--Droping Temp Tabels 
IF OBJECT_ID('tempdb..#temp') IS NOT NULL
DROP TABLE #temp
IF OBJECT_ID('tempdb..#pay_dates') IS NOT NULL
DROP TABLE #pay_dates
IF OBJECT_ID('tempdb..#tempstart') IS NOT NULL
DROP TABLE #tempstart
IF OBJECT_ID('tempdb..#tmphrs') IS NOT NULL
DROP TABLE #tmphrs
IF OBJECT_ID('tempdb..#tmpmonth') IS NOT NULL
DROP TABLE #tmpmonth
IF OBJECT_ID('tempdb..#tmpmonth2') IS NOT NULL
DROP TABLE #tmpmonth2
IF OBJECT_ID('tempdb..#tmpwork') IS NOT NULL
DROP TABLE #tmpwork
IF OBJECT_ID('tempdb..#tempfinal') IS NOT NULL
DROP TABLE #tempfinal
IF OBJECT_ID('tempdb..#isphbp') IS NOT NULL
DROP TABLE #isphbp
IF OBJECT_ID('tempdb..#tempempinfo') IS NOT NULL
DROP TABLE #tempempinfo

-- LEAD fucntion
select
	eor_employee_id 
	,pay_sheet_id
	,work_end_date 
	,LEAD(work_end_date) OVER(partition by eor_employee_id order by work_end_date) as next_val
into #pay_dates
from
(
select 
	paysht.Eor_Employee_Id
	,paysht.pay_sheet_id
	,max(tcg.work_end_date) work_end_date
from 	
	capspay.pr_invoice_group igrp
inner join 	
	capspay.ps_pay_sheet paysht 
		ON igrp.Invoice_Group_Id = paysht.Invoice_Group_Id
		AND paysht.is_deleted = 0	
		AND igrp.is_deleted = 0	
		AND igrp.is_error = 0 
		AND igrp.is_sent_to_accounting = 1
inner join 	
	capspay.tc_timecard_header hed	
		ON paysht.Pay_Sheet_Id = hed.Pay_Sheet_Id	
		AND hed.is_deleted = 0
inner join 
	CapsPay.vw_tc_timecard_gross tcg
		on hed.timecard_header_id = tcg.timecard_header_id
		and tcg.is_deleted = 0
inner join
	capspay.cl_client cli		
		on igrp.client_id = cli.client_id
where 
	tcg.work_start_date between (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
	and	
	cli.am_customer_num = (Case when @P_Client is null then @V_Client else @P_Client end) 
group by
	paysht.Eor_Employee_Id
	,paysht.pay_sheet_id
) zz
order by 
	work_end_date 
	,next_val


-- temp table #tmphrs using LEAD function results
select
	eor_employee_id 
	,max(num_of_dates) bis
into #tmphrs
from 
(
select
	eor_employee_id
	,pay_sheet_id
	,work_end_date
	,next_val
	,case 
		when next_val is null then datediff(d,work_end_date,@V_End)+1
		else datediff(d,work_end_date,next_val)+1
		end as num_of_dates
from
	#pay_dates
) zz
group by 
	eor_employee_id 
	;

	
--HIRE DATES
select
	paysht.eor_employee_id
	,min(tcg.work_start_date) workstart
	,max(tcg.work_end_date) workend
into #tempstart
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
where
	cli.am_customer_num = (Case when @P_Client is null then @V_Client else @P_Client end) 
group by
	paysht.eor_employee_id;


-- STANDARD HOURS
select
	tt.eor_employee_id
	,tt.mont
	,tt.month_hours
	,tt.description
into #tmpmonth
from
(
select
	yy.eor_employee_id
	,yy.mont
	,yy.description
	,sum(case
		when yy.description like '%EXEMPT%' and yy.description not like '%NON-EXEMPT%'	then yy.days * 8
		when yy.description like '% F' and yy.description not like '%NON-EXEMPT%'		then yy.days * 8
		when yy.range_dates = 1															then yy.days * 8
		else yy.days end) as month_hours
from
(
select
	zz.eor_employee_id
	,zz.timecard_gross_id
	,zz.description
	,case 
		when zz.description like '%EXEMPT%' and zz.d >=28								then zz.d - 8
		when zz.description like '%EXEMPT%' and zz.d >=21								then zz.d - 6
		when zz.description like '%EXEMPT%' and zz.d >=14								then zz.d - 4 
		when zz.description like '%EXEMPT%' and zz.d >=7								then zz.d - 2
		when zz.range_dates = 1 and zz.description not like '%EXEMPT%' and zz.d >= 28	then zz.d - 8
		when zz.range_dates = 1 and zz.description not like '%EXEMPT%' and zz.d >= 21	then zz.d - 6
		when zz.range_dates = 1 and zz.description not like '%EXEMPT%' and zz.d >= 14	then zz.d - 4 
		when zz.range_dates = 1 and zz.description not like '%EXEMPT%' and zz.d >= 7	then zz.d - 2 
		else zz.d end as days
	,concat(year(zz.work_start_date),' ',datename(month,zz.work_start_date)) as mont
	,zz.range_dates
from
(
select
	paysht.eor_employee_id
	,tcg.timecard_gross_id
	,occ.description
	,case 
		when tcg.work_start_date <> tcg.work_end_date and tcg.g_hours = 1	then (datediff(d,tcg.work_start_date,tcg.work_end_date) + 1)* 1
		when tcg.work_start_date <> tcg.work_end_date and tcg.g_hours < 0	then (datediff(d,tcg.work_start_date,tcg.work_end_date) + 1) * -1
		when tcg.work_start_date <> tcg.work_end_date and tcg.g_hours != 1	then (datediff(d,tcg.work_start_date,tcg.work_end_date) + 1)
		when tcg.work_start_date <> tcg.work_end_date and tcg.g_hours > 14	then (datediff(d,tcg.work_start_date,tcg.work_end_date) + 1)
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
	capspay.cl_client cli
		on igrp.client_id = cli.client_id
inner join 
	capspay.hg_schedule_occupation occ
		on tcg.schedule_occupation_id = occ.schedule_occupation_id
inner join 
	capspay.pr_pay_type payty
		on tcg.pay_type_id = payty.pay_type_id
where 
	tcg.work_start_date between (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
	and
	(payty.is_sicktime_accrual = 1 or payty.pay_type in (
	'178','179','230','262','267','268','262','267','268','327','328','347','410','815','820','PI','367','94','406','SICK',
	'365','FLH','13','145','424','94','478','346','144','60','381','382','005','423','172','372','14','242','3PS',
	'3PS','432','328','004','91','391','101','411','327','61','383','003','SICK1','704'))		
	and
	cli.am_customer_num = (Case when @P_Client is null then @V_Client else @P_Client end) 
	and
	month(tcg.work_start_date) = month(tcg.work_end_date)
)zz)yy
group by
	yy.eor_employee_id
	,yy.mont
	,yy.description) tt;


-- STANDARD HOURS2
insert into #tmpmonth
select 
	yy.eor_employee_id
	,yy.mont
	,(case 
		WHEN yy.d >= 28		THEN yy.d - 8
		WHEN yy.d >= 21		THEN yy.d - 6
		WHEN yy.d >= 14 	THEN yy.d - 4 
		WHEN yy.d >= 7		THEN yy.d - 2
		ELSE yy.d end) * 8 as month_hours
	,yy.description
from
(
select
	zz.eor_employee_id
	,zz.Timecard_Gross_Id
	,concat(zz.y,' ',zz.mont) as mont
	,zz.description
	,datediff(d,zz.work_start_date,zz.work_end_date) + 1 as d
from
(
select 
	paysht.Eor_Employee_Id
	,tcg.Timecard_Gross_Id
	,year(tcg.work_start_date) as y
	,datename(month,tcg.work_start_date) mont
	,case 
		when tcg.g_hours > 1	then 1 
		when tcg.g_hours < 0	then -1 
		else tcg.g_hours end pay_units
	,occ.description
	,case 
		when datename(dw,tcg.work_start_date ) = 'Saturday'		then dateadd(d,1,tcg.work_start_date)
		when datename(dw,tcg.work_start_date) = 'Sunday'		then dateadd(d,2,tcg.work_start_date)
		else tcg.work_start_date end as work_start_date
	,case 
		when datename(dw,dateadd(s,-1,dateadd(mm, datediff(m,0,tcg.work_start_date)+1,0))) = 'Saturday'
			then dateadd(d,-1,dateadd(s,-1,dateadd(mm, datediff(m,0,tcg.work_start_date)+1,0)))
		when datename(dw,dateadd(s,-1,dateadd(mm, datediff(m,0,tcg.work_start_date)+1,0))) = 'Sunday'
			then dateadd(d,-2,dateadd(s,-1,dateadd(mm, datediff(m,0,tcg.work_start_date)+1,0))) 
		else dateadd(s,-1,dateadd(mm, DATEDIFF(m,0,tcg.work_start_date)+1,0)) end as work_end_date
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
inner join 
	capspay.hg_schedule_occupation occ
		on tcg.schedule_occupation_id = occ.schedule_occupation_id
inner join 
	capspay.pr_pay_type payty
		on tcg.pay_type_id = payty.pay_type_id
where
	tcg.work_start_date between (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
	and
	(payty.is_sicktime_accrual = 1 or payty.pay_type in (
	'178','179','230','262','267','268','262','267','268','327','328','347','410','815','820','PI','367','94','406','SICK',
	'365','FLH','13','145','424','94','478','346','144','60','381','382','005','423','172','372','14','242','3PS',
	'3PS','432','328','004','91','391','101','411','327','61','383','003','SICK1','704'))		
	and
	cli.am_customer_num = (Case when @P_Client is null then @V_Client else @P_Client end) 
	and
	month(tcg.work_start_date) <> month(tcg.work_end_date)

union all 

select 
	paysht.Eor_Employee_Id
	,tcg.Timecard_Gross_Id
	,year(tcg.work_end_date) y
	,datename(month,tcg.work_end_date) mont
	,case 
		when tcg.g_hours > 1	then 1 
		when tcg.g_hours < 0	then -1 
		else tcg.g_hours end pay_units
	,occ.description
	,case 
		when datename(dw,dateadd(mm,datediff(mm,0,tcg.work_end_date),0)) = 'Saturday'
			then dateadd(d,2,dateadd(mm,datediff(mm,0,tcg.work_end_date),0))
		when datename(dw,dateadd(mm,datediff(mm,0,tcg.work_end_date),0)) = 'Sunday'
			then dateadd(d,1,dateadd(mm,datediff(mm,0,tcg.work_end_date),0))
		else dateadd(mm,datediff(mm,0,tcg.work_end_date),0) end as work_start_date
	,case	
		when datename(dw,work_end_date) = 'Saturday'	then dateadd(d,-1,tcg.work_end_date)
		when datename(dw,work_end_date) = 'Sunday'		then dateadd(d,-2,tcg.work_end_date)
		else work_end_date end as work_end_date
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
inner join 
	capspay.hg_schedule_occupation occ
		on tcg.schedule_occupation_id = occ.schedule_occupation_id
inner join 
	capspay.pr_pay_type payty
		on tcg.pay_type_id = payty.pay_type_id
where
	tcg.work_start_date between (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
	and
	(payty.is_sicktime_accrual = 1 or payty.pay_type in (
	'178','179','230','262','267','268','262','267','268','327','328','347','410','815','820','PI','367','94','406','SICK',
	'365','FLH','13','145','424','94','478','346','144','60','381','382','005','423','172','372','14','242','3PS',
	'3PS','432','328','004','91','391','101','411','327','61','383','003','SICK1','704'))		
	and
	cli.am_customer_num = (Case when @P_Client is null then @V_Client else @P_Client end) 
	and
	month(tcg.work_start_date) <> month(tcg.work_end_date)
)zz)yy;


-- IS PHBP
select
	zz.eor_employee_id
	,case when zz.is_phbp = 0 then 'N' else 'Y' end as is_phbp
	,max(zz.union_id) is_union
into #isphbp
from
(
select
	paysht.eor_employee_id
	,sum(case when occ.description like '%PHBP%' then 1 else 0 end) is_phbp
	,case when tcg.union_id not like '%NON%' then 'Y' else 'N' end as union_id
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
inner join 
	capspay.hg_schedule_occupation occ
		on tcg.schedule_occupation_id = occ.schedule_occupation_id
inner join 
	capspay.pr_pay_type payty
		on tcg.pay_type_id = payty.pay_type_id
where 
	tcg.work_start_date between (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
	AND 
	cli.am_customer_num = (Case when @P_Client is null then @V_Client else @P_Client end) 
group by
	paysht.eor_employee_id
	,case when tcg.union_id not like '%NON%' then 'Y' else 'N' end) zz
group by
	zz.eor_employee_id
	,case when zz.is_phbp = 0 then 'N' else 'Y' end
	;


-- EMP ADDRESS
select distinct 
	paysht.eor_employee_id
	,emas.birth_date
	,eadd.Addr_Line_1
	,isnull(eadd.Addr_Line_2,'') addr_line_2
	,eadd.City
	,eadd.State
	,eadd.Zip
into #tempempinfo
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
	capspay.eo_eor_employee emp
		on paysht.eor_employee_id = emp.eor_employee_id 
inner join 
	capspay.eo_eor_employee_master emas
		on emp.eor_employee_master_id = emas.eor_employee_master_id
inner join
	capspay.eo_eor_employee_address eadd
		on emp.eor_employee_id = eadd.eor_employee_id
		and eadd.Is_Latest = 1
		and eadd.Addr_Type = 'P'
inner join 
	capspay.cl_client cli
		on igrp.client_id = cli.client_id
where 
	cli.am_customer_num = (Case when @P_Client is null then @V_Client else @P_Client end) ;


-- STANDARD HOURS SUMMED
select
	eor_employee_id
	,sum(month_hours) as work_hours
into #tmpwork
from
	#tmpmonth
group by
	eor_employee_id;


-- STANDARD HOURS CONSOLIDATED
select 
	eor_employee_id
	,case when description like '%EXEMPT%' and description not like '%NON-EXEMPT%' then 'EXEMPT' else 'No' end as description
	,mont
	,sum(month_hours) month_hours
into #tmpmonth2
from
	#tmpmonth
group by
	eor_employee_id
	,mont
	,case when description like '%EXEMPT%' and description not like '%NON-EXEMPT%' then 'EXEMPT' else 'No' end;


-- TEMP FINAL
select
	yy.ssn as SSN
	,yy.first_name as First_Name
	,yy.last_name as Last_Name
	,yy.birth_date
	,yy.Addr_Line_1
	,yy.Addr_Line_2
	,yy.city
	,yy.state
	,yy.zip
	,yy.corp_name as Corp_Name
	,yy.hire_date as Hire_Date
	,yy.bis as BIS
	,sum(January) as January
	,sum(February) as February
	,sum(March) as March
	,sum(April) as April
	,sum(May) as May
	,sum(June) as June
	,sum(July) as July
	,sum(August) as August
	,sum(September) as September
	,sum(October) as October
	,sum(November) as November
	,sum(December) as December
	,yy.is_union
	,yy.is_phbp
into #tempfinal
from
(	
select
	zz.ssn
	,zz.first_name
	,zz.last_name
	,zz.birth_date
	,zz.Addr_Line_1
	,zz.Addr_Line_2
	,zz.city
	,zz.state
	,zz.zip
	,isnull(zz.corp_name,'') as corp_name
	,zz.hire_date 
	,zz.bis
	,case 
		when #tmpmonth2.mont = '2019 January' and #tmpmonth2.description like '%EXEMPT%' and #tmpmonth2.description not like '%NON-EXEMPT%' and month_hours > 184 then 184
		when #tmpmonth2.mont = '2019 January'	then month_hours else 0 end as January
	,case 
		when #tmpmonth2.mont = '2019 February' and #tmpmonth2.description like '%EXEMPT%' and #tmpmonth2.description not like '%NON-EXEMPT%' and month_hours > 160 then 160
		when #tmpmonth2.mont = '2019 February'	then month_hours else 0 end as February
	,case 
		when #tmpmonth2.mont = '2019 March' and #tmpmonth2.description like '%EXEMPT%' and #tmpmonth2.description not like '%NON-EXEMPT%' and month_hours > 168 then 168
		when #tmpmonth2.mont = '2019 March'	then month_hours else 0 end as March
	,case 
		when #tmpmonth2.mont = '2019 April' and #tmpmonth2.description like '%EXEMPT%' and #tmpmonth2.description not like '%NON-EXEMPT%' and month_hours > 175 then 176
		when #tmpmonth2.mont = '2019 April'	then month_hours else 0 end as April
	,case 
		when #tmpmonth2.mont = '2019 May' and #tmpmonth2.description like '%EXEMPT%' and #tmpmonth2.description not like '%NON-EXEMPT%' and month_hours > 184 then 184 
		when #tmpmonth2.mont = '2019 May'	then month_hours else 0 end as May
	,case 
		when #tmpmonth2.mont = '2019 June' and #tmpmonth2.description like '%EXEMPT%' and #tmpmonth2.description not like '%NON-EXEMPT%' and month_hours > 160 then 160
		when #tmpmonth2.mont = '2019 June'	then month_hours else 0 end as June
	,case 
		when #tmpmonth2.mont = '2019 July' and #tmpmonth2.description like '%EXEMPT%' and #tmpmonth2.description not like '%NON-EXEMPT%' and month_hours> 184 then 184
		when #tmpmonth2.mont = '2019 July' then month_hours else 0 end as July
	,case 
		when #tmpmonth2.mont = '2019 August' and #tmpmonth2.description like '%EXEMPT%' and #tmpmonth2.description not like '%NON-EXEMPT%' and month_hours > 176 then 176
		when #tmpmonth2.mont = '2019 August'	then month_hours else 0 end as	August
	,case 
		when #tmpmonth2.mont = '2019 September' and #tmpmonth2.description like '%EXEMPT%' and #tmpmonth2.description not like '%NON-EXEMPT%' and month_hours > 168 then 168
		when #tmpmonth2.mont = '2019 September'	then month_hours else 0 end as September
	,case 
		when #tmpmonth2.mont = '2019 October' and #tmpmonth2.description like '%EXEMPT%' and #tmpmonth2.description not like '%NON-EXEMPT%' and month_hours > 184 then 184
		when #tmpmonth2.mont = '2019 October'	then month_hours else 0 end as October
	,case 
		when #tmpmonth2.mont = '2019 November' and #tmpmonth2.description like '%EXEMPT%' and #tmpmonth2.description not like '%NON-EXEMPT%' and  month_hours > 168 then 168
		when #tmpmonth2.mont = '2019 November' then month_hours else 0 end as November
	,case 
		when #tmpmonth2.mont = '2019 December' and #tmpmonth2.description like '%EXEMPT%' and #tmpmonth2.description not like '%NON-EXEMPT%' and month_hours > 176 then 176
		when #tmpmonth2.mont = '2019 December' then month_hours else 0 end as December
	,zz.is_union
	,zz.is_phbp
from
(
select distinct
	emas.ssn
	,emp.eor_employee_id
	,emas.first_name
	,emas.last_name
	,corp.corp_name
	,#tempempinfo.birth_date
	,#tempempinfo.Addr_Line_1
	,#tempempinfo.Addr_Line_2
	,#tempempinfo.city
	,#tempempinfo.state
	,#tempempinfo.zip
	,#tempstart.workstart as hire_date
	,#tmphrs.bis
	,#isphbp.is_union
	,#isphbp.is_phbp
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
	capspay.eo_eor_employee emp
		on paysht.eor_employee_id = emp.eor_employee_id 
inner join 
	capspay.eo_eor_employee_master emas
		on emp.eor_employee_master_id = emas.eor_employee_master_id
left join 
	capspay.eo_eor_loan_out_corp corp
		on emp.eor_loan_out_corp_id = corp.eor_loan_out_corp_id
inner join 
	capspay.cl_client cli
		on igrp.client_id = cli.client_id
inner join 
	capspay.hg_schedule_occupation occ
		on tcg.schedule_occupation_id = occ.schedule_occupation_id
left join
	#tmphrs					on paysht.eor_employee_id = #tmphrs.eor_employee_id
left join	
	#tempstart				on paysht.eor_employee_id = #tempstart.eor_employee_id
left join	
	#tmpmonth				on paysht.eor_employee_id = #tmpmonth.eor_employee_id
left join
	#isphbp					ON paysht.eor_employee_id = #isphbp.eor_employee_id
left join	
	#tempempinfo			on paysht.eor_employee_id = #tempempinfo.eor_employee_id
where
	cli.am_customer_num = (Case when @P_Client is null then @V_Client else @P_Client end) 
	and
	tcg.work_start_date between (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
	)zz
inner join
	#tmpmonth2			on zz.eor_employee_id = #tmpmonth2.eor_employee_id
left join	
	#tmpwork			on zz.eor_employee_id = #tmpwork.eor_employee_id
)yy
group by
	yy.ssn 
	,yy.first_name 
	,yy.last_name 
	,yy.birth_date
	,yy.Addr_Line_1
	,yy.Addr_Line_2
	,yy.city
	,yy.state
	,yy.zip
	,yy.corp_name 
	,yy.hire_date 
	,yy.bis 
	,yy.is_union
	,yy.is_phbp
	;


-- FINAL QUERY
SELECT
	(Case when @P_Client is null then @V_Client else @P_Client end)  AS 'Client'
	,SSN
	,First_Name as 'First Name'
	,Last_Name as 'Last Name'
	,Corp_Name as 'Corp Name'
	,Addr_Line_1 as 'Address 1'
	,Addr_Line_2 as 'Address 2'
	,city as 'City'
	,state as 'State'
	,zip as 'ZIP'
	,birth_date as 'Birth Date'
	,Hire_Date as 'Hire Date'
	,BIS 
	,January
	,February
	,March
	,April
	,May
	,June
	,July
	,August
	,September
	,October
	,November
	,December
	,(January + February + March + April +
		May + June + July + August +
		September + October + November + December) AS 'Total Work Hours'
	,is_union as 'Is Union'
	,is_phbp as 'Is PHBP'
from 
	#tempfinal
ORDER BY 
	last_name
	,first_name
	,SSN 
	,Corp_Name
;
create table #temp(startdate date, enddate date, clientname varchar(100), rep_name varchar(100))
insert into #temp values(Case when @P_Start_Date is null then @V_Start else @P_Start_Date end ,
						 Case when @P_End_Date is null then @V_End else @P_End_Date end, 
						 Case when @P_Client is null then @V_Client else @P_Client end,
						 'WSAY01 Monthly ACA Report')
select * from #temp

--Droping Temp Tabels 
IF OBJECT_ID('tempdb..#temp') IS NOT NULL
DROP TABLE #temp
IF OBJECT_ID('tempdb..#pay_dates') IS NOT NULL
DROP TABLE #pay_dates
IF OBJECT_ID('tempdb..#tempstart') IS NOT NULL
DROP TABLE #tempstart
IF OBJECT_ID('tempdb..#tmphrs') IS NOT NULL
DROP TABLE #tmphrs
IF OBJECT_ID('tempdb..#tmpmonth') IS NOT NULL
DROP TABLE #tmpmonth
IF OBJECT_ID('tempdb..#tmpmonth2') IS NOT NULL
DROP TABLE #tmpmonth2
IF OBJECT_ID('tempdb..#tmpwork') IS NOT NULL
DROP TABLE #tmpwork
IF OBJECT_ID('tempdb..#tempfinal') IS NOT NULL
DROP TABLE #tempfinal
IF OBJECT_ID('tempdb..#isphbp') IS NOT NULL
DROP TABLE #isphbp
IF OBJECT_ID('tempdb..#tempempinfo') IS NOT NULL
DROP TABLE #tempempinfo

End