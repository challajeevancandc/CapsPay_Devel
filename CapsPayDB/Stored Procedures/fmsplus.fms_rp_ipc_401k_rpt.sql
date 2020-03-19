SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
Create Procedure [fmsplus].[fms_rp_ipc_401k_rpt]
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
SET @V_Start = DATEADD(wk,DATEDIFF(wk,0,getdate()),-1) ; -- starting sunday of this pay week
SET @V_End = DATEADD(wk,DATEDIFF(wk,0,getdate()),5)  ; -- ending saturday of this pay week
--Droping Temp Tabels 
IF OBJECT_ID('tempdb..#temp') IS NOT NULL
DROP TABLE #temp

SELECT
	cli.Am_Customer_Num as Cust_Num
	,Cli.Client_Name
	,proj.Proj_Name
	,empm.Last_Name
	,empm.First_Name
	,empm.SSN
	,igrp.Pay_Date
	,SUM(case when dedty.Description like '%401%' and dedty.Description not like '%roth%' and dedty.Description not like '%loan%' 
			then ded.amount else 0 end) as '401K_Amount'
	,SUM(case when dedty.Description like '%401%' and dedty.Description like '%roth%' and dedty.Description not like '%loan%' 
			then ded.amount else 0 end) as Roth_Amount
	,SUM(case when dedty.Description like '%401%' and dedty.Description not like '%roth%' and dedty.Description like '%loan%' 
			then ded.amount else 0 end) as Loan_Amount
FROM 
	capspay.pr_invoice_group igrp
INNER JOIN
	capspay.ps_pay_sheet paysht 
		ON igrp.Invoice_Group_Id = paysht.Invoice_Group_Id
		AND paysht.is_Deleted = 0
		AND igrp.is_Deleted = 0
		AND igrp.is_error = 0
		AND igrp.is_sent_to_accounting = 1
INNER JOIN
	capspay.tc_timecard_header hed 
		ON paysht.Pay_Sheet_Id = hed.Pay_Sheet_Id
		AND hed.is_Deleted = 0
INNER JOIN
	capspay.tc_timecard_deduction ded 
		ON hed.timecard_header_id = ded.timecard_header_id
		AND ded.is_Deleted = 0
inner join 
	capspay.eo_eor_employee emp
		on paysht.eor_employee_id = emp.eor_employee_id
inner join 
	capspay.eo_eor_employee_master empm
		on emp.eor_employee_master_id = empm.eor_employee_master_id
INNER JOIN 
	capspay.pr_deduction_type dedty 
		ON ded.Deduction_Type_Id = dedty.Deduction_Type_Id
inner join 
	capspay.cl_client cli
		on igrp.Client_Id = cli.Client_Id
inner join 
	capspay.Cl_Project proj 
		on igrp.Project_Id = proj.Project_Id
WHERE
	igrp.Pay_Date between (case when @P_Start_Date is null then @V_Start else @P_Start_Date end) and (case when @P_End_Date is null then @V_End else @P_End_Date end)
	and
	(igrp.Client_Id = 11020 or cli.Client_Parent_Id = 11020)
GROUP BY
	cli.Am_Customer_Num 
	,Cli.Client_Name
	,proj.Proj_Name
	,empm.Last_Name
	,empm.First_Name
	,empm.SSN
	,igrp.Pay_Date
having 
	SUM(case when dedty.Description like '%401%' and dedty.Description not like '%roth%' and dedty.Description not like '%loan%' 
			then ded.amount else 0 end) 
	+
	SUM(case when dedty.Description like '%401%' and dedty.Description like '%roth%' and dedty.Description not like '%loan%' 
			then ded.amount else 0 end)
	+
	SUM(case when dedty.Description like '%401%' and dedty.Description not like '%roth%' and dedty.Description like '%loan%' 
			then ded.amount else 0 end)
	<> 0
order by 
	cli.Am_Customer_Num
	,Cli.Client_Name
	,proj.Proj_Name
	,empm.Last_Name
	,empm.First_Name
	,empm.SSN
	,igrp.Pay_Date	;

create table #temp(startdate date, enddate date, rep_name varchar(100))
insert into #temp values( Case when @P_Start_Date is null then @V_Start else @P_Start_Date end ,
					  Case when @P_End_Date is null then @V_End else @P_End_Date end, 'IPC 401K Report')
select * from #temp

--Droping Temp Tabels 
IF OBJECT_ID('tempdb..#temp') IS NOT NULL
DROP TABLE #temp

End