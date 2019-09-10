SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
Create PROCEDURE [fmsplus].[fms_rp_open_adjustments_rpt]
As
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
Begin
SELECT  distinct 
	eor.corp_code as EOR
	,ax_office.office_abrev as Office
	,t1.Batch_Type
	,t1.batch_id as Batch_Num
	,cli.Am_Customer_Num as Cust_Num
	,cli.Client_Name
	,prod.product_line as Prod_Line
	,proj.Proj_Name 
	,CASE WHEN t1.is_rxd_from_client = 1
			AND t1.batch_status = 'Open' THEN 'Submitted'
		WHEN ig.is_finalized IS NULL THEN COALESCE(t1.batch_status, '')
		WHEN ig.is_finalized = 0 THEN 'Pre-Invoiced'
		WHEN ig.is_sent_to_accounting = 1 THEN 'Sent to GL'
		WHEN ig.is_check_numbers_assigned = 1 THEN 'Invoiced-cp'
		WHEN ig.is_finalized = 1 THEN 'Invoiced/Finalized'
		ELSE COALESCE(t1.batch_status, '')
		END AS Batch_Status
	,t1.Created_On
	,t1.Due_Date
	,concat(cu.first_name,' ',cu.last_name) Created_By
	,concat(suser.first_name,' ',suser.last_name) Last_Updated_By	
FROM    CapsPay.pa_batch t1 WITH (NOLOCK) 
LEFT OUTER JOIN CapsPay.pr_invoice inv WITH (NOLOCK)  
	ON t1.invoice_id = inv.invoice_id
	AND inv.is_deleted = 0
LEFT OUTER JOIN CapsPay.pr_invoice_group ig WITH (NOLOCK)  
	ON ig.invoice_group_id = inv.invoice_group_id
	AND ig.is_deleted = 0
LEFT OUTER JOIN Capspay.Tc_Timecard_Header tch WITH (NOLOCK) ON 
	tch.batch_id = T1.batch_id
	AND tch.is_deleted = 0
LEFT OUTER JOIN Capspay.Tc_Timecard_Header tch_from WITH (NOLOCK) 
	ON tch.timecard_header_adjusted_from_id = tch_from.timecard_header_id
	AND tch_from.is_deleted = 0
LEFT OUTER JOIN Capspay.Tc_Timecard_Header tch_to WITH (NOLOCK) 
	ON tch.timecard_header_id = tch_to.Timecard_Header_Adjusted_From_Id
	AND tch_to.is_deleted = 0            
inner join 
	capspay.cl_project proj
		on t1.project_id = proj.project_id
		and t1.is_deleted = 0
		--and proj.is_deleted = 0
		--and proj.is_active = 1
inner join 
	capspay.cl_client cli
		on proj.client_id = cli.client_id
		--and cli.is_deleted = 0
		--and cli.Is_Active = 1
left join 
	capspay.ax_product_line prod
		on cli.product_line_id = prod.product_line_id
left join 
	capspay.ax_office
		on t1.Office_id = ax_office.Office_id
inner join 
	capspay.aa_eor eor
		on cli.eor_id = eor.eor_id
inner join 
	capspay.Sys_Security_User suser
		on t1.updated_by = suser.security_user_id                                                                                                  
inner join 
	capspay.Sys_Security_User cu
		on t1.created_by = cu.security_user_id      
where 
	--(CASE WHEN t1.is_rxd_from_client = 1
	--		AND t1.batch_status = 'Open' THEN 'Submitted'
	--	WHEN ig.is_finalized IS NULL THEN COALESCE(t1.batch_status, '')
	--	WHEN ig.is_finalized = 0 THEN 'Pre-Invoiced'
	--	WHEN ig.is_sent_to_accounting = 1 THEN 'Sent to GL'
	--	WHEN ig.is_check_numbers_assigned = 1 THEN 'Invoiced-cp'
	--	WHEN ig.is_finalized = 1 THEN 'Invoiced'
	--	ELSE COALESCE(t1.batch_status, '') end) &lt;&gt; ('Sent to GL')
	--and 
	t1.Created_On >= '2018-01-01'
	and
	t1.Batch_Type in ('Adjustment') --,'Reissue-Checks','FeeOnly')	
order by 
	EOR
	,Office
	,t1.Created_On
	,t1.Batch_Type
	,Batch_Num
	,Cust_Num
	,cli.Client_Name
	,Prod_Line
	,proj.Proj_Name 

End;