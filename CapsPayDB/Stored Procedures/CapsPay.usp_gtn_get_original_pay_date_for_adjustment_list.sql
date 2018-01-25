SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [CapsPay].[usp_gtn_get_original_pay_date_for_adjustment_list] @P_Invoice_Group_Id INT
AS
    SPROC:

  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      BEGIN Try
          IF @P_Invoice_Group_Id IS NULL
            RETURN;

          SELECT     COALESCE(MAX(COALESCE(ig_adj_from.pay_date, '')), '') AS originalPayDate
          FROM       Capspay.Pr_Invoice_Group ig
          INNER JOIN Capspay.Ps_Pay_Sheet ps ON ig.invoice_group_id = ps.invoice_group_id
                                                AND ig.invoice_group_id = @P_Invoice_Group_Id
                                                AND ps.is_deleted = 0
          INNER JOIN Capspay.Tc_Timecard_Header tch ON ps.pay_sheet_id = tch.pay_sheet_id
                                                       AND tch.is_deleted = 0
                                                       AND tch.timecard_header_adjusted_from_id IS NOT NULL
          INNER JOIN Capspay.Tc_Timecard_Header tch_adj_from ON tch.timecard_header_adjusted_from_id = tch_adj_from.timecard_header_id
          INNER JOIN Capspay.Ps_Pay_Sheet ps_adj_from ON tch_adj_from.pay_sheet_id = ps_adj_from.pay_sheet_id
                                                         AND ps_adj_from.is_deleted = 0
          INNER JOIN Capspay.Pr_Invoice_Group ig_adj_from ON ps_adj_from.invoice_group_id = ig_adj_from.invoice_group_id
                                                             AND ig_adj_from.is_sent_to_accounting = 1
                                                             AND ig_adj_from.is_deleted = 0
      END Try

      BEGIN Catch
          THROW;
      END Catch
  END





GO
