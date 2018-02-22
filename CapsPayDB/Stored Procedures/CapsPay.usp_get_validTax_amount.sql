SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [CapsPay].[usp_get_validTax_amount] @P_Invoice_Group_Id   BIGINT,
                                                     @P_Timecard_Header_Id BIGINT,
                                                     @P_Eor_Employee_Id    BIGINT,
                                                     @P_Tax_Type_Id        INT
AS
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

  BEGIN
      DECLARE @Emp_Pay_Freq VARCHAR(5);
      DECLARE @Multimecards INT;
      DECLARE @IsTaxBasedOnWorkedHours BIT;

      SELECT DISTINCT
             @Emp_Pay_Freq = emp.pay_frequency
      FROM   CapsPay.Eo_Eor_Employee emp
      WHERE  emp.eor_employee_id = @P_Eor_Employee_Id
             AND emp.is_deleted = 0;

      SELECT @Multimecards = COUNT(DISTINCT timecard_header_id)
      FROM   CapsPay.Tc_Timecard_Header tch
      JOIN   CapsPay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                        AND ps.is_deleted = 0
      WHERE  tch.eor_employee_id = @P_Eor_Employee_Id
             AND ps.invoice_group_id = @P_Invoice_Group_Id
             AND tch.is_deleted = 0;

      SELECT @IsTaxBasedOnWorkedHours = is_based_on_worked_hours
      FROM   CapsPay.Pr_Tax_Non_Symmetry
      WHERE  tax_type_id = @P_Tax_Type_Id
             AND is_deleted = 0

      IF OBJECT_ID('tempdb..#tmp_timecard_work_period') IS NOT NULL
        DROP TABLE #tmp_timecard_work_period;

      IF OBJECT_ID('tempdb..#tmp_work_period') IS NOT NULL
        DROP TABLE #tmp_work_period;

      IF OBJECT_ID('tempdb..#tmp_current_worked_weeks') IS NOT NULL
        DROP TABLE #tmp_current_worked_weeks;

      IF OBJECT_ID('tempdb..#tmp_gross') IS NOT NULL
        DROP TABLE #tmp_gross;

      IF OBJECT_ID('tempdb..#old_data') IS NOT NULL
        DROP TABLE #old_data;

      IF OBJECT_ID('tempdb..#cur_data') IS NOT NULL
        DROP TABLE #cur_data;

      SELECT CONCAT(CONVERT(VARCHAR, YEAR(tcg.work_start_date)), CASE
                                                                   WHEN @Emp_Pay_Freq = 'W' THEN
                                                                     DATEPART(WEEK, tcg.work_start_date)
                                                                   WHEN @Emp_Pay_Freq = 'BW' THEN
                                                                     FLOOR(DATEPART(Wk, tcg.work_start_date) / 2) + DATEPART(Wk, tcg.work_start_date) % 2
                                                                   WHEN @Emp_Pay_Freq = 'SM' THEN
                                                                     CASE
                                                                       WHEN DATEPART(Dd, tcg.work_start_date) <= 15 THEN
                                                                         ((DATEPART(Mm, tcg.work_start_date) * 2) - 1)
                                                                       ELSE
                                                                         (DATEPART(Mm, tcg.work_start_date) * 2)
                                                                     END
                                                                   WHEN @Emp_Pay_Freq = 'M' THEN
                                                                     DATEPART(MONTH, tcg.work_start_date)
                                                                   WHEN @Emp_Pay_Freq = 'Q' THEN
                                                                     DATEPART(QUARTER, tcg.work_start_date)
                                                                   WHEN @Emp_Pay_Freq = 'SA' THEN
                                                                     CASE
                                                                       WHEN DATEPART(Mm, tcg.work_start_date) < 7 THEN
                                                                         1
                                                                       ELSE
                                                                         2
                                                                     END
                                                                   WHEN @Emp_Pay_Freq = 'A' THEN
                                                                     ''
                                                                 END) AS workperiod
      INTO   #tmp_timecard_work_period
      FROM   CapsPay.Tc_Timecard_Header tch
      JOIN   CapsPay.Tc_Timecard_Gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                              AND tcg.is_deleted = 0
      WHERE  tch.timecard_header_id = @P_Timecard_Header_Id
             AND ((@IsTaxBasedOnWorkedHours = 1
                   AND tcg.is_worked_hours = 1)
                   OR (@IsTaxBasedOnWorkedHours = 0))
             AND tch.is_deleted = 0;

      IF OBJECT_ID('tempdb..#tmp_old_tax_data') IS NOT NULL
        DROP TABLE #tmp_old_tax_data;

      IF OBJECT_ID('tempdb..#tmp_current_tax_data') IS NOT NULL
        DROP TABLE #tmp_current_tax_data;

      IF OBJECT_ID('tempdb..#old_tax_details') IS NOT NULL
        DROP TABLE #old_tax_details;

      IF (@Multimecards > 1
          AND NOT EXISTS(SELECT 1
                         FROM   CapsPay.Tc_Timecard_Header tch
                         JOIN   CapsPay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                                       AND pb.is_deleted = 0
                         WHERE  tch.is_deleted = 0
                                AND tch.timecard_header_id = @P_Timecard_Header_Id
                                AND pb.batch_type IN ('Adjustment')))
        BEGIN
            SELECT     DISTINCT
                       MAX(tch.timecard_header_id) AS Timecard_Header_Id,
                       tch.start_of_week,
                       CONCAT(CONVERT(VARCHAR, YEAR(tcg.work_start_date)), CASE
                                                                             WHEN @Emp_Pay_Freq = 'W' THEN
                                                                               DATEPART(WEEK, tcg.work_start_date)
                                                                             WHEN @Emp_Pay_Freq = 'BW' THEN
                                                                               FLOOR(DATEPART(Wk, tcg.work_start_date) / 2) + DATEPART(Wk, tcg.work_start_date) % 2
                                                                             WHEN @Emp_Pay_Freq = 'SM' THEN
                                                                               CASE
                                                                                 WHEN DATEPART(Dd, tcg.work_start_date) <= 15 THEN
                                                                                   ((DATEPART(Mm, tcg.work_start_date) * 2) - 1)
                                                                                 ELSE
                                                                                   (DATEPART(Mm, tcg.work_start_date) * 2)
                                                                               END
                                                                             WHEN @Emp_Pay_Freq = 'M' THEN
                                                                               DATEPART(MONTH, tcg.work_start_date)
                                                                             WHEN @Emp_Pay_Freq = 'Q' THEN
                                                                               DATEPART(QUARTER, tcg.work_start_date)
                                                                             WHEN @Emp_Pay_Freq = 'SA' THEN
                                                                               CASE
                                                                                 WHEN DATEPART(Mm, tcg.work_start_date) < 7 THEN
                                                                                   1
                                                                                 ELSE
                                                                                   2
                                                                               END
                                                                             WHEN @Emp_Pay_Freq = 'A' THEN
                                                                               ''
                                                                           END) AS Work_Period
            INTO       #tmp_work_period
            FROM       CapsPay.Ps_Pay_Sheet ps
            INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.pay_sheet_id = ps.pay_sheet_id
                                                         AND tch.is_deleted = 0
            JOIN       CapsPay.Eo_Eor_Employee eor ON eor.eor_employee_id = tch.eor_employee_id
                                                      AND eor.is_deleted = 0
            JOIN       CapsPay.Tc_Timecard_Gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                        AND tcg.is_deleted = 0
            WHERE      ps.eor_employee_id = @P_Eor_Employee_Id
                       AND tch.is_deleted = 0
                       AND ps.invoice_group_id = @P_Invoice_Group_Id
                       AND ((@IsTaxBasedOnWorkedHours = 1
                             AND tcg.is_worked_hours = 1)
                             OR (@IsTaxBasedOnWorkedHours = 0))
            GROUP      BY
              eor.pay_frequency,
              tch.start_of_week,
              tcg.work_state,
              CONCAT(CONVERT(VARCHAR, YEAR(tcg.work_start_date)), CASE
                                                                    WHEN @Emp_Pay_Freq = 'W' THEN
                                                                      DATEPART(WEEK, tcg.work_start_date)
                                                                    WHEN @Emp_Pay_Freq = 'BW' THEN
                                                                      FLOOR(DATEPART(Wk, tcg.work_start_date) / 2) + DATEPART(Wk, tcg.work_start_date) % 2
                                                                    WHEN @Emp_Pay_Freq = 'SM' THEN
                                                                      CASE
                                                                        WHEN DATEPART(Dd, tcg.work_start_date) <= 15 THEN
                                                                          ((DATEPART(Mm, tcg.work_start_date) * 2) - 1)
                                                                        ELSE
                                                                          (DATEPART(Mm, tcg.work_start_date) * 2)
                                                                      END
                                                                    WHEN @Emp_Pay_Freq = 'M' THEN
                                                                      DATEPART(MONTH, tcg.work_start_date)
                                                                    WHEN @Emp_Pay_Freq = 'Q' THEN
                                                                      DATEPART(QUARTER, tcg.work_start_date)
                                                                    WHEN @Emp_Pay_Freq = 'SA' THEN
                                                                      CASE
                                                                        WHEN DATEPART(Mm, tcg.work_start_date) < 7 THEN
                                                                          1
                                                                        ELSE
                                                                          2
                                                                      END
                                                                    WHEN @Emp_Pay_Freq = 'A' THEN
                                                                      ''
                                                                  END)
            ORDER      BY
              tch.start_of_week;

            IF NOT EXISTS (SELECT 1
                           FROM   #tmp_work_period
                           WHERE  timecard_header_id = @P_Timecard_Header_Id)
              RETURN;
        END;

      SELECT     tax.ps_eor_tax_id,
                 tch.timecard_header_id,
                 CONCAT(CONVERT(VARCHAR, YEAR(tcg.work_start_date)), CASE
                                                                       WHEN @Emp_Pay_Freq = 'W' THEN
                                                                         DATEPART(WEEK, tcg.work_start_date)
                                                                       WHEN @Emp_Pay_Freq = 'BW' THEN
                                                                         FLOOR(DATEPART(Wk, tcg.work_start_date) / 2) + DATEPART(Wk, tcg.work_start_date) % 2
                                                                       WHEN @Emp_Pay_Freq = 'SM' THEN
                                                                         CASE
                                                                           WHEN DATEPART(Dd, tcg.work_start_date) <= 15 THEN
                                                                             ((DATEPART(Mm, tcg.work_start_date) * 2) - 1)
                                                                           ELSE
                                                                             (DATEPART(Mm, tcg.work_start_date) * 2)
                                                                         END
                                                                       WHEN @Emp_Pay_Freq = 'M' THEN
                                                                         DATEPART(MONTH, tcg.work_start_date)
                                                                       WHEN @Emp_Pay_Freq = 'Q' THEN
                                                                         DATEPART(QUARTER, tcg.work_start_date)
                                                                       WHEN @Emp_Pay_Freq = 'SA' THEN
                                                                         CASE
                                                                           WHEN DATEPART(Mm, tcg.work_start_date) < 7 THEN
                                                                             1
                                                                           ELSE
                                                                             2
                                                                         END
                                                                       WHEN @Emp_Pay_Freq = 'A' THEN
                                                                         ''
                                                                     END) AS Work_Period,
                 CONVERT(DECIMAL(22, 4), 0) AS taxalreadydeducted,
                 CASE
                   WHEN eor.pay_frequency = 'W' THEN
                     (non.tax_rate * non.wage_base_w) / 100
                   WHEN eor.pay_frequency = 'BW' THEN
                     ((non.tax_rate * non.wage_base_w) * 2.000000) / 100
                   WHEN eor.pay_frequency = 'SM' THEN
                     ((non.tax_rate * non.wage_base_w) * (52.000000 / 24.000000)) / 100
                   WHEN eor.pay_frequency = 'M' THEN
                     ((non.tax_rate * non.wage_base_w) * (52.000000 / 12.000000)) / 100
                   WHEN eor.pay_frequency = 'Q' THEN
                     ((non.tax_rate * non.wage_base_w) * (52.000000 / 4.000000)) / 100
                   WHEN eor.pay_frequency = 'SA' THEN
                     ((non.tax_rate * non.wage_base_w) * (52.000000 / 2.000000)) / 100
                   WHEN eor.pay_frequency = 'A' THEN
                     ((non.tax_rate * non.wage_base_w) * 52.000000) / 100
                 END AS limit,
                 SUM(tcg.g_gross) AS G_Gross,
                 non.tax_rate AS Tax_Rate,
                 non.wage_base_w AS Wage_Base_W,
                 tcg.work_state
      INTO       #old_tax_details
      FROM       CapsPay.Ps_Pay_Sheet ps
      JOIN       CapsPay.Tc_Timecard_Header tch ON tch.pay_sheet_id = ps.pay_sheet_id
                                                   AND tch.is_deleted = 0
      JOIN       CapsPay.Eo_Eor_Employee eor ON eor.eor_employee_id = tch.eor_employee_id
                                                AND eor.is_deleted = 0
      JOIN       CapsPay.Ps_Eor_Tax tax ON tax.timecard_header_id = tch.timecard_header_id
                                           AND tax.is_deleted = 0
      JOIN       CapsPay.Pr_Tax_Non_Symmetry non ON non.tax_type_id = @P_Tax_Type_Id
                                                    AND non.is_deleted = 0
      INNER JOIN CapsPay.Tc_Timecard_Gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                  AND tcg.is_deleted = 0
      JOIN       CapsPay.Pr_Invoice_Group invg ON invg.invoice_group_id = ps.invoice_group_id
                                                  AND invg.is_deleted = 0
      WHERE      ps.eor_employee_id = @P_Eor_Employee_Id
                 AND tch.is_deleted = 0
                 AND invg.is_checks_printed = 1
                 AND tax.tax_type_id = @P_Tax_Type_Id
                 AND ((@IsTaxBasedOnWorkedHours = 1
                       AND tcg.is_worked_hours = 1)
                       OR (@IsTaxBasedOnWorkedHours = 0))
                 AND ps.invoice_group_id != @P_Invoice_Group_Id
      GROUP      BY
        tax.ps_eor_tax_id,
        tch.timecard_header_id,
        tcg.work_state,
        CONCAT(CONVERT(VARCHAR, YEAR(tcg.work_start_date)), CASE
                                                              WHEN @Emp_Pay_Freq = 'W' THEN
                                                                DATEPART(WEEK, tcg.work_start_date)
                                                              WHEN @Emp_Pay_Freq = 'BW' THEN
                                                                FLOOR(DATEPART(Wk, tcg.work_start_date) / 2) + DATEPART(Wk, tcg.work_start_date) % 2
                                                              WHEN @Emp_Pay_Freq = 'SM' THEN
                                                                CASE
                                                                  WHEN DATEPART(Dd, tcg.work_start_date) <= 15 THEN
                                                                    ((DATEPART(Mm, tcg.work_start_date) * 2) - 1)
                                                                  ELSE
                                                                    (DATEPART(Mm, tcg.work_start_date) * 2)
                                                                END
                                                              WHEN @Emp_Pay_Freq = 'M' THEN
                                                                DATEPART(MONTH, tcg.work_start_date)
                                                              WHEN @Emp_Pay_Freq = 'Q' THEN
                                                                DATEPART(QUARTER, tcg.work_start_date)
                                                              WHEN @Emp_Pay_Freq = 'SA' THEN
                                                                CASE
                                                                  WHEN DATEPART(Mm, tcg.work_start_date) < 7 THEN
                                                                    1
                                                                  ELSE
                                                                    2
                                                                END
                                                              WHEN @Emp_Pay_Freq = 'A' THEN
                                                                ''
                                                            END),
        CASE
          WHEN eor.pay_frequency = 'W' THEN
            (non.tax_rate * non.wage_base_w) / 100
          WHEN eor.pay_frequency = 'BW' THEN
            ((non.tax_rate * non.wage_base_w) * 2.000000) / 100
          WHEN eor.pay_frequency = 'SM' THEN
            ((non.tax_rate * non.wage_base_w) * (52.000000 / 24.000000)) / 100
          WHEN eor.pay_frequency = 'M' THEN
            ((non.tax_rate * non.wage_base_w) * (52.000000 / 12.000000)) / 100
          WHEN eor.pay_frequency = 'Q' THEN
            ((non.tax_rate * non.wage_base_w) * (52.000000 / 4.000000)) / 100
          WHEN eor.pay_frequency = 'SA' THEN
            ((non.tax_rate * non.wage_base_w) * (52.000000 / 2.000000)) / 100
          WHEN eor.pay_frequency = 'A' THEN
            ((non.tax_rate * non.wage_base_w) * 52.000000) / 100
        END,
        non.tax_rate,
        non.wage_base_w;

      --SELECT * FROM #old_tax_details
      UPDATE #old_tax_details
      SET    taxalreadydeducted = tax.amount
      FROM   #old_tax_details otd
             JOIN CapsPay.Ps_Eor_Tax tax ON tax.ps_eor_tax_id = otd.ps_eor_tax_id
                                            AND tax.state = otd.work_state
                                            AND tax.is_deleted = 0;

      SELECT work_period,
             SUM(taxalreadydeducted) AS taxalreadydeducted,
             limit,
             SUM(g_gross) AS G_Gross,
             tax_rate,
             wage_base_w
      INTO   #tmp_old_tax_data
      FROM   #old_tax_details AS a
      GROUP  BY
        work_period,
        limit,
        tax_rate,
        wage_base_w;

      SELECT a.work_period,
             SUM(a.g_gross) AS G_Gross,
             a.tax_rate,
             a.wage_base_w,
             a.limit,
             a.pay_frequency,
             a.workperiodweek,
             IIF(a.timecard_type_id IN (5, 3), IIF(DATEDIFF(DAY, MIN(a.work_start_date), MAX(a.work_end_date)) / 7 + IIF(DATEDIFF(DAY, MIN(a.work_start_date), MAX(a.work_end_date)) % 7 > 0, 1, 0) = 0,
                                                                                 DATEDIFF(DAY, MIN(a.work_start_date), MAX(a.work_end_date)) / 7 + IIF(
                                                                                 DATEDIFF(DAY, MIN(a.work_start_date), MAX(a.work_end_date)) % 7 > 0, 1, 0) + 1,
                                                                                 DATEDIFF(DAY, MIN(a.work_start_date), MAX(a.work_end_date)) / 7 + IIF(
                                                                                 DATEDIFF(DAY, MIN(a.work_start_date), MAX(a.work_end_date)) % 7 > 0, 1, 0)), 0) AS hrc_week_count,
             a.timecard_type_id,
             a.invoice_group_id,
             a.is_checks_printed
      INTO   #tmp_current_worked_weeks
      FROM   (SELECT     CONCAT(CONVERT(VARCHAR, YEAR(tcg.work_start_date)), CASE
                                                                               WHEN @Emp_Pay_Freq = 'W' THEN
                                                                                 DATEPART(WEEK, tcg.work_start_date)
                                                                               WHEN @Emp_Pay_Freq = 'BW' THEN
                                                                                 FLOOR(DATEPART(Wk, tcg.work_start_date) / 2) + DATEPART(Wk, tcg.work_start_date) % 2
                                                                               WHEN @Emp_Pay_Freq = 'SM' THEN
                                                                                 CASE
                                                                                   WHEN DATEPART(Dd, tcg.work_start_date) <= 15 THEN
                                                                                     ((DATEPART(Mm, tcg.work_start_date) * 2) - 1)
                                                                                   ELSE
                                                                                     (DATEPART(Mm, tcg.work_start_date) * 2)
                                                                                 END
                                                                               WHEN @Emp_Pay_Freq = 'M' THEN
                                                                                 DATEPART(MONTH, tcg.work_start_date)
                                                                               WHEN @Emp_Pay_Freq = 'Q' THEN
                                                                                 DATEPART(QUARTER, tcg.work_start_date)
                                                                               WHEN @Emp_Pay_Freq = 'SA' THEN
                                                                                 CASE
                                                                                   WHEN DATEPART(Mm, tcg.work_start_date) < 7 THEN
                                                                                     1
                                                                                   ELSE
                                                                                     2
                                                                                 END
                                                                               WHEN @Emp_Pay_Freq = 'A' THEN
                                                                                 ''
                                                                             END) AS Work_Period,
                         tcg.g_gross AS G_Gross,
                         non.tax_rate AS Tax_Rate,
                         non.wage_base_w AS Wage_Base_W,
                         CASE
                           WHEN eor.pay_frequency = 'W' THEN
                             (non.tax_rate * non.wage_base_w) / 100
                           WHEN eor.pay_frequency = 'BW' THEN
                             ((non.tax_rate * non.wage_base_w) * 2.000000) / 100
                           WHEN eor.pay_frequency = 'SM' THEN
                             ((non.tax_rate * non.wage_base_w) * (52.000000 / 24.000000)) / 100
                           WHEN eor.pay_frequency = 'M' THEN
                             ((non.tax_rate * non.wage_base_w) * (52.000000 / 12.000000)) / 100
                           WHEN eor.pay_frequency = 'Q' THEN
                             ((non.tax_rate * non.wage_base_w) * (52.000000 / 4.000000)) / 100
                           WHEN eor.pay_frequency = 'SA' THEN
                             ((non.tax_rate * non.wage_base_w) * (52.000000 / 2.000000)) / 100
                           WHEN eor.pay_frequency = 'A' THEN
                             ((non.tax_rate * non.wage_base_w) * 52.000000) / 100
                         END AS limit,
                         eor.pay_frequency AS Pay_Frequency,
                         DATEPART(WEEK, tcg.work_start_date) AS workperiodweek,
                         tcg.work_start_date,
                         tcg.work_end_date,
                         tch.timecard_type_id,
                         CASE
                           WHEN tch.timecard_header_adjusted_from_id IS NOT NULL THEN
                             ISNULL((SELECT DISTINCT
                                            pso.invoice_group_id
                                     FROM   CapsPay.Tc_Timecard_Header tcho
                                     JOIN   CapsPay.Ps_Pay_Sheet pso ON pso.pay_sheet_id = tcho.pay_sheet_id
                                                                        AND pso.is_deleted = 0
                                     JOIN   CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                                          AND tcha.is_deleted = 0
                                     WHERE  tcho.timecard_header_id = tch.timecard_header_adjusted_from_id
                                            AND tcho.is_deleted = 0
                                            AND tcha.is_negative_adjustment = 1), ps.invoice_group_id)
                           ELSE
                             ps.invoice_group_id
                         END AS Invoice_Group_Id,
                         invg.is_checks_printed
              FROM       CapsPay.Ps_Pay_Sheet ps
              INNER JOIN CapsPay.Pr_Invoice_Group invg ON invg.invoice_group_id = ps.invoice_group_id
                                                          AND invg.is_deleted = 0
              INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.pay_sheet_id = ps.pay_sheet_id
                                                           AND tch.is_deleted = 0
              JOIN       CapsPay.Eo_Eor_Employee eor ON eor.eor_employee_id = tch.eor_employee_id
                                                        AND eor.is_deleted = 0
              JOIN       CapsPay.Tc_Timecard_Gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                          AND tcg.is_deleted = 0
                                                          AND tcg.is_taxable = 1
              JOIN       CapsPay.Pr_Tax_Non_Symmetry non ON non.tax_type_id = @P_Tax_Type_Id
                                                            AND non.is_deleted = 0
              JOIN       CapsPay.Pr_Tax_Type pt ON pt.tax_type_id = non.tax_type_id
                                                   AND pt.tax_type_id = @P_Tax_Type_Id
                                                   AND pt.state = tcg.work_state
              WHERE      ps.eor_employee_id = @P_Eor_Employee_Id
                         AND tch.is_deleted = 0
                         AND ((@IsTaxBasedOnWorkedHours = 1
                               AND tcg.is_worked_hours = 1)
                               OR (@IsTaxBasedOnWorkedHours = 0))) AS a
      GROUP  BY
        a.work_period,
        a.tax_rate,
        a.wage_base_w,
        a.limit,
        a.pay_frequency,
        a.workperiodweek,
        a.timecard_type_id,
        a.invoice_group_id,
        a.is_checks_printed

      UPDATE #tmp_current_worked_weeks
      SET    is_checks_printed = ig.is_checks_printed
      FROM   #tmp_current_worked_weeks tp
             JOIN capspay.Pr_Invoice_Group ig ON tp.invoice_group_id = ig.invoice_group_id

      SELECT CONVERT(DECIMAL(22, 4), CASE
                                       WHEN a.timecard_type_id IN (5, 3) THEN
                                         IIF(a.pay_frequency = 'W', IIF(a.g_gross / a.hrc_week_count < a.wage_base_w, ((a.g_gross / a.hrc_week_count) * a.tax_rate) / 100,
                                                                    (a.wage_base_w * a.tax_rate) / 100)
                                         , IIF(
                                                                                  a.g_gross / a.hrc_week_count < a.wage_base_w, ((a.g_gross / a.hrc_week_count) * a.tax_rate) / 100,
                                         (a.wage_base_w * a.tax_rate) / 100) * a.hrc_week_count)
                                       ELSE
                                         CASE
                                           WHEN a.pay_frequency = 'W' THEN
                                             IIF(a.g_gross < a.wage_base_w, (a.g_gross * a.tax_rate) / 100, (a.wage_base_w * a.tax_rate) / 100)
                                           WHEN a.pay_frequency = 'BW' THEN
                                             IIF(a.g_gross / 2 < a.wage_base_w, (((a.g_gross / 2) * a.tax_rate) / 100) * 2.000000, ((a.wage_base_w * a.tax_rate) / 100) * (SELECT
                                                                                                                                   COUNT(DISTINCT workperiodweek)
                                                                                                                                                                           FROM
                                                                                                                                   #tmp_current_worked_weeks curweek
                                                                                                                                                                           WHERE
                                                                                                                                   curweek.work_period = a.work_period
                                                                                                                                                                          ))
                                           WHEN a.pay_frequency = 'SM' THEN
                                             IIF(a.g_gross / (52.000000 / 24.000000) < a.wage_base_w, ((a.g_gross / (52.000000 / 24.000000) * a.tax_rate) / 100) * ((a.wage_base_w * a.tax_rate) / 100)
                                                                                                      *
                                                                                                      (IIF
                                                                                                      ((
                                                                                                      SELECT COUNT(DISTINCT
                                                                                                             workperiodweek)
                                                                                                      FROM
                                                                                                                                         #tmp_current_worked_weeks curweek
                                                                                                       WHERE
                                                                                                                                         curweek.work_period = a.work_period) = 3, (
                                                                                                       52.000000 / 24.000000)
                                                                                                       ,
                                                                                                      (SELECT COUNT(DISTINCT workperiodweek)
                                                                                                       FROM   #tmp_current_worked_weeks curweek
                                                                                                       WHERE  curweek.work_period = a.work_period))),
                                                                                ((a.wage_base_w * a.tax_rate) / 100) * (IIF((SELECT COUNT(DISTINCT workperiodweek)
                                                                                                                             FROM   #tmp_current_worked_weeks curweek
                                                                                                                             WHERE  curweek.work_period = a.work_period) = 3, (52.000000 / 24.000000),
                                                                                                                        (SELECT COUNT(DISTINCT workperiodweek)
                                                                                                                         FROM
                                                                                                                        #tmp_current_worked_weeks curweek
                                                                                                                        WHERE
                                                                                                                        curweek.work_period = a.work_period)))
                                             )
                                           WHEN a.pay_frequency = 'M' THEN
                                             IIF(a.g_gross / (52.000000 / 12.000000) < a.wage_base_w, ((a.g_gross / (52.000000 / 12.000000) * a.tax_rate) / 100) *
                                                                                                      (SELECT COUNT(DISTINCT workperiodweek)
                                                                                                       FROM   #tmp_current_worked_weeks curweek
                                                                                                       WHERE  curweek.work_period = a.work_period),
                                                                               ((a.wage_base_w * a.tax_rate) / 100) * (52.000000 / 12.000000))
                                           WHEN a.pay_frequency = 'Q' THEN
                                             IIF(a.g_gross / (52.000000 / 4.000000) < a.wage_base_w, ((a.g_gross / (52.000000 / 4.000000) * a.tax_rate) / 100) * (SELECT COUNT(DISTINCT workperiodweek)
                                                                                                                                                                  FROM
                                                                                                     #tmp_current_worked_weeks curweek
                                                                                                                                                                  WHERE
                                                                                                     curweek.work_period = a.work_period),
                                                                               ((a.wage_base_w * a.tax_rate) / 100) * (52.000000 / 4.000000))
                                           WHEN a.pay_frequency = 'SA' THEN
                                             IIF(a.g_gross / (52.000000 / 2.000000) < a.wage_base_w, ((a.g_gross / (52.000000 / 2.000000) * a.tax_rate) / 100) * (SELECT COUNT(DISTINCT workperiodweek)
                                                                                                                                                                  FROM
                                                                                                     #tmp_current_worked_weeks curweek
                                                                                                                                                                  WHERE
                                                                                                     curweek.work_period = a.work_period),
                                                                                ((a.wage_base_w * a.tax_rate) / 100) * (52.000000 / 2.000000))
                                           WHEN a.pay_frequency = 'A' THEN
                                             IIF(a.g_gross / (52.000000) < a.wage_base_w, ((a.g_gross / (52.000000) * a.tax_rate) / 100) * (SELECT COUNT(DISTINCT workperiodweek)
                                                                                                                                            FROM   #tmp_current_worked_weeks curweek
                                                                                                                                            WHERE  curweek.work_period = a.work_period), (
                                             (a.wage_base_w * a.tax_rate) / 100) * (52.000000))
                                         END
                                     END) AS tax_amount,
             a.work_period,
             CASE
               WHEN a.timecard_type_id IN (5, 3) THEN
                 IIF(a.pay_frequency = 'W', (a.tax_rate * a.wage_base_w) / 100, ((a.tax_rate * a.wage_base_w) * a.hrc_week_count) / 100)
               ELSE
                 CASE
                   WHEN a.pay_frequency = 'W' THEN
                     (a.tax_rate * a.wage_base_w) / 100
                   WHEN a.pay_frequency = 'BW' THEN
                     ((a.tax_rate * a.wage_base_w) * (SELECT COUNT(DISTINCT workperiodweek)
                                                      FROM   #tmp_current_worked_weeks curweek
                                                      WHERE  curweek.work_period = a.work_period)) / 100
                   WHEN a.pay_frequency = 'SM' THEN
                     ((a.tax_rate * a.wage_base_w) * (SELECT COUNT(DISTINCT workperiodweek)
                                                      FROM   #tmp_current_worked_weeks curweek
                                                      WHERE  curweek.work_period = a.work_period)) / 100
                   WHEN a.pay_frequency = 'M' THEN
                     ((a.tax_rate * a.wage_base_w) * (SELECT COUNT(DISTINCT workperiodweek)
                                                      FROM   #tmp_current_worked_weeks curweek
                                                      WHERE  curweek.work_period = a.work_period)) / 100
                   WHEN a.pay_frequency = 'Q' THEN
                     ((a.tax_rate * a.wage_base_w) * (SELECT COUNT(DISTINCT workperiodweek)
                                                      FROM   #tmp_current_worked_weeks curweek
                                                      WHERE  curweek.work_period = a.work_period)) / 100
                   WHEN a.pay_frequency = 'SA' THEN
                     ((a.tax_rate * a.wage_base_w) * (SELECT COUNT(DISTINCT workperiodweek)
                                                      FROM   #tmp_current_worked_weeks curweek
                                                      WHERE  curweek.work_period = a.work_period)) / 100
                   WHEN a.pay_frequency = 'A' THEN
                     ((a.tax_rate * a.wage_base_w) * (SELECT COUNT(DISTINCT workperiodweek)
                                                      FROM   #tmp_current_worked_weeks curweek
                                                      WHERE  curweek.work_period = a.work_period)) / 100
                 END
             END AS limit,
             a.g_gross,
             a.invoice_group_id,
             a.workperiodweek,
             a.is_checks_printed
      INTO   #tmp_current_tax_data
      FROM   #tmp_current_worked_weeks a;

      SELECT SUM(tax_amount) AS tax_amount,
             work_period,
             limit,
             SUM(g_gross) AS g_gross
      INTO   #old_data
      FROM   #tmp_current_tax_data
      WHERE  invoice_group_id != @P_Invoice_Group_Id
             AND is_checks_printed = 1
      GROUP  BY
        work_period,
        limit

      SELECT SUM(tax_amount) AS tax_amount,
             work_period,
             limit,
             SUM(g_gross) AS g_gross,
             invoice_group_id
      INTO   #cur_data
      FROM   #tmp_current_tax_data
      WHERE  invoice_group_id = @P_Invoice_Group_Id
      GROUP  BY
        work_period,
        limit,
        workperiodweek,
        invoice_group_id

      UPDATE #tmp_old_tax_data
      SET    taxalreadydeducted = olddata.tax_amount
      FROM   #tmp_old_tax_data old
             JOIN #old_data olddata ON olddata.work_period = old.work_period

      UPDATE #cur_data
      SET    tax_amount = IIF(old_data.taxalreadydeducted >= IIF (old_data.limit > cdata.limit, old_data.limit, cdata.limit), 0.00,
                                              IIF((IIF (old_data.limit > cdata.limit, old_data.limit - taxalreadydeducted, cdata.limit - taxalreadydeducted)) < cdata.tax_amount,
                                              IIF (old_data.limit > cdata.limit,
                                              old_data.limit - taxalreadydeducted, cdata.limit - taxalreadydeducted), cdata.tax_amount))
      FROM   #cur_data cdata
             LEFT JOIN #tmp_old_tax_data old_data ON old_data.work_period = cdata.work_period

      SELECT SUM(CASE
                   WHEN limit < tax_amount THEN
                     limit
                   ELSE
                     tax_amount
                 END) AS tax_amount
      FROM   (SELECT *
              FROM   #cur_data) AS b;
  END;

GO
