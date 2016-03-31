DROP PROCEDURE [CapsPay].[usp_gtn_get_garnishment_credit_list]
GO
CREATE PROCEDURE [CapsPay].[usp_gtn_get_garnishment_credit_list] @P_Eor_Employee_Garnishment_Id INT
AS
  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      BEGIN Try
          IF @P_Eor_Employee_Garnishment_Id IS NULL
            RETURN

              SELECT     cred.Timecard_Deduction_Id AS Timecard_Deduction_Id,
                         SUM(cred.amount) AS amount
              FROM       Capspay.Eo_Eor_Employee_Garnishment_Credit cred
              INNER JOIN Capspay.Pr_Invoice_Group ig ON cred.invoice_group_id = ig.invoice_group_id
                                                        AND ig.is_finalized = 1
                                                        AND ig.is_deleted = 0
              WHERE      cred.is_deleted = 0
                         AND cred.eor_employee_garnishment_id = @P_Eor_Employee_Garnishment_Id
              GROUP      BY
                cred.timecard_deduction_id
      END Try

      BEGIN Catch
          THROW;
      END Catch
  END

Go 
