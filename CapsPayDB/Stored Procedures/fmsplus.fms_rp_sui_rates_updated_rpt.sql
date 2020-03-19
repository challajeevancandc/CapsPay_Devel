SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [fmsplus].[fms_rp_sui_rates_updated_rpt]
@P_Start_Date datetime,
@P_End_Date datetime
AS
-- No Lock
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED; 

Begin
-- Declaire Variables
DECLARE @V_Start DATE ;
DECLARE @V_End DATE ;
SET @V_Start = DATEADD(wk, -1, DATEADD(DAY, 1-DATEPART(WEEKDAY, GETDATE()), DATEDIFF(dd, 0, GETDATE()))) ;
SET @V_End = DATEADD(wk, 0, DATEADD(DAY, 0-DATEPART(WEEKDAY, GETDATE()), DATEDIFF(dd, 0, GETDATE())));

--Droping Temp Tabels 
IF OBJECT_ID('tempdb..#temp') IS NOT NULL
DROP TABLE #temp

select 
	case when cli.eor_id = 1 then 'CAPS' when cli.eor_id = 3 then 'PAI' else '' end as EOR
	,pl.Product_Line as 'Prod Line'
	,case when cli.Is_Active = 1 then 'Active' else 'Inactive' end as 'Status'
	,cli.Am_Customer_Num as 'Cust #'
	,cli.Client_Name as 'Client Name'
	,clsui.state as 'State'
	,clsui.rate as 'Rate'
	,clsui.Effective_Date as 'Eff Date'
	,clsui.Year
	,clsui.Updated_On as 'Updated On'
	,concat(suser.First_Name,' ',suser.Last_Name) as 'Update By'
from 
	capspay.cl_client_sui clsui
inner join 
	capspay.cl_client cli 
		on clsui.client_id = cli.Client_Id
		and clsui.Is_Deleted = 0
		and cli.Is_Deleted = 0
		--and cli.Is_Active = 1
inner join 
	capspay.ax_product_line pl
		on cli.Product_Line_Id = pl.Product_Line_Id
left join 
	capspay.Sys_Security_User suser
		on clsui.Updated_By = suser.Security_User_Id
where 
	--pl.Product_Line = 'mt'
	clsui.year = 2018
	and 
	clsui.Updated_On between 
		(case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
order by 
	eor
	,Product_Line
	,status
	,cli.Am_Customer_Num
	,cli.Client_Name
	,clsui.state 
	,clsui.rate 
	,clsui.Effective_Date
	,clsui.year	;


create table #temp(startdate date, enddate date, rep_name varchar(100))
insert into #temp values( Case when @P_Start_Date is null then @V_Start else @P_Start_Date end ,
					      Case when @P_End_Date is null then @V_End else @P_End_Date end, 'SUI Rates Updated Report')
select * from #temp;

--Droping Temp Tabels 
IF OBJECT_ID('tempdb..#temp') IS NOT NULL
DROP TABLE #temp
End

