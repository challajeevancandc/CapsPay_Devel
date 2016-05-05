SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [CapsPay].[rp_stt_fringes_v2] @ideor                    VARCHAR(50),
                                          @idinvoice_group_from     VARCHAR(50),
                                          @idinvoice_group_to       VARCHAR(50),
                                          @idinvoice_from           VARCHAR(50),
                                          @idinvoice_to             VARCHAR(50),
                                          @invoice_number_from      VARCHAR(50),
                                          @invoice_number_to        VARCHAR(50),
                                          @idbatch_from             VARCHAR(50),
                                          @idbatch_to               VARCHAR(50),
                                          @idoffice_from            VARCHAR(50),
                                          @idoffice_to              VARCHAR(50),
                                          @process_center_name_from VARCHAR(50),
                                          @process_center_name_to   VARCHAR(50),
                                          @idclient_from            VARCHAR(50),
                                          @idclient_to              VARCHAR(50),
                                          @client_name_from         VARCHAR(100),
                                          @client_name_to           VARCHAR(100),
                                          @idproject_from           VARCHAR(50),
                                          @idproject_to             VARCHAR(50),
                                          @proj_name_from           VARCHAR(50),
                                          @proj_name_to             VARCHAR(50),
                                          @idunionlocal_from        VARCHAR(50),
                                          @idunionlocal_to          VARCHAR(50),
                                          @union_id_from            VARCHAR(50),
                                          @union_id_to              VARCHAR(50),
                                          @idcontract_from          VARCHAR(50),
                                          @idcontract_to            VARCHAR(50),
                                          @contract_name_from       VARCHAR(50),
                                          @contract_name_to         VARCHAR(50),
                                          @invoicedate_from         VARCHAR(50),
                                          @invoicedate_to           VARCHAR(50),
                                          @checkdate_from           VARCHAR(50),
                                          @checkdate_to             VARCHAR(50)
AS

	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

BEGIN
	----------------------------------------------------------------------------------------------------
	-- Temp tables	
	IF OBJECT_ID('tempdb..#tmpPCCostCodes') IS NOT NULL
	   DROP TABLE #tmpPCCostCodes
	
	IF OBJECT_ID('tempdb..#tmpNullFringeCostCodes') IS NOT NULL
	   DROP TABLE #tmpNullFringeCostCodes
	
	IF OBJECT_ID('tempdb..#tmpFringeCostCodes') IS NOT NULL
	   DROP TABLE #tmpFringeCostCodes  

	IF OBJECT_ID('tempdb..#tmpFringes') IS NOT NULL
	   DROP TABLE #tmpFringes

	IF OBJECT_ID('tempdb..#tmpMultiFringeCodes') IS NOT NULL
	   DROP TABLE #tmpMultiFringeCodes

	IF OBJECT_ID('tempdb..#tmpRateGroup') IS NOT NULL
	   DROP TABLE #tmpRateGroup

	IF OBJECT_ID('tempdb..#tmpRateGroupByPayCard') IS NOT NULL
	   DROP TABLE #tmpRateGroupByPayCard
	----------------------------------------------------------------------------------------------------
	
	CREATE TABLE #tmpPCCostCodes 
	(ideor VARCHAR(50),
	 idcost_group BIGINT,
	 idtimecard_header BIGINT,
	 tk1_val VARCHAR(20),
	 idcat_type BIGINT)    
	CREATE INDEX ix_tmpPCCostCodes ON #tmpPCCostCodes(idTimecard_header)


	CREATE TABLE #tmpNullFringeCostCodes
	(idTimecard_header BIGINT, 
	 idtc_fringe BIGINT,
	 tk1_val_pcg VARCHAR(20),
	 tk1_val_cgo VARCHAR(20),
	 tk1_val_tcf VARCHAR(20),
	 tk1_val_fringe_tcf VARCHAR(20),
	 overhead_type VARCHAR(10))
	CREATE INDEX IX_#tmpNullFringeCostCodes ON #tmpNullFringeCostCodes(idTimecard_header, idtc_fringe)

	
	CREATE TABLE #tmpFringeCostCodes
	(idfr_fringe_type BIGINT, 
	 idBatch BIGINT,
	 tk1_val_fringe VARCHAR(20))
	CREATE INDEX IX_tmpFringeCostCodes ON #tmpFringeCostCodes(idfr_fringe_type, idBatch)

	CREATE TABLE #tmpFringes
	(fringe_code VARCHAR(50), 
	 fringe_description VARCHAR(255),
	 idfr_fringe_line BIGINT,
	 idfr_fringe_rule BIGINT,
	 idfr_fringe_type BIGINT,
	 pay_type_code VARCHAR(15),
	 effective_date DATETIME,
	 expiry_date DATE,
	 amount DECIMAL(9,6))
	CREATE INDEX IX_tmpFringes ON #tmpFringes(idfr_fringe_line, idfr_fringe_rule, idfr_fringe_type)

	CREATE TABLE #tmpMultiFringeCodes
	(pay_type_code VARCHAR(15), 
	idfr_fringe_rule BIGINT,
	cnt INT)
	CREATE INDEX IX_tmpMultiFringeCodes ON #tmpMultiFringeCodes(idfr_fringe_rule)

	CREATE TABLE #tmpRateGroup
	(fringe_code VARCHAR(50), 
		 fringe_description VARCHAR(255),
		 idfr_fringe_line BIGINT,
		 idfr_fringe_rule BIGINT,
		 idfr_fringe_type BIGINT,
		 pay_type_code VARCHAR(15),
		 effective_date DATETIME,
		 expiry_date DATE,
		 amount DECIMAL(9,6))
	CREATE INDEX IX_tmpRateGroup ON #tmpRateGroup(idfr_fringe_line, idfr_fringe_rule, idfr_fringe_type)

	CREATE TABLE #tmpRateGroupByPayCard
	(idpay_card BIGINT, rate_group VARCHAR(25))

	CREATE INDEX IX_tmpRateGroupByPayCard ON #tmpRateGroupByPayCard(idpay_card, rate_group)


INSERT INTO #stt_fringes
(
	idtc_fringe,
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
	fringe_line_pay_to_employee,
	idfr_fringe_rule,
	pay_type_code, 
	effective_date,
	idcost_group
)
SELECT
	tc_fringe.tc_fringe_id,
	fr_fringe_line.Fr_fringe_line_id,
	fr_fringe_type.Fr_Fringe_type_id,
	tc_timecard_header.timecard_header_id,
	tc_fringe.Timecard_day_id,
--	tc_timecard_day.idTimecard_day,
	ps_pay_sheet.pay_sheet_id,
	pr_invoice_group.invoice_group_id,
--	pc_pay_card.idPay_Card,
	tc_timecard_header.timecard_header_id as idpay_card,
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
	hg_schedule_occupation.Schedule_Occupation_Id,
	hg_schedule_occupation.occ_code,
	hg_schedule_occupation.description AS occ_description,
--	hg_schedule_occupation.occ_code as occ_code,
--	hg_schedule_occupation.description as occ_description,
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
--	tc_timecard_header.union_id,
	ax_union_local.union_id,
	ax_union_local.description AS union_description,
--	tc_timecard_header.idContract,
	hg_contract.contract_id,
	hg_contract.contract_name,
	hg_contract.description AS contract_description,
	hg_contract_type.contract_type,
	ps_pay_sheet.project_employee_id AS idproject_employee,
	ps_pay_sheet.eor_employee_id AS  ideor_employee,
	-- pc_pay_card.is_corp AS pay_card_is_corp,
	em_employee.is_corp_ind AS pay_card_is_corp,
	eo_eor_employee_master.last_name AS eor_employee_last_name,
	eo_eor_employee_master.first_name AS eor_employee_first_name,
	eo_eor_employee_master.middle_initial AS eor_employee_middle_initial,
	eo_eor_employee_master.ssn AS eor_employee_ssn,
	eo_eor_loan_out_corp.corp_name AS eor_loan_out_corp_name,
	eo_eor_loan_out_corp.fed_id AS eor_loan_out_corp_fed_id,
	em_employee.am_employee_num AS am_employee_num,		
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
	fr_fringe_line.is_pay_to_employee AS fringe_line_pay_to_employee,
	fr_fringe_line.fr_fringe_rule_id,
	fr_fringe_line.pay_type_code,
	tc_fringe.fringe_effective_date,
	COALESCE(cl_project.cost_group_id, cl_client.cost_group_id) idcost_group
FROM -- pc_pay_card	INNER JOIN 
	pa_batch
		--ON pc_pay_card.batch_id = pa_batch.batch_id
		--	AND pc_pay_card.Is_Deleted = 0
		--	AND pa_batch.Is_Deleted = 0
	INNER JOIN cl_project
		ON pa_batch.project_id = cl_project.project_id
		and pa_batch.Is_Deleted = 0
	INNER JOIN cl_client
		ON cl_project.client_id = cl_client.client_id
	INNER JOIN pr_invoice
		ON pa_batch.invoice_id = pr_invoice.invoice_id
			AND pr_invoice.Is_Deleted = 0
	INNER JOIN pr_invoice_group
		ON pr_invoice.invoice_group_id = pr_invoice_group.invoice_group_id
			AND pr_invoice_group.Is_Deleted = 0
	INNER JOIN tc_timecard_header
		ON pa_batch.Batch_id = tc_timecard_header.Batch_id
-- 		ON pc_pay_card.idTimecard_header = tc_timecard_header.idTimecard_header
			AND tc_timecard_header.Is_Deleted = 0
	INNER JOIN ps_pay_sheet
		ON tc_timecard_header.pay_sheet_id = ps_pay_sheet.pay_sheet_id
			AND ps_pay_sheet.Is_Deleted = 0
/*	INNER JOIN tc_timecard_day
		ON tc_timecard_header.idtimecard_header = tc_timecard_day.idtimecard_header
			AND tc_timecard_day.Is_Deleted = 0
*/	INNER JOIN tc_fringe
		ON tc_timecard_header.timecard_header_id = tc_fringe.timecard_header_id
--			and tc_timecard_day.idTimecard_day = tc_fringe.idTimecard_day
			AND tc_fringe.Is_Deleted = 0
	INNER JOIN fr_fringe_line
		ON fr_fringe_line.Fr_fringe_line_id = tc_fringe.Fr_fringe_line_id
	INNER JOIN fr_fringe_type
		ON fr_fringe_type.Fr_Fringe_type_id = fr_fringe_line.Fr_Fringe_type_id
		AND fr_fringe_type.Is_Deleted = 0		
	INNER JOIN aa_eor
		ON pr_invoice_group.eor_id = aa_eor.eor_id
	LEFT JOIN hg_schedule_occupation
		ON hg_schedule_occupation.Schedule_Occupation_id = tc_fringe.Schedule_Occupation_id
--		ON hg_schedule_occupation.idScheduleOccupation = COALESCE(tc_fringe.idScheduleOccupation,tc_timecard_day.idScheduleOccupation)
	LEFT JOIN hg_schedule
		ON hg_schedule.Schedule_id = hg_schedule_occupation.Schedule_id
	LEFT JOIN hg_union_contract
		ON hg_union_contract.Union_Contract_id = hg_schedule.Union_Contract_id
	LEFT JOIN ax_union_local
		ON ax_union_local.Union_Local_id = hg_union_contract.Union_local_id
	LEFT JOIN hg_contract
		ON hg_contract.contract_id = hg_union_contract.contract_id
	LEFT JOIN hg_contract_type
		ON hg_contract_type.contract_type_id = hg_contract.contract_type_id
	LEFT JOIN ax_office
		ON pr_invoice_group.office_id = ax_office.office_id
	LEFT JOIN eo_eor_employee
		ON ps_pay_sheet.eor_employee_id = eo_eor_employee.eor_employee_id
	LEFT JOIN eo_eor_employee_master
		ON eo_eor_employee_master.eor_employee_master_id = eo_eor_employee.eor_employee_master_id
	LEFT JOIN eo_eor_loan_out_corp
		ON ps_pay_sheet.eor_loan_out_corp_id = eo_eor_loan_out_corp.eor_loan_out_corp_id
	LEFT JOIN em_project_employee
		ON ps_pay_sheet.project_employee_id = em_project_employee.Project_employee_id
	LEFT JOIN em_employee
		ON em_employee.Employee_id = em_project_employee.Employee_id
WHERE (aa_eor.eor_id = @ideor)
	AND (@idinvoice_group_from IS NULL OR (pr_invoice_group.invoice_group_id >= @idinvoice_group_from AND pr_invoice_group.invoice_group_id <= @idinvoice_group_to))
 	AND (@idinvoice_from IS NULL OR (pr_invoice.invoice_id >= @idinvoice_from AND pr_invoice.invoice_id <= @idinvoice_to))
 	AND (@invoice_number_from IS NULL OR (pr_invoice.invoice_num >= @invoice_number_from AND pr_invoice.invoice_num <= @invoice_number_to))
 	AND (@idbatch_from IS NULL OR (pa_batch.Batch_id >= @idbatch_from AND pa_batch.Batch_id <= @idbatch_to))
  	AND (@client_name_from IS NULL OR (cl_client.am_customer_num >= @client_name_from AND cl_client.am_customer_num <= @client_name_to))
	AND (@proj_name_from IS NULL OR (cl_project.Proj_Name >= @proj_name_from AND cl_project.Proj_Name <= @proj_name_to))	
 	AND (@invoicedate_from IS NULL OR (pr_invoice_group.pay_date >= @invoicedate_from AND pr_invoice_group.pay_date <= @invoicedate_to))
  	AND (@idoffice_from IS NULL OR (pr_invoice_group.office_id >= @idoffice_from AND pr_invoice_group.office_id <= @idoffice_to))
  	AND (@process_center_name_from IS NULL OR (ax_office.process_center_name >= @process_center_name_from AND ax_office.process_center_name <= @process_center_name_to))
  	AND (@idclient_from IS NULL OR (pr_invoice_group.client_id >= @idclient_from AND pr_invoice_group.client_id <= @idclient_to))
	AND (@idproject_from IS NULL OR (pr_invoice_group.project_id >= @idproject_from AND pr_invoice_group.project_id <= @idproject_to))
  	AND (@idunionlocal_from IS NULL OR (ax_union_local.union_local_id >= @idunionlocal_from AND ax_union_local.union_local_id <= @idunionlocal_to))
  	AND (@union_id_from IS NULL OR (ax_union_local.union_id >= @union_id_from AND ax_union_local.union_id <= @union_id_to))
  	AND (@idcontract_from IS NULL OR (tc_timecard_header.contract_id >= @idcontract_from AND tc_timecard_header.contract_id <= @idcontract_to))
  	AND (@contract_name_from IS NULL OR (hg_contract.contract_name >= @contract_name_from AND hg_contract.contract_name <= @contract_name_to))
 	AND (@checkdate_from IS NULL OR (ps_pay_sheet.pay_date >= @checkdate_from AND ps_pay_sheet.pay_date <= @checkdate_to))
	AND (
		pr_invoice_group.is_sent_to_accounting = 1
		OR
				(
				(@idinvoice_group_from IS NOT NULL AND @idinvoice_group_from = @idinvoice_group_to)
				OR (@invoice_number_from IS NOT NULL AND @invoice_number_from = @invoice_number_to)
				OR (@idbatch_from IS NOT NULL AND @idbatch_from = @idbatch_to)
				)	
		);
/*		
/* 2014-10-20 - ticket: 3415 */
	INSERT INTO #tmpPCCostCodes(ideor,idcost_group,idtimecard_header,tk1_val)
	SELECT DISTINCT f.ideor, f.idcost_group, pcg.idtimecard_header, pcg.tk1_val 
	FROM pc_pay_card_gross pcg JOIN #stt_fringes f ON pcg.idtimecard_header = f.idtimecard_header;
	
	/*Added to the create table statement
	ALTER TABLE #tmpPCCostCodes ADD COLUMN idcat_type BIGINT;*/
	
/* 2014-10-26 temporary disable updates */
	UPDATE #tmpPCCostCodes SET idcat_type = dbo.fn_get_idcat_type(tk1_val, ideor, idcost_group);
/* */
/* 2014-10-27: temporarily disable update */
	
	UPDATE #stt_fringes
	SET tk1_val = (Select Min(#tmpPCCostCodes.tk1_val) From #tmpPCCostCodes
	               Where #stt_fringes.idtimecard_header = #tmpPCCostCodes.idtimecard_header)
	From #stt_fringes --JOIN #tmpPCCostCodes ON #stt_fringes.idtimecard_header = #tmpPCCostCodes.idtimecard_header
	WHERE #stt_fringes.tk1_val_fringe IS NULL;
/* */ 
 
/* 2014-10-17 - ticket: 3415 */	

	INSERT INTO #tmpNullFringeCostCodes
	SELECT 	DISTINCT zz.idTimecard_header, zz.idtc_fringe,
		pcg.tk1_val AS tk1_val_pcg,
		COALESCE(cgo.tk1_val,'') AS tk1_val_cgo, 
		tcb.tk1_val AS tk1_val_tcf, 
		tcb.tk1_val_fringe AS tk1_val_fringe_tcf, 
		coh.overhead_type
	FROM #stt_fringes zz
	INNER JOIN tc_fringe tcb 
	    ON tcb.idtc_fringe = zz.idtc_fringe 
	    AND tcb.Is_Deleted = 0
	JOIN fr_fringe_line fl ON fl.idfr_fringe_line  = zz.idfr_fringe_line 
		AND fl.Is_Deleted = 0
	JOIN pc_pay_card_gross pcg ON zz.idTimecard_header = pcg.idTimecard_header
		AND pcg.Is_Deleted = 0
	JOIN cc_overhead_type coh ON coh.ideor = zz.ideor
		AND coh.overhead_type = fl.overhead_type
		AND coh.Is_Deleted = 0
	JOIN cc_cost_group_overhead cgo 
		   ON cgo.ideor = zz.ideor 
		   AND cgo.idcost_group = zz.idcost_group
		   AND coh.idoverhead_type = cgo.idoverhead_type
		   AND cgo.Is_Deleted = 0
	JOIN cc_cost_code cc ON zz.ideor = cc.ideor AND cc.Is_Deleted = 0 
		   AND cc.tk1_val = COALESCE(zz.tk1_val,'')
	JOIN cc_cost_group_detail cgd ON cgd.idcost_group = cgo.idcost_group AND cgd.Is_Deleted = 0
		   AND cgo.idCat_type = cgd.idCat_type AND cgo.Is_Deleted = 0
		   AND cc.idcost_code = cgd.idcost_code 
	WHERE tcb.Is_Deleted = 0;

	/* 2014-10-26: temporarily disable until optimized */
	UPDATE #stt_fringes	
	SET tk1_val_fringe = #tmpNullFringeCostCodes.tk1_val_cgo
	From #stt_fringes JOIN #tmpNullFringeCostCodes ON #stt_fringes.idtc_fringe = #tmpNullFringeCostCodes.idtc_fringe
	WHERE #stt_fringes.tk1_val_fringe IS NULL;
/* 2014-11-05 : readded column idcost_group to the output table:  now used by cost code report */
	ALTER TABLE #stt_fringes DROP COLUMN  idcat_type2;
/* end 2014-10-17 - ticket: 3415 */


	INSERT INTO #tmpFringeCostCodes
	SELECT DISTINCT idfr_fringe_type, idBatch, tk1_val_fringe
		FROM  #stt_fringes
	WHERE tk1_val_fringe IS NOT NULL;
	--ISNULL(tk1_val_fringe, '') != '';

	UPDATE #stt_fringes
	SET tk1_val_fringe = #tmpFringeCostCodes.tk1_val_fringe
	FROM #stt_fringes JOIN #tmpFringeCostCodes
	ON #stt_fringes.idBatch = #tmpFringeCostCodes.idBatch 
	AND #stt_fringes.idfr_fringe_type = #tmpFringeCostCodes.idfr_fringe_type
	WHERE ISNULL(#stt_fringes.tk1_val_fringe, '') = '';


/* */
-- ------------------------------------------------------	
-- -----------------------------------------------------------------------------
-- Ticket: #2634
-- 2014-09-22:  Rate changes made to one contract rate needs to cause the 
--	entire group to follow the contract rate change
	
--	Added the following 4 fields to the output table
--	idfr_fringe_rule BIGINT
--	pay_type_code VARCHAR(15)
--	effective_date DATETIME
--	rate_group VARCHAR(25)
-- ------------------------------------------------------
-- 1.) get a list of all fringes used in this fringe rule
INSERT INTO #tmpFringes
SELECT DISTINCT fr.fringe_code, 
	fr.fringe_description, 
	fl.idfr_fringe_line, 
	f.idfr_fringe_rule, 
	fl.idfr_fringe_type, 
	fl.pay_type_code, 
	f.effective_date, 
	fd.expiry_date, 
	fd.amount
 FROM #stt_fringes f
 JOIN fr_fringe_line fl 
	ON f.idfr_fringe_line = fl.idfr_Fringe_line
 JOIN fr_fringe_line_detail fd ON fl.idfr_fringe_line  = fd.idfr_fringe_line
	AND fl.Is_Deleted = 0
	AND fd.Is_Deleted = 0
	AND f.effective_date = fd.effective_date
 JOIN fr_fringe_rule fr ON fl.idfr_fringe_rule = fr.idfr_fringe_rule
	AND fr.Is_Deleted = 0
AND fl.Is_Deleted = 0 AND fd.Is_Deleted = 0 -- WHERE fr.idfr_fringe_rule = 339 -- 622
--ORDER BY f.idfr_fringe_rule, f.idfr_fringe_line, pay_type_code, f.effective_date;
-- ----------------------------------------------------------
-- ----------------------------------------------------------
-- 2.) get a list of all fringes that are have multiple rates

INSERT INTO #tmpMultiFringeCodes
SELECT pay_type_code, idfr_fringe_rule, COUNT(*) AS cnt
FROM #tmpFringes
GROUP BY pay_type_code, idfr_fringe_rule
HAVING COUNT(*) > 1;
-- select * from #tmpMultiFringeCodes;
-- ----------------------------------------------------------
-- ----------------------------------------------------------
-- 3.) get rate groups

INSERT INTO #tmpRateGroup
SELECT #tmpFringes.*
FROM #tmpFringes JOIN #tmpMultiFringeCodes ON #tmpFringes.pay_type_code = #tmpMultiFringeCodes.pay_type_code
	AND #tmpFringes.idfr_fringe_rule = #tmpMultiFringeCodes.idfr_fringe_rule;

UPDATE #stt_fringes
SET rate_group = f.fringe_rate
FROM #stt_fringes f
JOIN #tmpRateGroup rg ON f.idfr_fringe_rule = rg.idfr_fringe_rule
AND f.idfr_fringe_line = rg.idfr_fringe_line
AND f.effective_date = rg.effective_date

-- select * from #stt_fringes;
-- ----------------------------------------------------------
-- ----------------------------------------------------------
-- 4.) set rate groups based on pay card

INSERT INTO #tmpRateGroupByPayCard
SELECT DISTINCT idpay_card, rate_group
FROM #stt_fringes 
WHERE rate_group IS NOT NULL;

UPDATE #stt_fringes
SET rate_group = pc.rate_group
FROM #stt_fringes f
	JOIN #tmpRateGroupByPayCard pc ON f.idpay_card = pc.idpay_card
WHERE f.rate_group IS NULL;
-- ----------------------------------------------------------
-- ----------------------------------------------------------
-- 5.) set rate groups any remaining null or empty rate group
UPDATE #stt_fringes
SET rate_group = fringe_rate
WHERE rate_group IS NULL;

*/
	--------------------------------------------------------------------------------------------------
	-- Drop Temp tables	
	IF OBJECT_ID('tempdb..#tmpPCCostCodes') IS NOT NULL
	   DROP TABLE #tmpPCCostCodes
	
	IF OBJECT_ID('tempdb..#tmpNullFringeCostCodes') IS NOT NULL
	   DROP TABLE #tmpNullFringeCostCodes
	
	IF OBJECT_ID('tempdb..#tmpFringeCostCodes') IS NOT NULL
	   DROP TABLE #tmpFringeCostCodes  

	IF OBJECT_ID('tempdb..#tmpFringes') IS NOT NULL
	   DROP TABLE #tmpFringes

	IF OBJECT_ID('tempdb..#tmpMultiFringeCodes') IS NOT NULL
	   DROP TABLE #tmpMultiFringeCodes

	IF OBJECT_ID('tempdb..#tmpRateGroup') IS NOT NULL
	   DROP TABLE #tmpRateGroup

	IF OBJECT_ID('tempdb..#tmpRateGroupByPayCard') IS NOT NULL
	   DROP TABLE #tmpRateGroupByPayCard
	--------------------------------------------------------------------------------------------------

END


GO
GRANT EXECUTE ON  [CapsPay].[rp_stt_fringes_v2] TO [db_executor]
GO
