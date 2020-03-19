SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
Create procedure [fmsplus].[fms_rp_open_batch_status_rpt]
As
Begin

SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

--Droping Temp Tabels 
IF OBJECT_ID('tempdb..#tempcoord') IS NOT NULL
DROP TABLE #tempcoord
IF OBJECT_ID('tempdb..#bs') IS NOT NULL
DROP TABLE #bs

-- BATCH STATUS
SELECT  
	t1.batch_id AS batchId,
	CASE WHEN t1.is_rxd_from_client = 1
			AND t1.batch_status = 'Open' THEN 'Submitted'
		WHEN ig.is_finalized IS NULL THEN COALESCE(t1.batch_status, '')
		WHEN ig.is_finalized = 0 THEN 'Pre-Invoiced'
		WHEN ig.is_sent_to_accounting = 1 THEN 'Sent to GL'
		WHEN ig.is_check_numbers_assigned = 1 THEN 'Invoiced-cp'
		WHEN ig.is_finalized = 1 THEN 'Invoiced'
		ELSE COALESCE(t1.batch_status, '')
		END AS batchStatus
into #bs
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
WHERE   
	t1.created_on >= '2016-04-01'	;

-- client coordinators
select distinct
	cli.client_id
	,coordinator = stuff((
		select ', ' + concat(suse.first_name,' ',suse.last_name)
		from capspay.sys_security_user suse
		inner join capspay.cl_client_coordinators coor on suse.security_user_id = coor.coordinator_user_id
		where cli.client_id = coor.client_id and suse.is_deleted = 0 and coor.is_deleted = 0 and suse.is_active = 1
		FOR XML PATH(''), TYPE).value('.', 'NVARCHAR(MAX)'), 1, 1, '')
into #tempcoord
from
	capspay.cl_client cli
left join 
	capspay.cl_client_coordinators coord
		on cli.client_id = coord.client_id
		and cli.is_deleted = 0
		and coord.is_deleted = 0	;




-- main query
select distinct 
	eor.corp_code
	,prod.product_line
	,cli.am_customer_num
	,cli.Client_Name
	,proj.Proj_Name
	,ax_office.office_abrev
	,bat.batch_id
	,bat.created_on as create_datetime
	,bat.due_date
	,cli.credit_terms
	,isnull(bs.batchStatus,'') batch_Status
	,datediff(d,bat.created_on,getdate()) dopen
	,isnull(#tempcoord.coordinator,'') coordinator
	,bat.Arrival_Date_Time
from 
	capspay.pa_batch bat
inner join 
	capspay.cl_project proj
		on bat.project_id = proj.project_id
		and bat.is_deleted = 0
		and proj.is_deleted = 0
inner join 
	capspay.cl_client cli
		on proj.client_id = cli.client_id
		and cli.is_deleted = 0
left join 
	capspay.ax_product_line prod
		on cli.product_line_id = prod.product_line_id
left join 
	capspay.ax_office
		on bat.Office_id = ax_office.Office_id
inner join 
	capspay.aa_eor eor
		on cli.eor_id = eor.eor_id
left join 
	#tempcoord 
		on cli.client_id = #tempcoord.client_id 
left join 
	#bs bs
		on bat.batch_id = bs.batchid
where 
	bs.BatchStatus = 'open'
	and 
	bat.Batch_Type not in ('Accr-Payout','Adjustment','FeeOnly','Reissue-Checks')
	and
	bat.created_on >= '2016-04-01'
order by 
	2,4,3,5,6
	;
	
--Droping Temp Tabels 
IF OBJECT_ID('tempdb..#tempcoord') IS NOT NULL
DROP TABLE #tempcoord
IF OBJECT_ID('tempdb..#bs') IS NOT NULL
DROP TABLE #bs

End

