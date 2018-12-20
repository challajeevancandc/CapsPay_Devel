SET QUOTED_IDENTIFIER ON
SET ANSI_NULLS ON

GO
CREATE PROCEDURE [CapsPay].[usp_sick_time_calculations] @P_Invoice_Group_Ids VARCHAR(MAX),
                                                        @P_Rerun_Start_Date  VARCHAR(100),
                                                        @P_Rerun_End_Date    VARCHAR(100)
AS
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

  BEGIN
  
      IF OBJECT_ID('tempdb..#tmp_cesrle') IS NOT NULL
        DROP TABLE #tmp_cesrle;

      -- Update Rehire days gap from weekly data
      IF EXISTS (SELECT    1
                 FROM      #tmp_paysheet ps
                 JOIN      CapsPay.Sick_Time_Accrual_Caps_Weekly_Data sw ON sw.client_id = ps.client_id
                                                                            AND sw.eor_employee_id = ps.eor_employee_id
                 JOIN      #tmp_sick_accrual_rule sr ON sr.state = sw.work_state
                                                        AND ((sr.Pool_Sick_Time_Accrual_Rule_Id IS NOT NULL
														AND sw.Client_Id=sr.clientid)
														OR (sw.eor_employee_id = sr.eoremployeeid
                                                              AND sw.client_id = sr.clientid
                                                              AND sr.client_employee_sick_time_accrual_id IS NOT NULL) -- Client emp sick rule
                                                              OR (sw.client_id = sr.clientid
                                                                  AND sr.client_sick_time_rule_id IS NOT NULL) -- Client sick rule
                                                              OR (sr.eoremployeeid IS NULL
                                                                  AND sr.clientid IS NULL))-- Standard sick rule
                                                        AND sr.city = sw.city
                                                        AND sr.is_deleted = 0
                                                        AND sr.is_active = 1
                 LEFT JOIN #tmp_for_rehiregapcheck rg ON rg.client_id = ps.client_id
                                                         AND rg.eor_employee_id = ps.eor_employee_id
                                                         AND rg.rule_id = sr.rule_id
                 WHERE     rg.eor_employee_id IS NULL)
        BEGIN
            SELECT    DISTINCT
                      ps.client_id,sw.client_sick_time_pool_id,
                      ps.eor_employee_id
            INTO      #tmp_first_time_working_employees
            FROM      #tmp_paysheet ps
            JOIN      CapsPay.Sick_Time_Accrual_Caps_Weekly_Data sw ON sw.client_id = ps.client_id
                                                                       AND sw.eor_employee_id = ps.eor_employee_id
            JOIN      #tmp_sick_accrual_rule sr ON sr.state = sw.work_state
                                                   AND sr.city = sw.city
                                                   AND sr.is_deleted = 0
                                                   AND sr.is_active = 1
                                                   AND ((sr.Pool_Sick_Time_Accrual_Rule_Id IS NOT NULL
														AND sw.Client_Id=sr.clientid) OR (sw.eor_employee_id = sr.eoremployeeid
                                                         AND sw.client_id = sr.clientid
                                                         AND sr.client_employee_sick_time_accrual_id IS NOT NULL) -- Client emp sick rule
                                                         OR (sw.client_id = sr.clientid
                                                             AND sr.client_sick_time_rule_id IS NOT NULL) -- Client sick rule
                                                         OR (sr.eoremployeeid IS NULL
                                                             AND sr.clientid IS NULL))-- Standard sick rule
            LEFT JOIN #tmp_for_rehiregapcheck rg ON rg.client_id = ps.client_id
                                                    AND rg.eor_employee_id = ps.eor_employee_id
                                                    AND rg.rule_id = sr.rule_id
            WHERE     rg.eor_employee_id IS NULL;

            INSERT INTO #tmp_for_rehiregapcheck
            SELECT a.client_id,a.client_sick_time_pool_id,
                   a.eor_employee_id,
                   MIN(a.first_start_date) AS first_start_date,
                   MAX(a.last_worked_date) AS last_worked_date,
                   a.rule_id,
                   0 AS dg,
                   1 AS is_new
            FROM   (SELECT ISNULL(cur.client_id, hist.client_id) AS Client_Id,hist.client_sick_time_pool_id,
                           ISNULL(cur.eor_employee_id, hist.eor_employee_id) AS Eor_Employee_Id,
                           ISNULL(cur.first_start_date, CONVERT(DATE, GETDATE())) AS first_start_date,
                           hist.last_worked_date,
                           cur.rule_id,
                           ISNULL(DATEDIFF(DAY, hist.last_worked_date, ISNULL(cur.first_start_date, CONVERT(DATE, GETDATE()))), 0) AS dg
                    FROM   CapsPay.Sick_Time_Accrual_Caps_Weekly_Data AS hist
                    JOIN   #tmp_first_time_working_employees ftwe ON ftwe.client_id = hist.client_id
                                                                     AND ftwe.eor_employee_id = hist.eor_employee_id
                    JOIN   #tmp_sick_accrual_rule swsr ON swsr.city = hist.city
                                                          AND hist.work_state = swsr.state
                                                          AND swsr.is_deleted = 0
                                                          AND swsr.is_active = 1
                                                          AND ((swsr.Pool_Sick_Time_Accrual_Rule_Id IS NOT NULL
														AND hist.Client_Id=swsr.clientid) OR (hist.eor_employee_id = swsr.eoremployeeid
                                                                AND hist.client_id = swsr.clientid
                                                                AND swsr.client_employee_sick_time_accrual_id IS NOT NULL) -- Client emp sick rule
                                                                OR (hist.client_id = swsr.clientid
                                                                    AND swsr.client_sick_time_rule_id IS NOT NULL) -- Client sick rule
                                                                OR (swsr.eoremployeeid IS NULL
                                                                    AND swsr.clientid IS NULL))-- Standard sick rule
                    JOIN   (SELECT     ig.client_id,
                                       ps.eor_employee_id,
                                       sickRule.rule_id,
                                       MIN(tcg.work_start_date) AS first_start_date
                            FROM       CapsPay.Ps_Pay_Sheet ps
                            JOIN       #tmp_paysheet sheet ON ps.pay_sheet_id = sheet.pay_sheet_id
                            JOIN       CapsPay.Pr_Invoice_Group ig ON ig.invoice_group_id = ps.invoice_group_id
                                                                      AND ig.is_deleted = 0
                            JOIN       #tmp_first_time_working_employees ftwe ON ftwe.client_id = ig.client_id
                                                                                 AND ftwe.eor_employee_id = sheet.eor_employee_id
                            JOIN       CapsPay.Tc_Timecard_Header tch ON tch.pay_sheet_id = ps.pay_sheet_id
                                                                         AND tch.is_deleted = 0
                            JOIN       CapsPay.Tc_Timecard_Gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                                        AND tcg.is_deleted = 0
                            LEFT JOIN  CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                                     AND tcha.is_deleted = 0
                            INNER JOIN CapsPay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                                              AND pb.is_deleted = 0
                            INNER JOIN CapsPay.Cl_Project cpl ON cpl.project_id = pb.project_id
                                                                 AND cpl.is_deleted = 0
                            INNER JOIN CapsPay.Em_Project_Employee epe ON epe.project_employee_id = tch.project_employee_id
                                                                          AND epe.is_deleted = 0
                            INNER JOIN CapsPay.Cl_Project_Location loc WITH ( NOLOCK ) ON loc.project_id = epe.project_id
                                                                                          AND loc.project_location_id = COALESCE(tcg.project_location_id, tch.project_location_id)
                                                                                          AND loc.is_deleted = 0
                            LEFT JOIN  CapsPay.Sick_Time_City_Zip_Code_Mapping map WITH ( NOLOCK ) ON map.state = loc.state
                                                                                                      AND loc.zip BETWEEN map.zip_from AND map.zip_to
                                                                                                      AND (tcg.work_start_date >= map.effective_date)
                            LEFT JOIN  #tmp_sick_accrual_rule sickRule ON sickRule.state = tcg.work_state
                                                                          AND sickRule.is_deleted = 0
                                                                          AND sickrule.is_active = 1
                                                                          AND ((sickRule.Pool_Sick_Time_Accrual_Rule_Id IS NOT NULL
																				AND sheet.Client_Id=sickRule.clientid) 
																			    OR (sheet.eor_employee_id = sickRule.eoremployeeid
                                                                                AND sheet.client_id = sickRule.clientid
                                                                                AND sickRule.client_employee_sick_time_accrual_id IS NOT NULL) -- Client emp sick rule
                                                                                OR (sheet.client_id = sickRule.clientid
                                                                                    AND sickRule.client_sick_time_rule_id IS NOT NULL) -- Client sick rule
                                                                                OR (sickRule.eoremployeeid IS NULL
                                                                                    AND sickRule.clientid IS NULL))-- Standard sick rule
                            WHERE      ps.is_deleted = 0
                                       AND ig.is_sent_to_accounting = 1
                                       AND ISNULL(tcha.is_negative_adjustment, 0) = 0
                            GROUP      BY
                             ig.client_id,
                             ps.eor_employee_id,
                             sickRule.rule_id) cur ON cur.client_id = hist.client_id
                                                      AND cur.eor_employee_id = hist.eor_employee_id
                                                      AND cur.rule_id = swsr.rule_id) AS a
            WHERE  NOT EXISTS(SELECT 1
                              FROM   #tmp_for_rehiregapcheck nrg
                              WHERE  a.client_id = nrg.client_id
                                     AND a.eor_employee_id = nrg.eor_employee_id
                                     AND a.rule_id = nrg.rule_id)
            GROUP  BY
              a.client_id,a.client_sick_time_pool_id,
              a.eor_employee_id,
              a.rule_id;

            UPDATE #tmp_for_rehiregapcheck
            SET    dg = ISNULL(DATEDIFF(DAY, last_worked_date, first_start_date), 1)
            WHERE  is_new = 1
			
			INSERT INTO #tmp_for_rehiregapcheck_pool(Client_Sick_Time_Pool_Id,eor_employee_id,rule_id,first_start_date,last_worked_date,is_new)
			SELECT rg.Client_Sick_Time_Pool_Id,rg.eor_employee_id,rg.rule_id, MIN(rg.first_start_date) AS first_start_date,MAX(rg.last_worked_date) AS last_worked_date,1
			FROM #tmp_for_rehiregapcheck rg
			WHERE is_new=1
			AND NOT EXISTS(SELECT 1
			FROM #tmp_for_rehiregapcheck_pool ipo
			WHERE ipo.Client_Sick_Time_Pool_Id=rg.Client_Sick_Time_Pool_Id
			AND ipo.eor_employee_id=rg.eor_employee_id
			AND ipo.rule_id=rg.rule_id)
			GROUP BY rg.Client_Sick_Time_Pool_Id,rg.eor_employee_id,rg.rule_id

			UPDATE prg SET    dg = ISNULL(DATEDIFF(DAY, last_worked_date, first_start_date), 1)
			FROM #tmp_for_rehiregapcheck_pool prg
			WHERE prg.is_new=1
        END;
		
      SELECT a.client_id,a.Client_Sick_Time_Pool_Id,
             a.eor_employee_id,
             a.work_state,
             a.city,
             a.rule_id,
             a.rehired_days,
             a.is_carry_on_rehire,
             MIN(a.minworkstartdate) AS minworkstartdate,
             MAX(a.prev_work_end_date) AS Prev_Work_End_Date
      INTO   #tmp_emp_min_prev_date
      FROM   (SELECT empd.client_id,empd.Client_Sick_Time_Pool_Id,
                     empd.eor_employee_id,
                     empd.work_state,
                     empd.city,
                     empd.rule_id,
                     empd.rehired_days,
                     empd.is_carry_on_rehire,
                     empd.work_start_date AS minworkstartdate,
                     ISNULL(empd.prev_work_end_date, empd.work_end_date) AS Prev_Work_End_Date
              FROM   #employee_work_days_final empd
              WHERE  YEAR(work_start_date) = (SELECT DISTINCT
                                                     curyear
                                              FROM   #tmpyear
                                              WHERE  iteration = 2)
                     AND empd.is_carry_on_rehire = 1 AND empd.is_deleted = 0
                     AND DATEDIFF(DAY, empd.prev_work_end_date, empd.work_start_date) > empd.rehired_days) AS a
      GROUP  BY
        a.client_id,a.Client_Sick_Time_Pool_Id,
        a.eor_employee_id,
        a.work_state,
        a.city,
        a.rule_id,
        a.rehired_days,
        a.is_carry_on_rehire;
		
      UPDATE Rg
      SET    rg.first_start_date = a.minworkstartdate,
             dg = DATEDIFF(DAY, a.prev_work_end_date, a.minworkstartdate),
             rg.last_worked_date = a.prev_work_end_date
      FROM   #tmp_for_rehiregapcheck rg
             JOIN #tmp_emp_min_prev_date AS a ON a.rule_id = rg.rule_id
                                                 AND a.client_id = rg.client_id
                                                 AND a.eor_employee_id = rg.eor_employee_id
                                                 AND rg.is_new = 1
                                                 AND (rg.first_start_date != a.minworkstartdate
                                                       OR rg.last_worked_date != a.prev_work_end_date);

      UPDATE Rg
      SET    
             dg = DATEDIFF(DAY, a.prev_work_end_date, a.minworkstartdate),
             rg.last_worked_date = a.prev_work_end_date
      FROM   #tmp_for_rehiregapcheck rg
             JOIN #tmp_emp_min_prev_date AS a ON a.rule_id = rg.rule_id
                                                 AND a.client_id = rg.client_id
                                                 AND a.eor_employee_id = rg.eor_employee_id
                                                 AND (rg.last_worked_date != a.prev_work_end_date)												 
      UPDATE osw
      SET    osw.Total_Worked_Days = osw.employee_work_days,
             osw.first_worked_date = ISNULL(mp.minworkstartdate, osw.first_worked_date),
             osw.Rehire_Date = ISNULL(mp.minworkstartdate, osw.rehire_date)
      FROM   CapsPay.Sick_Time_Accrual_Caps_Weekly_Data osw
             JOIN (SELECT sw.client_id,
                          sw.eor_employee_id,
                          sr.rule_id,
                          MAX(sw.accrual_data_id) AS Accrual_Data_Id,
                          MAX(CASE
                                WHEN ((sr.is_carry_on_rehire = 1)
                                      AND rg.dg > sr.rehired_days) THEN
                                  1
                                ELSE
                                  0
                              END) is_rehire
                   FROM   #tmp_for_rehiregapcheck rg
                   JOIN   CapsPay.Sick_Time_Accrual_Caps_Weekly_Data sw ON sw.client_id = rg.client_id
                                                                           AND sw.eor_employee_id = rg.eor_employee_id
                   JOIN   #tmp_sick_accrual_rule sr ON sr.state = sw.work_state
                                                       AND sr.city = sw.city
                                                       AND sr.rule_id = rg.rule_id
                                                       AND sr.is_deleted = 0
                                                       AND sr.is_active = 1
                                                       AND ((sr.Pool_Sick_Time_Accrual_Rule_Id IS NOT NULL
														AND sw.Client_Id=sr.clientid) 
													    OR (sw.eor_employee_id = sr.eoremployeeid
                                                             AND sw.client_id = sr.clientid
                                                             AND sr.client_employee_sick_time_accrual_id IS NOT NULL) -- Client emp sick rule
                                                             OR (sw.client_id = sr.clientid
                                                                 AND sr.client_sick_time_rule_id IS NOT NULL) -- Client sick rule
                                                             OR (sr.eoremployeeid IS NULL
                                                                 AND sr.clientid IS NULL))-- Standard sick rule
                   GROUP  BY
                    sw.client_id,
                    sw.eor_employee_id,
                    sr.rule_id) AS a ON a.accrual_data_id = osw.accrual_data_id
             LEFT JOIN #tmp_emp_min_prev_date mp ON mp.work_state = osw.work_state
                                                    AND mp.city = osw.city
                                                    AND mp.client_id = osw.client_id
                                                    AND mp.eor_employee_id = osw.eor_employee_id
      WHERE  a.is_rehire = 1;

      DECLARE @V_Row_Count INT = 0;
      DECLARE @V_Week_number INT = 0;

      IF OBJECT_ID('tempdb.#tmp_int_data') IS NOT NULL
        TRUNCATE TABLE #tmp_int_data;

      -- Get Employee Weekly Work Details
      SELECT    DISTINCT
                t1.client_id clientId,t1.Client_Sick_Time_Pool_Id AS client_sick_time_pool_id,
                t1.eor_employee_id AS eorEmployeeId,
                t1.work_state AS workState,
                ISNULL(CASE
                  WHEN ISNULL(t2.city, '') = ''
                       AND t1.city IS NOT NULL THEN
                    t1.city
                  WHEN t2.city IS NOT NULL THEN
                    t2.city
                  ELSE
                    t1.city
                END,'') AS city,
                CONVERT(DECIMAL(18, 6), t1.worked_hours) AS workedHours,
                CONVERT(DECIMAL(18, 6), t1.total_worked_hours) AS empTotalWorkedHrs,
                CONVERT(DECIMAL(18, 6), t1.sick_time_applied_hours) AS sickTimeAppliedHours,
                t1.last_worked_date AS lastWorkedDate,
                t1.first_worked_date AS firstWorkedDate,
                t1.last_paid_date AS lastPaidDate,
                t1.hire_date AS hireDate,
                t1.rehire_date AS rehireDate,
                t1.client_employee_count AS clientEmployeeCount,
                (t1.employee_work_days
                 + ISNULL(t2.num_worked_days, 0)) AS employeeWorkDays,
                t2.employee_accrual_id employeeAccrualId,
                t2.last_worked_date AS previousWorkedDate,
                CASE
                  WHEN t1.work_state IS NOT NULL
                       AND ISNULL(t2.city, '') = ISNULL(t1.city, '') THEN
                    COALESCE(t2.total_worked_hours, 0)
                  ELSE
                    0
                END AS totalWorkedHours,
                COALESCE(t2.total_sick_time_availble, 0) AS totalSickTimeAvailable,
                COALESCE(t2.total_sick_time_taken, 0) AS totalSickTimeTaken,
                COALESCE(t2.prev_year_sick_time_available, 0) AS prevYearSickTimeAvailable,
                COALESCE(t2.partial_hours, 0) AS partialHours,
                t1.processed_week_number AS Processed_Week_Number,
                t1.employee_work_days AS currentWorkDays,
                ROW_NUMBER()
                  OVER (
                    ORDER BY t1.eor_employee_id, t1.client_id ) AS rowNumber,
                t1.total_worked_days AS Total_Worked_Days,t1.rule_id,t1.Client_Sick_Time_Rule_Id,t1.Client_Employee_Sick_Time_Accrual_Id,t1.Pool_Sick_Time_Accrual_Rule_Id,NULL AS Pool_Accrual_Id
      INTO      #tmp_int_data
      FROM      CapsPay.Sick_Time_Accrual_Caps_Weekly_Data t1
	  INNER JOIN CapsPay.Cl_Client cl ON cl.Client_Id = t1.Client_Id AND cl.Is_Deleted=0
      LEFT JOIN CapsPay.Sick_Time_Accrual_Processed_Data t2 ON t1.client_id = t2.client_id
                                                               AND t2.is_deleted = 0
                                                               AND t1.eor_employee_id = t2.eor_employee_id
                                                               AND t1.work_state = t2.work_state
                                                               AND COALESCE(t1.city, '') = COALESCE(t2.city, '')
                                                               AND t2.last_run_date = (SELECT MAX(t4.last_run_date)
                                                                                       FROM   CapsPay.Sick_Time_Accrual_Processed_Data t4
                                                                                       WHERE  t4.client_id = t2.client_id
                                                                                              AND t4.eor_employee_id = t2.eor_employee_id
                                                                                              AND t4.work_state = t2.work_state
                                                                                              AND COALESCE(t4.city, '') = COALESCE(t2.city, '')
                                                                                              AND t4.is_deleted = 0)
      WHERE     t1.is_processed = 0 AND cl.Client_Sick_Time_Pool_Id IS NULL
                AND t1.is_deleted = 0
                AND YEAR(t1.last_worked_date) = (SELECT CASE
                                                          WHEN iteration = 1
                                                               AND prev_data = 1 THEN
                                                            preyear
                                                          ELSE
                                                            curyear
                                                        END
                                                 FROM   #tmpyear)
      ORDER     BY
        t1.eor_employee_id;

	  INSERT INTO      #tmp_int_data
      SELECT    DISTINCT
                t1.client_id clientId,t1.Client_Sick_Time_Pool_Id AS client_sick_time_pool_id,
                t1.eor_employee_id AS eorEmployeeId,
                t1.work_state AS workState,
                ISNULL(CASE
                  WHEN ISNULL(t2.city, '') = ''
                       AND t1.city IS NOT NULL THEN
                    t1.city
                  WHEN t2.city IS NOT NULL THEN
                    t2.city
                  ELSE
                    t1.city
                END,'') AS city,
                CONVERT(DECIMAL(18, 6), t1.worked_hours) AS workedHours,
                CONVERT(DECIMAL(18, 6), t1.total_worked_hours) AS empTotalWorkedHrs,
                CONVERT(DECIMAL(18, 6), t1.sick_time_applied_hours) AS sickTimeAppliedHours,
                t1.last_worked_date AS lastWorkedDate,
                t1.first_worked_date AS firstWorkedDate,
                t1.last_paid_date AS lastPaidDate,
                t1.hire_date AS hireDate,
                t1.rehire_date AS rehireDate,
                t1.client_employee_count AS clientEmployeeCount,
                (t1.employee_work_days
                 + ISNULL(t2.num_worked_days, 0)) AS employeeWorkDays,
                NULL as employeeAccrualId,
                t2.last_worked_date AS previousWorkedDate,
                CASE
                  WHEN t1.work_state IS NOT NULL
                       AND ISNULL(t2.city, '') = ISNULL(t1.city, '') THEN
                    COALESCE(t2.total_worked_hours, 0)
                  ELSE
                    0
                END AS totalWorkedHours,
                COALESCE(t2.total_sick_time_availble, 0) AS totalSickTimeAvailable,
                COALESCE(t2.total_sick_time_taken, 0) AS totalSickTimeTaken,
                COALESCE(t2.prev_year_sick_time_available, 0) AS prevYearSickTimeAvailable,
                COALESCE(t2.partial_hours, 0) AS partialHours,
                t1.processed_week_number AS Processed_Week_Number,
                t1.employee_work_days AS currentWorkDays,
                ROW_NUMBER()
                  OVER (
                    ORDER BY t1.eor_employee_id, t1.client_id ) AS rowNumber,
                t1.total_worked_days AS Total_Worked_Days,t1.rule_id,t1.Client_Sick_Time_Rule_Id,t1.Client_Employee_Sick_Time_Accrual_Id,t1.Pool_Sick_Time_Accrual_Rule_Id,t2.Pool_Accrual_Id AS Pool_Accrual_Id      
      FROM      CapsPay.Sick_Time_Accrual_Caps_Weekly_Data t1
      LEFT JOIN CapsPay.Pool_Sick_Time_Accrual_Processed_Data t2 ON t1.Client_Sick_Time_Pool_Id = t2.Client_Sick_Time_Pool_Id
                                                               AND t2.is_deleted = 0
                                                               AND t1.eor_employee_id = t2.eor_employee_id
                                                               AND t1.work_state = t2.work_state
                                                               AND COALESCE(t1.city, '') = COALESCE(t2.city, '')
                                                               AND t2.last_run_date = (SELECT MAX(t4.last_run_date)
                                                                                       FROM   CapsPay.Pool_Sick_Time_Accrual_Processed_Data t4
                                                                                       WHERE  t4.Client_Sick_Time_Pool_Id = t2.Client_Sick_Time_Pool_Id
                                                                                              AND t4.eor_employee_id = t2.eor_employee_id
                                                                                              AND t4.work_state = t2.work_state
                                                                                              AND COALESCE(t4.city, '') = COALESCE(t2.city, '')
                                                                                              AND t4.is_deleted = 0)
      WHERE     t1.is_processed = 0 AND t1.Client_Sick_Time_Pool_Id IS NOT NULL
                AND t1.is_deleted = 0
                AND YEAR(t1.last_worked_date) = (SELECT CASE
                                                          WHEN iteration = 1
                                                               AND prev_data = 1 THEN
                                                            preyear
                                                          ELSE
                                                            curyear
                                                        END
                                                 FROM   #tmpyear)
      ORDER     BY
        t1.eor_employee_id;

		UPDATE intdata SET intdata.Pool_Accrual_Id=t2.Pool_Accrual_Id
		FROM #tmp_int_data intdata
		INNER JOIN CapsPay.Cl_Client cl ON cl.Client_Id = intdata.clientId AND cl.Is_Deleted=0
		INNER JOIN CapsPay.Pool_Sick_Time_Accrual_Processed_Data t2 ON t2.Client_Sick_Time_Pool_Id = cl.Client_Sick_Time_Pool_Id
                                                               AND t2.is_deleted = 0
                                                               AND intdata.eorEmployeeId = t2.eor_employee_id
                                                               AND intdata.workState = t2.work_state
                                                               AND COALESCE(intdata.city, '') = COALESCE(t2.city, '')
                                                               AND t2.last_run_date = (SELECT MAX(t4.last_run_date)
                                                                                       FROM   CapsPay.Pool_Sick_Time_Accrual_Processed_Data t4
                                                                                       WHERE  t4.Client_Sick_Time_Pool_Id = t2.Client_Sick_Time_Pool_Id
                                                                                              AND t4.eor_employee_id = t2.eor_employee_id
                                                                                              AND t4.work_state = t2.work_state
                                                                                              AND COALESCE(t4.city, '') = COALESCE(t2.city, '')
                                                                                              AND t4.is_deleted = 0)

      SELECT client_id,
             eor_employee_id,
             work_state,
             ISNULL(city,'') AS city,
             SUM(total_worked_hours) AS total_worked_hours
      INTO   #emphours
      FROM   (SELECT client_id,
                     eor_employee_id,
                     Sick_Time_Hours AS total_worked_hours,
                     work_state,
                     city
              FROM   #employee_work_days_final
              WHERE  is_deleted = 0
			  AND is_current_hours=0) AS a
      GROUP  BY
        client_id,
        eor_employee_id,
        work_state,
        city;
		
      SELECT emph.client_id,
             sr.rule_id,
             emph.eor_employee_id,
             SUM(emph.total_worked_hours) AS Worked_Hours
			 INTO #tmp_prev_hours
      FROM   #emphours emph
	  JOIN #tmp_sick_accrual_rule sr ON emph.work_state=sr.state AND emph.city=sr.city
	  WHERE sr.record_type='Standard'
      GROUP  BY
        emph.client_id,
             sr.rule_id,
             emph.eor_employee_id;			 

			 INSERT INTO #tmp_prev_hours
			 SELECT sw.client_id,sw.rule_id,sw.eor_employee_id,SUM(worked_hours) AS worked_hours
			 FROM #tmp_existing_hours SW
			 WHERE NOT EXISTS(SELECT 1 FROM #tmp_prev_hours ip
			 WHERE ip.client_id=SW.client_id AND ip.rule_id=SW.rule_id
			 AND ip.eor_employee_id=SW.eor_employee_id)
			 GROUP BY sw.client_id,sw.rule_id,sw.eor_employee_id

			 
      SET @V_Week_number = (SELECT MIN(processed_week_number)
                            FROM   #tmp_int_data);

      IF OBJECT_ID('tempdb.#tmp_sick_data') IS NOT NULL
        TRUNCATE TABLE #tmp_sick_data;


      SELECT eoremployeeid,
             clientid,client_sick_time_pool_id,
             workstate,
             city,Rule_Id,Client_Sick_Time_Rule_Id,Client_Employee_Sick_Time_Accrual_Id,Pool_Sick_Time_Accrual_Rule_Id,
             SUM(totalsicktimetaken) AS totalSickTimeTaken,
             SUM(CONVERT(DECIMAL(18, 6), workedhours)) AS workedHours,
             SUM(CONVERT(DECIMAL(18, 6), emptotalworkedhrs)) AS empTotalWorkedHrs,
             SUM(CONVERT(DECIMAL(18, 6), sicktimeappliedhours)) AS sickTimeAppliedHours,
             SUM(Total_Worked_Days) AS employeeWorkDays,
             SUM(CONVERT(DECIMAL(18, 6), totalworkedhours)) AS totalWorkedHours,
             SUM(CONVERT(DECIMAL(18, 6), totalsicktimeavailable)) AS totalSickTimeAvailable,
             SUM(CONVERT(DECIMAL(18, 6), prevyearsicktimeavailable)) AS prevYearSickTimeAvailable,
             SUM(currentworkdays) AS currentWorkDays,
             MAX(rownumber) AS rowNumber,
             MIN(firstworkeddate) AS firstWorkedDate
      INTO   #tmp_sick_data
      FROM   #tmp_int_data
      GROUP  BY
        eoremployeeid,
        clientid,
        workstate,
        city,Rule_Id,Client_Sick_Time_Rule_Id,Client_Employee_Sick_Time_Accrual_Id,Pool_Sick_Time_Accrual_Rule_Id,client_sick_time_pool_id

      --UPDATE Pws
      --SET    pws.firstworkeddate = fempwd.work_start_date
      --FROM   #first_work_date_empwd fempwd
      --       JOIN #tmp_sick_data pws ON fempwd.client_id = pws.clientid
      --                                  AND fempwd.eor_employee_id = pws.eoremployeeid
      --                                  AND fempwd.work_state = pws.workstate
      --                                  AND fempwd.city = pws.city
      --WHERE  Pws.firstworkeddate != fempwd.work_start_date

      --UPDATE Pws
      --SET    pws.firstworkeddate = fempwd.work_start_date
      --FROM   #first_work_date_empwd_pool fempwd
      --       JOIN #tmp_sick_data pws ON fempwd.client_sick_time_pool_id = pws.client_sick_time_pool_id
      --                                  AND fempwd.eor_employee_id = pws.eoremployeeid
      --                                  AND fempwd.work_state = pws.workstate
      --                                  AND fempwd.city = pws.city
      --WHERE  Pws.firstworkeddate != fempwd.work_start_date AND pws.client_sick_time_pool_id IS NOT NULL

      IF OBJECT_ID('tempdb.#tmp_emp_weekly_work_details') IS NOT NULL
        TRUNCATE TABLE #tmp_emp_weekly_work_details;

      SELECT t1.clientid,t1.client_sick_time_pool_id,
             t1.eoremployeeid,
             t1.workstate,
             t1.city,
             CONVERT(DECIMAL(18, 6), t2.workedhours) AS workedHours,
             CONVERT(DECIMAL(18, 6), t2.emptotalworkedhrs) AS empTotalWorkedHrs,
             CONVERT(DECIMAL(18, 6), t2.sicktimeappliedhours) AS sickTimeAppliedHours,
             t1.lastworkeddate,
             t2.firstworkeddate,
             t1.lastpaiddate,
             t1.hiredate,
             t1.rehiredate,
             t1.clientemployeecount,
             t2.employeeworkdays,
             t1.employeeaccrualid,
             t1.previousworkeddate,
             CONVERT(DECIMAL(18, 6), t2.totalworkedhours) AS totalWorkedHours,
             CONVERT(DECIMAL(18, 6), t2.totalsicktimeavailable) AS totalSickTimeAvailable,
             CONVERT(DECIMAL(18, 6), t2.totalsicktimetaken) AS totalSickTimeTaken,
             CONVERT(DECIMAL(18, 6), t2.prevyearsicktimeavailable) AS prevYearSickTimeAvailable,
             CONVERT(DECIMAL(18, 6), t1.partialhours) AS partialHours,
             t1.processed_week_number,
             t2.currentworkdays,
             t1.rownumber,t2.Rule_Id,t2.Client_Sick_Time_Rule_Id,t2.Client_Employee_Sick_Time_Accrual_Id,t2.Pool_Sick_Time_Accrual_Rule_Id
      INTO   #tmp_emp_weekly_work_details
      FROM   #tmp_int_data t1
      JOIN   #tmp_sick_data t2 ON t2.rownumber = t1.rownumber
                                  AND t2.eoremployeeid = t1.eoremployeeid
                                  AND t2.clientid = t1.clientid
                                  AND t2.workstate = t1.workstate
                                  AND t2.city = t1.city;
								  
      UPDATE Empwd
      SET    empwd.lastworkeddate = a.lastworkeddate
      FROM   (SELECT intdata.clientid,
                     intdata.eoremployeeid,
                     intdata.workstate,
                     intdata.city,
                     MAX(intdata.lastworkeddate) AS lastWorkedDate
              FROM   #tmp_int_data intdata
              GROUP  BY
               intdata.clientid,
               intdata.eoremployeeid,
               intdata.workstate,
               intdata.city) AS a
             JOIN #tmp_emp_weekly_work_details empwd ON empwd.clientid = a.clientid
                                                        AND empwd.eoremployeeid = a.eoremployeeid
                                                        AND empwd.workstate = a.workstate
                                                        AND empwd.city = a.city
      WHERE  Empwd.lastworkeddate != a.lastworkeddate

      IF OBJECT_ID('tempdb.#tmp_sick_time_details') IS NOT NULL
        DROP TABLE #tmp_sick_time_details;

      SELECT DISTINCT 
             CONVERT(DECIMAL(18, 6), empDetail.workedhours) AS workedhours,
             CONVERT(DECIMAL(18, 6), empDetail.partialhours) AS partialHours,
             CONVERT(DECIMAL(18,6),NULL) AS accrual_rate,
             CONVERT(DECIMAL(18,6),NULL) AS accrual_min_hours,
             CONVERT(DECIMAL(18, 6), empDetail.totalsicktimeavailable) AS totalSickTimeAvailable,
             CONVERT(DECIMAL(18, 6), empDetail.prevyearsicktimeavailable) AS prevYearSickTimeAvailable,
             NULL AS max_accrual_per_year,
             empDetail.rule_id,
             empDetail.eoremployeeid,
             empDetail.clientid,empDetail.client_sick_time_pool_id,
             empDetail.workstate,
             empDetail.city,
             CONVERT(DECIMAL(18, 6), empDetail.emptotalworkedhrs) AS empTotalWorkedHrs,
             empDetail.currentworkdays AS currentWorkDays,
             empDetail.Client_Sick_Time_Rule_Id AS client_sick_time_rule_id,
             ISNULL(client_employee_sick_time_accrual_id, 0) AS client_employee_sick_time_accrual_id,ISNULL(Pool_Sick_Time_Accrual_Rule_Id,0) AS Pool_Sick_Time_Accrual_Rule_Id
      INTO   #tmp_sick_rls
      FROM   #tmp_emp_weekly_work_details empDetail


	  UPDATE srls SET srls.max_accrual_per_year=CASE WHEN srls.max_accrual_per_year IS NULL THEN sr.max_accrual_per_year ELSE srls.max_accrual_per_year END,
	  srls.accrual_rate=CASE WHEN srls.accrual_rate IS NULL THEN sr.accrual_rate ELSE srls.accrual_rate END,
	  srls.accrual_min_hours=CASE WHEN srls.accrual_min_hours IS NULL THEN sr.accrual_min_hours ELSE srls.accrual_min_hours END
	  FROM #tmp_sick_rls srls
	  INNER JOIN #tmp_sick_accrual_rule sr ON srls.Pool_Sick_Time_Accrual_Rule_Id=sr.Pool_Sick_Time_Accrual_Rule_Id
	  AND srls.rule_id=sr.rule_id AND srls.clientId=sr.clientId AND record_type='client_sick_pool'
	  
	  UPDATE srls SET srls.max_accrual_per_year=CASE WHEN srls.max_accrual_per_year IS NULL THEN sr.max_accrual_per_year ELSE srls.max_accrual_per_year END
	  FROM #tmp_sick_rls srls
	  INNER JOIN #tmp_sick_accrual_rule sr ON srls.client_employee_sick_time_accrual_id=sr.client_employee_sick_time_accrual_id
	  AND srls.rule_id=sr.rule_id
	  
	  UPDATE srls SET srls.max_accrual_per_year=CASE WHEN srls.max_accrual_per_year IS NULL THEN sr.max_accrual_per_year ELSE srls.max_accrual_per_year END,
	  srls.accrual_rate=CASE WHEN srls.accrual_rate IS NULL THEN sr.accrual_rate ELSE srls.accrual_rate END,
	  srls.accrual_min_hours=CASE WHEN srls.accrual_min_hours IS NULL THEN sr.accrual_min_hours ELSE srls.accrual_min_hours END
	  FROM #tmp_sick_rls srls
	  INNER JOIN #tmp_sick_accrual_rule sr ON srls.client_sick_time_rule_id=sr.client_sick_time_rule_id
	  AND srls.rule_id=sr.rule_id
	  
	  UPDATE srls SET srls.max_accrual_per_year=CASE WHEN srls.max_accrual_per_year IS NULL THEN sr.max_accrual_per_year ELSE srls.max_accrual_per_year END,
	  srls.accrual_rate=CASE WHEN srls.accrual_rate IS NULL THEN sr.accrual_rate ELSE srls.accrual_rate END,
	  srls.accrual_min_hours=CASE WHEN srls.accrual_min_hours IS NULL THEN sr.accrual_min_hours ELSE srls.accrual_min_hours END
	  FROM #tmp_sick_rls srls
	  INNER JOIN #tmp_sick_accrual_rule sr ON srls.Rule_Id=sr.rule_id
	  
      SELECT DISTINCT /*CONVERT(DECIMAL(18,6),empDetail.totalWorkedHours) +*/
             sick.workedhours,
             sick.partialhours,
             sick.accrual_rate,
             sick.accrual_min_hours,
             sick.totalsicktimeavailable,
             sick.prevyearsicktimeavailable,
             sick.max_accrual_per_year AS max_accrual_per_year,
             sick.rule_id,
             sick.eoremployeeid,
             sick.clientid,sick.client_sick_time_pool_id,
             sick.workstate,
             sick.city,
             sick.emptotalworkedhrs,
             sick.currentworkdays,
             sick.client_sick_time_rule_id,
             sick.client_employee_sick_time_accrual_id,sick.Pool_Sick_Time_Accrual_Rule_Id,
             ROW_NUMBER()
               OVER (
                 ORDER BY sick.Pool_Sick_Time_Accrual_Rule_Id DESC) AS row_num
      INTO   #tmp_sick_time_details
      FROM   #tmp_sick_rls sick
	  
      SELECT (CONVERT(DECIMAL(18, 6), SUM(t1.workedhours)) / CONVERT(DECIMAL(18, 6), IIF(MAX(t1.accrual_min_hours) = 0, 1, MAX(t1.accrual_min_hours)))) * CONVERT(DECIMAL(18, 6), MAX(t1.accrual_rate))
             AS
             Calculated_Sick_Time,
             CONVERT(DECIMAL(18, 6), MAX(t1.totalsicktimeavailable))
             + CONVERT(DECIMAL(18, 6), MAX(t1.prevyearsicktimeavailable)) AS Current_Total,
             t1.rule_id,t1.client_sick_time_rule_id,t1.client_employee_sick_time_accrual_id,t1.Pool_Sick_Time_Accrual_Rule_Id,
             t1.eoremployeeid,
             CONVERT(DECIMAL(18, 6), SUM(t1.workedhours)) AS workedhours,
             t1.clientid,t1.client_sick_time_pool_id,
             t1.workstate,
             t1.city,
             CONVERT(DECIMAL(18, 6), SUM(t1.emptotalworkedhrs)) AS empTotalWorkedHrs,
             MAX(t1.currentworkdays) AS currentWorkDays
      INTO   #tmp_variables
      FROM   #tmp_sick_time_details t1
      GROUP  BY
        t1.eoremployeeid,
        t1.clientid,t1.client_sick_time_pool_id,
        t1.rule_id,t1.client_sick_time_rule_id,t1.client_employee_sick_time_accrual_id,t1.Pool_Sick_Time_Accrual_Rule_Id,
        t1.max_accrual_per_year,
        t1.workstate,
        t1.city;
		
      SELECT    DISTINCT
                empDetail.rule_id,empDetail.Client_Sick_Time_Rule_Id,empDetail.Client_Employee_Sick_Time_Accrual_Id,empDetail.Pool_Sick_Time_Accrual_Rule_Id,
                empDetail.city,
                CONVERT(DECIMAL(18, 6), empDetail.totalsicktimeavailable)
                + CONVERT(DECIMAL(18, 6), empDetail.prevyearsicktimeavailable) AS currentTotal,--Check for maximum accruals per year
                (
                /*CONVERT(DECIMAL(18, 6), empDetail.totalSickTimeTaken)+*/
                CONVERT(DECIMAL(18, 6), empDetail.sicktimeappliedhours)) AS totalSickTimeTaken,
                CONVERT(DECIMAL(18, 6), empDetail.workedhours) AS workedHours,
                empDetail.eoremployeeid,
                pData.employee_accrual_id AS employeeaccrualid,
                empDetail.lastworkeddate,
                empDetail.lastpaiddate,
                empDetail.employeeworkdays,
                empDetail.workstate,
                COALESCE(empdaysprevdate.prev_work_end_date, pData.last_worked_date, empDetail.lastworkeddate) AS prevWorkedDate,
                CONVERT(INT, pData.is_eligible) AS prevIs_Eligible,
                CONVERT(DECIMAL(18, 6), empDetail.prevyearsicktimeavailable) AS prevYearSickTimeAvailable,
                empDetail.clientid,empDetail.client_sick_time_pool_id,
                empDetail.firstworkeddate AS firstWorkedDate,
                CONVERT(DECIMAL(18, 6), empDetail.emptotalworkedhrs) AS empTotalWorkedHrs,
                CONVERT(DECIMAL(18, 6), prev.Worked_Hours) AS prevHours,
                CONVERT(DECIMAL(18, 6), empDetail.sicktimeappliedhours) AS currentSickTimeTaken,
                empDetail.rehiredate,
				NULL AS Pool_Accrual_Id
      INTO      #tmp_sick_details
      FROM      #tmp_emp_weekly_work_details empDetail 
      LEFT JOIN CapsPay.Sick_Time_Accrual_Processed_Data pData ON pData.rule_id = empDetail.rule_id
                                                                  AND empDetail.eoremployeeid = pData.eor_employee_id
                                                                  AND empDetail.clientid = pData.client_id
                                                                  AND pData.is_deleted = 0
      LEFT JOIN #tmp_prev_hours prev ON prev.rule_id = empDetail.rule_id
                                        AND empDetail.eoremployeeid = prev.eor_employee_id
                                        AND empDetail.clientid = prev.client_id
      LEFT JOIN #tmp_emp_min_prev_date empdaysprevdate ON empdaysprevdate.rule_id = empDetail.rule_id
                                                          AND empdaysprevdate.eor_employee_id = empDetail.eoremployeeid
                                                          AND empdaysprevdate.client_id = empDetail.clientid
                                                          AND empdaysprevdate.work_state = empDetail.workstate
                                                          AND empdaysprevdate.city = empDetail.city

	UPDATE sd SET sd.Pool_Accrual_Id=pData.Pool_Accrual_Id,sd.prevWorkedDate=COALESCE(empdaysprevdate.prev_work_end_date, pData.last_worked_date, sd.lastworkeddate),sd.prevIs_Eligible=CONVERT(INT, pData.is_eligible)
	FROM #tmp_sick_details sd
	INNER JOIN CapsPay.Pool_Sick_Time_Accrual_Processed_Data  pData ON pData.rule_id = sd.Rule_Id
																		AND sd.eorEmployeeId = pData.eor_employee_id
																		AND pData.Client_Sick_Time_Pool_Id = sd.Client_Sick_Time_Pool_Id
																		AND pData.is_deleted = 0
			LEFT JOIN #tmp_prev_hours prev ON prev.rule_id = sd.rule_id
											AND sd.eoremployeeid = prev.eor_employee_id
											AND sd.clientid = prev.client_id
			LEFT JOIN #tmp_emp_min_prev_date empdaysprevdate ON empdaysprevdate.rule_id = sd.rule_id
																AND empdaysprevdate.eor_employee_id = sd.eoremployeeid
																AND empdaysprevdate.client_id = sd.clientid
																AND empdaysprevdate.work_state = sd.workstate
																AND empdaysprevdate.city = sd.city

      SELECT DISTINCT
             sick.eoremployeeid,
             sick.clientid,sick.client_sick_time_pool_id,
             sick.rule_id,sick.client_sick_time_rule_id,sick.client_employee_sick_time_accrual_id,sick.Pool_Sick_Time_Accrual_Rule_Id,
             sick.workstate,
             sick.city,
             (sick.workedhours) AS totalWorkedHours,
             (tmp.calculated_sick_time) AS totalSickTimeAvailable,
             (sick.employeeworkdays) AS employeeWorkDays,
             (sick.lastworkeddate) AS lastWorkedDate,
             (sick.lastpaiddate) AS lastPaidDate,
             (sick.totalsicktimetaken) AS totalSickTimeTaken,
             (tmp.calculated_sick_time) AS Calculated_Sick_Time,
             (std.max_accrual_per_year) AS max_accrual_per_year,
             (tmp.current_total) AS currentTotal,
             (sick.employeeaccrualid) AS employeeaccrualid,
             (ISNULL(sick.prevyearsicktimeavailable, 0)) AS prevyearsicktimeavailable,
             (ISNULL(sick.previs_eligible, 0)) AS prevIs_Eligible,
             (sick.firstworkeddate) AS firstWorkedDate,
             (sick.prevworkeddate) AS prevWorkedDate,
             (sick.emptotalworkedhrs) AS empTotalWorkedHrs,
             (tmp.currentworkdays) AS currentWorkDays,
             (sick.currentsicktimetaken) AS currentSickTimeTaken,
             (sick.prevhours) AS prevHours,
             (sick.rehiredate) AS rehireDate,
			 sick.Pool_Accrual_Id
      INTO   #tmp_aggr_data
      FROM   #tmp_sick_details sick
      JOIN   #tmp_sick_time_details std ON std.clientid = sick.clientid
                                           AND std.eoremployeeid = sick.eoremployeeid
                                           AND std.workstate = sick.workstate
                                           AND std.city = sick.city
                                           AND sick.rule_id = std.rule_id 
										   AND ISNULL(std.client_sick_time_rule_id,0) = ISNULL(sick.Client_Sick_Time_Rule_Id,0) 
										   AND ISNULL(std.client_employee_sick_time_accrual_id,0) = ISNULL(sick.Client_Employee_Sick_Time_Accrual_Id,0)
										   AND ISNULL(std.Pool_Sick_Time_Accrual_Rule_Id,0) = ISNULL(sick.Pool_Sick_Time_Accrual_Rule_Id,0)
      JOIN   #tmp_variables tmp ON tmp.eoremployeeid = sick.eoremployeeid
                                   AND tmp.rule_id = sick.rule_id
                                   AND tmp.clientid = sick.clientid
								   AND ISNULL(tmp.client_sick_time_rule_id,0) = ISNULL(sick.Client_Sick_Time_Rule_Id,0)
								   AND ISNULL(tmp.Client_Employee_Sick_Time_Accrual_Id,0) = ISNULL(sick.Client_Employee_Sick_Time_Accrual_Id,0)
								   AND ISNULL(tmp.Pool_Sick_Time_Accrual_Rule_Id,0) = ISNULL(sick.Pool_Sick_Time_Accrual_Rule_Id,0)
						
      SELECT sick.eoremployeeid,
             sick.clientid,sick.client_sick_time_pool_id,
             sick.rule_id,sick.Client_Sick_Time_Rule_Id,sick.client_employee_sick_time_accrual_id,sick.Pool_Sick_Time_Accrual_Rule_Id,
             sick.workstate,
             sick.city,
             SUM(sick.totalworkedhours) AS totalWorkedHours,
             MAX(sick.totalsicktimeavailable) AS totalSickTimeAvailable,
             SUM(sick.employeeworkdays) AS employeeWorkDays,
             MAX(sick.lastworkeddate) AS lastWorkedDate,
             MAX(sick.lastpaiddate) AS lastPaidDate,
             SUM(sick.totalsicktimetaken) AS totalSickTimeTaken,
             MAX(sick.calculated_sick_time) AS Calculated_Sick_Time,
             MAX(sick.max_accrual_per_year) AS max_accrual_per_year,
             MAX(sick.currenttotal) AS currentTotal,
             MAX(sick.employeeaccrualid) AS employeeaccrualid,
			 MAX(sick.Pool_Accrual_Id) AS Pool_Accrual_Id,
             MAX(ISNULL(sick.prevyearsicktimeavailable, 0)) AS prevyearsicktimeavailable,
             MAX(ISNULL(sick.previs_eligible, 0)) AS prevIs_Eligible,
             MIN(sick.firstworkeddate) AS firstWorkedDate,
             MIN(sick.prevworkeddate) AS prevWorkedDate,
             SUM(sick.emptotalworkedhrs) AS empTotalWorkedHrs,
             SUM(sick.currentworkdays) AS currentWorkDays,
             MAX(sick.currentsicktimetaken) AS currentSickTimeTaken,
             MAX(sick.prevhours) AS prevHours,
             MAX(sick.rehiredate) AS rehireDate,
			 NULL as is_carry_on_rehire,
             NULL as rehired_days,
             NULL as front_load_hours,
             CONVERT(DECIMAL(18,6),NULL) as employee_min_work_hours,
             NULL as employee_min_work_days,
             NULL as wait_period_days,
             NULL as isforceeligibility,
             NULL as is_balance_carry_over,
             NULL as balance_carry_over_cap,
             CONVERT(DECIMAL(18,6),NULL) AS employee_min_weekly_work_hours,
             NULL AS min_employees_count,
             NULL AS max_employee_count,
             CONVERT(DECIMAL(18,6),NULL) AS accrual_min_hours,
             CONVERT(DECIMAL(18,6),NULL) AS accrual_rate,
             NULL AS is_payout,
             NULL AS is_show_on_check_stub,
             NULL AS available_balance_cap,
			 0 AS is_pool
      INTO   #tmp_aagrt
      FROM   #tmp_aggr_data sick
      GROUP  BY
        sick.eoremployeeid,
        sick.clientid,sick.client_sick_time_pool_id,
        sick.rule_id,
        sick.workstate,
        sick.city,sick.Client_Sick_Time_Rule_Id,sick.client_employee_sick_time_accrual_id,sick.Pool_Sick_Time_Accrual_Rule_Id

	  INSERT INTO   #tmp_aagrt
      SELECT sick.eoremployeeid,
             NULL AS clientid,sick.Client_Sick_Time_Pool_Id,
             sick.rule_id,sick.Client_Sick_Time_Rule_Id,sick.client_employee_sick_time_accrual_id,sick.Pool_Sick_Time_Accrual_Rule_Id,
             sick.workstate,
             sick.city,
             SUM(sick.totalworkedhours) AS totalWorkedHours,
             SUM(sick.totalsicktimeavailable) AS totalSickTimeAvailable,
             SUM(sick.employeeworkdays) AS employeeWorkDays,
             MAX(sick.lastworkeddate) AS lastWorkedDate,
             MAX(sick.lastpaiddate) AS lastPaidDate,
             SUM(sick.totalsicktimetaken) AS totalSickTimeTaken,
             SUM(sick.calculated_sick_time) AS Calculated_Sick_Time,
             MAX(sick.max_accrual_per_year) AS max_accrual_per_year,
             MAX(sick.currenttotal) AS currentTotal,
             MAX(sick.employeeaccrualid) AS employeeaccrualid,
			 MAX(sick.Pool_Accrual_Id) AS Pool_Accrual_Id,
             MAX(ISNULL(sick.prevyearsicktimeavailable, 0)) AS prevyearsicktimeavailable,
             MAX(ISNULL(sick.previs_eligible, 0)) AS prevIs_Eligible,
             MIN(sick.firstworkeddate) AS firstWorkedDate,
             MIN(sick.prevworkeddate) AS prevWorkedDate,
             SUM(sick.emptotalworkedhrs) AS empTotalWorkedHrs,
             MAX(sick.currentworkdays) AS currentWorkDays,
             MAX(sick.currentsicktimetaken) AS currentSickTimeTaken,
             MAX(sick.prevhours) AS prevHours,
             MAX(sick.rehiredate) AS rehireDate,
			 NULL as is_carry_on_rehire,
             NULL as rehired_days,
             NULL as front_load_hours,
             CONVERT(DECIMAL(18,6),NULL) as employee_min_work_hours,
             NULL as employee_min_work_days,
             NULL as wait_period_days,
             NULL as isforceeligibility,
             NULL as is_balance_carry_over,
             NULL as balance_carry_over_cap,
             CONVERT(DECIMAL(18,6),NULL) AS employee_min_weekly_work_hours,
             NULL AS min_employees_count,
             NULL AS max_employee_count,
             CONVERT(DECIMAL(18,6),NULL) AS accrual_min_hours,
             CONVERT(DECIMAL(18,6),NULL) AS accrual_rate,
             NULL AS is_payout,
             NULL AS is_show_on_check_stub,
             NULL AS available_balance_cap,
			 1 AS is_pool      
      FROM   #tmp_aggr_data sick
      GROUP  BY
        sick.eoremployeeid,
        sick.Client_Sick_Time_Pool_Id,
        sick.rule_id,
        sick.workstate,
        sick.city,sick.Client_Sick_Time_Rule_Id,sick.client_employee_sick_time_accrual_id,sick.Pool_Sick_Time_Accrual_Rule_Id
		
		UPDATE aggr SET aggr.is_carry_on_rehire=CASE WHEN aggr.is_carry_on_rehire IS NULL THEN sickrule.is_carry_on_rehire ELSE aggr.is_carry_on_rehire END,
		aggr.rehired_days=CASE WHEN aggr.rehired_days IS NULL THEN sickrule.rehired_days ELSE aggr.rehired_days END,
		aggr.front_load_hours=CASE WHEN aggr.front_load_hours IS NULL THEN sickrule.front_load_hours ELSE aggr.front_load_hours END,
		aggr.max_accrual_per_year=CASE WHEN aggr.max_accrual_per_year IS NULL THEN sickrule.max_accrual_per_year ELSE aggr.max_accrual_per_year END,
		aggr.employee_min_work_hours=CASE WHEN aggr.employee_min_work_hours IS NULL THEN sickrule.employee_min_work_hours ELSE aggr.employee_min_work_hours END,
		aggr.employee_min_work_days=CASE WHEN aggr.employee_min_work_days IS NULL THEN sickrule.employee_min_work_days ELSE aggr.employee_min_work_days END,
		aggr.wait_period_days=CASE WHEN aggr.wait_period_days IS NULL THEN sickrule.wait_period_days ELSE aggr.wait_period_days END,
		aggr.isforceeligibility=CASE WHEN aggr.isforceeligibility IS NULL THEN sickrule.isforceeligibility ELSE aggr.isforceeligibility END,
		aggr.is_balance_carry_over=CASE WHEN aggr.is_balance_carry_over IS NULL THEN sickrule.is_balance_carry_over ELSE aggr.is_balance_carry_over END,
		aggr.balance_carry_over_cap=CASE WHEN aggr.balance_carry_over_cap IS NULL THEN sickrule.balance_carry_over_cap ELSE aggr.balance_carry_over_cap END,
		aggr.employee_min_weekly_work_hours= CASE WHEN aggr.employee_min_weekly_work_hours IS NULL THEN sickrule.employee_min_weekly_work_hours ELSE aggr.employee_min_weekly_work_hours END,
		aggr.min_employees_count=CASE WHEN aggr.min_employees_count IS NULL THEN sickrule.min_employees_count ELSE aggr.min_employees_count END,
		aggr.max_employee_count=CASE WHEN aggr.max_employee_count IS NULL THEN sickrule.max_employee_count ELSE aggr.max_employee_count END,
		aggr.accrual_min_hours=CASE WHEN aggr.accrual_min_hours IS NULL THEN sickrule.accrual_min_hours ELSE aggr.accrual_min_hours END,
		aggr.accrual_rate=CASE WHEN aggr.accrual_rate IS NULL THEN sickrule.accrual_rate ELSE aggr.accrual_rate END,
		aggr.is_payout=CASE WHEN aggr.is_payout IS NULL THEN sickrule.is_payout ELSE aggr.is_payout END,
		aggr.is_show_on_check_stub=CASE WHEN aggr.is_show_on_check_stub IS NULL THEN sickrule.is_show_on_check_stub ELSE aggr.is_show_on_check_stub END,
		aggr.available_balance_cap=CASE WHEN aggr.available_balance_cap IS NULL THEN sickrule.available_balance_cap ELSE aggr.available_balance_cap END
		FROM #tmp_aagrt aggr
		JOIN #tmp_sick_accrual_rule sickrule ON aggr.Pool_Sick_Time_Accrual_Rule_Id=sickrule.Pool_Sick_Time_Accrual_Rule_Id AND aggr.Rule_Id=sickrule.Rule_Id
		WHERE sickrule.is_deleted=0 AND sickrule.is_active=1 AND sickrule.record_type='Client_Sick_Pool'
		AND (
		aggr.is_carry_on_rehire IS NULL OR
		aggr.rehired_days IS NULL OR
		aggr.front_load_hours IS NULL OR
		aggr.max_accrual_per_year IS NULL OR
		aggr.employee_min_work_hours IS NULL OR
		aggr.employee_min_work_days IS NULL OR
		aggr.wait_period_days IS NULL OR
		aggr.isforceeligibility IS NULL OR
		aggr.is_balance_carry_over IS NULL OR
		aggr.balance_carry_over_cap IS NULL OR
		aggr.employee_min_weekly_work_hours IS NULL OR
		aggr.min_employees_count IS NULL OR
		aggr.max_employee_count IS NULL OR
		aggr.accrual_min_hours IS NULL OR
		aggr.accrual_rate IS NULL OR
		aggr.is_payout IS NULL OR
		aggr.is_show_on_check_stub IS NULL OR
        aggr.available_balance_cap IS NULL
		)
		
		
		UPDATE aggr SET aggr.is_carry_on_rehire=CASE WHEN aggr.is_carry_on_rehire IS NULL THEN sickrule.is_carry_on_rehire ELSE aggr.is_carry_on_rehire END,
		aggr.rehired_days=CASE WHEN aggr.rehired_days IS NULL THEN sickrule.rehired_days ELSE aggr.rehired_days END,
		aggr.front_load_hours=CASE WHEN aggr.front_load_hours IS NULL THEN sickrule.front_load_hours ELSE aggr.front_load_hours END,
		aggr.max_accrual_per_year=CASE WHEN aggr.max_accrual_per_year IS NULL THEN sickrule.max_accrual_per_year ELSE aggr.max_accrual_per_year END,
		aggr.employee_min_work_hours=CASE WHEN aggr.employee_min_work_hours IS NULL THEN sickrule.employee_min_work_hours ELSE aggr.employee_min_work_hours END,
		aggr.employee_min_work_days=CASE WHEN aggr.employee_min_work_days IS NULL THEN sickrule.employee_min_work_days ELSE aggr.employee_min_work_days END,
		aggr.wait_period_days=CASE WHEN aggr.wait_period_days IS NULL THEN sickrule.wait_period_days ELSE aggr.wait_period_days END,
		aggr.isforceeligibility=CASE WHEN aggr.isforceeligibility IS NULL THEN sickrule.isforceeligibility ELSE aggr.isforceeligibility END,
		aggr.is_balance_carry_over=CASE WHEN aggr.is_balance_carry_over IS NULL THEN sickrule.is_balance_carry_over ELSE aggr.is_balance_carry_over END,
		aggr.balance_carry_over_cap=CASE WHEN aggr.balance_carry_over_cap IS NULL THEN sickrule.balance_carry_over_cap ELSE aggr.balance_carry_over_cap END,
		aggr.employee_min_weekly_work_hours= CASE WHEN aggr.employee_min_weekly_work_hours IS NULL THEN sickrule.employee_min_weekly_work_hours ELSE aggr.employee_min_weekly_work_hours END,
		aggr.min_employees_count=CASE WHEN aggr.min_employees_count IS NULL THEN sickrule.min_employees_count ELSE aggr.min_employees_count END,
		aggr.max_employee_count=CASE WHEN aggr.max_employee_count IS NULL THEN sickrule.max_employee_count ELSE aggr.max_employee_count END,
		aggr.accrual_min_hours=CASE WHEN aggr.accrual_min_hours IS NULL THEN sickrule.accrual_min_hours ELSE aggr.accrual_min_hours END,
		aggr.accrual_rate=CASE WHEN aggr.accrual_rate IS NULL THEN sickrule.accrual_rate ELSE aggr.accrual_rate END,
		aggr.is_payout=CASE WHEN aggr.is_payout IS NULL THEN sickrule.is_payout ELSE aggr.is_payout END,
		aggr.is_show_on_check_stub=CASE WHEN aggr.is_show_on_check_stub IS NULL THEN sickrule.is_show_on_check_stub ELSE aggr.is_show_on_check_stub END,
		aggr.available_balance_cap=CASE WHEN aggr.available_balance_cap IS NULL THEN sickrule.available_balance_cap ELSE aggr.available_balance_cap END
		FROM #tmp_aagrt aggr
		JOIN #tmp_sick_accrual_rule sickrule ON aggr.Client_Employee_Sick_Time_Accrual_Id=sickrule.Client_Employee_Sick_Time_Accrual_Id
		WHERE sickrule.is_deleted=0 AND sickrule.is_active=1 AND sickrule.record_type='Client_Employee'
		AND (
		aggr.is_carry_on_rehire IS NULL OR
		aggr.rehired_days IS NULL OR
		aggr.front_load_hours IS NULL OR
		aggr.max_accrual_per_year IS NULL OR
		aggr.employee_min_work_hours IS NULL OR
		aggr.employee_min_work_days IS NULL OR
		aggr.wait_period_days IS NULL OR
		aggr.isforceeligibility IS NULL OR
		aggr.is_balance_carry_over IS NULL OR
		aggr.balance_carry_over_cap IS NULL OR
		aggr.employee_min_weekly_work_hours IS NULL OR
		aggr.min_employees_count IS NULL OR
		aggr.max_employee_count IS NULL OR
		aggr.accrual_min_hours IS NULL OR
		aggr.accrual_rate IS NULL OR
		aggr.is_payout IS NULL OR
		aggr.is_show_on_check_stub IS NULL OR
        aggr.available_balance_cap IS NULL
		)
		
		UPDATE aggr SET aggr.is_carry_on_rehire=CASE WHEN aggr.is_carry_on_rehire IS NULL THEN sickrule.is_carry_on_rehire ELSE aggr.is_carry_on_rehire END,
		aggr.rehired_days=CASE WHEN aggr.rehired_days IS NULL THEN sickrule.rehired_days ELSE aggr.rehired_days END,
		aggr.front_load_hours=CASE WHEN aggr.front_load_hours IS NULL THEN sickrule.front_load_hours ELSE aggr.front_load_hours END,
		aggr.max_accrual_per_year=CASE WHEN aggr.max_accrual_per_year IS NULL THEN sickrule.max_accrual_per_year ELSE aggr.max_accrual_per_year END,
		aggr.employee_min_work_hours=CASE WHEN aggr.employee_min_work_hours IS NULL THEN sickrule.employee_min_work_hours ELSE aggr.employee_min_work_hours END,
		aggr.employee_min_work_days=CASE WHEN aggr.employee_min_work_days IS NULL THEN sickrule.employee_min_work_days ELSE aggr.employee_min_work_days END,
		aggr.wait_period_days=CASE WHEN aggr.wait_period_days IS NULL THEN sickrule.wait_period_days ELSE aggr.wait_period_days END,
		aggr.isforceeligibility=CASE WHEN aggr.isforceeligibility IS NULL THEN sickrule.isforceeligibility ELSE aggr.isforceeligibility END,
		aggr.is_balance_carry_over=CASE WHEN aggr.is_balance_carry_over IS NULL THEN sickrule.is_balance_carry_over ELSE aggr.is_balance_carry_over END,
		aggr.balance_carry_over_cap=CASE WHEN aggr.balance_carry_over_cap IS NULL THEN sickrule.balance_carry_over_cap ELSE aggr.balance_carry_over_cap END,
		aggr.employee_min_weekly_work_hours= CASE WHEN aggr.employee_min_weekly_work_hours IS NULL THEN sickrule.employee_min_weekly_work_hours ELSE aggr.employee_min_weekly_work_hours END,
		aggr.min_employees_count=CASE WHEN aggr.min_employees_count IS NULL THEN sickrule.min_employees_count ELSE aggr.min_employees_count END,
		aggr.max_employee_count=CASE WHEN aggr.max_employee_count IS NULL THEN sickrule.max_employee_count ELSE aggr.max_employee_count END,
		aggr.accrual_min_hours=CASE WHEN aggr.accrual_min_hours IS NULL THEN sickrule.accrual_min_hours ELSE aggr.accrual_min_hours END,
		aggr.accrual_rate=CASE WHEN aggr.accrual_rate IS NULL THEN sickrule.accrual_rate ELSE aggr.accrual_rate END,
		aggr.is_payout=CASE WHEN aggr.is_payout IS NULL THEN sickrule.is_payout ELSE aggr.is_payout END,
		aggr.is_show_on_check_stub=CASE WHEN aggr.is_show_on_check_stub IS NULL THEN sickrule.is_show_on_check_stub ELSE aggr.is_show_on_check_stub END,
		aggr.available_balance_cap=CASE WHEN aggr.available_balance_cap IS NULL THEN sickrule.available_balance_cap ELSE aggr.available_balance_cap END
		FROM #tmp_aagrt aggr
		JOIN #tmp_sick_accrual_rule sickrule ON aggr.Client_Sick_Time_Rule_Id=sickrule.Client_Sick_Time_Rule_Id
		WHERE sickrule.is_deleted=0 AND sickrule.is_active=1 AND sickrule.record_type='Client'
		AND (
		aggr.is_carry_on_rehire IS NULL OR
		aggr.rehired_days IS NULL OR
		aggr.front_load_hours IS NULL OR
		aggr.max_accrual_per_year IS NULL OR
		aggr.employee_min_work_hours IS NULL OR
		aggr.employee_min_work_days IS NULL OR
		aggr.wait_period_days IS NULL OR
		aggr.isforceeligibility IS NULL OR
		aggr.is_balance_carry_over IS NULL OR
		aggr.balance_carry_over_cap IS NULL OR
		aggr.employee_min_weekly_work_hours IS NULL OR
		aggr.min_employees_count IS NULL OR
		aggr.max_employee_count IS NULL OR
		aggr.accrual_min_hours IS NULL OR
		aggr.accrual_rate IS NULL OR
		aggr.is_payout IS NULL OR
		aggr.is_show_on_check_stub IS NULL OR
        aggr.available_balance_cap IS NULL
		)
		
		UPDATE aggr SET aggr.is_carry_on_rehire=CASE WHEN aggr.is_carry_on_rehire IS NULL THEN sickrule.is_carry_on_rehire ELSE aggr.is_carry_on_rehire END,
		aggr.rehired_days=CASE WHEN aggr.rehired_days IS NULL THEN sickrule.rehired_days ELSE aggr.rehired_days END,
		aggr.front_load_hours=CASE WHEN aggr.front_load_hours IS NULL THEN sickrule.front_load_hours ELSE aggr.front_load_hours END,
		aggr.max_accrual_per_year=CASE WHEN aggr.max_accrual_per_year IS NULL THEN sickrule.max_accrual_per_year ELSE aggr.max_accrual_per_year END,
		aggr.employee_min_work_hours=CASE WHEN aggr.employee_min_work_hours IS NULL THEN sickrule.employee_min_work_hours ELSE aggr.employee_min_work_hours END,
		aggr.employee_min_work_days=CASE WHEN aggr.employee_min_work_days IS NULL THEN sickrule.employee_min_work_days ELSE aggr.employee_min_work_days END,
		aggr.wait_period_days=CASE WHEN aggr.wait_period_days IS NULL THEN sickrule.wait_period_days ELSE aggr.wait_period_days END,
		aggr.isforceeligibility=CASE WHEN aggr.isforceeligibility IS NULL THEN sickrule.isforceeligibility ELSE aggr.isforceeligibility END,
		aggr.is_balance_carry_over=CASE WHEN aggr.is_balance_carry_over IS NULL THEN sickrule.is_balance_carry_over ELSE aggr.is_balance_carry_over END,
		aggr.balance_carry_over_cap=CASE WHEN aggr.balance_carry_over_cap IS NULL THEN sickrule.balance_carry_over_cap ELSE aggr.balance_carry_over_cap END,
		aggr.employee_min_weekly_work_hours= CASE WHEN aggr.employee_min_weekly_work_hours IS NULL THEN sickrule.employee_min_weekly_work_hours ELSE aggr.employee_min_weekly_work_hours END,
		aggr.min_employees_count=CASE WHEN aggr.min_employees_count IS NULL THEN sickrule.min_employees_count ELSE aggr.min_employees_count END,
		aggr.max_employee_count=CASE WHEN aggr.max_employee_count IS NULL THEN sickrule.max_employee_count ELSE aggr.max_employee_count END,
		aggr.accrual_min_hours=CASE WHEN aggr.accrual_min_hours IS NULL THEN sickrule.accrual_min_hours ELSE aggr.accrual_min_hours END,
		aggr.accrual_rate=CASE WHEN aggr.accrual_rate IS NULL THEN sickrule.accrual_rate ELSE aggr.accrual_rate END,
		aggr.is_payout=CASE WHEN aggr.is_payout IS NULL THEN sickrule.is_payout ELSE aggr.is_payout END,
		aggr.is_show_on_check_stub=CASE WHEN aggr.is_show_on_check_stub IS NULL THEN sickrule.is_show_on_check_stub ELSE aggr.is_show_on_check_stub END,
		aggr.available_balance_cap=CASE WHEN aggr.available_balance_cap IS NULL THEN sickrule.available_balance_cap ELSE aggr.available_balance_cap END
		FROM #tmp_aagrt aggr
		JOIN #tmp_sick_accrual_rule sickrule ON aggr.Rule_Id=sickrule.Rule_Id
		WHERE sickrule.is_deleted=0 AND sickrule.is_active=1 AND sickrule.record_type='Standard'
		AND (
		aggr.is_carry_on_rehire IS NULL OR
		aggr.rehired_days IS NULL OR
		aggr.front_load_hours IS NULL OR
		aggr.max_accrual_per_year IS NULL OR
		aggr.employee_min_work_hours IS NULL OR
		aggr.employee_min_work_days IS NULL OR
		aggr.wait_period_days IS NULL OR
		aggr.isforceeligibility IS NULL OR
		aggr.is_balance_carry_over IS NULL OR
		aggr.balance_carry_over_cap IS NULL OR
		aggr.employee_min_weekly_work_hours IS NULL OR
		aggr.min_employees_count IS NULL OR
		aggr.max_employee_count IS NULL OR
		aggr.accrual_min_hours IS NULL OR
		aggr.accrual_rate IS NULL OR
		aggr.is_payout IS NULL OR
		aggr.is_show_on_check_stub IS NULL OR
        aggr.available_balance_cap IS NULL
		)

		
      SELECT    DISTINCT
                aggr.employeeaccrualid,aggr.Pool_Accrual_Id,
                aggr.eoremployeeid,
                aggr.clientid,
                aggr.rule_id,aggr.Client_Sick_Time_Rule_Id,aggr.Client_Employee_Sick_Time_Accrual_Id,aggr.Pool_Sick_Time_Accrual_Rule_Id,aggr.Client_Sick_Time_Pool_Id,
                aggr.workstate,
                aggr.city,
                aggr.totalworkedhours AS totalworkedhours,
                CONVERT(DECIMAL(18, 6), IIF(aggr.front_load_hours > 0, (CASE
                                                                         WHEN aggr.max_accrual_per_year > 0
                                                                              AND aggr.front_load_hours >= aggr.max_accrual_per_year THEN
                                                                           aggr.max_accrual_per_year
                                                                         ELSE
                                                                           aggr.front_load_hours
                                                                       END), CASE
                                                                               WHEN (aggr.is_carry_on_rehire = 1
                                                                                     AND DATEDIFF(DAY, aggr.prevworkeddate, ISNULL(rgp.first_start_date, aggr.lastworkeddate)) > aggr.rehired_days) THEN
                                                                                 IIF(aggr.calculated_sick_time > aggr.max_accrual_per_year
                                                                                     AND aggr.max_accrual_per_year > 0,
                                                                                 aggr.max_accrual_per_year,
                                                                                 aggr.calculated_sick_time)
                                                                               WHEN aggr.max_accrual_per_year > 0
                                                                                    AND (maxreachedemp.total_sick_time_availble
                                                                                         + IIF(/*this is for reduced work hours in adjustment batches*/aggr.calculated_sick_time<0,
                                                                                         aggr.calculated_sick_time,
                                                                                         0) +
                                                                                         + IIF( maxreachedemp.prev_year_sick_time_available < 0, 0, maxreachedemp.prev_year_sick_time_available) >=
                                                                                         aggr.max_accrual_per_year) THEN
                                                                                 0
                                                                               ELSE
                                                                                 CASE
                                                                                   WHEN aggr.max_accrual_per_year > 0
                                                                                        AND (aggr.prevyearsicktimeavailable >= aggr.max_accrual_per_year)
                                                                                 THEN
                                                                                     0
                                                                                   WHEN aggr.max_accrual_per_year > 0
                                                                                        AND (aggr.calculated_sick_time
                                                                                             + aggr.prevyearsicktimeavailable >= aggr.max_accrual_per_year)
                                                                                 THEN
                                                                                     IIF(aggr.max_accrual_per_year > aggr.prevyearsicktimeavailable,
                                                                                     IIF(aggr.prevyearsicktimeavailable < 0, aggr.max_accrual_per_year, aggr.max_accrual_per_year - (
                                                                                     ISNULL(aggr.prevyearsicktimeavailable, 0)
                                                                                     + ISNULL(
                                                                                     sprocess.total_sick_time_availble, 0))), 0)
                                                                                   ELSE
                                                                                     aggr.calculated_sick_time
                                                                                 END
                                                                             END)) AS totalsicktimeavailable,
                CASE
                  WHEN ((aggr.is_carry_on_rehire = 1)
                        AND rgp.dg > aggr.rehired_days) THEN
                    aggr.currentworkdays
                  ELSE
                    aggr.employeeworkdays
                END AS employeeworkdays,
                aggr.lastworkeddate,
                aggr.lastpaiddate,
                CONVERT(DECIMAL(18, 6), CASE
                                          WHEN (aggr.is_carry_on_rehire = 1
                                                AND DATEDIFF(DAY, aggr.prevworkeddate, ISNULL(rgp.first_start_date, aggr.lastworkeddate)) > aggr.rehired_days) THEN
                                            aggr.currentsicktimetaken
                                          ELSE
                                            aggr.totalsicktimetaken
                                        END) AS totalsicktimetaken,
                aggr.max_accrual_per_year AS max_accrual_per_year,
                aggr.currenttotal,
                CONVERT(DECIMAL(18, 6), IIF(aggr.front_load_hours > 0, 0, (CASE
                                                                            WHEN (aggr.is_carry_on_rehire = 1
                                                                                  AND DATEDIFF(DAY, aggr.prevworkeddate, ISNULL(rgp.first_start_date, aggr.lastworkeddate)) > aggr.rehired_days) THEN
                                                                              0
                                                                            ELSE
                                                                              aggr.prevyearsicktimeavailable
                                                                          END))) AS prevyearsicktimeavailable,
                CASE
                  WHEN (aggr.employee_min_work_hours > 0
                         OR aggr.employee_min_work_days > 0
                         OR aggr.wait_period_days > 0)
                       AND ((IIF(ISNULL(ovl.is_only_void,0)=1,0,ISNULL(aggr.empTotalWorkedHrs, 0))
                             + COALESCE(aggr.prevhours, 0) < aggr.employee_min_work_hours) -- min work hours
                             OR (ISNULL(aggr.employeeworkdays, 0) < aggr.employee_min_work_days) -- min work Days
                             OR (DATEDIFF(DAY, aggr.firstworkeddate, GETDATE()) < aggr.wait_period_days)--Wait period					   
                           )
                       AND (aggr.isforceeligibility = 0) THEN -- Rehire days
                    0
                  ELSE
                    1
                END AS isEligible,
                0 AS partialHours,
                CASE
                  WHEN (aggr.is_carry_on_rehire = 1
                        AND DATEDIFF(DAY, rgp.last_worked_date, rgp.first_start_date) > aggr.rehired_days) THEN
                    1
                  ELSE
                    0
                END AS isRehire,
                CASE
                  WHEN ((aggr.is_carry_on_rehire = 1)
                        AND rgp.dg > aggr.rehired_days) THEN
                    aggr.rehiredate
                  ELSE
                    NULL
                END AS rehireDate,
                aggr.is_balance_carry_over,
                aggr.balance_carry_over_cap,
				aggr.employee_min_work_hours,
				aggr.employee_min_work_days,
				aggr.is_carry_on_rehire,
				aggr.rehired_days,
				aggr.wait_period_days,
				aggr.front_load_hours,
				aggr.isforceeligibility,
             aggr.employee_min_weekly_work_hours,
             aggr.min_employees_count,
             aggr.max_employee_count,
             aggr.accrual_min_hours,
             aggr.accrual_rate,
             aggr.is_payout,
             aggr.is_show_on_check_stub,
             aggr.available_balance_cap,aggr.firstWorkedDate,aggr.empTotalWorkedHrs,aggr.is_pool
      INTO      #tmp_f_data
      FROM      #tmp_aagrt aggr
      LEFT JOIN CapsPay.Sick_Time_Accrual_Processed_Data sprocess ON aggr.clientid = sprocess.client_id
                                                                     AND aggr.eoremployeeid = sprocess.eor_employee_id
                                                                     AND sprocess.rule_id = aggr.rule_id
      LEFT JOIN #tmp_for_rehiregapcheck rgp ON aggr.eoremployeeid = rgp.eor_employee_id
                                               AND rgp.client_id = aggr.clientid
                                               AND aggr.rule_id = rgp.rule_id
      LEFT JOIN (SELECT DISTINCT
                        sp.client_id,
                        sp.eor_employee_id,
                        sp.rule_id,
                        sp.total_sick_time_availble,
                        sp.total_sick_time_taken,
                        sp.prev_year_sick_time_available
                 FROM   CapsPay.Sick_Time_Accrual_Processed_History_Data sp
                 JOIN   (SELECT sph.client_id,
                                sph.eor_employee_id,
                                sph.rule_id,
                                MAX(sph.processeed_history_id) AS Processeed_History_Id
                         FROM   CapsPay.Sick_Time_Accrual_Processed_History_Data sph
                         WHERE  YEAR(sph.last_worked_date) = (SELECT CASE
                                                                       WHEN iteration = 1
                                                                            AND prev_data = 1 THEN
                                                                         preyear
                                                                       ELSE
                                                                         curyear
                                                                     END
                                                              FROM   #tmpyear)
                         GROUP  BY
                          sph.client_id,
                          sph.eor_employee_id,
                          sph.rule_id) AS a ON a.processeed_history_id = sp.processeed_history_id
                 JOIN   #tmp_aagrt aggrt ON aggrt.rule_id = sp.rule_id
                                            AND aggrt.city = sp.city
                                            AND aggrt.workstate = sp.work_state
                                            AND aggrt.eoremployeeid = sp.eor_employee_id
                                            AND aggrt.clientid = sp.client_id
											AND aggrt.Rule_Id=sp.rule_id
                ) AS maxreachedemp ON maxreachedemp.client_id = aggr.clientid
                                      AND maxreachedemp.eor_employee_id = aggr.eoremployeeid
                                      AND maxreachedemp.rule_id = aggr.rule_id
	 LEFT JOIN #onliy_void_list ovl ON ovl.eor_employee_id=aggr.eorEmployeeId AND ovl.client_id=aggr.clientId AND ovl.rule_id=aggr.Rule_Id
	 WHERE aggr.is_pool=0	 
	 
      SELECT fdt.*,
             ROW_NUMBER()
               OVER (
                 ORDER BY ISNULL(Pool_Sick_Time_Accrual_Rule_Id, 0) DESC,ISNULL(client_employee_sick_time_accrual_id, 0) DESC,ISNULL(client_sick_time_rule_id, 0) DESC,ISNULL(Rule_Id, 0) DESC) AS row_num
      INTO   #tmp_pre_final_data
      FROM   #tmp_f_data fdt
	  
	  UPDATE pf SET pf.Pool_Sick_Time_Accrual_Rule_Id=ipf.Pool_Sick_Time_Accrual_Rule_Id
	  FROM #tmp_pre_final_data pf
	  JOIN #tmp_pre_final_data ipf ON ipf.Rule_Id = pf.Rule_Id AND ipf.eorEmployeeId = pf.eorEmployeeId AND ipf.clientId = pf.clientId
	  WHERE pf.Pool_Sick_Time_Accrual_Rule_Id IS NULL AND ipf.Pool_Sick_Time_Accrual_Rule_Id IS NOT NULL

	  UPDATE pf SET pf.Client_Sick_Time_Rule_Id=ipf.Client_Sick_Time_Rule_Id
	  FROM #tmp_pre_final_data pf
	  JOIN #tmp_pre_final_data ipf ON ipf.Rule_Id = pf.Rule_Id AND ipf.eorEmployeeId = pf.eorEmployeeId AND ipf.clientId = pf.clientId
	  WHERE pf.Client_Sick_Time_Rule_Id IS NULL AND ipf.Client_Sick_Time_Rule_Id IS NOT NULL

	  
	  SELECT MAX(COALESCE(f.Pool_Sick_Time_Accrual_Rule_Id,f.Client_Employee_Sick_Time_Accrual_Id,f.Client_Sick_Time_Rule_Id,0)) AS hrule_id,f.Client_Sick_Time_Pool_Id,f.Rule_Id,f.clientId,f.eorEmployeeId,
	  SUM(f.totalworkedhours) AS totalworkedhours,SUM(f.totalsicktimeavailable) AS totalsicktimeavailable,SUM(f.totalsicktimetaken) AS totalsicktimetaken,
	  NULL AS available_balance_cap,
	  NULL AS is_show_on_check_stub,
	  NULL AS is_payout,
	  CONVERT(DECIMAL(18,6),NULL) AS accrual_rate,
	  CONVERT(DECIMAL(18,6),NULL) AS accrual_min_hours,
	  NULL AS max_employee_count,
	  NULL AS min_employees_count,
	  CONVERT(DECIMAL(18,6),NULL) AS employee_min_weekly_work_hours,
	  NULL AS isforceeligibility,
	  CONVERT(DECIMAL(18,6),NULL) AS front_load_hours,
	  CONVERT(DECIMAL(18,6),NULL) AS wait_period_days,
	  NULL AS rehired_days,
	  NULL AS is_carry_on_rehire,
	  NULL AS employee_min_work_days,
	  CONVERT(DECIMAL(18,6),NULL) AS employee_min_work_hours,
	  CONVERT(DECIMAL(18,6),NULL) AS balance_carry_over_cap,
	  NULL AS is_balance_carry_over,
	  CONVERT(DATE, NULL) AS rehireDate,
	  NULL AS isRehire,
	  CONVERT(DECIMAL(18,6),NULL) AS partialHours,
	  NULL AS isEligible,
	  CONVERT(DECIMAL(18,6),NULL) AS prevyearsicktimeavailable,
	  CONVERT(DECIMAL(18,6),NULL) AS currentTotal,
	  NULL AS max_accrual_per_year,
	  CONVERT(DATE, NULL) AS lastPaidDate,
	  CONVERT(DATE,NULL) AS lastWorkedDate,
	  NULL AS employeeworkdays,
	  CONVERT(VARCHAR(50),NULL) as city,
	  CONVERT(VARCHAR(50),NULL) AS workState,
	  NULL AS employeeaccrualid,
	  CONVERT(DATE,NULL) AS First_Worked_Date,
	  CONVERT(DECIMAL(18,6),NULL) AS All_Years_Worked_Hours,f.is_pool
	  INTO #tmp_final_data
	  FROM #tmp_pre_final_data f
	  GROUP BY --COALESCE(f.Client_Employee_Sick_Time_Accrual_Id,f.Client_Sick_Time_Rule_Id,0),
	  f.Rule_Id,f.clientId,f.eorEmployeeId,f.Client_Sick_Time_Pool_Id,f.is_pool


		UPDATE ft SET 
		  ft.available_balance_cap=pft.available_balance_cap,
		  ft.is_show_on_check_stub=pft.is_show_on_check_stub,
		  ft.is_payout=pft.is_payout,
		  ft.accrual_rate=pft.accrual_rate,
		  ft.accrual_min_hours=pft.accrual_min_hours,
		  ft.max_employee_count=pft.max_employee_count,
		  ft.min_employees_count=pft.min_employees_count,
		  ft.employee_min_weekly_work_hours=pft.employee_min_weekly_work_hours,
		  ft.isforceeligibility=pft.isforceeligibility,
		  ft.front_load_hours=pft.front_load_hours,
		  ft.wait_period_days=pft.wait_period_days,
		  ft.rehired_days=pft.rehired_days,
		  ft.is_carry_on_rehire=pft.is_carry_on_rehire,
		  ft.employee_min_work_days=pft.employee_min_work_days,
		  ft.employee_min_work_hours=pft.employee_min_work_hours,
		  ft.balance_carry_over_cap=pft.balance_carry_over_cap,
		  ft.is_balance_carry_over=pft.is_balance_carry_over,
		  ft.rehireDate=pft.rehireDate,
		  ft.isRehire=pft.isRehire,
		  ft.partialHours=pft.partialHours,
		  ft.isEligible=pft.isEligible,
		  ft.prevyearsicktimeavailable=pft.prevyearsicktimeavailable,
		  ft.currentTotal=pft.currentTotal,
		  ft.max_accrual_per_year=pft.max_accrual_per_year,
		  ft.lastPaidDate=pft.lastPaidDate,
		  ft.lastWorkedDate=pft.lastWorkedDate,
		  ft.employeeworkdays=pft.employeeworkdays,
		  ft.city=pft.city,
		  ft.workState=pft.workState,
		  ft.employeeaccrualid=pft.employeeaccrualid,
		  ft.First_Worked_Date=pft.firstWorkedDate,
		  ft.All_Years_Worked_Hours=pft.empTotalWorkedHrs
		FROM #tmp_final_data ft
		JOIN #tmp_pre_final_data pft ON pft.Rule_Id = ft.Rule_Id
		AND pft.eorEmployeeId = ft.eorEmployeeId
		AND (pft.clientId = ft.clientId AND pft.is_pool = ft.is_pool AND pft.is_pool=0) OR (pft.is_pool=1 AND pft.is_pool = ft.is_pool)
		AND ft.hrule_id=COALESCE(pft.Pool_Sick_Time_Accrual_Rule_Id,pft.Client_Employee_Sick_Time_Accrual_Id,pft.Client_Sick_Time_Rule_Id,0)
		AND pft.Rule_Id = ft.Rule_Id
		
      CREATE INDEX IX_#tmp_final_data_employeeaccrualid
        ON #tmp_final_data(employeeaccrualid)

      CREATE INDEX IX_#tmp_final_data_Rule_Id
        ON #tmp_final_data(rule_id)

      SELECT calcData.rehiredate,
             calcData.isrehire,
             calcData.partialhours,
             calcData.iseligible,
             calcData.prevyearsicktimeavailable,
             calcData.currenttotal,
             calcData.max_accrual_per_year AS calcData_max_accrual_per_year,
             calcData.totalsicktimetaken,
             calcData.lastpaiddate,
             calcData.lastworkeddate,
             calcData.employeeworkdays,
             CASE
               WHEN calcData.totalsicktimeavailable < 0 THEN
                 IIF(calcData.totalsicktimeavailable * -1 > calcData.max_accrual_per_year, -1 * calcData.max_accrual_per_year, calcData.totalsicktimeavailable)
               ELSE
                 calcData.totalsicktimeavailable
             END AS totalsicktimeavailable,
             calcData.totalworkedhours,
             calcData.city AS calcData_city,
             calcData.workstate,
             calcData.rule_id AS calcData_rule_id,
             calcData.clientid AS calcData_clientid,
             calcData.eoremployeeid AS calcData_eoremployeeid,
             calcData.employeeaccrualid AS calcData_employeeaccrualid,
             procData.total_worked_hours,
             procData.total_sick_time_availble,
             procData.total_sick_time_taken,
             procData.prev_year_sick_time_available,
             procData.partial_hours,
             procData.employee_accrual_id AS procData_employeeaccrualid,
             procData.rule_id AS procData_rule_id,
             procData.eor_employee_id AS procData_eoremployeeid,
             procData.client_id AS procData_clientid,
             calcData.rule_id AS rle_rule_id,
             calcData.workState AS state,
             calcData.city AS rle_city,
             --calcData.effective_date,
             calcData.employee_min_work_hours,
             calcData.employee_min_work_days,
             calcData.employee_min_weekly_work_hours,
             calcData.min_employees_count,
             calcData.max_employee_count,
             calcData.accrual_min_hours,
             calcData.accrual_rate,
             calcData.max_accrual_per_year AS rle_max_accrual_per_year,
             calcData.is_balance_carry_over,
             calcData.is_payout,
             calcData.is_carry_on_rehire,
             calcData.rehired_days,
             calcData.wait_period_days,
             calcData.is_show_on_check_stub,
             calcData.balance_carry_over_cap,
             calcData.available_balance_cap,
             calcData.front_load_hours,
             --calcData.is_active,
             --calcData.is_deleted,
             calcData.clientid AS rle_clientid,
             calcData.eoremployeeid AS rle_eoremployeeid,
             calcData.isforceeligibility,/*
             calcData.client_sick_time_rule_id,
             calcData.client_employee_sick_time_accrual_id*/
             ROW_NUMBER()
               OVER (
                 ORDER BY calcData.hrule_id DESC) AS rowNum,
				 calcData.First_Worked_Date,
				 calcData.All_Years_Worked_Hours,calcData.Client_Sick_Time_Pool_Id
      INTO   #tmp_final_raw_data
      FROM   CapsPay.Sick_Time_Accrual_Processed_Data procData
      JOIN   #tmp_final_data calcData ON procData.employee_accrual_id = calcData.employeeaccrualid
                                         AND calcData.employeeaccrualid IS NOT NULL
      WHERE  procData.is_deleted = 0 AND calcData.is_pool=0

      UPDATE procData
      SET    procData.Total_Worked_Hours = IIF(rdata.isrehire = 1, rdata.totalworkedhours, procData.total_worked_hours
                                                                                           + rdata.totalworkedhours),
             procData.Total_Sick_Time_Availble = IIF(rdata.front_load_hours > 0, CASE
                                                                                   WHEN rdata.calcdata_max_accrual_per_year > 0
                                                                                        AND rdata.front_load_hours >= rdata.calcdata_max_accrual_per_year THEN
                                                                                     rdata.calcdata_max_accrual_per_year
                                                                                   ELSE
                                                                                     rdata.front_load_hours
                                                                                 END, IIF(rdata.isrehire = 0, IIF((procData.total_sick_time_availble
                                                                                                                   + rdata.totalsicktimeavailable
                                                                                                                   + prevyearsicktimeavailable) > rdata.calcdata_max_accrual_per_year
                                                                                                                  AND rdata.calcdata_max_accrual_per_year > 0
                                                                                                                  AND (procData.total_sick_time_availble
                                                                                                                       + rdata.totalsicktimeavailable) < rdata.calcdata_max_accrual_per_year,
																													   IIF(procData.prev_year_sick_time_available>rdata.calcdata_max_accrual_per_year,0,
                                                                                                              procData.total_sick_time_availble + (rdata.calcdata_max_accrual_per_year -
                                                                                                                                                   (procData.total_sick_time_availble
                                                                                                                                                    + prevyearsicktimeavailable))),
                                                                                                              IIF((procData.total_sick_time_availble
                                                                                                                   + rdata.totalsicktimeavailable) > rdata.calcdata_max_accrual_per_year
                                                                                                                  AND rdata.calcdata_max_accrual_per_year > 0, rdata.calcdata_max_accrual_per_year,
                                                                                                              procData.total_sick_time_availble
                                                                                                              + rdata.totalsicktimeavailable)), rdata.totalsicktimeavailable)),
             procData.Total_Sick_Time_Taken = IIF(rdata.isrehire = 0, procData.total_sick_time_taken
                                                                      + rdata.totalsicktimetaken, rdata.totalsicktimetaken),
             procData.prev_year_sick_time_available = IIF(rdata.front_load_hours > 0, 0, IIF(rdata.isrehire = 0, procData.prev_year_sick_time_available, 0)),
             procData.Last_Worked_Date = rData.lastworkeddate,
             procData.Last_Paid_Date = rData.lastpaiddate,
             procData.Num_Worked_Days = rData.employeeworkdays,
             procData.Last_Run_Date = GETDATE(),
             procData.Is_Eligible = IIF(ISNULL(rdata.isforceeligibility, 0) = 1, 1, rdata.iseligible),
             procData.partial_hours = IIF(rdata.isrehire = 1, 0, procData.partial_hours),
             procData.rule_id = calcdata_rule_id,
             procData.processed_week_number = @V_Week_number,
             procData.tmp_id = 1,
             procData.Rehire_Date = ISNULL(rdata.rehiredate, procData.rehire_date),
			 procData.First_Worked_Date=rdata.First_Worked_Date,
			 procData.All_Years_Worked_Hours=rdata.All_Years_Worked_Hours
      FROM   CapsPay.Sick_Time_Accrual_Processed_Data procData
             JOIN #tmp_final_raw_data rdata ON rdata.procdata_employeeaccrualid = procData.employee_accrual_id
      WHERE  procData.is_deleted = 0
             AND YEAR(rdata.lastworkeddate) = (SELECT CASE
                                                        WHEN iteration = 1
                                                             AND prev_data = 1 THEN
                                                          preyear
                                                        ELSE
                                                          curyear
                                                      END
                                               FROM   #tmpyear)
             AND NOT EXISTS (SELECT 1
                             FROM   #tmpyear
                             WHERE  iteration = 1
                                    AND prev_data = 1)
									
									
      /* -- Update Existing Processed Data*/
      SET @V_Row_Count = @V_Row_Count + @@ROWCOUNT;
	  
      UPDATE procData
      SET    procData.Total_Sick_Time_Availble = IIF(rdata.front_load_hours > 0, rdata.front_load_hours, IIF(ISNULL(rdata.rle_max_accrual_per_year, 0) = 0, procData.total_sick_time_availble
                                                                                                                                                            + procData.partial_hours,
                                                                                                                IIF(procData.total_sick_time_availble
                                                                                                                    + procData.prev_year_sick_time_available
                                                                                                                    + procData.partial_hours <=
                                                                                                                    ISNULL(rdata.rle_max_accrual_per_year, 0),
                                                                                                                procData.total_sick_time_availble
                                                                                                                + procData.partial_hours,
                                                                                                                IIF(procData.total_sick_time_availble
                                                                                                                    + procData.prev_year_sick_time_available
                                                                                                                    + procData.partial_hours >
                                                                                                                    ISNULL(rdata.rle_max_accrual_per_year, 0)
                                                                                                                    AND procData.total_sick_time_availble
                                                                                                                        + procData.prev_year_sick_time_available <
                                                                                                                        ISNULL(rdata.rle_max_accrual_per_year, 0),
                                                                                                                procData.total_sick_time_availble + (
                                                                                                                ISNULL(rdata.rle_max_accrual_per_year, 0) - (
                                                                                                                procData.total_sick_time_availble
                                                                                                                + procData.prev_year_sick_time_available)),
                                                                                                                       ISNULL(rdata.rle_max_accrual_per_year, 0)))))
      FROM   CapsPay.Sick_Time_Accrual_Processed_Data procData
             JOIN #tmp_final_raw_data rdata ON rdata.procdata_employeeaccrualid = procData.employee_accrual_id
      WHERE  procData.is_deleted = 0
             AND YEAR(rData.lastworkeddate) = (SELECT CASE
                                                        WHEN iteration = 1
                                                             AND prev_data = 1 THEN
                                                          preyear
                                                        ELSE
                                                          curyear
                                                      END
                                               FROM   #tmpyear)
             AND NOT EXISTS (SELECT 1
                             FROM   #tmpyear
                             WHERE  iteration = 1
                                    AND prev_data = 1)
             AND ISNULL(procData.partial_hours, 0) > 0
             AND (procData.total_sick_time_availble
                  + procData.prev_year_sick_time_available) < ISNULL(rdata.rle_max_accrual_per_year, 0)

				  
				  
      UPDATE procData
      SET    procData.partial_hours = (((procData.total_worked_hours*rdata.accrual_rate) / (IIF(ISNULL(rdata.accrual_min_hours, 0) != 0, rdata.accrual_min_hours, 1))) - procData.total_sick_time_availble)
      FROM   CapsPay.Sick_Time_Accrual_Processed_Data procData
             JOIN #tmp_final_raw_data rdata ON rdata.procdata_employeeaccrualid = procData.employee_accrual_id
      WHERE  procData.is_deleted = 0
             AND YEAR(rdata.lastworkeddate) = (SELECT CASE
                                                        WHEN iteration = 1
                                                             AND prev_data = 1 THEN
                                                          preyear
                                                        ELSE
                                                          curyear
                                                      END
                                               FROM   #tmpyear)
             AND NOT EXISTS (SELECT 1
                             FROM   #tmpyear
                             WHERE  iteration = 1
                                    AND prev_data = 1);
									
      UPDATE procData
      SET    procData.Total_Sick_Time_Availble = IIF(rdata.front_load_hours > 0, rdata.front_load_hours, IIF(ISNULL(rdata.rle_max_accrual_per_year, 0) = 0, procData.total_sick_time_availble
                                                                                                                                                            + procData.partial_hours,
                                                                                                                IIF(procData.total_sick_time_availble
                                                                                                                    + procData.prev_year_sick_time_available
                                                                                                                    + procData.partial_hours <=
                                                                                                                    ISNULL(rdata.rle_max_accrual_per_year, 0),
                                                                                                                procData.total_sick_time_availble
                                                                                                                + procData.partial_hours,
                                                                                                                IIF(procData.total_sick_time_availble
                                                                                                                    + procData.prev_year_sick_time_available
                                                                                                                    + procData.partial_hours >
                                                                                                                    ISNULL(rdata.rle_max_accrual_per_year, 0)
                                                                                                                    AND procData.total_sick_time_availble
                                                                                                                        + procData.prev_year_sick_time_available <
                                                                                                                        ISNULL(rdata.rle_max_accrual_per_year, 0),
                                                                                                                procData.total_sick_time_availble + (
                                                                                                                ISNULL(rdata.rle_max_accrual_per_year, 0) - (
                                                                                                                procData.total_sick_time_availble
                                                                                                                + procData.prev_year_sick_time_available)),
                                                                                                                       ISNULL(rdata.rle_max_accrual_per_year, 0)))))
      FROM   CapsPay.Sick_Time_Accrual_Processed_Data procData
             JOIN #tmp_final_raw_data rdata ON rdata.procdata_employeeaccrualid = procData.employee_accrual_id
      WHERE  procData.is_deleted = 0
             AND YEAR(rdata.lastworkeddate) = (SELECT CASE
                                                        WHEN iteration = 1
                                                             AND prev_data = 1 THEN
                                                          preyear
                                                        ELSE
                                                          curyear
                                                      END
                                               FROM   #tmpyear)
             AND NOT EXISTS (SELECT 1
                             FROM   #tmpyear
                             WHERE  iteration = 1
                                    AND prev_data = 1)
             AND ISNULL(procData.partial_hours, 0) < 0;

      /***************************************************************************************************************************************************/
      UPDATE procData
      SET    procData.prev_year_sick_time_available = IIF(rdata.front_load_hours > 0, 0, CASE
                                                                                           WHEN rdata.isrehire = 1 THEN
                                                                                             IIF (rdata.is_balance_carry_over = 1
                                                                                                  AND ISNULL(rdata.balance_carry_over_cap, 0) > 0
                                                                                                  AND (rdata.totalsicktimeavailable - rdata.totalsicktimetaken) >=
                                                                                                      ISNULL(rdata.balance_carry_over_cap, 0)
                                                                                             ,
                                                                                             ISNULL(
                                                                                             rdata.balance_carry_over_cap, 0), (
                                                                                                                            rdata.totalsicktimeavailable - rdata.totalsicktimetaken))
                                                                                           ELSE
                                                                                             IIF (rdata.is_balance_carry_over = 1
                                                                                                  AND ISNULL(rdata.balance_carry_over_cap, 0) > 0
                                                                                                  AND ((procData.prev_year_sick_time_available
                                                                                                        + rdata.totalsicktimeavailable) - rdata.totalsicktimetaken) >=
                                                                                                      ISNULL(rdata.balance_carry_over_cap, 0)
                                                                                             ,
                                                                                             ISNULL(rdata.balance_carry_over_cap, 0), (
                                                                                                    (procData.prev_year_sick_time_available
                                                                                                     + rdata.totalsicktimeavailable) - rdata.totalsicktimetaken))
                                                                                         END),
             procData.Last_Worked_Date = IIF(rData.lastworkeddate > procData.last_worked_date, rData.lastworkeddate, procData.last_worked_date),
             procData.Last_Paid_Date = rData.lastpaiddate,
             procData.Num_Worked_Days = rData.employeeworkdays,
             procData.Last_Run_Date = GETDATE(),
             procData.Is_Eligible = IIF(ISNULL(rData.isforceeligibility, 0) = 1, 1, rData.iseligible),
             procData.tmp_id = 1,
             procData.Rehire_Date = ISNULL(rdata.rehiredate, procData.rehire_date),procData.First_Worked_Date=rdata.First_Worked_Date,procData.All_Years_Worked_Hours=rdata.All_Years_Worked_Hours
      FROM   CapsPay.Sick_Time_Accrual_Processed_Data procData
             JOIN #tmp_final_raw_data rdata ON rdata.procdata_employeeaccrualid = procData.employee_accrual_id
                                               AND rData.calcdata_employeeaccrualid IS NOT NULL
      WHERE  procData.is_deleted = 0
             AND YEAR(rData.lastworkeddate) = (SELECT CASE
                                                        WHEN iteration = 1
                                                             AND prev_data = 1 THEN
                                                          preyear
                                                        ELSE
                                                          curyear
                                                      END
                                               FROM   #tmpyear)
             AND EXISTS (SELECT 1
                         FROM   #tmpyear
                         WHERE  iteration = 1
                                AND prev_data = 1);

      SET @V_Row_Count = @V_Row_Count + @@ROWCOUNT;

      -- Load new Processed data
      INSERT INTO CapsPay.Sick_Time_Accrual_Processed_Data
                  (client_id,
                   eor_employee_id,
                   work_state,
                   city,
                   total_worked_hours,
                   total_sick_time_availble,
                   total_sick_time_taken,
                   last_worked_date,
                   last_paid_date,
                   rehire_date,
                   last_run_date,
                   num_worked_days,
                   is_eligible,
                   prev_year_sick_time_available,
                   partial_hours,
                   rule_id,
                   processed_week_number,
                   tmp_id,First_Worked_Date,All_Years_Worked_Hours)
      SELECT DISTINCT
             sickRule.clientid,
             sickRule.eoremployeeid,
             sickRule.workstate,
             sickRule.city,
             CASE
               WHEN EXISTS (SELECT 1
                            FROM   #tmpyear
                            WHERE  iteration = 1
                                   AND prev_data = 1) THEN
                 0
               ELSE
                 sickRule.totalworkedhours
             END AS totalworkedhours,
             CASE
               WHEN EXISTS (SELECT 1
                            FROM   #tmpyear
                            WHERE  iteration = 1
                                   AND prev_data = 1) THEN
                 0
               ELSE
                 sickRule.totalsicktimeavailable
             END AS totalsicktimeavailable,
             CASE
               WHEN EXISTS (SELECT 1
                            FROM   #tmpyear
                            WHERE  iteration = 1
                                   AND prev_data = 1) THEN
                 0
               ELSE
                 sickRule.totalsicktimetaken
             END AS totalsicktimetaken,
             sickRule.lastworkeddate,
             sickRule.lastpaiddate,
             sickRule.rehiredate,
             GETDATE(),
             sickRule.employeeworkdays,
             sickRule.iseligible,
             CASE
               WHEN EXISTS (SELECT 1
                            FROM   #tmpyear
                            WHERE  iteration = 1
                                   AND prev_data = 1) THEN
                 IIF (sickRule.is_balance_carry_over = 1
                      AND sickRule.balance_carry_over_cap > 0
                      AND (sickRule.totalsicktimeavailable - sickRule.totalsicktimetaken) >= sickRule.balance_carry_over_cap, sickRule.balance_carry_over_cap, (
                                                               sickRule.totalsicktimeavailable - sickRule.totalsicktimetaken))
               ELSE
                 prevyearsicktimeavailable
             END AS prevyearsicktimeavailable,
             0 AS partialHours,
             sickRule.rule_id,
             @V_Week_number,
             1,
			 sickRule.First_Worked_Date,sickRule.All_Years_Worked_Hours
      FROM   #tmp_final_data sickRule
      WHERE  sickRule.employeeaccrualid IS NULL AND sickRule.is_pool=0;

      SET @V_Row_Count = @V_Row_Count + @@ROWCOUNT;

      INSERT INTO CapsPay.Sick_Time_Accrual_Processed_History_Data
                  (client_id,
                   eor_employee_id,
                   work_state,
                   city,
                   total_worked_hours,
                   total_sick_time_availble,
                   total_sick_time_taken,
                   last_worked_date,
                   last_paid_date,
                   rehire_date,
                   last_run_date,
                   num_worked_days,
                   is_eligible,
                   prev_year_sick_time_available,
                   partial_hours,
                   rule_id,
                   is_deleted,
                   processed_week_number,First_Worked_Date,All_Years_Worked_Hours)
      SELECT    sickRule.clientid,
                sickRule.eoremployeeid,
                sickRule.workstate,
                sickRule.city,
                sickRule.totalworkedhours AS totalworkedhours,
                IIF (sickRule.front_load_hours > 0, sickRule.front_load_hours, sickRule.totalsicktimeavailable) AS totalsicktimeavailable,
                sickRule.totalsicktimetaken AS totalsicktimetaken,
                sickRule.lastworkeddate,
                sickRule.lastpaiddate,
                sickRule.rehiredate,
                GETDATE(),
                sickRule.employeeworkdays,
                IIF(ISNULL(sickRule.isforceeligibility, 0) = 1, 1, sickRule.iseligible),
                ISNULL(sickRule.prevyearsicktimeavailable, 0) AS prevyearsicktimeavailable,
                sickRule.partialhours,
                sickRule.rule_id,
                0,
                @V_Week_number,First_Worked_Date,All_Years_Worked_Hours
      FROM      #tmp_final_data sickRule
      WHERE     CASE
                  WHEN EXISTS (SELECT 1
                               FROM   #tmpyear
                               WHERE  iteration = 1
                                      AND prev_data = 1) THEN
                    1
                  ELSE
                    0
                END = 1 AND sickRule.is_pool=0;

      INSERT INTO CapsPay.Sick_Time_Accrual_Processed_History_Data
                  (client_id,
                   eor_employee_id,
                   work_state,
                   city,
                   total_worked_hours,
                   total_sick_time_availble,
                   total_sick_time_taken,
                   last_worked_date,
                   last_paid_date,
                   rehire_date,
                   last_run_date,
                   num_worked_days,
                   is_eligible,
                   prev_year_sick_time_available,
                   partial_hours,
                   rule_id,
                   is_deleted,
                   processed_week_number,First_Worked_Date,All_Years_Worked_Hours)
      SELECT    sp.Client_Id,
                sp.Eor_Employee_Id,
                sp.Work_State,
                sp.City,
                sp.Total_Worked_Hours AS totalworkedhours,
                sp.Total_Sick_Time_Availble AS totalsicktimeavailable,
                sp.Total_Sick_Time_Taken AS totalsicktimetaken,
                sp.Last_Worked_Date,
                sp.Last_Paid_Date,
                sp.Rehire_Date,
                sp.Last_Run_Date,
                sp.Num_Worked_Days,
                sp.Is_Eligible,
                sp.prev_year_sick_time_available AS prevyearsicktimeavailable,
                sp.partial_hours,
                sp.rule_id,
                0,
                @V_Week_number,sp.First_Worked_Date,sp.All_Years_Worked_Hours
      FROM      #tmp_final_data sickRule
	  JOIN CapsPay.Sick_Time_Accrual_Processed_Data sp ON sp.Eor_Employee_Id=sickRule.eorEmployeeId AND sp.rule_id = sickRule.Rule_Id AND sp.Client_Id=sickRule.clientId
      WHERE     CASE
                  WHEN EXISTS (SELECT 1
                               FROM   #tmpyear
                               WHERE  iteration = 1
                                      AND prev_data = 1) THEN
                    1
                  ELSE
                    0
                END = 1;

      IF @V_Row_Count > 0
        BEGIN
            -- Maintain history
            INSERT INTO CapsPay.Sick_Time_Accrual_Processed_History_Data
                        (client_id,
                         eor_employee_id,
                         work_state,
                         city,
                         total_worked_hours,
                         total_sick_time_availble,
                         total_sick_time_taken,
                         last_worked_date,
                         last_paid_date,
                         rehire_date,
                         last_run_date,
                         num_worked_days,
                         is_eligible,
                         prev_year_sick_time_available,
                         partial_hours,
                         rule_id,
                         processed_week_number,First_Worked_Date,All_Years_Worked_Hours)
            SELECT DISTINCT
                   sp.client_id,
                   sp.eor_employee_id,
                   sp.work_state,
                   sp.city,
                   sp.total_worked_hours,
                   sp.total_sick_time_availble,
                   sp.total_sick_time_taken,
                   sp.last_worked_date,
                   sp.last_paid_date,
                   sp.rehire_date,
                   sp.last_run_date,
                   sp.num_worked_days,
                   sp.is_eligible,
                   sp.prev_year_sick_time_available,
                   sp.partial_hours,
                   sp.rule_id,
                   @V_Week_number,sp.First_Worked_Date,sp.All_Years_Worked_Hours
            FROM   CapsPay.Sick_Time_Accrual_Processed_Data sp
            WHERE  sp.last_run_date = FORMAT(GETDATE(), 'yyyy-MM-dd')
                   AND sp.is_deleted = 0
                   AND ISNULL(sp.tmp_id, 0) = 1
                   AND CASE
                         WHEN EXISTS (SELECT 1
                                      FROM   #tmpyear
                                      WHERE  iteration = 2) THEN
                           1
                         ELSE
                           0
                       END = 1;			
		END	
------------------------------------------------------------------------------------------------------------------------
----------------------------------Pool Sick Time Start------------------------------------------------------------------
------------------------------------------------------------------------------------------------------------------------
      SELECT    DISTINCT
                aggr.employeeaccrualid,aggr.Pool_Accrual_Id,
                aggr.eoremployeeid,
                aggr.clientid,
                aggr.rule_id,aggr.Client_Sick_Time_Rule_Id,aggr.Client_Employee_Sick_Time_Accrual_Id,aggr.Pool_Sick_Time_Accrual_Rule_Id,aggr.Client_Sick_Time_Pool_Id,
                aggr.workstate,
                aggr.city,
                aggr.totalworkedhours AS totalworkedhours,
                CONVERT(DECIMAL(18, 6), IIF(aggr.front_load_hours > 0, (CASE
                                                                         WHEN aggr.max_accrual_per_year > 0
                                                                              AND aggr.front_load_hours >= aggr.max_accrual_per_year THEN
                                                                           aggr.max_accrual_per_year
                                                                         ELSE
                                                                           aggr.front_load_hours
                                                                       END), CASE
                                                                               WHEN (aggr.is_carry_on_rehire = 1
                                                                                     AND DATEDIFF(DAY, aggr.prevworkeddate, ISNULL(rgp.first_start_date, aggr.lastworkeddate)) > aggr.rehired_days) THEN
                                                                                 IIF(aggr.calculated_sick_time > aggr.max_accrual_per_year
                                                                                     AND aggr.max_accrual_per_year > 0,
                                                                                 aggr.max_accrual_per_year,
                                                                                 aggr.calculated_sick_time)
                                                                               WHEN aggr.max_accrual_per_year > 0
                                                                                    AND (pmaxreachedemp.total_sick_time_availble
                                                                                         + IIF(/*this is for reduced work hours in adjustment batches*/aggr.calculated_sick_time<0,
                                                                                         aggr.calculated_sick_time,
                                                                                         0) +
                                                                                         + IIF( pmaxreachedemp.prev_year_sick_time_available < 0, 0, pmaxreachedemp.prev_year_sick_time_available) >=
                                                                                         aggr.max_accrual_per_year) THEN
                                                                                 0
                                                                               ELSE
                                                                                 CASE
                                                                                   WHEN aggr.max_accrual_per_year > 0
                                                                                        AND (aggr.prevyearsicktimeavailable >= aggr.max_accrual_per_year)
                                                                                 THEN
                                                                                     0
                                                                                   WHEN aggr.max_accrual_per_year > 0
                                                                                        AND (aggr.calculated_sick_time
                                                                                             + aggr.prevyearsicktimeavailable >= aggr.max_accrual_per_year)
                                                                                 THEN
                                                                                     IIF(aggr.max_accrual_per_year > aggr.prevyearsicktimeavailable,
                                                                                     IIF(aggr.prevyearsicktimeavailable < 0, aggr.max_accrual_per_year, aggr.max_accrual_per_year - (
                                                                                     ISNULL(aggr.prevyearsicktimeavailable, 0)
                                                                                     + ISNULL(
                                                                                     psprocess.Total_Sick_Time_Availble, 0))), 0)
                                                                                   ELSE
                                                                                     aggr.calculated_sick_time
                                                                                 END
                                                                             END)) AS totalsicktimeavailable,
                CASE
                  WHEN ((aggr.is_carry_on_rehire = 1)
                        AND rgp.dg > aggr.rehired_days) THEN
                    poolmindays.numberOfWorkDays
                  ELSE
                    poolmindays.totalNumberOfWorkDays
                END AS employeeworkdays,
                aggr.lastworkeddate,
                aggr.lastpaiddate,
                CONVERT(DECIMAL(18, 6), CASE
                                          WHEN (aggr.is_carry_on_rehire = 1
                                                AND DATEDIFF(DAY, aggr.prevworkeddate, ISNULL(rgp.first_start_date, aggr.lastworkeddate)) > aggr.rehired_days) THEN
                                            aggr.currentsicktimetaken
                                          ELSE
                                            aggr.totalsicktimetaken
                                        END) AS totalsicktimetaken,
                aggr.max_accrual_per_year AS max_accrual_per_year,
                aggr.currenttotal,
                CONVERT(DECIMAL(18, 6), IIF(aggr.front_load_hours > 0, 0, (CASE
                                                                            WHEN (aggr.is_carry_on_rehire = 1
                                                                                  AND DATEDIFF(DAY, aggr.prevworkeddate, ISNULL(rgp.first_start_date, aggr.lastworkeddate)) > aggr.rehired_days) THEN
                                                                              0
                                                                            ELSE
                                                                              aggr.prevyearsicktimeavailable
                                                                          END))) AS prevyearsicktimeavailable,
                CASE
                  WHEN (aggr.employee_min_work_hours > 0
                         OR aggr.employee_min_work_days > 0
                         OR aggr.wait_period_days > 0)
                       AND ((IIF(ISNULL(ovl.is_only_void,0)=1,0,ISNULL(aggr.totalworkedhours, 0))
                             +  COALESCE(existpool.worked_hours,aggr.prevhours, 0) < aggr.employee_min_work_hours) -- min work hours
                             OR (COALESCE(CASE
											WHEN ((aggr.is_carry_on_rehire = 1)
													AND rgp.dg > aggr.rehired_days) THEN
												poolmindays.numberOfWorkDays
											ELSE
												poolmindays.totalNumberOfWorkDays
											END,aggr.employeeworkdays, 0) < aggr.employee_min_work_days) -- min work Days
                             OR (DATEDIFF(DAY, aggr.firstworkeddate, GETDATE()) < aggr.wait_period_days)--Wait period					   
                           )
                       AND (aggr.isforceeligibility = 0) THEN -- Rehire days
                    0
                  ELSE
                    1
                END AS isEligible,
                0 AS partialHours,
                CASE
                  WHEN (aggr.is_carry_on_rehire = 1
                        AND DATEDIFF(DAY, rgp.last_worked_date, rgp.first_start_date) > aggr.rehired_days) THEN
                    1
                  ELSE
                    0
                END AS isRehire,
                CASE
                  WHEN ((aggr.is_carry_on_rehire = 1)
                        AND rgp.dg > aggr.rehired_days) THEN
                    aggr.rehiredate
                  ELSE
                    NULL
                END AS rehireDate,
                aggr.is_balance_carry_over,
                aggr.balance_carry_over_cap,
				aggr.employee_min_work_hours,
				aggr.employee_min_work_days,
				aggr.is_carry_on_rehire,
				aggr.rehired_days,
				aggr.wait_period_days,
				aggr.front_load_hours,
				aggr.isforceeligibility,
             aggr.employee_min_weekly_work_hours,
             aggr.min_employees_count,
             aggr.max_employee_count,
             aggr.accrual_min_hours,
             aggr.accrual_rate,
             aggr.is_payout,
             aggr.is_show_on_check_stub,
             aggr.available_balance_cap,aggr.firstWorkedDate,aggr.empTotalWorkedHrs,aggr.is_pool
      INTO      #tmp_f_pool_data
      FROM      #tmp_aagrt aggr
      LEFT JOIN CapsPay.Pool_Sick_Time_Accrual_Processed_Data psprocess ON aggr.Client_Sick_Time_Pool_Id = psprocess.Client_Sick_Time_Pool_Id
                                                                     AND aggr.eoremployeeid = psprocess.eor_employee_id
                                                                     AND psprocess.rule_id = aggr.rule_id
      LEFT JOIN #tmp_for_rehiregapcheck_pool rgp ON aggr.eoremployeeid = rgp.eor_employee_id
                                               AND rgp.client_sick_time_pool_id = aggr.client_sick_time_pool_id
                                               AND aggr.rule_id = rgp.rule_id
      LEFT JOIN (SELECT DISTINCT
                        sp.Client_Sick_Time_Pool_Id,
                        sp.eor_employee_id,
                        sp.rule_id,
                        sp.total_sick_time_availble,
                        sp.total_sick_time_taken,
                        sp.prev_year_sick_time_available
                 FROM   CapsPay.Pool_Sick_Time_Accrual_Processed_History_Data sp
                 JOIN   (SELECT sph.Client_Sick_Time_Pool_Id,
                                sph.eor_employee_id,
                                sph.rule_id,
                                MAX(sph.Pool_Processeed_History_Id) AS Pool_Processeed_History_Id
                         FROM   CapsPay.Pool_Sick_Time_Accrual_Processed_History_Data sph
                         WHERE  YEAR(sph.last_worked_date) = (SELECT CASE
                                                                       WHEN iteration = 1
                                                                            AND prev_data = 1 THEN
                                                                         preyear
                                                                       ELSE
                                                                         curyear
                                                                     END
                                                              FROM   #tmpyear)
                         GROUP  BY
                          sph.Client_Sick_Time_Pool_Id,
                          sph.eor_employee_id,
                          sph.rule_id) AS a ON a.Pool_Processeed_History_Id = sp.Pool_Processeed_History_Id
                 JOIN   #tmp_aagrt aggrt ON aggrt.rule_id = sp.rule_id
                                            AND aggrt.city = sp.city
                                            AND aggrt.workstate = sp.work_state
                                            AND aggrt.eoremployeeid = sp.eor_employee_id
                                            AND aggrt.Client_Sick_Time_Pool_Id = sp.Client_Sick_Time_Pool_Id
											AND aggrt.Rule_Id=sp.rule_id
                ) AS pmaxreachedemp ON pmaxreachedemp.Client_Sick_Time_Pool_Id = aggr.Client_Sick_Time_Pool_Id
                                      AND pmaxreachedemp.eor_employee_id = aggr.eoremployeeid
                                      AND pmaxreachedemp.rule_id = aggr.rule_id
	 LEFT JOIN #onliy_void_list ovl ON ovl.eor_employee_id=aggr.eorEmployeeId AND ovl.client_id=aggr.clientId AND ovl.rule_id=aggr.Rule_Id
	 LEFT JOIN #tmp_existing_hours_pool existpool ON existpool.client_sick_time_pool_id=aggr.client_sick_time_pool_id AND aggr.eorEmployeeId=existpool.eor_employee_id
	 AND existpool.rule_id=aggr.Rule_Id
	 LEFT JOIN #pool_work_days poolmindays ON aggr.client_sick_time_pool_id=poolmindays.client_sick_time_pool_id AND aggr.eorEmployeeId=poolmindays.eor_employee_id
	 AND aggr.Rule_Id=poolmindays.Rule_Id
	 WHERE aggr.is_pool=1

      SELECT fdt.*,
             ROW_NUMBER()
               OVER (
                 ORDER BY ISNULL(Pool_Sick_Time_Accrual_Rule_Id, 0) DESC,ISNULL(client_employee_sick_time_accrual_id, 0) DESC,ISNULL(client_sick_time_rule_id, 0) DESC,ISNULL(Rule_Id, 0) DESC) AS row_num
      INTO   #tmp_pre_pool_final_data
      FROM   #tmp_f_pool_data fdt
	  
	  UPDATE pf SET pf.Pool_Sick_Time_Accrual_Rule_Id=ipf.Pool_Sick_Time_Accrual_Rule_Id
	  FROM #tmp_pre_pool_final_data pf
	  JOIN #tmp_pre_pool_final_data ipf ON ipf.Rule_Id = pf.Rule_Id AND ipf.eorEmployeeId = pf.eorEmployeeId AND ipf.clientId = pf.clientId
	  WHERE pf.Pool_Sick_Time_Accrual_Rule_Id IS NULL AND ipf.Pool_Sick_Time_Accrual_Rule_Id IS NOT NULL

	  UPDATE pf SET pf.Client_Sick_Time_Rule_Id=ipf.Client_Sick_Time_Rule_Id
	  FROM #tmp_pre_pool_final_data pf
	  JOIN #tmp_pre_pool_final_data ipf ON ipf.Rule_Id = pf.Rule_Id AND ipf.eorEmployeeId = pf.eorEmployeeId AND ipf.clientId = pf.clientId
	  WHERE pf.Client_Sick_Time_Rule_Id IS NULL AND ipf.Client_Sick_Time_Rule_Id IS NOT NULL

	  
	  SELECT MAX(COALESCE(f.Pool_Sick_Time_Accrual_Rule_Id,f.Client_Employee_Sick_Time_Accrual_Id,f.Client_Sick_Time_Rule_Id,0)) AS hrule_id,f.Client_Sick_Time_Pool_Id,f.Rule_Id,f.clientId,f.eorEmployeeId,
	  SUM(f.totalworkedhours) AS totalworkedhours,SUM(f.totalsicktimeavailable) AS totalsicktimeavailable,SUM(f.totalsicktimetaken) AS totalsicktimetaken,
	  NULL AS available_balance_cap,
	  NULL AS is_show_on_check_stub,
	  NULL AS is_payout,
	  CONVERT(DECIMAL(18,6),NULL) AS accrual_rate,
	  CONVERT(DECIMAL(18,6),NULL) AS accrual_min_hours,
	  NULL AS max_employee_count,
	  NULL AS min_employees_count,
	  CONVERT(DECIMAL(18,6),NULL) AS employee_min_weekly_work_hours,
	  NULL AS isforceeligibility,
	  CONVERT(DECIMAL(18,6),NULL) AS front_load_hours,
	  CONVERT(DECIMAL(18,6),NULL) AS wait_period_days,
	  NULL AS rehired_days,
	  NULL AS is_carry_on_rehire,
	  NULL AS employee_min_work_days,
	  CONVERT(DECIMAL(18,6),NULL) AS employee_min_work_hours,
	  CONVERT(DECIMAL(18,6),NULL) AS balance_carry_over_cap,
	  NULL AS is_balance_carry_over,
	  CONVERT(DATE, NULL) AS rehireDate,
	  NULL AS isRehire,
	  CONVERT(DECIMAL(18,6),NULL) AS partialHours,
	  NULL AS isEligible,
	  CONVERT(DECIMAL(18,6),NULL) AS prevyearsicktimeavailable,
	  CONVERT(DECIMAL(18,6),NULL) AS currentTotal,
	  NULL AS max_accrual_per_year,
	  CONVERT(DATE, NULL) AS lastPaidDate,
	  CONVERT(DATE,NULL) AS lastWorkedDate,
	  SUM(f.employeeworkdays) AS employeeworkdays,
	  CONVERT(VARCHAR(50),NULL) as city,
	  CONVERT(VARCHAR(50),NULL) AS workState,
	  NULL AS employeeaccrualid,
	  NULL AS Pool_Accrual_Id,
	  CONVERT(DATE,NULL) AS First_Worked_Date,
	  CONVERT(DECIMAL(18,6),NULL) AS All_Years_Worked_Hours,f.is_pool
	  INTO #tmp_pool_final_data
	  FROM #tmp_pre_pool_final_data f
	  GROUP BY --COALESCE(f.Client_Employee_Sick_Time_Accrual_Id,f.Client_Sick_Time_Rule_Id,0),
	  f.Rule_Id,f.clientId,f.eorEmployeeId,f.Client_Sick_Time_Pool_Id,f.is_pool
	  
	  
		UPDATE ft SET 
		  ft.available_balance_cap=pft.available_balance_cap,
		  ft.is_show_on_check_stub=pft.is_show_on_check_stub,
		  ft.is_payout=pft.is_payout,
		  ft.accrual_rate=pft.accrual_rate,
		  ft.accrual_min_hours=pft.accrual_min_hours,
		  ft.max_employee_count=pft.max_employee_count,
		  ft.min_employees_count=pft.min_employees_count,
		  ft.employee_min_weekly_work_hours=pft.employee_min_weekly_work_hours,
		  ft.isforceeligibility=pft.isforceeligibility,
		  ft.front_load_hours=pft.front_load_hours,
		  ft.wait_period_days=pft.wait_period_days,
		  ft.rehired_days=pft.rehired_days,
		  ft.is_carry_on_rehire=pft.is_carry_on_rehire,
		  ft.employee_min_work_days=pft.employee_min_work_days,
		  ft.employee_min_work_hours=pft.employee_min_work_hours,
		  ft.balance_carry_over_cap=pft.balance_carry_over_cap,
		  ft.is_balance_carry_over=pft.is_balance_carry_over,
		  ft.rehireDate=pft.rehireDate,
		  ft.isRehire=pft.isRehire,
		  ft.partialHours=pft.partialHours,
		  ft.isEligible=pft.isEligible,
		  ft.prevyearsicktimeavailable=pft.prevyearsicktimeavailable,
		  ft.currentTotal=pft.currentTotal,
		  ft.max_accrual_per_year=pft.max_accrual_per_year,
		  ft.lastPaidDate=pft.lastPaidDate,
		  ft.lastWorkedDate=pft.lastWorkedDate,
		  --ft.employeeworkdays=pft.employeeworkdays,
		  ft.city=pft.city,
		  ft.workState=pft.workState,
		  ft.employeeaccrualid=pft.employeeaccrualid,
		  ft.Pool_Accrual_Id=pft.Pool_Accrual_Id,
		  ft.First_Worked_Date=pft.firstWorkedDate,
		  ft.All_Years_Worked_Hours=pft.empTotalWorkedHrs
		FROM #tmp_pool_final_data ft
		JOIN #tmp_pre_pool_final_data pft ON pft.Rule_Id = ft.Rule_Id
		AND pft.eorEmployeeId = ft.eorEmployeeId
		AND pft.Client_Sick_Time_Pool_Id = ft.Client_Sick_Time_Pool_Id
		AND ft.hrule_id=COALESCE(pft.Pool_Sick_Time_Accrual_Rule_Id,pft.Client_Employee_Sick_Time_Accrual_Id,pft.Client_Sick_Time_Rule_Id,0)
		AND pft.Rule_Id = ft.Rule_Id
		
      CREATE INDEX IX_#tmp_pool_final_data_employeeaccrualid
        ON #tmp_pool_final_data(Pool_Accrual_Id)

      CREATE INDEX IX_#tmp_pool_final_data_Rule_Id
        ON #tmp_pool_final_data(rule_id)

      SELECT calcData.rehiredate,
             calcData.isrehire,
             calcData.partialhours,
             calcData.iseligible,
             calcData.prevyearsicktimeavailable,
             calcData.currenttotal,
             calcData.max_accrual_per_year AS calcData_max_accrual_per_year,
             calcData.totalsicktimetaken,
             calcData.lastpaiddate,
             calcData.lastworkeddate,
             calcData.employeeworkdays,
             CASE
               WHEN calcData.totalsicktimeavailable < 0 THEN
                 IIF(calcData.totalsicktimeavailable * -1 > calcData.max_accrual_per_year, -1 * calcData.max_accrual_per_year, calcData.totalsicktimeavailable)
               ELSE
                 calcData.totalsicktimeavailable
             END AS totalsicktimeavailable,
             calcData.totalworkedhours,
             calcData.city AS calcData_city,
             calcData.workstate,
             calcData.rule_id AS calcData_rule_id,
             calcData.clientid AS calcData_clientid,
             calcData.eoremployeeid AS calcData_eoremployeeid,
             calcData.employeeaccrualid AS calcData_employeeaccrualid,
             procData.total_worked_hours,
             procData.total_sick_time_availble,
             procData.total_sick_time_taken,
             procData.prev_year_sick_time_available,
             procData.partial_hours,
             procData.Pool_Accrual_Id AS procData_employeeaccrualid,
             procData.rule_id AS procData_rule_id,
             procData.eor_employee_id AS procData_eoremployeeid,
             procData.Client_Sick_Time_Pool_Id AS procData_clientid,
             calcData.rule_id AS rle_rule_id,
             calcData.workState AS state,
             calcData.city AS rle_city,
             --calcData.effective_date,
             calcData.employee_min_work_hours,
             calcData.employee_min_work_days,
             calcData.employee_min_weekly_work_hours,
             calcData.min_employees_count,
             calcData.max_employee_count,
             calcData.accrual_min_hours,
             calcData.accrual_rate,
             calcData.max_accrual_per_year AS rle_max_accrual_per_year,
             calcData.is_balance_carry_over,
             calcData.is_payout,
             calcData.is_carry_on_rehire,
             calcData.rehired_days,
             calcData.wait_period_days,
             calcData.is_show_on_check_stub,
             calcData.balance_carry_over_cap,
             calcData.available_balance_cap,
             calcData.front_load_hours,
             --calcData.is_active,
             --calcData.is_deleted,
             calcData.clientid AS rle_clientid,
             calcData.eoremployeeid AS rle_eoremployeeid,calcData.Pool_Accrual_Id,
             calcData.isforceeligibility,/*
             calcData.client_sick_time_rule_id,
             calcData.client_employee_sick_time_accrual_id*/
             ROW_NUMBER()
               OVER (
                 ORDER BY calcData.hrule_id DESC) AS rowNum,
				 calcData.First_Worked_Date,
				 calcData.All_Years_Worked_Hours,calcData.Client_Sick_Time_Pool_Id
      INTO   #tmp_pool_final_raw_data
      FROM   CapsPay.Pool_Sick_Time_Accrual_Processed_Data procData
      JOIN   #tmp_pool_final_data calcData ON procData.Pool_Accrual_Id = calcData.Pool_Accrual_Id
                                         AND calcData.Pool_Accrual_Id IS NOT NULL
      WHERE  procData.is_deleted = 0 AND calcData.is_pool=1
  
      UPDATE procData
      SET    procData.Total_Worked_Hours = IIF(rdata.isrehire = 1, rdata.totalworkedhours, procData.total_worked_hours
                                                                                           + rdata.totalworkedhours),
             procData.Total_Sick_Time_Availble = IIF(rdata.front_load_hours > 0, CASE
                                                                                   WHEN rdata.calcdata_max_accrual_per_year > 0
                                                                                        AND rdata.front_load_hours >= rdata.calcdata_max_accrual_per_year THEN
                                                                                     rdata.calcdata_max_accrual_per_year
                                                                                   ELSE
                                                                                     rdata.front_load_hours
                                                                                 END, IIF(rdata.isrehire = 0, IIF((procData.total_sick_time_availble
                                                                                                                   + rdata.totalsicktimeavailable
                                                                                                                   + prevyearsicktimeavailable) > rdata.calcdata_max_accrual_per_year
                                                                                                                  AND rdata.calcdata_max_accrual_per_year > 0
                                                                                                                  AND (procData.total_sick_time_availble
                                                                                                                       + rdata.totalsicktimeavailable) < rdata.calcdata_max_accrual_per_year,
																													   IIF(procData.prev_year_sick_time_available>rdata.calcdata_max_accrual_per_year,0,
                                                                                                              procData.total_sick_time_availble + (rdata.calcdata_max_accrual_per_year -
                                                                                                                                                   (procData.total_sick_time_availble
                                                                                                                                                    + prevyearsicktimeavailable))),
                                                                                                              IIF((procData.total_sick_time_availble
                                                                                                                   + rdata.totalsicktimeavailable) > rdata.calcdata_max_accrual_per_year
                                                                                                                  AND rdata.calcdata_max_accrual_per_year > 0, rdata.calcdata_max_accrual_per_year,
                                                                                                              procData.total_sick_time_availble
                                                                                                              + rdata.totalsicktimeavailable)), rdata.totalsicktimeavailable)),
             procData.Total_Sick_Time_Taken = IIF(rdata.isrehire = 0, procData.total_sick_time_taken
                                                                      + rdata.totalsicktimetaken, rdata.totalsicktimetaken),
             procData.prev_year_sick_time_available = IIF(rdata.front_load_hours > 0, 0, IIF(rdata.isrehire = 0, procData.prev_year_sick_time_available, 0)),
             procData.Last_Worked_Date = rData.lastworkeddate,
             procData.Last_Paid_Date = rData.lastpaiddate,
             procData.Num_Worked_Days = rData.employeeworkdays,
             procData.Last_Run_Date = GETDATE(),
             procData.Is_Eligible = IIF(ISNULL(rdata.isforceeligibility, 0) = 1, 1, rdata.iseligible),
             procData.partial_hours = IIF(rdata.isrehire = 1, 0, procData.partial_hours),
             procData.rule_id = calcdata_rule_id,
             procData.processed_week_number = @V_Week_number,
             procData.tmp_id = 1,
             procData.Rehire_Date = ISNULL(rdata.rehiredate, procData.rehire_date),
			 procData.First_Worked_Date=rdata.First_Worked_Date,
			 procData.All_Years_Worked_Hours=rdata.All_Years_Worked_Hours
      FROM   CapsPay.Pool_Sick_Time_Accrual_Processed_Data procData
             JOIN #tmp_pool_final_raw_data rdata ON rdata.procdata_employeeaccrualid = procData.Pool_Accrual_Id
      WHERE  procData.is_deleted = 0
             AND YEAR(rdata.lastworkeddate) = (SELECT CASE
                                                        WHEN iteration = 1
                                                             AND prev_data = 1 THEN
                                                          preyear
                                                        ELSE
                                                          curyear
                                                      END
                                               FROM   #tmpyear)
             AND NOT EXISTS (SELECT 1
                             FROM   #tmpyear
                             WHERE  iteration = 1
                                    AND prev_data = 1)
									

      /* -- Update Existing Processed Data*/
      SET @V_Row_Count = @V_Row_Count + @@ROWCOUNT;

      UPDATE procData
      SET    procData.Total_Sick_Time_Availble = IIF(rdata.front_load_hours > 0, rdata.front_load_hours, IIF(ISNULL(rdata.rle_max_accrual_per_year, 0) = 0, procData.total_sick_time_availble
                                                                                                                                                            + procData.partial_hours,
                                                                                                                IIF(procData.total_sick_time_availble
                                                                                                                    + procData.prev_year_sick_time_available
                                                                                                                    + procData.partial_hours <=
                                                                                                                    ISNULL(rdata.rle_max_accrual_per_year, 0),
                                                                                                                procData.total_sick_time_availble
                                                                                                                + procData.partial_hours,
                                                                                                                IIF(procData.total_sick_time_availble
                                                                                                                    + procData.prev_year_sick_time_available
                                                                                                                    + procData.partial_hours >
                                                                                                                    ISNULL(rdata.rle_max_accrual_per_year, 0)
                                                                                                                    AND procData.total_sick_time_availble
                                                                                                                        + procData.prev_year_sick_time_available <
                                                                                                                        ISNULL(rdata.rle_max_accrual_per_year, 0),
                                                                                                                procData.total_sick_time_availble + (
                                                                                                                ISNULL(rdata.rle_max_accrual_per_year, 0) - (
                                                                                                                procData.total_sick_time_availble
                                                                                                                + procData.prev_year_sick_time_available)),
                                                                                                                       ISNULL(rdata.rle_max_accrual_per_year, 0)))))
      FROM   CapsPay.Pool_Sick_Time_Accrual_Processed_Data procData
             JOIN #tmp_pool_final_raw_data rdata ON rdata.procdata_employeeaccrualid = procData.Pool_Accrual_Id
      WHERE  procData.is_deleted = 0
             AND YEAR(rData.lastworkeddate) = (SELECT CASE
                                                        WHEN iteration = 1
                                                             AND prev_data = 1 THEN
                                                          preyear
                                                        ELSE
                                                          curyear
                                                      END
                                               FROM   #tmpyear)
             AND NOT EXISTS (SELECT 1
                             FROM   #tmpyear
                             WHERE  iteration = 1
                                    AND prev_data = 1)
             AND ISNULL(procData.partial_hours, 0) > 0
             AND (procData.total_sick_time_availble
                  + procData.prev_year_sick_time_available) < ISNULL(rdata.rle_max_accrual_per_year, 0)

				  
				  
      UPDATE procData
      SET    procData.partial_hours = (((procData.total_worked_hours*rdata.accrual_rate) / (IIF(ISNULL(rdata.accrual_min_hours, 0) != 0, rdata.accrual_min_hours, 1))) - procData.total_sick_time_availble)
      FROM   CapsPay.Pool_Sick_Time_Accrual_Processed_Data procData
             JOIN #tmp_final_raw_data rdata ON rdata.procdata_employeeaccrualid = procData.Pool_Accrual_Id
      WHERE  procData.is_deleted = 0
             AND YEAR(rdata.lastworkeddate) = (SELECT CASE
                                                        WHEN iteration = 1
                                                             AND prev_data = 1 THEN
                                                          preyear
                                                        ELSE
                                                          curyear
                                                      END
                                               FROM   #tmpyear)
             AND NOT EXISTS (SELECT 1
                             FROM   #tmpyear
                             WHERE  iteration = 1
                                    AND prev_data = 1);
									
      UPDATE procData
      SET    procData.Total_Sick_Time_Availble = IIF(rdata.front_load_hours > 0, rdata.front_load_hours, IIF(ISNULL(rdata.rle_max_accrual_per_year, 0) = 0, procData.total_sick_time_availble
                                                                                                                                                            + procData.partial_hours,
                                                                                                                IIF(procData.total_sick_time_availble
                                                                                                                    + procData.prev_year_sick_time_available
                                                                                                                    + procData.partial_hours <=
                                                                                                                    ISNULL(rdata.rle_max_accrual_per_year, 0),
                                                                                                                procData.total_sick_time_availble
                                                                                                                + procData.partial_hours,
                                                                                                                IIF(procData.total_sick_time_availble
                                                                                                                    + procData.prev_year_sick_time_available
                                                                                                                    + procData.partial_hours >
                                                                                                                    ISNULL(rdata.rle_max_accrual_per_year, 0)
                                                                                                                    AND procData.total_sick_time_availble
                                                                                                                        + procData.prev_year_sick_time_available <
                                                                                                                        ISNULL(rdata.rle_max_accrual_per_year, 0),
                                                                                                                procData.total_sick_time_availble + (
                                                                                                                ISNULL(rdata.rle_max_accrual_per_year, 0) - (
                                                                                                                procData.total_sick_time_availble
                                                                                                                + procData.prev_year_sick_time_available)),
                                                                                                                       ISNULL(rdata.rle_max_accrual_per_year, 0)))))
      FROM   CapsPay.Pool_Sick_Time_Accrual_Processed_Data procData
             JOIN #tmp_pool_final_raw_data rdata ON rdata.procdata_employeeaccrualid = procData.Pool_Accrual_Id
      WHERE  procData.is_deleted = 0
             AND YEAR(rdata.lastworkeddate) = (SELECT CASE
                                                        WHEN iteration = 1
                                                             AND prev_data = 1 THEN
                                                          preyear
                                                        ELSE
                                                          curyear
                                                      END
                                               FROM   #tmpyear)
             AND NOT EXISTS (SELECT 1
                             FROM   #tmpyear
                             WHERE  iteration = 1
                                    AND prev_data = 1)
             AND ISNULL(procData.partial_hours, 0) < 0;

      /***************************************************************************************************************************************************/
      UPDATE procData
      SET    procData.prev_year_sick_time_available = IIF(rdata.front_load_hours > 0, 0, CASE
                                                                                           WHEN rdata.isrehire = 1 THEN
                                                                                             IIF (rdata.is_balance_carry_over = 1
                                                                                                  AND ISNULL(rdata.balance_carry_over_cap, 0) > 0
                                                                                                  AND (rdata.totalsicktimeavailable - rdata.totalsicktimetaken) >=
                                                                                                      ISNULL(rdata.balance_carry_over_cap, 0)
                                                                                             ,
                                                                                             ISNULL(
                                                                                             rdata.balance_carry_over_cap, 0), (
                                                                                                                            rdata.totalsicktimeavailable - rdata.totalsicktimetaken))
                                                                                           ELSE
                                                                                             IIF (rdata.is_balance_carry_over = 1
                                                                                                  AND ISNULL(rdata.balance_carry_over_cap, 0) > 0
                                                                                                  AND ((procData.prev_year_sick_time_available
                                                                                                        + rdata.totalsicktimeavailable) - rdata.totalsicktimetaken) >=
                                                                                                      ISNULL(rdata.balance_carry_over_cap, 0)
                                                                                             ,
                                                                                             ISNULL(rdata.balance_carry_over_cap, 0), (
                                                                                                    (procData.prev_year_sick_time_available
                                                                                                     + rdata.totalsicktimeavailable) - rdata.totalsicktimetaken))
                                                                                         END),
             procData.Last_Worked_Date = IIF(rData.lastworkeddate > procData.last_worked_date, rData.lastworkeddate, procData.last_worked_date),
             procData.Last_Paid_Date = rData.lastpaiddate,
             procData.Num_Worked_Days = rData.employeeworkdays,
             procData.Last_Run_Date = GETDATE(),
             procData.Is_Eligible = IIF(ISNULL(rData.isforceeligibility, 0) = 1, 1, rData.iseligible),
             procData.tmp_id = 1,
             procData.Rehire_Date = ISNULL(rdata.rehiredate, procData.rehire_date),procData.First_Worked_Date=rdata.First_Worked_Date,procData.All_Years_Worked_Hours=rdata.All_Years_Worked_Hours
      FROM   CapsPay.Pool_Sick_Time_Accrual_Processed_Data procData
             JOIN #tmp_pool_final_raw_data rdata ON rdata.procdata_employeeaccrualid = procData.Pool_Accrual_Id
                                               AND rData.procdata_employeeaccrualid IS NOT NULL
      WHERE  procData.is_deleted = 0
             AND YEAR(rData.lastworkeddate) = (SELECT CASE
                                                        WHEN iteration = 1
                                                             AND prev_data = 1 THEN
                                                          preyear
                                                        ELSE
                                                          curyear
                                                      END
                                               FROM   #tmpyear)
             AND EXISTS (SELECT 1
                         FROM   #tmpyear
                         WHERE  iteration = 1
                                AND prev_data = 1);

      SET @V_Row_Count = @V_Row_Count + @@ROWCOUNT;

      -- Load new Processed data
      INSERT INTO CapsPay.Pool_Sick_Time_Accrual_Processed_Data
                  (Client_Sick_Time_Pool_Id,
                   eor_employee_id,
                   work_state,
                   city,
                   total_worked_hours,
                   total_sick_time_availble,
                   total_sick_time_taken,
                   last_worked_date,
                   last_paid_date,
                   rehire_date,
                   last_run_date,
                   num_worked_days,
                   is_eligible,
                   prev_year_sick_time_available,
                   partial_hours,
                   rule_id,
                   processed_week_number,
                   tmp_id,First_Worked_Date,All_Years_Worked_Hours)
      SELECT DISTINCT
             sickRule.Client_Sick_Time_Pool_Id,
             sickRule.eoremployeeid,
             sickRule.workstate,
             sickRule.city,
             CASE
               WHEN EXISTS (SELECT 1
                            FROM   #tmpyear
                            WHERE  iteration = 1
                                   AND prev_data = 1) THEN
                 0
               ELSE
                 sickRule.totalworkedhours
             END AS totalworkedhours,
             CASE
               WHEN EXISTS (SELECT 1
                            FROM   #tmpyear
                            WHERE  iteration = 1
                                   AND prev_data = 1) THEN
                 0
               ELSE
                 sickRule.totalsicktimeavailable
             END AS totalsicktimeavailable,
             CASE
               WHEN EXISTS (SELECT 1
                            FROM   #tmpyear
                            WHERE  iteration = 1
                                   AND prev_data = 1) THEN
                 0
               ELSE
                 sickRule.totalsicktimetaken
             END AS totalsicktimetaken,
             sickRule.lastworkeddate,
             sickRule.lastpaiddate,
             sickRule.rehiredate,
             GETDATE(),
             sickRule.employeeworkdays,
             sickRule.iseligible,
             CASE
               WHEN EXISTS (SELECT 1
                            FROM   #tmpyear
                            WHERE  iteration = 1
                                   AND prev_data = 1) THEN
                 IIF (sickRule.is_balance_carry_over = 1
                      AND sickRule.balance_carry_over_cap > 0
                      AND (sickRule.totalsicktimeavailable - sickRule.totalsicktimetaken) >= sickRule.balance_carry_over_cap, sickRule.balance_carry_over_cap, (
                                                               sickRule.totalsicktimeavailable - sickRule.totalsicktimetaken))
               ELSE
                 prevyearsicktimeavailable
             END AS prevyearsicktimeavailable,
             0 AS partialHours,
             sickRule.rule_id,
             @V_Week_number,
             1,
			 sickRule.First_Worked_Date,sickRule.All_Years_Worked_Hours
      FROM   #tmp_pool_final_data sickRule
      WHERE  sickRule.Pool_Accrual_Id IS NULL AND sickRule.is_pool=1;
	  
      SET @V_Row_Count = @V_Row_Count + @@ROWCOUNT;

      INSERT INTO CapsPay.Pool_Sick_Time_Accrual_Processed_History_Data
                  (Client_Sick_Time_Pool_Id,
                   eor_employee_id,
                   work_state,
                   city,
                   total_worked_hours,
                   total_sick_time_availble,
                   total_sick_time_taken,
                   last_worked_date,
                   last_paid_date,
                   rehire_date,
                   last_run_date,
                   num_worked_days,
                   is_eligible,
                   prev_year_sick_time_available,
                   partial_hours,
                   rule_id,
                   is_deleted,
                   processed_week_number,First_Worked_Date,All_Years_Worked_Hours)
      SELECT    sickRule.Client_Sick_Time_Pool_Id,
                sickRule.eoremployeeid,
                sickRule.workstate,
                sickRule.city,
                sickRule.totalworkedhours AS totalworkedhours,
                IIF (sickRule.front_load_hours > 0, sickRule.front_load_hours, sickRule.totalsicktimeavailable) AS totalsicktimeavailable,
                sickRule.totalsicktimetaken AS totalsicktimetaken,
                sickRule.lastworkeddate,
                sickRule.lastpaiddate,
                sickRule.rehiredate,
                GETDATE(),
                sickRule.employeeworkdays,
                IIF(ISNULL(sickRule.isforceeligibility, 0) = 1, 1, sickRule.iseligible),
                ISNULL(sickRule.prevyearsicktimeavailable, 0) AS prevyearsicktimeavailable,
                sickRule.partialhours,
                sickRule.rule_id,
                0,
                @V_Week_number,First_Worked_Date,All_Years_Worked_Hours
      FROM      #tmp_pool_final_data sickRule
      WHERE     CASE
                  WHEN EXISTS (SELECT 1
                               FROM   #tmpyear
                               WHERE  iteration = 1
                                      AND prev_data = 1) THEN
                    1
                  ELSE
                    0
                END = 1 AND sickRule.is_pool=1;

      INSERT INTO CapsPay.Pool_Sick_Time_Accrual_Processed_History_Data
                  (Client_Sick_Time_Pool_Id,
                   eor_employee_id,
                   work_state,
                   city,
                   total_worked_hours,
                   total_sick_time_availble,
                   total_sick_time_taken,
                   last_worked_date,
                   last_paid_date,
                   rehire_date,
                   last_run_date,
                   num_worked_days,
                   is_eligible,
                   prev_year_sick_time_available,
                   partial_hours,
                   rule_id,
                   is_deleted,
                   processed_week_number,First_Worked_Date,All_Years_Worked_Hours)
      SELECT    sp.Client_Sick_Time_Pool_Id,
                sp.Eor_Employee_Id,
                sp.Work_State,
                sp.City,
                sp.Total_Worked_Hours AS totalworkedhours,
                sp.Total_Sick_Time_Availble AS totalsicktimeavailable,
                sp.Total_Sick_Time_Taken AS totalsicktimetaken,
                sp.Last_Worked_Date,
                sp.Last_Paid_Date,
                sp.Rehire_Date,
                sp.Last_Run_Date,
                sp.Num_Worked_Days,
                sp.Is_Eligible,
                sp.prev_year_sick_time_available AS prevyearsicktimeavailable,
                sp.partial_hours,
                sp.rule_id,
                0,
                @V_Week_number,sp.First_Worked_Date,sp.All_Years_Worked_Hours
      FROM      #tmp_pool_final_data sickRule
	  JOIN CapsPay.Pool_Sick_Time_Accrual_Processed_Data sp ON sp.Eor_Employee_Id=sickRule.eorEmployeeId AND sp.rule_id = sickRule.Rule_Id AND sp.Client_Sick_Time_Pool_Id=sickRule.Client_Sick_Time_Pool_Id
      WHERE     CASE
                  WHEN EXISTS (SELECT 1
                               FROM   #tmpyear
                               WHERE  iteration = 1
                                      AND prev_data = 1) THEN
                    1
                  ELSE
                    0
                END = 1;

      IF @V_Row_Count > 0
        BEGIN
            -- Maintain history
            INSERT INTO CapsPay.Pool_Sick_Time_Accrual_Processed_History_Data
                        (Client_Sick_Time_Pool_Id,
                         eor_employee_id,
                         work_state,
                         city,
                         total_worked_hours,
                         total_sick_time_availble,
                         total_sick_time_taken,
                         last_worked_date,
                         last_paid_date,
                         rehire_date,
                         last_run_date,
                         num_worked_days,
                         is_eligible,
                         prev_year_sick_time_available,
                         partial_hours,
                         rule_id,
                         processed_week_number,First_Worked_Date,All_Years_Worked_Hours)
            SELECT DISTINCT
                   sp.Client_Sick_Time_Pool_Id,
                   sp.eor_employee_id,
                   sp.work_state,
                   sp.city,
                   sp.total_worked_hours,
                   sp.total_sick_time_availble,
                   sp.total_sick_time_taken,
                   sp.last_worked_date,
                   sp.last_paid_date,
                   sp.rehire_date,
                   sp.last_run_date,
                   sp.num_worked_days,
                   sp.is_eligible,
                   sp.prev_year_sick_time_available,
                   sp.partial_hours,
                   sp.rule_id,
                   @V_Week_number,sp.First_Worked_Date,sp.All_Years_Worked_Hours
            FROM   CapsPay.Pool_Sick_Time_Accrual_Processed_Data sp
            WHERE  sp.last_run_date = FORMAT(GETDATE(), 'yyyy-MM-dd')
                   AND sp.is_deleted = 0
                   AND ISNULL(sp.tmp_id, 0) = 1
                   AND CASE
                         WHEN EXISTS (SELECT 1
                                      FROM   #tmpyear
                                      WHERE  iteration = 2) THEN
                           1
                         ELSE
                           0
                       END = 1;	
END;

------------------------------------------------------------------------------------------------------------------------
----------------------------------Pool Sick Time End--------------------------------------------------------------------
------------------------------------------------------------------------------------------------------------------------			   

	  IF OBJECT_ID('tempdb.#tmp_emp_sick_rule') IS NOT NULL
        DROP TABLE #tmp_emp_sick_rule;

      IF OBJECT_ID('tempdb.#tmp_variables') IS NOT NULL
        DROP TABLE #tmp_variables;

      IF OBJECT_ID('tempdb.#tmp_sick_time_details') IS NOT NULL
        DROP TABLE #tmp_sick_time_details;

      IF OBJECT_ID('tempdb.#tmp_sick_details') IS NOT NULL
        DROP TABLE #tmp_sick_details;

      IF OBJECT_ID('tempdb.#tmp_aagrt') IS NOT NULL
        DROP TABLE #tmp_aagrt;

      IF OBJECT_ID('tempdb.#tmp_final_data') IS NOT NULL
        DROP TABLE #tmp_final_data;
  END;

GO 
