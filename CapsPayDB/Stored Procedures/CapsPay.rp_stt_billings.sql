SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [CapsPay].[rp_stt_billings] @P_Eor_Id                   TINYINT,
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
                                                @P_Client_Id           VARCHAR(max),
                                                @P_Project_Id          VARCHAR(max),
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

          DECLARE @Sql NVARCHAR(Max);

          CREATE TABLE #tmp_client_id
            (
               client_id INT
            )

          SET @Sql='INSERT INTO #tmp_client_id Select '
                   + REPLACE(@P_Client_Id, ',', ' UNION ALL Select ')

          EXEC sp_executesql
            @Sql

          CREATE TABLE #tmp_project_id
            (
               project_id INT
            )

          SET @Sql='INSERT INTO #tmp_project_id Select '
                   + REPLACE(@P_Project_Id, ',', ' UNION ALL Select ')

          EXEC sp_executesql
            @Sql

/* taxes  */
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
                 tch.timecard_header_id,
                 ps.pay_sheet_id,
                 ps.pay_date AS pay_sheet_pay_date,
                 invg.invoice_group_id,
                 tch.timecard_header_id AS pay_card_id,
                 pb.batch_id,
                 inv.invoice_id,
                 inv.invoice_num,
                 invg.pay_date AS invoice_date,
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
				 btax.tk1_val_fringe AS tk1_val_fringe,
                 hgsch_occ.occ_code,
                 hgsch_occ.description AS occ_description,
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
                 btax.work_date AS work_date,
                 btax.work_state AS work_state,
                 CASE
                   WHEN Pr_Tax_Type.mastertax_code LIKE '%WA II%' THEN
                     'W'
                   ELSE
                     CASE
                       WHEN btax.timecard_billing_tax_id IS NOT NULL THEN
                         'T'
                     END

                 END AS line_type,
                 btax.description AS billing_description,
                 btax.amount AS amount,

				  0 AS fee_amount,
                 (CASE
                    WHEN btax.tax_type_id IS NOT NULL
                         AND isnull(Pr_Tax_Type.mastertax_code, '') NOT LIKE '%WA II%' THEN
                      isnull(btax.amount, 0)
                    ELSE
                      0
                  END) AS tax_amount,

				  0 AS wc_amount,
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
                 ulocal.union_local_id AS idUnionLocal,
                 ulocal.union_id,
                 ulocal.description AS union_description,
                 con.contract_id,
                 con.contract_name,
                 con.description AS contract_description,
                 cont_type.contract_type,
                 ps.project_employee_id AS idproject_employee,
                 ps.eor_employee_id AS ideor_employee,
                 CASE isnull(eor_corp.eor_loan_out_corp_id, 0)
                   WHEN 0 THEN
                     0
                   ELSE
                     1
                 END AS pay_card_is_corp,
                 emp_master.last_name AS eor_employee_last_name,
                 emp_master.first_name AS eor_employee_first_name,
                 emp_master.middle_initial AS eor_employee_middle_initial,
                 emp_master.ssn AS eor_employee_ssn,
                 eor_corp.corp_name AS eor_loan_out_corp_name,
                 eor_corp.fed_id AS eor_loan_out_corp_fed_id,
                 em.am_employee_num AS am_employee_num,
                 invg.eor_id,
                 eor.corp_code AS eor_corp_code,
                 eor.corp_name AS eor_corp_name,
                 invg.office_id,
                 ofce.process_center_name,
                 ofce.process_center_name AS office_process_center_name,
                 ofce.addr_line_1 AS office_addr_line_1,
                 ofce.addr_line_2 AS office_addr_line_2,
                 ofce.addr_city AS office_addr_city,
                 ofce.addr_state AS office_addr_state,
                 ofce.addr_zip AS office_addr_zip,
                 ofce.addr_country AS office_addr_country,
                 ofce.phone AS office_phone,
                 invg.client_id,
                 cli.client_name,
                 invg.project_id,
                 proj.proj_name,
                 proj.job_number,
                 cpjn.client_prod_job_num_id AS client_prod_job_num,
                 invg.is_checks_printed,
                 invg.is_sent_to_accounting
      FROM       CapsPay.Pa_Batch pb
      INNER JOIN CapsPay.Cl_Project proj ON pb.project_id = proj.project_id
                               AND pb.is_deleted = 0
      INNER JOIN CapsPay.Cl_Client cli ON proj.client_id = cli.client_id
      INNER JOIN CapsPay.Pr_Invoice inv ON pb.invoice_id = inv.invoice_id
                               AND inv.is_deleted = 0
      INNER JOIN CapsPay.Pr_Invoice_Group invg ON inv.invoice_group_id = invg.invoice_group_id
                                     AND invg.is_deleted = 0
                 AND (@P_Invoice_Group_Id_From IS NULL
                       OR (invg.invoice_group_id >= @P_Invoice_Group_Id_From
                           AND invg.invoice_group_id <= @P_Invoice_Group_Id_To))
      INNER JOIN CapsPay.Tc_Timecard_Header tch ON pb.batch_id = tch.batch_id
                                       AND tch.is_deleted = 0
      INNER JOIN CapsPay.Ps_Pay_Sheet ps ON tch.pay_sheet_id = ps.pay_sheet_id
                                 AND ps.is_deleted = 0
                 AND (@P_Invoice_Group_Id_From IS NULL
                       OR (ps.invoice_group_id >= @P_Invoice_Group_Id_From
                           AND ps.invoice_group_id <= @P_Invoice_Group_Id_To))
      INNER JOIN CapsPay.Aa_Eor eor ON invg.eor_id = eor.eor_id
      INNER JOIN  CapsPay.Tc_Timecard_Billing_Tax btax ON tch.timecard_header_id = btax.timecard_header_id
                                                 AND btax.is_deleted = 0
      LEFT JOIN  CapsPay.Hg_Schedule_Occupation hgsch_occ ON hgsch_occ.schedule_occupation_id = btax.schedule_occupation_id
      LEFT JOIN  CapsPay.Hg_Schedule hg_sch ON hg_sch.schedule_id = hgsch_occ.schedule_id
      LEFT JOIN  CapsPay.Hg_Union_Contract hgUnCon ON hgUnCon.union_contract_id = hg_sch.union_contract_id
      LEFT JOIN  CapsPay.Ax_Union_Local ulocal ON ulocal.union_local_id = hgUnCon.union_local_id
      LEFT JOIN  CapsPay.Pr_Tax_Type ON Pr_Tax_Type.tax_type_id = btax.tax_type_id
      LEFT JOIN  CapsPay.Hg_Contract con ON con.contract_id = hgUnCon.contract_id
      LEFT JOIN  CapsPay.Hg_Contract_Type cont_type ON con.contract_type_id = cont_type.contract_type_id
      LEFT JOIN  CapsPay.Ax_Office ofce ON invg.Invoice_Office_Id = ofce.office_id
      LEFT JOIN  CapsPay.Eo_Eor_Employee emp ON ps.eor_employee_id = emp.eor_employee_id
      LEFT JOIN  CapsPay.Eo_Eor_Employee_Master emp_master ON emp.eor_employee_master_id = emp_master.eor_employee_master_id
      LEFT JOIN  CapsPay.Eo_Eor_Loan_Out_Corp eor_corp ON ps.eor_loan_out_corp_id = eor_corp.eor_loan_out_corp_id
      LEFT JOIN  CapsPay.Em_Project_Employee proj_emp ON ps.project_employee_id = proj_emp.project_employee_id
      LEFT JOIN  CapsPay.Em_Employee em ON em.employee_id = proj_emp.employee_id
      LEFT JOIN  CapsPay.Cl_Client_Prod_Job_Num cpjn ON cpjn.client_prod_job_num_id = btax.client_prod_job_num_id
      WHERE      (eor.eor_id = @P_Eor_Id)
                 AND (@P_Invoice_Group_Id_From IS NULL
                       OR (invg.invoice_group_id >= @P_Invoice_Group_Id_From
                           AND invg.invoice_group_id <= @P_Invoice_Group_Id_To))
                 AND (@P_Invoice_Id_From IS NULL
                       OR (inv.invoice_id >= @P_Invoice_Id_From
                           AND inv.invoice_id <= @P_Invoice_Id_To))
                 AND (@P_Invoice_Number_From IS NULL
                       OR (inv.invoice_num >= @P_Invoice_Number_From
                           AND inv.invoice_num <= @P_Invoice_Number_To))
                 AND (@P_Batch_Id_From IS NULL
                       OR (pb.batch_id >= @P_Batch_Id_From
                           AND pb.batch_id <= @P_Batch_Id_To))
                 AND (@P_Invoice_Date_From IS NULL
                       OR (invg.pay_date >= @P_Invoice_Date_From
                           AND invg.pay_date <= @P_Invoice_Date_To))
                 AND (@P_Office_Id_From IS NULL
                       OR (invg.office_id >= @P_Office_Id_From
                           AND invg.office_id <= @P_Office_Id_To))
                 AND (@P_Process_Center_Name_From IS NULL
                       OR (ofce.process_center_name >= @P_Process_Center_Name_From
                           AND ofce.process_center_name <= @P_Process_Center_Name_To))
                            AND (@P_Client_Id IS NULL
                                  OR (cli.client_id IN (SELECT *
                                                       FROM   #tmp_client_id)))
                            AND (@P_Project_Id IS NULL
                                  OR (proj.project_id IN (SELECT *
                                                          FROM   #tmp_project_id)))
                 AND (@P_Union_Local_Id_From IS NULL
                       OR (ulocal.union_local_id >= @P_Union_Local_Id_From
                           AND ulocal.union_local_id <= @P_Union_Local_Id_To))
                 AND (@P_Union_Id_From IS NULL
                       OR (ulocal.union_id >= @P_Union_Id_From
                           AND ulocal.union_id <= @P_Union_Id_To))
                 AND (@P_Contract_Id_From IS NULL
                       OR (con.contract_id >= @P_Contract_Id_From
                           AND con.contract_id <= @P_Contract_Id_To))
                 AND (@P_Contract_Name_From IS NULL
                       OR (con.contract_name >= @P_Contract_Name_From
                           AND con.contract_name <= @P_Contract_Name_To))
                 AND (@P_Check_Date_From IS NULL
                       OR (ps.pay_date >= @P_Check_Date_From
                           AND ps.pay_date <= @P_Check_Date_To))
                 AND (invg.is_sent_to_accounting = 1
                       OR ((@P_Invoice_Group_Id_From IS NOT NULL
                            AND @P_Invoice_Group_Id_From = @P_Invoice_Group_Id_To)
                            OR (@P_Invoice_Number_From IS NOT NULL
                                AND @P_Invoice_Number_From = @P_Invoice_Number_To)
                            OR (@P_Batch_Id_From IS NOT NULL
                                AND @P_Batch_Id_From = @P_Batch_Id_To)))
      /* fees  */
	  UNION ALL
      SELECT     bfee.timecard_billing_fee_id AS timecard_billing_id,
                 tch.timecard_header_id,
                 ps.pay_sheet_id,
                 ps.pay_date AS pay_sheet_pay_date,
                 invg.invoice_group_id,
                 tch.timecard_header_id AS pay_card_id,
                 pb.batch_id,
                 inv.invoice_id,
                 inv.invoice_num,
                 invg.pay_date AS invoice_date,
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
                 hgsch_occ.occ_code,
                 hgsch_occ.description AS occ_description,
                 bfee.fee_type_id AS idFeeType,
                 Cf_Fee_Type.fee_type,
                 Cf_Fee_Type.description AS fee_description,
                 Cf_Fee_Type.overhead_type_id AS idoverhead_type,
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
                 ulocal.union_local_id AS idUnionLocal,
                 ulocal.union_id,
                 ulocal.description AS union_description,
                 con.contract_id,
                 con.contract_name,
                 con.description AS contract_description,
                 cont_type.contract_type,
                 ps.project_employee_id AS idproject_employee,
                 ps.eor_employee_id AS ideor_employee,
                 CASE isnull(eor_corp.eor_loan_out_corp_id, 0)
                   WHEN 0 THEN
                     0
                   ELSE
                     1
                 END AS pay_card_is_corp,
                 emp_master.last_name AS eor_employee_last_name,
                 emp_master.first_name AS eor_employee_first_name,
                 emp_master.middle_initial AS eor_employee_middle_initial,
                 emp_master.ssn AS eor_employee_ssn,
                 eor_corp.corp_name AS eor_loan_out_corp_name,
                 eor_corp.fed_id AS eor_loan_out_corp_fed_id,
                 em.am_employee_num AS am_employee_num,
                 invg.eor_id,
                 eor.corp_code AS eor_corp_code,
                 eor.corp_name AS eor_corp_name,
                 invg.office_id,
                 ofce.process_center_name,
                 ofce.process_center_name AS office_process_center_name,
                 ofce.addr_line_1 AS office_addr_line_1,
                 ofce.addr_line_2 AS office_addr_line_2,
                 ofce.addr_city AS office_addr_city,
                 ofce.addr_state AS office_addr_state,
                 ofce.addr_zip AS office_addr_zip,
                 ofce.addr_country AS office_addr_country,
                 ofce.phone AS office_phone,
                 invg.client_id,
                 cli.client_name,
                 invg.project_id,
                 proj.proj_name,
                 proj.job_number,
                 cpjn.client_prod_job_num_id AS client_prod_job_num,
                 invg.is_checks_printed,
                 invg.is_sent_to_accounting
      FROM       CapsPay.Pa_Batch pb
      INNER JOIN CapsPay.Cl_Project proj ON pb.project_id = proj.project_id
                               AND pb.is_deleted = 0
      INNER JOIN CapsPay.Cl_Client cli ON proj.client_id = cli.client_id
      INNER JOIN CapsPay.Pr_Invoice inv ON pb.invoice_id = inv.invoice_id
                               AND inv.is_deleted = 0
      INNER JOIN CapsPay.Pr_Invoice_Group invg ON inv.invoice_group_id = invg.invoice_group_id
                                     AND invg.is_deleted = 0
                 AND (@P_Invoice_Group_Id_From IS NULL
                       OR (invg.invoice_group_id >= @P_Invoice_Group_Id_From
                           AND invg.invoice_group_id <= @P_Invoice_Group_Id_To))
      INNER JOIN CapsPay.Tc_Timecard_Header tch ON pb.batch_id = tch.batch_id
                                       AND tch.is_deleted = 0
      INNER JOIN CapsPay.Ps_Pay_Sheet ps ON tch.pay_sheet_id = ps.pay_sheet_id
                                 AND ps.is_deleted = 0
                 AND (@P_Invoice_Group_Id_From IS NULL
                       OR (ps.invoice_group_id >= @P_Invoice_Group_Id_From
                           AND ps.invoice_group_id <= @P_Invoice_Group_Id_To))
      INNER JOIN CapsPay.Aa_Eor eor ON invg.eor_id = eor.eor_id
      INNER JOIN  CapsPay.Tc_Timecard_Billing_Fee bfee ON tch.timecard_header_id = bfee.timecard_header_id
                                                 AND bfee.is_deleted = 0
      LEFT JOIN  CapsPay.Hg_Schedule_Occupation hgsch_occ ON hgsch_occ.schedule_occupation_id = bfee.schedule_occupation_id
      LEFT JOIN  CapsPay.Hg_Schedule hg_sch ON hg_sch.schedule_id = hgsch_occ.schedule_id
      LEFT JOIN  CapsPay.Hg_Union_Contract hgUnCon ON hgUnCon.union_contract_id = hg_sch.union_contract_id
      LEFT JOIN  CapsPay.Ax_Union_Local ulocal ON ulocal.union_local_id = hgUnCon.union_local_id
      LEFT JOIN  CapsPay.Cf_Fee_Type ON Cf_Fee_Type.fee_type_id = bfee.fee_type_id
      LEFT JOIN  CapsPay.Hg_Contract con ON con.contract_id = hgUnCon.contract_id
      LEFT JOIN  CapsPay.Hg_Contract_Type cont_type ON con.contract_type_id = cont_type.contract_type_id
      LEFT JOIN  CapsPay.Ax_Office ofce ON invg.Invoice_Office_Id = ofce.office_id
      LEFT JOIN  CapsPay.Eo_Eor_Employee emp ON ps.eor_employee_id = emp.eor_employee_id
      LEFT JOIN  CapsPay.Eo_Eor_Employee_Master emp_master ON emp.eor_employee_master_id = emp_master.eor_employee_master_id
      LEFT JOIN  CapsPay.Eo_Eor_Loan_Out_Corp eor_corp ON ps.eor_loan_out_corp_id = eor_corp.eor_loan_out_corp_id
      LEFT JOIN  CapsPay.Em_Project_Employee proj_emp ON ps.project_employee_id = proj_emp.project_employee_id
      LEFT JOIN  CapsPay.Em_Employee em ON em.employee_id = proj_emp.employee_id
      LEFT JOIN  CapsPay.Cl_Client_Prod_Job_Num cpjn ON cpjn.client_prod_job_num_id = bfee.client_prod_job_num_id
      WHERE      (eor.eor_id = @P_Eor_Id)
                 AND (@P_Invoice_Group_Id_From IS NULL
                       OR (invg.invoice_group_id >= @P_Invoice_Group_Id_From
                           AND invg.invoice_group_id <= @P_Invoice_Group_Id_To))
                 AND (@P_Invoice_Id_From IS NULL
                       OR (inv.invoice_id >= @P_Invoice_Id_From
                           AND inv.invoice_id <= @P_Invoice_Id_To))
                 AND (@P_Invoice_Number_From IS NULL
                       OR (inv.invoice_num >= @P_Invoice_Number_From
                           AND inv.invoice_num <= @P_Invoice_Number_To))
                 AND (@P_Batch_Id_From IS NULL
                       OR (pb.batch_id >= @P_Batch_Id_From
                           AND pb.batch_id <= @P_Batch_Id_To))
                 AND (@P_Invoice_Date_From IS NULL
                       OR (invg.pay_date >= @P_Invoice_Date_From
                           AND invg.pay_date <= @P_Invoice_Date_To))
                 AND (@P_Office_Id_From IS NULL
                       OR (invg.office_id >= @P_Office_Id_From
                           AND invg.office_id <= @P_Office_Id_To))
                 AND (@P_Process_Center_Name_From IS NULL
                       OR (ofce.process_center_name >= @P_Process_Center_Name_From
                           AND ofce.process_center_name <= @P_Process_Center_Name_To))
                            AND (@P_Client_Id IS NULL
                                  OR (cli.client_id IN (SELECT *
                                                       FROM   #tmp_client_id)))
                            AND (@P_Project_Id IS NULL
                                  OR (proj.project_id IN (SELECT *
                                                          FROM   #tmp_project_id)))
                 AND (@P_Union_Local_Id_From IS NULL
                       OR (ulocal.union_local_id >= @P_Union_Local_Id_From
                           AND ulocal.union_local_id <= @P_Union_Local_Id_To))
                 AND (@P_Union_Id_From IS NULL
                       OR (ulocal.union_id >= @P_Union_Id_From
                           AND ulocal.union_id <= @P_Union_Id_To))
                 AND (@P_Contract_Id_From IS NULL
                       OR (con.contract_id >= @P_Contract_Id_From
                           AND con.contract_id <= @P_Contract_Id_To))
                 AND (@P_Contract_Name_From IS NULL
                       OR (con.contract_name >= @P_Contract_Name_From
                           AND con.contract_name <= @P_Contract_Name_To))
                 AND (@P_Check_Date_From IS NULL
                       OR (ps.pay_date >= @P_Check_Date_From
                           AND ps.pay_date <= @P_Check_Date_To))
                 AND (invg.is_sent_to_accounting = 1
                       OR ((@P_Invoice_Group_Id_From IS NOT NULL
                            AND @P_Invoice_Group_Id_From = @P_Invoice_Group_Id_To)
                            OR (@P_Invoice_Number_From IS NOT NULL
                                AND @P_Invoice_Number_From = @P_Invoice_Number_To)
                            OR (@P_Batch_Id_From IS NOT NULL
                                AND @P_Batch_Id_From = @P_Batch_Id_To)))
     /* workers comp */
	  UNION ALL
      SELECT     bwc.timecard_billing_workers_comp_id AS timecard_billing_id,
                 tch.timecard_header_id,
                 ps.pay_sheet_id,
                 ps.pay_date AS pay_sheet_pay_date,
                 invg.invoice_group_id,
                 tch.timecard_header_id AS pay_card_id,
                 pb.batch_id,
                 inv.invoice_id,
                 inv.invoice_num,
                 invg.pay_date AS invoice_date,
                 bwc.tk1_val AS TK1_val,
                 bwc.tk2_val AS tk2_val,
                 bwc.tk3_val AS tk3_val,
                 bwc.tk4_val AS tk4_val,
                 bwc.tk5_val AS tk5_val,
                 bwc.tk6_val AS tk6_val,
                 bwc.tk7_val AS tk7_val,
                 bwc.tk8_val AS tk8_val,
                 bwc.tk9_val AS tk9_val,
                 bwc.tk10_val AS tk10_val,
				 bwc.tk1_val_fringe AS tk1_val_fringe,
                 hgsch_occ.occ_code,
                 hgsch_occ.description AS occ_description,
                 null AS idFeeType,
                 '' as fee_type,
                 '' AS fee_description,
                 NULL AS idoverhead_type,
				 NULL AS idTax_type,
                 '' AS tax_type,
				 NULL AS tax_type_overhead_type,
                 '' AS tax_type_mastertax_code,
                 '' AS tax_type_description,
                 '' AS tax_type_state,
                 0 AS tax_type_is_employer,
                 0 AS tax_type_is_fed,
                 0 AS tax_type_is_state,
                 0 AS tax_type_is_local,
				 bwc.wc_code_id AS idwc_code,
                 NULL AS deduction_type_id,
                 '' AS deduction_type,
                 '' AS deduction_type_description,
                 COALESCE(bwc.work_date, pb.work_start_date) AS work_date,
                 COALESCE(bwc.work_state, '') AS work_state,
				 'W' AS line_type,
                 IIF(LEN(RTRIM(LTRIM(ISNULL(bwc.description, ''))))=0, 'WC', bwc.description) AS billing_description,
                 COALESCE(bwc.amount, 0) AS amount,
				  0.00 AS fee_amount,
				  0.00 AS tax_amount, 
				  COALESCE(bwc.amount, 0) AS wc_amount,
				  0.00 AS deduction_amount,
				  0.00 AS er_fica,
				  0.00 AS er_medicare,
				  0.00 AS ee_fica,
				  0.00 AS ee_fica,
				  0.00 AS er_futa,
				  0.00 AS er_suta,
				  0.00 AS ee_futa,
				  0.00 AS ee_suta,
                 ulocal.union_local_id AS idUnionLocal,
                 ulocal.union_id,
                 ulocal.description AS union_description,
                 con.contract_id,
                 con.contract_name,
                 con.description AS contract_description,
                 cont_type.contract_type,
                 ps.project_employee_id AS idproject_employee,
                 ps.eor_employee_id AS ideor_employee,
                 CASE isnull(eor_corp.eor_loan_out_corp_id, 0)
                   WHEN 0 THEN
                     0
                   ELSE
                     1
                 END AS pay_card_is_corp,
                 emp_master.last_name AS eor_employee_last_name,
                 emp_master.first_name AS eor_employee_first_name,
                 emp_master.middle_initial AS eor_employee_middle_initial,
                 emp_master.ssn AS eor_employee_ssn,
                 eor_corp.corp_name AS eor_loan_out_corp_name,
                 eor_corp.fed_id AS eor_loan_out_corp_fed_id,
                 em.am_employee_num AS am_employee_num,
                 invg.eor_id,
                 eor.corp_code AS eor_corp_code,
                 eor.corp_name AS eor_corp_name,
                 invg.office_id,
                 ofce.process_center_name,
                 ofce.process_center_name AS office_process_center_name,
                 ofce.addr_line_1 AS office_addr_line_1,
                 ofce.addr_line_2 AS office_addr_line_2,
                 ofce.addr_city AS office_addr_city,
                 ofce.addr_state AS office_addr_state,
                 ofce.addr_zip AS office_addr_zip,
                 ofce.addr_country AS office_addr_country,
                 ofce.phone AS office_phone,
                 invg.client_id,
                 cli.client_name,
                 invg.project_id,
                 proj.proj_name,
                 proj.job_number,
                 cpjn.client_prod_job_num_id AS client_prod_job_num,
                 invg.is_checks_printed,
                 invg.is_sent_to_accounting
      FROM       CapsPay.Pa_Batch pb
      INNER JOIN CapsPay.Cl_Project proj ON pb.project_id = proj.project_id
                               AND pb.is_deleted = 0
      INNER JOIN CapsPay.Cl_Client cli ON proj.client_id = cli.client_id
      INNER JOIN CapsPay.Pr_Invoice inv ON pb.invoice_id = inv.invoice_id
                               AND inv.is_deleted = 0
      INNER JOIN CapsPay.Pr_Invoice_Group invg ON inv.invoice_group_id = invg.invoice_group_id
                                     AND invg.is_deleted = 0
                 AND (@P_Invoice_Group_Id_From IS NULL
                       OR (invg.invoice_group_id >= @P_Invoice_Group_Id_From
                           AND invg.invoice_group_id <= @P_Invoice_Group_Id_To))
      INNER JOIN CapsPay.Tc_Timecard_Header tch ON pb.batch_id = tch.batch_id
                                       AND tch.is_deleted = 0
      INNER JOIN CapsPay.Ps_Pay_Sheet ps ON tch.pay_sheet_id = ps.pay_sheet_id
                                 AND ps.is_deleted = 0
                 AND (@P_Invoice_Group_Id_From IS NULL
                       OR (ps.invoice_group_id >= @P_Invoice_Group_Id_From
                           AND ps.invoice_group_id <= @P_Invoice_Group_Id_To))
      INNER JOIN CapsPay.Aa_Eor eor ON invg.eor_id = eor.eor_id
      INNER JOIN  CapsPay.Tc_Timecard_Billing_Workers_Comp bwc ON tch.timecard_header_id = bwc.timecard_header_id
                                                         AND bwc.is_deleted = 0
      LEFT JOIN  CapsPay.Hg_Schedule_Occupation hgsch_occ ON hgsch_occ.schedule_occupation_id = bwc.schedule_occupation_id
      LEFT JOIN  CapsPay.Hg_Schedule hg_sch ON hg_sch.schedule_id = hgsch_occ.schedule_id
      LEFT JOIN  CapsPay.Hg_Union_Contract hgUnCon ON hgUnCon.union_contract_id = hg_sch.union_contract_id
      LEFT JOIN  CapsPay.Ax_Union_Local ulocal ON ulocal.union_local_id = hgUnCon.union_local_id
      LEFT JOIN  CapsPay.Hg_Contract con ON con.contract_id = hgUnCon.contract_id
      LEFT JOIN  CapsPay.Hg_Contract_Type cont_type ON con.contract_type_id = cont_type.contract_type_id
      LEFT JOIN  CapsPay.Ax_Office ofce ON invg.Invoice_Office_Id = ofce.office_id
      LEFT JOIN  CapsPay.Eo_Eor_Employee emp ON ps.eor_employee_id = emp.eor_employee_id
      LEFT JOIN  CapsPay.Eo_Eor_Employee_Master emp_master ON emp.eor_employee_master_id = emp_master.eor_employee_master_id
      LEFT JOIN  CapsPay.Eo_Eor_Loan_Out_Corp eor_corp ON ps.eor_loan_out_corp_id = eor_corp.eor_loan_out_corp_id
      LEFT JOIN  CapsPay.Em_Project_Employee proj_emp ON ps.project_employee_id = proj_emp.project_employee_id
      LEFT JOIN  CapsPay.Em_Employee em ON em.employee_id = proj_emp.employee_id
      LEFT JOIN  CapsPay.Cl_Client_Prod_Job_Num cpjn ON cpjn.client_prod_job_num_id = COALESCE(bwc.client_prod_job_num_id, null)
      WHERE      (eor.eor_id = @P_Eor_Id)
                 AND (@P_Invoice_Group_Id_From IS NULL
                       OR (invg.invoice_group_id >= @P_Invoice_Group_Id_From
                           AND invg.invoice_group_id <= @P_Invoice_Group_Id_To))
                 AND (@P_Invoice_Id_From IS NULL
                       OR (inv.invoice_id >= @P_Invoice_Id_From
                           AND inv.invoice_id <= @P_Invoice_Id_To))
                 AND (@P_Invoice_Number_From IS NULL
                       OR (inv.invoice_num >= @P_Invoice_Number_From
                           AND inv.invoice_num <= @P_Invoice_Number_To))
                 AND (@P_Batch_Id_From IS NULL
                       OR (pb.batch_id >= @P_Batch_Id_From
                           AND pb.batch_id <= @P_Batch_Id_To))
                 AND (@P_Invoice_Date_From IS NULL
                       OR (invg.pay_date >= @P_Invoice_Date_From
                           AND invg.pay_date <= @P_Invoice_Date_To))
                 AND (@P_Office_Id_From IS NULL
                       OR (invg.office_id >= @P_Office_Id_From
                           AND invg.office_id <= @P_Office_Id_To))
                 AND (@P_Process_Center_Name_From IS NULL
                       OR (ofce.process_center_name >= @P_Process_Center_Name_From
                           AND ofce.process_center_name <= @P_Process_Center_Name_To))
                            AND (@P_Client_Id IS NULL
                                  OR (cli.client_id IN (SELECT *
                                                       FROM   #tmp_client_id)))
                            AND (@P_Project_Id IS NULL
                                  OR (proj.project_id IN (SELECT *
                                                          FROM   #tmp_project_id)))
                 AND (@P_Union_Local_Id_From IS NULL
                       OR (ulocal.union_local_id >= @P_Union_Local_Id_From
                           AND ulocal.union_local_id <= @P_Union_Local_Id_To))
                 AND (@P_Union_Id_From IS NULL
                       OR (ulocal.union_id >= @P_Union_Id_From
                           AND ulocal.union_id <= @P_Union_Id_To))
                 AND (@P_Contract_Id_From IS NULL
                       OR (con.contract_id >= @P_Contract_Id_From
                           AND con.contract_id <= @P_Contract_Id_To))
                 AND (@P_Contract_Name_From IS NULL
                       OR (con.contract_name >= @P_Contract_Name_From
                           AND con.contract_name <= @P_Contract_Name_To))
                 AND (@P_Check_Date_From IS NULL
                       OR (ps.pay_date >= @P_Check_Date_From
                           AND ps.pay_date <= @P_Check_Date_To))
                 AND (invg.is_sent_to_accounting = 1
                       OR ((@P_Invoice_Group_Id_From IS NOT NULL
                            AND @P_Invoice_Group_Id_From = @P_Invoice_Group_Id_To)
                            OR (@P_Invoice_Number_From IS NOT NULL
                                AND @P_Invoice_Number_From = @P_Invoice_Number_To)
                            OR (@P_Batch_Id_From IS NOT NULL
                                AND @P_Batch_Id_From = @P_Batch_Id_To)))
      /* billing deductions */
	  UNION ALL
      SELECT     ded.Timecard_Billing_Deduction_Id AS timecard_billing_id,
                 tch.timecard_header_id,
                 ps.pay_sheet_id,
                 ps.pay_date AS pay_sheet_pay_date,
                 invg.invoice_group_id,
                 tch.timecard_header_id AS pay_card_id,
                 pb.batch_id,
                 inv.invoice_id,
                 inv.invoice_num,
                 invg.pay_date AS invoice_date,
                 ded.tk1_val AS TK1_val,
                 ded.tk2_val AS tk2_val,
                 ded.tk3_val AS tk3_val,
                 ded.tk4_val AS tk4_val,
                 ded.tk5_val AS tk5_val,
                 ded.tk6_val AS tk6_val,
                 ded.tk7_val AS tk7_val,
                 ded.tk8_val AS tk8_val,
                 ded.tk9_val AS tk9_val,
                 ded.tk10_val AS tk10_val, 
				 COALESCE(ded.tk1_val, ded.tk1_val_fringe) AS tk1_val_fringe,
                 hgsch_occ.occ_code,
                 hgsch_occ.description AS occ_description,
                 null AS idFeeType,
                 '' as fee_type,
                 '' AS fee_description,
                 NULL AS idoverhead_type,
				 NULL AS idTax_type,
                 '' AS tax_type,
				 NULL AS tax_type_overhead_type,
                 '' AS tax_type_mastertax_code,
                 '' AS tax_type_description,
                 '' AS tax_type_state,
                 0 AS tax_type_is_employer,
                 0 AS tax_type_is_fed,
                 0 AS tax_type_is_state,
                 0 AS tax_type_is_local,
				 null AS idwc_code,
                 ded_type.Deduction_Type_Id AS deduction_type_id,
                 ded_type.Deduction_Type AS deduction_type,
                 ded_type.Description AS deduction_type_description,
                 COALESCE(ded.work_date, pb.work_start_date) AS work_date,
                 COALESCE(ded.work_state, '') AS work_state, 
				 'D' AS line_type,
                 IIF(LEN(RTRIM(LTRIM(ISNULL(ded.Description, ''))))=0, 'DEDUCTION', ded.Description)  AS billing_description,
                 COALESCE(ded.amount, 0) AS amount,
				  0.00 AS fee_amount,
				  0.00 AS tax_amount,
				  0.00 AS wc_amount,
				  COALESCE(ded.amount, 0) AS deduction_amount,
				  0.00 AS er_fica,
				  0.00 AS er_medicare,
				  0.00 AS ee_fica, 
				  0.00 AS ee_fica,
				  0.00 AS er_futa,
				  0.00 AS er_suta,
				  0.00 AS ee_futa,
				  0.00 AS ee_suta,
                 ulocal.union_local_id AS idUnionLocal,
                 ulocal.union_id,
                 ulocal.description AS union_description,
                 con.contract_id,
                 con.contract_name,
                 con.description AS contract_description,
                 cont_type.contract_type,
                 ps.project_employee_id AS idproject_employee,
                 ps.eor_employee_id AS ideor_employee,
                 CASE isnull(eor_corp.eor_loan_out_corp_id, 0)
                   WHEN 0 THEN
                     0
                   ELSE
                     1
                 END AS pay_card_is_corp,
                 emp_master.last_name AS eor_employee_last_name,
                 emp_master.first_name AS eor_employee_first_name,
                 emp_master.middle_initial AS eor_employee_middle_initial,
                 emp_master.ssn AS eor_employee_ssn,
                 eor_corp.corp_name AS eor_loan_out_corp_name,
                 eor_corp.fed_id AS eor_loan_out_corp_fed_id,
                 em.am_employee_num AS am_employee_num,
                 invg.eor_id,
                 eor.corp_code AS eor_corp_code,
                 eor.corp_name AS eor_corp_name,
                 invg.office_id,
                 ofce.process_center_name,
                 ofce.process_center_name AS office_process_center_name,
                 ofce.addr_line_1 AS office_addr_line_1,
                 ofce.addr_line_2 AS office_addr_line_2,
                 ofce.addr_city AS office_addr_city,
                 ofce.addr_state AS office_addr_state,
                 ofce.addr_zip AS office_addr_zip,
                 ofce.addr_country AS office_addr_country,
                 ofce.phone AS office_phone,
                 invg.client_id,
                 cli.client_name,
                 invg.project_id,
                 proj.proj_name,
                 proj.job_number,
                 cpjn.client_prod_job_num_id AS client_prod_job_num,
                 invg.is_checks_printed,
                 invg.is_sent_to_accounting
      FROM       CapsPay.Pa_Batch pb
      INNER JOIN CapsPay.Cl_Project proj ON pb.project_id = proj.project_id
                               AND pb.is_deleted = 0
      INNER JOIN CapsPay.Cl_Client cli ON proj.client_id = cli.client_id
      INNER JOIN CapsPay.Pr_Invoice inv ON pb.invoice_id = inv.invoice_id
                               AND inv.is_deleted = 0
      INNER JOIN CapsPay.Pr_Invoice_Group invg ON inv.invoice_group_id = invg.invoice_group_id
                                     AND invg.is_deleted = 0
                 AND (@P_Invoice_Group_Id_From IS NULL
                       OR (invg.invoice_group_id >= @P_Invoice_Group_Id_From
                           AND invg.invoice_group_id <= @P_Invoice_Group_Id_To))
      INNER JOIN CapsPay.Tc_Timecard_Header tch ON pb.batch_id = tch.batch_id
                                       AND tch.is_deleted = 0
      INNER JOIN CapsPay.Ps_Pay_Sheet ps ON tch.pay_sheet_id = ps.pay_sheet_id
                                 AND ps.is_deleted = 0
                 AND (@P_Invoice_Group_Id_From IS NULL
                       OR (ps.invoice_group_id >= @P_Invoice_Group_Id_From
                           AND ps.invoice_group_id <= @P_Invoice_Group_Id_To))
      INNER JOIN CapsPay.Aa_Eor eor ON invg.eor_id = eor.eor_id
      INNER JOIN  CapsPay.Tc_Timecard_Billing_Deduction ded ON tch.timecard_header_id = ded.timecard_header_id
                                                       AND ded.is_deleted = 0
      LEFT JOIN  CapsPay.Hg_Schedule_Occupation hgsch_occ ON hgsch_occ.schedule_occupation_id = ded.schedule_occupation_id
      LEFT JOIN  CapsPay.Hg_Schedule hg_sch ON hg_sch.schedule_id = hgsch_occ.schedule_id
      LEFT JOIN  CapsPay.Hg_Union_Contract hgUnCon ON hgUnCon.union_contract_id = hg_sch.union_contract_id
      LEFT JOIN  CapsPay.Ax_Union_Local ulocal ON ulocal.union_local_id = hgUnCon.union_local_id
      LEFT JOIN  CapsPay.Pr_Deduction_Type ded_type ON ded_type.deduction_type_id = ded.deduction_type_id
      LEFT JOIN  CapsPay.Hg_Contract con ON con.contract_id = hgUnCon.contract_id
      LEFT JOIN  CapsPay.Hg_Contract_Type cont_type ON con.contract_type_id = cont_type.contract_type_id
      LEFT JOIN  CapsPay.Ax_Office ofce ON invg.Invoice_Office_Id = ofce.office_id
      LEFT JOIN  CapsPay.Eo_Eor_Employee emp ON ps.eor_employee_id = emp.eor_employee_id
      LEFT JOIN  CapsPay.Eo_Eor_Employee_Master emp_master ON emp.eor_employee_master_id = emp_master.eor_employee_master_id
      LEFT JOIN  CapsPay.Eo_Eor_Loan_Out_Corp eor_corp ON ps.eor_loan_out_corp_id = eor_corp.eor_loan_out_corp_id
      LEFT JOIN  CapsPay.Em_Project_Employee proj_emp ON ps.project_employee_id = proj_emp.project_employee_id
      LEFT JOIN  CapsPay.Em_Employee em ON em.employee_id = proj_emp.employee_id
      LEFT JOIN  CapsPay.Cl_Client_Prod_Job_Num cpjn ON cpjn.client_prod_job_num_id = COALESCE(ded.client_prod_job_num_id, null)
      WHERE      (eor.eor_id = @P_Eor_Id)
                 AND (@P_Invoice_Group_Id_From IS NULL
                       OR (invg.invoice_group_id >= @P_Invoice_Group_Id_From
                           AND invg.invoice_group_id <= @P_Invoice_Group_Id_To))
                 AND (@P_Invoice_Id_From IS NULL
                       OR (inv.invoice_id >= @P_Invoice_Id_From
                           AND inv.invoice_id <= @P_Invoice_Id_To))
                 AND (@P_Invoice_Number_From IS NULL
                       OR (inv.invoice_num >= @P_Invoice_Number_From
                           AND inv.invoice_num <= @P_Invoice_Number_To))
                 AND (@P_Batch_Id_From IS NULL
                       OR (pb.batch_id >= @P_Batch_Id_From
                           AND pb.batch_id <= @P_Batch_Id_To))
                 AND (@P_Invoice_Date_From IS NULL
                       OR (invg.pay_date >= @P_Invoice_Date_From
                           AND invg.pay_date <= @P_Invoice_Date_To))
                 AND (@P_Office_Id_From IS NULL
                       OR (invg.office_id >= @P_Office_Id_From
                           AND invg.office_id <= @P_Office_Id_To))
                 AND (@P_Process_Center_Name_From IS NULL
                       OR (ofce.process_center_name >= @P_Process_Center_Name_From
                           AND ofce.process_center_name <= @P_Process_Center_Name_To))
                            AND (@P_Client_Id IS NULL
                                  OR (cli.client_id IN (SELECT *
                                                       FROM   #tmp_client_id)))
                            AND (@P_Project_Id IS NULL
                                  OR (proj.project_id IN (SELECT *
                                                          FROM   #tmp_project_id)))
                 AND (@P_Union_Local_Id_From IS NULL
                       OR (ulocal.union_local_id >= @P_Union_Local_Id_From
                           AND ulocal.union_local_id <= @P_Union_Local_Id_To))
                 AND (@P_Union_Id_From IS NULL
                       OR (ulocal.union_id >= @P_Union_Id_From
                           AND ulocal.union_id <= @P_Union_Id_To))
                 AND (@P_Contract_Id_From IS NULL
                       OR (con.contract_id >= @P_Contract_Id_From
                           AND con.contract_id <= @P_Contract_Id_To))
                 AND (@P_Contract_Name_From IS NULL
                       OR (con.contract_name >= @P_Contract_Name_From
                           AND con.contract_name <= @P_Contract_Name_To))
                 AND (@P_Check_Date_From IS NULL
                       OR (ps.pay_date >= @P_Check_Date_From
                           AND ps.pay_date <= @P_Check_Date_To))
                 AND (invg.is_sent_to_accounting = 1
                       OR ((@P_Invoice_Group_Id_From IS NOT NULL
                            AND @P_Invoice_Group_Id_From = @P_Invoice_Group_Id_To)
                            OR (@P_Invoice_Number_From IS NOT NULL
                                AND @P_Invoice_Number_From = @P_Invoice_Number_To)
                            OR (@P_Batch_Id_From IS NOT NULL
                                AND @P_Batch_Id_From = @P_Batch_Id_To)))

      IF OBJECT_ID('tempdb..#tmpBillingWCCostCodes') IS NOT NULL
        DROP TABLE #tmpbillingwccostcodes
  END

GO
