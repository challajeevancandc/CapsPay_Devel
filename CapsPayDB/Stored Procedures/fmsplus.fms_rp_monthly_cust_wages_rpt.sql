SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
Create Procedure [fmsplus].[fms_rp_monthly_cust_wages_rpt]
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
DROP TABLE #co
IF OBJECT_ID('tempdb..#temp') IS NOT NULL
DROP TABLE #co

-- Coord (STUFFED)
select distinct
	cli.client_id
	,coord = STUFF((
		SELECT ', ' + concat(suser.first_name,' ',suser.last_name)
		FROM capspay.sys_security_user suser
		INNER JOIN	capspay.cl_client_coordinators ccord	on ccord.coordinator_user_id = suser.security_user_id
		WHERE suser.Is_Active = 1 and suser.Is_Deleted = 0 and ccord.Is_Deleted = 0 and ccord.Client_Id = cli.Client_Id
		order by concat(suser.first_name,' ',suser.last_name)
		FOR XML PATH(''), TYPE).value('.', 'NVARCHAR(MAX)'), 1, 1, '')
into #co
from
	capspay.cl_client cli
where 
	cli.is_active = 1 ;


-- Final Query
SELECT 
	datename(m,DATEADD(MONTH, DATEDIFF(MONTH, 0, GETDATE())-1, 0)) Month_Name
	,pl.Product_Line as Prod_Line
	,cli.Client_Name
	,cli.Am_Customer_Num as Cust_Num
	,isnull(co.coord,'') as Coordinators
	,axo.Office_Abrev as Office 
	,sum(zz.t) Taxable_Wages
	,sum(zz.nt) Nontax_Wages
from
(
select
	igrp.Client_Id
	,igrp.Office_Id
	,sum(case when pty.Is_Taxable = 1 then tcg.G_Gross else 0 end) t
	,sum(case when pty.Is_Taxable = 0 then tcg.G_Gross else 0 end) nt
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
where 
	igrp.Pay_Date between (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
group by 
	igrp.Client_Id
	,igrp.Office_Id

union all 

select
	igrp.Client_Id
	,igrp.Office_Id
	,sum(case when pty.Is_Taxable = 1 then tce.expense_amount else 0 end) t
	,sum(case when pty.Is_Taxable = 0 then tce.expense_amount else 0 end) nt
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
	capspay.pr_pay_type pty
		on tce.pay_type_id = pty.pay_type_id
where 
	igrp.Pay_Date between (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
group by 
	igrp.Client_Id
	,igrp.Office_Id 

union all 

select
	igrp.Client_Id
	,igrp.Office_Id
	,sum(case when pty.Is_Taxable = 1 then tco.Other_Pay_total_gross else 0 end) t
	,sum(case when pty.Is_Taxable = 0 then tco.Other_Pay_total_gross else 0 end) nt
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
	capspay.pr_pay_type pty
		on tco.pay_type_id = pty.pay_type_id
where 
	igrp.Pay_Date between (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
group by 
	igrp.Client_Id
	,igrp.Office_Id 
) zz
inner join 
	capspay.Cl_Client cli
		on zz.Client_Id = cli.Client_Id
inner join 
	capspay.Ax_Product_Line pl
		on cli.Product_Line_Id = pl.Product_Line_Id
inner join 
	capspay.Ax_Office axo
		on zz.Office_Id = axo.Office_Id
left join 
	#co co
		on zz.Client_Id = co.Client_Id
group by 
	pl.Product_Line 
	,cli.Client_Name
	,cli.Am_Customer_Num 
	,isnull(co.coord ,'')
	,axo.Office_Abrev
order by 
	Month_Name
	,Prod_Line
	,cli.Client_Name
	,Cust_Num
	,Coordinators
	,Office  ;

create table #temp(startdate date, enddate date, rep_name varchar(100))
insert into #temp values( Case when @P_Start_Date is null then @V_Start else @P_Start_Date end ,
					  Case when @P_End_Date is null then @V_End else @P_End_Date end, 'Monthly Cust Wages Report')
select * from #temp

--Droping Temp Tabels 
IF OBJECT_ID('tempdb..#temp') IS NOT NULL
DROP TABLE #temp
IF OBJECT_ID('tempdb..#co') IS NOT NULL
DROP TABLE #co

End