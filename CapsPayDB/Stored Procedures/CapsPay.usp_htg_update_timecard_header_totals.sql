SET QUOTED_IDENTIFIER ON

GO

SET ANSI_NULLS ON

GO

CREATE PROCEDURE [CapsPay].[usp_htg_update_timecard_header_totals] @P_Timecard_Header_Id BIGINT
AS
  BEGIN
      SET NOCOUNT ON;
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

      BEGIN TRY
          DECLARE @Total_Gross DECIMAL(20, 2);
          DECLARE @Expense_Gross DECIMAL(20, 2);
          DECLARE @Otherpay_Gross DECIMAL(20, 2);

          SELECT @Total_Gross = SUM(IIF(timecard_gross_id IS NOT NULL, pay_amount, 0)),
                 @Expense_Gross = SUM(IIF(timecard_expense_id IS NOT NULL, pay_amount, 0)),
                 @Otherpay_Gross = SUM(IIF(timecard_other_pay_id IS NOT NULL, pay_amount, 0))
          FROM   (--Gross
                 SELECT     tch.timecard_header_id,
                            tcg.timecard_gross_id,
                            NULL AS Timecard_Expense_Id,
                            NULL AS Timecard_Other_Pay_Id,
                            tcg.g_gross AS pay_amount
                 FROM       Capspay.Tc_Timecard_Header tch
                 INNER JOIN CapsPay.vw_tc_timecard_gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                             AND tcg.is_deleted = 0
                 WHERE      tch.is_deleted = 0
			  -- Including Fringe Amounts as per ticket #1033
                            AND (((ISNULL(tcg.pay_type_code, '') NOT LIKE 'FR%' AND ISNULL(tch.timecard_type_id, 0) != 5)
							OR ISNULL(tch.timecard_type_id, 0) = 5))
                            AND tch.timecard_header_id = @P_Timecard_Header_Id
                 --Expenses
                 UNION ALL
                 SELECT     tch.timecard_header_id,
                            NULL AS timecard_gross_id,
                            tce.timecard_expense_id AS Timecard_Expense_Id,
                            NULL AS Timecard_Other_Pay_Id,
                            tce.expense_amount AS pay_amount
                 FROM       Capspay.Tc_Timecard_Header tch
                 INNER JOIN CapsPay.vw_tc_expense tce ON tce.timecard_header_id = tch.timecard_header_id
                                                      AND tce.is_deleted = 0
                 INNER JOIN Capspay.As_Expense_Definition exp_def ON exp_def.expense_definition_id = tce.expense_definition_id
                                                                     AND exp_def.is_deleted = 0
                 WHERE      tch.is_deleted = 0
                            AND ISNULL(exp_def.expense_code, '') NOT LIKE 'FR%' -- Including Fringe Amounts as per ticket #1033
                            AND ISNULL(tch.timecard_type_id, 0) != 5
                            AND tch.timecard_header_id = @P_Timecard_Header_Id
                  --Other Pay
                  UNION ALL
                  SELECT     tch.timecard_header_id,
                             NULL AS timecard_gross_id,
                             NULL AS Timecard_Expense_Id,
                             tco.timecard_other_pay_id AS Timecard_Other_Pay_Id,
                             tco.other_pay_total_gross AS pay_amount
                  FROM       Capspay.Tc_Timecard_Header tch
                  INNER JOIN CapsPay.vw_Tc_Other_Pay tco ON tco.timecard_header_id = tch.timecard_header_id
                                                         AND tco.is_deleted = 0
                  INNER JOIN Capspay.As_Other_Pay_Definition other_pay_def ON other_pay_def.other_pay_definition_id = tco.other_pay_definition_id
                                                                              AND other_pay_def.is_deleted = 0
                  WHERE      tch.is_deleted = 0
                             AND ISNULL(tch.timecard_type_id, 0) != 5
                             AND ISNULL(other_pay_def.other_pay_code, '') NOT LIKE 'FR%' -- Including Fringe Amounts as per ticket #1033
                             AND tch.timecard_header_id = @P_Timecard_Header_Id) AS a

          BEGIN TRAN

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

          COMMIT TRAN;
      END TRY

      BEGIN CATCH
          ROLLBACK TRAN;

          THROW;
      END CATCH
  END

GO 
