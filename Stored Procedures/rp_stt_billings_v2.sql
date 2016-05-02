--IF EXISTS(SELECT 1 FROM INFORMATION_SCHEMA.ROUTINES WHERE ROUTINE_SCHEMA = 'CapsPay' AND ROUTINE_NAME = 'rp_stt_billings_v2')
--	DROP PROCEDURE [CapsPay].[rp_stt_earnings_v2];

-- SELECT * FROM INFORMATION_SCHEMA.COLUMNS WHERE column_name like '%client_prod_job_num_id%' order by table_name;


SET Ansi_nulls ON
Go

SET Quoted_identifier OFF
Go

ALTER PROCEDURE [CapsPay].[rp_stt_billings_v2] @P_eor                    VARCHAR(50),
                                           @P_invoice_group_from     VARCHAR(50),
                                           @P_invoice_group_to       VARCHAR(50),
                                           @P_invoice_from           VARCHAR(50),
                                           @P_invoice_to             VARCHAR(50),
                                           @P_invoice_number_from      VARCHAR(50),
                                           @P_invoice_number_to        VARCHAR(50),
                                           @P_batch_from             VARCHAR(50),
                                           @P_batch_to               VARCHAR(50),
                                           @P_office_from            VARCHAR(50),
                                           @P_office_to              VARCHAR(50),
                                           @P_process_center_name_from VARCHAR(50),
                                           @P_process_center_name_to   VARCHAR(50),
                                           @P_client_from            VARCHAR(50),
                                           @P_client_to              VARCHAR(50),
                                           @P_client_name_from         VARCHAR(50),
                                           @P_client_name_to           VARCHAR(50),
                                           @P_project_from           VARCHAR(50),
                                           @P_project_to             VARCHAR(50),
                                           @P_proj_name_from           VARCHAR(50),
                                           @P_proj_name_to             VARCHAR(50),
                                           @P_unionlocal_from        VARCHAR(50),
                                           @P_unionlocal_to          VARCHAR(50),
                                           @P_union_id_from            VARCHAR(50),
                                           @P_union_id_to              VARCHAR(50),
                                           @P_contract_from          VARCHAR(50),
                                           @P_contract_to            VARCHAR(50),
                                           @P_contract_name_from       VARCHAR(50),
                                           @P_contract_name_to         VARCHAR(50),
                                           @P_invoicedate_from         VARCHAR(50),
                                           @P_invoicedate_to           VARCHAR(50),
                                           @P_checkdate_from           VARCHAR(50),
                                           @P_checkdate_to             VARCHAR(50)
AS
  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      -- --------------------------------------------------------------------------------
      -- Testing
      /*

	  btax, bfee, bwc

       rp_stt_billings_v2
      1, -- ideor                  
      NULL, -- idinvoice_group_from
      NULL, -- idinvoice_group_to  
      NULL, -- idinvoice_from      
      NULL, -- idinvoice_to        
      '1000499689', -- invoice_number_from  
      '1000499689', -- invoice_number_to    
      NULL, -- idbatch_from             
      NULL, -- idbatch_to               
      NULL, -- idoffice_from            
      NULL, -- idoffice_to              
      NULL, -- process_center_name_from 
      NULL, -- process_center_name_to   
      NULL, -- idclient_from            
      NULL, -- idclient_to              
      NULL, -- client_name_from         
      NULL, -- client_name_to           
      NULL, -- idproject_from           
      NULL, -- idproject_to             
      NULL, -- proj_name_from           
      NULL, -- proj_name_to             
      NULL, -- idunionlocal_from        
      NULL, -- idunionlocal_to          
      NULL, -- union_id_from            
      NULL, -- union_id_to              
      NULL, -- idcontract_from          
      NULL, -- idcontract_to            
      NULL, -- contract_name_from       
      NULL, -- contract_name_to         
      NULL, -- invoicedate_from         
      NULL, -- invoicedate_to           
      NULL, -- checkdate_from           
      NULL -- checkdate_to             
      
      */
      INSERT INTO #stt_billings
                  (idtimecard_billing,
                   idtimecard_header,
                   idpay_sheet,
                   pay_sheet_pay_date,
                   idinvoice_group,
                   idpay_card,
                   idbatch,
                   idinvoice,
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
                   occ_code,
                   occ_description,
                   idfee_type,
                   fee_type,
                   fee_description,
                   idoverhead_type,
                   idtax_type,
                   tax_type,
                   tax_type_overhead_type,
                   tax_type_mastertax_code,
                   tax_type_description,
                   tax_type_state,
                   tax_type_is_employer,
                   tax_type_is_fed,
                   tax_type_is_state,
                   tax_type_is_local,
                   idwc_code,
                   iddeduction_type,
                   deduction_type,
                   deduction_type_description,
                   work_date,
                   work_state,
                   line_type,
                   billing_description,
                   amount,
                   fee_amount,
                   tax_amount,
                   wc_amount,
                   deduction_amount,
                   er_fica,
                   er_medicare,
                   ee_fica,
                   ee_medicare,
                   er_futa,
                   er_suta,
                   ee_futa,
                   ee_suta,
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
                   is_sent_to_accounting)
      SELECT     -- Tc_timecard_billing.timecard_billing_id,
				 COALESCE(btax.timecard_billing_tax_id, bfee.timecard_billing_fee_id, bwc.timecard_billing_workers_comp_id) AS timecard_billing_id,
                 Tc_timecard_header.timecard_header_id,
                 Ps_pay_sheet.pay_sheet_id,
                 Ps_pay_sheet.pay_date AS pay_sheet_pay_date,
                 Pr_invoice_group.invoice_group_id,
                 -- Pc_pay_card.pay_card_id,
				 Tc_timecard_header.timecard_header_id AS pay_card_id,
                 Pa_batch.batch_id,
                 Pr_invoice.invoice_id,
                 Pr_invoice.invoice_num,
                 Pr_invoice_group.pay_date AS invoice_date,
                 LTRIM(RTRIM(COALESCE(btax.tk1_val, bfee.tk1_val, bwc.tk1_val))) AS TK1_val,
                 LTRIM(RTRIM(COALESCE(btax.tk2_val, bfee.tk2_val, bwc.tk2_val))) AS tk2_val,
                 LTRIM(RTRIM(COALESCE(btax.tk3_val, bfee.tk3_val, bwc.tk3_val))) AS tk3_val,
                 LTRIM(RTRIM(COALESCE(btax.tk4_val, bfee.tk4_val, bwc.tk4_val))) AS tk4_val,
                 LTRIM(RTRIM(COALESCE(btax.tk5_val, bfee.tk5_val, bwc.tk5_val))) AS tk5_val,
                 LTRIM(RTRIM(COALESCE(btax.tk6_val, bfee.tk6_val, bwc.tk6_val))) AS tk6_val,
                 LTRIM(RTRIM(COALESCE(btax.tk7_val, bfee.tk7_val, bwc.tk7_val))) AS tk7_val,
                 LTRIM(RTRIM(COALESCE(btax.tk8_val, bfee.tk8_val, bwc.tk8_val))) AS tk8_val,
                 LTRIM(RTRIM(COALESCE(btax.tk9_val, bfee.tk9_val, bwc.tk9_val))) AS tk9_val,
                 LTRIM(RTRIM(COALESCE(btax.tk10_val, bfee.tk10_val, bwc.tk10_val))) AS tk10_val,
                 CASE
                   WHEN btcd.Timecard_billing_Deduction_id is not null THEN
                     COALESCE(LTRIM(RTRIM(COALESCE(btax.tk1_val, bfee.tk1_val, bwc.tk1_val))), LTRIM(RTRIM(COALESCE(btax.tk1_val_fringe, bfee.tk1_val_fringe, bwc.tk1_val_fringe))))
                   ELSE
                     LTRIM(RTRIM(COALESCE(btax.tk1_val_fringe, bfee.tk1_val_fringe, bwc.tk1_val_fringe)))
                 END AS tk1_val_fringe,
                 Hg_schedule_occupation.occ_code,
                 Hg_schedule_occupation.description AS occ_description,
                 bfee.fee_type_id as idFeeType,
                 Cf_fee_type.fee_type,
                 Cf_fee_type.description AS fee_description,
                 Cf_fee_type.overhead_type_id AS idoverhead_type,
                 CASE
                   WHEN Pr_tax_type.mastertax_code LIKE '%WA II%' THEN
                     NULL
                   ELSE
                     btax.tax_type_id
                 END AS idTax_type,
                 Pr_tax_type.tax_type,
                 CASE
                   WHEN Pr_tax_type.mastertax_code LIKE '%WA II%' THEN
                     'WC'
                   ELSE
                     Pr_tax_type.overhead_type
                 END AS tax_type_overhead_type,
                 Pr_tax_type.mastertax_code AS tax_type_mastertax_code,
                 Pr_tax_type.description AS tax_type_description,
                 Pr_tax_type.state AS tax_type_state,
                 Pr_tax_type.is_employer AS tax_type_is_employer,
                 Pr_tax_type.is_fed AS tax_type_is_fed,
                 Pr_tax_type.is_state AS tax_type_is_state,
                 Pr_tax_type.is_local AS tax_type_is_local,
                 CASE
                   WHEN Pr_tax_type.mastertax_code LIKE '%WA II%' THEN
                     0
                   ELSE
                     bwc.wc_code_id
                 END AS idwc_code,
                 btcd.deduction_type_id,
                 Pr_deduction_type.deduction_type,
                 Pr_deduction_type.description AS deduction_type_description,
                 --	tc_timecard_billing.work_date,
                 COALESCE(btax.work_date, bwc.work_date, bfee.work_date, btcd.work_date, Pa_batch.work_start_date) AS work_date,
                 COALESCE(btax.work_state, bwc.work_state, bfee.work_state, btcd.work_state) AS work_state,
                 CASE
                   WHEN Pr_tax_type.mastertax_code LIKE '%WA II%' THEN
                     'W'
                   ELSE
						CASE 
							WHEN btax.timecard_billing_tax_id IS NOT NULL THEN 'T'
							WHEN bfee.Timecard_Billing_Fee_Id IS NOT NULL THEN 'F'
							WHEN bwc.Timecard_Billing_workers_comp_Id IS NOT NULL THEN 'W'
							WHEN btcd.Timecard_Billing_deduction_Id IS NOT NULL THEN 'D'
						END
					 -- Tc_timecard_billing.line_type
                 END AS line_type,
                 COALESCE(btax.description, bfee.description, bwc.description, btcd.description) AS billing_description,
                 COALESCE(btax.amount, bfee.amount, bwc.amount, btcd.amount) AS amount,
                 (CASE
                    WHEN bfee.fee_type_id IS NOT NULL THEN
                      isnull(bfee.amount, 0)
                    ELSE
                      0
                  END) AS fee_amount,
                 (CASE
                    WHEN btax.tax_type_id IS NOT NULL
                         AND isnull(Pr_tax_type.mastertax_code, '') NOT LIKE '%WA II%' THEN
                      isnull(btax.amount, 0)
                    ELSE
                      0
                  END) AS tax_amount,
                 (CASE
                    WHEN bwc.wc_code_id IS NOT NULL THEN
                      isnull(bwc.amount, 0)
                    --		ELSE 0 END) AS wc_amount,
                    WHEN Pr_tax_type.mastertax_code LIKE '%WA II%' THEN
                      isnull(bwc.amount, 0)
                    ELSE
                      0
                  END) AS wc_amount,
                 (CASE
                    WHEN btcd.deduction_type_id IS NOT NULL THEN
                      isnull(btcd.amount, 0)
                    ELSE
                      0
                  END) AS deduction_amount,
                 (CASE
                    WHEN btax.tax_type_id IS NOT NULL
                         AND Pr_tax_type.is_employer = 1
                         AND Pr_tax_type.tax_type LIKE '%FICA%' THEN
                      isnull(btax.amount, 0)
                    ELSE
                      0
                  END) AS er_fica,
                 (CASE
                    WHEN btax.tax_type_id IS NOT NULL
                         AND Pr_tax_type.is_employer = 1
                         AND Pr_tax_type.tax_type LIKE '%MEDI%' THEN
                      isnull(btax.amount, 0)
                    ELSE
                      0
                  END) AS er_medicare,
                 (CASE
                    WHEN btax.tax_type_id IS NOT NULL
                         AND isnull(Pr_tax_type.is_employer, 0) <> 1
                         AND Pr_tax_type.tax_type LIKE '%FICA%' THEN
                      isnull(btax.amount, 0)
                    ELSE
                      0
                  END) AS ee_fica,
                 (CASE
                    WHEN btax.tax_type_id IS NOT NULL
                         AND isnull(Pr_tax_type.is_employer, 0) <> 1
                         AND Pr_tax_type.tax_type LIKE '%MEDI%' THEN
                      isnull(btax.amount, 0)
                    ELSE
                      0
                  END) AS ee_fica,
                 (CASE
                    WHEN btax.tax_type_id IS NOT NULL
                         AND Pr_tax_type.is_employer = 1
                         AND Pr_tax_type.tax_type LIKE '%FUTA%' THEN
                      isnull(btax.amount, 0)
                    ELSE
                      0
                  END) AS er_futa,
                 (CASE
                    WHEN btax.tax_type_id IS NOT NULL
                         AND Pr_tax_type.is_employer = 1
                         AND Pr_tax_type.tax_type LIKE '%SUTA%' THEN
                      isnull(btax.amount, 0)
                    ELSE
                      0
                  END) AS er_suta,
                 (CASE
                    WHEN btax.tax_type_id IS NOT NULL
                         AND isnull(Pr_tax_type.is_employer, 0) <> 1
                         AND Pr_tax_type.tax_type LIKE '%FUTA%' THEN
                      isnull(btax.amount, 0)
                    ELSE
                      0
                  END) AS ee_futa,
                 (CASE
                    WHEN btax.tax_type_id IS NOT NULL
                         AND isnull(Pr_tax_type.is_employer, 0) <> 1
                         AND Pr_tax_type.tax_type LIKE '%SUTA%' THEN
                      isnull(btax.amount, 0)
                    ELSE
                      0
                  END) AS ee_suta,
                 Ax_union_local.union_local_id AS idUnionLocal,
                 --	tc_timecard_header.union_id,
                 Ax_union_local.union_id,
                 Ax_union_local.description AS union_description,
                 --	tc_timecard_header.contract_id,
                 Hg_contract.contract_id,
                 Hg_contract.contract_name,
                 Hg_contract.description AS contract_description,
                 Hg_contract_type.contract_type,
                 Ps_pay_sheet.project_employee_id AS idproject_employee,
                 Ps_pay_sheet.eor_employee_id AS ideor_employee,
                 CASE ISNULL(Eo_eor_loan_out_corp.Eor_Loan_Out_Corp_Id, 0) WHEN 0 THEN 0 ELSE 1 END AS pay_card_is_corp,
                 Eo_eor_employee_master.last_name AS eor_employee_last_name,
                 Eo_eor_employee_master.first_name AS eor_employee_first_name,
                 Eo_eor_employee_master.middle_initial AS eor_employee_middle_initial,
                 Eo_eor_employee_master.ssn AS eor_employee_ssn,
                 Eo_eor_loan_out_corp.corp_name AS eor_loan_out_corp_name,
                 Eo_eor_loan_out_corp.fed_id AS eor_loan_out_corp_fed_id,
                 Em_employee.am_employee_num AS am_employee_num,
                 Pr_invoice_group.eor_id,
                 Aa_eor.corp_code AS eor_corp_code,
                 Aa_eor.corp_name AS eor_corp_name,
                 Pr_invoice_group.office_id,
                 Ax_office.process_center_name,
                 Ax_office.process_center_name AS office_process_center_name,
                 Ax_office.addr_line_1 AS office_addr_line_1,
                 Ax_office.addr_line_2 AS office_addr_line_2,
                 Ax_office.addr_city AS office_addr_city,
                 Ax_office.addr_state AS office_addr_state,
                 Ax_office.addr_zip AS office_addr_zip,
                 Ax_office.addr_country AS office_addr_country,
                 Ax_office.phone AS office_phone,
                 Pr_invoice_group.client_id,
                 Cl_client.client_name,
                 Pr_invoice_group.project_id,
                 Cl_project.proj_name,
                 Cl_project.job_number,
                 cpjn.Prod_Job_Num as client_prod_job_num,
                 Pr_invoice_group.is_checks_printed,
                 Pr_invoice_group.is_sent_to_accounting
      FROM       -- Pc_pay_card INNER JOIN 
	  Pa_batch 
--	  ON Pc_pay_card.batch_id = Pa_batch.batch_id
--                             AND Pc_pay_card.Is_Deleted = 0
      INNER JOIN Cl_project ON Pa_batch.project_id = Cl_project.project_id
	                               AND Pa_batch.Is_Deleted = 0
      INNER JOIN Cl_client ON Cl_project.client_id = Cl_client.client_id
      INNER JOIN Pr_invoice ON Pa_batch.invoice_id = Pr_invoice.invoice_id
                               AND Pr_invoice.Is_Deleted = 0
      INNER JOIN Pr_invoice_group ON Pr_invoice.invoice_group_id = Pr_invoice_group.invoice_group_id
                                     AND Pr_invoice_group.Is_Deleted = 0
      INNER JOIN Tc_timecard_header ON pa_batch.batch_id = Tc_timecard_header.batch_id
                                       AND Tc_timecard_header.Is_Deleted = 0
      INNER JOIN Ps_pay_sheet ON Tc_timecard_header.pay_sheet_id = Ps_pay_sheet.pay_sheet_id
                                 AND Ps_pay_sheet.Is_Deleted = 0
      --INNER JOIN Tc_timecard_billing ON Tc_timecard_header.timecard_header_id = Tc_timecard_billing.timecard_header_id
      --                                  AND Tc_timecard_billing.Is_Deleted = 0
      LEFT JOIN Tc_timecard_billing_tax btax ON Tc_timecard_header.timecard_header_id = btax.timecard_header_id
                                        AND btax.Is_Deleted = 0
      LEFT JOIN Tc_timecard_billing_fee bfee ON Tc_timecard_header.timecard_header_id = bfee.timecard_header_id
                                        AND bfee.Is_Deleted = 0
      LEFT JOIN Tc_timecard_billing_workers_comp bwc ON Tc_timecard_header.timecard_header_id = bwc.timecard_header_id
                                        AND bwc.Is_Deleted = 0
      LEFT JOIN Tc_timecard_billing_deduction btcd ON Tc_timecard_header.timecard_header_id = btcd.timecard_header_id
                                        AND btcd.Is_Deleted = 0
      INNER JOIN Aa_eor ON Pr_invoice_group.eor_id = Aa_eor.eor_id
      LEFT JOIN  Hg_schedule_occupation ON Hg_schedule_occupation.schedule_occupation_id = bfee.schedule_occupation_id
      LEFT JOIN  Hg_schedule ON Hg_schedule.schedule_id = Hg_schedule_occupation.schedule_id
      LEFT JOIN  Hg_union_contract ON Hg_union_contract.union_contract_id = Hg_schedule.union_contract_id
      LEFT JOIN  Ax_union_local ON Ax_union_local.union_local_id = Hg_union_contract.union_local_id
      LEFT JOIN  Cf_fee_type ON Cf_fee_type.fee_type_id = bfee.fee_type_id
      LEFT JOIN  Pr_tax_type ON Pr_tax_type.tax_type_id = btax.tax_type_id
      LEFT JOIN  Pr_deduction_type ON Pr_deduction_type.deduction_type_id = btcd.deduction_type_id
      LEFT JOIN  Hg_contract ON Hg_contract.contract_id = Hg_union_contract.contract_id
	  LEFT JOIN  Hg_contract_type ON Hg_contract.contract_type_id = Hg_contract_type.contract_type_id
      LEFT JOIN  Ax_office ON Pr_invoice_group.office_id = Ax_office.office_id
      LEFT JOIN  Eo_eor_employee ON Ps_pay_sheet.eor_employee_id = Eo_eor_employee.eor_employee_id
	  LEFT JOIN  Eo_eor_employee_master ON eo_eor_employee.Eor_Employee_Master_Id = Eo_eor_employee_master.Eor_Employee_Master_Id
      LEFT JOIN  Eo_eor_loan_out_corp ON Ps_pay_sheet.eor_loan_out_corp_id = Eo_eor_loan_out_corp.eor_loan_out_corp_id
      LEFT JOIN  Em_project_employee ON Ps_pay_sheet.project_employee_id = Em_project_employee.project_employee_id
      LEFT JOIN  Em_employee ON Em_employee.employee_id = Em_project_employee.employee_id
	  LEFT JOIN Cl_Client_Prod_Job_Num cpjn on cpjn.Client_Prod_Job_Num_Id = COALESCE(btax.Client_Prod_Job_Num_Id, bfee.Client_Prod_Job_Num_Id, bwc.Client_Prod_Job_Num_Id, btcd.Client_Prod_Job_Num_Id)
      WHERE      (Aa_eor.eor_id = @P_eor)
                 AND (@P_invoice_group_from IS NULL
                       OR (Pr_invoice_group.invoice_group_id >= @P_invoice_group_from
                           AND Pr_invoice_group.invoice_group_id <= @P_invoice_group_to))
                 AND (@P_invoice_from IS NULL
                       OR (Pr_invoice.invoice_id >= @P_invoice_from
                           AND Pr_invoice.invoice_id <= @P_invoice_to))
                 AND (@P_invoice_number_from IS NULL
                       OR (Pr_invoice.invoice_num >= @P_invoice_number_from
                           AND Pr_invoice.invoice_num <= @P_invoice_number_to))
                 AND (@P_batch_from IS NULL
                       OR (Pa_batch.batch_id >= @P_batch_from
                           AND Pa_batch.batch_id <= @P_batch_to))
                 AND (@P_client_name_from IS NULL
                       OR (Cl_client.am_customer_num >= @P_client_name_from
                           AND Cl_client.am_customer_num <= @P_client_name_to))
                 AND (@P_proj_name_from IS NULL
                       OR (Cl_project.proj_name >= @P_proj_name_from
                           AND Cl_project.proj_name <= @P_proj_name_to))
                 AND (@P_invoicedate_from IS NULL
                       OR (Pr_invoice_group.pay_date >= @P_invoicedate_from
                           AND Pr_invoice_group.pay_date <= @P_invoicedate_to))
                 AND (@P_office_from IS NULL
                       OR (Pr_invoice_group.office_id >= @P_office_from
                           AND Pr_invoice_group.office_id <= @P_office_to))
                 AND (@P_process_center_name_from IS NULL
                       OR (Ax_office.process_center_name >= @P_process_center_name_from
                           AND Ax_office.process_center_name <= @P_process_center_name_to))
                 AND (@P_client_from IS NULL
                       OR (Pr_invoice_group.client_id >= @P_client_from
                           AND Pr_invoice_group.client_id <= @P_client_to))
                 AND (@P_project_from IS NULL
                       OR (Pr_invoice_group.project_id >= @P_project_from
                           AND Pr_invoice_group.project_id <= @P_project_to))
                 AND (@P_unionlocal_from IS NULL
                       OR (Ax_union_local.union_local_id >= @P_unionlocal_from
                           AND Ax_union_local.union_local_id <= @P_unionlocal_to))
                 AND (@P_union_id_from IS NULL
                       OR (Ax_union_local.union_id >= @P_union_id_from
                           AND Ax_union_local.union_id <= @P_union_id_to))
                 AND (@P_contract_from IS NULL
                       OR (Hg_contract.contract_id >= @P_contract_from
                           AND Hg_contract.contract_id <= @P_contract_to))
                 AND (@P_contract_name_from IS NULL
                       OR (Hg_contract.contract_name >= @P_contract_name_from
                           AND Hg_contract.contract_name <= @P_contract_name_to))
                 AND (@P_checkdate_from IS NULL
                       OR (Ps_pay_sheet.pay_date >= @P_checkdate_from
                           AND Ps_pay_sheet.pay_date <= @P_checkdate_to))
                 AND (Pr_invoice_group.is_sent_to_accounting = 1
                       OR ((@P_invoice_group_from IS NOT NULL
                            AND @P_invoice_group_from = @P_invoice_group_to)
                            OR (@P_invoice_number_from IS NOT NULL
                                AND @P_invoice_number_from = @P_invoice_number_to)
                            OR (@P_batch_from IS NOT NULL
                                AND @P_batch_from = @P_batch_to)))

      -- -----------------------------------------------------------------------------
      -- Ticket: --3415
      -- 2014-09-14: patch to back-fill missing tk1_val_fringe on negative adjustments
      -- -----------------------------------------------------------------------------
      /* 1.)  fix fee lines */
/*
      IF OBJECT_ID('tempdb..#tmpBillingFeesCostCodes') IS NOT NULL
        DROP TABLE #tmpbillingfeescostcodes

      SELECT DISTINCT
             idfee_type,
             idbatch,
             tk1_val_fringe
      INTO   #tmpbillingfeescostcodes
      FROM   #stt_billings
      WHERE  isnull(tk1_val_fringe, '') != ''

      UPDATE #stt_billings
      SET    tk1_val_fringe = #tmpbillingfeescostcodes.tk1_val_fringe
      FROM   #stt_billings
             JOIN #tmpbillingfeescostcodes ON #stt_billings.batch_id = #tmpbillingfeescostcodes.batch_id
                                              AND #stt_billings.fee_type_id = #tmpbillingfeescostcodes.fee_type_id
      WHERE  isnull(#stt_billings.tk1_val_fringe, '') = ''
             AND #stt_billings.fee_type_id IS NOT NULL

      IF OBJECT_ID('tempdb..#tmpBillingFeesCostCodes') IS NOT NULL
        DROP TABLE #tmpbillingfeescostcodes

      /* 2.)  fix tax lines */
      IF OBJECT_ID('tempdb..#tmpBillingTaxesCostCodes') IS NOT NULL
        DROP TABLE #tmpbillingtaxescostcodes

      SELECT DISTINCT
             idtax_type,
             idbatch,
             tk1_val_fringe
      INTO   #tmpbillingtaxescostcodes
      FROM   #stt_billings
      WHERE  isnull(tk1_val_fringe, '') != ''

      UPDATE #stt_billings
      SET    tk1_val_fringe = #tmpbillingtaxescostcodes.tk1_val_fringe
      FROM   #stt_billings
             JOIN #tmpbillingtaxescostcodes ON #stt_billings.batch_id = #tmpbillingtaxescostcodes.batch_id
                                               AND #stt_billings.tax_type_id = #tmpbillingtaxescostcodes.tax_type_id
      WHERE  isnull(#stt_billings.tk1_val_fringe, '') = ''
             AND #stt_billings.tax_type_id IS NOT NULL

      IF OBJECT_ID('tempdb..#tmpBillingTaxesCostCodes') IS NOT NULL
        DROP TABLE #tmpbillingtaxescostcodes

      /* 3.)  fix workers compensation lines */
      IF OBJECT_ID('tempdb..#tmpBillingWCCostCodes') IS NOT NULL
        DROP TABLE #tmpbillingwccostcodes

      SELECT DISTINCT
             idwc_code,
             idbatch,
             tk1_val_fringe
      INTO   #tmpbillingwccostcodes
      FROM   #stt_billings
      WHERE  isnull(tk1_val_fringe, '') != ''

      UPDATE #stt_billings
      SET    tk1_val_fringe = #tmpbillingwccostcodes.tk1_val_fringe
      FROM   #stt_billings
             JOIN #tmpbillingwccostcodes ON #stt_billings.batch_id = #tmpbillingwccostcodes.batch_id
                                            AND #stt_billings.wc_code_id = #tmpbillingwccostcodes.wc_code_id
      WHERE  isnull(#stt_billings.tk1_val_fringe, '') = ''
             AND #stt_billings.wc_code_id IS NOT NULL
*/
      IF OBJECT_ID('tempdb..#tmpBillingWCCostCodes') IS NOT NULL
        DROP TABLE #tmpbillingwccostcodes
  END 
