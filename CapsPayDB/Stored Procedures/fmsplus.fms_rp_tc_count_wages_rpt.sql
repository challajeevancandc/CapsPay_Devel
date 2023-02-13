SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
Create Procedure [fmsplus].[fms_rp_tc_count_wages_rpt]
As
Begin
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED; 

--Droping Temp Tabels 
IF OBJECT_ID('tempdb..#temp') IS NOT NULL
DROP TABLE #n
IF OBJECT_ID('tempdb..#nye') IS NOT NULL
DROP TABLE #u

-- NonUnion Proj Count
select
	zz.Client_Id
	,count(zz.Project_Id) non
into #n
from
(
select 
	igrp.client_id
	,igrp.project_id
	,sum(case when axu.Union_Id = 'non' then 0 else 1 end) stat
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
	capspay.Ax_Union_Local axu
		on hed.union_local_id = axu.union_local_id
where
	year(igrp.pay_date) = 2019
group by 
	igrp.client_id
	,igrp.project_id
) zz
where 
	zz.stat = 0
group by
	zz.Client_Id	;


-- Union Proj Count
select
	zz.Client_Id
	,count(zz.Project_Id) non
into #u
from
(
select 
	igrp.client_id
	,igrp.project_id
	,sum(case when axu.Union_Id = 'non' then 0 else 1 end) stat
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
	capspay.Ax_Union_Local axu
		on hed.union_local_id = axu.union_local_id
where
	year(igrp.pay_date) = 2019
group by 
	igrp.client_id
	,igrp.project_id
) zz
where 
	zz.stat <> 0
group by
	zz.Client_Id	;


-- TC Count and Wages
select 
	eor.Corp_Code as EOR
	,pl.Product_Line
	,cli.Am_Customer_Num as Cust_Num
	,cli.Client_Name
	,count(distinct zz.project_id) Total_Proj_Count
	,(isnull(n.non,0)+isnull(u.non,0)) Total
	,isnull(n.non,0) as NU_Proj_Count
	,isnull(u.non,0) as Union_Proj_Count
	,count(distinct zz.timecard_header_id) TC_Count_2019 
	,sum(zz.gross) Total_Wages_2019
from
(
select
	igrp.Client_Id
	,igrp.Project_Id
	,hed.Timecard_Header_Id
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
where 
	year(igrp.pay_date) = 2019
group by 
	igrp.Client_Id
	,igrp.Project_Id
	,hed.Timecard_Header_Id

union all 

select
	igrp.Client_Id
	,igrp.Project_Id
	,hed.Timecard_Header_Id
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
	year(igrp.pay_date) = 2019
group by 
	igrp.Client_Id
	,igrp.Project_Id
	,hed.Timecard_Header_Id

union all 

select
	igrp.Client_Id
	,igrp.Project_Id
	,hed.Timecard_Header_Id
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
where 
	year(igrp.pay_date) = 2019
group by 
	igrp.Client_Id
	,igrp.Project_Id
	,hed.Timecard_Header_Id
) zz
inner join 
	capspay.Cl_Client cli
		on zz.Client_Id = cli.Client_Id
inner join 
	capspay.Aa_Eor eor
		on cli.Eor_Id = eor.Eor_Id
inner join 
	capspay.Ax_Product_Line pl
		on cli.Product_Line_Id = pl.Product_Line_Id
left join 
	#n n
		on zz.Client_Id = n.Client_Id
left join 
	#u u
		on zz.Client_Id = u.Client_Id
group by 
	eor.Corp_Code
	,pl.Product_Line
	,cli.Am_Customer_Num
	,cli.Client_Name
	,isnull(n.non,0)
	,isnull(u.non,0)
order by 
	eor.Corp_Code
	,pl.Product_Line
	,cli.Am_Customer_Num
	,cli.Client_Name	;

--Droping Temp Tabels 
IF OBJECT_ID('tempdb..#temp') IS NOT NULL
DROP TABLE #n
IF OBJECT_ID('tempdb..#nye') IS NOT NULL
DROP TABLE #u


end