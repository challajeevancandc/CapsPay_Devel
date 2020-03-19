SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
Create Procedure [fmsplus].[fms_rp_quarterly_sf_healthcare_rpt]
@P_Start_Date datetime,
@P_End_Date datetime
As
Begin
-- No Lock
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED; 

DECLARE @V_Start DATE ;
DECLARE @V_End DATE ;
SET @V_Start = DATEADD(yy, DATEDIFF(yy, 0, GETDATE()), 0) ; -- first day of year
SET @V_End = DATEADD(yy, DATEDIFF(yy, 0, GETDATE()) + 1, -1) ; -- last day of year

--Droping Temp Tabels 
IF OBJECT_ID('tempdb..#temp') IS NOT NULL
DROP TABLE #temp
IF OBJECT_ID('tempdb..#tempsf') IS NOT NULL
DROP TABLE #tempsf
IF OBJECT_ID('tempdb..#temphrs') IS NOT NULL
DROP TABLE #temphrs

select
	paysht.eor_employee_id
	,case when igrp.eor_id = 1 then 'CAPS' when igrp.eor_id = 3 then 'PAI' else '' end as eor
	,emas.ssn as SSN
	,emas.Birth_Date
	,emp.Eor_Hire_Date
	,emas.last_name 
	,emas.First_Name 
	,isnull(emas.middle_initial,'') mi
	,eadd.Addr_Line_1
	,isnull(eadd.Addr_Line_2,'') addr_line_2
	,eadd.City
	,eadd.State
	,eadd.Zip
	,isnull(emas.Phone1,'') phone1
	,isnull(emas.Phone2,'') as altphone
	,'No' as other
	,sum(CASE WHEN datepart(quarter,igrp.pay_date) = 1 then tax.amount else 0 end) as quart1
	,sum(CASE WHEN datepart(quarter,igrp.pay_date) = 2 then tax.amount else 0 end) as quart2
	,sum(CASE WHEN datepart(quarter,igrp.pay_date) = 3 then tax.amount else 0 end) as quart3
	,sum(CASE WHEN datepart(quarter,igrp.pay_date) = 4 then tax.amount else 0 end) as quart4
into #tempsf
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
	capspay.tc_timecard_billing_tax tax
		on hed.timecard_header_id = tax.timecard_header_id 
		and tax.is_deleted = 0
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
where 
	igrp.Pay_Date between (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
	and 
	tax.Tax_Type_Id = 9077 -- SF Health Care
group by 
	paysht.eor_employee_id
	,case when igrp.eor_id = 1 then 'CAPS' when igrp.eor_id = 3 then 'PAI' else '' end 
	,emas.ssn
	,emas.Birth_Date
	,emp.Eor_Hire_Date
	,emas.last_name 
	,emas.First_Name 
	,isnull(emas.middle_initial,'') 
	,eadd.Addr_Line_1
	,isnull(eadd.Addr_Line_2,'') 
	,eadd.City
	,eadd.State
	,eadd.Zip
	,isnull(emas.Phone1,'') 
	,isnull(emas.Phone2,'')



select
	eor_employee_id
	,SUM(case when quart = 1 then amt else 0 end) as hrquart1
	,SUM(case when quart = 2 then amt else 0 end) as hrquart2
	,sum(case when quart = 3 then amt else 0 end) as hrquart3
	,sum(case when quart = 4 then amt else 0 end) as hrquart4
into #temphrs
from
(
select
	paysht.eor_employee_id 
	,datepart(quarter,igrp.pay_date) quart
	,sum(case when (sch.is_exempt_ind = 1 or occ.Description like '%staff%' and igrp.eor_id = 1) and payty.Is_Sicktime_Accrual = 1 
		then tcg.g_hours * 8 
		when sch.is_exempt_ind = 0 and payty.Is_Sicktime_Accrual = 1 and igrp.eor_id = 1
		then tcg.g_hours 
		when igrp.eor_id = 3 and g_hours = 1
		then tcg.g_hours * 8
		when igrp.eor_id = 3 and g_hours != 1
		then tcg.g_hours 
		else 0 end) amt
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
	capspay.tc_timecard_gross tcg
		on hed.timecard_header_id = tcg.timecard_header_id 
		and tcg.Is_Deleted = 0
		and tcg.is_taxable = 1
inner join 
	capspay.pr_pay_type payty 
		on tcg.Pay_Type_Id = payty.Pay_Type_Id
inner join
	capspay.hg_schedule_occupation occ 
		on tcg.schedule_occupation_id = occ.schedule_occupation_id
inner join 
	capspay.hg_schedule sch 
		on occ.schedule_id = sch.schedule_id	
inner join
	capspay.eo_eor_employee emp
		on paysht.eor_employee_id = emp.eor_employee_id 
inner join 
	capspay.eo_eor_employee_master emas
		on emp.eor_employee_master_id = emas.eor_employee_master_id
inner join 
	capspay.cl_client cli
		on igrp.client_id = cli.client_id
INNER JOIN	
	#tempsf			on paysht.eor_employee_id = #tempsf.Eor_Employee_Id
where 
	igrp.pay_date between (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
and
	tcg.Location_Id = 2
group by 
	paysht.eor_employee_id 
	,datepart(quarter,igrp.pay_date)
)zz
group by
	eor_employee_id


select 
	eor as 'EOR'
	,SSN 
	,Birth_Date as 'DOB'
	,Eor_Hire_Date as 'Hire Date'
	,last_name as 'LastName'
	,First_Name as 'FirstName'
	,mi as 'MI'
	,Addr_Line_1 as 'Address1'
	,addr_line_2 as 'Address2'
	,City
	,State
	,Zip
	,phone1 as 'PrimaryPhone'
	,altphone as 'AlternatePhone'
	,other as 'OtherHealthCoverage'
	,quart1 as 'Contribution Quarter 1'
	,hrquart1 as 'Hours Quarter 1'
	,quart2 as 'Contribution Quarter 2'
	,hrquart2 'Hours Quarter 2'
	,quart3 as 'Contribution Quarter 3'
	,hrquart3 'Hours Quarter 3'
	,quart4 as 'Contribution Quarter 4'
	,hrquart4 'Hours Quarter 4'
from
	#tempsf
INNER JOIN
	#temphrs		on #tempsf.Eor_Employee_Id = #temphrs.Eor_Employee_Id
order by 1,5

create table #temp(startdate date, enddate date, rep_name varchar(100))
insert into #temp values( Case when @P_Start_Date is null then @V_Start else @P_Start_Date end ,
					  Case when @P_End_Date is null then @V_End else @P_End_Date end, 'Quarterly SF Healthcare Report')
select * from #temp

--Droping Temp Tabels 
IF OBJECT_ID('tempdb..#temp') IS NOT NULL
DROP TABLE #temp
IF OBJECT_ID('tempdb..#tempsf') IS NOT NULL
DROP TABLE #tempsf
IF OBJECT_ID('tempdb..#temphrs') IS NOT NULL
DROP TABLE #temphrs

End