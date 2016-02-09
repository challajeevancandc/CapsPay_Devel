DROP PROCEDURE [CapsPay].[usp_ph_inquiry_employee_pay_hist_eft_detail]
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [CapsPay].[usp_ph_inquiry_employee_pay_hist_eft_detail] @p_eor_employee_id INT
AS
  BEGIN
      BEGIN TRY
          SELECT     pp.bank_acct AS accountNumber,
                     pp.bank_route AS routingNumber,
                     COALESCE(pp.acct_type, '') AS accountType,
                     pp.amount AS eftAmount
          FROM       CapsPay.ps_payment pp
          INNER JOIN CapsPay.ps_pay_sheet ps ON ps.pay_sheet_id = pp.pay_sheet_id
                                                AND ps.eor_employee_id = @p_eor_employee_id
                                                AND ps.is_deleted = 0
                                                AND pp.amount != 0
          INNER JOIN CapsPay.pr_invoice_group ig ON ps.invoice_group_id = ig.invoice_group_id
                                                    AND ig.is_checks_printed = 1
          WHERE      pp.payment_type = 'D'
                     AND pp.is_deleted = 0
      END TRY

      BEGIN CATCH
          THROW;
      END CATCH
  END


GO


