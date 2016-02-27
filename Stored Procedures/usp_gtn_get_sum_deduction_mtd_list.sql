DROP PROCEDURE [CapsPay].[usp_gtn_get_sum_deduction_mtd_list]

Go

CREATE PROCEDURE [CapsPay].[usp_gtn_get_sum_deduction_mtd_list] @P_Eor_Employee_Id             INT,
                                                                @P_Eor_Employee_Deduction_Id   INT,
                                                                @P_Union_Contract_Deduction_Id INT,
                                                                @P_Pay_Date                    DATE
AS
  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      BEGIN Try
          IF @P_Eor_Employee_Id IS NULL
              OR @P_Eor_Employee_Deduction_Id IS NULL
              OR @P_Pay_Date IS NULL
            RETURN;

          SELECT     SUM(tc_ded.amount) AS amount,
                     SUM(tc_ded.amount_calculated_on) AS calculatedOn
          FROM       Capspay.Pr_Invoice_Group ig
          INNER JOIN Capspay.Ps_Pay_Sheet ps ON ig.invoice_group_id = ps.invoice_group_id
                                                AND ps.is_deleted = 0
          INNER JOIN Capspay.Pr_Invoice inv ON ig.invoice_group_id = inv.invoice_group_id
                                               AND inv.is_deleted = 0
          INNER JOIN Capspay.Pr_Invoice_Sheet ivs ON inv.invoice_id = ivs.invoice_id
                                                     AND ps.eor_employee_id = ivs.eor_employee_id
                                                     AND ivs.is_deleted = 0
          INNER JOIN Capspay.Tc_Timecard_Header tch ON ps.pay_sheet_id = ps.pay_sheet_id
                                                       AND tch.is_deleted = 0
          INNER JOIN Capspay.Tc_Timecard_Deduction tc_ded ON tc_ded.timecard_header_id = tch.timecard_header_id
                                                             AND ((tc_ded.eor_employee_deduction_id IS NOT NULL
                                                                   AND tc_ded.eor_employee_deduction_id = @P_Eor_Employee_Deduction_Id)
                                                                   OR (tc_ded.union_contract_deduction_id IS NOT NULL
                                                                       AND tc_ded.union_contract_deduction_id = @P_Union_Contract_Deduction_Id))
                                                             AND tc_ded.is_deleted = 0
                                                             AND tc_ded.is_not_taken = 0
          INNER JOIN Capspay.Pa_Batch pb ON tch.batch_id = pb.batch_id
                                            AND pb.is_deleted = 0
          INNER JOIN Capspay.Em_Project_Employee proj_emp ON tch.project_employee_id = proj_emp.project_employee_id
                                                             AND proj_emp.is_deleted = 0
          INNER JOIN Capspay.Em_Employee cl_emp ON cl_emp.employee_id = proj_emp.employee_id
                                                   AND cl_emp.is_deleted = 0
          INNER JOIN Capspay.Eo_Eor_Employee emp ON ps.eor_employee_id = emp.eor_employee_id
                                                    AND ig.eor_id = emp.eor_id
                                                    AND emp.eor_employee_id = @P_Eor_Employee_Id
                                                    AND emp.is_deleted = 0
          WHERE      ig.is_deleted = 0
                     AND ig.is_finalized = 1
                     AND ig.pay_date <= @P_Pay_Date
                     AND YEAR(ig.pay_date) = YEAR(@P_Pay_Date)
                     AND MONTH(ig.pay_date) = MONTH(@P_Pay_Date)
                     AND tc_ded.is_not_taken = 0
      END Try

      BEGIN Catch
          THROW;
      END Catch
  END

Go