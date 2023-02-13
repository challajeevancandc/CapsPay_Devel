SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
Create Procedure [fmsplus].[fms_rp_bmp_vacation_rpt]
@P_Start_Date datetime,
@P_End_Date datetime
As
Begin
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED; 

-- DO NOT INCLUDE BCON01

DECLARE @V_Start DATE ;
DECLARE @V_End DATE ;
SET @V_Start = DATEADD(wk,DATEDIFF(wk,7,GETDATE()),0) ; -- starting sunday of last week
SET @V_End = DATEADD(wk,DATEDIFF(wk,7,GETDATE()),6) ; -- ending saturday of last week

--Droping Temp Tabels 
IF OBJECT_ID('tempdb..#temp') IS NOT NULL
DROP TABLE #temp

SELECT
	paysht.SSN
	,paysht.last_name
	,paysht.first_name
	,igrp.pay_date
	,paysht.check_number
	,tcg.g_gross
	,tcg.g_hours
	,tcg.work_start_date
	,tcg.work_end_date
	,payty.description
	,cli.am_customer_num
	,cli.Client_Name
FROM
	capspay.pr_invoice_group igrp
INNER JOIN
	capspay.ps_pay_sheet paysht 
		ON igrp.Invoice_Group_Id = paysht.Invoice_Group_Id
		AND paysht.is_deleted = 0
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
	capspay.pr_pay_type payty
		ON tcg.pay_type_id = payty.pay_type_id
INNER JOIN
	capspay.cl_client cli 
		ON igrp.client_id = cli.client_id
WHERE
	cli.Client_Billing_Pool_Id = 94
	and 
	cli.am_customer_num != 'BCON01' 
	AND 
	payty.description LIKE '%vacation%'
	AND 
	tcg.work_start_date BETWEEN (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
	AND 
	tcg.work_end_date BETWEEN (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
ORDER BY
	paysht.last_name
	,paysht.first_name
	,igrp.pay_date
	,paysht.check_number
	
create table #temp(startdate date, enddate date, rep_name varchar(100))
insert into #temp values( Case when @P_Start_Date is null then @V_Start else @P_Start_Date end ,
					  Case when @P_End_Date is null then @V_End else @P_End_Date end, 'BMP Vacation Report')
select * from #temp

--Droping Temp Tabels 
IF OBJECT_ID('tempdb..#temp') IS NOT NULL
DROP TABLE #temp

End