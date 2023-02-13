SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
Create Procedure [fmsplus].[fms_rp_bmp_headcount_rpt]
@P_Start_Date datetime,
@P_End_Date datetime
As
Begin
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED; 

DECLARE @V_Start DATE ;
DECLARE @V_End DATE ;
SET @V_Start = DATEADD(wk,DATEDIFF(wk,0,GETDATE()),0) ; -- starting sunday of this pay week
SET @V_End = DATEADD(wk,DATEDIFF(wk,0,GETDATE()),6) ; -- ending saturday of this pay week
--Droping Temp Tabels 
IF OBJECT_ID('tempdb..#temp') IS NOT NULL
DROP TABLE #temp

select
	sum(nonemp) nonemp
	,sum(unemp) unemp
from
(
SELECT 
	count(distinct paysht.Eor_Employee_Id) nonemp
	, 0 as unemp
--INTO #non_emp
FROM 
	capspay.pr_invoice_group igrp 
INNER JOIN
	capspay.ps_pay_sheet paysht
		ON igrp.Invoice_Group_Id = paysht.Invoice_Group_Id
		AND paysht.is_Deleted = 0
		AND igrp.is_Deleted = 0
		AND igrp.is_error = 0
		AND igrp.is_sent_to_accounting = 1		
inner join 
	capspay.tc_timecard_header hed
		on paysht.pay_sheet_id = hed.pay_sheet_id
		and hed.is_deleted = 0
inner join 
	CapsPay.vw_tc_timecard_gross tcg
		on hed.timecard_header_id = tcg.timecard_header_id
		and tcg.is_deleted = 0
INNER JOIN
	capspay.cl_client cli
		ON igrp.Client_Id = cli.Client_Id
WHERE
	igrp.pay_date BETWEEN (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
	AND 
	tcg.union_id LIKE '%non%' 
	AND 
	cli.client_billing_pool_id = 94
	and 
	cli.am_customer_num not in ('pall01','runw01')

union all
	
SELECT 
	0 as nonemp
	,count(distinct paysht.Eor_Employee_Id) nonemp
--INTO #union_emp
FROM 
	capspay.pr_invoice_group igrp 
INNER JOIN
	capspay.ps_pay_sheet paysht
		ON igrp.Invoice_Group_Id = paysht.Invoice_Group_Id
		AND paysht.is_Deleted = 0
		AND igrp.is_Deleted = 0
		AND igrp.is_error = 0
		AND igrp.is_sent_to_accounting = 1		
inner join 
	capspay.tc_timecard_header hed
		on paysht.pay_sheet_id = hed.pay_sheet_id
		and hed.is_deleted = 0
inner join 
	CapsPay.vw_tc_timecard_gross tcg
		on hed.timecard_header_id = tcg.timecard_header_id
		and tcg.is_deleted = 0
INNER JOIN
	capspay.cl_client cli
		ON igrp.Client_Id = cli.Client_Id
WHERE
	igrp.pay_date BETWEEN (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
	AND 
	tcg.union_id not LIKE '%non%' 
	AND 
	cli.client_billing_pool_id = 94
	and 
	cli.am_customer_num not in ('pall01','runw01')
)zz ;
create table #temp(startdate date, enddate date, rep_name varchar(100))
insert into #temp values( Case when @P_Start_Date is null then @V_Start else @P_Start_Date end ,
					  Case when @P_End_Date is null then @V_End else @P_End_Date end, 'BMP Headcount Report')
select * from #temp

--Droping Temp Tabels 
IF OBJECT_ID('tempdb..#temp') IS NOT NULL
DROP TABLE #temp

End