SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [CapsPay].[rp_stt_garnishments] @P_Eor_Id                TINYINT,
                                                 @P_Invoice_Group_Id_From BIGINT,
                                                 @P_Invoice_Group_Id_To   BIGINT,
                                                 @P_Office_Id             TINYINT,
                                                 @P_Client_Id             VARCHAR(Max),
                                                 @P_Project_Id            VARCHAR(Max)
AS
    SET Nocount ON;
    SET TRANSACTION Isolation Level READ Uncommitted;

  BEGIN
      INSERT INTO #stt_garnishments
                  (idps_deduction,
                   idpay_sheet,
                   idinvoice_group,
                   ideor_employee_garnishment,
                   ideor_employee_minor_trust_fund,
                   garnishment_type,
                   minor_trust_fund_state,
                   deduction_date,
                   deduction_description,
                   garnishment_identifier,
                   deduction_amount,
                   pay_sheet_pay_date,
                   pay_year,
                   pay_year_month,
                   pay_period_d,
                   pay_period_w,
                   pay_period_bw,
                   pay_period_sm,
                   pay_period_q,
                   pay_period_sa,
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
      SELECT     Ps_Deduction.ps_deduction_id,
                 Ps_Pay_Sheet.pay_sheet_id,
                 Ps_Pay_Sheet.invoice_group_id,
                 Ps_Deduction.eor_employee_garnishment_id,
                 Ps_Deduction.eor_employee_minor_trust_fund_id,
                 Pr_Garnishment_Type.garnishment_type,
                 Eo_Eor_Employee_Minor_Trust_Fund.state AS minor_trust_fund_state,
                 Ps_Deduction.deduction_date,
                 (CASE
                    WHEN Ps_Deduction.eor_employee_garnishment_id IS NOT NULL THEN
                      concat(Pr_Garnishment_Type.garnishment_type, isnull(concat(' - ', COALESCE(CASE
                                                                                                   WHEN Eo_Eor_Employee_Garnishment.case_identifier = '' THEN
                                                                                                     NULL
                                                                                                   ELSE
                                                                                                     Eo_Eor_Employee_Garnishment.case_identifier
                                                                                                 END, CASE
                                                                                                        WHEN Eo_Eor_Employee_Garnishment.order_identifier = '' THEN
                                                                                                          NULL
                                                                                                        ELSE
                                                                                                          Eo_Eor_Employee_Garnishment.order_identifier
                                                                                                      END, CASE
                                                                                                             WHEN Eo_Eor_Employee_Garnishment.identifier = '' THEN
                                                                                                               NULL
                                                                                                             ELSE
                                                                                                               Eo_Eor_Employee_Garnishment.identifier
                                                                                                           END)), ''))
                    WHEN Ps_Deduction.eor_employee_minor_trust_fund_id IS NOT NULL THEN
                      concat('TF - ', isnull(CONVERT(VARCHAR, trust_vendor1.am_vendor_no), ''), ' ', isnull(CONVERT(VARCHAR, trust_vendor2.am_vendor_no), ''))
                    ELSE
                      ''
                  END) AS deduction_description,
                 (COALESCE(CASE
                             WHEN Eo_Eor_Employee_Garnishment.case_identifier = '' THEN
                               NULL
                             ELSE
                               Eo_Eor_Employee_Garnishment.case_identifier
                           END, CASE
                                  WHEN Eo_Eor_Employee_Garnishment.order_identifier = '' THEN
                                    NULL
                                  ELSE
                                    Eo_Eor_Employee_Garnishment.order_identifier
                                END, CASE
                                       WHEN Eo_Eor_Employee_Garnishment.identifier = '' THEN
                                         NULL
                                       ELSE
                                         Eo_Eor_Employee_Garnishment.identifier
                                     END)) AS garnishment_identifier,
                 Ps_Deduction.amount AS deduction_amount,
                 Ps_Pay_Sheet.pay_date AS pay_sheet_pay_date,
                 Ps_Pay_Sheet.pay_year,
                 Ps_Pay_Sheet.pay_year_month,
                 Ps_Pay_Sheet.pay_period_d,
                 Ps_Pay_Sheet.pay_period_w,
                 Ps_Pay_Sheet.pay_period_bw,
                 Ps_Pay_Sheet.pay_period_sm,
                 Ps_Pay_Sheet.pay_period_q,
                 Ps_Pay_Sheet.pay_period_sa,
                 Ps_Pay_Sheet.project_employee_id AS idproject_employee,
                 Ps_Pay_Sheet.eor_employee_id AS ideor_employee,
                 Ps_Pay_Sheet.last_name AS eor_employee_last_name,
                 Ps_Pay_Sheet.first_name AS eor_employee_first_name,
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
      FROM       Capspay.Ps_Deduction
      INNER JOIN Capspay.Ps_Pay_Sheet ON Ps_Pay_Sheet.pay_sheet_id = Ps_Deduction.pay_sheet_id
                                         AND Ps_Pay_Sheet.is_deleted = 0
                                         AND Ps_Deduction.is_deleted = 0
      INNER JOIN Capspay.Pr_Invoice_Group ON Pr_Invoice_Group.invoice_group_id = Ps_Pay_Sheet.invoice_group_id
                                             AND Pr_Invoice_Group.is_deleted = 0
      INNER JOIN Capspay.Aa_Eor ON Aa_Eor.eor_id = Pr_Invoice_Group.eor_id
                                   AND Aa_Eor.is_deleted = 0
      LEFT JOIN  Capspay.Eo_Eor_Employee_Garnishment ON Eo_Eor_Employee_Garnishment.eor_employee_garnishment_id = Ps_Deduction.eor_employee_garnishment_id
      LEFT JOIN  Capspay.Pr_Garnishment_Type ON Pr_Garnishment_Type.garnishment_type_id = Eo_Eor_Employee_Garnishment.garnishment_type_id
      LEFT JOIN  Capspay.Eo_Eor_Employee_Minor_Trust_Fund ON Eo_Eor_Employee_Minor_Trust_Fund.eor_employee_minor_trust_fund_id = Ps_Deduction.eor_employee_minor_trust_fund_id
      LEFT JOIN  Capspay.Pr_Vendor AS trust_vendor1 ON Eo_Eor_Employee_Minor_Trust_Fund.pr_vendor_id = trust_vendor1.pr_vendor_id
      LEFT JOIN  Capspay.Pr_Vendor AS trust_vendor2 ON Eo_Eor_Employee_Minor_Trust_Fund.pr_vendor2_id = trust_vendor2.pr_vendor_id
      LEFT JOIN  Capspay.Pr_Vendor AS garnishment_vendor ON garnishment_vendor.pr_vendor_id = Eo_Eor_Employee_Garnishment.pr_vendor_id
      LEFT JOIN  Capspay.Ax_Office ON Ax_Office.office_id = Pr_Invoice_Group.office_id
                                      AND Ax_Office.is_deleted = 0
      LEFT JOIN  Capspay.Cl_Client ON Cl_Client.client_id = Pr_Invoice_Group.client_id
      LEFT JOIN  Capspay.Cl_Project ON Cl_Project.project_id = Pr_Invoice_Group.project_id
      LEFT JOIN  Capspay.Eo_Eor_Employee ON Eo_Eor_Employee.eor_employee_id = Ps_Pay_Sheet.eor_employee_id
      LEFT JOIN  Capspay.Em_Project_Employee ON Em_Project_Employee.project_employee_id = Ps_Pay_Sheet.project_employee_id
      LEFT JOIN  Capspay.Em_Employee ON Em_Employee.employee_id = Em_Project_Employee.employee_id
      WHERE      @P_Eor_Id IS NULL
                  OR @P_Eor_Id = Aa_Eor.eor_id
                     AND @P_Invoice_Group_Id_From IS NULL
                  OR Pr_Invoice_Group.invoice_group_id BETWEEN @P_Invoice_Group_Id_From AND @P_Invoice_Group_Id_To
                     AND @P_Office_Id IS NULL
                  OR @P_Office_Id <= Pr_Invoice_Group.office_id
                     AND @P_Client_Id IS NULL
                  OR @P_Client_Id <= Pr_Invoice_Group.client_id
                     AND @P_Project_Id IS NULL
                  OR @P_Project_Id <= Pr_Invoice_Group.project_id
  END 
GO
