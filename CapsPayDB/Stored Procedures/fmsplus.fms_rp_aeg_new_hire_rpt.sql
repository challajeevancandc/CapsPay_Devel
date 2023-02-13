SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
Create Procedure [fmsplus].[fms_rp_aeg_new_hire_rpt]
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

-- Declaring start and end date variables
DECLARE @V_Start DATE ;
DECLARE @V_End DATE ;
SET @V_Start = DATEADD(wk, 0, DATEADD(DAY, 0-DATEPART(WEEKDAY,getdate()), DATEDIFF(dd, 0,getdate()))) ; -- Saturday of last week
SET @V_End = DATEADD(wk,DATEDIFF(wk,0,getdate()),4)  ; -- Friday of this week


select 
	emas.Last_Name as 'LAST NAME'
	,emas.First_Name as 'FIRST NAME'
	,'' as EMPLID
	,concat(left(emas.ssn,3),'-',substring(emas.ssn,4,2),'-',right(emas.ssn,4)) SSN
	,convert(varchar,min(tcg.Work_Start_Date),101) 'LAST HIRE DATE'
	,'AEG Presents, LLC' as 'LEGAL COMPANY NAME'
	,'95-4846439' AS FEIN
	,eadd.State as 'RESIDENT STATE'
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
	cli.Client_Parent_Id = 8447
group by 
	emas.Last_Name 
	,emas.First_Name 
	,concat(left(emas.ssn,3),'-',substring(emas.ssn,4,2),'-',right(emas.ssn,4)) 
	,eadd.State 
having 
	min(tcg.work_start_date) between (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
order by
	emas.Last_Name
	,emas.First_Name
	,SSN	;

create table #temp(startdate date, enddate date, rep_name varchar(100))
insert into #temp values( Case when @P_Start_Date is null then @V_Start else @P_Start_Date end ,
					  Case when @P_End_Date is null then @V_End else @P_End_Date end, 'AEG New Hire Report')
select * from #temp

--Droping Temp Tabels 
IF OBJECT_ID('tempdb..#temp') IS NOT NULL
DROP TABLE #temp
End