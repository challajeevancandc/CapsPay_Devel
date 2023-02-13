SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
Create Procedure [fmsplus].[fms_rp_rset01_aca_rpt]
@P_Start_Date datetime,
@P_End_Date datetime
As
Begin
-- No Lock
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED; 

--Droping Temp Tabels 
IF OBJECT_ID('tempdb..#temp') IS NOT NULL
		DROP TABLE #temp
IF OBJECT_ID('tempdb..#hire') IS NOT NULL
        DROP TABLE #hire;
IF OBJECT_ID('tempdb..#dates') IS NOT NULL
        DROP TABLE #dates;
IF OBJECT_ID('tempdb..#rate') IS NOT NULL
        DROP TABLE #rate;
IF OBJECT_ID('tempdb..#hours') IS NOT NULL
        DROP TABLE #hours;
IF OBJECT_ID('tempdb..#Gross') IS NOT NULL
        DROP TABLE #Gross;
IF OBJECT_ID('tempdb..#ba') IS NOT NULL
        DROP TABLE #ba;
IF OBJECT_ID('tempdb..#FinalResults') IS NOT NULL
        DROP TABLE #FinalResults;

-- Declaring start and end date variables
DECLARE @V_Start DATE ;
DECLARE @V_End DATE ;
SET @V_Start = '2016-01-01' ;
SET @V_End = DATEADD(wk, 0, DATEADD(DAY, 0-DATEPART(WEEKDAY, GETDATE()), DATEDIFF(dd, 0, GETDATE()))) ;

--------------------------------------------------------------------
-- Emp Hire Date by Client
select
	paysht.eor_employee_id 
	,min(tcg.work_start_date) dhire
into #hire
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
		on igrp.client_id = cli.Client_Id
where 
	igrp.client_id in (8266)
	or
	cli.client_parent_id in (8112,11020)
group by 
	paysht.eor_employee_id ;


-- Work Start and End by Pay Sheet
select
	paysht.pay_sheet_id
	,paysht.Eor_Employee_Id
	,min(tcg.work_start_date) dstart
	,max(tcg.work_end_date) dend
into #dates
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
		on igrp.client_id = cli.Client_Id
where 
	igrp.pay_date between (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
	and 
	(igrp.client_id in (8266)
	or
	cli.client_parent_id in (8112,11020))
group by 
	paysht.pay_sheet_id
	,paysht.Eor_Employee_Id ;


-- Max Rate by Pay Sheet
select
	paysht.pay_sheet_id
	,paysht.Eor_Employee_Id
	,case when con.Description like '%phbp%' then 'NON-UNION PHBP' else axu.Union_Id end as Union_Id
	,max(tcg.Hourly_Pay_Rate) pay_rate
into #rate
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
	capspay.ax_union_local axu
		on tcg.union_local_id = axu.union_local_id
inner join
	capspay.Hg_Contract con
		on tcg.Contract_Id = con.Contract_Id
inner join 
	capspay.cl_client cli
		on igrp.client_id = cli.Client_Id
where 
	igrp.pay_date between (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
	and 
	(igrp.client_id in (8266)
	or
	cli.client_parent_id in (8112,11020))
group by 
	paysht.pay_sheet_id
	,paysht.Eor_Employee_Id
	,case when con.Description like '%phbp%' then 'NON-UNION PHBP' else axu.Union_Id end ;


-- HOURS
select
	yy.pay_sheet_id
	,yy.eor_employee_id
	,yy. Union_Id
	,sum(case
		when yy.Is_Exempt_Ind = 1	then yy.days * 8
		when yy.range_dates = 1		then yy.days * 8
		else yy.days end) as hrs
into #hours
from
(
select
	zz.pay_sheet_id
	,zz.eor_employee_id
	,zz.timecard_gross_id
	,sch.is_exempt_ind 
	,zz.Union_Id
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
	,paysht.eor_employee_id
	,tcg.timecard_gross_id
	,tcg.Schedule_Occupation_Id
	,case when con.Description like '%phbp%' then 'NON-UNION PHBP' else axu.Union_Id end as Union_Id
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
inner join 
	capspay.ax_union_local axu
		on tcg.union_local_id = axu.union_local_id
inner join 
	capspay.Hg_Contract con
		on tcg.Contract_Id = con.Contract_Id
inner join 
	capspay.cl_client cli
		on igrp.client_id = cli.Client_Id
where 
	igrp.pay_date between (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
	and 
	(igrp.client_id in (8266)
	or
	cli.client_parent_id in (8112,11020))
	and
	(payty.is_sicktime_accrual = 1 or payty.pay_type in (
	'178','179','230','262','267','268','262','267','268','327','328','347','410','815','820','PI','367','94','406','SICK',
	'365','FLH','13','145','424','94','478','346','144','60','381','382','005','423','172','372','14','242','3PS',
	'3PS','432','328','004','91','391','101','411','327','61','383','003'))		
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
	,yy.eor_employee_id
	,yy.Union_Id	;


-- Batch is ADJ
select
	paysht.pay_sheet_id
	,paysht.eor_employee_id
	,case when bat.batch_type in ('Adjustment','Reissue-Checks') then 'T' else 'F' end as adj
into #ba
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
	capspay.pa_batch bat
		on hed.batch_id = bat.batch_id
		and bat.is_deleted = 0
inner join 
	capspay.cl_client cli
		on igrp.client_id = cli.Client_Id
where 
	igrp.pay_date between (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
	and 
	(igrp.client_id in (8266)
	or
	cli.client_parent_id in (8112,11020))
order by 
	paysht.pay_sheet_id
	,paysht.eor_employee_id	;


-- GROSS
select
	pay_sheet_id
	,client_id
	,eor_employee_id
	,Union_Id
	,sum(gross) gross
into #Gross
from 
(
select
	paysht.pay_sheet_id
	,igrp.client_id
	,paysht.Eor_Employee_Id
	,case when con.Description like '%phbp%' then 'NON-UNION PHBP' else axu. Union_Id end as Union_Id
	,sum(tcg.g_gross) gross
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
	capspay.ax_union_local axu
		on tcg.union_local_id = axu.union_local_id
inner join
	capspay.Hg_Contract con
		on con.Contract_Id = tcg.Contract_Id
inner join 
	capspay.cl_client cli
		on igrp.client_id = cli.Client_Id
where 
	igrp.pay_date between (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
	and 
	(igrp.client_id in (8266)
	or
	cli.client_parent_id in (8112,11020))
group by 
	paysht.pay_sheet_id
	,igrp.client_id
	,paysht.Eor_Employee_Id
	,case when con.Description like '%phbp%' then 'NON-UNION PHBP' else axu. Union_Id end

union all 

select
	paysht.pay_sheet_id
	,igrp.client_id
	,paysht.Eor_Employee_Id
	,case when con.Description like '%phbp%' then 'NON-UNION PHBP' else axu. Union_Id end as Union_Id
	,sum(tce.expense_amount) gross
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
	CapsPay.vw_tc_expense tce
		on hed.timecard_header_id = tce.timecard_header_id 
		and tce.Is_Deleted = 0
inner join 
	capspay.ax_union_local axu
		on hed.union_local_id = axu.union_local_id
inner join
	capspay.Hg_Contract con
		on con.Contract_Id = hed.Contract_Id
inner join 
	capspay.cl_client cli
		on igrp.client_id = cli.Client_Id
where 
	igrp.pay_date between (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
	and 
	(igrp.client_id in (8266)
	or
	cli.client_parent_id in (8112,11020))
group by 
	paysht.pay_sheet_id
	,igrp.client_id
	,paysht.Eor_Employee_Id
	,case when con.Description like '%phbp%' then 'NON-UNION PHBP' else axu. Union_Id end

union all 

select
	paysht.pay_sheet_id
	,igrp.client_id
	,paysht.Eor_Employee_Id
	,case when con.Description like '%phbp%' then 'NON-UNION PHBP' else axu. Union_Id end as Union_Id
	,sum(tco.Other_Pay_total_gross) gross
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
	CapsPay.vw_Tc_Other_Pay tco
		on hed.timecard_header_id = tco.timecard_header_id 
		and tco.Is_Deleted = 0
inner join 
	capspay.ax_union_local axu
		on hed.union_local_id = axu.union_local_id
inner join
	capspay.Hg_Contract con
		on con.Contract_Id = hed.Contract_Id
inner join 
	capspay.cl_client cli
		on igrp.client_id = cli.Client_Id
where 
	igrp.pay_date between (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
	and 
	(igrp.client_id in (8266)
	or
	cli.client_parent_id in (8112,11020))
group by 
	paysht.pay_sheet_id
	,igrp.client_id
	,paysht.Eor_Employee_Id
	,case when con.Description like '%phbp%' then 'NON-UNION PHBP' else axu. Union_Id end
) zz
group by 
	pay_sheet_id
	,client_id
	,eor_employee_id
	,Union_Id
order by 
	pay_sheet_id
	,client_id
	,eor_employee_id
	,Union_Id	;



-- Check, Gross, Net
select 
	'CAPS' as SourceCode 
	,case when cli.Client_Parent_Id = 8112 then 'RADICAL' when cli.Client_Parent_Id = 11020 then 'IPC' else 'RESET' end as ControlledGroupID
	,case when cli.Client_Parent_Id = 8112 then 'RADICAL' when cli.Client_Parent_Id = 11020 then 'IPC' else 'RESET' end as ControlledGroupName 
	,cli.Fein_Number as EmployerFederalTaxID
	,cli.Client_Name as EmployerName 
	,contact.Addr_Line_1 as EmployerAddressLine1
	,isnull(contact.Addr_Line_2,'') as EmployerAddressLine2
	,contact.City as EmployerCity
	,contact.State as EmployerState
	,contact.Zip as EmployerPostalCode
	,contact.Country as EmployerCountry
	,emas.ssn as EmployeeSSN
	,'' as EmployeeID -- Employee ID (BLANK FILL)
	,emas.last_name as EmployeeLastName
	,emas.first_name as EmployeeFirstName
	,isnull(emas.middle_initial,'') EmployeeMiddleInitial
	,'' as EmployeeSuffix -- Suffix (BLANK FILL)
	,isnull(emas.gender,'U') EmployeeGender
	,convert(varchar(8),emas.birth_date,112) EmployeeBirthDate
	,eadd.addr_line_1 as EmployeeAddressLine1
	,isnull(eadd.addr_line_2,'') EmployeeAddressLine2
	,eadd.city as EmployeeCity
	,eadd.state as EmployeeState
	,left(eadd.zip ,5) EmployeePostalCode
	,isnull(eadd.country,'') EmployeeCountry
	,isnull(emas.phone1,'') EmployeePhoneNumber
	,isnull(emas.email,'') EmployeeEmailAddress
	,convert(varchar(8),hire.dhire,112) OriginalHireDate
	,'' as MostRecentHireDate -- Most Recent Hire Date (BLANK FILL)
	,convert(varchar(8),dates.dend,112) LatestWorkDate
	,'' as TerminationDate
	,case when emp.status = 'A' then 'A' else 'U' end as EmploymentStatus
	,convert(varchar(8),hire.dhire,112) EmploymentStatusEffectiveDate -- Employment Status Effective Date (same as hire_date)
	,case when emp.employee_type_id = 2 then 'L' else 'E' end as EmploymentStructure
	,'U' as ACAEmploymentStatus -- ACA Emp Status (fill with 'U')
	,'U' as ACAPayType -- ACA Pay Type (fill with 'U')
	,''as ExemptStatus -- Exempt Staus for Project (Blank Fill)
	,'' as JobTitle -- Emp's current title (Blank Fill)
	,case when zz.Union_Id in ('NON','NON-UNION PHBP') then 'N' else 'U' end as UnionStatus
	,'' as UnionName -- BLANK FILL
	,case when zz.Union_Id = 'NON' then 'NON-UNION' else zz.Union_Id end as UnionLocal -- BLANK FILL
	,convert(varchar(8),dates.dstart,112) PayPeriodStartDate
	,convert(varchar(8),dates.dend,112) PayPeriodEndDate
	,isnull(hrs.hrs,0) HoursPaid -- ACA hours paid
	,case
		when emp.pay_frequency = 'BW' then 'B' --biweekly
		when emp.pay_frequency = 'SM' then 'S' -- semimonthly
		when emp.pay_frequency = 'D' then 'E' --daily -> event/shift
		else emp.pay_frequency
		end as PayFrequency
	,rate.pay_rate as RateOfPay-- Rate of Pay
	,'H' as RateOfPayUnit -- Rate of Pay Unit
	,convert(varchar(8),paysht.pay_date,112) CheckDate
	,zz.gross as GrossPay
	,'' as NetPay -- BLANK FILL
	,'' as W2Box1Deductions -- W2 Box1 Deductions (BLANK FILL)
	,year(paysht.pay_date) TaxYear
	,'' as WorkState -- BLANK FILL
	,'' as WorkLocality -- Work Locality (BLANK FILL)
	,'' as ProjectShowName
	,'' as ProjectShowID
	,'' as PayrollTransactionID
	,ba.adj as PayrollAdjustmentIndicator
	,'F' as RESR_Payrolled
into #FinalResults
from
	#Gross zz
inner join 
	capspay.ps_pay_sheet paysht 
		on zz.pay_sheet_id = paysht.pay_sheet_id
		and zz.eor_employee_id = paysht.eor_employee_id
inner join
	capspay.eo_eor_employee emp
		on zz.eor_employee_id = emp.eor_employee_id 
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
		on zz.client_id = cli.client_id
left join 
	capspay.cl_client_billing_contact contact
		on cli.client_id = contact.client_id
		and contact.addr_type = 'P'
		and contact.Is_Deleted = 0
left join 
	#hire hire 
		on zz.Eor_Employee_Id = hire.Eor_Employee_Id
left join 
	#dates dates 
		on zz.pay_sheet_id = dates.pay_sheet_id
		and zz.Eor_Employee_Id = dates.Eor_Employee_Id
left join 
	#rate rate 
		on zz.pay_sheet_id = rate.pay_sheet_id
		and zz.Eor_Employee_Id = rate.Eor_Employee_Id
		and zz.Union_Id = rate.Union_Id
left join 
	#hours hrs
		on zz.pay_sheet_id = hrs.pay_sheet_id
		and zz.eor_employee_id = hrs.eor_employee_id
		and zz.Union_Id = hrs.Union_Id
left join 
	#ba ba
		on zz.pay_sheet_id = ba.pay_sheet_id
		and zz.eor_employee_id = ba.eor_employee_id
order by 
	EmployeeLastName 
	,EmployeeFirstName 
	,EmployeeSSN
	,EmploymentStructure
	,CheckDate
	,PayPeriodStartDate
	,PayPeriodEndDate	;

select distinct * from #FinalResults;

create table #temp(startdate date, enddate date, rep_name varchar(100))
insert into #temp values( Case when @P_Start_Date is null then @V_Start else @P_Start_Date end ,
					  Case when @P_End_Date is null then @V_End else @P_End_Date end, 'RSET01 ACA Report')
select * from #temp

--Droping Temp Tabels 
IF OBJECT_ID('tempdb..#temp') IS NOT NULL
		DROP TABLE #temp
IF OBJECT_ID('tempdb..#hire') IS NOT NULL
        DROP TABLE #hire;
IF OBJECT_ID('tempdb..#dates') IS NOT NULL
        DROP TABLE #dates;
IF OBJECT_ID('tempdb..#rate') IS NOT NULL
        DROP TABLE #rate;
IF OBJECT_ID('tempdb..#hours') IS NOT NULL
        DROP TABLE #hours;
IF OBJECT_ID('tempdb..#Gross') IS NOT NULL
        DROP TABLE #Gross;
IF OBJECT_ID('tempdb..#ba') IS NOT NULL
        DROP TABLE #ba;
IF OBJECT_ID('tempdb..#FinalResults') IS NOT NULL
        DROP TABLE #FinalResults;
End