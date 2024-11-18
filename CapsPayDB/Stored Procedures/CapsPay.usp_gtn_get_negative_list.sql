SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [CapsPay].[usp_gtn_get_negative_list] @P_Invoice_Group_Id BIGINT
AS
  BEGIN
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
      BEGIN Try
          IF @P_Invoice_Group_Id IS NULL
            RETURN;

          SELECT     'EORTAX' AS rowType,
                     ig.invoice_group_id AS idInvoiceGroup,
                     ps.eor_employee_id AS idEorEmployee,
                     ps.pay_sheet_id AS idPaySheet,
                     tax.tax_type_id AS idTaxType,
                     CASE
                       WHEN SUM(tax.taxable_amount) < 0
                             OR SUM(tax.amount) < 0 THEN
                         MIN(COALESCE(tax.orig_pay_year_month, ps.pay_year_month))
                       ELSE
                         MIN(ps.pay_year_month)
                     END AS payYearMonth,
                     SUM(tax.amount) AS amount,
                     SUM(tax.amount_calculated_on) AS calculatedOn,
                     SUM(tax.taxable_amount) AS taxable,
                     COALESCE(tax.[state], '') AS [state]
          FROM       Capspay.Pr_Invoice_Group ig
          INNER JOIN Capspay.Ps_Pay_Sheet ps ON ig.invoice_group_id = ps.invoice_group_id
                                                AND ps.is_deleted = 0
          INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.pay_sheet_id = ps.pay_sheet_id
                                                       AND tch.is_deleted = 0
          INNER JOIN Capspay.Ps_Eor_Tax tax ON tch.timecard_header_id = tax.timecard_header_id
                                               AND tax.is_deleted = 0
          WHERE      ig.invoice_group_id = @P_Invoice_Group_Id
                     AND ig.is_deleted = 0
          GROUP      BY
            ps.eor_employee_id,
            ps.pay_sheet_id,
            tax.tax_type_id,
            COALESCE(tax.[state], ''),
            ig.invoice_group_id
          HAVING
            SUM(tax.taxable_amount) < 0
             OR SUM(tax.amount) < 0
          ORDER      BY
            rowtype,
            ps.eor_employee_id,
            ps.pay_sheet_id,
            tax.tax_type_id,
            [state]
      END Try

      BEGIN Catch
          THROW;
      END Catch
  END

GO
