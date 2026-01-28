SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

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

          SELECT     isnull(SUM(tc_ded.amount),0.00) AS deductionAmount,
                     isnull(SUM(tc_ded.amount_calculated_on),0.00) AS amountCalculatedOn
          FROM       Capspay.Pr_Invoice_Group ig
          INNER JOIN Capspay.Ps_Pay_Sheet ps ON ig.invoice_group_id = ps.invoice_group_id
                                                AND ps.is_deleted = 0
          INNER JOIN Capspay.Tc_Timecard_Header tch ON ps.pay_sheet_id = tch.pay_sheet_id
                                                       AND tch.is_deleted = 0
													   AND Ps.eor_employee_id = tch.eor_employee_id
                                                       AND tch.eor_employee_id = @P_Eor_Employee_Id
          INNER JOIN Capspay.Tc_Timecard_Deduction tc_ded ON tc_ded.timecard_header_id = tch.timecard_header_id
                                                             AND tc_ded.is_deleted = 0
                                                             AND tc_ded.is_not_taken = 0
          INNER JOIN Capspay.Pr_Deduction_Type ded_type ON tc_ded.deduction_type_id = ded_type.deduction_type_id
                                                           AND ded_type.Is_Active = 1
														   AND ded_type.is_deleted = 0
          INNER JOIN Capspay.Pr_Deduction_Class ded_class ON ded_type.deduction_class_id = ded_class.deduction_class_id
                                                             AND ded_class.is_deleted = 0
                                                             AND (
                                                                  -- Combined 401k / 403B group (Pre-tax + Roth)
                                                                    (
                                                                       @P_Pretax IN (2, 3, 0, 7)
                                                                       AND ded_class.Deduction_Class_Id IN (2, 3, 5, 6)
                                                                    )
                                                                  -- All other deductions: original behavior
                                                              OR (
                                                                      @P_Pretax NOT IN (2, 3, 0, 7)
                                                                      AND ded_class.Symmetry_Tax_Id = @P_Pretax
                                                                  )
                                                                )
          WHERE      ig.is_deleted = 0
                   -- 401k, 403B, Roth 401k, Roth 403B are treated as one combined deduction set.
                  -- Deduction_Type filtering is intentionally NOT applied, since this procedure is invoked only for the above-mentioned deduction classes.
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

GO
