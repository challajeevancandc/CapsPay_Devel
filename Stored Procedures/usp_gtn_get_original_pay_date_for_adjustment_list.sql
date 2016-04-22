DROP PROCEDURE [CapsPay].[usp_gtn_get_original_pay_date_for_adjustment_list]

Go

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
          INNER JOIN Capspay.Ps_Pay_Sheet ps ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
                                                AND ig.Invoice_Group_Id = @P_Invoice_Group_Id
                                                AND ps.Is_Deleted = 0
          INNER JOIN Capspay.Tc_Timecard_Header tch ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
                                                       AND tch.Is_Deleted = 0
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

Go 
