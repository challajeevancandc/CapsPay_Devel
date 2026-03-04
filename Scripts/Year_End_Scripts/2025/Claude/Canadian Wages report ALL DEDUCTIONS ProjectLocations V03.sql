
SET NOCOUNT ON;
SET TRAN ISOLATION LEVEL READ UNCOMMITTED;

-- Declaring start and end date variables
DECLARE @start_date DATE ;
DECLARE @end_date DATE ;

declare @payyear INT = 2025
declare @d INT

set @d = DAY(getdate())
--Tax1

--IF(@d = 1)
--BEGIN
--	SET @start_date = DATEADD(MONTH, DATEDIFF(MONTH, 0, GETDATE())-1, 21) ; -- 22nd day of previous month
--	SET @end_date = DATEADD(MONTH, DATEDIFF(MONTH, -1, GETDATE())-1, -1) ; -- last day of previous month
--END
--ELSE IF (@d=8)
--BEGIN
----Tax8
--SET @start_date = DATEADD(MONTH, DATEDIFF(MONTH, 0, GETDATE()), 0) ; -- 1st day of current month
--SET @end_date = DATEADD(MONTH, DATEDIFF(MONTH, 0, GETDATE()), 6) ; -- 7th day of current month
--END
--ELSE IF (@d = 16)
--BEGIN
----Tax16
--SET @start_date = DATEADD(MONTH, DATEDIFF(MONTH, 0, GETDATE()), 7) ; -- 1st day of current month
--SET @end_date = DATEADD(MONTH, DATEDIFF(MONTH, 0, GETDATE()), 14) ; -- 7th day of current month
--END
--ELSE IF (@d = 22)
--BEGIN
----Tax22
--SET @start_date = DATEADD(MONTH, DATEDIFF(MONTH, 0, GETDATE()), 15) ; -- 1st day of current month
--SET @end_date = DATEADD(MONTH, DATEDIFF(MONTH, 0, GETDATE()), 20) ; -- 7th day of current month
--END
----ELSE
----BEGIN
----	SET @start_date = @Fromdate
----	SET @end_date = @Todate
----END


set @start_date = '2025-01-01'
set @end_date   = '2025-12-31'

drop table if exists #Abc

;with pempmadd
as
(
	select eor_employee_id,row_number() over(partition by eor_employee_id Order by created_on desc)rk
	,addr_line_1,addr_line_2,city,state,zip,country
	from CapsPay.Eo_Eor_Employee_address
	where is_deleted=0 and addr_type='P'
	and is_latest=1
)
select 
	'Canadian gross' Type
	,eor.Corp_Code as 'EOR'
	,emas.Last_Name as 'Last Name'
	,emas.First_Name as 'First Name'
	,emas.SSN
	,paysht.Pay_Date as 'Pay Date'
	,paysht.Check_Number as 'Check Number'
	,inv.Invoice_Num as 'Invoice #'
	,cli.Am_Customer_Num as 'Client ID'
	,cli.Client_Name as 'Client Name'
	,'Canadian Gross' tax_type_description
	,sum(gross) as 'Canadian Gross'
	,Work_State
	,Loc_Code
	,zz.Corp_Name
	,zz.Fed_Id
	,pempmadd.Addr_Line_1
	,pempmadd.Addr_Line_2
	,pempmadd.City
	,pempmadd.State
	,pempmadd.Zip
	,pempmadd.Country
	,1 orderby
	,emp.Eor_Employee_Id
	,cli.Client_Id Client_Id1
	,0 AS Tax_Type_Id
	--,isnull(d.tax_type_description,'') as 'Deduction Description'
	--,isnull(d.tax_type_description,'') as 'Deduction Code'
	--,isnull(d.camt,0) as 'Deduction Amount'
into #ABC
from
(
select
	paysht.eor_employee_id 
	,cl.client_id
	,paysht.Pay_Sheet_Id	
	,tcg.Work_State
	--,prloc.Country Loc_Code_country
	,loc.Loc_Code
	,corp.Corp_Name
	,corp.Fed_Id
	,igrp.Eor_Id
	,sum(tcg.g_gross) gross
from 
	capspay.pr_invoice_group igrp 
inner join 
	capspay.ps_pay_sheet paysht
		on igrp.invoice_group_id = paysht.invoice_group_id
		and igrp.Is_Deleted = 0
		--and igrp.Is_Error = 0
		and igrp.Is_Sent_To_Accounting = 1
		and paysht.Is_Deleted = 0
inner join capspay.tc_timecard_header hed on paysht.pay_sheet_id = hed.pay_sheet_id and hed.Is_Deleted = 0
inner join capspay.tc_timecard_gross tcg on hed.timecard_header_id = tcg.timecard_header_id and tcg.Is_Deleted = 0
join CapsPay.Cl_Project_Location prloc on prloc.Project_Location_Id = tcg.Project_Location_Id
inner join capspay.su_location loc on prloc.Location_Id = loc.Location_Id
join capspay.pa_batch pb on pb.batch_id = hed.batch_id and pb.is_deleted=0
join capspay.cl_project pr  on pr.project_id = pb.projecT_id
join capspay.cl_client cl on cl.client_id = pr.client_id
left join capspay.eo_eor_loan_out_corp corp on corp.eor_loan_out_corp_id = paysht.eor_loan_out_corp_id
--left join capspay.eo_eor_employee_address empadd on empadd.eor_employee_address_id = paysht.Eor_Employee_Address_Res_Id
where 
--select * from capspay.cl_project_location where country='CA'
	--cl.am_customer_num= @client and 
	paysht.pay_date between @start_date and @end_date
	and 
	prloc.Country='CA'
	--loc.Loc_Code like 'can%'
	and tcg.Is_Taxable=1
	AND NOT EXISTS(
	select 1
	from capspay.tc_timecard_header tchadj
	join capspay.ps_pay_sheet ps on ps.pay_sheet_id = tchadj.pay_sheet_id and ps.is_deleted=0
	where tchadj.is_deleted=0
			and tchadj.timecard_header_id= hed.timecard_Header_Adjusted_from_id
			and ps.pay_year < @payyear
	)
group by 
	paysht.eor_employee_id 
	,cl.client_id
	,paysht.Pay_Sheet_Id 
	,tcg.Work_State
	--,prloc.Country
	,loc.Loc_Code
	,corp.Corp_Name
	,corp.Fed_Id
	,igrp.Eor_Id
union all 

select
	paysht.eor_employee_id 
	,cl.client_id
	,paysht.Pay_Sheet_Id
	,tce.Work_State
	--,prloc.Country Loc_Code_Country
	,loc.Loc_Code
	,corp.Corp_Name
	,corp.Fed_Id
	,igrp.Eor_Id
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
inner join capspay.tc_timecard_header hed on paysht.pay_sheet_id = hed.pay_sheet_id  and hed.Is_Deleted = 0
inner join capspay.tc_expense tce on hed.timecard_header_id = tce.timecard_header_id and tce.Is_Deleted = 0
join CapsPay.Cl_Project_Location prloc on prloc.Project_Location_Id = tce.Project_Location_Id
inner join capspay.su_location loc  on prloc.Location_Id = loc.Location_Id
join capspay.pa_batch pb on pb.batch_id = hed.batch_id and pb.is_deleted=0
join capspay.cl_project pr  on pr.project_id = pb.projecT_id
join capspay.cl_client cl on cl.client_id = pr.client_id
left join capspay.eo_eor_loan_out_corp corp on corp.eor_loan_out_corp_id = paysht.eor_loan_out_corp_id
where 
	--cl.am_customer_num=@client and 
	paysht.pay_date between @start_date and @end_date
	and 
		prloc.Country ='CA'
	--loc.Loc_Code like 'can%'
	and tce.Is_Taxable=1
	AND NOT EXISTS(
	select 1
	from capspay.tc_timecard_header tchadj
	join capspay.ps_pay_sheet ps on ps.pay_sheet_id = tchadj.pay_sheet_id and ps.is_deleted=0
	where tchadj.is_deleted=0
			and tchadj.timecard_header_id= hed.timecard_Header_Adjusted_from_id
			and ps.pay_year < @payyear
	)
group by 
	paysht.eor_employee_id 
	,cl.client_id
	,paysht.Pay_Sheet_Id
	,tce.Work_State
	--,prloc.Country 
	,loc.Loc_Code
	,corp.Corp_Name
	,corp.Fed_Id
	,igrp.Eor_Id
union all 

select
	paysht.eor_employee_id 
	,cl.client_id
	,paysht.Pay_Sheet_Id
	,tco.Work_State
	,prloc.Country Loc_Code_Country
	--,loc.Loc_Code
	,corp.Corp_Name
	,corp.Fed_Id
	,igrp.Eor_Id
	,sum(tco.Other_Pay_total_gross) gross
from capspay.pr_invoice_group igrp 
inner join capspay.ps_pay_sheet paysht
		on igrp.invoice_group_id = paysht.invoice_group_id
		and igrp.Is_Deleted = 0
		--and igrp.Is_Error = 0
		and igrp.Is_Sent_To_Accounting = 1
		and paysht.Is_Deleted = 0
inner join capspay.tc_timecard_header hed on paysht.pay_sheet_id = hed.pay_sheet_id  and hed.Is_Deleted = 0
inner join capspay.tc_other_pay tco on hed.timecard_header_id = tco.timecard_header_id and tco.Is_Deleted = 0
--inner join capspay.su_location loc on hed.Location_Id = loc.Location_Id
join CapsPay.Cl_Project_Location prloc on prloc.Project_Location_Id = hed.Project_Location_Id
join capspay.pa_batch pb on pb.batch_id = hed.batch_id and pb.is_deleted=0
join capspay.cl_project pr  on pr.project_id = pb.projecT_id
join capspay.cl_client cl on cl.client_id = pr.client_id
left join capspay.eo_eor_loan_out_corp corp on corp.eor_loan_out_corp_id = paysht.eor_loan_out_corp_id
where 
	--cl.am_customer_num=@client and 
	paysht.pay_date between @start_date and @end_date
	and
	prloc.Country ='CA'
	--loc.Loc_Code like 'can%'
	and tco.Is_Taxable=1
	AND NOT EXISTS(
	select 1
	from capspay.tc_timecard_header tchadj
	join capspay.ps_pay_sheet ps on ps.pay_sheet_id = tchadj.pay_sheet_id and ps.is_deleted=0
	where tchadj.is_deleted=0
			and tchadj.timecard_header_id= hed.timecard_Header_Adjusted_from_id
			and ps.pay_year < @payyear
	)
group by 
	paysht.eor_employee_id 
	,cl.client_id
	,paysht.Pay_Sheet_Id
	,tco.Work_State
	,prloc.Country
	,corp.Corp_Name
	,corp.Fed_Id
	,igrp.Eor_Id
) zz
inner join
	capspay.eo_eor_employee emp
		on zz.eor_employee_id = emp.eor_employee_id 
inner join 
	capspay.eo_eor_employee_master emas
		on emp.eor_employee_master_id = emas.eor_employee_master_id
inner join 
	capspay.cl_client cli
		on zz.client_id = cli.client_id
inner join 
	capspay.ps_pay_sheet paysht
		on zz.Pay_Sheet_Id = paysht.Pay_Sheet_Id
left join 
	capspay.pr_invoice inv
		on paysht.Invoice_Group_Id = inv.Invoice_Group_Id
		and inv.Is_Deleted = 0
inner join 
	capspay.aa_eor eor
		on isnull(zz.Eor_Id,cli.Eor_Id) = eor.Eor_Id
LEFT join pempmadd on pempmadd.Eor_Employee_Id = emp.Eor_Employee_Id and pempmadd.rk=1
group by 
	eor.Corp_Code 
	,emas.Last_Name
	,emas.First_Name 
	,emas.SSN
	,paysht.Pay_Date
	,paysht.Check_Number 
	,inv.Invoice_Num 
	,cli.Am_Customer_Num 
	,cli.Client_Name 
	,Work_State
	,Loc_Code
	,zz.Corp_Name
	,zz.Fed_Id
	,pempmadd.Addr_Line_1
	,pempmadd.Addr_Line_2
	,pempmadd.City
	,pempmadd.State
	,pempmadd.Zip
	,pempmadd.Country

	,emp.Eor_Employee_Id
	,cli.Client_Id


union all

-- CAN Deduction
select
	'AUTO Symmetry Deductions' TYPE,
	eor.Corp_Code as 'EOR'
	,emas.Last_Name as 'Last Name'
	,emas.First_Name as 'First Name'
	,emas.SSN
	,paysht.Pay_Date as 'Pay Date'
	,paysht.Check_Number as 'Check Number'
	,inv.Invoice_Num as 'Invoice #'
	,cl.Am_Customer_Num as 'Client ID'
	,cl.Client_Name as 'Client Name'
	,tt.description tax_type_description
	,sum(tax.Amount) as 'Canadian Gross'
	,tax.State
	,tt.Description
	,corp.Corp_Name
	,corp.Fed_Id
		,pempmadd.Addr_Line_1
	,pempmadd.Addr_Line_2
	,pempmadd.City
	,pempmadd.State
	,pempmadd.Zip
	,pempmadd.Country
	,2

	,emp.Eor_Employee_Id
	,cl.Client_Id
	,tt.Tax_Type_Id
	--,paysht.eor_employee_id
	--,cl.client_id
	--,paysht.Pay_Sheet_Id
	--,sum(tax.amount) camt
from
	capspay.pr_invoice_group igrp
inner join
	capspay.ps_pay_sheet paysht
		on igrp.invoice_group_id = paysht.invoice_group_id
		and igrp.Is_Deleted = 0
		--and igrp.Is_Error = 0
		and igrp.Is_Sent_To_Accounting = 1
		and paysht.Is_Deleted = 0
inner join capspay.tc_timecard_header hed on paysht.pay_sheet_id = hed.pay_sheet_id and hed.Is_Deleted = 0
join capspay.ps_eor_tax tax on tax.timecard_header_id = hed.timecard_header_id and tax.Is_Deleted=0
			and tax.is_employee_tax=1
join capspay.pr_tax_type tt on tt.tax_type_id = tax.tax_type_id
join capspay.pa_batch pb on pb.batch_id = hed.batch_id and pb.is_deleted=0
join capspay.cl_project pr  on pr.project_id = pb.projecT_id
join capspay.cl_client cl on cl.client_id = pr.client_id
inner join capspay.aa_eor eor on isnull(igrp.eor_id,cl.Eor_Id) = eor.Eor_Id
inner join capspay.eo_eor_employee emp on paysht.eor_employee_id = emp.eor_employee_id 
inner join capspay.eo_eor_employee_master emas on emp.eor_employee_master_id = emas.eor_employee_master_id
left join capspay.pr_invoice inv on pb.Invoice_Id = inv.Invoice_Id and inv.Is_Deleted = 0
left join capspay.eo_eor_loan_out_corp corp on corp.eor_loan_out_corp_id = paysht.eor_loan_out_corp_id
LEFT join pempmadd on pempmadd.Eor_Employee_Id = emp.Eor_Employee_Id and pempmadd.rk=1
where 
	--cl.am_customer_num= @client and 
	paysht.pay_date between @start_date and @end_date
	and 
	--dty.Description like '%cana%'
--select * from capspay.pr_tax_type tt where 1=1 and
	(tt.Country='CA' or tt.Tax_Type_Id=9074) 
	AND NOT EXISTS(
	select 1
	from capspay.tc_timecard_header tchadj
	join capspay.ps_pay_sheet ps on ps.pay_sheet_id = tchadj.pay_sheet_id and ps.is_deleted=0
	where tchadj.is_deleted=0
			and tchadj.timecard_header_id= hed.timecard_Header_Adjusted_from_id
			and ps.pay_year < @payyear
	)
group by 
	eor.Corp_Code 
	,emas.Last_Name 
	,emas.First_Name 
	,emas.SSN
	,paysht.Pay_Date 
	,paysht.Check_Number 
	,inv.Invoice_Num 
	,cl.Am_Customer_Num 
	,cl.Client_Name 
	,tt.description 
	,tax.State
	,corp.Corp_Name
	,corp.Fed_Id
		,pempmadd.Addr_Line_1
	,pempmadd.Addr_Line_2
	,pempmadd.City
	,pempmadd.State
	,pempmadd.Zip
	,pempmadd.Country

	,emp.Eor_Employee_Id
	,cl.Client_Id
	,tt.Tax_Type_Id

union all

-- Manual Deductions (Deduction_Class_Id=13) — province-mapped via Pr_Tax_Type
-- Matches T4 script logic: maps Deduction_Type to province via Pr_Tax_Type.State
select
	'Manual Deductions' TYPE,
	eor.Corp_Code as 'EOR'
	,emas.Last_Name as 'Last Name'
	,emas.First_Name as 'First Name'
	,emas.SSN
	,paysht.Pay_Date as 'Pay Date'
	,paysht.Check_Number as 'Check Number'
	,inv.Invoice_Num as 'Invoice #'
	,cl.Am_Customer_Num as 'Client ID'
	,cl.Client_Name as 'Client Name'
	,pt.Description tax_type_description
	,sum(ded.Amount) as 'Canadian Gross'
	,pt.State
	,dty.Description
	,corp.Corp_Name
	,corp.Fed_Id
		,pempmadd.Addr_Line_1
	,pempmadd.Addr_Line_2
	,pempmadd.City
	,pempmadd.State
	,pempmadd.Zip
	,pempmadd.Country
	,2
	,emp.Eor_Employee_Id
	,cl.Client_Id
	,pt.Tax_Type_Id
from capspay.pr_invoice_group igrp
inner join capspay.ps_pay_sheet paysht on igrp.invoice_group_id = paysht.invoice_group_id
		and igrp.Is_Deleted = 0 and igrp.Is_Sent_To_Accounting = 1 and paysht.Is_Deleted = 0
join capspay.tc_timecard_header hed on paysht.pay_sheet_id = hed.pay_sheet_id and hed.Is_Deleted = 0
join capspay.tc_timecard_deduction ded on hed.timecard_header_id = ded.timecard_header_id and ded.is_deleted = 0
join capspay.pr_deduction_type dty on ded.deduction_type_id = dty.deduction_type_id and dty.Is_Deleted = 0
left join capspay.pr_tax_type pt
	on pt.State = CASE WHEN dty.Deduction_Type = 'canada' THEN ''
	                   ELSE REPLACE(dty.Deduction_Type, 'can-', '') END
	and pt.Country = 'CA'
join capspay.pa_batch pb on pb.batch_id = hed.batch_id and pb.is_deleted=0
join capspay.cl_project pr  on pr.project_id = pb.projecT_id
join capspay.cl_client cl on cl.client_id = pr.client_id
inner join capspay.aa_eor eor on isnull(igrp.eor_id,cl.Eor_Id) = eor.Eor_Id
inner join capspay.eo_eor_employee emp on paysht.eor_employee_id = emp.eor_employee_id
inner join capspay.eo_eor_employee_master emas on emp.eor_employee_master_id = emas.eor_employee_master_id
left join capspay.pr_invoice inv on pb.Invoice_Id = inv.Invoice_Id and inv.Is_Deleted = 0
left join capspay.eo_eor_loan_out_corp corp on corp.eor_loan_out_corp_id = paysht.eor_loan_out_corp_id
LEFT join pempmadd on pempmadd.Eor_Employee_Id = emp.Eor_Employee_Id and pempmadd.rk=1
where
	paysht.pay_date between @start_date and @end_date
	and dty.Deduction_Class_Id = 13
	and pt.Country = 'CA'
	-- Exclude timecards where Ps_Eor_Tax already has CA employee tax records
	-- (avoids double-counting: AUTO section already captures these amounts)
	AND NOT EXISTS (
		SELECT 1 FROM capspay.ps_eor_tax pet_chk
		JOIN capspay.pr_tax_type ptt_chk ON ptt_chk.Tax_Type_Id = pet_chk.Tax_Type_Id
			AND ptt_chk.Country = 'CA'
		WHERE pet_chk.Timecard_Header_Id = hed.Timecard_Header_Id
			AND pet_chk.Is_Deleted = 0
			AND pet_chk.Is_Employee_Tax = 1
	)
	AND NOT EXISTS(
	select 1
	from capspay.tc_timecard_header tchadj
	join capspay.ps_pay_sheet ps on ps.pay_sheet_id = tchadj.pay_sheet_id and ps.is_deleted=0
	where tchadj.is_deleted=0
			and tchadj.timecard_header_id= hed.timecard_Header_Adjusted_from_id
			and ps.pay_year < @payyear
	)
group by
	eor.Corp_Code
	,emas.Last_Name
	,emas.First_Name
	,emas.SSN
	,paysht.Pay_Date
	,paysht.Check_Number
	,inv.Invoice_Num
	,cl.Am_Customer_Num
	,cl.Client_Name
	,pt.Description
	,pt.State
	,dty.Description
	,corp.Corp_Name
	,corp.Fed_Id
		,pempmadd.Addr_Line_1
	,pempmadd.Addr_Line_2
	,pempmadd.City
	,pempmadd.State
	,pempmadd.Zip
	,pempmadd.Country
,emp.Eor_Employee_Id
,cl.Client_Id
,pt.Tax_Type_Id
--order by
--	orderby
--	,eor.Corp_Code 
--	,emas.Last_Name
--	,emas.First_Name 
--	,emas.SSN
--	,paysht.Pay_Date
--	,paysht.Check_Number 
--	,inv.Invoice_Num 
--	,cli.Am_Customer_Num 
--	,cli.Client_Name 

select * from #ABC

	
select DISTINCT emp.eor_employee_id
,case when emp.eor_id=1 then 'CAPS' when emp.eor_id=3 then 'PAI' else '' END EOR
,empm.Last_Name,empm.First_Name,concat('xxx-xx-',right(empm.SSN,4)) SSN,empm.Email
--,cl.client_id
,cl.Am_Customer_Num ClientID,cl.Client_Name ClientName,pcl.Am_Customer_Num ParentClientID
,pcl.Client_Name ParentClientName
,T4A,T4,RL1
from CapsPay.Eo_Eor_Employee emp 
join capspay.eo_eor_employee_master empm on emp.eor_employee_master_id = empm.eor_employee_master_id
join 
(
	select distinct eor_employee_id,client_id1 
	--,case when not (Loc_code like '%qc%' and loc_code like '%quebec%') and corp_Name is not null then 'T4'
	--	  when not (Loc_code like '%qc%' and loc_code like '%quebec%') and corp_name is null then 'T4A'
	--	  when not (Loc_code like '%qc%' and loc_code like '%quebec%') then 'R17' 
	-- end Type
	,case when corp_name is not null then 'X' else '' END T4A
	,case when corp_name is null then 'X' else '' END T4
	,case when corp_name is null and (Loc_code like '%qc%' or loc_code like '%quebec%') then 'X' else '' END RL1
	from #ABC
)B on emp.eor_employee_id = B.eor_employee_id
join CapsPay.Cl_Client cl on cl.Client_Id = B.client_id1
left join CapsPay.Cl_Client pcl on pcl.Client_Id = cl.Client_Parent_Id
order by T4A desc

--declare @a int=1

--select (@a=1 and 


/*





-------------- T4A  PAI


select EOR,Corp_Name, SUM([Canadian Gross]) AS '[Canadian Gross]'  from #ABC
WHERE Type = 'Canadian gross'
AND ISNULL(Corp_Name,'') <> ''
AND eor  = 'PAI'
GROUP BY EOR,Corp_Name
ORDER BY Corp_Name

select EOR,Corp_Name, SUM([Canadian Gross]) AS '[Tax]'  from #ABC
WHERE Type = 'AUTO Symmetry Deductions'
AND ISNULL(Corp_Name,'') <> ''
AND eor  = 'PAI'
GROUP BY EOR,Corp_Name
ORDER BY Corp_Name


-------------- T4A  CAPS

/*
select EOR,Corp_Name, SUM([Canadian Gross]) AS '[Canadian Gross]'  from #ABC
WHERE Type = 'Canadian gross'
AND ISNULL(Corp_Name,'') <> ''
AND eor  = 'CAPS'
GROUP BY EOR,Corp_Name
ORDER BY Corp_Name

select EOR,Corp_Name, SUM([Canadian Gross]) AS '[Tax]'  from #ABC
WHERE Type = 'AUTO Symmetry Deductions'
AND ISNULL(Corp_Name,'') <> ''
AND eor  = 'CAPS'
GROUP BY EOR,Corp_Name
ORDER BY Corp_Name
*/


select EOR,Corp_Name, 
    SUM( CASE WHEN type = 'Canadian gross' THEN [Canadian Gross] ELSE 0.00 END ) AS  'Canadian gross',
    SUM( CASE WHEN type = 'AUTO Symmetry Deductions' THEN [Canadian Gross] ELSE 0.00 END ) AS  'Tax'
FROM #ABC

WHERE Type IN (  'AUTO Symmetry Deductions', 'Canadian gross')
AND ISNULL(Corp_Name,'') <> ''
AND eor  = 'CAPS'
GROUP BY EOR,Corp_Name
ORDER BY Corp_Name

-- T4


SELECT Eor_Employee_Id,EOR,[Last Name], [First Name],
    SUM( CASE WHEN type = 'Canadian gross' THEN [Canadian Gross] ELSE 0.00 END ) AS  'Canadian gross',
    SUM( CASE WHEN type = 'AUTO Symmetry Deductions'  AND tax_type_description != 'CANADA- QUEBEC PROVINCIAL TAX' THEN [Canadian Gross] ELSE 0.00 END ) AS  'Tax'
FROM #ABC
WHERE Type IN (  'AUTO Symmetry Deductions', 'Canadian gross')
AND ISNULL(Corp_Name,'') = ''
AND eor  = 'CAPS'
--AND Eor_Employee_Id  = 1276674
GROUP BY Eor_Employee_Id,EOR,[Last Name], [First Name]
HAVING  NOT((SUM( CASE WHEN type = 'Canadian gross' THEN [Canadian Gross] ELSE 0.00 END )  = 0 AND 
    SUM( CASE WHEN type = 'AUTO Symmetry Deductions'  AND tax_type_description  != 'CANADA- QUEBEC PROVINCIAL TAX' THEN [Canadian Gross] ELSE 0.00 END )  = 0))
ORDER BY Eor_Employee_Id, EOR,[Last Name], [First Name]


-- RL1


SELECT Eor_Employee_Id,EOR,[Last Name], [First Name],
    SUM( CASE WHEN type = 'Canadian gross' THEN [Canadian Gross] ELSE 0.00 END ) AS  'Canadian gross',
    SUM( CASE WHEN type = 'AUTO Symmetry Deductions'  THEN [Canadian Gross] ELSE 0.00 END ) AS  'Tax'
    -- select *
FROM #ABC
--WHERE Eor_Employee_Id  = 1165021
where Type IN (  'AUTO Symmetry Deductions', 'Canadian gross')
AND eor  = 'PAI'
AND  corp_name is NULL 
AND  (Loc_code like '%qc%' or loc_code like '%quebec%')
GROUP BY Eor_Employee_Id,EOR,[Last Name], [First Name]
HAVING  NOT((SUM( CASE WHEN type = 'Canadian gross' THEN [Canadian Gross] ELSE 0.00 END )  = 0 AND 
    SUM( CASE WHEN type = 'AUTO Symmetry Deductions'   THEN [Canadian Gross] ELSE 0.00 END )  = 0))
ORDER BY 2,3


SELECT Eor_Employee_Id,EOR,[Last Name], [First Name],
    SUM( CASE WHEN type = 'Canadian gross' THEN [Canadian Gross] ELSE 0.00 END ) AS  'Canadian gross',
    SUM( CASE WHEN type = 'AUTO Symmetry Deductions'  THEN [Canadian Gross] ELSE 0.00 END ) AS  'Tax'
    -- select *
FROM #ABC
--WHERE Eor_Employee_Id  = 1165021
where Type IN (  'AUTO Symmetry Deductions', 'Canadian gross')
AND eor  = 'CAPS'
AND  corp_name is NULL 
AND  (Loc_code like '%qc%' or loc_code like '%quebec%')
GROUP BY Eor_Employee_Id,EOR,[Last Name], [First Name]
HAVING  NOT((SUM( CASE WHEN type = 'Canadian gross' THEN [Canadian Gross] ELSE 0.00 END )  = 0 AND 
    SUM( CASE WHEN type = 'AUTO Symmetry Deductions'   THEN [Canadian Gross] ELSE 0.00 END )  = 0))
ORDER BY 2,3
*/