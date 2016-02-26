DROP PROCEDURE [CapsPay].[usp_gtn_get_minor_trust_fund_credit_list]

Go

CREATE PROCEDURE [CapsPay].[usp_gtn_get_minor_trust_fund_credit_list] @P_Eor_Employee_Minor_Trust_Fund_Id SMALLINT
AS
  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      BEGIN Try
          IF @P_Eor_Employee_Minor_Trust_Fund_Id = 0
            RETURN
              SELECT     cred.timecard_deduction_id AS Timecard_Deduction_Id,
                         SUM(cred.amount) AS amount
              FROM       Capspay.Eo_Eor_Employee_Minor_Trust_Fund_Credit cred
              INNER JOIN Capspay.Pr_Invoice_Group ig ON cred.invoice_group_id = ig.invoice_group_id
                                                        AND ig.is_finalized = 1
                                                        AND ig.is_deleted = 0
              WHERE      cred.is_deleted = 0
                         AND cred.eor_employee_minor_trust_fund_credit_id = @P_Eor_Employee_Minor_Trust_Fund_Id
              GROUP      BY
                cred.timecard_deduction_id
      END Try

      BEGIN Catch
          THROW;
      END Catch
  END

Go 
