SET Quoted_identifier ON

Go

SET Ansi_nulls ON

Go

CREATE PROCEDURE [CapsPay].[usp_get_timecard_totals](@P_Timecard_Header_Id BIGINT)
AS
    SET TRANSACTION Isolation Level READ Uncommitted;
    SET Nocount ON;

  BEGIN
      DECLARE @V_Fringe_Line_Count INT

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
                                                     ORDER BY ( CONVERT(FLOAT, tcg.g_mult / 100.000000) ) )) / 100 AS sortOrder,
                     concat(SUM(tcg.g_hours), iif(isnull(tcg.pay_type_code, '') LIKE '%Day%', ' Day(s) ', ' Hours X '), CONVERT(FLOAT, (tcg.g_mult / 100.00)), ' @ ',
                     iif(isnull(tcg.pay_type_code, '') LIKE '%DAY%', tcg.g_calc_pay_rate, tcg.hourly_pay_rate), ' (', tcg.pay_type_code, ')') AS keyField,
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
            tcg.g_mult,
            iif(isnull(tcg.pay_type_code, '') LIKE '%DAY%', tcg.g_calc_pay_rate, tcg.hourly_pay_rate),
            tch.rate_units
          HAVING
            SUM(tcg.g_gross) > 0
          ORDER      BY
            tcg.g_mult,
            tcg.pay_type_code,
            iif(isnull(tcg.pay_type_code, '') LIKE '%DAY%', tcg.g_calc_pay_rate, tcg.hourly_pay_rate)

          INSERT INTO #tch_totals
          SELECT 2 AS sortOrder,
                 'Meal Penalties/Allowances/Buy-Outs (MP)' AS keyField,
                 SUM(tcg.g_gross) AS valueField
          FROM   Capspay.Tc_Timecard_Gross tcg
          WHERE  tcg.is_deleted = 0
                 AND tcg.pay_type_code LIKE 'MP%'
                 AND tcg.timecard_header_id = @P_Timecard_Header_Id
          GROUP  BY
            tcg.pay_type_code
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
          FROM   (SELECT 3 AS sortOrder,
                         'Expenses' AS keyField,
                         SUM(tce.expense_amount) AS valueField
                  FROM   Capspay.Tc_Expense tce
                  WHERE  tce.is_deleted = 0
                         AND tce.timecard_header_id = @P_Timecard_Header_Id) AS a
          WHERE  isnull(a.valuefield, 0) > 0

          INSERT INTO #tch_totals
          SELECT 4 AS sortOrder,
                 'Total' AS keyField,
                 SUM(tcg.pay_amount) AS valueField
          FROM   (--Gross
                 SELECT     Tcg.g_gross AS Pay_amount
                 FROM       Capspay.Tc_Timecard_Header tch
                 INNER JOIN Capspay.Tc_Timecard_Gross tcg ON Tcg.timecard_header_id = Tch.timecard_header_id
                                                             AND Tcg.is_deleted = 0
                 WHERE      Tch.is_deleted = 0
                            AND isnull(Tcg.pay_type_code, '') NOT LIKE 'FR%'
                            AND Tch.timecard_header_id = @P_Timecard_Header_Id
                 --Expenses
                 UNION ALL
                 SELECT     Tce.expense_amount AS Pay_amount
                 FROM       Capspay.Tc_Timecard_Header tch
                 INNER JOIN Capspay.Tc_Expense tce ON Tce.timecard_header_id = Tch.timecard_header_id
                                                      AND Tce.is_deleted = 0
                 INNER JOIN Capspay.As_Expense_Definition exp_def ON Exp_def.expense_definition_id = Tce.expense_definition_id
                                                                     AND Exp_def.is_deleted = 0
                 WHERE      Tch.is_deleted = 0
                            AND isnull(Exp_def.expense_code, '') NOT LIKE 'FR%'
                            AND isnull(Tch.timecard_type_id, 0) != 5
                            AND Tch.timecard_header_id = @P_Timecard_Header_Id
                  --Other Pay
                  UNION ALL
                  SELECT     Tco.other_pay_total_gross AS Pay_amount
                  FROM       Capspay.Tc_Timecard_Header tch
                  INNER JOIN Capspay.Tc_Other_Pay tco ON Tco.timecard_header_id = Tch.timecard_header_id
                                                         AND Tco.is_deleted = 0
                  INNER JOIN Capspay.As_Other_Pay_Definition other_pay_def ON Other_pay_def.other_pay_definition_id = Tco.other_pay_definition_id
                                                                              AND Other_pay_def.is_deleted = 0
                  WHERE      Tch.is_deleted = 0
                             AND isnull(Tch.timecard_type_id, 0) != 5
                             AND isnull(Other_pay_def.other_pay_code, '') NOT LIKE 'FR%'
                             AND Tch.timecard_header_id = @P_Timecard_Header_Id) AS tcg

          SELECT 5 + CONVERT(DECIMAL(10, 2), row_number()
                                               OVER (
                                                 ORDER BY ( CONVERT(FLOAT, (tcg.g_mult / 100.000000)) ) )) / 100 AS sortOrder,
                 concat(SUM(tcg.g_hours), ' Hours X ', CONVERT(FLOAT, (tcg.g_mult / 100.000000)), ' @ ', tcg.hourly_pay_rate, ' (', tcg.pay_type_code, ')') AS keyField,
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

          SET @V_Fringe_Line_Count=(SELECT COUNT(*)
                                    FROM   #tmp_fringe_totals)

          IF @V_Fringe_Line_Count > 1
            BEGIN
                INSERT INTO #tch_totals
                SELECT 5,
                       'Employee Fringes',
                       SUM(valuefield)
                FROM   #tmp_fringe_totals
                WHERE  isnull(valuefield, 0) > 0
            END
          ELSE
            BEGIN
                INSERT INTO #tch_totals
                SELECT sortorder,
                       keyfield,
                       valuefield
                FROM   #tmp_fringe_totals
                WHERE  isnull(valuefield, 0) > 0
            END

          INSERT INTO #tch_totals
          SELECT *
          FROM   (SELECT     6 AS sortOrder,
                             'Employer Fringes' AS keyField,
                             COALESCE(SUM(fringe_amount), 0) AS valueField
                  FROM       Capspay.Tc_Fringe AS tcf
                  INNER JOIN Capspay.Fr_Fringe_Line fl ON fl.fr_fringe_line_id = tcf.fr_fringe_line_id
                  --AND fl.is_deleted = 0
                  /*removed is_deleted=0, because used fringe lines deleted */
                  WHERE      tcf.is_deleted = 0
                             AND fl.is_bill_to_client = 1
                             AND timecard_header_id = @P_Timecard_Header_Id) AS a
          WHERE  isnull(a.valuefield, 0) > 0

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

Go 
