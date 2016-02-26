DROP PROCEDURE [CapsPay].[usp_gtn_get_client_payroll_weeks_list]
GO
CREATE PROCEDURE [CapsPay].[usp_gtn_get_client_payroll_weeks_list] @P_Client_Id INT
AS
  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      BEGIN Try
          IF @P_Client_Id IS NULL
            RETURN
              SELECT COUNT(DISTINCT Invoice_Group_Id) AS clientPayWeeks
              FROM   Capspay.Pr_Invoice_Group
              WHERE  Client_Id = @P_Client_Id
                     AND is_sent_to_accounting = 1
                     AND is_deleted = 0
      END Try

      BEGIN Catch
          THROW;
      END Catch
  END

Go 
