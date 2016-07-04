SET Quoted_identifier ON

Go

SET Ansi_nulls ON

Go

CREATE PROCEDURE [CapsPay].[usp_htg_update_timecard_header_totals] @P_Timecard_Header_Id BIGINT
AS
  BEGIN
      BEGIN Try
          DECLARE @Total_Gross DECIMAL(20, 2);
          DECLARE @Expense_Gross DECIMAL(20, 2);
          DECLARE @Otherpay_Gross DECIMAL(20, 2);

          SELECT @Total_Gross = SUM(iif(timecard_gross_id IS NOT NULL, pay_amount, 0)),
                 @Expense_Gross = SUM(iif(timecard_expense_id IS NOT NULL, pay_amount, 0)),
                 @Otherpay_Gross = SUM(iif(timecard_other_pay_id IS NOT NULL, pay_amount, 0))
          FROM   Capspay.Vw_Gross_Lines
          WHERE  timecard_header_id = @P_Timecard_Header_Id
                 AND isnull(pay_type_code, '') NOT LIKE 'FR%'

          UPDATE Capspay.Tc_Timecard_Header
          SET    total_gross = @Total_Gross,
                 total_expenses = @Expense_Gross,
                 total_otherpay = @Otherpay_Gross,
                 is_flagged = CASE
                                WHEN estimated_gross > 0
                                     AND estimated_gross != (@Total_Gross + @Expense_Gross
                                                             + @Otherpay_Gross) THEN
                                  1
                                ELSE
                                  0
                              END
          WHERE  timecard_header_id = @P_Timecard_Header_Id

          EXEC Capspay.usp_htg_update_expense_line_pay_type_flags
            @P_Timecard_Header_Id
      END Try

      BEGIN Catch
          THROW;
      END Catch
  END

Go 
