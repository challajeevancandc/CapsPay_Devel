DROP PROCEDURE [CapsPay].[rp_stt_billings_v2];

SET Ansi_nulls ON

Go

SET Quoted_identifier OFF

Go

CREATE PROCEDURE [CapsPay].[rp_stt_billings_v2] @P_Eor_Id                   TINYINT,
                                                @P_Invoice_Group_Id_From    INT,
                                                @P_Invoice_Group_Id_To      INT,
                                                @P_Invoice_Id_From          INT,
                                                @P_Invoice_Id_To            INT,
                                                @P_Invoice_Number_From      BIGINT,
                                                @P_Invoice_Number_To        BIGINT,
                                                @P_Batch_Id_From            INT,
                                                @P_Batch_Id_To              INT,
                                                @P_Office_Id_From           INT,
                                                @P_Office_Id_To             INT,
                                                @P_Process_Center_Name_From VARCHAR(45),
                                                @P_Process_Center_Name_To   VARCHAR(45),
                                                @P_Client_Id_From           INT,
                                                @P_Client_Id_To             INT,
                                                @P_Client_Name_From         VARCHAR(100),
                                                @P_Client_Name_To           VARCHAR(100),
                                                @P_Project_Id_From          INT,
                                                @P_Project_Id_To            INT,
                                                @P_Proj_Name_From           VARCHAR(45),
                                                @P_Proj_Name_To             VARCHAR(45),
                                                @P_Union_Local_Id_From      INT,
                                                @P_Union_Local_Id_To        INT,
                                                @P_Union_Id_From            VARCHAR(20),
                                                @P_Union_Id_To              VARCHAR(20),
                                                @P_Contract_Id_From         INT,
                                                @P_Contract_Id_To           INT,
                                                @P_Contract_Name_From       VARCHAR(128),
                                                @P_Contract_Name_To         VARCHAR(128),
                                                @P_Invoice_Date_From        DATE,
                                                @P_Invoice_Date_To          DATE,
                                                @P_Check_Date_From          DATE,
                                                @P_Check_Date_To            DATE
AS
  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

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
      SELECT     btax.timecard_billing_tax_id AS timecard_billing_id,
                 Tc_Timecard_Header.timecard_header_id,
                 Ps_Pay_Sheet.pay_sheet_id,
                 Ps_Pay_Sheet.pay_date AS pay_sheet_pay_date,
                 Pr_Invoice_Group.invoice_group_id,
                 Tc_Timecard_Header.timecard_header_id AS pay_card_id,
                 Pa_Batch.batch_id,
                 Pr_Invoice.invoice_id,
                 Pr_Invoice.invoice_num,
                 Pr_Invoice_Group.pay_date AS invoice_date,
                 btax.tk1_val AS TK1_val,
                 btax.tk2_val AS tk2_val,
                 btax.tk3_val AS tk3_val,
                 btax.tk4_val AS tk4_val,
                 btax.tk5_val AS tk5_val,
                 btax.tk6_val AS tk6_val,
                 btax.tk7_val AS tk7_val,
                 btax.tk8_val AS tk8_val,
                 btax.tk9_val AS tk9_val,
                 btax.tk10_val AS tk10_val,
                 --CASE
                 --  WHEN btcd.timecard_billing_deduction_id IS NOT NULL THEN
                 --    COALESCE(LTRIM(RTRIM(COALESCE(btax.tk1_val, bfee.tk1_val, bwc.tk1_val))), LTRIM(RTRIM(COALESCE(btax.tk1_val_fringe, bfee.tk1_val_fringe, bwc.tk1_val_fringe))))
                 --  ELSE
                 --    LTRIM(RTRIM(COALESCE(btax.tk1_val_fringe, bfee.tk1_val_fringe, bwc.tk1_val_fringe)))
                 --END 
				 btax.tk1_val_fringe AS tk1_val_fringe,
                 Hg_Schedule_Occupation.occ_code,
                 Hg_Schedule_Occupation.description AS occ_description,
                 NULL AS idFeeType,
                 NULL AS fee_type,
                 NULL AS fee_description,
                 NULL AS idoverhead_type,
                 CASE
                   WHEN Pr_Tax_Type.mastertax_code LIKE '%WA II%' THEN
                     NULL
                   ELSE
                     btax.tax_type_id
                 END AS idTax_type,
                 Pr_Tax_Type.tax_type,
                 CASE
                   WHEN Pr_Tax_Type.mastertax_code LIKE '%WA II%' THEN
                     'WC'
                   ELSE
                     Pr_Tax_Type.overhead_type
                 END AS tax_type_overhead_type,
                 Pr_Tax_Type.mastertax_code AS tax_type_mastertax_code,
                 Pr_Tax_Type.description AS tax_type_description,
                 Pr_Tax_Type.state AS tax_type_state,
                 Pr_Tax_Type.is_employer AS tax_type_is_employer,
                 Pr_Tax_Type.is_fed AS tax_type_is_fed,
                 Pr_Tax_Type.is_state AS tax_type_is_state,
                 Pr_Tax_Type.is_local AS tax_type_is_local,
                 CASE
                   WHEN Pr_Tax_Type.mastertax_code LIKE '%WA II%' THEN
                     0
                   ELSE
                     0 
                 END AS idwc_code,
                 0 AS deduction_type_id,
                 NULL AS deduction_type,
                 '' AS deduction_type_description,
                 --	tc_timecard_billing.work_date,
                 btax.work_date AS work_date,
                 btax.work_state AS work_state,
                 CASE
                   WHEN Pr_Tax_Type.mastertax_code LIKE '%WA II%' THEN
                     'W'
                   ELSE
                     CASE
                       WHEN btax.timecard_billing_tax_id IS NOT NULL THEN
                         'T'
                       --WHEN bfee.timecard_billing_fee_id IS NOT NULL THEN
                       --  'F'
                       --WHEN bwc.timecard_billing_workers_comp_id IS NOT NULL THEN
                       --  'W'
                       --WHEN btcd.timecard_billing_deduction_id IS NOT NULL THEN
                       --  'D'
                     END
                 -- Tc_timecard_billing.line_type
                 END AS line_type,
                 btax.description AS billing_description,
                 btax.amount AS amount,
                 --(CASE
                 --   WHEN bfee.fee_type_id IS NOT NULL THEN
                 --     isnull(bfee.amount, 0)
                 --   ELSE
                 --     0
                 -- END) 
				  0 AS fee_amount,
                 (CASE
                    WHEN btax.tax_type_id IS NOT NULL
                         AND isnull(Pr_Tax_Type.mastertax_code, '') NOT LIKE '%WA II%' THEN
                      isnull(btax.amount, 0)
                    ELSE
                      0
                  END) AS tax_amount,
                 --(CASE
                 --   WHEN bwc.wc_code_id IS NOT NULL THEN
                 --     isnull(bwc.amount, 0)
                 --   --		ELSE 0 END) AS wc_amount,
                 --   WHEN Pr_Tax_Type.mastertax_code LIKE '%WA II%' THEN
                 --     isnull(bwc.amount, 0)
                 --   ELSE
                 --     0
                 -- END) 
				  0 AS wc_amount,
                 --(CASE
                 --   WHEN btcd.deduction_type_id IS NOT NULL THEN
                 --     isnull(btcd.amount, 0)
                 --   ELSE
                 --     0
                 -- END)
				  0 AS deduction_amount,
                 (CASE
                    WHEN btax.tax_type_id IS NOT NULL
                         AND Pr_Tax_Type.is_employer = 1
                         AND Pr_Tax_Type.tax_type LIKE '%FICA%' THEN
                      isnull(btax.amount, 0)
                    ELSE
                      0
                  END) AS er_fica,
                 (CASE
                    WHEN btax.tax_type_id IS NOT NULL
                         AND Pr_Tax_Type.is_employer = 1
                         AND Pr_Tax_Type.tax_type LIKE '%MEDI%' THEN
                      isnull(btax.amount, 0)
                    ELSE
                      0
                  END) AS er_medicare,
                 (CASE
                    WHEN btax.tax_type_id IS NOT NULL
                         AND isnull(Pr_Tax_Type.is_employer, 0) <> 1
                         AND Pr_Tax_Type.tax_type LIKE '%FICA%' THEN
                      isnull(btax.amount, 0)
                    ELSE
                      0
                  END) AS ee_fica,
                 (CASE
                    WHEN btax.tax_type_id IS NOT NULL
                         AND isnull(Pr_Tax_Type.is_employer, 0) <> 1
                         AND Pr_Tax_Type.tax_type LIKE '%MEDI%' THEN
                      isnull(btax.amount, 0)
                    ELSE
                      0
                  END) AS ee_fica,
                 (CASE
                    WHEN btax.tax_type_id IS NOT NULL
                         AND Pr_Tax_Type.is_employer = 1
                         AND Pr_Tax_Type.tax_type LIKE '%FUTA%' THEN
                      isnull(btax.amount, 0)
                    ELSE
                      0
                  END) AS er_futa,
                 (CASE
                    WHEN btax.tax_type_id IS NOT NULL
                         AND Pr_Tax_Type.is_employer = 1
                         AND Pr_Tax_Type.tax_type LIKE '%SUTA%' THEN
                      isnull(btax.amount, 0)
                    ELSE
                      0
                  END) AS er_suta,
                 (CASE
                    WHEN btax.tax_type_id IS NOT NULL
                         AND isnull(Pr_Tax_Type.is_employer, 0) <> 1
                         AND Pr_Tax_Type.tax_type LIKE '%FUTA%' THEN
                      isnull(btax.amount, 0)
                    ELSE
                      0
                  END) AS ee_futa,
                 (CASE
                    WHEN btax.tax_type_id IS NOT NULL
                         AND isnull(Pr_Tax_Type.is_employer, 0) <> 1
                         AND Pr_Tax_Type.tax_type LIKE '%SUTA%' THEN
                      isnull(btax.amount, 0)
                    ELSE
                      0
                  END) AS ee_suta,
                 Ax_Union_Local.union_local_id AS idUnionLocal,
                 --	tc_timecard_header.union_id,
                 Ax_Union_Local.union_id,
                 Ax_Union_Local.description AS union_description,
                 --	tc_timecard_header.contract_id,
                 Hg_Contract.contract_id,
                 Hg_Contract.contract_name,
                 Hg_Contract.description AS contract_description,
                 Hg_Contract_Type.contract_type,
                 Ps_Pay_Sheet.project_employee_id AS idproject_employee,
                 Ps_Pay_Sheet.eor_employee_id AS ideor_employee,
                 CASE isnull(Eo_Eor_Loan_Out_Corp.eor_loan_out_corp_id, 0)
                   WHEN 0 THEN
                     0
                   ELSE
                     1
                 END AS pay_card_is_corp,
                 Eo_Eor_Employee_Master.last_name AS eor_employee_last_name,
                 Eo_Eor_Employee_Master.first_name AS eor_employee_first_name,
                 Eo_Eor_Employee_Master.middle_initial AS eor_employee_middle_initial,
                 Eo_Eor_Employee_Master.ssn AS eor_employee_ssn,
                 Eo_Eor_Loan_Out_Corp.corp_name AS eor_loan_out_corp_name,
                 Eo_Eor_Loan_Out_Corp.fed_id AS eor_loan_out_corp_fed_id,
                 Em_Employee.am_employee_num AS am_employee_num,
                 Pr_Invoice_Group.eor_id,
                 Aa_Eor.corp_code AS eor_corp_code,
                 Aa_Eor.corp_name AS eor_corp_name,
                 Pr_Invoice_Group.office_id,
                 Ax_Office.process_center_name,
                 Ax_Office.process_center_name AS office_process_center_name,
                 Ax_Office.addr_line_1 AS office_addr_line_1,
                 Ax_Office.addr_line_2 AS office_addr_line_2,
                 Ax_Office.addr_city AS office_addr_city,
                 Ax_Office.addr_state AS office_addr_state,
                 Ax_Office.addr_zip AS office_addr_zip,
                 Ax_Office.addr_country AS office_addr_country,
                 Ax_Office.phone AS office_phone,
                 Pr_Invoice_Group.client_id,
                 Cl_Client.client_name,
                 Pr_Invoice_Group.project_id,
                 Cl_Project.proj_name,
                 Cl_Project.job_number,
                 cpjn.prod_job_num AS client_prod_job_num,
                 Pr_Invoice_Group.is_checks_printed,
                 Pr_Invoice_Group.is_sent_to_accounting
      FROM       Pa_Batch
      INNER JOIN Cl_Project ON Pa_Batch.project_id = Cl_Project.project_id
                               AND Pa_Batch.is_deleted = 0
      INNER JOIN Cl_Client ON Cl_Project.client_id = Cl_Client.client_id
      INNER JOIN Pr_Invoice ON Pa_Batch.invoice_id = Pr_Invoice.invoice_id
                               AND Pr_Invoice.is_deleted = 0
      INNER JOIN Pr_Invoice_Group ON Pr_Invoice.invoice_group_id = Pr_Invoice_Group.invoice_group_id
                                     AND Pr_Invoice_Group.is_deleted = 0
      INNER JOIN Tc_Timecard_Header ON Pa_Batch.batch_id = Tc_Timecard_Header.batch_id
                                       AND Tc_Timecard_Header.is_deleted = 0
      INNER JOIN Ps_Pay_Sheet ON Tc_Timecard_Header.pay_sheet_id = Ps_Pay_Sheet.pay_sheet_id
                                 AND Ps_Pay_Sheet.is_deleted = 0
      INNER JOIN Aa_Eor ON Pr_Invoice_Group.eor_id = Aa_Eor.eor_id
      INNER JOIN  Tc_Timecard_Billing_Tax btax ON Tc_Timecard_Header.timecard_header_id = btax.timecard_header_id
                                                 AND btax.is_deleted = 0
      --LEFT JOIN  Tc_Timecard_Billing_Fee bfee ON Tc_Timecard_Header.timecard_header_id = bfee.timecard_header_id
      --                                           AND bfee.is_deleted = 0
      --LEFT JOIN  Tc_Timecard_Billing_Workers_Comp bwc ON Tc_Timecard_Header.timecard_header_id = bwc.timecard_header_id
      --                                                   AND bwc.is_deleted = 0
      --LEFT JOIN  Tc_Timecard_Billing_Deduction btcd ON Tc_Timecard_Header.timecard_header_id = btcd.timecard_header_id
      --                                                 AND btcd.is_deleted = 0
      LEFT JOIN  Hg_Schedule_Occupation ON Hg_Schedule_Occupation.schedule_occupation_id = btax.schedule_occupation_id
      LEFT JOIN  Hg_Schedule ON Hg_Schedule.schedule_id = Hg_Schedule_Occupation.schedule_id
      LEFT JOIN  Hg_Union_Contract ON Hg_Union_Contract.union_contract_id = Hg_Schedule.union_contract_id
      LEFT JOIN  Ax_Union_Local ON Ax_Union_Local.union_local_id = Hg_Union_Contract.union_local_id
--      LEFT JOIN  Cf_Fee_Type ON Cf_Fee_Type.fee_type_id = bfee.fee_type_id
      LEFT JOIN  Pr_Tax_Type ON Pr_Tax_Type.tax_type_id = btax.tax_type_id
--      LEFT JOIN  Pr_Deduction_Type ON Pr_Deduction_Type.deduction_type_id = btcd.deduction_type_id
      LEFT JOIN  Hg_Contract ON Hg_Contract.contract_id = Hg_Union_Contract.contract_id
      LEFT JOIN  Hg_Contract_Type ON Hg_Contract.contract_type_id = Hg_Contract_Type.contract_type_id
      LEFT JOIN  Ax_Office ON Pr_Invoice_Group.office_id = Ax_Office.office_id
      LEFT JOIN  Eo_Eor_Employee ON Ps_Pay_Sheet.eor_employee_id = Eo_Eor_Employee.eor_employee_id
      LEFT JOIN  Eo_Eor_Employee_Master ON Eo_Eor_Employee.eor_employee_master_id = Eo_Eor_Employee_Master.eor_employee_master_id
      LEFT JOIN  Eo_Eor_Loan_Out_Corp ON Ps_Pay_Sheet.eor_loan_out_corp_id = Eo_Eor_Loan_Out_Corp.eor_loan_out_corp_id
      LEFT JOIN  Em_Project_Employee ON Ps_Pay_Sheet.project_employee_id = Em_Project_Employee.project_employee_id
      LEFT JOIN  Em_Employee ON Em_Employee.employee_id = Em_Project_Employee.employee_id
      LEFT JOIN  Cl_Client_Prod_Job_Num cpjn ON cpjn.client_prod_job_num_id = btax.client_prod_job_num_id
      WHERE      (Aa_Eor.eor_id = @P_Eor_Id)
                 AND (@P_Invoice_Group_Id_From IS NULL
                       OR (Pr_Invoice_Group.invoice_group_id >= @P_Invoice_Group_Id_From
                           AND Pr_Invoice_Group.invoice_group_id <= @P_Invoice_Group_Id_To))
                 AND (@P_Invoice_Id_From IS NULL
                       OR (Pr_Invoice.invoice_id >= @P_Invoice_Id_From
                           AND Pr_Invoice.invoice_id <= @P_Invoice_Id_To))
                 AND (@P_Invoice_Number_From IS NULL
                       OR (Pr_Invoice.invoice_num >= @P_Invoice_Number_From
                           AND Pr_Invoice.invoice_num <= @P_Invoice_Number_To))
                 AND (@P_Batch_Id_From IS NULL
                       OR (Pa_Batch.batch_id >= @P_Batch_Id_From
                           AND Pa_Batch.batch_id <= @P_Batch_Id_To))
                 AND (@P_Client_Name_From IS NULL
                       OR (Cl_Client.am_customer_num >= @P_Client_Name_From
                           AND Cl_Client.am_customer_num <= @P_Client_Name_To))
                 AND (@P_Proj_Name_From IS NULL
                       OR (Cl_Project.proj_name >= @P_Proj_Name_From
                           AND Cl_Project.proj_name <= @P_Proj_Name_To))
                 AND (@P_Invoice_Date_From IS NULL
                       OR (Pr_Invoice_Group.pay_date >= @P_Invoice_Date_From
                           AND Pr_Invoice_Group.pay_date <= @P_Invoice_Date_To))
                 AND (@P_Office_Id_From IS NULL
                       OR (Pr_Invoice_Group.office_id >= @P_Office_Id_From
                           AND Pr_Invoice_Group.office_id <= @P_Office_Id_To))
                 AND (@P_Process_Center_Name_From IS NULL
                       OR (Ax_Office.process_center_name >= @P_Process_Center_Name_From
                           AND Ax_Office.process_center_name <= @P_Process_Center_Name_To))
                 AND (@P_Client_Id_From IS NULL
                       OR (Pr_Invoice_Group.client_id >= @P_Client_Id_From
                           AND Pr_Invoice_Group.client_id <= @P_Client_Id_To))
                 AND (@P_Project_Id_From IS NULL
                       OR (Pr_Invoice_Group.project_id >= @P_Project_Id_From
                           AND Pr_Invoice_Group.project_id <= @P_Project_Id_To))
                 AND (@P_Union_Local_Id_From IS NULL
                       OR (Ax_Union_Local.union_local_id >= @P_Union_Local_Id_From
                           AND Ax_Union_Local.union_local_id <= @P_Union_Local_Id_To))
                 AND (@P_Union_Id_From IS NULL
                       OR (Ax_Union_Local.union_id >= @P_Union_Id_From
                           AND Ax_Union_Local.union_id <= @P_Union_Id_To))
                 AND (@P_Contract_Id_From IS NULL
                       OR (Hg_Contract.contract_id >= @P_Contract_Id_From
                           AND Hg_Contract.contract_id <= @P_Contract_Id_To))
                 AND (@P_Contract_Name_From IS NULL
                       OR (Hg_Contract.contract_name >= @P_Contract_Name_From
                           AND Hg_Contract.contract_name <= @P_Contract_Name_To))
                 AND (@P_Check_Date_From IS NULL
                       OR (Ps_Pay_Sheet.pay_date >= @P_Check_Date_From
                           AND Ps_Pay_Sheet.pay_date <= @P_Check_Date_To))
                 AND (Pr_Invoice_Group.is_sent_to_accounting = 1
                       OR ((@P_Invoice_Group_Id_From IS NOT NULL
                            AND @P_Invoice_Group_Id_From = @P_Invoice_Group_Id_To)
                            OR (@P_Invoice_Number_From IS NOT NULL
                                AND @P_Invoice_Number_From = @P_Invoice_Number_To)
                            OR (@P_Batch_Id_From IS NOT NULL
                                AND @P_Batch_Id_From = @P_Batch_Id_To)))

/*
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
      SELECT     COALESCE(btax.timecard_billing_tax_id, bfee.timecard_billing_fee_id, bwc.timecard_billing_workers_comp_id) AS timecard_billing_id,
                 Tc_Timecard_Header.timecard_header_id,
                 Ps_Pay_Sheet.pay_sheet_id,
                 Ps_Pay_Sheet.pay_date AS pay_sheet_pay_date,
                 Pr_Invoice_Group.invoice_group_id,
                 Tc_Timecard_Header.timecard_header_id AS pay_card_id,
                 Pa_Batch.batch_id,
                 Pr_Invoice.invoice_id,
                 Pr_Invoice.invoice_num,
                 Pr_Invoice_Group.pay_date AS invoice_date,
                 bfee.tk1_val AS TK1_val,
                 bfee.tk2_val, bwc.tk2_val))) AS tk2_val,
                 LTRIM(RTRIM(COALESCE(btax.tk3_val, bfee.tk3_val, bwc.tk3_val))) AS tk3_val,
                 LTRIM(RTRIM(COALESCE(btax.tk4_val, bfee.tk4_val, bwc.tk4_val))) AS tk4_val,
                 LTRIM(RTRIM(COALESCE(btax.tk5_val, bfee.tk5_val, bwc.tk5_val))) AS tk5_val,
                 LTRIM(RTRIM(COALESCE(btax.tk6_val, bfee.tk6_val, bwc.tk6_val))) AS tk6_val,
                 LTRIM(RTRIM(COALESCE(btax.tk7_val, bfee.tk7_val, bwc.tk7_val))) AS tk7_val,
                 LTRIM(RTRIM(COALESCE(btax.tk8_val, bfee.tk8_val, bwc.tk8_val))) AS tk8_val,
                 LTRIM(RTRIM(COALESCE(btax.tk9_val, bfee.tk9_val, bwc.tk9_val))) AS tk9_val,
                 LTRIM(RTRIM(COALESCE(btax.tk10_val, bfee.tk10_val, bwc.tk10_val))) AS tk10_val,
                 CASE
                   WHEN btcd.timecard_billing_deduction_id IS NOT NULL THEN
                     COALESCE(LTRIM(RTRIM(COALESCE(btax.tk1_val, bfee.tk1_val, bwc.tk1_val))), LTRIM(RTRIM(COALESCE(btax.tk1_val_fringe, bfee.tk1_val_fringe, bwc.tk1_val_fringe))))
                   ELSE
                     LTRIM(RTRIM(COALESCE(btax.tk1_val_fringe, bfee.tk1_val_fringe, bwc.tk1_val_fringe)))
                 END AS tk1_val_fringe,
                 Hg_Schedule_Occupation.occ_code,
                 Hg_Schedule_Occupation.description AS occ_description,
                 bfee.fee_type_id AS idFeeType,
                 Cf_Fee_Type.fee_type,
                 Cf_Fee_Type.description AS fee_description,
                 Cf_Fee_Type.overhead_type_id AS idoverhead_type,
                 CASE
                   WHEN Pr_Tax_Type.mastertax_code LIKE '%WA II%' THEN
                     NULL
                   ELSE
                     btax.tax_type_id
                 END AS idTax_type,
                 Pr_Tax_Type.tax_type,
                 CASE
                   WHEN Pr_Tax_Type.mastertax_code LIKE '%WA II%' THEN
                     'WC'
                   ELSE
                     Pr_Tax_Type.overhead_type
                 END AS tax_type_overhead_type,
                 Pr_Tax_Type.mastertax_code AS tax_type_mastertax_code,
                 Pr_Tax_Type.description AS tax_type_description,
                 Pr_Tax_Type.state AS tax_type_state,
                 Pr_Tax_Type.is_employer AS tax_type_is_employer,
                 Pr_Tax_Type.is_fed AS tax_type_is_fed,
                 Pr_Tax_Type.is_state AS tax_type_is_state,
                 Pr_Tax_Type.is_local AS tax_type_is_local,
                 CASE
                   WHEN Pr_Tax_Type.mastertax_code LIKE '%WA II%' THEN
                     0
                   ELSE
                     bwc.wc_code_id
                 END AS idwc_code,
                 btcd.deduction_type_id,
                 Pr_Deduction_Type.deduction_type,
                 Pr_Deduction_Type.description AS deduction_type_description,
                 --	tc_timecard_billing.work_date,
                 COALESCE(btax.work_date, bwc.work_date, bfee.work_date, btcd.work_date, Pa_Batch.work_start_date) AS work_date,
                 COALESCE(btax.work_state, bwc.work_state, bfee.work_state, btcd.work_state) AS work_state,
                 CASE
                   WHEN Pr_Tax_Type.mastertax_code LIKE '%WA II%' THEN
                     'W'
                   ELSE
                     CASE
                       WHEN btax.timecard_billing_tax_id IS NOT NULL THEN
                         'T'
                       WHEN bfee.timecard_billing_fee_id IS NOT NULL THEN
                         'F'
                       WHEN bwc.timecard_billing_workers_comp_id IS NOT NULL THEN
                         'W'
                       WHEN btcd.timecard_billing_deduction_id IS NOT NULL THEN
                         'D'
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
                         AND isnull(Pr_Tax_Type.mastertax_code, '') NOT LIKE '%WA II%' THEN
                      isnull(btax.amount, 0)
                    ELSE
                      0
                  END) AS tax_amount,
                 (CASE
                    WHEN bwc.wc_code_id IS NOT NULL THEN
                      isnull(bwc.amount, 0)
                    --		ELSE 0 END) AS wc_amount,
                    WHEN Pr_Tax_Type.mastertax_code LIKE '%WA II%' THEN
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
                         AND Pr_Tax_Type.is_employer = 1
                         AND Pr_Tax_Type.tax_type LIKE '%FICA%' THEN
                      isnull(btax.amount, 0)
                    ELSE
                      0
                  END) AS er_fica,
                 (CASE
                    WHEN btax.tax_type_id IS NOT NULL
                         AND Pr_Tax_Type.is_employer = 1
                         AND Pr_Tax_Type.tax_type LIKE '%MEDI%' THEN
                      isnull(btax.amount, 0)
                    ELSE
                      0
                  END) AS er_medicare,
                 (CASE
                    WHEN btax.tax_type_id IS NOT NULL
                         AND isnull(Pr_Tax_Type.is_employer, 0) <> 1
                         AND Pr_Tax_Type.tax_type LIKE '%FICA%' THEN
                      isnull(btax.amount, 0)
                    ELSE
                      0
                  END) AS ee_fica,
                 (CASE
                    WHEN btax.tax_type_id IS NOT NULL
                         AND isnull(Pr_Tax_Type.is_employer, 0) <> 1
                         AND Pr_Tax_Type.tax_type LIKE '%MEDI%' THEN
                      isnull(btax.amount, 0)
                    ELSE
                      0
                  END) AS ee_fica,
                 (CASE
                    WHEN btax.tax_type_id IS NOT NULL
                         AND Pr_Tax_Type.is_employer = 1
                         AND Pr_Tax_Type.tax_type LIKE '%FUTA%' THEN
                      isnull(btax.amount, 0)
                    ELSE
                      0
                  END) AS er_futa,
                 (CASE
                    WHEN btax.tax_type_id IS NOT NULL
                         AND Pr_Tax_Type.is_employer = 1
                         AND Pr_Tax_Type.tax_type LIKE '%SUTA%' THEN
                      isnull(btax.amount, 0)
                    ELSE
                      0
                  END) AS er_suta,
                 (CASE
                    WHEN btax.tax_type_id IS NOT NULL
                         AND isnull(Pr_Tax_Type.is_employer, 0) <> 1
                         AND Pr_Tax_Type.tax_type LIKE '%FUTA%' THEN
                      isnull(btax.amount, 0)
                    ELSE
                      0
                  END) AS ee_futa,
                 (CASE
                    WHEN btax.tax_type_id IS NOT NULL
                         AND isnull(Pr_Tax_Type.is_employer, 0) <> 1
                         AND Pr_Tax_Type.tax_type LIKE '%SUTA%' THEN
                      isnull(btax.amount, 0)
                    ELSE
                      0
                  END) AS ee_suta,
                 Ax_Union_Local.union_local_id AS idUnionLocal,
                 --	tc_timecard_header.union_id,
                 Ax_Union_Local.union_id,
                 Ax_Union_Local.description AS union_description,
                 --	tc_timecard_header.contract_id,
                 Hg_Contract.contract_id,
                 Hg_Contract.contract_name,
                 Hg_Contract.description AS contract_description,
                 Hg_Contract_Type.contract_type,
                 Ps_Pay_Sheet.project_employee_id AS idproject_employee,
                 Ps_Pay_Sheet.eor_employee_id AS ideor_employee,
                 CASE isnull(Eo_Eor_Loan_Out_Corp.eor_loan_out_corp_id, 0)
                   WHEN 0 THEN
                     0
                   ELSE
                     1
                 END AS pay_card_is_corp,
                 Eo_Eor_Employee_Master.last_name AS eor_employee_last_name,
                 Eo_Eor_Employee_Master.first_name AS eor_employee_first_name,
                 Eo_Eor_Employee_Master.middle_initial AS eor_employee_middle_initial,
                 Eo_Eor_Employee_Master.ssn AS eor_employee_ssn,
                 Eo_Eor_Loan_Out_Corp.corp_name AS eor_loan_out_corp_name,
                 Eo_Eor_Loan_Out_Corp.fed_id AS eor_loan_out_corp_fed_id,
                 Em_Employee.am_employee_num AS am_employee_num,
                 Pr_Invoice_Group.eor_id,
                 Aa_Eor.corp_code AS eor_corp_code,
                 Aa_Eor.corp_name AS eor_corp_name,
                 Pr_Invoice_Group.office_id,
                 Ax_Office.process_center_name,
                 Ax_Office.process_center_name AS office_process_center_name,
                 Ax_Office.addr_line_1 AS office_addr_line_1,
                 Ax_Office.addr_line_2 AS office_addr_line_2,
                 Ax_Office.addr_city AS office_addr_city,
                 Ax_Office.addr_state AS office_addr_state,
                 Ax_Office.addr_zip AS office_addr_zip,
                 Ax_Office.addr_country AS office_addr_country,
                 Ax_Office.phone AS office_phone,
                 Pr_Invoice_Group.client_id,
                 Cl_Client.client_name,
                 Pr_Invoice_Group.project_id,
                 Cl_Project.proj_name,
                 Cl_Project.job_number,
                 cpjn.prod_job_num AS client_prod_job_num,
                 Pr_Invoice_Group.is_checks_printed,
                 Pr_Invoice_Group.is_sent_to_accounting
      FROM       Pa_Batch
      INNER JOIN Cl_Project ON Pa_Batch.project_id = Cl_Project.project_id
                               AND Pa_Batch.is_deleted = 0
      INNER JOIN Cl_Client ON Cl_Project.client_id = Cl_Client.client_id
      INNER JOIN Pr_Invoice ON Pa_Batch.invoice_id = Pr_Invoice.invoice_id
                               AND Pr_Invoice.is_deleted = 0
      INNER JOIN Pr_Invoice_Group ON Pr_Invoice.invoice_group_id = Pr_Invoice_Group.invoice_group_id
                                     AND Pr_Invoice_Group.is_deleted = 0
      INNER JOIN Tc_Timecard_Header ON Pa_Batch.batch_id = Tc_Timecard_Header.batch_id
                                       AND Tc_Timecard_Header.is_deleted = 0
      INNER JOIN Ps_Pay_Sheet ON Tc_Timecard_Header.pay_sheet_id = Ps_Pay_Sheet.pay_sheet_id
                                 AND Ps_Pay_Sheet.is_deleted = 0
      INNER JOIN Aa_Eor ON Pr_Invoice_Group.eor_id = Aa_Eor.eor_id
      LEFT JOIN  Tc_Timecard_Billing_Tax btax ON Tc_Timecard_Header.timecard_header_id = btax.timecard_header_id
                                                 AND btax.is_deleted = 0
      LEFT JOIN  Tc_Timecard_Billing_Fee bfee ON Tc_Timecard_Header.timecard_header_id = bfee.timecard_header_id
                                                 AND bfee.is_deleted = 0
      LEFT JOIN  Tc_Timecard_Billing_Workers_Comp bwc ON Tc_Timecard_Header.timecard_header_id = bwc.timecard_header_id
                                                         AND bwc.is_deleted = 0
      LEFT JOIN  Tc_Timecard_Billing_Deduction btcd ON Tc_Timecard_Header.timecard_header_id = btcd.timecard_header_id
                                                       AND btcd.is_deleted = 0
      LEFT JOIN  Hg_Schedule_Occupation ON Hg_Schedule_Occupation.schedule_occupation_id = bfee.schedule_occupation_id
      LEFT JOIN  Hg_Schedule ON Hg_Schedule.schedule_id = Hg_Schedule_Occupation.schedule_id
      LEFT JOIN  Hg_Union_Contract ON Hg_Union_Contract.union_contract_id = Hg_Schedule.union_contract_id
      LEFT JOIN  Ax_Union_Local ON Ax_Union_Local.union_local_id = Hg_Union_Contract.union_local_id
      LEFT JOIN  Cf_Fee_Type ON Cf_Fee_Type.fee_type_id = bfee.fee_type_id
      LEFT JOIN  Pr_Tax_Type ON Pr_Tax_Type.tax_type_id = btax.tax_type_id
      LEFT JOIN  Pr_Deduction_Type ON Pr_Deduction_Type.deduction_type_id = btcd.deduction_type_id
      LEFT JOIN  Hg_Contract ON Hg_Contract.contract_id = Hg_Union_Contract.contract_id
      LEFT JOIN  Hg_Contract_Type ON Hg_Contract.contract_type_id = Hg_Contract_Type.contract_type_id
      LEFT JOIN  Ax_Office ON Pr_Invoice_Group.office_id = Ax_Office.office_id
      LEFT JOIN  Eo_Eor_Employee ON Ps_Pay_Sheet.eor_employee_id = Eo_Eor_Employee.eor_employee_id
      LEFT JOIN  Eo_Eor_Employee_Master ON Eo_Eor_Employee.eor_employee_master_id = Eo_Eor_Employee_Master.eor_employee_master_id
      LEFT JOIN  Eo_Eor_Loan_Out_Corp ON Ps_Pay_Sheet.eor_loan_out_corp_id = Eo_Eor_Loan_Out_Corp.eor_loan_out_corp_id
      LEFT JOIN  Em_Project_Employee ON Ps_Pay_Sheet.project_employee_id = Em_Project_Employee.project_employee_id
      LEFT JOIN  Em_Employee ON Em_Employee.employee_id = Em_Project_Employee.employee_id
      LEFT JOIN  Cl_Client_Prod_Job_Num cpjn ON cpjn.client_prod_job_num_id = COALESCE(btax.client_prod_job_num_id, bfee.client_prod_job_num_id, bwc.client_prod_job_num_id,
                                                                              btcd.client_prod_job_num_id)
      WHERE      (Aa_Eor.eor_id = @P_Eor_Id)
                 AND (@P_Invoice_Group_Id_From IS NULL
                       OR (Pr_Invoice_Group.invoice_group_id >= @P_Invoice_Group_Id_From
                           AND Pr_Invoice_Group.invoice_group_id <= @P_Invoice_Group_Id_To))
                 AND (@P_Invoice_Id_From IS NULL
                       OR (Pr_Invoice.invoice_id >= @P_Invoice_Id_From
                           AND Pr_Invoice.invoice_id <= @P_Invoice_Id_To))
                 AND (@P_Invoice_Number_From IS NULL
                       OR (Pr_Invoice.invoice_num >= @P_Invoice_Number_From
                           AND Pr_Invoice.invoice_num <= @P_Invoice_Number_To))
                 AND (@P_Batch_Id_From IS NULL
                       OR (Pa_Batch.batch_id >= @P_Batch_Id_From
                           AND Pa_Batch.batch_id <= @P_Batch_Id_To))
                 AND (@P_Client_Name_From IS NULL
                       OR (Cl_Client.am_customer_num >= @P_Client_Name_From
                           AND Cl_Client.am_customer_num <= @P_Client_Name_To))
                 AND (@P_Proj_Name_From IS NULL
                       OR (Cl_Project.proj_name >= @P_Proj_Name_From
                           AND Cl_Project.proj_name <= @P_Proj_Name_To))
                 AND (@P_Invoice_Date_From IS NULL
                       OR (Pr_Invoice_Group.pay_date >= @P_Invoice_Date_From
                           AND Pr_Invoice_Group.pay_date <= @P_Invoice_Date_To))
                 AND (@P_Office_Id_From IS NULL
                       OR (Pr_Invoice_Group.office_id >= @P_Office_Id_From
                           AND Pr_Invoice_Group.office_id <= @P_Office_Id_To))
                 AND (@P_Process_Center_Name_From IS NULL
                       OR (Ax_Office.process_center_name >= @P_Process_Center_Name_From
                           AND Ax_Office.process_center_name <= @P_Process_Center_Name_To))
                 AND (@P_Client_Id_From IS NULL
                       OR (Pr_Invoice_Group.client_id >= @P_Client_Id_From
                           AND Pr_Invoice_Group.client_id <= @P_Client_Id_To))
                 AND (@P_Project_Id_From IS NULL
                       OR (Pr_Invoice_Group.project_id >= @P_Project_Id_From
                           AND Pr_Invoice_Group.project_id <= @P_Project_Id_To))
                 AND (@P_Union_Local_Id_From IS NULL
                       OR (Ax_Union_Local.union_local_id >= @P_Union_Local_Id_From
                           AND Ax_Union_Local.union_local_id <= @P_Union_Local_Id_To))
                 AND (@P_Union_Id_From IS NULL
                       OR (Ax_Union_Local.union_id >= @P_Union_Id_From
                           AND Ax_Union_Local.union_id <= @P_Union_Id_To))
                 AND (@P_Contract_Id_From IS NULL
                       OR (Hg_Contract.contract_id >= @P_Contract_Id_From
                           AND Hg_Contract.contract_id <= @P_Contract_Id_To))
                 AND (@P_Contract_Name_From IS NULL
                       OR (Hg_Contract.contract_name >= @P_Contract_Name_From
                           AND Hg_Contract.contract_name <= @P_Contract_Name_To))
                 AND (@P_Check_Date_From IS NULL
                       OR (Ps_Pay_Sheet.pay_date >= @P_Check_Date_From
                           AND Ps_Pay_Sheet.pay_date <= @P_Check_Date_To))
                 AND (Pr_Invoice_Group.is_sent_to_accounting = 1
                       OR ((@P_Invoice_Group_Id_From IS NOT NULL
                            AND @P_Invoice_Group_Id_From = @P_Invoice_Group_Id_To)
                            OR (@P_Invoice_Number_From IS NOT NULL
                                AND @P_Invoice_Number_From = @P_Invoice_Number_To)
                            OR (@P_Batch_Id_From IS NOT NULL
                                AND @P_Batch_Id_From = @P_Batch_Id_To)))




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
      SELECT     COALESCE(btax.timecard_billing_tax_id, bfee.timecard_billing_fee_id, bwc.timecard_billing_workers_comp_id) AS timecard_billing_id,
                 Tc_Timecard_Header.timecard_header_id,
                 Ps_Pay_Sheet.pay_sheet_id,
                 Ps_Pay_Sheet.pay_date AS pay_sheet_pay_date,
                 Pr_Invoice_Group.invoice_group_id,
                 Tc_Timecard_Header.timecard_header_id AS pay_card_id,
                 Pa_Batch.batch_id,
                 Pr_Invoice.invoice_id,
                 Pr_Invoice.invoice_num,
                 Pr_Invoice_Group.pay_date AS invoice_date,
                 bfee.tk1_val AS TK1_val,
                 bfee.tk2_val, bwc.tk2_val))) AS tk2_val,
                 LTRIM(RTRIM(COALESCE(btax.tk3_val, bfee.tk3_val, bwc.tk3_val))) AS tk3_val,
                 LTRIM(RTRIM(COALESCE(btax.tk4_val, bfee.tk4_val, bwc.tk4_val))) AS tk4_val,
                 LTRIM(RTRIM(COALESCE(btax.tk5_val, bfee.tk5_val, bwc.tk5_val))) AS tk5_val,
                 LTRIM(RTRIM(COALESCE(btax.tk6_val, bfee.tk6_val, bwc.tk6_val))) AS tk6_val,
                 LTRIM(RTRIM(COALESCE(btax.tk7_val, bfee.tk7_val, bwc.tk7_val))) AS tk7_val,
                 LTRIM(RTRIM(COALESCE(btax.tk8_val, bfee.tk8_val, bwc.tk8_val))) AS tk8_val,
                 LTRIM(RTRIM(COALESCE(btax.tk9_val, bfee.tk9_val, bwc.tk9_val))) AS tk9_val,
                 LTRIM(RTRIM(COALESCE(btax.tk10_val, bfee.tk10_val, bwc.tk10_val))) AS tk10_val,
                 CASE
                   WHEN btcd.timecard_billing_deduction_id IS NOT NULL THEN
                     COALESCE(LTRIM(RTRIM(COALESCE(btax.tk1_val, bfee.tk1_val, bwc.tk1_val))), LTRIM(RTRIM(COALESCE(btax.tk1_val_fringe, bfee.tk1_val_fringe, bwc.tk1_val_fringe))))
                   ELSE
                     LTRIM(RTRIM(COALESCE(btax.tk1_val_fringe, bfee.tk1_val_fringe, bwc.tk1_val_fringe)))
                 END AS tk1_val_fringe,
                 Hg_Schedule_Occupation.occ_code,
                 Hg_Schedule_Occupation.description AS occ_description,
                 bfee.fee_type_id AS idFeeType,
                 Cf_Fee_Type.fee_type,
                 Cf_Fee_Type.description AS fee_description,
                 Cf_Fee_Type.overhead_type_id AS idoverhead_type,
                 CASE
                   WHEN Pr_Tax_Type.mastertax_code LIKE '%WA II%' THEN
                     NULL
                   ELSE
                     btax.tax_type_id
                 END AS idTax_type,
                 Pr_Tax_Type.tax_type,
                 CASE
                   WHEN Pr_Tax_Type.mastertax_code LIKE '%WA II%' THEN
                     'WC'
                   ELSE
                     Pr_Tax_Type.overhead_type
                 END AS tax_type_overhead_type,
                 Pr_Tax_Type.mastertax_code AS tax_type_mastertax_code,
                 Pr_Tax_Type.description AS tax_type_description,
                 Pr_Tax_Type.state AS tax_type_state,
                 Pr_Tax_Type.is_employer AS tax_type_is_employer,
                 Pr_Tax_Type.is_fed AS tax_type_is_fed,
                 Pr_Tax_Type.is_state AS tax_type_is_state,
                 Pr_Tax_Type.is_local AS tax_type_is_local,
                 CASE
                   WHEN Pr_Tax_Type.mastertax_code LIKE '%WA II%' THEN
                     0
                   ELSE
                     bwc.wc_code_id
                 END AS idwc_code,
                 btcd.deduction_type_id,
                 Pr_Deduction_Type.deduction_type,
                 Pr_Deduction_Type.description AS deduction_type_description,
                 --	tc_timecard_billing.work_date,
                 COALESCE(btax.work_date, bwc.work_date, bfee.work_date, btcd.work_date, Pa_Batch.work_start_date) AS work_date,
                 COALESCE(btax.work_state, bwc.work_state, bfee.work_state, btcd.work_state) AS work_state,
                 CASE
                   WHEN Pr_Tax_Type.mastertax_code LIKE '%WA II%' THEN
                     'W'
                   ELSE
                     CASE
                       WHEN btax.timecard_billing_tax_id IS NOT NULL THEN
                         'T'
                       WHEN bfee.timecard_billing_fee_id IS NOT NULL THEN
                         'F'
                       WHEN bwc.timecard_billing_workers_comp_id IS NOT NULL THEN
                         'W'
                       WHEN btcd.timecard_billing_deduction_id IS NOT NULL THEN
                         'D'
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
                         AND isnull(Pr_Tax_Type.mastertax_code, '') NOT LIKE '%WA II%' THEN
                      isnull(btax.amount, 0)
                    ELSE
                      0
                  END) AS tax_amount,
                 (CASE
                    WHEN bwc.wc_code_id IS NOT NULL THEN
                      isnull(bwc.amount, 0)
                    --		ELSE 0 END) AS wc_amount,
                    WHEN Pr_Tax_Type.mastertax_code LIKE '%WA II%' THEN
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
                         AND Pr_Tax_Type.is_employer = 1
                         AND Pr_Tax_Type.tax_type LIKE '%FICA%' THEN
                      isnull(btax.amount, 0)
                    ELSE
                      0
                  END) AS er_fica,
                 (CASE
                    WHEN btax.tax_type_id IS NOT NULL
                         AND Pr_Tax_Type.is_employer = 1
                         AND Pr_Tax_Type.tax_type LIKE '%MEDI%' THEN
                      isnull(btax.amount, 0)
                    ELSE
                      0
                  END) AS er_medicare,
                 (CASE
                    WHEN btax.tax_type_id IS NOT NULL
                         AND isnull(Pr_Tax_Type.is_employer, 0) <> 1
                         AND Pr_Tax_Type.tax_type LIKE '%FICA%' THEN
                      isnull(btax.amount, 0)
                    ELSE
                      0
                  END) AS ee_fica,
                 (CASE
                    WHEN btax.tax_type_id IS NOT NULL
                         AND isnull(Pr_Tax_Type.is_employer, 0) <> 1
                         AND Pr_Tax_Type.tax_type LIKE '%MEDI%' THEN
                      isnull(btax.amount, 0)
                    ELSE
                      0
                  END) AS ee_fica,
                 (CASE
                    WHEN btax.tax_type_id IS NOT NULL
                         AND Pr_Tax_Type.is_employer = 1
                         AND Pr_Tax_Type.tax_type LIKE '%FUTA%' THEN
                      isnull(btax.amount, 0)
                    ELSE
                      0
                  END) AS er_futa,
                 (CASE
                    WHEN btax.tax_type_id IS NOT NULL
                         AND Pr_Tax_Type.is_employer = 1
                         AND Pr_Tax_Type.tax_type LIKE '%SUTA%' THEN
                      isnull(btax.amount, 0)
                    ELSE
                      0
                  END) AS er_suta,
                 (CASE
                    WHEN btax.tax_type_id IS NOT NULL
                         AND isnull(Pr_Tax_Type.is_employer, 0) <> 1
                         AND Pr_Tax_Type.tax_type LIKE '%FUTA%' THEN
                      isnull(btax.amount, 0)
                    ELSE
                      0
                  END) AS ee_futa,
                 (CASE
                    WHEN btax.tax_type_id IS NOT NULL
                         AND isnull(Pr_Tax_Type.is_employer, 0) <> 1
                         AND Pr_Tax_Type.tax_type LIKE '%SUTA%' THEN
                      isnull(btax.amount, 0)
                    ELSE
                      0
                  END) AS ee_suta,
                 Ax_Union_Local.union_local_id AS idUnionLocal,
                 --	tc_timecard_header.union_id,
                 Ax_Union_Local.union_id,
                 Ax_Union_Local.description AS union_description,
                 --	tc_timecard_header.contract_id,
                 Hg_Contract.contract_id,
                 Hg_Contract.contract_name,
                 Hg_Contract.description AS contract_description,
                 Hg_Contract_Type.contract_type,
                 Ps_Pay_Sheet.project_employee_id AS idproject_employee,
                 Ps_Pay_Sheet.eor_employee_id AS ideor_employee,
                 CASE isnull(Eo_Eor_Loan_Out_Corp.eor_loan_out_corp_id, 0)
                   WHEN 0 THEN
                     0
                   ELSE
                     1
                 END AS pay_card_is_corp,
                 Eo_Eor_Employee_Master.last_name AS eor_employee_last_name,
                 Eo_Eor_Employee_Master.first_name AS eor_employee_first_name,
                 Eo_Eor_Employee_Master.middle_initial AS eor_employee_middle_initial,
                 Eo_Eor_Employee_Master.ssn AS eor_employee_ssn,
                 Eo_Eor_Loan_Out_Corp.corp_name AS eor_loan_out_corp_name,
                 Eo_Eor_Loan_Out_Corp.fed_id AS eor_loan_out_corp_fed_id,
                 Em_Employee.am_employee_num AS am_employee_num,
                 Pr_Invoice_Group.eor_id,
                 Aa_Eor.corp_code AS eor_corp_code,
                 Aa_Eor.corp_name AS eor_corp_name,
                 Pr_Invoice_Group.office_id,
                 Ax_Office.process_center_name,
                 Ax_Office.process_center_name AS office_process_center_name,
                 Ax_Office.addr_line_1 AS office_addr_line_1,
                 Ax_Office.addr_line_2 AS office_addr_line_2,
                 Ax_Office.addr_city AS office_addr_city,
                 Ax_Office.addr_state AS office_addr_state,
                 Ax_Office.addr_zip AS office_addr_zip,
                 Ax_Office.addr_country AS office_addr_country,
                 Ax_Office.phone AS office_phone,
                 Pr_Invoice_Group.client_id,
                 Cl_Client.client_name,
                 Pr_Invoice_Group.project_id,
                 Cl_Project.proj_name,
                 Cl_Project.job_number,
                 cpjn.prod_job_num AS client_prod_job_num,
                 Pr_Invoice_Group.is_checks_printed,
                 Pr_Invoice_Group.is_sent_to_accounting
      FROM       Pa_Batch
      INNER JOIN Cl_Project ON Pa_Batch.project_id = Cl_Project.project_id
                               AND Pa_Batch.is_deleted = 0
      INNER JOIN Cl_Client ON Cl_Project.client_id = Cl_Client.client_id
      INNER JOIN Pr_Invoice ON Pa_Batch.invoice_id = Pr_Invoice.invoice_id
                               AND Pr_Invoice.is_deleted = 0
      INNER JOIN Pr_Invoice_Group ON Pr_Invoice.invoice_group_id = Pr_Invoice_Group.invoice_group_id
                                     AND Pr_Invoice_Group.is_deleted = 0
      INNER JOIN Tc_Timecard_Header ON Pa_Batch.batch_id = Tc_Timecard_Header.batch_id
                                       AND Tc_Timecard_Header.is_deleted = 0
      INNER JOIN Ps_Pay_Sheet ON Tc_Timecard_Header.pay_sheet_id = Ps_Pay_Sheet.pay_sheet_id
                                 AND Ps_Pay_Sheet.is_deleted = 0
      INNER JOIN Aa_Eor ON Pr_Invoice_Group.eor_id = Aa_Eor.eor_id
      LEFT JOIN  Tc_Timecard_Billing_Tax btax ON Tc_Timecard_Header.timecard_header_id = btax.timecard_header_id
                                                 AND btax.is_deleted = 0
      LEFT JOIN  Tc_Timecard_Billing_Fee bfee ON Tc_Timecard_Header.timecard_header_id = bfee.timecard_header_id
                                                 AND bfee.is_deleted = 0
      LEFT JOIN  Tc_Timecard_Billing_Workers_Comp bwc ON Tc_Timecard_Header.timecard_header_id = bwc.timecard_header_id
                                                         AND bwc.is_deleted = 0
      LEFT JOIN  Tc_Timecard_Billing_Deduction btcd ON Tc_Timecard_Header.timecard_header_id = btcd.timecard_header_id
                                                       AND btcd.is_deleted = 0
      LEFT JOIN  Hg_Schedule_Occupation ON Hg_Schedule_Occupation.schedule_occupation_id = bfee.schedule_occupation_id
      LEFT JOIN  Hg_Schedule ON Hg_Schedule.schedule_id = Hg_Schedule_Occupation.schedule_id
      LEFT JOIN  Hg_Union_Contract ON Hg_Union_Contract.union_contract_id = Hg_Schedule.union_contract_id
      LEFT JOIN  Ax_Union_Local ON Ax_Union_Local.union_local_id = Hg_Union_Contract.union_local_id
      LEFT JOIN  Cf_Fee_Type ON Cf_Fee_Type.fee_type_id = bfee.fee_type_id
      LEFT JOIN  Pr_Tax_Type ON Pr_Tax_Type.tax_type_id = btax.tax_type_id
      LEFT JOIN  Pr_Deduction_Type ON Pr_Deduction_Type.deduction_type_id = btcd.deduction_type_id
      LEFT JOIN  Hg_Contract ON Hg_Contract.contract_id = Hg_Union_Contract.contract_id
      LEFT JOIN  Hg_Contract_Type ON Hg_Contract.contract_type_id = Hg_Contract_Type.contract_type_id
      LEFT JOIN  Ax_Office ON Pr_Invoice_Group.office_id = Ax_Office.office_id
      LEFT JOIN  Eo_Eor_Employee ON Ps_Pay_Sheet.eor_employee_id = Eo_Eor_Employee.eor_employee_id
      LEFT JOIN  Eo_Eor_Employee_Master ON Eo_Eor_Employee.eor_employee_master_id = Eo_Eor_Employee_Master.eor_employee_master_id
      LEFT JOIN  Eo_Eor_Loan_Out_Corp ON Ps_Pay_Sheet.eor_loan_out_corp_id = Eo_Eor_Loan_Out_Corp.eor_loan_out_corp_id
      LEFT JOIN  Em_Project_Employee ON Ps_Pay_Sheet.project_employee_id = Em_Project_Employee.project_employee_id
      LEFT JOIN  Em_Employee ON Em_Employee.employee_id = Em_Project_Employee.employee_id
      LEFT JOIN  Cl_Client_Prod_Job_Num cpjn ON cpjn.client_prod_job_num_id = COALESCE(btax.client_prod_job_num_id, bfee.client_prod_job_num_id, bwc.client_prod_job_num_id,
                                                                              btcd.client_prod_job_num_id)
      WHERE      (Aa_Eor.eor_id = @P_Eor_Id)
                 AND (@P_Invoice_Group_Id_From IS NULL
                       OR (Pr_Invoice_Group.invoice_group_id >= @P_Invoice_Group_Id_From
                           AND Pr_Invoice_Group.invoice_group_id <= @P_Invoice_Group_Id_To))
                 AND (@P_Invoice_Id_From IS NULL
                       OR (Pr_Invoice.invoice_id >= @P_Invoice_Id_From
                           AND Pr_Invoice.invoice_id <= @P_Invoice_Id_To))
                 AND (@P_Invoice_Number_From IS NULL
                       OR (Pr_Invoice.invoice_num >= @P_Invoice_Number_From
                           AND Pr_Invoice.invoice_num <= @P_Invoice_Number_To))
                 AND (@P_Batch_Id_From IS NULL
                       OR (Pa_Batch.batch_id >= @P_Batch_Id_From
                           AND Pa_Batch.batch_id <= @P_Batch_Id_To))
                 AND (@P_Client_Name_From IS NULL
                       OR (Cl_Client.am_customer_num >= @P_Client_Name_From
                           AND Cl_Client.am_customer_num <= @P_Client_Name_To))
                 AND (@P_Proj_Name_From IS NULL
                       OR (Cl_Project.proj_name >= @P_Proj_Name_From
                           AND Cl_Project.proj_name <= @P_Proj_Name_To))
                 AND (@P_Invoice_Date_From IS NULL
                       OR (Pr_Invoice_Group.pay_date >= @P_Invoice_Date_From
                           AND Pr_Invoice_Group.pay_date <= @P_Invoice_Date_To))
                 AND (@P_Office_Id_From IS NULL
                       OR (Pr_Invoice_Group.office_id >= @P_Office_Id_From
                           AND Pr_Invoice_Group.office_id <= @P_Office_Id_To))
                 AND (@P_Process_Center_Name_From IS NULL
                       OR (Ax_Office.process_center_name >= @P_Process_Center_Name_From
                           AND Ax_Office.process_center_name <= @P_Process_Center_Name_To))
                 AND (@P_Client_Id_From IS NULL
                       OR (Pr_Invoice_Group.client_id >= @P_Client_Id_From
                           AND Pr_Invoice_Group.client_id <= @P_Client_Id_To))
                 AND (@P_Project_Id_From IS NULL
                       OR (Pr_Invoice_Group.project_id >= @P_Project_Id_From
                           AND Pr_Invoice_Group.project_id <= @P_Project_Id_To))
                 AND (@P_Union_Local_Id_From IS NULL
                       OR (Ax_Union_Local.union_local_id >= @P_Union_Local_Id_From
                           AND Ax_Union_Local.union_local_id <= @P_Union_Local_Id_To))
                 AND (@P_Union_Id_From IS NULL
                       OR (Ax_Union_Local.union_id >= @P_Union_Id_From
                           AND Ax_Union_Local.union_id <= @P_Union_Id_To))
                 AND (@P_Contract_Id_From IS NULL
                       OR (Hg_Contract.contract_id >= @P_Contract_Id_From
                           AND Hg_Contract.contract_id <= @P_Contract_Id_To))
                 AND (@P_Contract_Name_From IS NULL
                       OR (Hg_Contract.contract_name >= @P_Contract_Name_From
                           AND Hg_Contract.contract_name <= @P_Contract_Name_To))
                 AND (@P_Check_Date_From IS NULL
                       OR (Ps_Pay_Sheet.pay_date >= @P_Check_Date_From
                           AND Ps_Pay_Sheet.pay_date <= @P_Check_Date_To))
                 AND (Pr_Invoice_Group.is_sent_to_accounting = 1
                       OR ((@P_Invoice_Group_Id_From IS NOT NULL
                            AND @P_Invoice_Group_Id_From = @P_Invoice_Group_Id_To)
                            OR (@P_Invoice_Number_From IS NOT NULL
                                AND @P_Invoice_Number_From = @P_Invoice_Number_To)
                            OR (@P_Batch_Id_From IS NOT NULL
                                AND @P_Batch_Id_From = @P_Batch_Id_To)))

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
      SELECT     bfee.timecard_billing_fee_id AS timecard_billing_id,
                 Tc_Timecard_Header.timecard_header_id,
                 Ps_Pay_Sheet.pay_sheet_id,
                 Ps_Pay_Sheet.pay_date AS pay_sheet_pay_date,
                 Pr_Invoice_Group.invoice_group_id,
                 Tc_Timecard_Header.timecard_header_id AS pay_card_id,
                 Pa_Batch.batch_id,
                 Pr_Invoice.invoice_id,
                 Pr_Invoice.invoice_num,
                 Pr_Invoice_Group.pay_date AS invoice_date,
                 bfee.tk1_val AS TK1_val,
                 bfee.tk2_val AS tk2_val,
                 bfee.tk3_val AS tk3_val,
                 bfee.tk4_val AS tk4_val,
                 bfee.tk5_val AS tk5_val,
                 bfee.tk6_val AS tk6_val,
                 bfee.tk7_val AS tk7_val,
                 bfee.tk8_val AS tk8_val,
                 bfee.tk9_val AS tk9_val,
                 bfee.tk10_val AS tk10_val,
				 bfee.tk1_val_fringe AS tk1_val_fringe,
                 Hg_Schedule_Occupation.occ_code,
                 Hg_Schedule_Occupation.description AS occ_description,
                 bfee.fee_type_id AS idFeeType,
                 Cf_Fee_Type.fee_type,
                 Cf_Fee_Type.description AS fee_description,
                 Cf_Fee_Type.overhead_type_id AS idoverhead_type,
                 --CASE
                 --  WHEN Pr_Tax_Type.mastertax_code LIKE '%WA II%' THEN
                 --    NULL
                 --  ELSE
                 --    btax.tax_type_id
                 --END 
				 0 AS idTax_type,
                 NULL AS tax_type,
                 NULL AS tax_type_overhead_type,
                 NULL AS tax_type_mastertax_code,
                 NULL AS tax_type_description,
                 NULL AS tax_type_state,
                 0 AS tax_type_is_employer,
                 0 AS tax_type_is_fed,
                 0 AS tax_type_is_state,
                 0 AS tax_type_is_local,
                 NULL AS idwc_code,
                 NULL AS deduction_type_id,
                 NULL AS deduction_type,
                 NULL AS deduction_type_description,
                 --	tc_timecard_billing.work_date,
                 bfee.work_date AS work_date,
                 bfee.work_state AS work_state,
				 'F' AS line_type,
                 bfee.description AS billing_description,
                 bfee.amount AS amount,
                 (CASE
                    WHEN bfee.fee_type_id IS NOT NULL THEN
                      isnull(bfee.amount, 0)
                    ELSE
                      0
                  END) AS fee_amount,
                      0
                   AS tax_amount,
                      0
                   AS wc_amount,
                      0
                   AS deduction_amount,

                      0
					 AS er_fica,
                      0
                   AS er_medicare,
                      0
                   AS ee_fica,
                      0
                   AS ee_fica,
                      0
                   AS er_futa,
                      0
                   er_suta,
                      0
                   AS ee_futa,
                      0
				 AS ee_suta,
                 Ax_Union_Local.union_local_id AS idUnionLocal,
                 --	tc_timecard_header.union_id,
                 Ax_Union_Local.union_id,
                 Ax_Union_Local.description AS union_description,
                 --	tc_timecard_header.contract_id,
                 Hg_Contract.contract_id,
                 Hg_Contract.contract_name,
                 Hg_Contract.description AS contract_description,
                 Hg_Contract_Type.contract_type,
                 Ps_Pay_Sheet.project_employee_id AS idproject_employee,
                 Ps_Pay_Sheet.eor_employee_id AS ideor_employee,
                 CASE isnull(Eo_Eor_Loan_Out_Corp.eor_loan_out_corp_id, 0)
                   WHEN 0 THEN
                     0
                   ELSE
                     1
                 END AS pay_card_is_corp,
                 Eo_Eor_Employee_Master.last_name AS eor_employee_last_name,
                 Eo_Eor_Employee_Master.first_name AS eor_employee_first_name,
                 Eo_Eor_Employee_Master.middle_initial AS eor_employee_middle_initial,
                 Eo_Eor_Employee_Master.ssn AS eor_employee_ssn,
                 Eo_Eor_Loan_Out_Corp.corp_name AS eor_loan_out_corp_name,
                 Eo_Eor_Loan_Out_Corp.fed_id AS eor_loan_out_corp_fed_id,
                 Em_Employee.am_employee_num AS am_employee_num,
                 Pr_Invoice_Group.eor_id,
                 Aa_Eor.corp_code AS eor_corp_code,
                 Aa_Eor.corp_name AS eor_corp_name,
                 Pr_Invoice_Group.office_id,
                 Ax_Office.process_center_name,
                 Ax_Office.process_center_name AS office_process_center_name,
                 Ax_Office.addr_line_1 AS office_addr_line_1,
                 Ax_Office.addr_line_2 AS office_addr_line_2,
                 Ax_Office.addr_city AS office_addr_city,
                 Ax_Office.addr_state AS office_addr_state,
                 Ax_Office.addr_zip AS office_addr_zip,
                 Ax_Office.addr_country AS office_addr_country,
                 Ax_Office.phone AS office_phone,
                 Pr_Invoice_Group.client_id,
                 Cl_Client.client_name,
                 Pr_Invoice_Group.project_id,
                 Cl_Project.proj_name,
                 Cl_Project.job_number,
                 cpjn.prod_job_num AS client_prod_job_num,
                 Pr_Invoice_Group.is_checks_printed,
                 Pr_Invoice_Group.is_sent_to_accounting
      FROM       Pa_Batch
      INNER JOIN Cl_Project ON Pa_Batch.project_id = Cl_Project.project_id
                               AND Pa_Batch.is_deleted = 0
      INNER JOIN Cl_Client ON Cl_Project.client_id = Cl_Client.client_id
      INNER JOIN Pr_Invoice ON Pa_Batch.invoice_id = Pr_Invoice.invoice_id
                               AND Pr_Invoice.is_deleted = 0
      INNER JOIN Pr_Invoice_Group ON Pr_Invoice.invoice_group_id = Pr_Invoice_Group.invoice_group_id
                                     AND Pr_Invoice_Group.is_deleted = 0
      INNER JOIN Tc_Timecard_Header ON Pa_Batch.batch_id = Tc_Timecard_Header.batch_id
                                       AND Tc_Timecard_Header.is_deleted = 0
      INNER JOIN Ps_Pay_Sheet ON Tc_Timecard_Header.pay_sheet_id = Ps_Pay_Sheet.pay_sheet_id
                                 AND Ps_Pay_Sheet.is_deleted = 0
      INNER JOIN Aa_Eor ON Pr_Invoice_Group.eor_id = Aa_Eor.eor_id
      --LEFT JOIN  Tc_Timecard_Billing_Tax btax ON Tc_Timecard_Header.timecard_header_id = btax.timecard_header_id
      --                                           AND btax.is_deleted = 0
      INNER JOIN  Tc_Timecard_Billing_Fee bfee ON Tc_Timecard_Header.timecard_header_id = bfee.timecard_header_id
                                                 AND bfee.is_deleted = 0
      --LEFT JOIN  Tc_Timecard_Billing_Workers_Comp bwc ON Tc_Timecard_Header.timecard_header_id = bwc.timecard_header_id
      --                                                   AND bwc.is_deleted = 0
      --LEFT JOIN  Tc_Timecard_Billing_Deduction btcd ON Tc_Timecard_Header.timecard_header_id = btcd.timecard_header_id
      --                                                 AND btcd.is_deleted = 0
      LEFT JOIN  Hg_Schedule_Occupation ON Hg_Schedule_Occupation.schedule_occupation_id = bfee.schedule_occupation_id
      LEFT JOIN  Hg_Schedule ON Hg_Schedule.schedule_id = Hg_Schedule_Occupation.schedule_id
      LEFT JOIN  Hg_Union_Contract ON Hg_Union_Contract.union_contract_id = Hg_Schedule.union_contract_id
      LEFT JOIN  Ax_Union_Local ON Ax_Union_Local.union_local_id = Hg_Union_Contract.union_local_id
      LEFT JOIN  Cf_Fee_Type ON Cf_Fee_Type.fee_type_id = bfee.fee_type_id
      --LEFT JOIN  Pr_Tax_Type ON Pr_Tax_Type.tax_type_id = btax.tax_type_id
      --LEFT JOIN  Pr_Deduction_Type ON Pr_Deduction_Type.deduction_type_id = btcd.deduction_type_id
      LEFT JOIN  Hg_Contract ON Hg_Contract.contract_id = Hg_Union_Contract.contract_id
      LEFT JOIN  Hg_Contract_Type ON Hg_Contract.contract_type_id = Hg_Contract_Type.contract_type_id
      LEFT JOIN  Ax_Office ON Pr_Invoice_Group.office_id = Ax_Office.office_id
      LEFT JOIN  Eo_Eor_Employee ON Ps_Pay_Sheet.eor_employee_id = Eo_Eor_Employee.eor_employee_id
      LEFT JOIN  Eo_Eor_Employee_Master ON Eo_Eor_Employee.eor_employee_master_id = Eo_Eor_Employee_Master.eor_employee_master_id
      LEFT JOIN  Eo_Eor_Loan_Out_Corp ON Ps_Pay_Sheet.eor_loan_out_corp_id = Eo_Eor_Loan_Out_Corp.eor_loan_out_corp_id
      LEFT JOIN  Em_Project_Employee ON Ps_Pay_Sheet.project_employee_id = Em_Project_Employee.project_employee_id
      LEFT JOIN  Em_Employee ON Em_Employee.employee_id = Em_Project_Employee.employee_id
      LEFT JOIN  Cl_Client_Prod_Job_Num cpjn ON cpjn.client_prod_job_num_id = bfee.client_prod_job_num_id
      WHERE      (Aa_Eor.eor_id = @P_Eor_Id)
                 AND (@P_Invoice_Group_Id_From IS NULL
                       OR (Pr_Invoice_Group.invoice_group_id >= @P_Invoice_Group_Id_From
                           AND Pr_Invoice_Group.invoice_group_id <= @P_Invoice_Group_Id_To))
                 AND (@P_Invoice_Id_From IS NULL
                       OR (Pr_Invoice.invoice_id >= @P_Invoice_Id_From
                           AND Pr_Invoice.invoice_id <= @P_Invoice_Id_To))
                 AND (@P_Invoice_Number_From IS NULL
                       OR (Pr_Invoice.invoice_num >= @P_Invoice_Number_From
                           AND Pr_Invoice.invoice_num <= @P_Invoice_Number_To))
                 AND (@P_Batch_Id_From IS NULL
                       OR (Pa_Batch.batch_id >= @P_Batch_Id_From
                           AND Pa_Batch.batch_id <= @P_Batch_Id_To))
                 AND (@P_Client_Name_From IS NULL
                       OR (Cl_Client.am_customer_num >= @P_Client_Name_From
                           AND Cl_Client.am_customer_num <= @P_Client_Name_To))
                 AND (@P_Proj_Name_From IS NULL
                       OR (Cl_Project.proj_name >= @P_Proj_Name_From
                           AND Cl_Project.proj_name <= @P_Proj_Name_To))
                 AND (@P_Invoice_Date_From IS NULL
                       OR (Pr_Invoice_Group.pay_date >= @P_Invoice_Date_From
                           AND Pr_Invoice_Group.pay_date <= @P_Invoice_Date_To))
                 AND (@P_Office_Id_From IS NULL
                       OR (Pr_Invoice_Group.office_id >= @P_Office_Id_From
                           AND Pr_Invoice_Group.office_id <= @P_Office_Id_To))
                 AND (@P_Process_Center_Name_From IS NULL
                       OR (Ax_Office.process_center_name >= @P_Process_Center_Name_From
                           AND Ax_Office.process_center_name <= @P_Process_Center_Name_To))
                 AND (@P_Client_Id_From IS NULL
                       OR (Pr_Invoice_Group.client_id >= @P_Client_Id_From
                           AND Pr_Invoice_Group.client_id <= @P_Client_Id_To))
                 AND (@P_Project_Id_From IS NULL
                       OR (Pr_Invoice_Group.project_id >= @P_Project_Id_From
                           AND Pr_Invoice_Group.project_id <= @P_Project_Id_To))
                 AND (@P_Union_Local_Id_From IS NULL
                       OR (Ax_Union_Local.union_local_id >= @P_Union_Local_Id_From
                           AND Ax_Union_Local.union_local_id <= @P_Union_Local_Id_To))
                 AND (@P_Union_Id_From IS NULL
                       OR (Ax_Union_Local.union_id >= @P_Union_Id_From
                           AND Ax_Union_Local.union_id <= @P_Union_Id_To))
                 AND (@P_Contract_Id_From IS NULL
                       OR (Hg_Contract.contract_id >= @P_Contract_Id_From
                           AND Hg_Contract.contract_id <= @P_Contract_Id_To))
                 AND (@P_Contract_Name_From IS NULL
                       OR (Hg_Contract.contract_name >= @P_Contract_Name_From
                           AND Hg_Contract.contract_name <= @P_Contract_Name_To))
                 AND (@P_Check_Date_From IS NULL
                       OR (Ps_Pay_Sheet.pay_date >= @P_Check_Date_From
                           AND Ps_Pay_Sheet.pay_date <= @P_Check_Date_To))
                 AND (Pr_Invoice_Group.is_sent_to_accounting = 1
                       OR ((@P_Invoice_Group_Id_From IS NOT NULL
                            AND @P_Invoice_Group_Id_From = @P_Invoice_Group_Id_To)
                            OR (@P_Invoice_Number_From IS NOT NULL
                                AND @P_Invoice_Number_From = @P_Invoice_Number_To)
                            OR (@P_Batch_Id_From IS NOT NULL
                                AND @P_Batch_Id_From = @P_Batch_Id_To)))



      IF OBJECT_ID('tempdb..#tmpBillingWCCostCodes') IS NOT NULL
        DROP TABLE #tmpbillingwccostcodes
  END

Go

GRANT EXECUTE ON [CapsPay].[rp_stt_billings_v2] TO [db_executor]

Go 
