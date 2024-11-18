SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [CapsPay].[usp_ph_inquiry_employee_pay_hist_eft_detail] @P_Eor_Employee_Id INT
AS
  BEGIN
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
      BEGIN Try
          SELECT     DISTINCT pp.bank_acct AS accountNumber,
                     pp.bank_route AS routingNumber,
                     COALESCE(pp.acct_type, '') AS accountType,
                     pp.amount AS eftAmount,
				 pp.Check_Number AS checkNumber
          FROM       Capspay.Ps_Payment pp
          INNER JOIN Capspay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = pp.pay_sheet_id
                                                AND ps.eor_employee_id = @P_Eor_Employee_Id
                                                AND ps.is_deleted = 0
                                                AND pp.amount != 0
          INNER JOIN Capspay.Pr_Invoice_Group ig ON ps.invoice_group_id = ig.invoice_group_id
                                                    AND ig.is_checks_printed = 1
          WHERE      pp.payment_type = 'D'
                     AND pp.is_deleted = 0
      END Try

      BEGIN Catch
          THROW;
      END Catch
  END

GO