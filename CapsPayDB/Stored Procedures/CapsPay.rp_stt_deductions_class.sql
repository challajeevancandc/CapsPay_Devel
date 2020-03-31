CREATE PROCEDURE [CapsPay].[rp_stt_deductions_class] @P_Eor_Id                TINYINT,
                                                    @P_Invoice_Group_Id_From BIGINT,
                                                    @P_Invoice_Group_Id_To   BIGINT,
                                                    @P_Invoice_Id_From       BIGINT,
                                                    @P_Invoice_Id_To         BIGINT,
                                                    @P_Invoice_Number_From   BIGINT,
                                                    @P_Invoice_Number_To     BIGINT,
                                                    @P_Batch_Id_From         BIGINT,
                                                    @P_Batch_Id_To           BIGINT,
                                                    @P_Office_Id             VARCHAR(50),
                                                    @P_Client_Id             VARCHAR(Max),
                                                    @P_Project_Id            VARCHAR(Max),
                                                    @P_Union_Local_Id_From   BIGINT,
                                                    @P_Union_Local_Id_To     BIGINT,
                                                    @P_Contract_Id_From      BIGINT,
                                                    @P_Contract_Id_To        BIGINT,
                                                    @P_Invoice_Date_From     DATE,
                                                    @P_Invoice_Date_To       DATE,
                                                    @P_Check_Date_From       DATE,
                                                    @P_Check_Date_To         DATE
AS
    SET Nocount ON;
    SET TRANSACTION Isolation Level READ Uncommitted;

  BEGIN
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

      INSERT INTO #stt_deductions
                  (idtimecard_deduction,
                   idtimecard_header,
                   idpay_sheet,
                   idinvoice_group,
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
				   eor_employee_ssn_masked,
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
                 Ax_Union_Local.union_id,
                 Ax_Union_Local.description AS union_description,
                 Tc_Timecard_Header.contract_id,
                 Hg_Contract.contract_name,
                 Hg_Contract.description AS contract_description,
                 Hg_Contract_Type.contract_type,
                 Hg_Schedule_Occupation.occ_code AS occ_code,
                 Hg_Schedule_Occupation.description AS occ_description,
                 Ps_Pay_Sheet.project_employee_id AS idproject_employee,
                 Ps_Pay_Sheet.eor_employee_id AS ideor_employee,
                 Eo_Eor_Employee_Master.last_name AS eor_employee_last_name,
                 Eo_Eor_Employee_Master.first_name AS eor_employee_first_name,
                 Ps_Pay_Sheet.middle_initial AS eor_employee_middle_initial,
                 Ps_Pay_Sheet.ssn AS eor_employee_ssn,
				 CONCAT('xxx-xx-', SUBSTRING(Ps_Pay_Sheet.ssn, 6, 4)) AS eor_employee_ssn_masked,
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
      FROM       Capspay.Tc_Timecard_Deduction
      INNER JOIN Capspay.Tc_Timecard_Header ON Tc_Timecard_Header.timecard_header_id = Tc_Timecard_Deduction.timecard_header_id
                                               AND Tc_Timecard_Header.is_deleted = 0
                                               AND Tc_Timecard_Deduction.is_deleted = 0
                                               AND Tc_Timecard_Deduction.is_not_taken = 0
      INNER JOIN Capspay.Ps_Pay_Sheet ON Ps_Pay_Sheet.pay_sheet_id = Tc_Timecard_Header.pay_sheet_id
                                         AND Ps_Pay_Sheet.is_deleted = 0
      INNER JOIN Capspay.Pr_Invoice_Group ON Pr_Invoice_Group.invoice_group_id = Ps_Pay_Sheet.invoice_group_id
                                             AND Pr_Invoice_Group.is_deleted = 0
      INNER JOIN Capspay.Pa_Batch ON Pa_Batch.batch_id = Tc_Timecard_Header.batch_id
                                     AND Pa_Batch.is_deleted = 0
      INNER JOIN Capspay.Pr_Invoice ON Pr_Invoice.invoice_id = Pa_Batch.invoice_id
                                       AND Pr_Invoice.is_deleted = 0
      INNER JOIN Capspay.Pr_Deduction_Type ON Pr_Deduction_Type.deduction_type_id = Tc_Timecard_Deduction.deduction_type_id
      INNER JOIN Capspay.Pr_Deduction_Class ON Pr_Deduction_Type.deduction_class_id = Pr_Deduction_Class.deduction_class_id
      INNER JOIN Capspay.Aa_Eor ON Aa_Eor.eor_id = Pr_Invoice_Group.eor_id
      LEFT JOIN  Capspay.Em_Occupation ON Tc_Timecard_Header.occupation_id = Em_Occupation.occupation_id
      LEFT JOIN  Capspay.Hg_Schedule_Occupation ON Em_Occupation.schedule_occupation_id = Hg_Schedule_Occupation.schedule_occupation_id
      LEFT JOIN  Capspay.Hg_Contract ON Hg_Contract.contract_id = Tc_Timecard_Header.contract_id
                                        AND Hg_Contract.is_deleted = 0
      LEFT JOIN  Capspay.Hg_Contract_Type ON Hg_Contract_Type.contract_type_id = Hg_Contract.contract_type_id
      LEFT JOIN  Capspay.Ax_Office ON Ax_Office.office_id = Pr_Invoice_Group.office_id
      -- *D	AND ax_office.deleted = 0
      INNER JOIN Capspay.Cl_Project ON Cl_Project.project_id = Pa_Batch.project_id
      -- *D	AND cl_project.deleted = 0
      INNER JOIN Capspay.Cl_Client ON Cl_Client.client_id = Cl_Project.client_id
      -- *D	AND cl_client.deleted = 0
      LEFT JOIN  Capspay.Ax_Union_Local ON Ax_Union_Local.union_local_id = Tc_Timecard_Header.union_local_id
                                           AND Ax_Union_Local.is_deleted = 0
      LEFT JOIN  Capspay.Eo_Eor_Employee ON Eo_Eor_Employee.eor_employee_id = Ps_Pay_Sheet.eor_employee_id
      -- *D	AND eo_eor_employee.Deleted = 0
	  LEFT JOIN CapsPay.Eo_Eor_Employee_Master ON Eo_Eor_Employee_Master.Eor_Employee_Master_Id = Eo_Eor_Employee.Eor_Employee_Master_Id
      LEFT JOIN  Capspay.Em_Project_Employee ON Em_Project_Employee.project_employee_id = Ps_Pay_Sheet.project_employee_id
      -- *D	AND em_project_employee.Deleted = 0
      LEFT JOIN  Capspay.Em_Employee ON Em_Employee.employee_id = Em_Project_Employee.employee_id
      -- *D	AND em_employee.Deleted = 0
      WHERE      (Aa_Eor.eor_id = @P_Eor_Id)
                 AND (@P_Invoice_Group_Id_From IS NULL
                       OR (Pr_Invoice_Group.invoice_group_id BETWEEN @P_Invoice_Group_Id_From AND @P_Invoice_Group_Id_To))
                 AND (@P_Invoice_Id_From IS NULL
                       OR (Pr_Invoice.invoice_id BETWEEN @P_Invoice_Id_From AND @P_Invoice_Id_To))
                 AND (@P_Invoice_Number_From IS NULL
                       OR (Pr_Invoice.invoice_num BETWEEN @P_Invoice_Number_From AND @P_Invoice_Number_To))
                 AND (@P_Batch_Id_From IS NULL
                       OR (Pa_Batch.batch_id BETWEEN @P_Batch_Id_From AND @P_Batch_Id_To))
                 AND (@P_Invoice_Date_From IS NULL
                       OR (Pr_Invoice_Group.pay_date BETWEEN @P_Invoice_Date_From AND @P_Invoice_Date_To))
                 AND (@P_Office_Id IS NULL
                       OR (Pr_Invoice_Group.invoice_office_id >= @P_Office_Id))
                 AND (@P_Client_Id IS NULL
                       OR (Cl_Client.client_id IN (SELECT *
                                                   FROM   #tmp_client_id)))
                 AND (@P_Project_Id IS NULL
                       OR (Cl_Project.project_id IN (SELECT *
                                                     FROM   #tmp_project_id)))
                 AND (@P_Union_Local_Id_From IS NULL
                       OR (Ax_Union_Local.union_local_id BETWEEN @P_Union_Local_Id_From AND @P_Union_Local_Id_To))
                 AND (@P_Contract_Id_From IS NULL
                       OR (Tc_Timecard_Header.contract_id BETWEEN @P_Contract_Id_From AND @P_Contract_Id_To))
                 AND (@P_Check_Date_From IS NULL
                       OR (Ps_Pay_Sheet.pay_date BETWEEN @P_Check_Date_From AND @P_Check_Date_To))
                 AND (Pr_Invoice_Group.is_sent_to_accounting = 1
                       OR ((@P_Invoice_Group_Id_From IS NOT NULL
                            AND @P_Invoice_Group_Id_From = @P_Invoice_Group_Id_To)
                            OR (@P_Invoice_Number_From IS NOT NULL
                                AND @P_Invoice_Number_From = @P_Invoice_Number_To)
                            OR (@P_Batch_Id_From IS NOT NULL
                                AND @P_Batch_Id_From = @P_Batch_Id_To)))
  END 
GO
