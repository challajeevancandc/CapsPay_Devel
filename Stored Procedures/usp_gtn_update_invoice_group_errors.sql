DROP PROCEDURE [CapsPay].[usp_gtn_update_invoice_group_errors]

Go

CREATE PROCEDURE [CapsPay].[usp_gtn_update_invoice_group_errors] @P_Invoice_Group_Id BIGINT,
                                                             @P_User_Id          INT
AS
  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      DECLARE @V_Error_Cnt INT

      BEGIN Try
          SELECT @V_Error_Cnt = COUNT(*)
          FROM   Capspay.Ps_Pay_Sheet ps
          WHERE  ps.invoice_group_id = @P_Invoice_Group_Id
                 AND ps.is_deleted = 0
                 AND ps.is_error != 0

          UPDATE Capspay.Pr_Invoice_Group
          SET    [status] = 'Processed',
                 updated_by = @P_User_Id,
                 updated_on = GETDATE()
          WHERE  invoice_group_id = @P_Invoice_Group_Id
                 AND is_deleted = 0
                 AND is_error = 0
                 AND [status] != 'Processed'
                 AND @V_Error_Cnt = 0
      END Try

      BEGIN Catch
          THROW;
      END Catch
  END

Go 
