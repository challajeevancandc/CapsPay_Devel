SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
Create Procedure [fmsplus].[fms_rp_wage_count_rpt]
@P_Start_Date datetime,
@P_End_Date datetime
As
Begin
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED; 

DECLARE @V_Start DATE ;
DECLARE @V_End DATE ;
SET @V_Start = DATEADD(MONTH, DATEDIFF(MONTH, 0, GETDATE())-1, 0) ; -- first of previous month 
SET @V_End = DATEADD(MONTH, DATEDIFF(MONTH, -1, GETDATE())-1, -1) ; -- end of previous month 

--Droping Temp Tabels 
IF OBJECT_ID('tempdb..#temp') IS NOT NULL
DROP TABLE #temp

select 
	loc.country as 'Country'
	,loc.loc_state as 'Work State'
	,sum(gr) as 'Gross Wages'
	,count(distinct zz.eor_employee_id) as 'Count of Employees'
	,case when loc.country <> 'US' then loc.loc_name else '' end as 'Foreign Location Name'
from
(
select
	tcg.location_id
	,paysht.eor_employee_id 
	,sum(tcg.g_gross) gr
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
	igrp.pay_date between (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
group by 
	tcg.location_id
	,paysht.eor_employee_id

union all 

select
	hed.location_id
	,paysht.eor_employee_id
	,sum(tce.expense_amount) gr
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
where 
	igrp.pay_date between (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
group by 
	hed.location_id
	,paysht.eor_employee_id 

union all 

select
	hed.location_id
	,paysht.eor_employee_id 
	,sum(tco.Other_Pay_total_gross) gr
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
where 
	igrp.pay_date between (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
group by 
	hed.location_id
	,paysht.eor_employee_id 
) zz
inner join 
	capspay.su_location loc
		on zz.location_id = loc.location_id
		--and loc.country = 'US'
group by 
	loc.country
	,loc.loc_state
	,case when loc.country <> 'US' then loc.loc_name else '' end 
order by 
	loc.country
	,loc.loc_state
	,[foreign location name]

create table #temp(startdate date, enddate date, rep_name varchar(100))
insert into #temp values( Case when @P_Start_Date is null then @V_Start else @P_Start_Date end ,
					  Case when @P_End_Date is null then @V_End else @P_End_Date end, 'Wage Count Monthly Report')
select * from #temp

--Droping Temp Tabels 
IF OBJECT_ID('tempdb..#temp') IS NOT NULL
DROP TABLE #temp

End