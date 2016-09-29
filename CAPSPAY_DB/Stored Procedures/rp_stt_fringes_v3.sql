SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE  PROCEDURE [CapsPay].[rp_stt_fringes_v3] @ideor VARCHAR(50),
	@idinvoice_group_from VARCHAR(50),
	@idinvoice_group_to VARCHAR(50),
	@idinvoice_from VARCHAR(50),
	@idinvoice_to VARCHAR(50),
	@invoice_number_from VARCHAR(50),
	@invoice_number_to VARCHAR(50),	
	@idbatch_from VARCHAR(50),
	@idbatch_to VARCHAR(50),
 	@idoffice_from VARCHAR(50),
 	@idoffice_to VARCHAR(50),
 	@process_center_name_from VARCHAR(50),
 	@process_center_name_to VARCHAR(50),
	@idclient_from VARCHAR(50),
	@idclient_to VARCHAR(50),
	@client_name_from VARCHAR(50),
	@client_name_to VARCHAR(50),
	@idproject_from VARCHAR(50),
	@idproject_to VARCHAR(50),
	@proj_name_from VARCHAR(50),
	@proj_name_to VARCHAR(50),
	@idunionlocal_from VARCHAR(50),
	@idunionlocal_to VARCHAR(50),
	@union_id_from VARCHAR(50),
	@union_id_to VARCHAR(50),
	@idcontract_from VARCHAR(50),
	@idcontract_to VARCHAR(50),
	@contract_name_from VARCHAR(50),
	@contract_name_to VARCHAR(50),
	@invoicedate_from VARCHAR(50),
	@invoicedate_to VARCHAR(50),
	@checkdate_from VARCHAR(50),
	@checkdate_to VARCHAR(50) 
AS

	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

BEGIN
-- This procedure was converted on Wed Mar 11 10:18:18 2015 using Ispirer SQLWays 6.0 Build 2631 64bit Licensed to CAPS Payroll - David Lee - US (Professional License, Ispirer SQLWays 6.0 MySQL to MSSQLServer Database Migration Tool, 200 GB, 3000 Tables, 175000 LOC, 12 Months, 20150815).

-- --------------------------------------------------------------------------------
-- Testing
/*
CALL rp_stt_fringes_v3(
	1, 	-- eor
	NULL,NULL, 	-- ig 
	NULL,NULL,	-- id inv
	NULL,NULL,  -- inv --
	NULL,NULL,	-- batch
	NULL,NULL,	-- office
	NULL,NULL,	-- process center
	NULL,NULL,	-- id client
	'SUPPLY & DEMAND, INC.', 'SUPPLY & DEMAND, INC.',	-- client
	NULL,NULL,	-- id proj
	'SPORTS AUTHORITY --14007','SPORTS AUTHORITY --14007',-- proj
	NULL,NULL,	-- id union
	NULL,NULL,	-- union id
	NULL,NULL,	-- id contr
	NULL,NULL,	-- contr
	'2014-01-01','2014-03-20',	-- inv date
	NULL,NULL	-- chk date
	);
CALL rp_stt_fringes_v3(
	1, 	-- eor
	NULL,NULL, 	-- ig 
	NULL,NULL,	-- id inv
	NULL,NULL,  -- inv --
	NULL,NULL,	-- batch
	NULL,NULL,	-- office
	NULL,NULL,	-- process center
	NULL,NULL,	-- id client
	NULL,NULL,	-- client
	NULL,NULL,	-- id proj
	NULL,NULL,	-- proj
	NULL,NULL,	-- id union
	'DGA','DIRN',	-- union id
	NULL,NULL,	-- id contr
	NULL,NULL,	-- contr
	NULL,NULL,	-- inv date
	'2014-04-06','2014-04-12'	-- chk date
	);
*/
-- History:
--		6/24/2014 - Manus - updated from ...v2 to address perf issues on union reports
-- --------------------------------------------------------------------------------
/*   IF EXISTS(SELECT * FROM dbo.sysobjects WHERE id = object_id(N'#stt_fringes') AND OBJECTPROPERTY(id,N'ISUSERTABLE') = 1)
      DROP TABLE   #stt_fringes
   CREATE TABLE #stt_fringes
   (
      idtc_fringe  BIGINT,
      idfr_fringe_line  BIGINT,
      idfr_fringe_type  BIGINT,
      idtimecard_header  BIGINT,
      idtimecard_day  BIGINT,
      idpay_sheet  BIGINT,
      idinvoice_group  BIGINT,
      idpay_card  BIGINT,
      idbatch  BIGINT,
      idinvoice  BIGINT,
      batch_type  VARCHAR(15),
      invoice_num  VARCHAR(10),
      invoice_date  DATE,
      tk1_val  VARCHAR(20),
      tk2_val  VARCHAR(20),
      tk3_val  VARCHAR(20),
      tk4_val  VARCHAR(20),
      tk5_val  VARCHAR(20),
      tk6_val  VARCHAR(20),
      tk7_val  VARCHAR(20),
      tk8_val  VARCHAR(20),
      tk9_val  VARCHAR(20),
      tk10_val  VARCHAR(20),
      tk1_val_fringe  VARCHAR(20),
      idscheduleoccupation  BIGINT,
      occ_code  VARCHAR(20),
      occ_description  VARCHAR(128),
      fringe_type  VARCHAR(50),
      fringe_sub_type  VARCHAR(50),
      fringe_type_is_vacation  SMALLINT,
      fringe_type_is_holiday  SMALLINT,
      fringe_type_is_pension  SMALLINT,
      fringe_type_is_welfare  SMALLINT,
      fringe_type_is_annuity  SMALLINT,
      fringe_type_is_401k  SMALLINT,
      fringe_type_description  VARCHAR(200),
      fringe_quantity  DECIMAL(13,4),
      fringe_rate  DECIMAL(13,6),
      fringe_multiplier_code  VARCHAR(20),
      fringe_amount  DECIMAL(13,2),
      idunionlocal  BIGINT,
      union_id  VARCHAR(20),
      union_description  VARCHAR(255),
      idcontract  BIGINT,
      contract_name  VARCHAR(128),
      contract_description  VARCHAR(255),
      contract_type  VARCHAR(20),
      idproject_employee  BIGINT,
      ideor_employee  BIGINT,
      pay_card_is_corp  SMALLINT,
      eor_employee_last_name  VARCHAR(45),
      eor_employee_first_name  VARCHAR(45),
      eor_employee_middle_initial  VARCHAR(2),
      eor_employee_ssn  VARCHAR(10),
      eor_loan_out_corp_name  VARCHAR(45),
      eor_loan_out_corp_fed_id  VARCHAR(11),
      am_employee_num  VARCHAR(15),
      ideor  BIGINT,
      eor_corp_code  VARCHAR(8),
      eor_corp_name  VARCHAR(45),
      idoffice  BIGINT,
      process_center_name  VARCHAR(45),
      office_process_center_name  VARCHAR(45),
      office_addr_line_1  VARCHAR(45),
      office_addr_line_2  VARCHAR(45),
      office_addr_city  VARCHAR(45),
      office_addr_state  VARCHAR(15),
      office_addr_zip  VARCHAR(10),
      office_addr_country  VARCHAR(25),
      office_phone  VARCHAR(20),
      idclient  BIGINT,
      client_name  VARCHAR(45),
      idproject  BIGINT,
      proj_name  VARCHAR(45),
      job_number  VARCHAR(20),
      idclient_prod_job_num  BIGINT,
      is_checks_printed  SMALLINT,
      is_sent_to_accounting  SMALLINT,
      fringe_line_pay_to_employee  SMALLINT
	
	
   )*/
   
   INSERT INTO #stt_fringes(idtc_fringe,
	idfr_fringe_line,
	idfr_fringe_type,
	idtimecard_header,
	idtimecard_day,
	idpay_sheet,
	idinvoice_group,
	idpay_card,
	idbatch,
	idinvoice,
	batch_type,
	invoice_num,
	invoice_date,
	tk1_val,
	tk2_val,
	tk3_val,
	tk4_val,
	tk5_val,
	tk6_val,
	tk7_val,
	tk8_val,
	tk9_val,
	tk10_val,
	tk1_val_fringe,
	idscheduleoccupation,
	occ_code,
	occ_description,
	fringe_type,
	fringe_sub_type,
	fringe_type_is_vacation,
	fringe_type_is_holiday,
	fringe_type_is_pension,
	fringe_type_is_welfare,
	fringe_type_is_annuity,
	fringe_type_is_401k,
	fringe_type_description,
	fringe_quantity,
	fringe_rate,
	fringe_multiplier_code,
	fringe_amount,
	idunionlocal,
	union_id,
	union_description,
	idcontract,
	contract_name,
	contract_description,
	contract_type,
	idproject_employee,
	ideor_employee,
	pay_card_is_corp,
	eor_employee_last_name,
	eor_employee_first_name,
	eor_employee_middle_initial,
	eor_employee_ssn,
	eor_loan_out_corp_name,
	eor_loan_out_corp_fed_id,
	am_employee_num,
	ideor,
	eor_corp_code,
	eor_corp_name,
	idoffice,
	process_center_name,
	office_process_center_name,
	office_addr_line_1,
	office_addr_line_2,
	office_addr_city,
	office_addr_state,
	office_addr_zip,
	office_addr_country,
	office_phone,
	idclient,
	client_name,
	idproject,
	proj_name,
	job_number,
	idclient_prod_job_num,
	is_checks_printed,
	is_sent_to_accounting,
	fringe_line_pay_to_employee)
   SELECT
   tc_fringe.tc_fringe_id,
	fr_fringe_line.Fr_fringe_line_id,
	fr_fringe_type.Fr_Fringe_type_id,
	tc_timecard_header.timecard_header_id,
	tc_timecard_day.Timecard_day_id,
	ps_pay_sheet.pay_sheet_id,
	pr_invoice_group.invoice_group_id,
	tc_timecard_header.timecard_header_id as Pay_Card_id,
	pa_batch.Batch_id,
	pr_invoice.Invoice_id,
	pa_batch.batch_type,
	pr_invoice.invoice_num,
	pr_invoice_group.pay_date AS invoice_date,
	tc_fringe.tk1_val,
	tc_fringe.tk2_val,
	tc_fringe.tk3_val,
	tc_fringe.tk4_val,
	tc_fringe.tk5_val,
	tc_fringe.tk6_val,
	tc_fringe.tk7_val,
	tc_fringe.tk8_val,
	tc_fringe.tk9_val,
	tc_fringe.tk10_val,
	tc_fringe.tk1_val_fringe,
	hg_schedule_occupation.Schedule_Occupation_id,
	hg_schedule_occupation.occ_code,
	hg_schedule_occupation.description AS occ_description,
	fr_fringe_type.fringe_type,
	fr_fringe_type.fringe_sub_type,
	ISNULL(fr_fringe_type.is_vacation,0) AS fringe_type_is_vacation,
	ISNULL(fr_fringe_type.is_holiday,0) AS fringe_type_is_holiday,
	ISNULL(fr_fringe_type.is_pension,0) AS fringe_type_is_pension,
	ISNULL(fr_fringe_type.is_welfare,0) AS fringe_type_is_welfare,
	ISNULL(fr_fringe_type.is_annuity,0) AS fringe_type_is_annuity,
	ISNULL(fr_fringe_type.is_401k,0) AS fringe_type_is_401k,
	fr_fringe_type.description AS fringe_type_description,
	tc_fringe.fringe_quantity,
	tc_fringe.fringe_rate,
	tc_fringe.multiplier_code AS fringe_multiplier_code,
	tc_fringe.fringe_amount AS fringe_amount,
	ax_union_local.Union_Local_id,
	ax_union_local.union_id,
	ax_union_local.description AS union_description,
	hg_contract.contract_id,
	hg_contract.contract_name,
	hg_contract.description AS contract_description,
	hg_contract_type.contract_type,
	NULL AS idproject_employee,
	ps_pay_sheet.eor_employee_id AS  ideor_employee,
	CASE WHEN eo_eor_employee.employee_type_id = 3 THEN 1 ELSE 0 END AS pay_card_is_corp,
	eo_eor_employee_master.last_name AS eor_employee_last_name,
	eo_eor_employee_master.first_name AS eor_employee_first_name,
	eo_eor_employee_master.middle_initial AS eor_employee_middle_initial,
	eo_eor_employee_master.ssn AS eor_employee_ssn,
	eo_eor_loan_out_corp.corp_name AS eor_loan_out_corp_name,
	eo_eor_loan_out_corp.fed_id AS eor_loan_out_corp_fed_id,
	eo_eor_employee_master.ssn AS am_employee_num,
	pr_invoice_group.eor_id,
	aa_eor.corp_code AS eor_corp_code,
	aa_eor.corp_name AS eor_corp_name,
	pr_invoice_group.Office_id,
	ax_office.Process_Center_Name,
	ax_office.Process_Center_Name AS office_process_center_name,
	ax_office.addr_line_1 AS office_addr_line_1,
	ax_office.addr_line_2 AS office_addr_line_2,
	ax_office.addr_city AS office_addr_city,
	ax_office.addr_state AS office_addr_state,
	ax_office.addr_zip AS office_addr_zip,
	ax_office.addr_country AS office_addr_country,
	ax_office.phone AS office_phone,
	pr_invoice_group.Client_id,
	cl_client.Client_Name,
	pr_invoice_group.Project_id,
	cl_project.Proj_Name,
	cl_project.job_number,
	tc_fringe.client_prod_job_num_id,
	pr_invoice_group.is_checks_printed,
	pr_invoice_group.is_sent_to_accounting,
	fr_fringe_line.is_pay_to_employee AS fringe_line_pay_to_employee
   FROM [CapsPay].tc_fringe
   INNER JOIN [CapsPay].tc_timecard_day
   ON tc_timecard_day.Timecard_day_id = tc_fringe.Timecard_day_id
   AND tc_timecard_day.Is_Deleted = 0
   AND tc_fringe.Is_Deleted = 0
   INNER JOIN [CapsPay].tc_timecard_header
   ON tc_timecard_header.timecard_header_id = tc_fringe.timecard_header_id
   AND tc_timecard_header.Is_Deleted = 0
   INNER JOIN [CapsPay].ps_pay_sheet
   ON ps_pay_sheet.pay_sheet_id = tc_timecard_header.pay_sheet_id
   AND ps_pay_sheet.Is_Deleted = 0
   INNER JOIN [CapsPay].pr_invoice_group
   ON pr_invoice_group.invoice_group_id = ps_pay_sheet.invoice_group_id
   AND pr_invoice_group.Is_Deleted = 0
   INNER JOIN [CapsPay].fr_fringe_line
   ON fr_fringe_line.Fr_fringe_line_id = tc_fringe.Fr_fringe_line_id
   INNER JOIN [CapsPay].fr_fringe_type
   ON fr_fringe_type.Fr_Fringe_type_id = fr_fringe_line.Fr_Fringe_type_id
   AND fr_fringe_type.Is_Deleted = 0
   INNER JOIN [CapsPay].aa_eor
   ON aa_eor.eor_id = pr_invoice_group.eor_id
   AND aa_eor.Is_Deleted = 0
   INNER JOIN [CapsPay].pa_batch
   ON pa_batch.Batch_id = tc_timecard_header.batch_id
   AND pa_batch.Is_Deleted = 0
   INNER JOIN [CapsPay].cl_project
   ON cl_project.project_id = pa_batch.project_id
   INNER JOIN [CapsPay].cl_client
   ON cl_client.client_id = cl_project.client_id
   INNER JOIN [CapsPay].pr_invoice
   ON pr_invoice.Invoice_Id = pa_batch.invoice_id
   AND pr_invoice.Is_Deleted = 0
   INNER JOIN [CapsPay].eo_eor_employee
   ON eo_eor_employee.eor_employee_id = ps_pay_sheet.eor_employee_id
   AND eo_eor_employee.Is_Deleted = 0
   INNER JOIN [CapsPay].eo_eor_employee_master
   ON eo_eor_employee.eor_employee_master_id = eo_eor_employee_master.Eor_Employee_Master_Id
   AND eo_eor_employee_master.Is_Deleted = 0
   JOIN capspay.aa_employee_type ON aa_employee_type.employee_type_id = eo_eor_employee.employee_type_id
   LEFT JOIN [CapsPay].hg_schedule_occupation
   ON hg_schedule_occupation.Schedule_Occupation_Id = COALESCE(tc_fringe.Schedule_Occupation_Id,tc_timecard_day.Schedule_Occupation_Id)
   AND hg_schedule_occupation.Is_Deleted = 0
   LEFT JOIN [CapsPay].hg_schedule
   ON hg_schedule.Schedule_Id = hg_schedule_occupation.Schedule_Id
   AND hg_schedule.Is_Deleted = 0
   LEFT JOIN [CapsPay].hg_union_contract
   ON hg_union_contract.Union_Contract_Id = hg_schedule.Union_Contract_Id
   LEFT JOIN [CapsPay].ax_union_local
   ON ax_union_local.Union_Local_Id = hg_union_contract.Union_local_Id
   AND ax_union_local.Is_Deleted = 0
   LEFT JOIN [CapsPay].hg_contract
   ON hg_contract.contract_id = hg_union_contract.contract_id
   AND hg_contract.Is_Deleted = 0
   LEFT JOIN [CapsPay].Hg_Contract_Type
	on hg_contract.Contract_Type_Id = hg_contract_type.Contract_type_id
   LEFT JOIN [CapsPay].ax_office
   ON ax_office.office_id = COALESCE(pr_invoice_group.Invoice_office_Id,pa_batch.Invoice_Office_Id)
   LEFT JOIN [CapsPay].eo_eor_loan_out_corp
   ON eo_eor_loan_out_corp.eor_loan_out_corp_id = ps_pay_sheet.eor_loan_out_corp_id
   AND eo_eor_loan_out_corp.Is_Deleted = 0
   WHERE (aa_eor.eor_Id = @ideor)
   AND (ISNULL(CONVERT(VARCHAR,@idinvoice_group_from),'') = '' OR (pr_invoice_group.invoice_group_id >= @idinvoice_group_from AND pr_invoice_group.invoice_group_id <= @idinvoice_group_to))
   AND (ISNULL(CONVERT(VARCHAR,@idinvoice_from),'') = '' OR (pr_invoice.Invoice_id >= @idinvoice_from AND pr_invoice.Invoice_id <= @idinvoice_to))
   AND (ISNULL(CONVERT(VARCHAR,@invoice_number_from),'') = '' OR (pr_invoice.invoice_num >= @invoice_number_from AND pr_invoice.invoice_num <= @invoice_number_to))
   AND (ISNULL(CONVERT(VARCHAR,@idbatch_from),'') = '' OR (pa_batch.Batch_id >= @idbatch_from AND pa_batch.Batch_id <= @idbatch_to))
   AND (ISNULL(CONVERT(VARCHAR,@client_name_from),'') = '' 
			OR (cl_client.client_id IN (SELECT *
                                                       FROM   #tmp_client_id)))
   AND (ISNULL(CONVERT(VARCHAR,@proj_name_from),'') = '' OR (cl_project.Proj_Name >= @proj_name_from AND cl_project.Proj_Name <= @proj_name_to))
   AND (ISNULL(CONVERT(VARCHAR,@invoicedate_from),'') = '' OR (pr_invoice_group.pay_date >= @invoicedate_from AND pr_invoice_group.pay_date <= @invoicedate_to))
   AND (ISNULL(CONVERT(VARCHAR,@checkdate_from),'') = '' OR (ps_pay_sheet.pay_date >= @checkdate_from AND ps_pay_sheet.pay_date <= @checkdate_to))
   AND (ISNULL(CONVERT(VARCHAR,@union_id_from),'') = '' OR (ax_union_local.union_id >= @union_id_from AND ax_union_local.union_id <= @union_id_to))
   AND (ISNULL(CONVERT(VARCHAR,@contract_name_from),'') = '' OR (hg_contract.contract_name >= @contract_name_from AND hg_contract.contract_name <= @contract_name_to))
   AND (ISNULL(CONVERT(VARCHAR,@idoffice_from),'') = '' OR (pr_invoice_group.invoice_office_id >= @idoffice_from AND pr_invoice_group.invoice_office_id <= @idoffice_to))
   AND (ISNULL(CONVERT(VARCHAR,@process_center_name_from),'') = '' OR (ax_office.Process_Center_Name >= @process_center_name_from AND ax_office.Process_Center_Name <= @process_center_name_to))
   AND (ISNULL(CONVERT(VARCHAR,@idclient_from),'') = '' 
   OR 
   (cl_client.client_id IN (SELECT *
                                                       FROM   #tmp_client_id))
													   )
   AND (ISNULL(CONVERT(VARCHAR,@idproject_from),'') = '' 
		OR (cl_project.project_id IN (SELECT *
                                                          FROM   #tmp_project_id))
	)
   AND (ISNULL(CONVERT(VARCHAR,@idunionlocal_from),'') = '' 
			OR (ax_union_local.union_local_id IN (SELECT *
                                                          FROM   #tmp_union_local_id))
	)
   AND (ISNULL(CONVERT(VARCHAR,@idcontract_from),'') = '' OR (tc_timecard_header.contract_id >= @idcontract_from AND tc_timecard_header.contract_id <= @idcontract_to))
   AND (pr_invoice_group.is_sent_to_accounting = 1
   OR
				(
				(@idinvoice_group_from IS NOT NULL AND @idinvoice_group_from = @idinvoice_group_to)
   OR (@invoice_number_from IS NOT NULL AND @invoice_number_from = @invoice_number_to)
   OR (@idbatch_from IS NOT NULL AND @idbatch_from = @idbatch_to)))	
		
END

GO
GRANT EXECUTE ON  [CapsPay].[rp_stt_fringes_v3] TO [db_executor]
GO
