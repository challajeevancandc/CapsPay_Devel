DROP PROCEDURE [CapsPay].[usp_gtn_get_sum_minor_trust_fund_ltd_list]

Go

CREATE PROCEDURE [CapsPay].[usp_gtn_get_sum_minor_trust_fund_ltd_list] @P_Eor_Employee_Id INT,
                                                                       @P_State           VARCHAR(2),
                                                                       @P_Pay_Date        DATE
AS
  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      BEGIN Try
          IF @P_Eor_Employee_Id IS NULL
              OR @P_State <= ' '
              OR @P_Pay_Date IS NULL
            RETURN;

          SELECT     COALESCE(SUM(COALESCE(mtf.amount, 0.00)), 0.00) AS ltdAmount,
                     COALESCE(SUM(COALESCE(mtf.amount_calculated_on, 0.00)), 0.00) AS ltdCalculatedOn
          FROM       Capspay.Pr_Invoice_Group ig
          INNER JOIN Capspay.Ps_Pay_Sheet ps ON ig.invoice_group_id = ps.invoice_group_id
                                                AND ps.is_deleted = 0
          INNER JOIN Capspay.Eo_Eor_Employee_Minor_Trust_Fund emtf ON emtf.eor_employee_id = @P_Eor_Employee_Id
                                                                      AND emtf.[state] = @P_State
                                                                      AND emtf.eor_employee_id = ps.eor_employee_id
                                                                      AND emtf.is_deleted = 0
          INNER JOIN Capspay.Ps_Deduction mtf ON mtf.eor_employee_minor_trust_fund_id = emtf.eor_employee_minor_trust_fund_id
                                                 AND ps.pay_sheet_id = mtf.pay_sheet_id
                                                 AND mtf.is_deleted = 0
          WHERE      ig.is_deleted = 0
                     AND ig.is_finalized = 1
                     AND ig.pay_date <= @P_Pay_Date
          GROUP      BY
            mtf.eor_employee_minor_trust_fund_id
      END Try

      BEGIN Catch
          THROW;
      END Catch
  END

Go