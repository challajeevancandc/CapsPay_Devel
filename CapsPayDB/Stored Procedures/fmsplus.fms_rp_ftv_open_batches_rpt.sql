SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
Create Procedure [fmsplus].[fms_rp_ftv_open_batches_rpt]
@P_Date datetime
As
Begin
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED; 
DECLARE @V_Date DATE ;
SET @V_Date = dateadd(day,-30,getdate()) ;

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
        FOR XML PATH(''), TYPE).value('.', 'NVARCHAR(MAX)'), 1, 1, '')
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
	,isnull(#coor.coord,'') coord
	,ba.batch_description
from 
	capspay.pa_batch ba
inner join 
	capspay.cl_project proj 
		on ba.Project_Id = proj.Project_Id
		and ba.is_deleted = 0
		and proj.is_deleted = 0
inner join 
	capspay.cl_client cli 
		on proj.Client_Id = cli.Client_Id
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
	ba.created_on >= case when @P_Date is null then @V_Date else @P_Date end
	and
	ba.batch_status = 'open'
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
	,coord	;

Create table #temp(Date datetime, rep_name varchar(100))
insert into #temp values(case when @P_Date is null then @V_Date else @P_Date end, 'FTV Open Batches report')
select * from #temp

--Droping Temp Tabels 
IF OBJECT_ID('tempdb..#temp') IS NOT NULL
DROP TABLE #temp
IF OBJECT_ID('tempdb..#coor') IS NOT NULL
DROP TABLE #coor
IF OBJECT_ID('tempdb..#b') IS NOT NULL
DROP TABLE #b

End