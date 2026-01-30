SET QUOTED_IDENTIFIER ON

GO

SET ANSI_NULLS ON

GO

CREATE PROCEDURE [CapsPay].[usp_pc_point_zero] (@P_Batch_Id INT)
AS
  BEGIN
	  --DECLARE @P_Batch_Id INT = 1773825 --1773449
      --
      -- EXEC capspay.usp_pc_point_zero 1773825 --1773449;
      -- 
      SET TRANSACTION Isolation Level READ Uncommitted;

      DECLARE @Batchid INT;

      SET @Batchid = COALESCE(@P_Batch_Id, 0);

      IF @Batchid = 0
		RETURN;

	  IF NOT EXISTS (SELECT 1
	  FROM CapsPay.Pa_Batch pb
	  WHERE  pb.Batch_Id =@Batchid
	  AND pb.Is_Deleted =0)
        RETURN;

	  DROP TABLE IF EXISTS #tmp_gross_lines
      SELECT *
      INTO   #tmp_gross_lines
      FROM   (SELECT tch.Timecard_Header_Id,
                     tcg.Work_Start_Date,
                     tcg.Work_End_Date,
                     tcg.Location_Id,
                     tcg.Geocode,
                     tcg.Actual_Work_Hours,
                     tcg.G_Hours AS pay_units,
                     tcg.G_Gross AS pay_amount,
                     tcg.Is_Taxable,
                     tcg.is_pensionable AS is_fringeable,
                     tcg.hourly_scale_rate,
                     tcg.benefit_hourly_scale_rate,
                     tcg.scale,
                     tcg.is_vacationable AS is_vacation,
                     tcg.is_holidayable AS is_holiday,
                     tcg.Is_Feesable AS is_feesable,
                     tcg.Is_Expense AS is_expense,
                     tcg.Schedule_Occupation_Id,
                     tcg.Project_Location_Id,
                     tcg.Project_Employee_Id,
                     tcg.is_supplemental_pay,
                     tcg.Contract_Id,
                     tcg.Union_Local_Id,
                     tcg.tk1_val AS tk1_val,
                     tcg.G_Mult AS multiplier,
                     tcg.pay_type_code AS Pay_Type_Code,
                     tcg.Timecard_Day_Id,
                     tcg.Occupation_Id
              FROM   Capspay.Tc_Timecard_Header tch
                     INNER JOIN CapsPay.vw_tc_timecard_gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                                 AND tcg.is_deleted = 0
                     INNER JOIN Capspay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                                       AND pb.is_deleted = 0
              WHERE  tch.is_deleted = 0
                     AND pb.Batch_Id = @Batchid
              --Expenses
              UNION ALL
              SELECT tch.Timecard_Header_Id,
                     tce.expense_date AS Work_start_Date,
                     tce.expense_date AS Work_End_Date,
                     tce.Location_Id,
                     cpl.Geocode,
                     0 AS actual_work_hours,
                     tce.Expense_Quantity AS pay_units,
                     tce.Expense_Amount AS pay_amount,
                     tce.Is_Taxable,
                     tce.Is_Fringeable AS is_fringeable,
                     0 AS hourly_scale_rate,
                     0 AS benefit_hourly_scale_rate,
                     tce.scale,
                     tce.is_vacation AS is_vacation,
                     tce.Is_Holiday AS is_holiday,
                     tce.Is_Feesable AS is_feesable,
                     tce.Is_Expense AS is_expense,
                     tce.Schedule_Occupation_Id,
                     tce.Project_Location_Id,
                     tch.Project_Employee_Id,
                     tce.is_supplemental_pay,
                     tch.Contract_Id,
                     tch.Union_Local_Id,
                     tce.tk1_val AS tk1_val,
                     100 AS multiplier,
                     exp_def.expense_code AS Pay_Type_Code,
                     NULL AS Timecard_Day_Id,
                     tch.Occupation_Id
              FROM   Capspay.Tc_Timecard_Header tch
                     INNER JOIN CapsPay.vw_tc_expense tce ON tce.timecard_header_id = tch.timecard_header_id
                                                          AND tce.is_deleted = 0
                     INNER JOIN Capspay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                                       AND pb.is_deleted = 0
                     INNER JOIN CapsPay.Cl_Project_Location cpl ON cpl.Project_Location_Id = isnull(tce.Project_Location_Id, tch.project_location_id)
                                                                   AND cpl.Is_Deleted = 0
                     INNER JOIN Capspay.As_Expense_Definition exp_def (NOLOCK) ON exp_def.expense_definition_id = tce.expense_definition_id
                                                                                  AND exp_def.is_deleted = 0
              WHERE  tch.is_deleted = 0
                     AND tch.timecard_type_id != 5
                     AND pb.Batch_Id = @Batchid
              --Other Pay
              UNION ALL
              SELECT tch.Timecard_Header_Id,
                     tco.Other_Pay_Date AS work_start_date,
                     tco.Other_Pay_Date AS Work_End_Date,
                     tch.Location_Id,
                     cpl.Geocode,
                     0 AS Actual_Work_Hours,
                     tco.other_pay_quantity AS pay_units,
                     tco.other_pay_total_gross AS pay_amount,
                     tco.Is_Taxable,
                     tco.Is_Fringeable AS is_fringeable,
                     tco.Is_Feesable AS is_feesable,
                     tco.Is_Expense AS is_expense,
                     0 AS hourly_scale_rate,
                     0 AS benefit_hourly_scale_rate,
                     tco.scale,
                     tco.Is_Vacation AS is_vacation,
                     tco.Is_Holiday AS is_holiday,
                     tco.Schedule_Occupation_Id,
                     tch.Project_Location_Id,
                     tch.Project_Employee_Id,
                     tco.is_supplemental_pay,
                     tch.Contract_Id,
                     tch.Union_Local_Id,
                     tco.tk1_val,
                     100 AS multiplier,
                     other_pay_def.other_pay_code AS Pay_Type_Code,
                     NULL AS Timecard_Day_Id,
                     tch.Occupation_Id
              FROM   Capspay.Tc_Timecard_Header tch
                     INNER JOIN CapsPay.vw_Tc_Other_Pay tco ON tco.timecard_header_id = tch.timecard_header_id
                                                            AND tco.is_deleted = 0
                     INNER JOIN Capspay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                                       AND pb.is_deleted = 0
                     INNER JOIN CapsPay.Cl_Project_Location cpl ON cpl.Project_Location_Id = tch.Project_Location_Id
                                                                   AND cpl.Is_Deleted = 0
                     INNER JOIN Capspay.As_Other_Pay_Definition other_pay_def (NOLOCK) ON other_pay_def.other_pay_definition_id = tco.other_pay_definition_id
                                                                                          AND other_pay_def.is_deleted = 0
              WHERE  tch.is_deleted = 0
                     AND tch.timecard_type_id != 5
                     AND pb.Batch_Id = @Batchid) a;

	/*
	--testing
	select '#tmp_gross_lines', * from #tmp_gross_lines where Timecard_Header_Id = 11738038 order by multiplier --and Pay_Type_Code in ('REG', 'OREG') 

	SELECT 'test2',
			cl.ignore_premium_ot,
			min_mult_on_day,
			Concat(( Isnull(Concat(ee.last_name, ', '), '') ), Isnull(ee.first_name, '')) AS EmployeeName,
			tch.is_pay_premium_ot,
			tch.timecard_header_id,
			tch.guarantee_hours,
                     tch.start_of_week,
					  tcg.tk1_val AS AICP_Code,
					  unionLocal.union_id,
					 tcg.is_taxable,
					 tcg.pay_units,
					 tcg.pay_type_code,
					 tcg.multiplier,
					 tcg.pay_amount,
                     CASE
                       WHEN unionLocal.union_id = 'DGA' THEN 12
                       WHEN cl.ignore_premium_ot = 2
                            AND tch.is_pay_premium_ot = 1 THEN tch.guarantee_hours
                       WHEN tch.is_pay_premium_ot = 1 THEN COALESCE(td.ot_premium_based_on, tch.ot_premium_based_on) * min_mult_on_day / 100
                       ELSE CASE
                                  WHEN ( isnull(tch.guarantee_hours,0) > 0 )
                                       AND ( tcg.pay_type_code = 'REG' ) THEN tcg.pay_units * tcg.multiplier / 100
                                  WHEN ( tcg.multiplier = min_mult_on_day )
                                       AND ( tcg.pay_type_code = 'REG'
                                              OR tcg.pay_type_code = 'OREG' ) THEN tcg.pay_units * tcg.multiplier / 100
                                  ELSE 0.00
                                END
                     END AS OT_based_on_hrs,
                     --SUM(tcg.pay_units) AS actual_hours,
                     CASE
						WHEN tcg.is_taxable = 1 THEN 1 --Count(DISTINCT tcg.work_start_date)
						ELSE 0
                     END AS num_days,
                     CASE
                       WHEN tch.rate_units = 'D' THEN tch.pay_rate
                       ELSE 0
                     END AS tch_daily_rate,
                     CASE
                           WHEN ( isnull(tch.guarantee_hours,0) > 0 )
                                AND ( tcg.pay_type_code = 'REG' ) THEN tcg.pay_amount
                           WHEN ( tcg.multiplier = min_mult_on_day )
                                AND ( tcg.pay_type_code = 'REG'
                                       OR tcg.pay_type_code = 'OREG' ) THEN tcg.pay_amount
                           ELSE 0.00
                         END AS daily_rate,
                     CASE
						   WHEN (unionLocal.union_id = 'DGA'  --CPY-38
								AND tcg.multiplier > 150
                                AND tcg.multiplier < 200) THEN tcg.pay_units
                           WHEN ( unionLocal.union_id != 'DGA'  --CPY-38
								  AND (tcg.multiplier != min_mult_on_day
                                  AND ( tcg.multiplier = 150
                                         OR ( cl.ignore_premium_ot = 2
                                              AND tcg.multiplier >= 150
                                              AND tcg.multiplier < 200 ) )
                                  AND ( tcg.pay_type_code = 'OREG'
                                         OR ( isnull(tch.guarantee_hours,0) = 0
                                              AND tcg.pay_type_code = 'REG' ) ) ) ) THEN tcg.pay_units
                           ELSE 0.00
                         END AS ot150_hrs,
                     CASE
						   WHEN (unionLocal.union_id = 'DGA'  --CPY-38
								AND tcg.multiplier > 200
                                AND tcg.multiplier < 300
								AND tcg.multiplier != 262) THEN tcg.pay_units
                           WHEN ( unionLocal.union_id != 'DGA'  --CPY-38
								  AND (tcg.multiplier != min_mult_on_day
                                  AND ( tcg.multiplier = 200
                                         OR ( cl.ignore_premium_ot = 2
                                              AND tcg.multiplier >= 200
                                              AND tcg.multiplier < 250 ) )
                                  AND ( tcg.pay_type_code = 'OREG'
                                         OR ( isnull(tch.guarantee_hours,0) = 0
                                              AND tcg.pay_type_code = 'REG' ) ) ) ) THEN tcg.pay_units
                           ELSE 0.00
                         END AS ot200_hrs,
                     CASE
						   WHEN (unionLocal.union_id = 'DGA'  --CPY-38
								AND tcg.multiplier > 300
                                AND tcg.multiplier < 400) THEN tcg.pay_units
                           WHEN ( unionLocal.union_id != 'DGA'  --CPY-38
								  AND (tcg.multiplier != min_mult_on_day
                                  AND ( cl.ignore_premium_ot != 2
                                        AND tcg.multiplier > 200 )
                                  AND ( tcg.pay_type_code = 'OREG'
                                         OR ( isnull(tch.guarantee_hours,0) = 0
                                              AND tcg.pay_type_code = 'REG' ) ) ) ) THEN Round(tcg.pay_units * tcg.multiplier / 300, 4)
                           WHEN ( unionLocal.union_id != 'DGA'  --CPY-38
								  AND (tcg.multiplier != min_mult_on_day
                                  AND ( cl.ignore_premium_ot = 2
                                        AND tcg.multiplier = 300
                                        AND tcg.multiplier < 400 )
                                  AND ( tcg.pay_type_code IN ('REG', 'OREG') ) ) ) THEN tcg.pay_units  --CPY-38
                           ELSE 0.00
                         END AS ot300_hrs,
                     CASE
                           WHEN tcg.pay_type_code = 'OREG'
                                AND cl.ignore_premium_ot = 2
                                AND tcg.multiplier >= 150
                                AND tcg.multiplier < 200 THEN tcg.pay_amount
                           ELSE 0.00
                         END AS dga_ot150_gross,
                     CASE
                           WHEN tcg.pay_type_code = 'OREG'
                                AND cl.ignore_premium_ot = 2
                                AND tcg.multiplier >= 200
                                AND tcg.multiplier < 250 THEN tcg.pay_amount
                           ELSE 0.00
                         END AS dga_ot200_gross,
                     CASE
                           WHEN tcg.pay_type_code = 'OREG'
                                AND cl.ignore_premium_ot = 2
                                AND tcg.multiplier >= 300
                                AND tcg.multiplier < 400 THEN tcg.pay_amount
                           ELSE 0.00
                         END AS dga_ot300_gross,
                     CASE
						  --CPY-38: fix DGA multipliers
						   WHEN (tcg.is_taxable = 1
								AND unionLocal.union_id = 'DGA'
								AND (tcg.pay_type_code NOT IN ('REG', 'OREG')
										OR (tcg.pay_type_code IN ('REG', 'OREG')
												AND (tcg.multiplier = 200
														OR tcg.multiplier = 262
														OR tcg.multiplier = 300
														OR tcg.multiplier >= 400) ) ) ) THEN tcg.pay_amount
                           WHEN (tcg.is_taxable = 1
								AND unionLocal.union_id != 'DGA'  --CPY-38
                                AND tcg.pay_type_code in ('REG', 'OREG')  --cpy-38
                                AND cl.ignore_premium_ot = 2
                                AND ( ( tcg.multiplier > 100
                                        AND tcg.multiplier < 150 )
                                       OR ( tcg.multiplier > 150  
                                            AND tcg.multiplier < 200 ) 
									   OR ( tcg.multiplier > 200  
                                            AND tcg.multiplier < 300 )) ) THEN tcg.pay_amount
                           WHEN (tcg.is_taxable = 1
								AND unionLocal.union_id != 'DGA'  --CPY-38
                                AND ( ( tcg.pay_type_code != 'REG'
                                        AND tcg.pay_type_code != 'OREG' )
                                       OR ( cl.ignore_premium_ot = 2
                                            AND tcg.multiplier > 300 ) ) ) THEN tcg.pay_amount
                           ELSE 0.00
                         END AS Misc_tax,
                     CASE
                           WHEN tcg.is_taxable = 0 THEN tcg.pay_amount
                           ELSE 0.00
                         END AS Misc_non_tax,
                     unionLocal.union_id union_id
              FROM   Capspay.Tc_Timecard_Header tch
                     INNER JOIN Capspay.Ax_Union_Local unionLocal ON unionLocal.union_local_id = tch.union_local_id
                                                                     AND unionLocal.is_deleted = 0
                     INNER JOIN #tmp_gross_lines tcg ON tch.timecard_header_id = tcg.timecard_header_id
                                                        AND Substring(tcg.pay_type_code, 1, 2) != 'FR'
                     LEFT OUTER JOIN Capspay.Tc_Timecard_Day td ON tch.timecard_header_id = td.timecard_header_id
                                                                   AND td.timecard_day_id = tcg.timecard_day_id
                                                                   AND 0 = td.is_deleted
                     INNER JOIN Capspay.Em_Project_Employee pe ON tch.project_employee_id = pe.project_employee_id
                                                                  AND 0 = pe.is_deleted
                     INNER JOIN Capspay.Cl_Project pr ON pe.project_id = pr.project_id
                                                         AND 0 = pr.is_deleted
                     INNER JOIN Capspay.Cl_Client cl ON cl.client_id = pr.client_id
                                                        AND 0 = cl.is_deleted
                     INNER JOIN Capspay.Em_Employee ee ON pe.employee_id = ee.employee_id
                                                          AND 0 = ee.is_deleted
                     INNER JOIN Capspay.Em_Occupation eo ON tcg.occupation_id = eo.occupation_id
                                                            AND 0 = eo.is_deleted
                     LEFT OUTER JOIN (SELECT tch1.timecard_header_id timecard_header_id,
                                             Max(tcg1.work_start_date) work_start_date,
                                             Min(tcg1.multiplier) AS min_mult_on_day,
                                             tcg1.is_expense
                                      FROM   Capspay.Tc_Timecard_Header tch1
                                             INNER JOIN Capspay.Tc_Timecard_Day td1 ON tch1.timecard_header_id = td1.timecard_header_id
                                                                                       AND 0 = td1.is_deleted
                                             INNER JOIN #tmp_gross_lines tcg1 ON tch1.timecard_header_id = tcg1.timecard_header_id
                                                                                 AND td1.timecard_day_id = tcg1.timecard_day_id
                                                                                 AND Substring(tcg1.pay_type_code, 1, 2) != 'FR'
                                                                                 AND ( tcg1.pay_type_code = 'REG'
                                                                                        OR tcg1.pay_type_code = 'OREG' )
                                      WHERE  tch1.batch_id = @Batchid
                                             AND tch1.is_deleted = 0
                                      GROUP  BY tch1.timecard_header_id,
                                                td1.timecard_day_id,
                                                tcg1.is_expense) md ON md.timecard_header_id = tch.timecard_header_id
                                                                       AND md.work_start_date = tcg.work_start_date
                                                                       AND md.is_expense = tcg.is_expense
              WHERE  tch.batch_id = @Batchid
                     AND tch.is_deleted = 0
					 and Concat(( Isnull(Concat(ee.last_name, ', '), '') ), Isnull(ee.first_name, '')) = 'dsdslcl, xjosuvs'
			  ORDER BY multiplier
	*/	

      SELECT aicp_code AS aicpCode,
             employeename AS employeeName,
             '' AS po,
             '' AS pAndW,
             CASE
               WHEN union_id = 'DGA'
                    AND daily_rate > 0
                    AND tch_daily_rate > 0 THEN Round(ot_based_on_hrs * daily_rate / tch_daily_rate, 0)
               ELSE Round(ot_based_on_hrs, 2)
             END AS otBasedOnHrs,
             Sum(CASE
				WHEN union_id = 'DGA'
                    AND daily_rate > 0
                    AND tch_daily_rate > 0 AND Round(ot_based_on_hrs * daily_rate / tch_daily_rate, 0) > 12 THEN 0 
				ELSE num_days END) AS numDays,  --CPY-38: DGA ONLY = WHEN OT BASED @ 1.5X OR 2X NO NEED TO SHOW DAYS
             CONVERT(DECIMAL(20, 2), Round(daily_rate, 2)) AS dailyRate,
             CONVERT(DECIMAL(20, 4), Round(Sum(ot150_hrs), 4)) AS ot150Hrs,
             CONVERT(DECIMAL(20, 4), Round(Sum(ot200_hrs), 4)) AS ot200Hrs,
             CONVERT(DECIMAL(20, 4), Round(Sum(ot300_hrs), 4)) AS ot300Hrs,
             CONVERT(DECIMAL(20, 2), Round(Sum(misc_tax), 2)) AS miscTax,
             CONVERT(DECIMAL(20, 2), Round(Sum(misc_non_tax), 2)) AS miscNonTax
      FROM   (SELECT tch.timecard_header_id,
                     tch.start_of_week,
                     tcg.tk1_val AS AICP_Code,
                     Concat(( Isnull(Concat(ee.last_name, ', '), '') ), Isnull(ee.first_name, '')) AS EmployeeName,
                     CASE
                       WHEN unionLocal.union_id = 'DGA' THEN 12
                       WHEN cl.ignore_premium_ot = 2
                            AND tch.is_pay_premium_ot = 1 THEN CASE
                           -- Adjust OT hours to maintain consistent hourly rate
                           WHEN tch.pay_rate > 0
                               THEN ISNULL(tch.guarantee_hours * Sum(CASE
                                                                         WHEN ( isnull(tch.guarantee_hours,0) > 0 )
                                                                             AND ( tcg.pay_type_code = 'REG' ) THEN tcg.pay_amount
                                                                         WHEN ( tcg.multiplier = min_mult_on_day )
                                                                             AND ( tcg.pay_type_code IN ('REG', 'OREG') ) THEN tcg.pay_amount
                                                                         ELSE 0.00
                               END) / CASE
                                          WHEN tch.rate_units = 'H' THEN
                                              NULLIF(tch.pay_rate * Sum(CASE
                                                                            WHEN ( isnull(tch.guarantee_hours,0) > 0 )
                                                                                AND ( tcg.pay_type_code = 'REG' ) THEN tcg.pay_units * tcg.multiplier / 100
                                                                            WHEN ( tcg.multiplier = min_mult_on_day )
                                                                                AND ( tcg.pay_type_code IN ('REG', 'OREG') ) THEN tcg.pay_units * tcg.multiplier / 100
                                                                            ELSE 0.00
                                                  END), 0)
                                          WHEN tch.rate_units = 'W' THEN
                                              NULLIF(tch.pay_rate / 5, 0)
                                          ELSE
                                              tch.pay_rate
                                               END
                               , 0)
                           ELSE tch.guarantee_hours
                           END
                       WHEN tch.is_pay_premium_ot = 1 THEN COALESCE(Max(td.ot_premium_based_on), tch.ot_premium_based_on) * min_mult_on_day / 100
                       ELSE Sum(CASE
                                  WHEN ( isnull(tch.guarantee_hours,0) > 0 )
                                       AND ( tcg.pay_type_code = 'REG' ) THEN tcg.pay_units * tcg.multiplier / 100
                                  WHEN ( tcg.multiplier = min_mult_on_day )
                                       AND ( tcg.pay_type_code = 'REG'
                                              OR tcg.pay_type_code = 'OREG' ) THEN tcg.pay_units * tcg.multiplier / 100
                                  ELSE 0.00
                                END)
                     END AS OT_based_on_hrs,
                     --SUM(tcg.pay_units) AS actual_hours,
                     CASE
						WHEN tcg.is_taxable = 1 THEN Count(DISTINCT tcg.work_start_date)
						ELSE 0
                     END AS num_days,
                     CASE
                       WHEN tch.rate_units = 'D' THEN tch.pay_rate
                       ELSE 0
                     END AS tch_daily_rate,
                     Sum(CASE
                           WHEN ( isnull(tch.guarantee_hours,0) > 0 )
                                AND ( tcg.pay_type_code = 'REG' ) THEN tcg.pay_amount
                           WHEN ( tcg.multiplier = min_mult_on_day )
                                AND ( tcg.pay_type_code = 'REG'
                                       OR tcg.pay_type_code = 'OREG' ) THEN tcg.pay_amount
                           ELSE 0.00
                         END) AS daily_rate,
                     Sum(CASE
						   WHEN (unionLocal.union_id = 'DGA'  --CPY-38
								AND tcg.multiplier > 150
                                AND tcg.multiplier < 200) THEN tcg.pay_units
                           WHEN ( unionLocal.union_id != 'DGA'  --CPY-38
								  AND (tcg.multiplier != min_mult_on_day
                                  AND ( tcg.multiplier = 150
                                         OR ( cl.ignore_premium_ot = 2
                                              AND tcg.multiplier >= 150
                                              AND tcg.multiplier < 200 ) )
                                  AND ( tcg.pay_type_code = 'OREG'
                                         OR ( isnull(tch.guarantee_hours,0) = 0
                                              AND tcg.pay_type_code = 'REG' ) ) ) ) THEN tcg.pay_units
                           ELSE 0.00
                         END) AS ot150_hrs,
                     Sum(CASE
						   WHEN (unionLocal.union_id = 'DGA'  --CPY-38
								AND tcg.multiplier > 200
                                AND tcg.multiplier < 300
								AND tcg.multiplier != 262
                                AND tcg.multiplier != 262.5
                               AND tcg.multiplier != 263) THEN tcg.pay_units
                           WHEN ( unionLocal.union_id != 'DGA'  --CPY-38
								  AND (tcg.multiplier != min_mult_on_day
                                  AND ( tcg.multiplier = 200
                                         OR ( cl.ignore_premium_ot = 2
                                              AND tcg.multiplier >= 200
                                              AND tcg.multiplier < 250 ) )
                                  AND ( tcg.pay_type_code = 'OREG'
                                         OR ( isnull(tch.guarantee_hours,0) = 0
                                              AND tcg.pay_type_code = 'REG' ) ) ) ) THEN tcg.pay_units
                           ELSE 0.00
                         END) AS ot200_hrs,
                     Sum(CASE
						   WHEN (unionLocal.union_id = 'DGA'  --CPY-38
								AND tcg.multiplier > 300
                                AND tcg.multiplier < 400) THEN tcg.pay_units
                           WHEN ( unionLocal.union_id != 'DGA'  --CPY-38
								  AND (tcg.multiplier != min_mult_on_day
                                  AND ( cl.ignore_premium_ot != 2
                                        AND tcg.multiplier > 200 )
                                  AND ( tcg.pay_type_code = 'OREG'
                                         OR ( isnull(tch.guarantee_hours,0) = 0
                                              AND tcg.pay_type_code = 'REG' ) ) ) ) THEN Round(tcg.pay_units * tcg.multiplier / 300, 4)
                           WHEN ( unionLocal.union_id != 'DGA'  --CPY-38
								  AND (tcg.multiplier != min_mult_on_day
                                  AND ( cl.ignore_premium_ot = 2
                                        AND tcg.multiplier = 300
                                        AND tcg.multiplier < 400 )
                                  AND ( tcg.pay_type_code IN ('REG', 'OREG') ) ) ) THEN tcg.pay_units  --CPY-38
                           ELSE 0.00
                         END) AS ot300_hrs,
                     Sum(CASE
                           WHEN tcg.pay_type_code = 'OREG'
                                AND cl.ignore_premium_ot = 2
                                AND tcg.multiplier >= 150
                                AND tcg.multiplier < 200 THEN tcg.pay_amount
                           ELSE 0.00
                         END) AS dga_ot150_gross,
                     Sum(CASE
                           WHEN tcg.pay_type_code = 'OREG'
                                AND cl.ignore_premium_ot = 2
                                AND tcg.multiplier >= 200
                                AND tcg.multiplier < 250 THEN tcg.pay_amount
                           ELSE 0.00
                         END) AS dga_ot200_gross,
                     Sum(CASE
                           WHEN tcg.pay_type_code = 'OREG'
                                AND cl.ignore_premium_ot = 2
                                AND tcg.multiplier >= 300
                                AND tcg.multiplier < 400 THEN tcg.pay_amount
                           ELSE 0.00
                         END) AS dga_ot300_gross,
                     Sum(CASE
						  --CPY-38: for DGA multipliers everything except for 1x, 1.75x, 2.33x, 3.5x should go to Misc Tax
						   WHEN (tcg.is_taxable = 1
								AND unionLocal.union_id = 'DGA'
								AND (tcg.pay_type_code NOT IN ('REG', 'OREG')
										OR (tcg.pay_type_code IN ('REG', 'OREG')
												AND (tcg.multiplier = 200
														OR tcg.multiplier = 262
                                                        OR tcg.multiplier = 262.5
                                                        OR tcg.multiplier = 263
														OR tcg.multiplier = 300
														OR tcg.multiplier >= 400) ) ) ) THEN tcg.pay_amount
						   --CPY-38: for non-DGA multipliers everything except for 1x, 1.5x, 2.0x, 3.0x should go to Misc Tax
                           WHEN (tcg.is_taxable = 1
								AND unionLocal.union_id != 'DGA'  --CPY-38
                                AND tcg.pay_type_code in ('REG', 'OREG')  --cpy-38
                                AND cl.ignore_premium_ot = 2
                                AND tcg.multiplier NOT IN (165, 175, 220, 233, 233.33, 330, 350)
                                AND ( ( tcg.multiplier > 100
                                        AND tcg.multiplier < 150 )
                                       OR ( tcg.multiplier > 150  
                                            AND tcg.multiplier < 200)
									   OR ( tcg.multiplier > 200  
                                            AND tcg.multiplier < 300 ) ) ) THEN tcg.pay_amount
                           WHEN (tcg.is_taxable = 1
								AND unionLocal.union_id != 'DGA'  --CPY-38
                                AND ( ( tcg.pay_type_code != 'REG'
                                        AND tcg.pay_type_code != 'OREG' )
                                       OR ( cl.ignore_premium_ot = 2
                                            AND tcg.multiplier > 300 ) ) ) THEN tcg.pay_amount
                           ELSE 0.00
                         END) AS Misc_tax,
                     Sum(CASE
                           WHEN tcg.is_taxable = 0 THEN tcg.pay_amount
                           ELSE 0.00
                         END) AS Misc_non_tax,
                     unionLocal.union_id union_id
              FROM   Capspay.Tc_Timecard_Header tch
                     INNER JOIN Capspay.Ax_Union_Local unionLocal ON unionLocal.union_local_id = tch.union_local_id
                                                                     AND unionLocal.is_deleted = 0
                     INNER JOIN #tmp_gross_lines tcg ON tch.timecard_header_id = tcg.timecard_header_id
                                                        AND Substring(tcg.pay_type_code, 1, 2) != 'FR'
                     LEFT OUTER JOIN Capspay.Tc_Timecard_Day td ON tch.timecard_header_id = td.timecard_header_id
                                                                   AND td.timecard_day_id = tcg.timecard_day_id
                                                                   AND 0 = td.is_deleted
                     INNER JOIN Capspay.Em_Project_Employee pe ON tch.project_employee_id = pe.project_employee_id
                                                                  AND 0 = pe.is_deleted
                     INNER JOIN Capspay.Cl_Project pr ON pe.project_id = pr.project_id
                                                         AND 0 = pr.is_deleted
                     INNER JOIN Capspay.Cl_Client cl ON cl.client_id = pr.client_id
                                                        AND 0 = cl.is_deleted
                     INNER JOIN Capspay.Em_Employee ee ON pe.employee_id = ee.employee_id
                                                          AND 0 = ee.is_deleted
                     INNER JOIN Capspay.Em_Occupation eo ON tcg.occupation_id = eo.occupation_id
                                                            AND 0 = eo.is_deleted
                     LEFT OUTER JOIN (SELECT tch1.timecard_header_id timecard_header_id,
                                             Max(tcg1.work_start_date) work_start_date,
                                             Min(tcg1.multiplier) AS min_mult_on_day,
                                             tcg1.is_expense
                                      FROM   Capspay.Tc_Timecard_Header tch1
                                             INNER JOIN Capspay.Tc_Timecard_Day td1 ON tch1.timecard_header_id = td1.timecard_header_id
                                                                                       AND 0 = td1.is_deleted
                                             INNER JOIN #tmp_gross_lines tcg1 ON tch1.timecard_header_id = tcg1.timecard_header_id
                                                                                 AND td1.timecard_day_id = tcg1.timecard_day_id
                                                                                 AND Substring(tcg1.pay_type_code, 1, 2) != 'FR'
                                                                                 AND ( tcg1.pay_type_code = 'REG'
                                                                                        OR tcg1.pay_type_code = 'OREG' )
                                      WHERE  tch1.batch_id = @Batchid
                                             AND tch1.is_deleted = 0
                                      GROUP  BY tch1.timecard_header_id,
                                                td1.timecard_day_id,
                                                tcg1.is_expense) md ON md.timecard_header_id = tch.timecard_header_id
                                                                       AND md.work_start_date = tcg.work_start_date
                                                                       AND md.is_expense = tcg.is_expense
              WHERE  tch.batch_id = @Batchid
                     AND tch.is_deleted = 0
              GROUP  BY Concat(( Isnull(Concat(ee.last_name, ', '), '') ), Isnull(ee.first_name, '')),-- EmployeeName,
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
      GROUP  BY employeename,
                start_of_week,
                timecard_header_id,
                aicp_code,
                CASE
                  WHEN union_id = 'DGA'
                       AND daily_rate > 0
                       AND tch_daily_rate > 0 THEN Round(ot_based_on_hrs * daily_rate / tch_daily_rate, 0)
                  ELSE Round(ot_based_on_hrs, 2)
                END,-- otBasedOnHrs,
                daily_rate
      HAVING
      -- (numDays + dailyRate + ot150Hrs + ot200Hrs + ot300Hrs + miscTax + miscNonTax) > 0
      Sum(num_days) + daily_rate
      + Round(Sum(ot150_hrs), 4)
      + Round(Sum(ot200_hrs), 4)
      + Round(Sum(ot300_hrs), 4)
      + Round(Sum(misc_tax), 2)
      + Round(Sum(misc_non_tax), 2) > 0
      ORDER  BY employeename,
                timecard_header_id,
                start_of_week,
                aicp_code,
                Sum(num_days) DESC;
  END 
