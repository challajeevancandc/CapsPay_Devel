SET QUOTED_IDENTIFIER ON
GO

SET ANSI_NULLS ON
GO

CREATE PROCEDURE Capspay.usp_hotbudget_export
(
  @P_Batch_Id BIGINT
 ,@P_Invoice_Group_Id BIGINT
 ,@P_Invoice_Number BIGINT
 ,@P_Rpt_Fmt VARCHAR(20),
  @P_User_Id INT
)
AS
  
BEGIN
	  
	  SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;


	  IF (@P_Batch_Id IS NULL AND (@P_Invoice_Number IS NOT NULL OR @P_Invoice_Group_Id IS NOT NULL))
	  BEGIN
	  
	  SELECT @P_Batch_Id = pb.Batch_Id
	  FROM CapsPay.Pa_Batch pb
	  INNER JOIN CapsPay.Pr_Invoice inv ON pb.Invoice_Id = inv.Invoice_Id AND inv.Is_Deleted = 0
	  INNER JOIN CapsPay.Pr_Invoice_Group ig ON inv.Invoice_Group_Id = ig.Invoice_Group_Id AND ig.Is_Deleted = 0
	  WHERE pb.Is_Deleted = 0
	  AND (@P_Invoice_Number IS NULL OR inv.Invoice_Num = @P_Invoice_Number)
	  AND (@P_Invoice_Group_Id IS NULL OR ig.Invoice_Group_Id = @P_Invoice_Group_Id)
	  
	  END


	  DECLARE @P_Eor_Id INT

	  SELECT @P_Eor_Id = cl.Eor_Id
	  FROM CapsPay.Pa_Batch pb
	  INNER JOIN CapsPay.Cl_Project proj ON pb.Project_Id = proj.Project_Id AND proj.Is_Deleted = 0
	  INNER JOIN CapsPay.Cl_Client cl ON proj.Client_Id = cl.Client_Id AND cl.Is_Deleted = 0
	  WHERE pb.Is_Deleted = 0
	  
	 

      DECLARE @Batchid BIGINT
	  
      SET @Batchid = COALESCE(@P_Batch_Id, 0)
	  
      IF @Batchid = 0
		RETURN;

	  IF NOT EXISTS (SELECT 1
	  FROM CapsPay.Pa_Batch pb
	  WHERE  pb.Batch_Id =@Batchid
	  AND pb.Is_Deleted =0)
        RETURN;

		

	  DROP TABLE IF EXISTS #tresult_fringes

	  CREATE TABLE #tresult_fringes
        (
		   idtimecard_header         BIGINT,
           caggregate            VARCHAR(100),
           batch_number          VARCHAR(4096),
           invoice_number        VARCHAR(255),
           client_name           VARCHAR(100),
           tk1_name              VARCHAR(20),
           tk2_name              VARCHAR(20),
           tk3_name              VARCHAR(20),
           tk4_name              VARCHAR(20),
           tk5_name              VARCHAR(20),
           tk6_name              VARCHAR(20),
           tk7_name              VARCHAR(20),
           tk8_name              VARCHAR(20),
           tk9_name              VARCHAR(20),
           tk10_name             VARCHAR(20),
           project_name          VARCHAR(4000),
           job_number            VARCHAR(255),
           invoice_date          DATE,
		   min_invoice_work_date DATE,
           max_invoice_work_date DATE,
           work_date_first       DATE,
           work_date_last        DATE,
           cost_code             VARCHAR(500),
           tk1_val               VARCHAR(20),
           tk2_val               VARCHAR(20),
           tk3_val               VARCHAR(20),
           tk4_val               VARCHAR(20),
           tk5_val               VARCHAR(20),
           tk6_val               VARCHAR(20),
           tk7_val               VARCHAR(20),
           tk8_val               VARCHAR(20),
           tk9_val               VARCHAR(20),
           tk10_val              VARCHAR(20),
           occupation            VARCHAR(250),
           union_name            VARCHAR(100),
           is_corp               SMALLINT,
           ideor_employee        BIGINT,
           employee_name         VARCHAR(100),
           social_security       VARCHAR(15),
           regular_unit          DECIMAL(18, 2) DEFAULT 0,
           regular_amount        DECIMAL(18, 2) DEFAULT 0,
           overtime_unit         DECIMAL(18, 2) DEFAULT 0,
           overtime_amount       DECIMAL(18, 2) DEFAULT 0,
           other_unit            DECIMAL(18, 2) DEFAULT 0,
           other_amount          DECIMAL(18, 2) DEFAULT 0,
           reimbursable_unit     DECIMAL(18, 2) DEFAULT 0,
           reimbursable_amount   DECIMAL(18, 2) DEFAULT 0,
           fica                  DECIMAL(18, 2) DEFAULT 0,
           medicare              DECIMAL(18, 2) DEFAULT 0,
           fui                   DECIMAL(18, 2) DEFAULT 0,
           sui                   DECIMAL(18, 2) DEFAULT 0,
           wc                    DECIMAL(18, 2) DEFAULT 0,
           other                 DECIMAL(18, 2) DEFAULT 0,
           phw                   DECIMAL(18, 2) DEFAULT 0,
           vacation              DECIMAL(18, 2) DEFAULT 0,
           vacation_paid         DECIMAL(18, 2) DEFAULT 0,
           holiday               DECIMAL(18, 2) DEFAULT 0,
           holiday_paid          DECIMAL(18, 2) DEFAULT 0,
           is_holiday_accrued    SMALLINT DEFAULT 0,
           other2                DECIMAL(18, 2) DEFAULT 0,
           handling_fee          DECIMAL(18, 2) DEFAULT 0,
           totalwageshours       DECIMAL(18, 2) DEFAULT 0,
           totalwagesdollars     DECIMAL(18, 2) DEFAULT 0,
           totalwageshours2      DECIMAL(18, 2) DEFAULT 0,
           totalwagesdollars2    DECIMAL(18, 2) DEFAULT 0,
           fringetotal           DECIMAL(18, 2) DEFAULT 0,
           fringetotal2          DECIMAL(18, 2) DEFAULT 0,
           linetotal             DECIMAL(18, 2) DEFAULT 0,
           eff_rate_numerator    FLOAT DEFAULT 0,
           eff_rate_denominator  FLOAT DEFAULT 0,
           lbilldedu             SMALLINT,
           ccattype              VARCHAR(10),
           ccatdesc              VARCHAR(60),
           cpono                 VARCHAR(20),
           ccustprdno            VARCHAR(20),
           cprddesc              VARCHAR(60),
           ccostdesc             VARCHAR(250),
           cempyco               VARCHAR(60),
           cfedid                VARCHAR(11),
           logo_path             VARCHAR(200),
           eor_name              VARCHAR(50),
           user_name             VARCHAR(50),
           process_center_name   VARCHAR(50),
           pc_addr_line_1        VARCHAR(50),
           pc_addr_line_2        VARCHAR(50),
           pc_addr_city          VARCHAR(50),
           pc_addr_state         VARCHAR(50),
           pc_addr_zip           VARCHAR(50),
           pc_country            VARCHAR(50),
           pc_phone              VARCHAR(50)
        )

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
                     INNER JOIN CapsPay.Cl_Project_Location cpl ON cpl.Project_Location_Id = tce.Project_Location_Id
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

	  DROP TABLE IF EXISTS #pointzerodata

      SELECT pz.Timecard_Header_Id,
			 aicp_code AS aicpCode,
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
             CONVERT(DECIMAL(20, 2), Round(Sum(misc_non_tax), 2)) AS miscNonTax,
			 cost_group_id,
			 Eor_Id
	  INTO #pointzerodata
      FROM   (SELECT tch.timecard_header_id,
                     tch.start_of_week,
                     tcg.tk1_val AS AICP_Code,
                     CONCAT(( ISNULL(CONCAT(ee.last_name, ', '), '') ), ISNULL(ee.first_name, '')) AS EmployeeName,
                     CASE
                       WHEN unionLocal.union_id = 'DGA' THEN 12
                       WHEN cl.ignore_premium_ot = 2
                            AND tch.is_pay_premium_ot = 1 THEN tch.guarantee_hours
                       WHEN tch.is_pay_premium_ot = 1 THEN COALESCE(MAX(td.ot_premium_based_on), tch.ot_premium_based_on) * min_mult_on_day / 100
                       ELSE SUM(CASE
                                  WHEN ( ISNULL(tch.guarantee_hours,0) > 0 )
                                       AND ( tcg.pay_type_code = 'REG' ) THEN tcg.pay_units * tcg.multiplier / 100
                                  WHEN ( tcg.multiplier = min_mult_on_day )
                                       AND ( tcg.pay_type_code = 'REG'
                                              OR tcg.pay_type_code = 'OREG' ) THEN tcg.pay_units * tcg.multiplier / 100
                                  ELSE 0.00
                                END)
                     END AS OT_based_on_hrs,
                     --SUM(tcg.pay_units) AS actual_hours,
                     CASE
						WHEN tcg.is_taxable = 1 THEN COUNT(DISTINCT tcg.work_start_date)
						ELSE 0
                     END AS num_days,
                     CASE
                       WHEN tch.rate_units = 'D' THEN tch.pay_rate
                       ELSE 0
                     END AS tch_daily_rate,
                     SUM(CASE
                           WHEN ( ISNULL(tch.guarantee_hours,0) > 0 )
                                AND ( tcg.pay_type_code = 'REG' ) THEN tcg.pay_amount
                           WHEN ( tcg.multiplier = min_mult_on_day )
                                AND ( tcg.pay_type_code = 'REG'
                                       OR tcg.pay_type_code = 'OREG' ) THEN tcg.pay_amount
                           ELSE 0.00
                         END) AS daily_rate,
                     SUM(CASE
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
                                         OR ( ISNULL(tch.guarantee_hours,0) = 0
                                              AND tcg.pay_type_code = 'REG' ) ) ) ) THEN tcg.pay_units
                           ELSE 0.00
                         END) AS ot150_hrs,
                     SUM(CASE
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
                                         OR ( ISNULL(tch.guarantee_hours,0) = 0
                                              AND tcg.pay_type_code = 'REG' ) ) ) ) THEN tcg.pay_units
                           ELSE 0.00
                         END) AS ot200_hrs,
                     SUM(CASE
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
														OR tcg.multiplier = 300
														OR tcg.multiplier >= 400) ) ) ) THEN tcg.pay_amount
						   --CPY-38: for non-DGA multipliers everything except for 1x, 1.5x, 2.0x, 3.0x should go to Misc Tax
                           WHEN (tcg.is_taxable = 1
								AND unionLocal.union_id != 'DGA'  --CPY-38
                                AND tcg.pay_type_code in ('REG', 'OREG')  --cpy-38
                                AND cl.ignore_premium_ot = 2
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
                     unionLocal.union_id union_id,
					 COALESCE(pr.cost_group_id, cl.cost_group_id) AS cost_group_id,
					 cl.Eor_Id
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
                        tcg.is_taxable,
						COALESCE(pr.cost_group_id, cl.cost_group_id),
						cl.Eor_Id) pz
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
                daily_rate,
				cost_group_id,
				Eor_Id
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

	  ALTER TABLE #pointzerodata
	  ADD cost_code_desc VARCHAR(250)
	
	  UPDATE p
      SET p.cost_code_desc = cgd.Description
      FROM #pointzerodata p
      INNER JOIN Capspay.Cc_Cost_Group cg ON p.cost_group_id = cg.cost_group_id 
	    							      AND p.Eor_Id = cg.eor_id
	    								  AND cg.is_deleted = 0
      INNER JOIN Capspay.Cc_Cost_Group_Detail cgd ON cgd.cost_group_id = cg.cost_group_id
                                                 AND cgd.is_deleted = 0
      INNER JOIN Capspay.Cc_Cost_Code cc ON cc.cost_code_id = cgd.cost_code_id
                                         AND cc.eor_id = cg.eor_id
                                         AND cc.is_deleted = 0
                                         AND isnull((cc.tk1_val), '') = p.aicpCode
                                         AND cc.acct_type = cg.acct_type
      INNER JOIN Capspay.Cc_Cat_Type ct ON ct.cat_type_id = cgd.cat_type_id
                                        AND ct.eor_id = cg.eor_id
                                        AND ct.is_deleted = 0

	  --SELECT * FROM #pointzerodata

	  INSERT INTO #tresult_fringes
	  EXEC Capspay.usp_hotbudget_fringes 
      null, --@P_Office_Id        INT,
      null, --@P_Client_Id        VARCHAR(MAX),
      null, --@P_Project_Id       VARCHAR(MAX),
      @P_Invoice_Group_Id, --@P_Invoice_Group_Id_From INT,
      @P_Invoice_Group_Id, --@P_Invoice_Group_Id_To   INT,
      @P_Invoice_Number, --@P_Invoice_Number_From   BIGINT,
      @P_Invoice_Number, --@P_Invoice_Number_To     BIGINT,
      null, --@P_Client_Prod_Job_Num_Id VARCHAR(MAX),
      @P_Batch_Id, --@P_Batch_Id_From         INT,
      @P_Batch_Id, --@P_Batch_Id_To           INT,
      null, --@P_Work_State_From       VARCHAR(20),
      null, --@P_Resident_State        VARCHAR(20),
      null, --@P_Invoice_Date_From     DATE,
      null, --@P_Invoice_Date_To       DATE,
      null, --@P_Work_Date_From        DATE,
      null, --@P_Work_Date_To          DATE,
      null, --@P_Aggregate_By          VARCHAR(50),
      null, --@P_Print_Params          VARCHAR(1),
      @P_Eor_Id, --@P_Eor_Id                TINYINT,
      null, --@P_User_Id               INT,
      null, --@P_Report_Id             TINYINT,
      null, --@P_Is_Gtn_Process          BIT,
      null --@P_Is_Gtn				 BIT

	  
	  --FINAL RESULT
	  DROP TABLE IF EXISTS #final_result
	  
	  SELECT DISTINCT p.aicpCode,
					  p.employeeName,
					  p.po,
					  p.pAndW,
					  p.otBasedOnHrs,
					  p.numDays,
					  p.dailyRate,
					  p.ot150Hrs,
					  p.ot200Hrs,
					  p.ot300Hrs,
					  p.miscTax,
					  p.miscNonTax,
					  ISNULL(p.cost_code_desc, '') AS lineCodeDescription,
					  ISNULL(f.fringetotal,0.00) AS fringe1Total,
					  '' AS fringe2Total,
		              CASE WHEN f.eff_rate_denominator != 0 
						   THEN CONVERT(DECIMAL(20,2), (f.eff_rate_numerator/f.eff_rate_denominator)*100 )
						   ELSE 0.00
		              END AS fringe1Percentage,
					  '' AS fringe2Percentage
	   INTO #final_result
	   FROM #pointzerodata p
	   LEFT JOIN #tresult_fringes f ON p.Timecard_Header_Id = f.idtimecard_header
									   AND LTRIM(RTRIM(p.employeeName)) = LTRIM(RTRIM(f.employee_name)) 
									   AND ISNULL(p.aicpCode,'') = ISNULL(f.tk1_val,'')


		IF @P_Rpt_Fmt = 'CSV'
		BEGIN
		SELECT CONCAT(
                     'aicpCode', ',', 'employeeName', ',', 'po',',',
                     'pAndW',',','otBasedOnHrs',',','numDays',',',
                     'dailyRate',',','ot150Hrs',',','ot200Hrs' ,',','ot300Hrs',',',
                     'miscTax',',','miscNonTax',',','lineCodeDescription',',',
                     'fringe1Total',',','fringe2Total',',','fringe1Percentage',',',
                     'fringe2Percentage'
                     )
       UNION ALL
       SELECT CONCAT(
                    aicpCode,',', employeeName,',', po, ',',pAndW,',', otBasedOnHrs,',', numDays,',',
                    dailyRate, ',',ot150Hrs,',', ot200Hrs, ',',ot300Hrs,',', miscTax,',', miscNonTax,',',
                    lineCodeDescription,',', fringe1Total, ',',fringe2Total,',', fringe1Percentage,',',
                    fringe2Percentage
                    )
       FROM #final_result;
	   END
	   ELSE
	   BEGIN
	   SELECT *
	   FROM #final_result
	   END

	
  END 