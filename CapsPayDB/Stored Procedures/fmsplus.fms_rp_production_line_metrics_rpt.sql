SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
Create Procedure [fmsplus].[fms_rp_production_line_metrics_rpt]
@P_Start_Date datetime,
@P_End_Date datetime
As
Begin
-- No Lock
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED; 

-- Declaring start and end date variables
DECLARE @V_Start DATE ;
DECLARE @V_End DATE ;
SET @V_Start = DATEADD(wk, -1, DATEADD(DAY, 1-DATEPART(WEEKDAY, GETDATE()), DATEDIFF(dd, 0, GETDATE()))) ; -- starting sunday of previous week
SET @V_End = DATEADD(wk, 0, DATEADD(DAY, 0-DATEPART(WEEKDAY, GETDATE()), DATEDIFF(dd, 0, GETDATE()))) ; -- ending saturday of previous week

--Droping Temp Tabels 
IF OBJECT_ID('tempdb..#temp') IS NOT NULL
DROP TABLE #temp
IF OBJECT_ID('tempdb..#coor') IS NOT NULL
DROP TABLE #coor
IF OBJECT_ID('tempdb..#gr') IS NOT NULL
DROP TABLE #gr
IF OBJECT_ID('tempdb..#cliuser') IS NOT NULL
DROP TABLE #cliuser

-- Coordinators per Client
select
	zz.client_id
	,concat(suser.First_Name,' ',suser.last_name) coord
into #coor
from
(
select 
	cli.client_id
	,min(coor.coordinator_user_id) cid
from
	capspay.cl_client cli
left join 
	capspay.Cl_Client_Coordinators coor
		on cli.Client_Id = coor.Client_Id
		and coor.Is_Deleted = 0
group by 
	cli.client_id
) zz
left join 
	capspay.Sys_Security_User suser 
		on zz.cid = suser.Security_User_Id
		and suser.Is_Deleted = 0
		and suser.Is_Active = 1	;


-- Total Gross per Batch
select 
	batch_id 
	,sum(union_id) union_id
	,sum(gross) gross
into #gr
from
(
-- TC Gross
select
	hed.batch_id 
	,case when tcg.union_id = 'non' then 0 else 1 end as union_id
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
	capspay.cl_client cli
		on igrp.client_id = cli.client_id
where 
	igrp.Pay_Date between (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
group by 
	hed.batch_id 
	,case when tcg.union_id = 'non' then 0 else 1 end

union all 

-- TC Expense
select
	hed.batch_id 
	,case when axu.union_id = 'non' then 0 else 1 end as union_id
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
	capspay.cl_client cli
		on igrp.client_id = cli.client_id
inner join 
	capspay.ax_union_local axu
		on hed.union_local_id = axu.union_local_id
where 
	igrp.Pay_Date between (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
group by 
	hed.batch_id  
	,case when axu.union_id = 'non' then 0 else 1 end

union all 

-- TC Other Pay
select
	hed.batch_id 
	,case when axu.union_id = 'non' then 0 else 1 end as union_id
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
inner join 
	capspay.ax_union_local axu
		on hed.union_local_id = axu.union_local_id
where 
	igrp.Pay_Date between (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
group by 
	hed.batch_id 
	,case when axu.union_id = 'non' then 0 else 1 end
) zz
group by 
	batch_id	;


-- CapsPay External Client Users
select distinct 
	cli.client_id
	,cli.am_customer_num
	,cli.client_name
into #cliuser
from 
	capspay.sys_security_user suser
inner join
	capspay.sys_security_user_role sur
		on suser.security_user_id = sur.security_user_id
		and suser.is_deleted = 0
		and suser.Is_Active = 1
		and sur.Is_Deleted = 0
inner join 
	capspay.cl_client cli
		on suser.client_id = cli.client_id
where 
	sur.security_role_id in (7,8,16,51,72) 
	and 
	suser.client_id is not null;
-- 7 client user, locked to project
-- 8 client admin, lock to single project
-- 16 venue admin
-- 51 festival user, lock to single project and venue tc
-- 72 client venue admin, venue admin for commercial client


-- Batch Info / Final Query
select 
	case when igrp.eor_id = 1 then 'CAPS' when igrp.eor_id = 3 then 'PAI' else '' end as EOR
	,prod.Product_Line as 'Prod Line'
	,REPLACE(REPLACE(REPLACE(cli.Am_Customer_Num, char(10), ''),char(9),''),',','') as 'Cust #'
	,REPLACE(REPLACE(REPLACE(cli.Client_Name, char(10), ''),char(9),''),',','') as 'Client Name'
	,REPLACE(REPLACE(REPLACE(proj.proj_name, char(10), ''),char(9),''),',','') as 'Project Name'
	,bat.batch_id as 'Batch #'
	,g.gross as 'Total Gross'
	,count(distinct hed.timecard_header_id) as '# TCs'
	,case when g.union_id = 0 then 'N' else 'Y' end as 'Is Union'
	,case when bat.is_etc_batch = 1 then 'Y' else 'N' end as 'Is ETC Batch'
	,case when cli.client_id = cu.client_id then 'Y' else 'N' end as 'Is Ext User'
	,aoff.process_center_name as 'Processing Office'
	,cast(bat.Created_On as date) as 'Batch Create Date'
	,igrp.Pay_Date as 'Batch Invoice Date'
	,datediff(d,cast(bat.created_on as date),igrp.pay_date) as 'Days - Create to Inv'
	,cli.credit_terms as 'Credit Terms'
	,coor.coord as 'Coordinator(s)'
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
		on hed.Batch_Id = bat.Batch_Id
		and bat.is_deleted = 0
inner join 
	capspay.cl_client cli
		on igrp.client_id = cli.client_id
inner join 
	capspay.cl_project proj
		on igrp.project_id = proj.project_id
inner join 
	capspay.ax_product_line prod
		on cli.product_line_id = prod.product_line_id
inner join 
	capspay.ax_office aoff
		on bat.office_id = aoff.office_id
left join 
	#gr g
		on bat.batch_id = g.batch_id
left join 
	#cliuser cu
		on cli.client_id = cu.client_id
left join 
	#coor coor
		on cli.Client_Id = coor.Client_Id
where 
	igrp.Pay_Date between (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
group by 
	case when igrp.eor_id = 1 then 'CAPS' when igrp.eor_id = 3 then 'PAI' else '' end
	,prod.product_line
	,REPLACE(REPLACE(REPLACE(cli.Am_Customer_Num, char(10), ''),char(9),''),',','')
	,REPLACE(REPLACE(REPLACE(cli.Client_Name, char(10), ''),char(9),''),',','')
	,REPLACE(REPLACE(REPLACE(proj.proj_name, char(10), ''),char(9),''),',','')
	,bat.batch_id
	,cast(bat.Created_On as date) 
	,igrp.Pay_Date
	,datediff(d,cast(bat.created_on as date),igrp.pay_date)
	,cli.credit_terms
	,case when bat.is_etc_batch = 1 then 'Y' else 'N' end  
	,aoff.process_center_name
	,case when cli.client_id = cu.client_id then 'Y' else 'N' end  
	,g.gross
	,case when g.union_id = 0 then 'N' else 'Y' end
	,coor.coord
order by 
	prod.Product_Line
	,[Cust #]
	,[Client Name]
	,[Project Name]
	,bat.batch_id

create table #temp(startdate date, enddate date, rep_name varchar(100))
insert into #temp values( Case when @P_Start_Date is null then @V_Start else @P_Start_Date end ,
					  Case when @P_End_Date is null then @V_End else @P_End_Date end, 'Product Line Metrics Report')
select * from #temp

--Droping Temp Tabels 
IF OBJECT_ID('tempdb..#temp') IS NOT NULL
DROP TABLE #temp
IF OBJECT_ID('tempdb..#coor') IS NOT NULL
DROP TABLE #coor
IF OBJECT_ID('tempdb..#gr') IS NOT NULL
DROP TABLE #gr
IF OBJECT_ID('tempdb..#cliuser') IS NOT NULL
DROP TABLE #cliuser

End