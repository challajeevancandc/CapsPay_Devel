SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
Create Procedure [fmsplus].[fms_rp_trac01_days_rpt]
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
SET @V_Start_Date_ytd = cast(DATEADD(yy, DATEDIFF(yy,0,getdate()), 0) as date) ; -- first day, current year
SET @V_Start = CAST('01 '+ RIGHT(CONVERT(CHAR(11),DATEADD(MONTH,-4,GETDATE()),113),8) AS date) ; -- 1st day, 4 months back
SET @V_End = cast(DATEADD(MONTH, DATEDIFF(MONTH, -1, GETDATE())-1, -1) as date) ; -- last day, previous month

--Droping Temp Tabels 
IF OBJECT_ID('tempdb..#temp') IS NOT NULL
DROP TABLE #temp
IF OBJECT_ID('tempdb..#ytd') IS NOT NULL
DROP TABLE #ytd

select
	eor_employee_id
	,sum(d) sdays
into #ytd
from
(
select  
	paysht.Eor_Employee_Id
	,paysht.pay_sheet_id
	,count(distinct tcg.work_start_date) d
from
	capspay.pr_invoice_group igrp
inner join 
	capspay.ps_pay_sheet paysht
		on igrp.Invoice_Group_Id = paysht.Invoice_Group_Id
		and igrp.Is_Deleted = 0
		and igrp.is_error = 0
		and igrp.is_sent_to_accounting = 1
		and paysht.Is_Deleted = 0
inner join 
	capspay.tc_timecard_header hed
		on paysht.pay_sheet_id = hed.pay_sheet_id
		and hed.is_deleted = 0
inner join 
	CapsPay.vw_tc_timecard_gross tcg
		on hed.Timecard_Header_Id = tcg.timecard_header_id
		and tcg.Is_Deleted = 0
inner join 
	capspay.pr_pay_type payty
		on tcg.Pay_Type_Id = payty.Pay_Type_Id
inner join 
	capspay.cl_client cli
		on igrp.client_id = cli.client_id
where 
	cli.am_customer_num = 'TRAC01'
	and 
	tcg.work_start_date between (Case when @P_Start_Date_ytd is null then @V_Start_Date_ytd else @P_Start_Date_ytd end) and (Case when @P_End_Date is null then  @V_End else @P_End_Date end)
	and 
	tcg.work_start_date = tcg.work_end_date
	and 
	(payty.is_sicktime_accrual = 1 or payty.pay_type in (
	'178','179','230','262','267','268','262','267','268','327','328','347','410','815','820','PI','367','94','406','SICK',
	'365','FLH','13','145','424','94','478','346','144','60','381','382','005','423','172','372','14','242','3PS',
	'3PS','432','328','004','91','391','101','411','327','61','383','003','SICK1','704'))
group by 
	paysht.Eor_Employee_Id
	,paysht.pay_sheet_id

union all 

select distinct
	paysht.eor_employee_id
	,paysht.pay_sheet_id
	,(datediff(d,min(tcg.work_start_date),max(tcg.work_end_date)) + 1) d
from
	capspay.pr_invoice_group igrp
inner join 
	capspay.ps_pay_sheet paysht
		on igrp.Invoice_Group_Id = paysht.Invoice_Group_Id
		and igrp.Is_Deleted = 0
		and igrp.is_error = 0
		and igrp.is_sent_to_accounting = 1
		and paysht.Is_Deleted = 0
inner join 
	capspay.tc_timecard_header hed
		on paysht.pay_sheet_id = hed.pay_sheet_id
		and hed.is_deleted = 0
inner join 
	CapsPay.vw_tc_timecard_gross tcg
		on hed.Timecard_Header_Id = tcg.timecard_header_id
		and tcg.Is_Deleted = 0
inner join 
	capspay.pr_pay_type payty
		on tcg.Pay_Type_Id = payty.Pay_Type_Id
inner join 
	capspay.cl_client cli
		on igrp.client_id = cli.client_id
where 
	cli.am_customer_num = 'TRAC01'
	and 
	tcg.work_start_date between (Case when @P_Start_Date_ytd is null then @V_Start_Date_ytd else @P_Start_Date_ytd end) and (Case when @P_End_Date is null then  @V_End else @P_End_Date end)
	and 
	tcg.work_start_date != tcg.work_end_date
	and 
	(payty.is_sicktime_accrual = 1 or payty.pay_type in (
	'178','179','230','262','267','268','262','267','268','327','328','347','410','815','820','PI','367','94','406','SICK',
	'365','FLH','13','145','424','94','478','346','144','60','381','382','005','423','172','372','14','242','3PS',
	'3PS','432','328','004','91','391','101','411','327','61','383','003','SICK1','704'))
group by 
	paysht.Eor_Employee_Id
	,paysht.pay_sheet_id

union all 

select  
	paysht.Eor_Employee_Id
	,paysht.pay_sheet_id
	,count(distinct tco.other_pay_date) d
from
	capspay.pr_invoice_group igrp
inner join 
	capspay.ps_pay_sheet paysht
		on igrp.Invoice_Group_Id = paysht.Invoice_Group_Id
		and igrp.Is_Deleted = 0
		and igrp.is_error = 0
		and igrp.is_sent_to_accounting = 1
		and paysht.Is_Deleted = 0
inner join 
	capspay.tc_timecard_header hed
		on paysht.pay_sheet_id = hed.pay_sheet_id
		and hed.is_deleted = 0
inner join 
	CapsPay.vw_Tc_Other_Pay tco
		on hed.Timecard_Header_Id = tco.timecard_header_id
		and tco.Is_Deleted = 0
inner join 
	capspay.pr_pay_type payty
		on tco.Pay_Type_Id = payty.Pay_Type_Id
inner join 
	capspay.cl_client cli
		on igrp.client_id = cli.client_id
where 
	cli.am_customer_num = 'TRAC01'
	and 
	tco.other_pay_date between (Case when @P_Start_Date_ytd is null then @V_Start_Date_ytd else @P_Start_Date_ytd end) and (Case when @P_End_Date is null then  @V_End else @P_End_Date end)
	and 
	(payty.is_sicktime_accrual = 1 or payty.pay_type in (
	'178','179','230','262','267','268','262','267','268','327','328','347','410','815','820','PI','367','94','406','SICK',
	'365','FLH','13','145','424','94','478','346','144','60','381','382','005','423','172','372','14','242','3PS',
	'3PS','432','328','004','91','391','101','411','327','61','383','003','SICK1','704'))
group by 
	paysht.Eor_Employee_Id
	,paysht.pay_sheet_id

union all 

select  
	paysht.Eor_Employee_Id
	,paysht.pay_sheet_id
	,count(distinct tce.expense_date) d
from
	capspay.pr_invoice_group igrp
inner join 
	capspay.ps_pay_sheet paysht
		on igrp.Invoice_Group_Id = paysht.Invoice_Group_Id
		and igrp.Is_Deleted = 0
		and igrp.is_error = 0
		and igrp.is_sent_to_accounting = 1
		and paysht.Is_Deleted = 0
inner join 
	capspay.tc_timecard_header hed
		on paysht.pay_sheet_id = hed.pay_sheet_id
		and hed.is_deleted = 0
inner join 
	CapsPay.vw_tc_expense tce
		on hed.Timecard_Header_Id = tce.timecard_header_id
		and tce.Is_Deleted = 0
inner join 
	capspay.pr_pay_type payty
		on tce.Pay_Type_Id = payty.Pay_Type_Id
inner join 
	capspay.cl_client cli
		on igrp.client_id = cli.client_id
where 
	cli.am_customer_num = 'TRAC01'
	and 
	tce.expense_date between (Case when @P_Start_Date_ytd is null then @V_Start_Date_ytd else @P_Start_Date_ytd end) and (Case when @P_End_Date is null then  @V_End else @P_End_Date end)
	and 
	(payty.is_sicktime_accrual = 1 or payty.pay_type in (
	'178','179','230','262','267','268','262','267','268','327','328','347','410','815','820','PI','367','94','406','SICK',
	'365','FLH','13','145','424','94','478','346','144','60','381','382','005','423','172','372','14','242','3PS',
	'3PS','432','328','004','91','391','101','411','327','61','383','003','SICK1','704'))
group by 
	paysht.Eor_Employee_Id
	,paysht.pay_sheet_id
) zz
group by 
	eor_employee_id
	;




select
	SSN
	,last_name as 'Last Name'
	,first_name as 'First Name'
	,corp_name as 'Corp Name'
	,#ytd.sdays as 'Days Worked - YTD'
	,sum(d) as 'Days Worked - 4 mon'
from
(
select  
	emp.eor_employee_id
	,empm.SSN
	,empm.last_name
	,empm.first_name
	,isnull(corp.corp_name,'') corp_name
	,paysht.pay_sheet_id
	,count(distinct tcg.work_start_date) d
from
	capspay.pr_invoice_group igrp
inner join 
	capspay.ps_pay_sheet paysht
		on igrp.invoice_group_id = paysht.Invoice_Group_Id
		and igrp.is_Deleted = 0
		and igrp.is_error = 0
		and igrp.is_sent_to_accounting = 1
		and paysht.is_Deleted = 0
inner join 
	capspay.tc_timecard_header hed
		on paysht.pay_sheet_id = hed.pay_sheet_id
		and hed.is_deleted = 0
inner join 
	CapsPay.vw_tc_timecard_gross tcg
		on hed.Timecard_Header_Id = tcg.timecard_header_id
		and tcg.Is_Deleted = 0
inner join 
	capspay.pr_pay_type payty
		on tcg.pay_type_id = payty.pay_type_id
inner join 
	capspay.eo_eor_employee emp
		on paysht.eor_employee_id = emp.eor_employee_id
		and emp.is_Deleted = 0
inner join 
	capspay.eo_eor_employee_master empm
		on emp.Eor_Employee_Master_Id = empm.eor_employee_master_id
		and empm.is_deleted = 0
left join 
	capspay.eo_eor_loan_out_corp corp
		on emp.Eor_Loan_Out_Corp_Id = corp.Eor_Loan_Out_Corp_Id
		and corp.is_deleted = 0
inner join 
	capspay.cl_client cli
		on igrp.client_id = cli.client_id
where 
	cli.am_customer_num = 'TRAC01'
	and 
	tcg.work_start_date between (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (Case when @P_End_Date is null then  @V_End else @P_End_Date end)
	and 
	tcg.work_start_date = tcg.work_end_date
	and 
	(payty.is_sicktime_accrual = 1 or payty.pay_type in (
	'178','179','230','262','267','268','262','267','268','327','328','347','410','815','820','PI','367','94','406','SICK',
	'365','FLH','13','145','424','94','478','346','144','60','381','382','005','423','172','372','14','242','3PS',
	'3PS','432','328','004','91','391','101','411','327','61','383','003','SICK1','704'))
group by 
	emp.eor_employee_id
	,empm.SSN
	,empm.last_name
	,empm.first_name
	,isnull(corp.corp_name,'') 
	,paysht.pay_sheet_id

union all 

select distinct 
	emp.Eor_Employee_Id
	,empm.SSN
	,empm.last_name
	,empm.first_name
	,isnull(corp.corp_name,'') corp_name
	,paysht.pay_sheet_id
	,(datediff(d,min(tcg.work_start_date),max(tcg.work_end_date)) + 1) d
from
	capspay.pr_invoice_group igrp
inner join 
	capspay.ps_pay_sheet paysht
		on igrp.invoice_group_id = paysht.Invoice_Group_Id
		and igrp.is_Deleted = 0
		and igrp.is_error = 0
		and igrp.is_sent_to_accounting = 1
		and paysht.is_Deleted = 0
inner join 
	capspay.tc_timecard_header hed
		on paysht.pay_sheet_id = hed.pay_sheet_id
		and hed.is_deleted = 0
inner join 
	CapsPay.vw_tc_timecard_gross tcg
		on hed.Timecard_Header_Id = tcg.timecard_header_id
		and tcg.Is_Deleted = 0
inner join 
	capspay.pr_pay_type payty
		on tcg.pay_type_id = payty.pay_type_id
inner join 
	capspay.eo_eor_employee emp
		on paysht.eor_employee_id = emp.eor_employee_id
		and emp.is_Deleted = 0
inner join 
	capspay.eo_eor_employee_master empm
		on emp.Eor_Employee_Master_Id = empm.eor_employee_master_id
		and empm.is_deleted = 0
left join 
	capspay.eo_eor_loan_out_corp corp
		on emp.Eor_Loan_Out_Corp_Id = corp.Eor_Loan_Out_Corp_Id
		and corp.is_deleted = 0
inner join 
	capspay.cl_client cli
		on igrp.client_id = cli.client_id
where 
	cli.am_customer_num = 'TRAC01'
	and 
	tcg.work_start_date between (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (Case when @P_End_Date is null then  @V_End else @P_End_Date end)
	and 
	tcg.work_start_date != tcg.work_end_date
	and 
	(payty.is_sicktime_accrual = 1 or payty.pay_type in (
	'178','179','230','262','267','268','262','267','268','327','328','347','410','815','820','PI','367','94','406','SICK',
	'365','FLH','13','145','424','94','478','346','144','60','381','382','005','423','172','372','14','242','3PS',
	'3PS','432','328','004','91','391','101','411','327','61','383','003','SICK1','704'))
group by 
	emp.Eor_Employee_Id
	,empm.SSN
	,empm.last_name
	,empm.first_name
	,isnull(corp.corp_name,'') 
	,paysht.pay_sheet_id

union all

select  
	emp.eor_employee_id
	,empm.SSN
	,empm.last_name
	,empm.first_name
	,isnull(corp.corp_name,'') corp_name
	,paysht.pay_sheet_id
	,count(distinct tco.other_pay_date) d
from
	capspay.pr_invoice_group igrp
inner join 
	capspay.ps_pay_sheet paysht
		on igrp.invoice_group_id = paysht.Invoice_Group_Id
		and igrp.is_Deleted = 0
		and igrp.is_error = 0
		and igrp.is_sent_to_accounting = 1
		and paysht.is_Deleted = 0
inner join 
	capspay.tc_timecard_header hed
		on paysht.pay_sheet_id = hed.pay_sheet_id
		and hed.is_deleted = 0
inner join 
	CapsPay.vw_Tc_Other_Pay tco
		on hed.Timecard_Header_Id = tco.timecard_header_id
		and tco.Is_Deleted = 0
inner join 
	capspay.pr_pay_type payty
		on tco.pay_type_id = payty.pay_type_id
inner join 
	capspay.eo_eor_employee emp
		on paysht.eor_employee_id = emp.eor_employee_id
		and emp.is_Deleted = 0
inner join 
	capspay.eo_eor_employee_master empm
		on emp.Eor_Employee_Master_Id = empm.eor_employee_master_id
		and empm.is_deleted = 0
left join 
	capspay.eo_eor_loan_out_corp corp
		on emp.Eor_Loan_Out_Corp_Id = corp.Eor_Loan_Out_Corp_Id
		and corp.is_deleted = 0
inner join 
	capspay.cl_client cli
		on igrp.client_id = cli.client_id
where 
	cli.am_customer_num = 'TRAC01'
	and 
	tco.other_pay_date between (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (Case when @P_End_Date is null then  @V_End else @P_End_Date end)
	and 
	(payty.is_sicktime_accrual = 1 or payty.pay_type in (
	'178','179','230','262','267','268','262','267','268','327','328','347','410','815','820','PI','367','94','406','SICK',
	'365','FLH','13','145','424','94','478','346','144','60','381','382','005','423','172','372','14','242','3PS',
	'3PS','432','328','004','91','391','101','411','327','61','383','003','SICK1','704'))
group by 
	emp.eor_employee_id
	,empm.SSN
	,empm.last_name
	,empm.first_name
	,isnull(corp.corp_name,'') 
	,paysht.pay_sheet_id

union all 

select  
	emp.eor_employee_id
	,empm.SSN
	,empm.last_name
	,empm.first_name
	,isnull(corp.corp_name,'') corp_name
	,paysht.pay_sheet_id
	,count(distinct tce.expense_date) d
from
	capspay.pr_invoice_group igrp
inner join 
	capspay.ps_pay_sheet paysht
		on igrp.invoice_group_id = paysht.Invoice_Group_Id
		and igrp.is_Deleted = 0
		and igrp.is_error = 0
		and igrp.is_sent_to_accounting = 1
		and paysht.is_Deleted = 0
inner join 
	capspay.tc_timecard_header hed
		on paysht.pay_sheet_id = hed.pay_sheet_id
		and hed.is_deleted = 0
inner join 
	CapsPay.vw_tc_expense tce
		on hed.Timecard_Header_Id = tce.timecard_header_id
		and tce.Is_Deleted = 0
inner join 
	capspay.pr_pay_type payty
		on tce.pay_type_id = payty.pay_type_id
inner join 
	capspay.eo_eor_employee emp
		on paysht.eor_employee_id = emp.eor_employee_id
		and emp.is_Deleted = 0
inner join 
	capspay.eo_eor_employee_master empm
		on emp.Eor_Employee_Master_Id = empm.eor_employee_master_id
		and empm.is_deleted = 0
left join 
	capspay.eo_eor_loan_out_corp corp
		on emp.Eor_Loan_Out_Corp_Id = corp.Eor_Loan_Out_Corp_Id
		and corp.is_deleted = 0
inner join 
	capspay.cl_client cli
		on igrp.client_id = cli.client_id
where 
	cli.am_customer_num = 'TRAC01'
	and 
	tce.expense_date between (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (Case when @P_End_Date is null then  @V_End else @P_End_Date end)
	and 
	(payty.is_sicktime_accrual = 1 or payty.pay_type in (
	'178','179','230','262','267','268','262','267','268','327','328','347','410','815','820','PI','367','94','406','SICK',
	'365','FLH','13','145','424','94','478','346','144','60','381','382','005','423','172','372','14','242','3PS',
	'3PS','432','328','004','91','391','101','411','327','61','383','003','SICK1','704'))
group by 
	emp.eor_employee_id
	,empm.SSN
	,empm.last_name
	,empm.first_name
	,isnull(corp.corp_name,'') 
	,paysht.pay_sheet_id
) zz
left join 
	#ytd 
		on zz.eor_employee_id = #ytd.eor_employee_id
group by 
	zz.eor_employee_id
	,ssn 
	,last_name
	,first_name 
	,corp_name 
	,#ytd.sdays
order by 
	[Last Name] 
	,[First Name]
	,[Corp Name]  
	,SSN
	;

create table #temp(startyear date,startdate date, enddate date, rep_name varchar(100))
insert into #temp values(Case when @P_Start_Date_ytd is null then @V_Start_Date_ytd else @P_Start_Date_ytd end, 
						 Case when @P_Start_Date is null then @V_Start else @P_Start_Date end ,
						 Case when @P_End_Date is null then @V_End else @P_End_Date end, 'TRAC01 Days Report')
select * from #temp

-- ---------------------------------------------------------------------------------------------------------------------------------

--Droping Temp Tabels 
IF OBJECT_ID('tempdb..#temp') IS NOT NULL
DROP TABLE #temp
IF OBJECT_ID('tempdb..#ytd') IS NOT NULL
DROP TABLE #ytd


End