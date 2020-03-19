SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
Create PROCEDURE [fmsplus].[fms_rp_weekly_invoice_breakout_rpt]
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

-- FEE ONLY
select distinct 
	case when igrp.eor_id = 1 then 'CAPS' when igrp.eor_id = 3 then 'PAI' else '' end as EOR
	,prod.product_line as 'Product Line'
	,igrp.pay_date as 'Pay Date'
	,inv.Invoice_Num as 'Invoice #'
from 
	capspay.pr_invoice inv 
inner join 
	capspay.pa_batch ba
		on inv.invoice_id = ba.invoice_id
		and inv.is_deleted = 0
		and ba.Is_Deleted = 0
inner join 
	capspay.Pr_Invoice_Group igrp
		on inv.invoice_group_id = igrp.invoice_group_id
		and igrp.is_deleted = 0
		and igrp.is_error = 0
		and igrp.is_sent_to_accounting = 1
inner join 
	capspay.cl_client cli
		on igrp.client_id = cli.client_id
inner join 
	capspay.ax_product_line prod
		on cli.product_line_id = prod.product_line_id
where
	ba.created_on between (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
	and
	ba.Batch_Type = 'FeeOnly'	
;

create table #temp(startdate date, enddate date, rep_name varchar(100))
insert into #temp values( Case when @P_Start_Date is null then @V_Start else @P_Start_Date end ,
					      Case when @P_End_Date is null then @V_End else @P_End_Date end, 'Weekly Invoice Breakout Report')
select * from #temp

--Droping Temp Tabels 
IF OBJECT_ID('tempdb..#temp') IS NOT NULL
DROP TABLE #temp

End

