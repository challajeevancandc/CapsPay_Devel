SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
Create Procedure [fmsplus].[fms_rp_ftp_sent_batches_rpt]
@P_Start_Date datetime,
@P_End_Date datetime
As
Begin
-- No Lock
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED; 
-- Run report for current week
DECLARE @V_Start DATE ;
DECLARE @V_End DATE ;
SET @V_Start = DATEADD(day,-5,GETDATE()) ; -- starting sunday of this pay week
SET @V_End = DATEADD(day,1,GETDATE()) ; -- ending saturday of this pay week

--Droping Temp Tabels 
IF OBJECT_ID('tempdb..#temp') IS NOT NULL
DROP TABLE #temp
IF OBJECT_ID('tempdb..#coor') IS NOT NULL
DROP TABLE #coor
IF OBJECT_ID('tempdb..#b') IS NOT NULL
DROP TABLE #b

-- All Coordinators per Client
select distinct
	cli.client_id
	,coord = STUFF((
        select ', ' + suser.First_Name + ' ' + suser.last_name
        from capspay.Cl_Client_Coordinators coor
		INNER JOIN	capspay.Sys_Security_User suser	on coor.coordinator_user_id = suser.security_user_id
        where cli.client_id = coor.client_id and coor.is_deleted = 0 and suser.is_deleted = 0 and suser.is_active = 1
		order by suser.last_name, suser.first_name
        FOR XML PATH(''), TYPE).value('.', 'NVARCHAR(MAX)'), 1, 1, '')
into #coor
from
	capspay.cl_client cli
inner join 
	capspay.Ax_Product_Line prod 
		on cli.Product_Line_Id = prod.Product_Line_Id
where 
	prod.Product_Line in ('ff')	;


-- Timecards per Batch
select
	hed.batch_id 
	,count(distinct hed.Timecard_Header_Id) ctch
into #b
from 
	capspay.tc_timecard_header hed 
group by 
	hed.batch_id	;


-- Final Query
select
	cli.Am_Customer_Num
	,cli.Client_Name
	,proj.Proj_Name
	,ba.Batch_Id
	,ba.Batch_Status
	,isnull(#b.ctch,0) tcs
	,ba.Created_On
	,igrp.pay_date
	,isnull(#coor.coord,'') coord
	,ba.Batch_Description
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
	capspay.pa_batch ba
		on hed.batch_id = ba.batch_id
		and ba.is_deleted = 0
inner join 
	capspay.cl_client cli
		on igrp.client_id = cli.client_id
inner join 
	capspay.cl_project proj
		on igrp.project_id = proj.project_id
inner join 
	capspay.Ax_Product_Line prod 
		on cli.Product_Line_Id = prod.Product_Line_Id
left join 
	#coor 
		on cli.client_id = #coor.client_id
left join
	#b  
		on ba.batch_id = #b.batch_id
where 
	igrp.pay_date between (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
	and 
	prod.Product_Line in ('ff')
	and 
	cli.Am_Customer_Num <> 'TEST01'
	and 
	proj.Proj_Name not like '%test%'
order by 
	cli.Am_Customer_Num
	,cli.Client_Name
	,proj.Proj_Name
	,ba.Batch_Id
	,ba.Batch_Status
	,ba.Created_On
	,igrp.pay_date
	,coord	

create table #temp(startdate date, enddate date, rep_name varchar(100))
insert into #temp values( Case when @P_Start_Date is null then @V_Start else @P_Start_Date end ,
					  Case when @P_End_Date is null then @V_End else @P_End_Date end, 'FTV Sent Batches Report')
select * from #temp

--Droping Temp Tabels 
IF OBJECT_ID('tempdb..#temp') IS NOT NULL
DROP TABLE #temp
IF OBJECT_ID('tempdb..#coor') IS NOT NULL
DROP TABLE #coor
IF OBJECT_ID('tempdb..#b') IS NOT NULL
DROP TABLE #b

End