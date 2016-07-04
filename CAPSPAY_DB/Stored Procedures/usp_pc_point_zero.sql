SET Ansi_nulls ON

Go

SET Quoted_identifier ON

Go

CREATE PROCEDURE [Capspay].[usp_pc_point_zero] (@P_Batch_Id INT)
AS
  BEGIN
      --
      -- EXEC capspay.usp_pc_point_zero 78469;
      -- 
      SET TRANSACTION Isolation Level READ Uncommitted;

      DECLARE @Batchid INT;

      SET @Batchid = COALESCE(@P_Batch_Id, 0);

      IF @Batchid = 0
        RETURN;

      SELECT *
      INTO   #tmp_gross_lines
      FROM   Capspay.Vw_Gross_Lines
      WHERE  batch_id = @P_Batch_Id

      SELECT aicp_code AS aicpCode,
             employeename AS employeeName,
             '' AS po,
             '' AS pAndW,
             CASE
               WHEN union_id = 'DGA'
                    AND daily_rate > 0
                    AND tch_daily_rate > 0 THEN
                 ROUND(ot_based_on_hrs * daily_rate / tch_daily_rate, 0)
               ELSE
                 ROUND(ot_based_on_hrs, 2)
             END AS otBasedOnHrs,
             SUM(num_days) AS numDays,
             CONVERT(DECIMAL(20, 2), ROUND(daily_rate, 2)) AS dailyRate,
             CONVERT(DECIMAL(20, 4), ROUND(SUM(ot150_hrs), 4)) AS ot150Hrs,
             CONVERT(DECIMAL(20, 4), ROUND(SUM(ot200_hrs), 4)) AS ot200Hrs,
             CONVERT(DECIMAL(20, 4), ROUND(SUM(ot300_hrs), 4)) AS ot300Hrs,
             CONVERT(DECIMAL(20, 2), ROUND(SUM(misc_tax), 2)) AS miscTax,
             CONVERT(DECIMAL(20, 2), ROUND(SUM(misc_non_tax), 2)) AS miscNonTax
      FROM   (SELECT          tch.timecard_header_id,
                              --MAX(tch.batch_id) AS Batch_id,
                              --tcg.work_start_date work_start_date,
                              tch.start_of_week,
                              tcg.tk1_val AS AICP_Code,
                              concat((isnull(concat(ee.last_name, ', '), '')), isnull(ee.first_name, '')) AS EmployeeName,
                              /*CASE
                                WHEN MAX(CONVERT(INT, td.g_is_holiday)) = 1 THEN
                                  'H'
                                WHEN MAX(tcg.work_day_num) = 6 THEN
                                  '6'
                                WHEN MAX(tcg.work_day_num) = 7 THEN
                                  '7'
                                ELSE
                                  '5'
                              END AS day_type,*/
                              CASE
                                WHEN unionLocal.union_id = 'DGA' THEN
                                  12
                                WHEN cl.ignore_premium_ot = 2
                                     AND tch.is_pay_premium_ot = 1 THEN
                                  tch.guarantee_hours
                                WHEN tch.is_pay_premium_ot = 1 THEN
                                  COALESCE(MAX(td.ot_premium_based_on), tch.ot_premium_based_on) * min_mult_on_day / 100
                                ELSE
                                  SUM(CASE
                                        WHEN (tch.guarantee_hours > 0)
                                             AND (tcg.pay_type_code = 'REG') THEN
                                          tcg.pay_units * tcg.multiplier / 100
                                        WHEN (tcg.multiplier = min_mult_on_day)
                                             AND (tcg.pay_type_code = 'REG'
                                                   OR tcg.pay_type_code = 'OREG') THEN
                                          tcg.pay_units * tcg.multiplier / 100
                                        ELSE
                                          0.00
                                      END)
                              END AS OT_based_on_hrs,
                              --SUM(tcg.pay_units) AS actual_hours,
                              CASE
                                WHEN tcg.is_taxable = 1 THEN
                                  COUNT(DISTINCT tcg.work_start_date)
                                ELSE
                                  0
                              END AS num_days,
                              CASE
                                WHEN tch.rate_units = 'D' THEN
                                  tch.pay_rate
                                ELSE
                                  0
                              END AS tch_daily_rate,
                              SUM(CASE
                                    WHEN (tch.guarantee_hours > 0)
                                         AND (tcg.pay_type_code = 'REG') THEN
                                      tcg.pay_amount
                                    WHEN (tcg.multiplier = min_mult_on_day)
                                         AND (tcg.pay_type_code = 'REG'
                                               OR tcg.pay_type_code = 'OREG') THEN
                                      tcg.pay_amount
                                    ELSE
                                      0.00
                                  END) AS daily_rate,
                              SUM(CASE
                                    WHEN (tcg.multiplier != min_mult_on_day
                                          AND (tcg.multiplier = 150
                                                OR (cl.ignore_premium_ot = 2
                                                    AND tcg.multiplier >= 150
                                                    AND tcg.multiplier < 200))
                                          AND (tcg.pay_type_code = 'OREG'
                                                OR (tch.guarantee_hours = 0
                                                    AND tcg.pay_type_code = 'REG'))) THEN
                                      tcg.pay_units
                                    ELSE
                                      0.00
                                  END) AS ot150_hrs,
                              SUM(CASE
                                    WHEN (tcg.multiplier != min_mult_on_day
                                          AND (tcg.multiplier = 200
                                                OR (cl.ignore_premium_ot = 2
                                                    AND tcg.multiplier >= 200
                                                    AND tcg.multiplier < 250))
                                          AND (tcg.pay_type_code = 'OREG'
                                                OR (tch.guarantee_hours = 0
                                                    AND tcg.pay_type_code = 'REG'))) THEN
                                      tcg.pay_units
                                    ELSE
                                      0.00
                                  END) AS ot200_hrs,
                              SUM(CASE
                                    WHEN (tcg.multiplier != min_mult_on_day
                                          AND (cl.ignore_premium_ot != 2
                                               AND tcg.multiplier > 200)
                                          AND (tcg.pay_type_code = 'OREG'
                                                OR (tch.guarantee_hours = 0
                                                    AND tcg.pay_type_code = 'REG'))) THEN
                                      ROUND(tcg.pay_units * tcg.multiplier / 300, 4)
                                    WHEN (tcg.multiplier != min_mult_on_day
                                          AND (cl.ignore_premium_ot = 2
                                               AND tcg.multiplier = 300
                                               AND tcg.multiplier < 400)
                                          AND (tcg.pay_type_code = 'OREG')) THEN
                                      tcg.pay_units
                                    ELSE
                                      0.00
                                  END) AS ot300_hrs,
                              SUM(CASE
                                    WHEN tcg.pay_type_code = 'OREG'
                                         AND cl.ignore_premium_ot = 2
                                         AND tcg.multiplier >= 150
                                         AND tcg.multiplier < 200 THEN
                                      tcg.pay_amount
                                    ELSE
                                      0.00
                                  END) AS dga_ot150_gross,
                              SUM(CASE
                                    WHEN tcg.pay_type_code = 'OREG'
                                         AND cl.ignore_premium_ot = 2
                                         AND tcg.multiplier >= 200
                                         AND tcg.multiplier < 250 THEN
                                      tcg.pay_amount
                                    ELSE
                                      0.00
                                  END) AS dga_ot200_gross,
                              SUM(CASE
                                    WHEN tcg.pay_type_code = 'OREG'
                                         AND cl.ignore_premium_ot = 2
                                         AND tcg.multiplier >= 300
                                         AND tcg.multiplier < 400 THEN
                                      tcg.pay_amount
                                    ELSE
                                      0.00
                                  END) AS dga_ot300_gross,
                              SUM(CASE
                                    WHEN tcg.is_taxable = 1
                                         AND tcg.pay_type_code = 'OREG'
                                         AND cl.ignore_premium_ot = 2
                                         AND ((tcg.multiplier > 100
                                               AND tcg.multiplier < 150)
                                               OR (tcg.multiplier >= 250
                                                   AND tcg.multiplier < 300)) THEN
                                      tcg.pay_amount
                                    WHEN tcg.is_taxable = 1
                                         AND ((tcg.pay_type_code != 'REG'
                                               AND tcg.pay_type_code != 'OREG')
                                               OR (cl.ignore_premium_ot = 2
                                                   AND tcg.multiplier > 300)) THEN
                                      tcg.pay_amount
                                    ELSE
                                      0.00
                                  END) AS Misc_tax,
                              SUM(CASE
                                    WHEN tcg.is_taxable = 0 THEN
                                      tcg.pay_amount
                                    ELSE
                                      0.00
                                  END) AS Misc_non_tax,
                              unionLocal.union_id union_id
              --MAX(schOcc.description) occ_description,
              --MAX(CONVERT(INT, tch.is_pay_premium_ot)) pay_premium_ot,
              --MAX(tch.ot_premium_based_on) ot_premium_based_on,
              --MIN(min_mult_on_day) min_multi_on_day,
              --MAX(tch.guarantee_hours) guarantee_hours,
              --MAX(tch.rate_units) rate_units,
              --MAX(tcType.timecard_type) timecard_type,
              --MAX(tch.total_gross)
              --+ MAX(tch.total_expenses) AS totalGross,
              --'G' AS pay_type
              FROM            Capspay.Tc_Timecard_Header tch
              INNER JOIN      Capspay.Ax_Union_Local unionLocal ON unionLocal.union_local_id = tch.union_local_id
                                                                   AND unionLocal.is_deleted = 0
              INNER JOIN      #tmp_gross_lines tcg ON tch.timecard_header_id = tcg.timecard_header_id
                                                      AND SUBSTRING(tcg.pay_type_code, 1, 2) != 'FR'
                                                      AND tcg.is_deleted = 0
              LEFT OUTER JOIN Capspay.Tc_Timecard_Day td ON tch.timecard_header_id = td.timecard_header_id
                                                            AND td.timecard_day_id = tcg.timecard_day_id
                                                            AND 0 = td.is_deleted
              INNER JOIN      Capspay.Em_Project_Employee pe ON tch.project_employee_id = pe.project_employee_id
                                                                AND 0 = pe.is_deleted
              INNER JOIN      Capspay.Cl_Project pr ON pe.project_id = pr.project_id
                                                       AND 0 = pr.is_deleted
              INNER JOIN      Capspay.Cl_Client cl ON cl.client_id = pr.client_id
                                                      AND 0 = cl.is_deleted
              INNER JOIN      Capspay.Em_Employee ee ON pe.employee_id = ee.employee_id
                                                        AND 0 = ee.is_deleted
              INNER JOIN      Capspay.Em_Occupation eo ON tcg.occupation_id = eo.occupation_id
                                                          AND 0 = eo.is_deleted
              LEFT OUTER JOIN (SELECT     tch1.timecard_header_id timecard_header_id,
                                          MAX(tcg1.work_start_date) work_start_date,
                                          MIN(tcg1.multiplier) AS min_mult_on_day,
                                          tcg1.is_expense
                               FROM       Capspay.Tc_Timecard_Header tch1
                               INNER JOIN Capspay.Tc_Timecard_Day td1 ON tch1.timecard_header_id = td1.timecard_header_id
                                                                         AND 0 = td1.is_deleted
                               INNER JOIN #tmp_gross_lines tcg1 ON tch1.timecard_header_id = tcg1.timecard_header_id
                                                                   AND td1.timecard_day_id = tcg1.timecard_day_id
                                                                   AND SUBSTRING(tcg1.pay_type_code, 1, 2) != 'FR'
                                                                   AND (tcg1.pay_type_code = 'REG'
                                                                         OR tcg1.pay_type_code = 'OREG')
                                                                   AND tcg1.is_deleted = 0
                               WHERE      tch1.batch_id = @Batchid
                                          AND tch1.is_deleted = 0
                               GROUP      BY
                                tch1.timecard_header_id,
                                td1.timecard_day_id,
                                tcg1.is_expense) md ON md.timecard_header_id = tch.timecard_header_id
                                                       AND md.work_start_date = tcg.work_start_date
                                                       AND md.is_expense = tcg.is_expense
              WHERE           tch.batch_id = @Batchid
                              AND tch.is_deleted = 0
              GROUP           BY
               concat((isnull(concat(ee.last_name, ', '), '')), isnull(ee.first_name, '')),-- EmployeeName,
               cl.ignore_premium_ot,
               tch.start_of_week,
               tch.timecard_header_id,
               tch.is_pay_premium_ot,
               tch.guarantee_hours,
               tch.ot_premium_based_on,
               tch.rate_units,
               tch.pay_rate,
               unionLocal.union_id,
               tcg.tk1_val,
               min_mult_on_day,
               tcg.work_start_date,
               tcg.is_taxable) pz
      GROUP  BY
        employeename,
        start_of_week,
        timecard_header_id,
        aicp_code,
        CASE
          WHEN union_id = 'DGA'
               AND daily_rate > 0
               AND tch_daily_rate > 0 THEN
            ROUND(ot_based_on_hrs * daily_rate / tch_daily_rate, 0)
          ELSE
            ROUND(ot_based_on_hrs, 2)
        END,-- otBasedOnHrs,
        daily_rate
      HAVING
        -- (numDays + dailyRate + ot150Hrs + ot200Hrs + ot300Hrs + miscTax + miscNonTax) > 0
        SUM(num_days) + daily_rate
        + ROUND(SUM(ot150_hrs), 4)
        + ROUND(SUM(ot200_hrs), 4)
        + ROUND(SUM(ot300_hrs), 4)
        + ROUND(SUM(misc_tax), 2)
        + ROUND(SUM(misc_non_tax), 2) > 0
      ORDER  BY
        employeename,
        timecard_header_id,
        start_of_week,
        aicp_code,
        SUM(num_days) DESC;
  END

Go 
