DROP PROCEDURE [CapsPay].[usp_gtn_get_sum_401k_deduction_ytd_list_v2]

Go

CREATE PROCEDURE [CapsPay].[usp_gtn_get_sum_401k_deduction_ytd_list_v2] @P_Invoice_Group_Id BIGINT,
                                                                        @P_Eor_Employee_Id  INT,
                                                                        @P_Pretax           INT,
                                                                        @P_Pay_Date         DATE,
                                                                        @P_Deduction_Id     INT
AS
  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      BEGIN Try
          IF @P_Eor_Employee_Id IS NULL
              OR @P_Pretax IS NULL
              OR @P_Pay_Date IS NULL
            RETURN;

          SELECT     SUM(tc_ded.amount) AS amount,
                     SUM(tc_ded.Amount_Calculated_On) AS calculatedOn
          FROM       Capspay.Pr_Invoice_Group ig
          INNER JOIN Capspay.Ps_Pay_Sheet ps ON ig.invoice_group_id = ps.invoice_group_id
                                                AND ps.is_deleted = 0
          INNER JOIN Capspay.Pr_Invoice inv ON ig.invoice_group_id = inv.invoice_group_id
                                               AND inv.is_deleted = 0
          INNER JOIN Capspay.Pr_Invoice_Sheet ivs ON inv.invoice_id = ivs.invoice_id
                                                     AND ps.eor_employee_id = ivs.eor_employee_id
                                                     AND ivs.is_deleted = 0
          INNER JOIN Capspay.Tc_Timecard_Header tch ON ps.pay_sheet_id = tch.pay_sheet_id
                                                       AND tch.is_deleted = 0
          INNER JOIN Capspay.Tc_Timecard_Deduction tc_ded ON tc_ded.timecard_header_id = tch.timecard_header_id
                                                             AND tc_ded.is_deleted = 0
                                                             AND tc_ded.is_not_taken = 0
          INNER JOIN Capspay.Pr_Deduction_Type ded_type ON tc_ded.deduction_type_id = ded_type.deduction_type_id
                                                           AND ded_type.is_deleted = 0
          INNER JOIN Capspay.Pr_Deduction_Class ded_class ON ded_type.deduction_class_id = ded_class.deduction_class_id
                                                             AND ded_class.is_deleted = 0
                                                             AND (ded_class.symmetry_tax_id = @P_Pretax
                                                                   OR ((ded_class.symmetry_tax_id = 6
                                                                        AND @P_Pretax = 2)
                                                                        OR (ded_class.symmetry_tax_id = 2
                                                                            AND @P_Pretax = 6)))
          INNER JOIN Capspay.Pa_Batch pb ON tch.batch_id = pb.batch_id
                                            AND pb.is_deleted = 0
          INNER JOIN Capspay.Vw_Employee_Keys emp_keys ON emp_keys.project_employee_id = tch.project_employee_id
                                                          AND emp_keys.eor_employee_id = @P_Eor_Employee_Id
          WHERE      ig.is_deleted = 0
                     AND (@P_Deduction_Id IS NULL
                           OR tc_ded.Deduction_Type_Id = @P_Deduction_Id)
                     AND (ig.is_finalized = 1
                           OR ig.invoice_group_id = @P_Invoice_Group_Id)
                     AND ig.pay_date <= @P_Pay_Date
                     AND YEAR(ig.pay_date) = YEAR(@P_Pay_Date)
                     AND tc_ded.is_not_taken = 0
      END Try

      BEGIN Catch
          THROW;
      END Catch
  END

Go