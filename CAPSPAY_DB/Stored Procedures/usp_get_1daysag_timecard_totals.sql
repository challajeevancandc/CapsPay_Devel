SET Quoted_identifier ON

Go

SET Ansi_nulls ON

Go

CREATE PROCEDURE [CapsPay].[usp_get_1daysag_timecard_totals](@P_Timecard_Header_Id BIGINT)
AS
    SET TRANSACTION Isolation Level READ Uncommitted;
    SET Nocount ON;

  BEGIN
      IF OBJECT_ID('tempdb..#tch_totals') IS NOT NULL
        DROP TABLE #tch_totals

      IF OBJECT_ID('tempdb..#tmp_fringe_totals') IS NOT NULL
        DROP TABLE #tmp_fringe_totals

      CREATE TABLE #tch_totals
        (
           id         INT IDENTITY,
           sortorder  DECIMAL(10, 2),
           keyfield   VARCHAR(4000),
           valuefield DECIMAL(18, 2)
        )

      BEGIN Try
          INSERT INTO #tch_totals
          SELECT     1 + CONVERT(DECIMAL(10, 2), row_number()
                                                   OVER (
                                                     ORDER BY ( tcg.g_mult / 100.00 ) )) / 100 AS sortOrder,
                     concat(format(tcg.work_start_date, 'MM-dd'), '-', SUM(tcg.g_hours), iif(isnull(tcg.pay_type_code, '') LIKE '%Day%', ' Day(s) ', ' Hours X '), format((tcg.g_mult / 100.00), '0.00')
                     ,
                     ' @ ',
                     tcg.hourly_pay_rate, ' (', tcg.pay_type_code, ')') AS keyField,
                     SUM(tcg.g_gross) AS valueField
          FROM       Capspay.Tc_Timecard_Gross tcg
          INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = tcg.timecard_header_id
                                                       AND tch.is_deleted = 0
          WHERE      tcg.is_deleted = 0
                     AND tcg.pay_type_code NOT LIKE 'FR%'
                     AND tcg.pay_type_code NOT LIKE 'MP%'
                     AND tcg.pay_type_code NOT LIKE 'RESTV%'
                     AND tcg.pay_type_code NOT LIKE 'NP%'
                     AND tcg.pay_type_code NOT LIKE 'LD%'
                     AND tcg.timecard_header_id = @P_Timecard_Header_Id
          GROUP      BY
            tcg.pay_type_code,
            tcg.work_start_date,
            tcg.g_mult,
            tcg.hourly_pay_rate,
            tch.rate_units
          HAVING
            SUM(tcg.g_gross) > 0
          ORDER      BY
            tcg.g_mult,
            tcg.pay_type_code,
            tcg.hourly_pay_rate

          INSERT INTO #tch_totals
          SELECT 2 AS sortOrder,
                 concat(format(tcg.work_start_date, 'MM-dd'), '-', 'Meal Penalties/Allowances/Buy-Outs (MP)') AS keyField,
                 SUM(tcg.g_gross) AS valueField
          FROM   Capspay.Tc_Timecard_Gross tcg
          WHERE  tcg.is_deleted = 0
                 AND tcg.pay_type_code LIKE 'MP%'
                 AND tcg.timecard_header_id = @P_Timecard_Header_Id
          GROUP  BY
            tcg.pay_type_code,
            tcg.work_start_date
          HAVING
            SUM(tcg.g_gross) > 0

          INSERT INTO #tch_totals
          SELECT 2.1 AS sortOrder,
                 'Rest Violation Penalties (RV)' AS keyField,
                 SUM(tcg.g_gross) AS valueField
          FROM   Capspay.Tc_Timecard_Gross tcg
          WHERE  tcg.is_deleted = 0
                 AND tcg.pay_type_code LIKE 'RESTV%'
                 AND tcg.timecard_header_id = @P_Timecard_Header_Id
          GROUP  BY
            tcg.pay_type_code
          HAVING
            SUM(tcg.g_gross) > 0

          INSERT INTO #tch_totals
          SELECT 2.2 AS sortOrder,
                 'Night Premiums (NP)' AS keyField,
                 SUM(tcg.g_gross) AS valueField
          FROM   Capspay.Tc_Timecard_Gross tcg
          WHERE  tcg.is_deleted = 0
                 AND tcg.pay_type_code LIKE 'NP%'
                 AND tcg.timecard_header_id = @P_Timecard_Header_Id
          GROUP  BY
            tcg.pay_type_code
          HAVING
            SUM(tcg.g_gross) > 0

          INSERT INTO #tch_totals
          SELECT 2.2 AS sortOrder,
                 'Long Day Penalties (LD)' AS keyField,
                 SUM(tcg.g_gross) AS valueField
          FROM   Capspay.Tc_Timecard_Gross tcg
          WHERE  tcg.is_deleted = 0
                 AND tcg.pay_type_code LIKE 'LD%'
                 AND tcg.timecard_header_id = @P_Timecard_Header_Id
          GROUP  BY
            tcg.pay_type_code
          HAVING
            SUM(tcg.g_gross) > 0

          INSERT INTO #tch_totals
          SELECT *
          FROM   (SELECT     3 AS sortOrder,
                             concat(format(tce.expense_date, 'MM-dd'), '-', 'Expenses:', exp_def.expense_description) AS keyField,
                             SUM(tce.expense_amount) AS valueField
                  FROM       Capspay.Tc_Expense tce
                  INNER JOIN Capspay.As_Expense_Definition exp_def ON exp_def.expense_definition_id = tce.expense_definition_id
                                                                      AND exp_def.is_deleted = 0
                  WHERE      tce.is_deleted = 0
                             AND tce.timecard_header_id = @P_Timecard_Header_Id
                  GROUP      BY
                   concat(format(tce.expense_date, 'MM-dd'), '-', 'Expenses:', exp_def.expense_description)) AS a
          WHERE  isnull(a.valuefield, 0) > 0

          INSERT INTO #tch_totals
          SELECT 4 AS sortOrder,
                 '--------------- TOTAL GROSS PAY ---------------' AS keyField,
                 SUM(tcg.pay_amount) AS valueField
          FROM   Capspay.Vw_Gross_Lines tcg
          WHERE  tcg.is_deleted = 0
                 AND tcg.timecard_header_id = @P_Timecard_Header_Id
                 AND tcg.pay_type_code NOT LIKE 'FR%'

          SELECT 5 + CONVERT(DECIMAL(10, 2), row_number()
                                               OVER (
                                                 ORDER BY ( tcg.g_mult / 100.00 ) )) / 100 AS sortOrder,
                 concat(SUM(tcg.g_hours), ' Hours X ', format((tcg.g_mult / 100.00), '0.00'), ' @ ', tcg.hourly_pay_rate, ' (', tcg.pay_type_code, ')') AS keyField,
                 SUM(tcg.g_gross) AS valueField
          INTO   #tmp_fringe_totals
          FROM   Capspay.Tc_Timecard_Gross tcg
          WHERE  tcg.is_deleted = 0
                 AND tcg.pay_type_code LIKE 'FR%'
                 AND tcg.timecard_header_id = @P_Timecard_Header_Id
          GROUP  BY
            tcg.pay_type_code,
            tcg.g_mult,
            tcg.hourly_pay_rate

          SELECT sortorder AS sortOrder,
                 keyfield AS keyField,
                 valuefield AS valueField
          FROM   #tch_totals
          ORDER  BY
            id,
            sortorder
      END Try

      BEGIN Catch
          THROW;
      END Catch
  END 
