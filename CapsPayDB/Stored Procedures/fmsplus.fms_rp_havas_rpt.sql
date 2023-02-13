
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE Procedure [fmsplus].[fms_rp_havas_rpt]
@P_Start_Date datetime,
@P_End_Date datetime,
@P_Client Varchar(100)
As
Begin
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED; 

-- Declaring start and end date variables
DECLARE @V_Start DATE ;
DECLARE @V_End DATE ;
DECLARE @V_Client varchar(10)
SET @V_Start = DATEADD(MONTH, DATEDIFF(MONTH, 0, GETDATE())-1, 0) ;
SET @V_End = DATEADD(MONTH, DATEDIFF(MONTH, -1, GETDATE())-1, -1) ;
SET @V_Client = 'EURO01'

--Droping Temp Tabels 
IF OBJECT_ID('tempdb..#temp') IS NOT NULL
DROP TABLE #temp
IF OBJECT_ID('tempdb..#temp1') IS NOT NULL
DROP TABLE #temp1
IF OBJECT_ID('tempdb..#zz') IS NOT NULL
DROP TABLE #zz
IF OBJECT_ID('tempdb..#zzz') IS NOT NULL
DROP TABLE #zzz
IF OBJECT_ID('tempdb..#yy') IS NOT NULL
DROP TABLE #yy
IF OBJECT_ID('tempdb..#d') IS NOT NULL
DROP TABLE #d
IF OBJECT_ID('tempdb..#r') IS NOT NULL
DROP TABLE #r
------ Days Worked Queries ------

select distinct
	paysht.Eor_Employee_Id
	,inv.Invoice_Num
	,tcg.Schedule_Occupation_Id
	--,d = STUFF((
 	--  select distinct ', ' + convert(varchar,tg.work_start_date,101) 
 	--  		from  CapsPay.vw_tc_timecard_gross tg
	--	INNER JOIN	 capspay.tc_timecard_header h on tg.Timecard_Header_Id = h.Timecard_Header_Id
	--		and tg.Is_Deleted = 0 and h.Is_Deleted = 0
	--	inner join  capspay.ps_pay_sheet ps on h.Pay_Sheet_Id = ps.Pay_Sheet_Id
	--		and ps.Is_Deleted = 0
	--	inner join  capspay.Pr_Invoice iv on ps.Invoice_Group_Id = iv.Invoice_Group_Id
	--		and iv.Is_Deleted = 0
 --       where iv.Invoice_Num = inv.Invoice_Num
	--		and ps.Eor_Employee_Id = paysht.Eor_Employee_Id
	--		and tg.Schedule_Occupation_Id = tcg.Schedule_Occupation_Id
	--	order by ', ' + convert(varchar,tg.work_start_date,101)
 --       FOR XML PATH(''), TYPE).value('.', 'NVARCHAR(MAX)'), 1, 1, '')
,d=null
into #zzZ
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
	 capspay.Pr_Invoice inv
		on igrp.Invoice_Group_Id = inv.Invoice_Group_Id
		and inv.Is_Deleted = 0
inner join 
	 capspay.tc_timecard_header hed	
		on paysht.pay_sheet_id = hed.pay_sheet_id 
		and hed.Is_Deleted = 0
inner join
	 CapsPay.vw_tc_timecard_gross tcg
		on hed.timecard_header_id = tcg.timecard_header_id 
		and tcg.Is_Deleted = 0
inner join 
	 capspay.Cl_Client cli
		on igrp.Client_Id = cli.Client_Id
where 
	tcg.Work_Start_Date = tcg.Work_End_Date
	and 
	igrp.Pay_Date between (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
	and 
	cli.Am_Customer_Num = (Case when @P_Client is null then @V_Client else @P_Client end) 
group by 
	paysht.Eor_Employee_Id
	,inv.Invoice_Num
	,tcg.Schedule_Occupation_Id

union all 

select distinct
	paysht.Eor_Employee_Id
	,inv.Invoice_Num
	,tcg.Schedule_Occupation_Id
	,concat(convert(varchar,tcg.work_start_date,101),' - ', convert(varchar,tcg.work_end_date,101)) d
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
	 capspay.Pr_Invoice inv
		on igrp.Invoice_Group_Id = inv.Invoice_Group_Id
		and inv.Is_Deleted = 0
inner join 
	 capspay.tc_timecard_header hed	
		on paysht.pay_sheet_id = hed.pay_sheet_id 
		and hed.Is_Deleted = 0
inner join
	 CapsPay.vw_tc_timecard_gross tcg
		on hed.timecard_header_id = tcg.timecard_header_id 
		and tcg.Is_Deleted = 0
inner join 
	 capspay.Cl_Client cli
		on igrp.Client_Id = cli.Client_Id
where 
	tcg.Work_Start_Date <> tcg.Work_End_Date
	and 
	igrp.Pay_Date between (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
	and 
	cli.Am_Customer_Num = (Case when @P_Client is null then @V_Client else @P_Client end) 
order by 
	paysht.Eor_Employee_Id
	,inv.Invoice_Num
	,tcg.Schedule_Occupation_Id	;


select distinct
	ps.Eor_Employee_Id
	,iv.Invoice_Num
	,tg.Schedule_Occupation_Id
	,tg.work_start_date into #tt
        from  CapsPay.vw_tc_timecard_gross tg
		INNER JOIN	 capspay.tc_timecard_header h on tg.Timecard_Header_Id = h.Timecard_Header_Id
			and tg.Is_Deleted = 0 and h.Is_Deleted = 0
		inner join  capspay.ps_pay_sheet ps on h.Pay_Sheet_Id = ps.Pay_Sheet_Id
			and ps.Is_Deleted = 0
		inner join  capspay.Pr_Invoice iv on ps.Invoice_Group_Id = iv.Invoice_Group_Id
			and iv.Is_Deleted = 0
		Inner join #zzz z on  ps.Eor_Employee_Id=z.Eor_Employee_Id
							and iv.Invoice_Num=z.Invoice_Num
							and tg.Schedule_Occupation_Id = z.Schedule_Occupation_Id



	select Eor_Employee_Id
	,Invoice_Num
	,Schedule_Occupation_Id, 
stuff((select distinct ', ' + convert(varchar,work_start_date,101)
 from #tt tt where tt.Eor_Employee_Id=ttt.Eor_Employee_Id 
					and tt.Invoice_Num=ttt.Invoice_Num
					and tt.Schedule_Occupation_Id=ttt.Schedule_Occupation_Id
 for xml path('')), 1,1,'') as d
 into #zz from  #tt ttt

select distinct
	paysht.Eor_Employee_Id
	,inv.Invoice_Num
	,tcg.Schedule_Occupation_Id
	--,d = STUFF((
 --       select distinct ',' + zz.d 
 --       from #zz zz
 --       where zz.eor_employee_id = paysht.eor_employee_id
	--		and zz.Invoice_Num = inv.Invoice_Num
	--		and zz.Schedule_Occupation_Id = tcg.Schedule_Occupation_Id
	--	order by ',' + zz.d
 --       FOR XML PATH(''), TYPE).value('.', 'NVARCHAR(MAX)'), 1, 1, '')
,d=null
into #yy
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
	 capspay.Pr_Invoice inv
		on igrp.Invoice_Group_Id = inv.Invoice_Group_Id
		and inv.Is_Deleted = 0
inner join 
	 capspay.tc_timecard_header hed	
		on paysht.pay_sheet_id = hed.pay_sheet_id 
		and hed.Is_Deleted = 0
inner join
	 CapsPay.vw_tc_timecard_gross tcg
		on hed.timecard_header_id = tcg.timecard_header_id 
		and tcg.Is_Deleted = 0
inner join #tt t on 	paysht.Eor_Employee_Id=t.Eor_Employee_Id
	and inv.Invoice_Num=t.Invoice_Num
	and tcg.Schedule_Occupation_Id=t.Schedule_Occupation_Id
group by 
	paysht.Eor_Employee_Id
	,inv.Invoice_Num
	,tcg.Schedule_Occupation_Id
order by 
	paysht.Eor_Employee_Id
	,inv.Invoice_Num
	,tcg.Schedule_Occupation_Id	;


	--select distinct 
	--zz.Eor_Employee_Id
	--,zz.Invoice_Num
	--,zz.Schedule_Occupation_Id
	--,d into #temp1 
 --       from #zz zz
	--	join capspay.ps_pay_sheet paysht on zz.eor_employee_id = paysht.eor_employee_id
 --       join capspay.Pr_Invoice inv on zz.Invoice_Num = inv.Invoice_Num
	--	join CapsPay.vw_tc_timecard_gross tcg on  zz.Schedule_Occupation_Id = tcg.Schedule_Occupation_Id
--where zz.eor_employee_id = paysht.eor_employee_id
--			and zz.Invoice_Num = inv.Invoice_Num
--			and zz.Schedule_Occupation_Id = tcg.Schedule_Occupation_Id
--		order by ',' + zz.d
--        FOR XML PATH(''), TYPE).value('.', 'NVARCHAR(MAX)'), 1, 1, '')
--select * from #temp1

select yy.eor_employee_id, yy.Invoice_Num,yy.Schedule_Occupation_Id, 
temp.d, REPLACE(temp.d, '2018-,', '') as dy
into #d
from #yy yy
inner join #zz temp on yy.eor_employee_id=temp.eor_employee_id
	and yy.Invoice_Num=temp.Invoice_Num and yy.Schedule_Occupation_Id=temp.Schedule_Occupation_Id
where temp.d is not null	;


------ End Days Worked Queries ------

-- Rate
select
	paysht.eor_employee_id 
	,igrp.invoice_group_id
	,igrp.project_id
	,tcg.schedule_occupation_id
	,max(tcg.G_Calc_Pay_Rate) rate
into #r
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
	 capspay.pr_pay_type pty
		on tcg.pay_type_id = pty.pay_type_id
inner join 
	 capspay.cl_client cli
		on igrp.client_id = cli.client_id
where 
	igrp.pay_date between (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
	and 
	cli.am_customer_num = (Case when @P_Client is null then @V_Client else @P_Client end) 
	and 
	(pty.Is_Regular_Pay = 1
	or
	pty.Is_Other_Pay = 1)
	and 
	pty.is_worked_hours = 1
group by 
	paysht.eor_employee_id 
	,igrp.invoice_group_id
	,igrp.project_id
	,tcg.schedule_occupation_id	;


-- Final Query (hours, wages)
--insert into dbo.havas_monthly

select 
	emas.Last_Name
	,emas.First_Name
	,concat('xxx-xx-',right(emas.ssn ,4)) SSN
	,occ.Description as Title
	,proj.Proj_Name
	,d.dy as Work_Dates
	,sum(hr) Hours_Worked
	,r.Rate 
	,sum(gross) Wages
	,inv.Invoice_Num
	,getdate() as Report_Date
from
(
select
	paysht.eor_employee_id 
	,igrp.invoice_group_id
	,igrp.project_id
	,tcg.schedule_occupation_id
	,sum(case when sch.is_exempt_ind = 1 then tcg.g_hours*8 else tcg.g_hours end) hr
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
	 capspay.hg_schedule_occupation occ 
		on tcg.schedule_occupation_id = occ.schedule_occupation_id
inner join 
	 capspay.hg_schedule sch 
		on occ.schedule_id = sch.schedule_id	
inner join 
	 capspay.cl_client cli
		on igrp.client_id = cli.client_id
where 
	igrp.pay_date between (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
	and 
	cli.am_customer_num = (Case when @P_Client is null then @V_Client else @P_Client end) 
group by 
	paysht.eor_employee_id 
	,igrp.invoice_group_id
	,igrp.project_id
	,tcg.schedule_occupation_id

union all 

select
	paysht.eor_employee_id 
	,igrp.invoice_group_id
	,igrp.project_id
	,tce.schedule_occupation_id
	,0 as hr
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
inner join 
	 capspay.cl_client cli
		on igrp.client_id = cli.client_id
where 
	igrp.pay_date between (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
	and 
	cli.am_customer_num = (Case when @P_Client is null then @V_Client else @P_Client end) 
group by 
	paysht.eor_employee_id 
	,igrp.invoice_group_id
	,igrp.project_id
	,tce.schedule_occupation_id

union all 

select
	paysht.eor_employee_id 
	,igrp.invoice_group_id
	,igrp.project_id
	,tco.schedule_occupation_id
	,0 as hr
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
	 capspay.cl_client cli
		on igrp.client_id = cli.client_id
where 
	igrp.pay_date between (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
	and 
	cli.am_customer_num = (Case when @P_Client is null then @V_Client else @P_Client end) 
group by 
	paysht.eor_employee_id 
	,igrp.invoice_group_id
	,igrp.project_id
	,tco.schedule_occupation_id
) xx
inner join
	 capspay.eo_eor_employee emp
		on xx.eor_employee_id = emp.eor_employee_id 
inner join 
	 capspay.eo_eor_employee_master emas
		on emp.eor_employee_master_id = emas.eor_employee_master_id
inner join 
	 capspay.cl_project proj
		on xx.project_id = proj.project_id
inner join
	 capspay.hg_schedule_occupation occ 
		on xx.schedule_occupation_id = occ.schedule_occupation_id
inner join 
	 capspay.Pr_Invoice inv
		on xx.Invoice_Group_Id = inv.Invoice_Group_Id
left join 
	#r r
		on xx.Eor_Employee_Id = r.Eor_Employee_Id
		and xx.Invoice_Group_Id = r.Invoice_Group_Id
		and xx.Project_Id = r.Project_Id
		and xx.Schedule_Occupation_Id = r.Schedule_Occupation_Id
left join 
	#d d
		on xx.Eor_Employee_Id = d.Eor_Employee_Id
		and inv.Invoice_Num = d.Invoice_Num
		and xx.Schedule_Occupation_Id = d.Schedule_Occupation_Id
group by 
	emas.Last_Name
	,emas.First_Name
	,concat('xxx-xx-',right(emas.ssn ,4)) 
	,occ.Description
	,proj.Proj_Name
	,d.dy
	,r.Rate 
	,inv.Invoice_Num
order by
	emas.Last_Name
	,emas.First_Name
	,SSN
	,proj.Proj_Name
	,inv.Invoice_Num	;



create table #temp(startdate date, enddate date, clientname varchar(100), rep_name varchar(100))
insert into #temp values(Case when @P_Start_Date is null then @V_Start else @P_Start_Date end ,
						 Case when @P_End_Date is null then @V_End else @P_End_Date end, 
						 Case when @P_Client is null then @V_Client else @P_Client end,
						 'HAvas Report')
select * from #temp

--Droping Temp Tabels 
IF OBJECT_ID('tempdb..#temp') IS NOT NULL
DROP TABLE #temp
IF OBJECT_ID('tempdb..#temp') IS NOT NULL
DROP TABLE #temp1
IF OBJECT_ID('tempdb..#zz') IS NOT NULL
DROP TABLE #zz
IF OBJECT_ID('tempdb..#zzz') IS NOT NULL
DROP TABLE #zzZ
IF OBJECT_ID('tempdb..#yy') IS NOT NULL
DROP TABLE #yy
IF OBJECT_ID('tempdb..#d') IS NOT NULL
DROP TABLE #d
IF OBJECT_ID('tempdb..#r') IS NOT NULL
DROP TABLE #r

End