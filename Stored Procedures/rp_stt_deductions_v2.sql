SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO


CREATE Procedure [CapsPay].[rp_stt_deductions_v2] @P_eor_id VARCHAR(50),
	@P_invoice_group_id_from VARCHAR(50),
	@P_invoice_group_id_to VARCHAR(50),
	@P_invoice_id_from VARCHAR(50),
	@P_invoice_id_to VARCHAR(50),
	@P_invoice_number_from VARCHAR(50),
	@P_invoice_number_to VARCHAR(50),	
	@P_batch_id_from VARCHAR(50),
	@P_batch_id_to VARCHAR(50),
 	@P_office_id_from VARCHAR(50),
 	@P_office_id_to VARCHAR(50),
 	@P_process_center_name_from VARCHAR(50),
 	@P_process_center_name_to VARCHAR(50),
	@P_client_id_from VARCHAR(50),
	@P_client_id_to VARCHAR(50),
	@P_client_name_from VARCHAR(50),
	@P_client_name_to VARCHAR(50),
	@P_project_id_from VARCHAR(50),
	@P_project_id_to VARCHAR(50),
	@P_proj_name_from VARCHAR(50),
	@P_proj_name_to VARCHAR(50),
	@P_union_local_id_from VARCHAR(50),
	@P_union_local_id_to VARCHAR(50),
	@P_union_id_from VARCHAR(50),
	@P_union_id_to VARCHAR(50),
	@P_contract_id_from VARCHAR(50),
	@P_contract_id_to VARCHAR(50),
	@P_contract_name_from VARCHAR(50),
	@P_contract_name_to VARCHAR(50),
	@P_invoicedate_from VARCHAR(50),
	@P_invoicedate_to VARCHAR(50),
	@P_checkdate_from VARCHAR(50),
	@P_checkdate_to VARCHAR(50) 
AS
	
BEGIN
SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

   INSERT INTO #stt_deductions(idtimecard_deduction,
	idTimecard_header,
	idpay_sheet,
	idinvoice_group,
	idPay_Card,
	idBatch,
	idInvoice,
	Batch_Type,
	invoice_num,
	iddeduction_type,
	is_dga_ee_pension,
	deduction_date,
	pay_sheet_pay_date,
	deduction_type,
	deduction_description,
	deduction_short_description,
	deduction_class,
	deduction_amount,
	deduction_calculated_on,
	idunionlocal,
	union_id,
	union_description,
	idcontract,
	contract_name,
	contract_description,
	contract_type,
	occ_code,
	occ_description,
	idproject_employee,
	ideor_employee,
	eor_employee_last_name,
	eor_employee_first_name,
	eor_employee_middle_initial,
	eor_employee_ssn,
	am_employee_num,
	ideor,
	eor_corp_code,
	eor_corp_name,
	idoffice,
	process_center_name,
	idclient,
	client_name,
	idproject,
	Proj_Name,
	job_number,
	is_checks_printed,
	is_sent_to_accounting)
   SELECT
   tc_timecard_deduction.timecard_deduction_id,
	tc_timecard_header.Timecard_header_id,
	ps_pay_sheet.pay_sheet_id,
	pr_invoice_group.invoice_group_id,
--	pc_pay_card.idPay_card,
	tc_timecard_header.Timecard_header_Id AS idpay_card,
	pa_batch.batch_id,
	pr_invoice.Invoice_Id,
	pa_batch.Batch_Type,
	pr_invoice.invoice_num,
	tc_timecard_deduction.Deduction_type_id,
	pr_deduction_type.is_dga_ee_pension,
	tc_timecard_deduction.deduction_date,
	ps_pay_sheet.pay_date AS pay_sheet_pay_date,
	pr_deduction_type.deduction_type,
	pr_deduction_type.description AS deduction_description,
	pr_deduction_type.short_description AS deduction_short_description,
	pr_deduction_class.description AS deduction_class,
	tc_timecard_deduction.amount AS deduction_amount,
	tc_timecard_deduction.amount_calculated_on AS deduction_calculated_on,
	NULL AS idunionlocal,
	-- tc_timecard_header.union_id,
	ax_union_local.union_id,
--	'union_description' AS union_description,
	ax_union_local.description AS union_description,
	tc_timecard_header.Contract_id,
	hg_contract.contract_name,
	hg_contract.description AS contract_description,
	hg_contract_type.contract_type,
	-- COALESCE(hg_schedule_occupation.occ_code,tc_timecard_header.occ_code) AS occ_code,
	COALESCE(hg_schedule_occupation.occ_code, '') AS occ_code,
	COALESCE(hg_schedule_occupation.description, '') AS occ_description,
	ps_pay_sheet.project_employee_id AS project_employee_id,
	ps_pay_sheet.eor_employee_id AS  eor_employee_id,
	eo_eor_employee_master.last_name AS eor_employee_last_name,
	eo_eor_employee_master.first_name AS eor_employee_first_name,
	eo_eor_employee_master.middle_initial AS eor_employee_middle_initial,
	eo_eor_employee_master.SSN AS eor_employee_ssn,
	em_employee.am_employee_num,
	pr_invoice_group.eor_id,
	aa_eor.corp_code AS eor_corp_code,
	aa_eor.corp_name AS eor_corp_name,
	pr_invoice_group.Office_id,
	ax_office.Process_Center_Name,
	pr_invoice_group.Client_id,
	cl_client.client_name,
	pr_invoice_group.Project_id,
	cl_project.proj_name,
	cl_project.job_number,
	pr_invoice_group.is_checks_printed,
	pr_invoice_group.is_sent_to_accounting
   FROM tc_timecard_deduction
   INNER JOIN tc_timecard_header
   ON tc_timecard_header.Timecard_header_id = tc_timecard_deduction.Timecard_header_id
   AND tc_timecard_header.Is_Deleted = 0
   AND tc_timecard_deduction.Is_Deleted = 0
   AND tc_timecard_deduction.is_not_taken = 0
   INNER JOIN ps_pay_sheet
   ON ps_pay_sheet.pay_sheet_id = tc_timecard_header.pay_sheet_id
   AND ps_pay_sheet.Is_Deleted = 0
   INNER JOIN pr_invoice_group
   ON pr_invoice_group.invoice_group_id = ps_pay_sheet.invoice_group_id
   AND pr_invoice_group.Is_Deleted = 0
-- LEFT JOIN pc_pay_card
   --INNER JOIN pc_pay_card
   --ON pc_pay_card.idTimecard_header = tc_timecard_header.idTimecard_header
   --AND pc_pay_card.Is_Deleted = 0
-- LEFT JOIN pa_batch
   INNER JOIN pa_batch
   ON pa_batch.batch_id = tc_timecard_header.batch_id
   AND pa_batch.Is_Deleted = 0
-- LEFT JOIN pr_invoice
   INNER JOIN pr_invoice
   ON pr_invoice.Invoice_id = pa_batch.Invoice_id
   AND pr_invoice.Is_Deleted = 0
-- INNER JOIN pr_invoice_group
-- 	ON pr_invoice_group.invoice_group_id = pr_invoice.invoice_group_id
-- 	AND pr_invoice_group.Is_Deleted = 0
   INNER JOIN pr_deduction_type
   ON pr_deduction_type.Deduction_type_id = tc_timecard_deduction.Deduction_type_id
-- *D	AND pr_deduction_type.Is_Deleted = 0
   INNER JOIN pr_deduction_class
	ON pr_deduction_type.deduction_class_id = pr_deduction_class.deduction_class_id
   INNER JOIN aa_eor
   ON aa_eor.eor_id = pr_invoice_group.eor_id
-- *D	AND aa_eor.Is_Deleted = 0	
-- LEFT JOIN ax_union_local
-- 	ON ax_union_local.idunionlocal = pc_pay_card_gross.idunionlocal
-- 	AND ax_union_local.Is_Deleted = 0
   LEFT JOIN em_occupation
   ON tc_timecard_header.Occupation_id = em_occupation.Occupation_id
   LEFT JOIN hg_schedule_occupation
   ON em_occupation.Schedule_Occupation_id = hg_schedule_occupation.Schedule_Occupation_id
   LEFT JOIN hg_contract
   ON hg_contract.Contract_id = tc_timecard_header.Contract_id
   AND hg_contract.Is_Deleted = 0
   LEFT JOIN hg_contract_type
   ON hg_contract_type.Contract_Type_id = hg_contract.Contract_Type_id
   AND hg_contract_type.Is_Deleted = 0
   LEFT JOIN ax_office
   ON ax_office.Office_id = pr_invoice_group.Office_id
-- *D	AND ax_office.Is_Deleted = 0
   INNER JOIN cl_project
   ON cl_project.Project_id = pa_batch.Project_id
-- *D	AND cl_project.Is_Deleted = 0
   INNER JOIN cl_client
   ON cl_client.Client_id = cl_project.Client_id
-- *D	AND cl_client.Is_Deleted = 0
   LEFT JOIN ax_union_local
   ON ax_union_local.union_local_id = tc_timecard_header.union_local_id
   AND ax_union_local.Is_Deleted = 0
   LEFT JOIN eo_eor_employee
   ON eo_eor_employee.eor_employee_id = ps_pay_sheet.eor_employee_id
   LEFT JOIN eo_eor_employee_master
   ON eo_eor_employee.eor_employee_master_id = eo_eor_employee_master.eor_employee_master_id
-- *D	AND eo_eor_employee.Is_Deleted = 0		
   LEFT JOIN em_project_employee
   ON em_project_employee.project_employee_id = ps_pay_sheet.project_employee_id
-- *D	AND em_project_employee.Is_Deleted = 0
   LEFT JOIN em_employee
   ON em_employee.employee_id = em_project_employee.employee_id
-- *D	AND em_employee.Is_Deleted = 0
   WHERE (aa_eor.eor_id = @P_eor_id)
   AND (ISNULL(CONVERT(VARCHAR,@P_invoice_group_id_from),'') = '' OR (pr_invoice_group.invoice_group_id >= @P_invoice_group_id_from AND pr_invoice_group.invoice_group_id <= @P_invoice_group_id_to))
   AND (ISNULL(CONVERT(VARCHAR,@P_invoice_id_from),'') = '' OR (pr_invoice.Invoice_id >= @P_invoice_id_from AND pr_invoice.Invoice_Id <= @P_invoice_id_to))
   AND (ISNULL(CONVERT(VARCHAR,@P_invoice_number_from),'') = '' OR (pr_invoice.invoice_num >= @P_invoice_number_from AND pr_invoice.invoice_num <= @P_invoice_number_to))
   AND (ISNULL(CONVERT(VARCHAR,@P_batch_id_from),'') = '' OR (pa_batch.batch_id >= @P_batch_id_from AND pa_batch.batch_id <= @P_batch_id_to))
   AND (ISNULL(CONVERT(VARCHAR,@P_client_name_from),'') = '' OR (cl_client.am_customer_num >= @P_client_name_from AND cl_client.am_customer_num <= @P_client_name_to))
   AND (ISNULL(CONVERT(VARCHAR,@P_proj_name_from),'') = '' OR (cl_project.proj_name >= @P_proj_name_from AND cl_project.proj_name <= @P_proj_name_to))
   AND (ISNULL(CONVERT(VARCHAR,CONVERT(DATE, @P_invoicedate_from)),'') = '' OR (pr_invoice_group.pay_date >= CONVERT(DATE, @P_invoicedate_from) AND pr_invoice_group.pay_date <= CONVERT(DATE, @P_invoicedate_to)))
   AND (ISNULL(CONVERT(VARCHAR,@P_office_id_from),'') = '' OR (pr_invoice_group.Office_Id >= @P_office_id_from AND pr_invoice_group.Office_Id <= @P_office_id_to))
   AND (ISNULL(CONVERT(VARCHAR,@P_process_center_name_from),'') = '' OR (ax_office.Process_Center_Name >= @P_process_center_name_from AND ax_office.Process_Center_Name <= @P_process_center_name_to))
   AND (ISNULL(CONVERT(VARCHAR,@P_Client_id_from),'') = '' OR (pr_invoice_group.Client_id >= @P_Client_id_from AND pr_invoice_group.Client_id <= @P_Client_id_to))
   AND (ISNULL(CONVERT(VARCHAR,@P_project_id_from),'') = '' OR (pr_invoice_group.Project_id >= @P_project_id_from AND pr_invoice_group.Project_id <= @P_project_id_to))
   AND (ISNULL(CONVERT(VARCHAR,@P_union_local_id_from),'') = '' OR (ax_union_local.Union_Local_Id >= @P_union_local_id_from AND ax_union_local.Union_Local_id <= @P_union_local_id_to))
   AND (ISNULL(CONVERT(VARCHAR,@P_union_id_from),'') = '' OR (ax_union_local.union_id >= @P_union_id_from AND ax_union_local.union_id <= @P_union_id_to))
   AND (ISNULL(CONVERT(VARCHAR,@P_contract_id_from),'') = '' OR (tc_timecard_header.Contract_id >= @P_contract_id_from AND tc_timecard_header.Contract_id <= @P_contract_id_to))
   AND (ISNULL(CONVERT(VARCHAR,@P_contract_name_from),'') = '' OR (hg_contract.contract_name >= @P_contract_name_from AND hg_contract.contract_name <= @P_contract_name_to))
   AND (ISNULL(CONVERT(VARCHAR,CONVERT(DATE, @P_checkdate_from)),'') = '' OR (ps_pay_sheet.pay_date >= CONVERT(DATE, @P_checkdate_from) AND ps_pay_sheet.pay_date <= CONVERT(DATE, @P_checkdate_to)))
   AND (pr_invoice_group.is_sent_to_accounting = 1
   OR
				(
				(@P_invoice_group_id_from IS NOT NULL AND @P_invoice_group_id_from = @P_invoice_group_id_to)
   OR (@P_invoice_number_from IS NOT NULL AND @P_invoice_number_from = @P_invoice_number_to)
   OR (@P_batch_id_from IS NOT NULL AND @P_batch_id_from = @P_batch_id_to)))


END

GO
GRANT EXECUTE ON  [CapsPay].[rp_stt_deductions_v2] TO [db_executor]
GO
