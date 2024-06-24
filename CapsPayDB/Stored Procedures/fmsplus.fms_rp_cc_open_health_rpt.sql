SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
Create Procedure [fmsplus].[fms_rp_cc_open_health_rpt]
@P_Start_Date datetime,
@P_End_Date datetime
As
Begin
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED; 

declare @V_Start date
declare @V_End date

set @V_Start = DATEADD(wk, -1, DATEADD(DAY, 1-DATEPART(WEEKDAY, GETDATE()), DATEDIFF(dd, 0, GETDATE())))
set @V_End = DATEADD(wk, 0, DATEADD(DAY, 0-DATEPART(WEEKDAY, GETDATE()), DATEDIFF(dd, 0, GETDATE())))

--Droping Temp Tabels 
IF OBJECT_ID('tempdb..#temp') IS NOT NULL
DROP TABLE #temp
IF OBJECT_ID('tempdb..#c') IS NOT NULL
DROP TABLE #c
IF OBJECT_ID('tempdb..#h') IS NOT NULL
DROP TABLE #h
IF OBJECT_ID('tempdb..#w') IS NOT NULL
DROP TABLE #w
IF OBJECT_ID('tempdb..#f') IS NOT NULL
DROP TABLE #f
IF OBJECT_ID('tempdb..#dy') IS NOT NULL
DROP TABLE #dy

-- CCOH CLIENTS
select distinct 
	cli.Client_Id
	,con.Contract_Id
	,cli.Am_Customer_Num
	,cli.Client_Name	
	,con.Contract_Name
	,con.Am_Contract_Type
into #c
from 
	capspay.Cl_Client cli
inner join 
	capspay.Cl_Client_Contract ccon
		on cli.Client_Id = ccon.Client_Id
		and cli.Is_Deleted = 0
		and ccon.Is_Deleted = 0
inner join 
	capspay.Hg_Contract con
		on ccon.Contract_Id = con.Contract_Id
		and con.Is_Deleted = 0
where 
	con.Contract_Name like '%ccoh%'	;


-- HIRE DATE
select
	paysht.eor_employee_id 
	,c.Client_Id
	,min(tcg.work_start_date) d
into #h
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
	#c c on 
		igrp.Client_Id = c.Client_Id
group by 
	paysht.eor_employee_id 
	,c.Client_Id	;


-- WEEK ENDING
select
	paysht.eor_employee_id 
	,paysht.Pay_Sheet_Id
	,dateadd(wk,datediff(wk,0,max(tcg.work_end_date)),5) we
into #w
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
	#c c
		on tcg.Contract_Id = c.Contract_Id
where 
	igrp.pay_date between (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
group by 
	paysht.eor_employee_id 
	,paysht.Pay_Sheet_Id	;


-- OPEN HEALTH FRINGES
select
	paysht.Eor_Employee_Id
	,paysht.Pay_Sheet_Id
	,sum(tcfr.fringe_quantity) fringe_quantity
	,sum(tcfr.fringe_amount) fringe_amount
into #f
from
	CapsPay.pr_invoice_group igrp
inner join 
	CapsPay.ps_pay_sheet paysht
		on igrp.Invoice_Group_Id = paysht.Invoice_Group_Id
		and igrp.Is_Deleted = 0
		and igrp.Is_Error = 0
		and igrp.Is_Sent_To_Accounting = 1
		and paysht.Is_Deleted = 0
inner join 
	CapsPay.tc_timecard_header hed
		on paysht.pay_sheet_id = hed.pay_sheet_id
		and hed.is_deleted = 0
inner join 
	CapsPay.tc_fringe tcfr
		on hed.timecard_header_id = tcfr.Timecard_Header_Id
		and tcfr.Is_Deleted = 0
inner join 
	CapsPay.fr_fringe_line frln
		on tcfr.fr_fringe_line_id = frln.fr_fringe_line_id
		and frln.is_deleted = 0 AND frln.Is_Info_Only=0
inner join 
	CapsPay.fr_fringe_type frty
		on frln.Fr_Fringe_Type_Id = frty.Fr_Fringe_Type_Id
		and frty.Is_Deleted = 0
where
	frty.description like '%open health%'
	and
	igrp.pay_date between (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
group by 
	paysht.Eor_Employee_Id
	,paysht.Pay_Sheet_Id	;


-- DAYS WORKED
select  
	Eor_Employee_Id
	,Pay_Sheet_Id
	,sum(dys) dys
into #dy
from
(
select  distinct
	paysht.Eor_Employee_Id
	,paysht.Pay_Sheet_Id
	,tcg.work_start_date
	,tcg.work_end_date
	,case when work_start_date = work_end_date then 1
		else datediff(d,work_start_date,work_end_date)+1
		end as dys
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
	capspay.Ax_Union_Local axu
		on tcg.Union_Local_Id = axu.Union_Local_Id
inner join 
	capspay.Pr_Pay_Type pty
		on tcg.Pay_Type_Id = pty.Pay_Type_Id
inner join 
	#c c
		on tcg.Contract_Id = c.Contract_Id
where 
	igrp.pay_date between (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
	and
	(pty.is_sicktime_accrual = 1 or pty.pay_type in (
	'178','179','230','262','267','268','262','267','268','327','328','347','410','815','820','PI','367','94','406','SICK',
	'365','FLH','13','145','424','94','478','346','144','60','381','382','005','423','172','372','14','242','3PS',
	'3PS','432','328','004','91','391','101','411','327','61','383','003','SICK1','704'))
) zz
group by 
	Eor_Employee_Id
	,Pay_Sheet_Id	;


-- TOTAL GROSS
select 
	emas.SSN
	,left(emas.last_name,30) Last_Name
	,emas.First_Name
	,isnull(emas.Middle_Initial,'') Middle_Initial
	,convert(varchar(8), emas.Birth_Date, 112) Birth_Date
	,isnull(emas.Gender,'') Gender
	,left(eadd.Addr_Line_1,30) Home_Address1
	,left(isnull(eadd.Addr_Line_2,''),30) Home_Address2
	,left(eadd.city,20) Home_City
	,eadd.State as Home_State
	,eadd.Zip as Home_Zip
	,eadd.Country as Home_Country
	,left(isnull(emas.phone1,''),10) Home_Phone1
	,left(isnull(corp.corp_name,''),40) Loan_Out
	,left(isnull(corp.fed_id,''),9) Fed_ID
	,left(isnull(corp.corp_name,''),40) Provider
	,left(isnull(corp.fed_id,''),9) Provider_FEIN
	,cli.Client_Name
	,left(replace(cli.fein_number,'-',''),9) Fein_Number
	,left(cbcon.Addr_Line_1,30) Pro_Address_1
	,left(cbcon.Addr_Line_2,30) Pro_Address_2
	,left(cbcon.city,20) Pro_City
	,left(cbcon.state,2) Pro_State
	,left(cbcon.zip,10) Pro_Zip
	,left(cbcon.country,2) Pro_Country
	,left(replace(cbcon.phone1,'-',''),10) as Pro_Phone1
	,'' as Major_Client
	,'' as Producer 
	,cli.client_name as Prod_Co_Name
	,'' as Pro_Fein 
	,'' as Proj_Name
	,convert(varchar(8),h.d, 112) Hire_Date
	,'' as Job_Description
	,'' as Union_Name 
	,convert(varchar,w.we,112) Week_Ending
	,sum(zz.work_hours) as Work_Hours
	,sum(zz.gross) as Total_Gross
	,f.fringe_quantity as Subject_Wages
	,f.fringe_amount as Total_Contributions
	,convert(varchar(8), paysht.pay_date, 112) Check_Date
	,paysht.Check_Number
	,isnull(dy.dys,0) Days_Worked
	,'V' as Hiring_Status
	,'' as Term_Date
	,emas.Email
from
(
select
	paysht.eor_employee_id 
	,paysht.Pay_Sheet_Id
	,igrp.client_id
	,sum(tcg.g_gross) gross
	,sum(case 
		when sch.is_exempt_ind = 1 and (pty.is_sicktime_accrual = 1 or pty.pay_type in (
	'178','179','230','262','267','268','262','267','268','327','328','347','410','815','820','PI','367','94','406','SICK',
	'365','FLH','13','145','424','94','478','346','144','60','381','382','005','423','172','372','14','242','3PS',
	'3PS','432','328','004','91','391','101','411','327','61','383','003','SICK1','704'))	
		then tcg.G_Hours*8
		when sch.Is_Exempt_Ind = 0 and (pty.is_sicktime_accrual = 1 or pty.pay_type in (
	'178','179','230','262','267','268','262','267','268','327','328','347','410','815','820','PI','367','94','406','SICK',
	'365','FLH','13','145','424','94','478','346','144','60','381','382','005','423','172','372','14','242','3PS',
	'3PS','432','328','004','91','391','101','411','327','61','383','003','SICK1','704'))	
		then tcg.g_hours
		else 0 end) as Work_Hours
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
	capspay.Pr_Pay_Type pty
		on tcg.Pay_Type_Id = pty.Pay_Type_Id
inner join
	capspay.hg_schedule_occupation occ 
		on tcg.schedule_occupation_id = occ.schedule_occupation_id
inner join 
	capspay.hg_schedule sch 
		on occ.schedule_id = sch.schedule_id
inner join 
	#c c
		on tcg.Contract_Id = c.Contract_Id
		and c.client_id = igrp.client_id
where 
	igrp.pay_date between (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
group by 
	paysht.eor_employee_id 
	,paysht.Pay_Sheet_Id 
	,igrp.client_id

union all 

select
	paysht.eor_employee_id 
	,paysht.Pay_Sheet_Id
	,igrp.client_id
	,sum(tce.expense_amount) gross
	,0 as work_hours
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
	#c c
		on hed.Contract_Id = c.Contract_Id
		and c.client_id = igrp.client_id
where 
	igrp.pay_date between (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
group by 
	paysht.eor_employee_id 
	,paysht.Pay_Sheet_Id
	,igrp.client_id

union all 

select
	paysht.eor_employee_id 
	,paysht.Pay_Sheet_Id
	,igrp.client_id
	,sum(tco.Other_Pay_total_gross) gross
	,0 as work_hours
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
	#c c
		on hed.Contract_Id = c.Contract_Id
		and c.client_id = igrp.client_id
where 
	igrp.pay_date between (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
group by 
	paysht.eor_employee_id 
	,paysht.Pay_Sheet_Id
	,igrp.client_id
) zz
inner join 
	capspay.Ps_Pay_Sheet paysht
		on zz.Pay_Sheet_Id = paysht.Pay_Sheet_Id
inner join 
	CapsPay.eo_eor_employee emp
		on zz.eor_employee_id = emp.eor_employee_id
inner join 
	CapsPay.eo_eor_employee_master emas
		on emp.eor_employee_master_id = emas.eor_employee_master_id
left join 
	CapsPay.eo_eor_loan_out_corp corp
		on emp.eor_loan_out_corp_id = corp.eor_loan_out_corp_id
inner join 
	CapsPay.Eo_Eor_Employee_Address eadd
		on emp.Eor_Employee_Id = eadd.Eor_Employee_Id
		and eadd.Is_Deleted = 0
		and eadd.Addr_Type = 'P'
		and eadd.Is_Latest = 1
inner join 
	CapsPay.cl_client cli
		on zz.client_id = cli.client_id
inner join 
	CapsPay.Cl_Client_Billing_Contact cbcon
		on zz.Client_Id = cbcon.Client_Id
		and cbcon.Addr_Type = 'p'
		and cbcon.Is_Deleted = 0
inner join 
	CapsPay.aa_eor eor
		on cli.eor_id = eor.eor_id
left join
	#f f						
		on zz.eor_employee_id = f.eor_employee_id
		and zz.Pay_Sheet_Id = f.Pay_Sheet_Id
left join
	#h h
		on zz.Eor_Employee_Id = h.Eor_Employee_Id
		and zz.Client_Id = h.Client_Id
left join
	#w w						
		on zz.eor_employee_id = w.eor_employee_id
		and zz.Pay_Sheet_Id = w.Pay_Sheet_Id
left join
	#dy dy						
		on zz.eor_employee_id = dy.eor_employee_id
		and zz.Pay_Sheet_Id = dy.Pay_Sheet_Id
group by 
	emas.SSN
	,left(emas.last_name,30) 
	,emas.First_Name
	,isnull(emas.Middle_Initial,'') 
	,convert(varchar(8), emas.Birth_Date, 112) 
	,isnull(emas.Gender,'') 
	,left(eadd.Addr_Line_1,30) 
	,left(isnull(eadd.Addr_Line_2,''),30) 
	,left(eadd.city,20) 
	,eadd.State 
	,eadd.Zip 
	,eadd.Country 
	,left(isnull(emas.phone1,''),10) 
	,left(isnull(corp.corp_name,''),40) 
	,left(isnull(corp.fed_id,''),9) 
	,left(isnull(corp.corp_name,''),40) 
	,left(isnull(corp.fed_id,''),9) 
	,cli.client_name  
	,left(replace(cli.fein_number,'-',''),9) 
	,left(cbcon.Addr_Line_1,30) 
	,left(cbcon.Addr_Line_2,30) 
	,left(cbcon.city,20) 
	,left(cbcon.state,2)
	,left(cbcon.zip,10) 
	,left(cbcon.country,2) 
	,left(replace(cbcon.phone1,'-',''),10)
	,convert(varchar(8),h.d, 112)
	,convert(varchar,w.we,112)
	,f.fringe_quantity 
	,f.fringe_amount 
	,convert(varchar(8), paysht.pay_date, 112) 
	,paysht.Check_Number
	,isnull(dy.dys,0)
	,emas.Email
order by
	last_name 
	,first_name 
	,middle_initial 
	,ssn
	,loan_out 
	,fed_id 
	,prod_co_name
	,Check_Date
	,Check_Number
	,Week_Ending	;

create table #temp(startdate date, enddate date, rep_name varchar(100))
insert into #temp values( Case when @P_Start_Date is null then @V_Start else @P_Start_Date end ,
					  Case when @P_End_Date is null then @V_End else @P_End_Date end, 'CC Open Health Report')
select * from #temp

--Droping Temp Tabels 
IF OBJECT_ID('tempdb..#temp') IS NOT NULL
DROP TABLE #temp
IF OBJECT_ID('tempdb..#c') IS NOT NULL
DROP TABLE #c
IF OBJECT_ID('tempdb..#h') IS NOT NULL
DROP TABLE #h
IF OBJECT_ID('tempdb..#w') IS NOT NULL
DROP TABLE #w
IF OBJECT_ID('tempdb..#f') IS NOT NULL
DROP TABLE #f
IF OBJECT_ID('tempdb..#dy') IS NOT NULL
DROP TABLE #dy

End