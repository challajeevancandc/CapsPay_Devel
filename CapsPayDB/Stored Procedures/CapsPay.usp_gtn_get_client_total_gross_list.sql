SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [CapsPay].[usp_gtn_get_client_total_gross_list] @P_Client_Id INT
AS
  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      BEGIN Try
          IF @P_Client_Id = 0
            RETURN
              SELECT     SUM(COALESCE(tch.total_gross, 0)
                             + COALESCE(tch.total_expenses, 0)) AS sumOfFeesableAmount
              FROM       Capspay.Pr_Invoice_Group ig
              INNER JOIN Capspay.Ps_Pay_Sheet ps ON ig.client_id = @P_Client_Id
                                                    AND ig.invoice_group_id = ps.invoice_group_id
                                                    AND ig.is_checks_printed = 1
                                                    AND ps.is_deleted = 0
              INNER JOIN Capspay.Tc_Timecard_Header tch ON ps.pay_sheet_id = tch.pay_sheet_id
                                                           AND tch.is_deleted = 0
      END Try

      BEGIN Catch
          THROW;
      END Catch
  END





GO
