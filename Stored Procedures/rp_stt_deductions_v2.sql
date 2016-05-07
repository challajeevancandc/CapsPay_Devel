SET Quoted_identifier OFF

Go

SET Ansi_nulls ON

Go

CREATE PROCEDURE [CapsPay].[rp_stt_deductions_v2] @P_Eor_Id                   TINYINT,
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

      INSERT INTO #stt_deductions
                  (idtimecard_deduction,
                   idtimecard_header,
                   idpay_sheet,
                   idinvoice_group,
                   idpay_card,
                   idbatch,
                   idinvoice,
                   batch_type,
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
                   proj_name,
                   job_number,
                   is_checks_printed,
                   is_sent_to_accounting)
      SELECT     Tc_Timecard_Deduction.timecard_deduction_id,
                 Tc_Timecard_Header.timecard_header_id,
                 Ps_Pay_Sheet.pay_sheet_id,
                 Pr_Invoice_Group.invoice_group_id,
                 --	pc_pay_card.idPay_card,
                 Tc_Timecard_Header.timecard_header_id AS idpay_card,
                 Pa_Batch.batch_id,
                 Pr_Invoice.invoice_id,
                 Pa_Batch.batch_type,
                 Pr_Invoice.invoice_num,
                 Tc_Timecard_Deduction.deduction_type_id,
                 Pr_Deduction_Type.is_dga_ee_pension,
                 Tc_Timecard_Deduction.deduction_date,
                 Ps_Pay_Sheet.pay_date AS pay_sheet_pay_date,
                 Pr_Deduction_Type.deduction_type,
                 Pr_Deduction_Type.description AS deduction_description,
                 Pr_Deduction_Type.short_description AS deduction_short_description,
                 Pr_Deduction_Class.description AS deduction_class,
                 Tc_Timecard_Deduction.amount AS deduction_amount,
                 Tc_Timecard_Deduction.amount_calculated_on AS deduction_calculated_on,
                 NULL AS idunionlocal,
                 -- tc_timecard_header.union_id,
                 Ax_Union_Local.union_id,
                 --	'union_description' AS union_description,
                 Ax_Union_Local.description AS union_description,
                 Tc_Timecard_Header.contract_id,
                 Hg_Contract.contract_name,
                 Hg_Contract.description AS contract_description,
                 Hg_Contract_Type.contract_type,
                 -- COALESCE(hg_schedule_occupation.occ_code,tc_timecard_header.occ_code) AS occ_code,
                 COALESCE(Hg_Schedule_Occupation.occ_code, '') AS occ_code,
                 COALESCE(Hg_Schedule_Occupation.description, '') AS occ_description,
                 Ps_Pay_Sheet.project_employee_id AS project_employee_id,
                 Ps_Pay_Sheet.eor_employee_id AS eor_employee_id,
                 Eo_Eor_Employee_Master.last_name AS eor_employee_last_name,
                 Eo_Eor_Employee_Master.first_name AS eor_employee_first_name,
                 Eo_Eor_Employee_Master.middle_initial AS eor_employee_middle_initial,
                 Eo_Eor_Employee_Master.ssn AS eor_employee_ssn,
                 Em_Employee.am_employee_num,
                 Pr_Invoice_Group.eor_id,
                 Aa_Eor.corp_code AS eor_corp_code,
                 Aa_Eor.corp_name AS eor_corp_name,
                 Pr_Invoice_Group.office_id,
                 Ax_Office.process_center_name,
                 Pr_Invoice_Group.client_id,
                 Cl_Client.client_name,
                 Pr_Invoice_Group.project_id,
                 Cl_Project.proj_name,
                 Cl_Project.job_number,
                 Pr_Invoice_Group.is_checks_printed,
                 Pr_Invoice_Group.is_sent_to_accounting
      FROM       Tc_Timecard_Deduction
      INNER JOIN Tc_Timecard_Header ON Tc_Timecard_Header.timecard_header_id = Tc_Timecard_Deduction.timecard_header_id
                                       AND Tc_Timecard_Header.is_deleted = 0
                                       AND Tc_Timecard_Deduction.is_deleted = 0
                                       AND Tc_Timecard_Deduction.is_not_taken = 0
      INNER JOIN Ps_Pay_Sheet ON Ps_Pay_Sheet.pay_sheet_id = Tc_Timecard_Header.pay_sheet_id
                                 AND Ps_Pay_Sheet.is_deleted = 0
      INNER JOIN Pr_Invoice_Group ON Pr_Invoice_Group.invoice_group_id = Ps_Pay_Sheet.invoice_group_id
                                     AND Pr_Invoice_Group.is_deleted = 0
      -- LEFT JOIN pc_pay_card
      --INNER JOIN pc_pay_card
      --ON pc_pay_card.idTimecard_header = tc_timecard_header.idTimecard_header
      --AND pc_pay_card.Is_Deleted = 0
      -- LEFT JOIN pa_batch
      INNER JOIN Pa_Batch ON Pa_Batch.batch_id = Tc_Timecard_Header.batch_id
                             AND Pa_Batch.is_deleted = 0
      -- LEFT JOIN pr_invoice
      INNER JOIN Pr_Invoice ON Pr_Invoice.invoice_id = Pa_Batch.invoice_id
                               AND Pr_Invoice.is_deleted = 0
      -- INNER JOIN pr_invoice_group
      -- 	ON pr_invoice_group.invoice_group_id = pr_invoice.invoice_group_id
      -- 	AND pr_invoice_group.Is_Deleted = 0
      INNER JOIN Pr_Deduction_Type ON Pr_Deduction_Type.deduction_type_id = Tc_Timecard_Deduction.deduction_type_id
      -- *D	AND pr_deduction_type.Is_Deleted = 0
      INNER JOIN Pr_Deduction_Class ON Pr_Deduction_Type.deduction_class_id = Pr_Deduction_Class.deduction_class_id
      INNER JOIN Aa_Eor ON Aa_Eor.eor_id = Pr_Invoice_Group.eor_id
      -- *D	AND aa_eor.Is_Deleted = 0	
      -- LEFT JOIN ax_union_local
      -- 	ON ax_union_local.idunionlocal = pc_pay_card_gross.idunionlocal
      -- 	AND ax_union_local.Is_Deleted = 0
      LEFT JOIN  Em_Occupation ON Tc_Timecard_Header.occupation_id = Em_Occupation.occupation_id
      LEFT JOIN  Hg_Schedule_Occupation ON Em_Occupation.schedule_occupation_id = Hg_Schedule_Occupation.schedule_occupation_id
      LEFT JOIN  Hg_Contract ON Hg_Contract.contract_id = Tc_Timecard_Header.contract_id
                                AND Hg_Contract.is_deleted = 0
      LEFT JOIN  Hg_Contract_Type ON Hg_Contract_Type.contract_type_id = Hg_Contract.contract_type_id
                                     AND Hg_Contract_Type.is_deleted = 0
      LEFT JOIN  Ax_Office ON Ax_Office.office_id = Pr_Invoice_Group.office_id
      -- *D	AND ax_office.Is_Deleted = 0
      INNER JOIN Cl_Project ON Cl_Project.project_id = Pa_Batch.project_id
      -- *D	AND cl_project.Is_Deleted = 0
      INNER JOIN Cl_Client ON Cl_Client.client_id = Cl_Project.client_id
      -- *D	AND cl_client.Is_Deleted = 0
      LEFT JOIN  Ax_Union_Local ON Ax_Union_Local.union_local_id = Tc_Timecard_Header.union_local_id
                                   AND Ax_Union_Local.is_deleted = 0
      LEFT JOIN  Eo_Eor_Employee ON Eo_Eor_Employee.eor_employee_id = Ps_Pay_Sheet.eor_employee_id
      LEFT JOIN  Eo_Eor_Employee_Master ON Eo_Eor_Employee.eor_employee_master_id = Eo_Eor_Employee_Master.eor_employee_master_id
      -- *D	AND eo_eor_employee.Is_Deleted = 0		
      LEFT JOIN  Em_Project_Employee ON Em_Project_Employee.project_employee_id = Ps_Pay_Sheet.project_employee_id
      -- *D	AND em_project_employee.Is_Deleted = 0
      LEFT JOIN  Em_Employee ON Em_Employee.employee_id = Em_Project_Employee.employee_id
      -- *D	AND em_employee.Is_Deleted = 0
      WHERE      (Aa_Eor.eor_id = @P_Eor_Id)
                 AND (isnull(CONVERT(VARCHAR, @P_Invoice_Group_Id_From), '') = ''
                       OR (Pr_Invoice_Group.invoice_group_id >= @P_Invoice_Group_Id_From
                           AND Pr_Invoice_Group.invoice_group_id <= @P_Invoice_Group_Id_To))
                 AND (isnull(CONVERT(VARCHAR, @P_Invoice_Id_From), '') = ''
                       OR (Pr_Invoice.invoice_id >= @P_Invoice_Id_From
                           AND Pr_Invoice.invoice_id <= @P_Invoice_Id_To))
                 AND (isnull(CONVERT(VARCHAR, @P_Invoice_Number_From), '') = ''
                       OR (Pr_Invoice.invoice_num >= @P_Invoice_Number_From
                           AND Pr_Invoice.invoice_num <= @P_Invoice_Number_To))
                 AND (isnull(CONVERT(VARCHAR, @P_Batch_Id_From), '') = ''
                       OR (Pa_Batch.batch_id >= @P_Batch_Id_From
                           AND Pa_Batch.batch_id <= @P_Batch_Id_To))
                 AND (isnull(CONVERT(VARCHAR, @P_Client_Name_From), '') = ''
                       OR (Cl_Client.am_customer_num >= @P_Client_Name_From
                           AND Cl_Client.am_customer_num <= @P_Client_Name_To))
                 AND (isnull(CONVERT(VARCHAR, @P_Proj_Name_From), '') = ''
                       OR (Cl_Project.proj_name >= @P_Proj_Name_From
                           AND Cl_Project.proj_name <= @P_Proj_Name_To))
                 AND (isnull(CONVERT(VARCHAR, CONVERT(DATE, @P_Invoice_Date_From)), '') = ''
                       OR (Pr_Invoice_Group.pay_date >= CONVERT(DATE, @P_Invoice_Date_From)
                           AND Pr_Invoice_Group.pay_date <= CONVERT(DATE, @P_Invoice_Date_To)))
                 AND (isnull(CONVERT(VARCHAR, @P_Office_Id_From), '') = ''
                       OR (Pr_Invoice_Group.office_id >= @P_Office_Id_From
                           AND Pr_Invoice_Group.office_id <= @P_Office_Id_To))
                 AND (isnull(CONVERT(VARCHAR, @P_Process_Center_Name_From), '') = ''
                       OR (Ax_Office.process_center_name >= @P_Process_Center_Name_From
                           AND Ax_Office.process_center_name <= @P_Process_Center_Name_To))
                 AND (isnull(CONVERT(VARCHAR, @P_Client_Id_From), '') = ''
                       OR (Pr_Invoice_Group.client_id >= @P_Client_Id_From
                           AND Pr_Invoice_Group.client_id <= @P_Client_Id_To))
                 AND (isnull(CONVERT(VARCHAR, @P_Project_Id_From), '') = ''
                       OR (Pr_Invoice_Group.project_id >= @P_Project_Id_From
                           AND Pr_Invoice_Group.project_id <= @P_Project_Id_To))
                 AND (isnull(CONVERT(VARCHAR, @P_Union_Local_Id_From), '') = ''
                       OR (Ax_Union_Local.union_local_id >= @P_Union_Local_Id_From
                           AND Ax_Union_Local.union_local_id <= @P_Union_Local_Id_To))
                 AND (isnull(CONVERT(VARCHAR, @P_Union_Id_From), '') = ''
                       OR (Ax_Union_Local.union_id >= @P_Union_Id_From
                           AND Ax_Union_Local.union_id <= @P_Union_Id_To))
                 AND (isnull(CONVERT(VARCHAR, @P_Contract_Id_From), '') = ''
                       OR (Tc_Timecard_Header.contract_id >= @P_Contract_Id_From
                           AND Tc_Timecard_Header.contract_id <= @P_Contract_Id_To))
                 AND (isnull(CONVERT(VARCHAR, @P_Contract_Name_From), '') = ''
                       OR (Hg_Contract.contract_name >= @P_Contract_Name_From
                           AND Hg_Contract.contract_name <= @P_Contract_Name_To))
                 AND (isnull(CONVERT(VARCHAR, CONVERT(DATE, @P_Check_Date_From)), '') = ''
                       OR (Ps_Pay_Sheet.pay_date >= CONVERT(DATE, @P_Check_Date_From)
                           AND Ps_Pay_Sheet.pay_date <= CONVERT(DATE, @P_Check_Date_To)))
                 AND (Pr_Invoice_Group.is_sent_to_accounting = 1
                       OR ((@P_Invoice_Group_Id_From IS NOT NULL
                            AND @P_Invoice_Group_Id_From = @P_Invoice_Group_Id_To)
                            OR (@P_Invoice_Number_From IS NOT NULL
                                AND @P_Invoice_Number_From = @P_Invoice_Number_To)
                            OR (@P_Batch_Id_From IS NOT NULL
                                AND @P_Batch_Id_From = @P_Batch_Id_To)))
  END

Go

GRANT EXECUTE ON [CapsPay].[rp_stt_deductions_v2] TO [db_executor]

Go 
