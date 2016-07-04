SET Quoted_identifier ON

Go

SET Ansi_nulls ON

Go

CREATE PROCEDURE [CapsPay].[usp_gtn_get_client_payroll_weeks_list] @P_Client_Id INT
AS
  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      BEGIN Try
          IF @P_Client_Id IS NULL
            RETURN
              SELECT COUNT(invoice_group_id) AS clientPayWeeks
              FROM   Capspay.Pr_Invoice_Group
              WHERE  client_id = @P_Client_Id
                     AND is_sent_to_accounting = 1
                     AND is_deleted = 0
      END Try

      BEGIN Catch
          THROW;
      END Catch
  END

Go 
