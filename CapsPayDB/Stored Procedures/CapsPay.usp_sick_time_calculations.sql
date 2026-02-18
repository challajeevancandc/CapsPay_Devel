SET QUOTED_IDENTIFIER ON
SET ANSI_NULLS ON

GO

CREATE PROCEDURE [CapsPay].[usp_sick_time_calculations] @P_Invoice_Group_Ids VARCHAR(MAX),
                                                        @P_User_Id INT,
														                            @P_Is_Reversal BIT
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
                                                        AND sr.city = sw.city
                                                        AND sr.is_deleted = 0
                                                        AND sr.is_active = 1
														AND sr.record_type='Standard'
                 LEFT JOIN #tmp_for_rehiregapcheck rg ON rg.client_id = ps.client_id
                                                         AND rg.eor_employee_id = ps.eor_employee_id
                                                         AND rg.rule_id = sr.rule_id
                 WHERE     rg.eor_employee_id IS NULL)
        BEGIN
            SELECT    DISTINCT
                      ps.client_id,
                      sw.client_sick_time_pool_id,
                      ps.eor_employee_id
            INTO      #tmp_first_time_working_employees
            FROM      #tmp_paysheet ps
            JOIN      CapsPay.Sick_Time_Accrual_Caps_Weekly_Data sw ON sw.client_id = ps.client_id
                                                                       AND sw.eor_employee_id = ps.eor_employee_id
            JOIN      #tmp_sick_accrual_rule sr ON sr.state = sw.work_state
                                                   AND sr.city = sw.city
                                                   AND sr.is_deleted = 0
                                                   AND sr.is_active = 1
												   AND sr.record_type='Standard'
            LEFT JOIN #tmp_for_rehiregapcheck rg ON rg.client_id = ps.client_id
                                                    AND rg.eor_employee_id = ps.eor_employee_id
                                                    AND rg.rule_id = sr.rule_id
            WHERE     rg.eor_employee_id IS NULL;

			SELECT     ig.client_id,
                                       ps.eor_employee_id,
                                       sickRule.rule_id,
                                       MIN(tcg.work_start_date) AS first_start_date
									   INTO #calc_cur
                            FROM       CapsPay.Ps_Pay_Sheet ps
                            JOIN       #tmp_paysheet sheet ON ps.pay_sheet_id = sheet.pay_sheet_id
                            JOIN       CapsPay.Pr_Invoice_Group ig ON ig.invoice_group_id = ps.invoice_group_id
                                                                      AND ig.is_deleted = 0
                            JOIN       #tmp_first_time_working_employees ftwe ON ftwe.client_id = ig.client_id
                                                                                 AND ftwe.eor_employee_id = sheet.eor_employee_id
                            JOIN       CapsPay.Tc_Timecard_Header tch ON tch.pay_sheet_id = ps.pay_sheet_id
                                                                         AND tch.is_deleted = 0
                            JOIN       CapsPay.tc_timecard_gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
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
																									  AND map.is_deleted=0
                            LEFT JOIN  #tmp_sick_accrual_rule sickRule ON sickRule.state = tcg.work_state
                                                                          AND sickRule.is_deleted = 0
                                                                          AND sickrule.is_active = 1
																		  AND sickrule.effective_date<=tcg.Work_Start_Date
																		  AND sickRule.record_type='Standard'
                            WHERE      ps.is_deleted = 0

                                       AND isnull(tcha.is_negative_adjustment, 0) = 0
                            GROUP      BY
                             ig.client_id,
                             ps.eor_employee_id,
                             sickRule.rule_id

			SELECT isnull(cur.client_id, hist.client_id) AS Client_Id,
                           hist.client_sick_time_pool_id,
                           isnull(cur.eor_employee_id, hist.eor_employee_id) AS Eor_Employee_Id,
                           isnull(cur.first_start_date, CONVERT(DATE, GETDATE())) AS first_start_date,
                           hist.last_worked_date,
                           cur.rule_id,
                           isnull(DATEDIFF(DAY, hist.last_worked_date, isnull(cur.first_start_date, CONVERT(DATE, GETDATE()))), 0) AS dg
						   INTO #subqueryforrgc
                    FROM   CapsPay.Sick_Time_Accrual_Caps_Weekly_Data AS hist
                    JOIN   #tmp_first_time_working_employees ftwe ON ftwe.client_id = hist.client_id
                                                                     AND ftwe.eor_employee_id = hist.eor_employee_id
                    JOIN   #tmp_sick_accrual_rule swsr ON swsr.city = hist.city
                                                          AND hist.work_state = swsr.state
														  AND swsr.record_type='Standard'
                                                          AND swsr.is_deleted = 0
                                                          AND swsr.is_active = 1
                    JOIN   #calc_cur cur ON cur.client_id = hist.client_id
                                                      AND cur.eor_employee_id = hist.eor_employee_id
                                                      AND cur.rule_id = swsr.rule_id

            INSERT INTO #tmp_for_rehiregapcheck
            SELECT a.client_id,
                   a.client_sick_time_pool_id,
                   a.eor_employee_id,
                   MIN(a.first_start_date) AS first_start_date,
                   MAX(a.last_worked_date) AS last_worked_date,
                   a.rule_id,
                   0 AS dg,
                   1 AS is_new
            FROM   #subqueryforrgc AS a
            WHERE  NOT EXISTS(SELECT 1
                              FROM   #tmp_for_rehiregapcheck nrg
                              WHERE  a.client_id = nrg.client_id
                                     AND a.eor_employee_id = nrg.eor_employee_id
                                     AND a.rule_id = nrg.rule_id)
            GROUP  BY
              a.client_id,
              a.client_sick_time_pool_id,
              a.eor_employee_id,
              a.rule_id;

            UPDATE #tmp_for_rehiregapcheck
            SET    dg = isnull(DATEDIFF(DAY, last_worked_date, first_start_date), 1)
            WHERE  is_new = 1

            INSERT INTO #tmp_for_rehiregapcheck_pool
                        (client_sick_time_pool_id,
                         eor_employee_id,
                         rule_id,
                         first_start_date,
                         last_worked_date,
                         is_new)
            SELECT rg.client_sick_time_pool_id,
                   rg.eor_employee_id,
                   rg.rule_id,
                   MIN(rg.first_start_date) AS first_start_date,
                   MAX(rg.last_worked_date) AS last_worked_date,
                   1
            FROM   #tmp_for_rehiregapcheck rg
            WHERE  is_new = 1
                   AND NOT EXISTS(SELECT 1
                                  FROM   #tmp_for_rehiregapcheck_pool ipo
                                  WHERE  ipo.client_sick_time_pool_id = rg.client_sick_time_pool_id
                                         AND ipo.eor_employee_id = rg.eor_employee_id
                                         AND ipo.rule_id = rg.rule_id)
            GROUP  BY
              rg.client_sick_time_pool_id,
              rg.eor_employee_id,
              rg.rule_id

            UPDATE Prg
            SET    dg = ISNULL(DATEDIFF(DAY, last_worked_date, first_start_date), 1)
            FROM   #tmp_for_rehiregapcheck_pool prg
            WHERE  Prg.is_new = 1
        END;

      SELECT a.client_id,
             a.client_sick_time_pool_id,
             a.eor_employee_id,
             a.work_state,
             a.city,
             a.rule_id,
             a.rehired_days,
             a.is_carry_on_rehire,
             MIN(a.minworkstartdate) AS minworkstartdate,
             MAX(a.prev_work_end_date) AS Prev_Work_End_Date
      INTO   #tmp_emp_min_prev_date
      FROM   (SELECT empd.client_id,
                     empd.client_sick_time_pool_id,
                     empd.eor_employee_id,
                     empd.work_state,
                     empd.city,
                     empd.rule_id,
                     empd.rehired_days,
                     empd.is_carry_on_rehire,
                     empd.work_start_date AS minworkstartdate,
                     isnull(empd.prev_work_end_date, empd.work_end_date) AS Prev_Work_End_Date
              FROM   #employee_work_days_final empd
              WHERE  YEAR(work_start_date) = (SELECT DISTINCT
                                                     curyear
                                              FROM   #tmpyear
                                              WHERE  iteration = 2)
                     AND empd.is_carry_on_rehire = 1
                     AND empd.is_deleted = 0
                     AND DATEDIFF(DAY, empd.prev_work_end_date, empd.work_start_date) > empd.rehired_days) AS a
      GROUP  BY
        a.client_id,
        a.client_sick_time_pool_id,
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

      UPDATE osw
      SET    osw.Total_Worked_Days = osw.employee_work_days,
             osw.first_worked_date = COALESCE(mp.minworkstartdate, rg.first_start_date,osw.first_worked_date),
             osw.Rehire_Date = COALESCE(mp.minworkstartdate, rg.first_start_date,osw.rehire_date)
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
                 JOIN      #tmp_sick_accrual_rule sr ON sr.state = sw.Work_State
														AND ISNULL(sr.city,'') = ISNULL(sw.city,'')
														AND sr.rule_id=rg.rule_id
														AND sr.record_type='Standard'
				 LEFT JOIN #tmp_sick_accrual_rule sickpool ON       (sickpool.Client_Sick_Time_Pool_Id = sw.Client_Sick_Time_Pool_Id
																	 AND sickpool.state = sw.Work_State
																	 AND ISNULL(sickpool.city,'') = ISNULL(sw.city,'')
                                                                     AND ISNULL(sickpool.pool_sick_time_accrual_rule_id,0)!=0
																	 AND sickpool.Record_type='Client_Sick_Pool')
				 LEFT JOIN #tmp_sick_accrual_rule clientemployee ON (clientemployee.clientid = sw.Client_Id
				                                                     AND clientemployee.eoremployeeid = sw.Eor_Employee_Id
																	 AND clientemployee.state = sw.Work_State
																	 AND ISNULL(clientemployee.city,'') = ISNULL(sw.city,'')
                                                                     AND ISNULL(clientemployee.client_employee_sick_time_accrual_id,0)!=0
																	 AND clientemployee.Record_type='Client_Employee')
				 LEFT JOIN #tmp_sick_accrual_rule client ON			(client.clientid = sw.Client_Id
				                                                     AND client.state = sw.Work_State
																	 AND ISNULL(client.city,'') = ISNULL(sw.city,'')
                                                                     AND ISNULL(client.client_sick_time_rule_id,0)!=0
																	 AND client.Record_type='Client')                                                     
                                                        AND sr.is_deleted = 0
                                                        AND sr.is_active = 1
                   GROUP  BY
                    sw.client_id,
                    sw.eor_employee_id,
                    sr.rule_id) AS a ON a.accrual_data_id = osw.accrual_data_id
             LEFT JOIN #tmp_emp_min_prev_date mp ON mp.work_state = osw.work_state
                                                    AND mp.city = osw.city
                                                    AND mp.client_id = osw.client_id
                                                    AND mp.eor_employee_id = osw.eor_employee_id
			LEFT JOIN #tmp_for_rehiregapcheck rg ON rg.client_id=osw.Client_Id AND rg.eor_employee_id=osw.Eor_Employee_Id AND rg.rule_id=osw.Rule_Id
      WHERE  a.is_rehire = 1;

      DECLARE @V_Row_Count INT = 0;
      DECLARE @V_Week_number INT = 0;

      IF OBJECT_ID('tempdb.#tmp_int_data') IS NOT NULL
        TRUNCATE TABLE #tmp_int_data;

      -- Get Employee Weekly Work Details
      SELECT     DISTINCT
                 t1.client_id clientId,
                 t1.client_sick_time_pool_id AS client_sick_time_pool_id,
                 t1.eor_employee_id AS eorEmployeeId,
                 t1.work_state AS workState,
                 isnull(CASE
                          WHEN isnull(t2.city, '') = ''
                               AND t1.city IS NOT NULL THEN
                            t1.city
                          WHEN t2.city IS NOT NULL THEN
                            t2.city
                          ELSE
                            t1.city
                        END, '') AS city,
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
                  + isnull(t2.num_worked_days, 0)) AS employeeWorkDays,
                 t2.employee_accrual_id employeeAccrualId,
                 t2.last_worked_date AS previousWorkedDate,
                 CASE
                   WHEN t1.work_state IS NOT NULL
                        AND isnull(t2.city, '') = isnull(t1.city, '') THEN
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
                 row_number()
                   OVER (
                     ORDER BY t1.eor_employee_id, t1.client_id ) AS rowNumber,
                 t1.total_worked_days AS Total_Worked_Days,
                 t1.rule_id,
                 t1.client_sick_time_rule_id,
                 t1.client_employee_sick_time_accrual_id,
                 t1.pool_sick_time_accrual_rule_id,
                 NULL AS Pool_Accrual_Id
      INTO       #tmp_int_data
      FROM       CapsPay.Sick_Time_Accrual_Caps_Weekly_Data t1
      INNER JOIN CapsPay.Cl_Client cl ON cl.client_id = t1.client_id
                                         AND cl.is_deleted = 0
      LEFT JOIN  CapsPay.Sick_Time_Accrual_Processed_Data t2 ON t1.client_id = t2.client_id
                                                                AND t2.is_deleted = 0
       AND t1.eor_employee_id = t2.eor_employee_id
                                                                AND t1.work_state = t2.work_state
                                                                AND COALESCE(t1.city, '') = COALESCE(t2.city, '')
																AND t1.Rule_Id=t2.rule_id
                                                                AND t2.last_run_date = (SELECT MAX(t4.last_run_date)
                                                                                        FROM   CapsPay.Sick_Time_Accrual_Processed_Data t4
                                                                                        WHERE  t4.client_id = t2.client_id
                                                                                               AND t4.eor_employee_id = t2.eor_employee_id
                                                                                               AND t4.work_state = t2.work_state
                                                                                               AND COALESCE(t4.city, '') = COALESCE(t2.city, '')
                                                                                               AND t4.is_deleted = 0)
      WHERE      t1.is_processed = 0
                 AND cl.client_sick_time_pool_id IS NULL
                 AND t1.is_deleted = 0
                 AND YEAR(t1.last_worked_date) = (SELECT CASE
                                                           WHEN iteration = 1
                                                                AND prev_data = 1 THEN
                                                             preyear
                                                           ELSE
                                                             curyear
                                                         END
                                                  FROM   #tmpyear)
      ORDER      BY
        t1.eor_employee_id;

      INSERT INTO #tmp_int_data
      SELECT    DISTINCT
                t1.client_id clientId,
                t1.client_sick_time_pool_id AS client_sick_time_pool_id,
                t1.eor_employee_id AS eorEmployeeId,
                t1.work_state AS workState,
                isnull(CASE
                         WHEN isnull(t2.city, '') = ''
                              AND t1.city IS NOT NULL THEN
                           t1.city
                         WHEN t2.city IS NOT NULL THEN
                           t2.city
                         ELSE
                           t1.city
                       END, '') AS city,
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
                 + isnull(t2.num_worked_days, 0)) AS employeeWorkDays,
                NULL AS employeeAccrualId,
                t2.last_worked_date AS previousWorkedDate,
                CASE
                  WHEN t1.work_state IS NOT NULL
                       AND isnull(t2.city, '') = isnull(t1.city, '') THEN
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
                row_number()
                  OVER (
                    ORDER BY t1.eor_employee_id, t1.client_id ) AS rowNumber,
                t1.total_worked_days AS Total_Worked_Days,
                t1.rule_id,
                t1.client_sick_time_rule_id,
                t1.client_employee_sick_time_accrual_id,
                t1.pool_sick_time_accrual_rule_id,
                t2.pool_accrual_id AS Pool_Accrual_Id
      FROM      CapsPay.Sick_Time_Accrual_Caps_Weekly_Data t1
      LEFT JOIN CapsPay.Pool_Sick_Time_Accrual_Processed_Data t2 ON t1.client_sick_time_pool_id = t2.client_sick_time_pool_id
                                                                    AND t2.is_deleted = 0
                                                                    AND t1.eor_employee_id = t2.eor_employee_id
                                                                    AND t1.work_state = t2.work_state
                                                                    AND COALESCE(t1.city, '') = COALESCE(t2.city, '')
																	AND t1.Rule_Id=t2.rule_id
                                                                    AND t2.last_run_date = (SELECT MAX(t4.last_run_date)
                                                                                            FROM   CapsPay.Pool_Sick_Time_Accrual_Processed_Data t4
                                                                                            WHERE  t4.client_sick_time_pool_id = t2.client_sick_time_pool_id
                                                                                                   AND t4.eor_employee_id = t2.eor_employee_id
                                                                                                   AND t4.work_state = t2.work_state
                                                                                                   AND COALESCE(t4.city, '') = COALESCE(t2.city, '')
                                                                                                   AND t4.is_deleted = 0)
      WHERE     t1.is_processed = 0
                AND t1.client_sick_time_pool_id IS NOT NULL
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

      UPDATE Intdata
      SET    intdata.pool_accrual_id = t2.pool_accrual_id
      FROM   #tmp_int_data intdata
             INNER JOIN CapsPay.Cl_Client cl ON cl.client_id = intdata.clientid
                                                AND cl.is_deleted = 0
             INNER JOIN CapsPay.Pool_Sick_Time_Accrual_Processed_Data t2 ON t2.client_sick_time_pool_id = cl.client_sick_time_pool_id
                                                                            AND t2.is_deleted = 0
                                                                            AND intdata.eoremployeeid = t2.eor_employee_id
                                                                            AND intdata.workstate = t2.work_state
                                                                            AND COALESCE(intdata.city, '') = COALESCE(t2.city, '')
                                                                            AND t2.last_run_date = (SELECT MAX(t4.last_run_date)
                                                                                        FROM   CapsPay.Pool_Sick_Time_Accrual_Processed_Data t4
                                                                                                    WHERE  t4.client_sick_time_pool_id = t2.client_sick_time_pool_id
                                                                                                           AND t4.eor_employee_id = t2.eor_employee_id
                                                                                                           AND t4.work_state = t2.work_state
                                                                                                           AND COALESCE(t4.city, '') = COALESCE(t2.city, '')
                                                                                                           AND t4.is_deleted = 0)
      SELECT client_id,
             eor_employee_id,
             work_state,
             isnull(city, '') AS city,
			 rule_id,
             SUM(total_worked_hours) AS total_worked_hours
      INTO   #emphours
      FROM   (SELECT client_id,
                     eor_employee_id,
                     sick_time_hours AS total_worked_hours,
                     work_state,
                     city,
					  rule_id
              FROM   #employee_work_days_final
              WHERE  is_deleted = 0
                     AND is_current_hours = 0) AS a
      GROUP  BY
        client_id,
        eor_employee_id,
        work_state,
        city,
		 rule_id;

      SELECT emph.client_id,
             sr.rule_id,
             emph.eor_employee_id,
             SUM(emph.total_worked_hours) AS Worked_Hours
      INTO   #tmp_prev_hours
      FROM   #emphours emph
      JOIN   #tmp_sick_accrual_rule sr ON emph.work_state = sr.state
                                          AND emph.city = sr.city
      WHERE  sr.record_type = 'Standard'
      GROUP  BY
        emph.client_id,
        sr.rule_id,
        emph.eor_employee_id;


      SET @V_Week_number = (SELECT MIN(processed_week_number)
                            FROM   #tmp_int_data);

      IF OBJECT_ID('tempdb.#tmp_sick_data') IS NOT NULL
        TRUNCATE TABLE #tmp_sick_data;

      SELECT eoremployeeid,
             clientid,
             client_sick_time_pool_id,
             workstate,
             city,
             rule_id,
             client_sick_time_rule_id,
             client_employee_sick_time_accrual_id,
             pool_sick_time_accrual_rule_id,
             SUM(totalsicktimetaken) AS totalSickTimeTaken,
             SUM(CONVERT(DECIMAL(18, 6), workedhours)) AS workedHours,
             SUM(CONVERT(DECIMAL(18, 6), emptotalworkedhrs)) AS empTotalWorkedHrs,
             SUM(CONVERT(DECIMAL(18, 6), sicktimeappliedhours)) AS sickTimeAppliedHours,
             SUM(total_worked_days) AS employeeWorkDays,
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
        city,
        rule_id,
        client_sick_time_rule_id,
        client_employee_sick_time_accrual_id,
        pool_sick_time_accrual_rule_id,
        client_sick_time_pool_id

      IF OBJECT_ID('tempdb.#tmp_emp_weekly_work_details') IS NOT NULL
        TRUNCATE TABLE #tmp_emp_weekly_work_details;

      SELECT t1.clientid,
             t1.client_sick_time_pool_id,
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
             t1.rownumber,
             t2.rule_id,
             t2.client_sick_time_rule_id,
             t2.client_employee_sick_time_accrual_id,
             t2.pool_sick_time_accrual_rule_id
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
             CONVERT(DECIMAL(18, 6), NULL) AS accrual_rate,
             CONVERT(DECIMAL(18, 6), NULL) AS accrual_min_hours,
             CONVERT(DECIMAL(18, 6), empDetail.totalsicktimeavailable) AS totalSickTimeAvailable,
             CONVERT(DECIMAL(18, 6), empDetail.prevyearsicktimeavailable) AS prevYearSickTimeAvailable,
             NULL AS max_accrual_per_year,
             empDetail.rule_id,
             empDetail.eoremployeeid,
             empDetail.clientid,
             empDetail.client_sick_time_pool_id,
             empDetail.workstate,
             empDetail.city,
             CONVERT(DECIMAL(18, 6), empDetail.emptotalworkedhrs) AS empTotalWorkedHrs,
             empDetail.currentworkdays AS currentWorkDays,
             empDetail.client_sick_time_rule_id AS client_sick_time_rule_id,
             isnull(client_employee_sick_time_accrual_id, 0) AS client_employee_sick_time_accrual_id,
             isnull(pool_sick_time_accrual_rule_id, 0) AS Pool_Sick_Time_Accrual_Rule_Id
      INTO   #tmp_sick_rls
      FROM   #tmp_emp_weekly_work_details empDetail;


      UPDATE Srls
      SET    srls.max_accrual_per_year = CASE
                                           WHEN Srls.max_accrual_per_year IS NULL THEN
                                             COALESCE(sickpool.max_accrual_per_year,clientemployee.max_accrual_per_year,client.max_accrual_per_year, sr.max_accrual_per_year)
                                           ELSE
                                             Srls.max_accrual_per_year
                                         END,
             srls.accrual_rate = CASE
                                   WHEN Srls.accrual_rate IS NULL THEN
									 COALESCE(sickpool.accrual_rate,clientemployee.accrual_rate,client.accrual_rate, sr.accrual_rate)
                                   ELSE
                                     Srls.accrual_rate
                                 END,
             srls.accrual_min_hours = CASE
                                        WHEN Srls.accrual_min_hours IS NULL THEN
										  COALESCE(sickpool.accrual_min_hours,clientemployee.accrual_min_hours,client.accrual_min_hours, sr.accrual_min_hours)
                                        ELSE
                                          Srls.accrual_min_hours
                                      END
      FROM   #tmp_sick_rls srls
                 JOIN      #tmp_sick_accrual_rule sr ON sr.state = srls.workstate
														AND ISNULL(sr.city,'') = ISNULL(srls.city,'')
														AND sr.record_type='Standard'
				 LEFT JOIN #tmp_sick_accrual_rule sickpool ON  (srls.client_sick_time_pool_id = sickpool.Client_Sick_Time_Pool_Id AND sickpool.state = srls.workstate
																	 AND ISNULL(sickpool.city,'') = ISNULL(srls.city,'')
                                                                     AND ISNULL(srls.pool_sick_time_accrual_rule_id,0)!=0
																	 AND sickpool.Record_type='Client_Sick_Pool')
				 LEFT JOIN #tmp_sick_accrual_rule clientemployee ON  (srls.clientId = clientemployee.clientid
				                                                     AND srls.eorEmployeeId=clientemployee.eoremployeeid AND clientemployee.state = srls.workstate
																	 AND ISNULL(clientemployee.city,'') = ISNULL(srls.city,'')
                                                                     AND ISNULL(srls.client_employee_sick_time_accrual_id,0)!=0
																	 AND clientemployee.Record_type='Client_Employee')
				 LEFT JOIN #tmp_sick_accrual_rule client ON  (srls.clientId = client.clientid AND client.state = srls.workstate
																	 AND ISNULL(client.city,'') = ISNULL(srls.city,'')
                                                                     AND ISNULL(srls.client_sick_time_rule_id,0)!=0
																	 AND client.Record_type='Client')
                                                        
                                                        AND sr.is_deleted = 0
                                                        AND sr.is_active = 1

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
             sick.clientid,
             sick.client_sick_time_pool_id,
             sick.workstate,
             sick.city,
             sick.emptotalworkedhrs,
             sick.currentworkdays,
             sick.client_sick_time_rule_id,
             sick.client_employee_sick_time_accrual_id,
             sick.pool_sick_time_accrual_rule_id,
             row_number()
               OVER (
                 ORDER BY sick.pool_sick_time_accrual_rule_id DESC) AS row_num
      INTO   #tmp_sick_time_details
      FROM   #tmp_sick_rls sick;
      SELECT (CONVERT(DECIMAL(18, 6), SUM(t1.workedhours)) / CONVERT(DECIMAL(18, 6), iif(MAX(t1.accrual_min_hours) = 0, 1, MAX(t1.accrual_min_hours)))) * CONVERT(DECIMAL(18, 6), MAX(t1.accrual_rate))
             AS
             Calculated_Sick_Time,
             CONVERT(DECIMAL(18, 6), MAX(t1.totalsicktimeavailable))
             + CONVERT(DECIMAL(18, 6), MAX(t1.prevyearsicktimeavailable)) AS Current_Total,
             t1.rule_id,
             t1.client_sick_time_rule_id,
             t1.client_employee_sick_time_accrual_id,
             t1.pool_sick_time_accrual_rule_id,
             t1.eoremployeeid,
             CONVERT(DECIMAL(18, 6), SUM(t1.workedhours)) AS workedhours,
             t1.clientid,
             t1.client_sick_time_pool_id,
             t1.workstate,
             t1.city,
             CONVERT(DECIMAL(18, 6), SUM(t1.emptotalworkedhrs)) AS empTotalWorkedHrs,
             MAX(t1.currentworkdays) AS currentWorkDays
      INTO   #tmp_variables
      FROM   #tmp_sick_time_details t1
      GROUP  BY
        t1.eoremployeeid,
        t1.clientid,
        t1.client_sick_time_pool_id,
        t1.rule_id,
        t1.client_sick_time_rule_id,
        t1.client_employee_sick_time_accrual_id,
        t1.pool_sick_time_accrual_rule_id,
        t1.max_accrual_per_year,
        t1.workstate,
        t1.city;
		
      SELECT    DISTINCT
                empDetail.rule_id,
                empDetail.client_sick_time_rule_id,
                empDetail.client_employee_sick_time_accrual_id,
                empDetail.pool_sick_time_accrual_rule_id,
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
                empDetail.clientid,
                empDetail.client_sick_time_pool_id,
                empDetail.firstworkeddate AS firstWorkedDate,
                CONVERT(DECIMAL(18, 6), empDetail.emptotalworkedhrs) AS empTotalWorkedHrs,
                CONVERT(DECIMAL(18, 6), prev.worked_hours) AS prevHours,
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

      UPDATE Sd
      SET    sd.pool_accrual_id = pData.pool_accrual_id,
             sd.prevworkeddate = COALESCE(empdaysprevdate.prev_work_end_date, pData.last_worked_date, Sd.lastworkeddate),
             sd.previs_eligible = CONVERT(INT, pData.is_eligible)
      FROM   #tmp_sick_details sd
             INNER JOIN CapsPay.Pool_Sick_Time_Accrual_Processed_Data pData ON pData.rule_id = sd.rule_id
                                                                               AND sd.eoremployeeid = pData.eor_employee_id
                                                                               AND pData.client_sick_time_pool_id = sd.client_sick_time_pool_id
                                                                               AND pData.is_deleted = 0
             LEFT JOIN #tmp_prev_hours prev ON prev.rule_id = sd.rule_id
                                               AND sd.eoremployeeid = prev.eor_employee_id
                                               AND sd.clientid = prev.client_id
             LEFT JOIN #tmp_emp_min_prev_date empdaysprevdate ON empdaysprevdate.rule_id = sd.rule_id
                                                                 AND empdaysprevdate.eor_employee_id = sd.eoremployeeid
                                                                 AND empdaysprevdate.client_id = sd.clientid
                                                                 AND empdaysprevdate.work_state = sd.workstate
                                                                 AND empdaysprevdate.city = sd.city;
      SELECT DISTINCT
             sick.eoremployeeid,
             sick.clientid,
             sick.client_sick_time_pool_id,
             sick.rule_id,
             sick.client_sick_time_rule_id,
             sick.client_employee_sick_time_accrual_id,
             sick.pool_sick_time_accrual_rule_id,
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
             (isnull(sick.prevyearsicktimeavailable, 0)) AS prevyearsicktimeavailable,
             (isnull(sick.previs_eligible, 0)) AS prevIs_Eligible,
             (sick.firstworkeddate) AS firstWorkedDate,
             (sick.prevworkeddate) AS prevWorkedDate,
             (sick.emptotalworkedhrs) AS empTotalWorkedHrs,
             (tmp.currentworkdays) AS currentWorkDays,
             (sick.currentsicktimetaken) AS currentSickTimeTaken,
             (sick.prevhours) AS prevHours,
             (sick.rehiredate) AS rehireDate,
             sick.pool_accrual_id
      INTO   #tmp_aggr_data
      FROM   #tmp_sick_details sick
      JOIN   #tmp_sick_time_details std ON std.clientid = sick.clientid
                                           AND std.eoremployeeid = sick.eoremployeeid
                                           AND std.workstate = sick.workstate
                                           AND std.city = sick.city
                                           AND sick.rule_id = std.rule_id
                                           AND isnull(std.client_sick_time_rule_id, 0) = isnull(sick.client_sick_time_rule_id, 0)
                                           AND isnull(std.client_employee_sick_time_accrual_id, 0) = isnull(sick.client_employee_sick_time_accrual_id, 0)
                                           AND isnull(std.pool_sick_time_accrual_rule_id, 0) = isnull(sick.pool_sick_time_accrual_rule_id, 0)
      JOIN   #tmp_variables tmp ON tmp.eoremployeeid = sick.eoremployeeid
                                   AND tmp.rule_id = sick.rule_id
                                   AND tmp.clientid = sick.clientid
                                   AND isnull(tmp.client_sick_time_rule_id, 0) = isnull(sick.client_sick_time_rule_id, 0)
                                   AND isnull(tmp.client_employee_sick_time_accrual_id, 0) = isnull(sick.client_employee_sick_time_accrual_id, 0)
                                   AND isnull(tmp.pool_sick_time_accrual_rule_id, 0) = isnull(sick.pool_sick_time_accrual_rule_id, 0)

      SELECT sick.eoremployeeid,
             sick.clientid,
             sick.client_sick_time_pool_id,
             sick.rule_id,
             sick.client_sick_time_rule_id,
             sick.client_employee_sick_time_accrual_id,
             sick.pool_sick_time_accrual_rule_id,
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
             MAX(sick.pool_accrual_id) AS Pool_Accrual_Id,
             MAX(isnull(sick.prevyearsicktimeavailable, 0)) AS prevyearsicktimeavailable,
             MAX(isnull(sick.previs_eligible, 0)) AS prevIs_Eligible,
             MIN(sick.firstworkeddate) AS firstWorkedDate,
             MIN(sick.prevworkeddate) AS prevWorkedDate,
             SUM(sick.emptotalworkedhrs) AS empTotalWorkedHrs,
             SUM(sick.currentworkdays) AS currentWorkDays,
             MAX(sick.currentsicktimetaken) AS currentSickTimeTaken,
             MAX(sick.prevhours) AS prevHours,
             MAX(sick.rehiredate) AS rehireDate,
             NULL AS is_carry_on_rehire,
             NULL AS rehired_days,
             NULL AS front_load_hours,
             CONVERT(DECIMAL(18, 6), NULL) AS employee_min_work_hours,
             NULL AS employee_min_work_days,
             NULL AS wait_period_days,
             NULL AS isforceeligibility,
             NULL AS is_balance_carry_over,
             NULL AS balance_carry_over_cap,
             CONVERT(DECIMAL(18, 6), NULL) AS employee_min_weekly_work_hours,
             NULL AS min_employees_count,
             NULL AS max_employee_count,
             CONVERT(DECIMAL(18, 6), NULL) AS accrual_min_hours,
             CONVERT(DECIMAL(18, 6), NULL) AS accrual_rate,
             NULL AS is_payout,
             NULL AS is_show_on_check_stub,
             NULL AS available_balance_cap,
             0 AS is_pool
      INTO   #tmp_aagrt
      FROM   #tmp_aggr_data sick
      GROUP  BY
        sick.eoremployeeid,
        sick.clientid,
        sick.client_sick_time_pool_id,
        sick.rule_id,
        sick.workstate,
        sick.city,
        sick.client_sick_time_rule_id,
        sick.client_employee_sick_time_accrual_id,
        sick.pool_sick_time_accrual_rule_id

      INSERT INTO #tmp_aagrt
      SELECT sick.eoremployeeid,
             NULL AS clientid,
             sick.client_sick_time_pool_id,
             sick.rule_id,
             sick.client_sick_time_rule_id,
             sick.client_employee_sick_time_accrual_id,
             sick.pool_sick_time_accrual_rule_id,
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
             MAX(sick.pool_accrual_id) AS Pool_Accrual_Id,
             MAX(isnull(sick.prevyearsicktimeavailable, 0)) AS prevyearsicktimeavailable,
             MAX(isnull(sick.previs_eligible, 0)) AS prevIs_Eligible,
             MIN(sick.firstworkeddate) AS firstWorkedDate,
             MIN(sick.prevworkeddate) AS prevWorkedDate,
             SUM(sick.emptotalworkedhrs) AS empTotalWorkedHrs,
             MAX(sick.currentworkdays) AS currentWorkDays,
             MAX(sick.currentsicktimetaken) AS currentSickTimeTaken,
             MAX(sick.prevhours) AS prevHours,
             MAX(sick.rehiredate) AS rehireDate,
             NULL AS is_carry_on_rehire,
             NULL AS rehired_days,
             NULL AS front_load_hours,
             CONVERT(DECIMAL(18, 6), NULL) AS employee_min_work_hours,
             NULL AS employee_min_work_days,
             NULL AS wait_period_days,
             NULL AS isforceeligibility,
             NULL AS is_balance_carry_over,
             NULL AS balance_carry_over_cap,
             CONVERT(DECIMAL(18, 6), NULL) AS employee_min_weekly_work_hours,
             NULL AS min_employees_count,
             NULL AS max_employee_count,
             CONVERT(DECIMAL(18, 6), NULL) AS accrual_min_hours,
             CONVERT(DECIMAL(18, 6), NULL) AS accrual_rate,
             NULL AS is_payout,
             NULL AS is_show_on_check_stub,
             NULL AS available_balance_cap,
             1 AS is_pool
      FROM   #tmp_aggr_data sick
      GROUP  BY
        sick.eoremployeeid,
        sick.client_sick_time_pool_id,
        sick.rule_id,
        sick.workstate,
        sick.city,
        sick.client_sick_time_rule_id,
        sick.client_employee_sick_time_accrual_id,
        sick.pool_sick_time_accrual_rule_id

      UPDATE Aggr
      SET    aggr.is_carry_on_rehire = CASE
                                         WHEN Aggr.is_carry_on_rehire IS NULL THEN
                                           sickrule.is_carry_on_rehire
                                         ELSE
                                           Aggr.is_carry_on_rehire
                                       END,
             aggr.rehired_days = CASE
                                   WHEN Aggr.rehired_days IS NULL THEN
                                     sickrule.rehired_days
                                   ELSE
                                     Aggr.rehired_days
                                 END,
             aggr.front_load_hours = CASE
                                       WHEN Aggr.front_load_hours IS NULL THEN
                                         sickrule.front_load_hours
                                       ELSE
                                         Aggr.front_load_hours
                                     END,
             aggr.max_accrual_per_year = CASE
                                           WHEN Aggr.max_accrual_per_year IS NULL THEN
                                             sickrule.max_accrual_per_year
                                           ELSE
                                      Aggr.max_accrual_per_year
                                         END,
             aggr.employee_min_work_hours = CASE
                                              WHEN Aggr.employee_min_work_hours IS NULL THEN
                                                sickrule.employee_min_work_hours
                                              ELSE
                                                Aggr.employee_min_work_hours
                                            END,
             aggr.employee_min_work_days = CASE
                                             WHEN Aggr.employee_min_work_days IS NULL THEN
                                               sickrule.employee_min_work_days
                                             ELSE
                                               Aggr.employee_min_work_days
                                           END,
             aggr.wait_period_days = CASE
                                       WHEN Aggr.wait_period_days IS NULL THEN
                                         sickrule.wait_period_days
                                       ELSE
                                         Aggr.wait_period_days
                                     END,
             aggr.isforceeligibility = CASE
                                         WHEN Aggr.isforceeligibility IS NULL THEN
                                           sickrule.isforceeligibility
                                         ELSE
                                           Aggr.isforceeligibility
                                       END,
             aggr.is_balance_carry_over = CASE
                                            WHEN Aggr.is_balance_carry_over IS NULL THEN
                                              sickrule.is_balance_carry_over
                                            ELSE
                                              Aggr.is_balance_carry_over
                                          END,
             aggr.balance_carry_over_cap = CASE
                                             WHEN Aggr.balance_carry_over_cap IS NULL THEN
                                               sickrule.balance_carry_over_cap
                                             ELSE
                                               Aggr.balance_carry_over_cap
                                           END,
             aggr.employee_min_weekly_work_hours = CASE
                                                     WHEN Aggr.employee_min_weekly_work_hours IS NULL THEN
                                                       sickrule.employee_min_weekly_work_hours
                                                     ELSE
                                                       Aggr.employee_min_weekly_work_hours
                                                   END,
             aggr.min_employees_count = CASE
                                          WHEN Aggr.min_employees_count IS NULL THEN
                                            sickrule.min_employees_count
                                          ELSE
                                            Aggr.min_employees_count
                                        END,
             aggr.max_employee_count = CASE
                                         WHEN Aggr.max_employee_count IS NULL THEN
                                           sickrule.max_employee_count
                                         ELSE
                                           Aggr.max_employee_count
                                       END,
             aggr.accrual_min_hours = CASE
                                        WHEN Aggr.accrual_min_hours IS NULL THEN
                                          sickrule.accrual_min_hours
                                        ELSE
                                          Aggr.accrual_min_hours
                                      END,
             aggr.accrual_rate = CASE
                              WHEN Aggr.accrual_rate IS NULL THEN
                                     sickrule.accrual_rate
                                   ELSE
                                     Aggr.accrual_rate
                                 END,
             aggr.is_payout = CASE
                                WHEN Aggr.is_payout IS NULL THEN
                                  sickrule.is_payout
                                ELSE
                                  Aggr.is_payout
                              END,
             aggr.is_show_on_check_stub = CASE
                                            WHEN Aggr.is_show_on_check_stub IS NULL THEN
                                              sickrule.is_show_on_check_stub
                                            ELSE
                                              Aggr.is_show_on_check_stub
                                          END,
             aggr.available_balance_cap = CASE
                                            WHEN Aggr.available_balance_cap IS NULL THEN
                                              sickrule.available_balance_cap
                                            ELSE
                                              Aggr.available_balance_cap
                                          END
      FROM   #tmp_aagrt aggr
             JOIN #tmp_sick_accrual_rule sickrule ON aggr.pool_sick_time_accrual_rule_id = sickrule.pool_sick_time_accrual_rule_id
                                                     AND aggr.rule_id = sickrule.rule_id
      WHERE  sickrule.is_deleted = 0
             AND sickrule.is_active = 1
             AND sickrule.record_type = 'Client_Sick_Pool'
             AND (Aggr.is_carry_on_rehire IS NULL
                   OR Aggr.rehired_days IS NULL
                   OR Aggr.front_load_hours IS NULL
                   OR Aggr.max_accrual_per_year IS NULL
                   OR Aggr.employee_min_work_hours IS NULL
                   OR Aggr.employee_min_work_days IS NULL
                   OR Aggr.wait_period_days IS NULL
                   OR Aggr.isforceeligibility IS NULL
                   OR Aggr.is_balance_carry_over IS NULL
                   OR Aggr.balance_carry_over_cap IS NULL
                   OR Aggr.employee_min_weekly_work_hours IS NULL
                   OR Aggr.min_employees_count IS NULL
                   OR Aggr.max_employee_count IS NULL
                   OR Aggr.accrual_min_hours IS NULL
                   OR Aggr.accrual_rate IS NULL
                   OR Aggr.is_payout IS NULL
                   OR Aggr.is_show_on_check_stub IS NULL
                   OR Aggr.available_balance_cap IS NULL)

      UPDATE Aggr
      SET    aggr.is_carry_on_rehire = CASE
                                         WHEN Aggr.is_carry_on_rehire IS NULL THEN
                                           sickrule.is_carry_on_rehire
                                         ELSE
                                           Aggr.is_carry_on_rehire
                                       END,
             aggr.rehired_days = CASE
                                   WHEN Aggr.rehired_days IS NULL THEN
                                     sickrule.rehired_days
                                   ELSE
                                     Aggr.rehired_days
                                 END,
             aggr.front_load_hours = CASE
                                       WHEN Aggr.front_load_hours IS NULL THEN
                                         sickrule.front_load_hours
                                       ELSE
                                         Aggr.front_load_hours
                                     END,
             aggr.max_accrual_per_year = CASE
                                           WHEN Aggr.max_accrual_per_year IS NULL THEN
                                             sickrule.max_accrual_per_year
                                           ELSE
                                            Aggr.max_accrual_per_year
                                         END,
             aggr.employee_min_work_hours = CASE
                                              WHEN Aggr.employee_min_work_hours IS NULL THEN
                                                sickrule.employee_min_work_hours
                                              ELSE
                                                Aggr.employee_min_work_hours
                                            END,
             aggr.employee_min_work_days = CASE
                                             WHEN Aggr.employee_min_work_days IS NULL THEN
                                               sickrule.employee_min_work_days
                                             ELSE
                                               Aggr.employee_min_work_days
                                           END,
             aggr.wait_period_days = CASE
                                       WHEN Aggr.wait_period_days IS NULL THEN
                                         sickrule.wait_period_days
                                       ELSE
                                         Aggr.wait_period_days
                                     END,
             aggr.isforceeligibility = CASE
                                         WHEN Aggr.isforceeligibility IS NULL THEN
                                           sickrule.isforceeligibility
                                         ELSE
                                           Aggr.isforceeligibility
                                       END,
             aggr.is_balance_carry_over = CASE
                                            WHEN Aggr.is_balance_carry_over IS NULL THEN
                                              sickrule.is_balance_carry_over
                                            ELSE
                                              Aggr.is_balance_carry_over
                                          END,
             aggr.balance_carry_over_cap = CASE
                                             WHEN Aggr.balance_carry_over_cap IS NULL THEN
                                               sickrule.balance_carry_over_cap
                                             ELSE
                                               Aggr.balance_carry_over_cap
                                           END,
             aggr.employee_min_weekly_work_hours = CASE
                                                     WHEN Aggr.employee_min_weekly_work_hours IS NULL THEN
                                                       sickrule.employee_min_weekly_work_hours
                                                     ELSE
                                                       Aggr.employee_min_weekly_work_hours
                                                   END,
             aggr.min_employees_count = CASE
                                          WHEN Aggr.min_employees_count IS NULL THEN
                                            sickrule.min_employees_count
                                          ELSE
                                            Aggr.min_employees_count
                                        END,
             aggr.max_employee_count = CASE
                                         WHEN Aggr.max_employee_count IS NULL THEN
                                           sickrule.max_employee_count
                                         ELSE
                                           Aggr.max_employee_count
                                       END,
             aggr.accrual_min_hours = CASE
                                        WHEN Aggr.accrual_min_hours IS NULL THEN
                                          sickrule.accrual_min_hours
                                        ELSE
                                          Aggr.accrual_min_hours
                                      END,
             aggr.accrual_rate = CASE
                                   WHEN Aggr.accrual_rate IS NULL THEN
                                     sickrule.accrual_rate
                                   ELSE
                                     Aggr.accrual_rate
                                 END,
             aggr.is_payout = CASE
                                WHEN Aggr.is_payout IS NULL THEN
                                  sickrule.is_payout
                                ELSE
                                  Aggr.is_payout
                              END,
             aggr.is_show_on_check_stub = CASE
                                            WHEN Aggr.is_show_on_check_stub IS NULL THEN
                                              sickrule.is_show_on_check_stub
                                            ELSE
                                              Aggr.is_show_on_check_stub
                                          END,
             aggr.available_balance_cap = CASE
                                            WHEN Aggr.available_balance_cap IS NULL THEN
                                              sickrule.available_balance_cap
                                            ELSE
                                              Aggr.available_balance_cap
                                          END
      FROM   #tmp_aagrt aggr
             JOIN #tmp_sick_accrual_rule sickrule ON aggr.client_employee_sick_time_accrual_id = sickrule.client_employee_sick_time_accrual_id
      WHERE  sickrule.is_deleted = 0
             AND sickrule.is_active = 1
             AND sickrule.record_type = 'Client_Employee'
             AND (Aggr.is_carry_on_rehire IS NULL
                   OR Aggr.rehired_days IS NULL
                   OR Aggr.front_load_hours IS NULL
                   OR Aggr.max_accrual_per_year IS NULL
                   OR Aggr.employee_min_work_hours IS NULL
                   OR Aggr.employee_min_work_days IS NULL
                   OR Aggr.wait_period_days IS NULL
                   OR Aggr.isforceeligibility IS NULL
                   OR Aggr.is_balance_carry_over IS NULL
                   OR Aggr.balance_carry_over_cap IS NULL
                   OR Aggr.employee_min_weekly_work_hours IS NULL
                   OR Aggr.min_employees_count IS NULL
                   OR Aggr.max_employee_count IS NULL
                   OR Aggr.accrual_min_hours IS NULL
                   OR Aggr.accrual_rate IS NULL
                   OR Aggr.is_payout IS NULL
                   OR Aggr.is_show_on_check_stub IS NULL
                   OR Aggr.available_balance_cap IS NULL)

      UPDATE Aggr
      SET    aggr.is_carry_on_rehire = CASE
                                         WHEN Aggr.is_carry_on_rehire IS NULL THEN
                                           sickrule.is_carry_on_rehire
                                         ELSE
                                           Aggr.is_carry_on_rehire
                                       END,
             aggr.rehired_days = CASE
                                   WHEN Aggr.rehired_days IS NULL THEN
                                     sickrule.rehired_days
                                   ELSE
                                     Aggr.rehired_days
                                 END,
             aggr.front_load_hours = CASE
                                       WHEN Aggr.front_load_hours IS NULL THEN
                                         sickrule.front_load_hours
                                       ELSE
                                         Aggr.front_load_hours
                                     END,
             aggr.max_accrual_per_year = CASE
                                           WHEN Aggr.max_accrual_per_year IS NULL THEN
                                             sickrule.max_accrual_per_year
                                           ELSE
                                             Aggr.max_accrual_per_year
                                       END,
             aggr.employee_min_work_hours = CASE
                                              WHEN Aggr.employee_min_work_hours IS NULL THEN
                                                sickrule.employee_min_work_hours
                                              ELSE
                                                Aggr.employee_min_work_hours
                                            END,
             aggr.employee_min_work_days = CASE
                                             WHEN Aggr.employee_min_work_days IS NULL THEN
                                               sickrule.employee_min_work_days
                                             ELSE
                                               Aggr.employee_min_work_days
                                           END,
             aggr.wait_period_days = CASE
                                       WHEN Aggr.wait_period_days IS NULL THEN
                                         sickrule.wait_period_days
                                       ELSE
                                         Aggr.wait_period_days
                                     END,
             aggr.isforceeligibility = CASE
                                         WHEN Aggr.isforceeligibility IS NULL THEN
                                           sickrule.isforceeligibility
                                         ELSE
                                           Aggr.isforceeligibility
                                       END,
             aggr.is_balance_carry_over = CASE
                                            WHEN Aggr.is_balance_carry_over IS NULL THEN
                                              sickrule.is_balance_carry_over
                                            ELSE
                                              Aggr.is_balance_carry_over
                                          END,
             aggr.balance_carry_over_cap = CASE
                                             WHEN Aggr.balance_carry_over_cap IS NULL THEN
                                               sickrule.balance_carry_over_cap
                                             ELSE
                                               Aggr.balance_carry_over_cap
                                           END,
             aggr.employee_min_weekly_work_hours = CASE
                                                     WHEN Aggr.employee_min_weekly_work_hours IS NULL THEN
                                                       sickrule.employee_min_weekly_work_hours
                                                     ELSE
                                                       Aggr.employee_min_weekly_work_hours
                                                   END,
             aggr.min_employees_count = CASE
                                          WHEN Aggr.min_employees_count IS NULL THEN
                                            sickrule.min_employees_count
                                          ELSE
                                            Aggr.min_employees_count
                                        END,
             aggr.max_employee_count = CASE
                                         WHEN Aggr.max_employee_count IS NULL THEN
                                           sickrule.max_employee_count
                                         ELSE
                                           Aggr.max_employee_count
                                       END,
             aggr.accrual_min_hours = CASE
                                        WHEN Aggr.accrual_min_hours IS NULL THEN
                                          sickrule.accrual_min_hours
                                        ELSE
                                          Aggr.accrual_min_hours
                                      END,
             aggr.accrual_rate = CASE
                                   WHEN Aggr.accrual_rate IS NULL THEN
                                     sickrule.accrual_rate
                                   ELSE
                                     Aggr.accrual_rate
                                 END,
             aggr.is_payout = CASE
                                WHEN Aggr.is_payout IS NULL THEN
                                  sickrule.is_payout
                                ELSE
                                  Aggr.is_payout
                              END,
             aggr.is_show_on_check_stub = CASE
                                            WHEN Aggr.is_show_on_check_stub IS NULL THEN
                                              sickrule.is_show_on_check_stub
                                            ELSE
                                              Aggr.is_show_on_check_stub
                                          END,
             aggr.available_balance_cap = CASE
                                            WHEN Aggr.available_balance_cap IS NULL THEN
                                              sickrule.available_balance_cap
                                            ELSE
                                              Aggr.available_balance_cap
                                          END
      FROM   #tmp_aagrt aggr
             JOIN #tmp_sick_accrual_rule sickrule ON aggr.client_sick_time_rule_id = sickrule.client_sick_time_rule_id
      WHERE  sickrule.is_deleted = 0
             AND sickrule.is_active = 1
             AND sickrule.record_type = 'Client'
             AND (Aggr.is_carry_on_rehire IS NULL
                   OR Aggr.rehired_days IS NULL
                   OR Aggr.front_load_hours IS NULL
                   OR Aggr.max_accrual_per_year IS NULL
                   OR Aggr.employee_min_work_hours IS NULL
                   OR Aggr.employee_min_work_days IS NULL
                   OR Aggr.wait_period_days IS NULL
                   OR Aggr.isforceeligibility IS NULL
                   OR Aggr.is_balance_carry_over IS NULL
                   OR Aggr.balance_carry_over_cap IS NULL
                   OR Aggr.employee_min_weekly_work_hours IS NULL
                   OR Aggr.min_employees_count IS NULL
                   OR Aggr.max_employee_count IS NULL
                   OR Aggr.accrual_min_hours IS NULL
                   OR Aggr.accrual_rate IS NULL
                   OR Aggr.is_payout IS NULL
                   OR Aggr.is_show_on_check_stub IS NULL
                   OR Aggr.available_balance_cap IS NULL)

      UPDATE Aggr
      SET    aggr.is_carry_on_rehire = CASE
                                         WHEN Aggr.is_carry_on_rehire IS NULL THEN
                                           sickrule.is_carry_on_rehire
                                         ELSE
                                           Aggr.is_carry_on_rehire
                                       END,
             aggr.rehired_days = CASE
                                   WHEN Aggr.rehired_days IS NULL THEN
                                     sickrule.rehired_days
                                   ELSE
                                     Aggr.rehired_days
                                 END,
             aggr.front_load_hours = CASE
                                       WHEN Aggr.front_load_hours IS NULL THEN
                                         sickrule.front_load_hours
                                       ELSE
                                         Aggr.front_load_hours
                                     END,
             aggr.max_accrual_per_year = CASE
                                           WHEN Aggr.max_accrual_per_year IS NULL THEN
                                             sickrule.max_accrual_per_year
                                           ELSE
                                             Aggr.max_accrual_per_year
                                         END,
             aggr.employee_min_work_hours = CASE
                                   WHEN Aggr.employee_min_work_hours IS NULL THEN
                                                sickrule.employee_min_work_hours
                                              ELSE
                                                Aggr.employee_min_work_hours
                                            END,
             aggr.employee_min_work_days = CASE
                                             WHEN Aggr.employee_min_work_days IS NULL THEN
                                               sickrule.employee_min_work_days
                                             ELSE
                                               Aggr.employee_min_work_days
                                           END,
             aggr.wait_period_days = CASE
                                       WHEN Aggr.wait_period_days IS NULL THEN
                                         sickrule.wait_period_days
                                       ELSE
                                         Aggr.wait_period_days
                                     END,
             aggr.isforceeligibility = CASE
                                         WHEN Aggr.isforceeligibility IS NULL THEN
                                           sickrule.isforceeligibility
                                         ELSE
                                           Aggr.isforceeligibility
                                       END,
             aggr.is_balance_carry_over = CASE
                                            WHEN Aggr.is_balance_carry_over IS NULL THEN
                                              sickrule.is_balance_carry_over
                                            ELSE
                                              Aggr.is_balance_carry_over
                                          END,
             aggr.balance_carry_over_cap = CASE
                                             WHEN Aggr.balance_carry_over_cap IS NULL THEN
                                               sickrule.balance_carry_over_cap
                                             ELSE
                                               Aggr.balance_carry_over_cap
                                           END,
             aggr.employee_min_weekly_work_hours = CASE
                                                     WHEN Aggr.employee_min_weekly_work_hours IS NULL THEN
                                                       sickrule.employee_min_weekly_work_hours
                                                     ELSE
                                                       Aggr.employee_min_weekly_work_hours
                                                   END,
             aggr.min_employees_count = CASE
                                          WHEN Aggr.min_employees_count IS NULL THEN
                                            sickrule.min_employees_count
                                          ELSE
                                            Aggr.min_employees_count
                                        END,
             aggr.max_employee_count = CASE
                                         WHEN Aggr.max_employee_count IS NULL THEN
                                           sickrule.max_employee_count
                                         ELSE
                                           Aggr.max_employee_count
                                       END,
             aggr.accrual_min_hours = CASE
                                        WHEN Aggr.accrual_min_hours IS NULL THEN
                                          sickrule.accrual_min_hours
                                        ELSE
                                          Aggr.accrual_min_hours
                                      END,
             aggr.accrual_rate = CASE
                                   WHEN Aggr.accrual_rate IS NULL THEN
                                     sickrule.accrual_rate
                                   ELSE
                                Aggr.accrual_rate
                                 END,
             aggr.is_payout = CASE
                                WHEN Aggr.is_payout IS NULL THEN
                                  sickrule.is_payout
                                ELSE
                                  Aggr.is_payout
                              END,
             aggr.is_show_on_check_stub = CASE
                                            WHEN Aggr.is_show_on_check_stub IS NULL THEN
                                              sickrule.is_show_on_check_stub
                                            ELSE
                                              Aggr.is_show_on_check_stub
                                          END,
             aggr.available_balance_cap = CASE
                                            WHEN Aggr.available_balance_cap IS NULL THEN
                                              sickrule.available_balance_cap
                                            ELSE
                                              Aggr.available_balance_cap
                                          END
      FROM   #tmp_aagrt aggr
             JOIN #tmp_sick_accrual_rule sickrule ON aggr.rule_id = sickrule.rule_id
      WHERE  sickrule.is_deleted = 0
             AND sickrule.is_active = 1
             AND sickrule.record_type = 'Standard'
             AND (Aggr.is_carry_on_rehire IS NULL
                   OR Aggr.rehired_days IS NULL
                   OR Aggr.front_load_hours IS NULL
                   OR Aggr.max_accrual_per_year IS NULL
                   OR Aggr.employee_min_work_hours IS NULL
                   OR Aggr.employee_min_work_days IS NULL
                   OR Aggr.wait_period_days IS NULL
                   OR Aggr.isforceeligibility IS NULL
                   OR Aggr.is_balance_carry_over IS NULL
                   OR Aggr.balance_carry_over_cap IS NULL
                   OR Aggr.employee_min_weekly_work_hours IS NULL
                   OR Aggr.min_employees_count IS NULL
                   OR Aggr.max_employee_count IS NULL
                   OR Aggr.accrual_min_hours IS NULL
                   OR Aggr.accrual_rate IS NULL
                   OR Aggr.is_payout IS NULL
                   OR Aggr.is_show_on_check_stub IS NULL
                   OR Aggr.available_balance_cap IS NULL)

      UPDATE #tmp_aagrt
      SET    is_pool = 1 WHERE clientId IS NULL
	  AND client_sick_time_pool_id IS NOT NULL

      UPDATE #tmp_aagrt
      SET    is_pool = 0 WHERE clientId IS NOT NULL
	  AND client_sick_time_pool_id IS NULL;

      SELECT    DISTINCT
                aggr.employeeaccrualid,
                aggr.pool_accrual_id,
                aggr.eoremployeeid,
                aggr.clientid,
                aggr.rule_id,
                aggr.client_sick_time_rule_id,
                aggr.client_employee_sick_time_accrual_id,
                aggr.pool_sick_time_accrual_rule_id,
                aggr.client_sick_time_pool_id,
                aggr.workstate,
                aggr.city,
                aggr.totalworkedhours AS totalworkedhours,
                CONVERT(DECIMAL(18, 6), iif(aggr.front_load_hours > 0, (CASE
                                                                          WHEN aggr.max_accrual_per_year > 0
                                                                               AND aggr.front_load_hours >= aggr.max_accrual_per_year THEN
                                                                            aggr.max_accrual_per_year
                                                                          ELSE
                                                                            aggr.front_load_hours
                                                                        END), CASE
                                                                                WHEN (aggr.is_carry_on_rehire = 1
                                                                   AND DATEDIFF(DAY, aggr.prevworkeddate, isnull(rgp.first_start_date, aggr.lastworkeddate)) > aggr.rehired_days)
                                                                              THEN
                                                                                  iif(aggr.calculated_sick_time > aggr.max_accrual_per_year
                                                                                      AND aggr.max_accrual_per_year > 0, aggr.max_accrual_per_year, aggr.calculated_sick_time)
                                                                                WHEN aggr.max_accrual_per_year > 0
                                                                                     AND (maxreachedemp.total_sick_time_availble
                                                                                          + iif(/*this is for reduced work hours in adjustment batches*/aggr.calculated_sick_time<0,
                                                                                          aggr.calculated_sick_time, 0) +
                                                                                          + iif( maxreachedemp.prev_year_sick_time_available < 0, 0, maxreachedemp.prev_year_sick_time_available) >=
                                                                                          aggr.max_accrual_per_year) THEN
                                                                                  0
                                                                                ELSE
                                                                                  CASE
                                                                                    WHEN aggr.max_accrual_per_year > 0
                                                                                         AND (aggr.prevyearsicktimeavailable >= aggr.max_accrual_per_year) THEN
                                                                                      0
                                                                                    WHEN aggr.max_accrual_per_year > 0
                                                                                         AND (aggr.calculated_sick_time
                                                                                              + aggr.prevyearsicktimeavailable >= aggr.max_accrual_per_year) THEN
                                                                                      iif(aggr.max_accrual_per_year > aggr.prevyearsicktimeavailable,
                                                                                      iif(aggr.prevyearsicktimeavailable < 0, aggr.max_accrual_per_year, aggr.max_accrual_per_year - (
                                                                                                                                                         isnull(aggr.prevyearsicktimeavailable, 0)
                                                                                                      + isnull( sprocess.total_sick_time_availble, 0))), 0)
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
                                                AND DATEDIFF(DAY, aggr.prevworkeddate, isnull(rgp.first_start_date, aggr.lastworkeddate)) > aggr.rehired_days) THEN
                                            aggr.currentsicktimetaken
                                          ELSE
                                            aggr.totalsicktimetaken
                                        END) AS totalsicktimetaken,
                aggr.max_accrual_per_year AS max_accrual_per_year,
                aggr.currenttotal,
                CONVERT(DECIMAL(18, 6), iif(aggr.front_load_hours > 0, 0, (CASE
                                                                             WHEN (aggr.is_carry_on_rehire = 1
                                                                                   AND DATEDIFF(DAY, aggr.prevworkeddate, isnull(rgp.first_start_date, aggr.lastworkeddate)) > aggr.rehired_days) THEN
                                                                               0
                                                                             ELSE
                                                                               aggr.prevyearsicktimeavailable
                                                                           END))) AS prevyearsicktimeavailable,
                CASE
                  WHEN (aggr.employee_min_work_hours > 0
                         OR aggr.employee_min_work_days > 0
                         OR aggr.wait_period_days > 0)
                       AND ((iif(isnull(ovl.is_only_void, 0)=1, 0, isnull(aggr.totalworkedhours, 0))
                             + COALESCE(aggr.prevhours, 0) < aggr.employee_min_work_hours) -- min work hours
                             OR (isnull(aggr.employeeworkdays, 0) < aggr.employee_min_work_days) -- min work Days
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
                aggr.available_balance_cap,
                aggr.firstworkeddate,
                aggr.emptotalworkedhrs,
                aggr.is_pool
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
                                            AND aggrt.rule_id = sp.rule_id) AS maxreachedemp ON maxreachedemp.client_id = aggr.clientid
                                                                                                AND maxreachedemp.eor_employee_id = aggr.eoremployeeid
                                                                                                AND maxreachedemp.rule_id = aggr.rule_id
      LEFT JOIN #onliy_void_list ovl ON ovl.eor_employee_id = aggr.eoremployeeid
                                        AND ovl.client_id = aggr.clientid
                                        AND ovl.rule_id = aggr.rule_id
      WHERE     aggr.is_pool = 0;

      UPDATE F
      SET    f.iseligible = onf.is_eligible
      FROM   #tmp_f_data f
             JOIN (SELECT CASE
                            WHEN (inf.employee_min_work_hours > 0
                                   OR inf.employee_min_work_days > 0
                                   OR inf.wait_period_days > 0)
                                 AND ((inf.emptotalworkedhrs < inf.employee_min_work_hours) -- min work hours
                                       OR (inf.employeeworkdays < inf.employee_min_work_days) -- min work Days
                                       OR (DATEDIFF(DAY, inf.firstworkeddate, GETDATE()) < inf.wait_period_days))--Wait period
                                 AND (inf.isforceeligibility = 0) THEN
                              0
                            ELSE
                              1
                          END AS Is_Eligible,
                          inf.*
                   FROM   #tmp_f_data inf) onf ON f.eoremployeeid = onf.eoremployeeid
                                                  AND f.clientid = onf.clientid
                                                  AND f.rule_id = onf.rule_id
                                                  AND f.iseligible != onf.is_eligible

      SELECT fdt.*,
             row_number()
               OVER (
                 ORDER BY isnull(pool_sick_time_accrual_rule_id, 0) DESC, isnull(client_employee_sick_time_accrual_id, 0) DESC, isnull(client_sick_time_rule_id, 0) DESC, isnull(rule_id, 0) DESC) AS
             row_num
      INTO   #tmp_pre_final_data
      FROM   #tmp_f_data fdt

      UPDATE Pf
      SET    pf.pool_sick_time_accrual_rule_id = ipf.pool_sick_time_accrual_rule_id
      FROM   #tmp_pre_final_data pf
             JOIN #tmp_pre_final_data ipf ON ipf.rule_id = pf.rule_id
                                             AND ipf.eoremployeeid = pf.eoremployeeid
                                             AND ipf.clientid = pf.clientid
      WHERE  Pf.pool_sick_time_accrual_rule_id IS NULL
             AND ipf.pool_sick_time_accrual_rule_id IS NOT NULL

      UPDATE Pf
      SET    pf.client_sick_time_rule_id = ipf.client_sick_time_rule_id
      FROM   #tmp_pre_final_data pf
             JOIN #tmp_pre_final_data ipf ON ipf.rule_id = pf.rule_id
                                             AND ipf.eoremployeeid = pf.eoremployeeid
                                             AND ipf.clientid = pf.clientid
      WHERE  Pf.client_sick_time_rule_id IS NULL
             AND ipf.client_sick_time_rule_id IS NOT NULL

      SELECT MAX(COALESCE(f.pool_sick_time_accrual_rule_id, f.client_employee_sick_time_accrual_id, f.client_sick_time_rule_id, 0)) AS hrule_id,
             f.client_sick_time_pool_id,
             f.rule_id,
             f.clientid,
             f.eoremployeeid,
             SUM(f.totalworkedhours) AS totalworkedhours,
             SUM(f.totalsicktimeavailable) AS totalsicktimeavailable,
             SUM(f.totalsicktimetaken) AS totalsicktimetaken,
             NULL AS available_balance_cap,
             NULL AS is_show_on_check_stub,
             NULL AS is_payout,
             CONVERT(DECIMAL(18, 6), NULL) AS accrual_rate,
             CONVERT(DECIMAL(18, 6), NULL) AS accrual_min_hours,
             NULL AS max_employee_count,
             NULL AS min_employees_count,
             CONVERT(DECIMAL(18, 6), NULL) AS employee_min_weekly_work_hours,
             NULL AS isforceeligibility,
             CONVERT(DECIMAL(18, 6), NULL) AS front_load_hours,
             CONVERT(DECIMAL(18, 6), NULL) AS wait_period_days,
             NULL AS rehired_days,
             NULL AS is_carry_on_rehire,
             NULL AS employee_min_work_days,
             CONVERT(DECIMAL(18, 6), NULL) AS employee_min_work_hours,
             CONVERT(DECIMAL(18, 6), NULL) AS balance_carry_over_cap,
             NULL AS is_balance_carry_over,
             CONVERT(DATE, NULL) AS rehireDate,
             NULL AS isRehire,
             CONVERT(DECIMAL(18, 6), NULL) AS partialHours,
             NULL AS isEligible,
             CONVERT(DECIMAL(18, 6), NULL) AS prevyearsicktimeavailable,
             CONVERT(DECIMAL(18, 6), NULL) AS currentTotal,
             NULL AS max_accrual_per_year,
             CONVERT(DATE, NULL) AS lastPaidDate,
             CONVERT(DATE, NULL) AS lastWorkedDate,
             NULL AS employeeworkdays,
             CONVERT(VARCHAR(50), NULL) AS city,
             CONVERT(VARCHAR(50), NULL) AS workState,
             NULL AS employeeaccrualid,
             CONVERT(DATE, NULL) AS First_Worked_Date,
             CONVERT(DECIMAL(18, 6), NULL) AS All_Years_Worked_Hours,
             f.is_pool
      INTO   #tmp_final_data
      FROM   #tmp_pre_final_data f
      GROUP  BY --COALESCE(f.Client_Employee_Sick_Time_Accrual_Id,f.Client_Sick_Time_Rule_Id,0),
        f.rule_id,
        f.clientid,
        f.eoremployeeid,
        f.client_sick_time_pool_id,
        f.is_pool

      UPDATE Ft
      SET    ft.available_balance_cap = pft.available_balance_cap,
             ft.is_show_on_check_stub = pft.is_show_on_check_stub,
             ft.is_payout = pft.is_payout,
             ft.accrual_rate = pft.accrual_rate,
             ft.accrual_min_hours = pft.accrual_min_hours,
             ft.max_employee_count = pft.max_employee_count,
             ft.min_employees_count = pft.min_employees_count,
             ft.employee_min_weekly_work_hours = pft.employee_min_weekly_work_hours,
             ft.isforceeligibility = pft.isforceeligibility,
             ft.front_load_hours = pft.front_load_hours,
             ft.wait_period_days = pft.wait_period_days,
             ft.rehired_days = pft.rehired_days,
             ft.is_carry_on_rehire = pft.is_carry_on_rehire,
             ft.employee_min_work_days = pft.employee_min_work_days,
             ft.employee_min_work_hours = pft.employee_min_work_hours,
             ft.balance_carry_over_cap = pft.balance_carry_over_cap,
             ft.is_balance_carry_over = pft.is_balance_carry_over,
             ft.rehiredate = pft.rehiredate,
             ft.isrehire = pft.isrehire,
             ft.partialhours = pft.partialhours,
             ft.iseligible = pft.iseligible,
             ft.prevyearsicktimeavailable = pft.prevyearsicktimeavailable,
             ft.currenttotal = pft.currenttotal,
             ft.max_accrual_per_year = pft.max_accrual_per_year,
             ft.lastpaiddate = pft.lastpaiddate,
             ft.lastworkeddate = pft.lastworkeddate,
             ft.employeeworkdays = pft.employeeworkdays,
             ft.city = pft.city,
             ft.workstate = pft.workstate,
             ft.employeeaccrualid = pft.employeeaccrualid,
             ft.first_worked_date = pft.firstworkeddate,
             ft.all_years_worked_hours = pft.emptotalworkedhrs
      FROM   #tmp_final_data ft
             JOIN #tmp_pre_final_data pft ON pft.rule_id = ft.rule_id
                                             AND pft.eoremployeeid = ft.eoremployeeid
                                             AND (pft.clientid = ft.clientid
                                                  AND pft.is_pool = ft.is_pool
                                                  AND pft.is_pool = 0)
                                              OR (pft.is_pool = 1
                                                  AND pft.is_pool = ft.is_pool)
                                                 AND ft.hrule_id = COALESCE(pft.pool_sick_time_accrual_rule_id, pft.client_employee_sick_time_accrual_id, pft.client_sick_time_rule_id, 0)
                                                 AND pft.rule_id = ft.rule_id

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
               WHEN calcData.totalsicktimeavailable < 0
                    AND calcData.max_accrual_per_year > 0 THEN
                 iif(calcData.totalsicktimeavailable * -1 > calcData.max_accrual_per_year, -1 * calcData.max_accrual_per_year, calcData.totalsicktimeavailable)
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
             calcData.workstate AS state,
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
             row_number()
               OVER (
                 ORDER BY calcData.hrule_id DESC) AS rowNum,
             calcData.first_worked_date,
             calcData.all_years_worked_hours,
             calcData.client_sick_time_pool_id
      INTO   #tmp_final_raw_data
      FROM   CapsPay.Sick_Time_Accrual_Processed_Data procData
      JOIN   #tmp_final_data calcData ON procData.employee_accrual_id = calcData.employeeaccrualid
                                         AND calcData.employeeaccrualid IS NOT NULL
      WHERE  procData.is_deleted = 0
             AND calcData.is_pool = 0			 
		
		UPDATE msg SET msg.is_Rehire=1
		FROM CapsPay.Migrated_Employees_Sick_Time_Eligibility_Data msg
		JOIN #employee_work_days_final empfnl ON empfnl.Rule_Id = msg.Rule_Id
		AND empfnl.eor_employee_id = msg.Eor_Employee_Id
		AND msg.Client_Id=empfnl.client_id
		AND empfnl.is_rehire=1
		WHERE msg.Is_Rehire=0;

		SELECT msg.Client_Id,msg.Eor_Employee_Id,msg.Rule_Id,MIN(empfnl.work_start_date) AS work_start_date,empfnl.rehired_days
		INTO #minworkdateforrehirecompare
		FROM CapsPay.Migrated_Employees_Sick_Time_Eligibility_Data msg
		JOIN #employee_work_days_final empfnl ON empfnl.Rule_Id = msg.Rule_Id
		AND empfnl.eor_employee_id = msg.Eor_Employee_Id
		AND msg.Client_Id=empfnl.client_id
	    AND empfnl.is_deleted=0
		WHERE msg.Is_Rehire=0
		GROUP BY msg.Client_Id,msg.Eor_Employee_Id,msg.Rule_Id,empfnl.rehired_days;
	
		SELECT msg.Client_Id,msg.Eor_Employee_Id,msg.Rule_Id,msg.Migrated_Last_Worked_Date,mwg.work_start_date,DATEDIFF(DAY,msg.Migrated_Last_Worked_Date,mwg.work_start_date) AS daysdiff,mwg.rehired_days
		INTO #migratedrehireemployeeslist
		FROM #minworkdateforrehirecompare mwg
		JOIN CapsPay.Migrated_Employees_Sick_Time_Eligibility_Data msg ON msg.Client_Id = mwg.Client_Id
		AND msg.Eor_Employee_Id = mwg.Eor_Employee_Id AND msg.Rule_Id = mwg.Rule_Id

		UPDATE msg SET msg.is_Rehire=1
		FROM CapsPay.Migrated_Employees_Sick_Time_Eligibility_Data msg
		JOIN #migratedrehireemployeeslist empfnl ON empfnl.Rule_Id = msg.Rule_Id
		AND empfnl.eor_employee_id = msg.Eor_Employee_Id
		AND msg.Client_Id=empfnl.client_id
		WHERE msg.Is_Rehire=0
		AND empfnl.daysdiff>rehired_days;

			SELECT client_id,
             client_sick_time_pool_id,
             eor_employee_id,
             pool_sick_time_accrual_rule_id,
             client_employee_sick_time_accrual_id,
             client_sick_time_rule_id,
             rule_id,
             work_state,
             isnull(city, '') AS city,
             SUM(totalnumberofworkdays) AS totalNumberOfWorkDays,
             SUM(sick_time_hours) AS total_worked_hours
      INTO   #empdays
      FROM   (SELECT client_id,
                     client_sick_time_pool_id,
                     eor_employee_id,
                     pool_sick_time_accrual_rule_id,
                     client_employee_sick_time_accrual_id,
                     client_sick_time_rule_id,
                     rule_id,
                     totalnumberofworkdays AS totalNumberOfWorkDays,
                     sick_time_hours,
                     work_state,
                     city
              FROM   #employee_work_days_final
              WHERE  is_deleted = 0) AS a
      GROUP  BY
        client_id,
        client_sick_time_pool_id,
        eor_employee_id,
        work_state,
        city,
        pool_sick_time_accrual_rule_id,
        client_employee_sick_time_accrual_id,
        client_sick_time_rule_id,
        rule_id;

		UPDATE msg SET msg.Total_Worked_Hours=emp.total_worked_hours,
		msg.Total_Number_Of_Days=emp.totalNumberOfWorkDays
		FROM CapsPay.Migrated_Employees_Sick_Time_Eligibility_Data msg
		JOIN #empdays emp ON emp.eor_employee_id = msg.Eor_Employee_Id
		AND emp.client_id=msg.Client_Id
		AND emp.Rule_Id=msg.Rule_Id
		WHERE msg.Is_Rehire=0
		AND EXISTS(SELECT 1
		FROM #tmp_migrated_employee t
		WHERE t.Eor_Employee_Id=msg.Eor_Employee_Id
		AND t.Client_Id=msg.Client_Id
		AND t.Rule_Id=msg.Rule_Id);

		UPDATE msg SET msg.Last_Paid_Date=emp.lastPaidDate,msg.Last_Worked_Date=emp.lastWorkedDate
		FROM CapsPay.Migrated_Employees_Sick_Time_Eligibility_Data msg
		JOIN #tmp_final_raw_data emp ON emp.calcData_eoremployeeid = msg.Eor_Employee_Id
		AND emp.calcData_clientid=msg.Client_Id
		AND emp.calcData_rule_id=msg.Rule_Id
		WHERE msg.Is_Rehire=0
		AND EXISTS(SELECT 1
		FROM #tmp_migrated_employee t
		WHERE t.Eor_Employee_Id=msg.Eor_Employee_Id
		AND t.Client_Id=msg.Client_Id
		AND t.Rule_Id=msg.Rule_Id);
		
		DROP TABLE IF EXISTS #eligible
			SELECT DISTINCT msg.Eor_Employee_Id,msg.Client_Id,msg.Rule_Id,msg.Migrated_Employees_Sick_Time_Eligibility_Data_Id
			INTO #eligible
			FROM #tmp_migrated_employee t
			JOIN CapsPay.Migrated_Employees_Sick_Time_Eligibility_Data msg ON msg.Eor_Employee_Id = t.Eor_Employee_Id
			AND msg.Client_Id = t.Client_Id AND msg.Rule_Id = t.Rule_Id
			JOIN #tmp_sick_accrual_rule sr ON sr.Rule_Id=msg.Rule_Id
			WHERE sr.Employee_Min_Work_Hours<=(msg.Migrated_Total_Worked_Hours+msg.Total_Worked_Hours)
			AND sr.Employee_Min_Work_Days<=(msg.Migrated_Total_Number_Of_Days+msg.Total_Number_Of_Days)
			AND sr.Wait_Period_Days<=DATEDIFF(DAY,msg.Migrated_First_Work_Start_Date,GETDATE())
			AND sr.Record_type='Standard'
			AND msg.Is_Rehire=0
			
			DROP TABLE IF EXISTS #noteligible
			SELECT DISTINCT msg.Eor_Employee_Id,msg.Client_Id,msg.Rule_Id,msg.Migrated_Employees_Sick_Time_Eligibility_Data_Id
			INTO #noteligible
			FROM #tmp_migrated_employee t
			JOIN CapsPay.Migrated_Employees_Sick_Time_Eligibility_Data msg ON msg.Eor_Employee_Id = t.Eor_Employee_Id
			AND msg.Client_Id = t.Client_Id AND msg.Rule_Id = t.Rule_Id
			JOIN #tmp_sick_accrual_rule sr ON sr.Rule_Id=msg.Rule_Id			
			WHERE NOT EXISTS(SELECT 1
			FROM #eligible elg
			WHERE elg.Migrated_Employees_Sick_Time_Eligibility_Data_Id=msg.Migrated_Employees_Sick_Time_Eligibility_Data_Id)
			AND sr.Record_type='Standard'

			UPDATE sp SET sp.isEligible=1
			FROM #eligible t
			JOIN #tmp_final_raw_data sp ON sp.calcData_clientid = t.Client_Id
			AND sp.calcData_eoremployeeid = t.Eor_Employee_Id
			AND sp.calcData_rule_id = t.Rule_Id

			UPDATE sp SET sp.isEligible=0
			FROM #noteligible t
			JOIN #tmp_final_raw_data sp ON sp.calcData_clientid = t.Client_Id
			AND sp.calcData_eoremployeeid = t.Eor_Employee_Id
			AND sp.calcData_rule_id = t.Rule_Id;

			UPDATE sp SET sp.rehireDate=mwg.work_start_date
			FROM #noteligible t
			JOIN #tmp_final_raw_data sp ON sp.calcData_clientid = t.Client_Id
			AND sp.calcData_eoremployeeid = t.Eor_Employee_Id
			AND sp.calcData_rule_id = t.Rule_Id
			JOIN #migratedrehireemployeeslist mwg ON mwg.Client_Id = t.Client_Id
			AND mwg.Eor_Employee_Id = t.Eor_Employee_Id
			AND mwg.Rule_Id = t.Rule_Id;
			

      UPDATE procData
      SET    procData.Total_Worked_Hours = iif(rdata.isrehire = 1, rdata.totalworkedhours, procData.total_worked_hours
                                                                                           + rdata.totalworkedhours),
             procData.Total_Sick_Time_Availble = iif(rdata.front_load_hours > 0, CASE
                                                                                   WHEN rdata.calcdata_max_accrual_per_year > 0
                                                                                        AND rdata.front_load_hours >= rdata.calcdata_max_accrual_per_year THEN
                                                                                     rdata.calcdata_max_accrual_per_year
                                                                                   ELSE
                                                                                     rdata.front_load_hours
                                                                                 END, iif(rdata.isrehire = 0, iif((procData.total_sick_time_availble
                                                                                                                   + rdata.totalsicktimeavailable
                                                                                                                   + prevyearsicktimeavailable) > rdata.calcdata_max_accrual_per_year
                                                                                                                  AND rdata.calcdata_max_accrual_per_year > 0
                                                                                                                  AND (procData.total_sick_time_availble
                                                                                                                       + rdata.totalsicktimeavailable) < rdata.calcdata_max_accrual_per_year, iif(
                                                                                                              procData.prev_year_sick_time_available > rdata.calcdata_max_accrual_per_year, 0,
                                                                                                              procData.total_sick_time_availble + (rdata.calcdata_max_accrual_per_year -
                                                                                                                                                   (procData.total_sick_time_availble
                                                                                                              + prevyearsicktimeavailable))), iif(
                                                                                                              (procData.total_sick_time_availble
                                                                                                               + rdata.totalsicktimeavailable) > rdata.calcdata_max_accrual_per_year
                                                                                        AND rdata.calcdata_max_accrual_per_year > 0, rdata.calcdata_max_accrual_per_year,
                                                                                                                                              procData.total_sick_time_availble
                                                                                                                                              + rdata.totalsicktimeavailable)),
                                                                                                                           rdata.totalsicktimeavailable)),
             procData.Total_Sick_Time_Taken = iif(rdata.isrehire = 0, procData.total_sick_time_taken
                                                                      + rdata.totalsicktimetaken, rdata.totalsicktimetaken),
             procData.prev_year_sick_time_available = iif(rdata.front_load_hours > 0, 0, iif(rdata.isrehire = 0, procData.prev_year_sick_time_available, 0)),
             procData.Last_Worked_Date = rData.lastworkeddate,
             procData.Last_Paid_Date = rData.lastpaiddate,
             procData.Num_Worked_Days = rData.employeeworkdays,
             procData.Last_Run_Date = GETDATE(),
             procData.Is_Eligible = iif(isnull(rdata.isforceeligibility, 0) = 1, 1, rdata.iseligible),
             procData.partial_hours = iif(rdata.isrehire = 1, 0, procData.partial_hours),
             procData.rule_id = calcdata_rule_id,
             procData.processed_week_number = @V_Week_number,
             procData.tmp_id = 1,
             procData.Rehire_Date = isnull(rdata.rehiredate, procData.rehire_date),
             procData.First_Worked_Date = rdata.first_worked_date,
             procData.All_Years_Worked_Hours = rdata.all_years_worked_hours,
			 procData.Updated_On = GETDATE(),
			 procData.Updated_By =  @P_User_Id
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
      SET    procData.Total_Sick_Time_Availble = iif(rdata.front_load_hours > 0, rdata.front_load_hours, iif(isnull(rdata.rle_max_accrual_per_year, 0) = 0, procData.total_sick_time_availble
                                                                                                                                                            + procData.partial_hours,
                                                                                                                iif(procData.total_sick_time_availble
                                                                                                                    + procData.prev_year_sick_time_available
                                                                                                                    + procData.partial_hours <=
                                                                                                                    isnull(rdata.rle_max_accrual_per_year, 0),
                                                      procData.total_sick_time_availble
                                                                                                                + procData.partial_hours,
                                                                                                                iif(procData.total_sick_time_availble
                                                                                                                    + procData.prev_year_sick_time_available
                                                                                                                    + procData.partial_hours >
                                                                                                                    isnull(rdata.rle_max_accrual_per_year, 0)
                                                                                                                    AND procData.total_sick_time_availble
                                                                                                                        + procData.prev_year_sick_time_available <
                                                                                                                        isnull(rdata.rle_max_accrual_per_year, 0),
                                                                                                                procData.total_sick_time_availble + (
                                                                                                                isnull(rdata.rle_max_accrual_per_year, 0) - (
                                                                                                                procData.total_sick_time_availble
                                                                                                                + procData.prev_year_sick_time_available)),
                                                                                                                       isnull(rdata.rle_max_accrual_per_year, 0))))),
			 procData.Updated_On = GETDATE(),
			 procData.Updated_By =  @P_User_Id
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
             AND isnull(procData.partial_hours, 0) > 0
             AND (procData.total_sick_time_availble
                  + procData.prev_year_sick_time_available) < isnull(rdata.rle_max_accrual_per_year, 0)

      UPDATE procData
      SET    procData.partial_hours = (((procData.total_worked_hours * rdata.accrual_rate) / (iif(isnull(rdata.accrual_min_hours, 0) != 0, rdata.accrual_min_hours, 1))) -
                                       procData.total_sick_time_availble),
			 procData.Updated_On = GETDATE(),
			 procData.Updated_By =  @P_User_Id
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
      SET    procData.Total_Sick_Time_Availble = iif(rdata.front_load_hours > 0, rdata.front_load_hours, iif(isnull(rdata.rle_max_accrual_per_year, 0) = 0, procData.total_sick_time_availble
                                                                                                                                                            + procData.partial_hours,
                                                                                                                iif(procData.total_sick_time_availble
                                                                                                                    + procData.prev_year_sick_time_available
                                                                                                                    + procData.partial_hours <=
                                                                                                                    isnull(rdata.rle_max_accrual_per_year, 0),
                                                                                                                procData.total_sick_time_availble
                                                                                                                + procData.partial_hours,
                                                                                                                iif(procData.total_sick_time_availble
                                                                                                                    + procData.prev_year_sick_time_available
                                                                                                                    + procData.partial_hours >
                                                                                                                    isnull(rdata.rle_max_accrual_per_year, 0)
                                                                                                                    AND procData.total_sick_time_availble
                                                                                                                        + procData.prev_year_sick_time_available <
                                                                                                                        isnull(rdata.rle_max_accrual_per_year, 0),
                                                                                                                procData.total_sick_time_availble + (
                                                                                                                isnull(rdata.rle_max_accrual_per_year, 0) - (
                                                                                                                procData.total_sick_time_availble
                                                                                                                + procData.prev_year_sick_time_available)),
                                                                                                                       isnull(rdata.rle_max_accrual_per_year, 0))))),
			 procData.Updated_On = GETDATE(),
			 procData.Updated_By =  @P_User_Id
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
             AND isnull(procData.partial_hours, 0) < 0;

      /***************************************************************************************************************************************************/
      UPDATE procData
      SET    procData.prev_year_sick_time_available = iif(rdata.front_load_hours > 0, 0, CASE
                                                                                           WHEN rdata.isrehire = 1 THEN
                                                                                             iif (rdata.is_balance_carry_over = 1
                                                                                                  AND isnull(rdata.balance_carry_over_cap, 0) > 0
                                                                                                  AND (rdata.totalsicktimeavailable - rdata.totalsicktimetaken) >=
                                                                                                      isnull(rdata.balance_carry_over_cap, 0)
                                                                                             ,
                                                                                             isnull(
                                                                                             rdata.balance_carry_over_cap, 0), (
                                                                                                                            rdata.totalsicktimeavailable - rdata.totalsicktimetaken))
                                                                                           ELSE
                                                                                             iif (rdata.is_balance_carry_over = 1
                                                                                                  AND isnull(rdata.balance_carry_over_cap, 0) > 0
                                                                                                  AND ((procData.prev_year_sick_time_available
                                                                                                        + rdata.totalsicktimeavailable) - rdata.totalsicktimetaken) >=
                                                                                                      isnull(rdata.balance_carry_over_cap, 0)
                                                                                             ,
                                                                                             isnull(rdata.balance_carry_over_cap, 0), (
                                                                                                    (procData.prev_year_sick_time_available
                                                                                                     + rdata.totalsicktimeavailable) - rdata.totalsicktimetaken))
                                                                                         END),
             procData.Last_Worked_Date = iif(rData.lastworkeddate > procData.last_worked_date, rData.lastworkeddate, procData.last_worked_date),
             procData.Last_Paid_Date = rData.lastpaiddate,
             procData.Num_Worked_Days = rData.employeeworkdays,
             procData.Last_Run_Date = GETDATE(),
             procData.Is_Eligible = iif(isnull(rData.isforceeligibility, 0) = 1, 1, rData.iseligible),
             procData.tmp_id = 1,
             procData.Rehire_Date = isnull(rdata.rehiredate, procData.rehire_date),
             procData.First_Worked_Date = rdata.first_worked_date,
             procData.All_Years_Worked_Hours = rdata.all_years_worked_hours,
			 procData.Updated_On = GETDATE(),
		     procData.Updated_By =  @P_User_Id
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
                   tmp_id,
                   first_worked_date,
                   all_years_worked_hours,
                   sp.Updated_On,
		               sp.Updated_By)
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
                 iif (sickRule.is_balance_carry_over = 1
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
             sickRule.first_worked_date,
             sickRule.all_years_worked_hours,
             GETDATE(),
		         @P_User_Id
      FROM   #tmp_final_data sickRule
      WHERE  sickRule.employeeaccrualid IS NULL AND sickRule.clientId IS NOT NULL
             AND sickRule.is_pool = 0;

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
                   processed_week_number,
                   first_worked_date,
                   all_years_worked_hours)
      SELECT sickRule.clientid,
             sickRule.eoremployeeid,
             sickRule.workstate,
             sickRule.city,
             sickRule.totalworkedhours AS totalworkedhours,
             iif (sickRule.front_load_hours > 0, sickRule.front_load_hours, sickRule.totalsicktimeavailable) AS totalsicktimeavailable,
             sickRule.totalsicktimetaken AS totalsicktimetaken,
             sickRule.lastworkeddate,
             sickRule.lastpaiddate,
             sickRule.rehiredate,
             GETDATE(),
             sickRule.employeeworkdays,
             iif(isnull(sickRule.isforceeligibility, 0) = 1, 1, sickRule.iseligible),
             isnull(sickRule.prevyearsicktimeavailable, 0) AS prevyearsicktimeavailable,
             sickRule.partialhours,
             sickRule.rule_id,
             0,
             @V_Week_number,
             first_worked_date,
             all_years_worked_hours
      FROM   #tmp_final_data sickRule
      WHERE  CASE
               WHEN EXISTS (SELECT 1
                            FROM   #tmpyear
                            WHERE  iteration = 1
                                   AND prev_data = 1) THEN
                 1
               ELSE
                 0
             END = 1
             AND sickRule.is_pool = 0;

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
                   processed_week_number,
                   first_worked_date,
                   all_years_worked_hours,
                   Updated_On,
                   Updated_By)
      SELECT sp.client_id,
             sp.eor_employee_id,
             sp.work_state,
             sp.city,
             sp.total_worked_hours AS totalworkedhours,
             sp.total_sick_time_availble AS totalsicktimeavailable,
             sp.total_sick_time_taken AS totalsicktimetaken,
             sp.last_worked_date,
             sp.last_paid_date,
             sp.rehire_date,
             sp.last_run_date,
             sp.num_worked_days,
             sp.is_eligible,
             sp.prev_year_sick_time_available AS prevyearsicktimeavailable,
             sp.partial_hours,
             sp.rule_id,
             0,
             @V_Week_number,
             sp.first_worked_date,
             sp.all_years_worked_hours,
             GETDATE(),
		         @P_User_Id
      FROM   #tmp_final_data sickRule
      JOIN   CapsPay.Sick_Time_Accrual_Processed_Data sp ON sp.eor_employee_id = sickRule.eoremployeeid
                                                            AND sp.rule_id = sickRule.rule_id
                                                            AND sp.client_id = sickRule.clientid
      WHERE  CASE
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
			
			DECLARE @History_Id TABLE ( Eor_Employee_ID INT , Processed_Histort_Id INT )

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
                         processed_week_number,
                         first_worked_date,
                         all_years_worked_hours,
                         Updated_On,
		                     Updated_By) OUTPUT Inserted.Processeed_History_Id , Inserted.Eor_Employee_Id INTO @History_Id ( Processed_Histort_Id, Eor_Employee_ID )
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
                   @V_Week_number,
                   sp.first_worked_date,
                   sp.all_years_worked_hours,
                   GETDATE(),
		               @P_User_Id
            FROM   CapsPay.Sick_Time_Accrual_Processed_Data sp
            WHERE  sp.last_run_date = format(GETDATE(), 'yyyy-MM-dd')
                   AND sp.is_deleted = 0
                   AND isnull(sp.tmp_id, 0) = 1
                   AND CASE
                         WHEN EXISTS (SELECT 1
                                      FROM   #tmpyear
                                      WHERE  iteration = 2) THEN
                           1
                         ELSE
                           0
                       END = 1;

			INSERT INTO CapsPay.Sick_Time_Pay_Sheet		
						(								
							Pay_Sheet_Id,
							Sick_Time_Processed_History_Id,
							Eor_Employee_Id,
							Is_Deleted,
							Created_By,
							Created_On,
							Updated_On,
							Updated_By
						)
		    SELECT DISTINCT 
							tmp.Pay_Sheet_Id,
							hist.Processed_Histort_Id,
							tmp.Eor_Employee_ID,
							0,
							@P_User_Id,
							GETDATE(),
							NULL,
							NULL
			FROM #tmp_paysheet AS tmp
				INNER JOIN @History_Id AS hist
					ON tmp.Eor_Employee_ID = hist.Eor_Employee_Id
				INNER JOIN CapsPay.Ps_Pay_Sheet AS ps
					ON ps.Eor_Employee_Id = hist.Eor_Employee_ID
						AND ps.Pay_Sheet_Id = tmp.Pay_Sheet_Id
			WHERE ps.is_deleted = 0;
			
        END

      ------------------------------------------------------------------------------------------------------------------------
      ----------------------------------Pool Sick Time Start------------------------------------------------------------------
      ------------------------------------------------------------------------------------------------------------------------
      SELECT    DISTINCT
                aggr.employeeaccrualid,
                aggr.pool_accrual_id,
                aggr.eoremployeeid,
                aggr.clientid,
                aggr.rule_id,
                aggr.client_sick_time_rule_id,
                aggr.client_employee_sick_time_accrual_id,
                aggr.pool_sick_time_accrual_rule_id,
                aggr.client_sick_time_pool_id,
                aggr.workstate,
                aggr.city,
                aggr.totalworkedhours AS totalworkedhours,
                CONVERT(DECIMAL(18, 6), iif(aggr.front_load_hours > 0, (CASE
                                                                          WHEN aggr.max_accrual_per_year > 0
                                                                               AND aggr.front_load_hours >= aggr.max_accrual_per_year THEN
                                                                            aggr.max_accrual_per_year
                                                                          ELSE
                                                                            aggr.front_load_hours
                                                                        END), CASE
                                                                                WHEN (aggr.is_carry_on_rehire = 1
                                                                                      AND DATEDIFF(DAY, aggr.prevworkeddate, isnull(rgp.first_start_date, aggr.lastworkeddate)) > aggr.rehired_days)
                                                                              THEN
                                                                                  iif(aggr.calculated_sick_time > aggr.max_accrual_per_year
                                                                                      AND aggr.max_accrual_per_year > 0, aggr.max_accrual_per_year, aggr.calculated_sick_time)
                                                                                WHEN aggr.max_accrual_per_year > 0
                                                                                     AND (pmaxreachedemp.total_sick_time_availble
                                                                                          + iif(/*this is for reduced work hours in adjustment batches*/aggr.calculated_sick_time<0,
                                                                                          aggr.calculated_sick_time, 0) +
                                                                                          + iif( pmaxreachedemp.prev_year_sick_time_available < 0, 0, pmaxreachedemp.prev_year_sick_time_available) >=
                                                                                          aggr.max_accrual_per_year) THEN
                                                                                  0
                                                                                ELSE
                                                                                  CASE
                                                                                    WHEN aggr.max_accrual_per_year > 0
                                           AND (aggr.prevyearsicktimeavailable >= aggr.max_accrual_per_year) THEN
                                                                                      0
                                                                                    WHEN aggr.max_accrual_per_year > 0
                                                                                         AND (aggr.calculated_sick_time
                                                                                              + aggr.prevyearsicktimeavailable >= aggr.max_accrual_per_year) THEN
                                                                                      iif(aggr.max_accrual_per_year > aggr.prevyearsicktimeavailable,
                                                                                      iif(aggr.prevyearsicktimeavailable < 0, aggr.max_accrual_per_year, aggr.max_accrual_per_year - (
                                                                                                                                                         isnull(aggr.prevyearsicktimeavailable, 0)
                                                                                                      + isnull( psprocess.total_sick_time_availble, 0))), 0)
                                                                                    ELSE
                                                                                      aggr.calculated_sick_time
                                                                                  END
                                                                              END)) AS totalsicktimeavailable,
                CASE
                  WHEN ((aggr.is_carry_on_rehire = 1)
                        AND rgp.dg > aggr.rehired_days) THEN
                    poolmindays.numberofworkdays
                  ELSE
                    poolmindays.totalnumberofworkdays
                END AS employeeworkdays,
                aggr.lastworkeddate,
                aggr.lastpaiddate,
                CONVERT(DECIMAL(18, 6), CASE
                                          WHEN (aggr.is_carry_on_rehire = 1
                                                AND DATEDIFF(DAY, aggr.prevworkeddate, isnull(rgp.first_start_date, aggr.lastworkeddate)) > aggr.rehired_days) THEN
                                            aggr.currentsicktimetaken
                                          ELSE
                                            aggr.totalsicktimetaken
                                        END) AS totalsicktimetaken,
                aggr.max_accrual_per_year AS max_accrual_per_year,
                aggr.currenttotal,
                CONVERT(DECIMAL(18, 6), iif(aggr.front_load_hours > 0, 0, (CASE
                                                                             WHEN (aggr.is_carry_on_rehire = 1
                                                                                   AND DATEDIFF(DAY, aggr.prevworkeddate, isnull(rgp.first_start_date, aggr.lastworkeddate)) > aggr.rehired_days) THEN
                                                                               0
                                                                             ELSE
                                                                               aggr.prevyearsicktimeavailable
                                                                           END))) AS prevyearsicktimeavailable,
                CASE
                  WHEN (aggr.employee_min_work_hours > 0
                         OR aggr.employee_min_work_days > 0
                         OR aggr.wait_period_days > 0)
                       AND ((iif(isnull(ovl.is_only_void, 0)=1, 0, isnull(aggr.totalworkedhours, 0))
                             + COALESCE(existpool.worked_hours, aggr.prevhours, 0) < aggr.employee_min_work_hours) -- min work hours
                             OR (COALESCE(CASE
                                       WHEN ((aggr.is_carry_on_rehire = 1)
                                                  AND rgp.dg > aggr.rehired_days) THEN
                                              poolmindays.numberofworkdays
                                            ELSE
                                              poolmindays.totalnumberofworkdays
                                          END, aggr.employeeworkdays, 0) < aggr.employee_min_work_days) -- min work Days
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
                aggr.available_balance_cap,
                aggr.firstworkeddate,
                aggr.emptotalworkedhrs,
                aggr.is_pool
      INTO      #tmp_f_pool_data
      FROM      #tmp_aagrt aggr
      LEFT JOIN CapsPay.Pool_Sick_Time_Accrual_Processed_Data psprocess ON aggr.client_sick_time_pool_id = psprocess.client_sick_time_pool_id
                                                                           AND aggr.eoremployeeid = psprocess.eor_employee_id
                                                                           AND psprocess.rule_id = aggr.rule_id
      LEFT JOIN #tmp_for_rehiregapcheck_pool rgp ON aggr.eoremployeeid = rgp.eor_employee_id
                                                    AND rgp.client_sick_time_pool_id = aggr.client_sick_time_pool_id
                                                    AND aggr.rule_id = rgp.rule_id
      LEFT JOIN (SELECT DISTINCT
                        sp.client_sick_time_pool_id,
                        sp.eor_employee_id,
                        sp.rule_id,
                        sp.total_sick_time_availble,
                        sp.total_sick_time_taken,
                        sp.prev_year_sick_time_available
                 FROM   CapsPay.Pool_Sick_Time_Accrual_Processed_History_Data sp
                 JOIN   (SELECT sph.client_sick_time_pool_id,
                                sph.eor_employee_id,
                                sph.rule_id,
                                MAX(sph.pool_processeed_history_id) AS Pool_Processeed_History_Id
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
                          sph.client_sick_time_pool_id,
                          sph.eor_employee_id,
                          sph.rule_id) AS a ON a.pool_processeed_history_id = sp.pool_processeed_history_id
                 JOIN   #tmp_aagrt aggrt ON aggrt.rule_id = sp.rule_id
                                            AND aggrt.city = sp.city
                                            AND aggrt.workstate = sp.work_state
                                            AND aggrt.eoremployeeid = sp.eor_employee_id
                                            AND aggrt.client_sick_time_pool_id = sp.client_sick_time_pool_id
                                            AND aggrt.rule_id = sp.rule_id) AS pmaxreachedemp ON pmaxreachedemp.client_sick_time_pool_id = aggr.client_sick_time_pool_id
                                                                                                 AND pmaxreachedemp.eor_employee_id = aggr.eoremployeeid
                                                                                                 AND pmaxreachedemp.rule_id = aggr.rule_id
      LEFT JOIN #onliy_void_list ovl ON ovl.eor_employee_id = aggr.eoremployeeid
                                        AND ovl.client_id = aggr.clientid
                                        AND ovl.rule_id = aggr.rule_id
      LEFT JOIN #tmp_existing_hours_pool existpool ON existpool.client_sick_time_pool_id = aggr.client_sick_time_pool_id
                                                      AND aggr.eoremployeeid = existpool.eor_employee_id
                                                      AND existpool.rule_id = aggr.rule_id
      LEFT JOIN #pool_work_days poolmindays ON aggr.client_sick_time_pool_id = poolmindays.client_sick_time_pool_id
                                               AND aggr.eoremployeeid = poolmindays.eor_employee_id
                                               AND aggr.rule_id = poolmindays.rule_id
      WHERE     aggr.is_pool = 1

      SELECT fdt.*,
             row_number()
               OVER (
                 ORDER BY isnull(pool_sick_time_accrual_rule_id, 0) DESC, isnull(client_employee_sick_time_accrual_id, 0) DESC, isnull(client_sick_time_rule_id, 0) DESC, isnull(rule_id, 0) DESC) AS
             row_num
      INTO   #tmp_pre_pool_final_data
      FROM   #tmp_f_pool_data fdt

      UPDATE Pf
      SET    pf.pool_sick_time_accrual_rule_id = ipf.pool_sick_time_accrual_rule_id
      FROM   #tmp_pre_pool_final_data pf
             JOIN #tmp_pre_pool_final_data ipf ON ipf.rule_id = pf.rule_id
                                                  AND ipf.eoremployeeid = pf.eoremployeeid
                                                  AND ipf.clientid = pf.clientid
      WHERE  Pf.pool_sick_time_accrual_rule_id IS NULL
             AND ipf.pool_sick_time_accrual_rule_id IS NOT NULL

      UPDATE Pf
      SET    pf.client_sick_time_rule_id = ipf.client_sick_time_rule_id
      FROM   #tmp_pre_pool_final_data pf
             JOIN #tmp_pre_pool_final_data ipf ON ipf.rule_id = pf.rule_id
                                                  AND ipf.eoremployeeid = pf.eoremployeeid
                                                  AND ipf.clientid = pf.clientid
      WHERE  Pf.client_sick_time_rule_id IS NULL
             AND ipf.client_sick_time_rule_id IS NOT NULL

      SELECT MAX(COALESCE(f.pool_sick_time_accrual_rule_id, f.client_employee_sick_time_accrual_id, f.client_sick_time_rule_id, 0)) AS hrule_id,
             f.client_sick_time_pool_id,
             f.rule_id,
             f.clientid,
             f.eoremployeeid,
             SUM(f.totalworkedhours) AS totalworkedhours,
             SUM(f.totalsicktimeavailable) AS totalsicktimeavailable,
             SUM(f.totalsicktimetaken) AS totalsicktimetaken,
             NULL AS available_balance_cap,
             NULL AS is_show_on_check_stub,
             NULL AS is_payout,
             CONVERT(DECIMAL(18, 6), NULL) AS accrual_rate,
             CONVERT(DECIMAL(18, 6), NULL) AS accrual_min_hours,
             NULL AS max_employee_count,
             NULL AS min_employees_count,
             CONVERT(DECIMAL(18, 6), NULL) AS employee_min_weekly_work_hours,
             NULL AS isforceeligibility,
             CONVERT(DECIMAL(18, 6), NULL) AS front_load_hours,
             CONVERT(DECIMAL(18, 6), NULL) AS wait_period_days,
             NULL AS rehired_days,
             NULL AS is_carry_on_rehire,
             NULL AS employee_min_work_days,
             CONVERT(DECIMAL(18, 6), NULL) AS employee_min_work_hours,
             CONVERT(DECIMAL(18, 6), NULL) AS balance_carry_over_cap,
             NULL AS is_balance_carry_over,
             CONVERT(DATE, NULL) AS rehireDate,
             NULL AS isRehire,
             CONVERT(DECIMAL(18, 6), NULL) AS partialHours,
             NULL AS isEligible,
             CONVERT(DECIMAL(18, 6), NULL) AS prevyearsicktimeavailable,
             CONVERT(DECIMAL(18, 6), NULL) AS currentTotal,
             NULL AS max_accrual_per_year,
             CONVERT(DATE, NULL) AS lastPaidDate,
             CONVERT(DATE, NULL) AS lastWorkedDate,
             SUM(f.employeeworkdays) AS employeeworkdays,
             CONVERT(VARCHAR(50), NULL) AS city,
             CONVERT(VARCHAR(50), NULL) AS workState,
             NULL AS employeeaccrualid,
             NULL AS Pool_Accrual_Id,
             CONVERT(DATE, NULL) AS First_Worked_Date,
             CONVERT(DECIMAL(18, 6), NULL) AS All_Years_Worked_Hours,
             f.is_pool
      INTO   #tmp_pool_final_data
      FROM   #tmp_pre_pool_final_data f
      GROUP  BY --COALESCE(f.Client_Employee_Sick_Time_Accrual_Id,f.Client_Sick_Time_Rule_Id,0),
        f.rule_id,
        f.clientid,
        f.eoremployeeid,
        f.client_sick_time_pool_id,
        f.is_pool

      UPDATE Ft
      SET    ft.available_balance_cap = pft.available_balance_cap,
             ft.is_show_on_check_stub = pft.is_show_on_check_stub,
             ft.is_payout = pft.is_payout,
             ft.accrual_rate = pft.accrual_rate,
             ft.accrual_min_hours = pft.accrual_min_hours,
             ft.max_employee_count = pft.max_employee_count,
             ft.min_employees_count = pft.min_employees_count,
             ft.employee_min_weekly_work_hours = pft.employee_min_weekly_work_hours,
             ft.isforceeligibility = pft.isforceeligibility,
             ft.front_load_hours = pft.front_load_hours,
             ft.wait_period_days = pft.wait_period_days,
             ft.rehired_days = pft.rehired_days,
             ft.is_carry_on_rehire = pft.is_carry_on_rehire,
             ft.employee_min_work_days = pft.employee_min_work_days,
             ft.employee_min_work_hours = pft.employee_min_work_hours,
             ft.balance_carry_over_cap = pft.balance_carry_over_cap,
             ft.is_balance_carry_over = pft.is_balance_carry_over,
             ft.rehiredate = pft.rehiredate,
             ft.isrehire = pft.isrehire,
             ft.partialhours = pft.partialhours,
             ft.iseligible = pft.iseligible,
             ft.prevyearsicktimeavailable = pft.prevyearsicktimeavailable,
             ft.currenttotal = pft.currenttotal,
             ft.max_accrual_per_year = pft.max_accrual_per_year,
             ft.lastpaiddate = pft.lastpaiddate,
             ft.lastworkeddate = pft.lastworkeddate,
             --ft.employeeworkdays=pft.employeeworkdays,
             ft.city = pft.city,
             ft.workstate = pft.workstate,
             ft.employeeaccrualid = pft.employeeaccrualid,
             ft.pool_accrual_id = pft.pool_accrual_id,
             ft.first_worked_date = pft.firstworkeddate,
             ft.all_years_worked_hours = pft.emptotalworkedhrs
      FROM   #tmp_pool_final_data ft
             JOIN #tmp_pre_pool_final_data pft ON pft.rule_id = ft.rule_id
                                                  AND pft.eoremployeeid = ft.eoremployeeid
                                                  AND pft.client_sick_time_pool_id = ft.client_sick_time_pool_id
                                                  AND ft.hrule_id = COALESCE(pft.pool_sick_time_accrual_rule_id, pft.client_employee_sick_time_accrual_id, pft.client_sick_time_rule_id, 0)
                                                  AND pft.rule_id = ft.rule_id

      CREATE INDEX IX_#tmp_pool_final_data_employeeaccrualid
        ON #tmp_pool_final_data(pool_accrual_id)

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
               WHEN calcData.totalsicktimeavailable < 0
                    AND calcData.max_accrual_per_year > 0 THEN
                 iif(calcData.totalsicktimeavailable * -1 > calcData.max_accrual_per_year, -1 * calcData.max_accrual_per_year, calcData.totalsicktimeavailable)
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
             procData.pool_accrual_id AS procData_employeeaccrualid,
             procData.rule_id AS procData_rule_id,
             procData.eor_employee_id AS procData_eoremployeeid,
             procData.client_sick_time_pool_id AS procData_clientid,
             calcData.rule_id AS rle_rule_id,
             calcData.workstate AS state,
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
             calcData.pool_accrual_id,
    calcData.isforceeligibility,/*
                                                                                               calcData.client_sick_time_rule_id,
                                                                                               calcData.client_employee_sick_time_accrual_id*/
             row_number()
               OVER (
                 ORDER BY calcData.hrule_id DESC) AS rowNum,
             calcData.first_worked_date,
             calcData.all_years_worked_hours,
             calcData.client_sick_time_pool_id
      INTO   #tmp_pool_final_raw_data
      FROM   CapsPay.Pool_Sick_Time_Accrual_Processed_Data procData
      JOIN   #tmp_pool_final_data calcData ON procData.pool_accrual_id = calcData.pool_accrual_id
                                              AND calcData.pool_accrual_id IS NOT NULL
      WHERE  procData.is_deleted = 0
             AND calcData.is_pool = 1

      UPDATE procData
      SET    procData.Total_Worked_Hours = iif(rdata.isrehire = 1, rdata.totalworkedhours, procData.total_worked_hours
                                                                                           + rdata.totalworkedhours),
             procData.Total_Sick_Time_Availble = iif(rdata.front_load_hours > 0, CASE
                                                                                   WHEN rdata.calcdata_max_accrual_per_year > 0
                                                                                        AND rdata.front_load_hours >= rdata.calcdata_max_accrual_per_year THEN
                                                                                     rdata.calcdata_max_accrual_per_year
                                                                                   ELSE
                                                                                     rdata.front_load_hours
                                                                                 END, iif(rdata.isrehire = 0, iif((procData.total_sick_time_availble
                                                                                                                   + rdata.totalsicktimeavailable
                                                                                                                   + prevyearsicktimeavailable) > rdata.calcdata_max_accrual_per_year
                                                                                                                  AND rdata.calcdata_max_accrual_per_year > 0
                                                                                                                  AND (procData.total_sick_time_availble
                                                                                                                       + rdata.totalsicktimeavailable) < rdata.calcdata_max_accrual_per_year, iif(
                                                                                                              procData.prev_year_sick_time_available > rdata.calcdata_max_accrual_per_year, 0,
                                                                                                              procData.total_sick_time_availble + (rdata.calcdata_max_accrual_per_year -
                                                                                                                                                   (procData.total_sick_time_availble
                                                                                                              + prevyearsicktimeavailable))), iif(
                                                                                                              (procData.total_sick_time_availble
                                                                                                               + rdata.totalsicktimeavailable) > rdata.calcdata_max_accrual_per_year
                            AND rdata.calcdata_max_accrual_per_year > 0, rdata.calcdata_max_accrual_per_year,
                                                                                                                                              procData.total_sick_time_availble
                                                                                                                                              + rdata.totalsicktimeavailable)),
                                                                                                                           rdata.totalsicktimeavailable)),
             procData.Total_Sick_Time_Taken = iif(rdata.isrehire = 0, procData.total_sick_time_taken
                                                                      + rdata.totalsicktimetaken, rdata.totalsicktimetaken),
             procData.prev_year_sick_time_available = iif(rdata.front_load_hours > 0, 0, iif(rdata.isrehire = 0, procData.prev_year_sick_time_available, 0)),
             procData.Last_Worked_Date = rData.lastworkeddate,
             procData.Last_Paid_Date = rData.lastpaiddate,
             procData.Num_Worked_Days = rData.employeeworkdays,
             procData.Last_Run_Date = GETDATE(),
             procData.Is_Eligible = iif(isnull(rdata.isforceeligibility, 0) = 1, 1, rdata.iseligible),
             procData.partial_hours = iif(rdata.isrehire = 1, 0, procData.partial_hours),
             procData.rule_id = calcdata_rule_id,
             procData.processed_week_number = @V_Week_number,
             procData.tmp_id = 1,
             procData.Rehire_Date = isnull(rdata.rehiredate, procData.rehire_date),
             procData.First_Worked_Date = rdata.first_worked_date,
             procData.All_Years_Worked_Hours = rdata.all_years_worked_hours,
			 procData.Updated_On = GETDATE(),
			 procData.Updated_By =  @P_User_Id
      FROM   CapsPay.Pool_Sick_Time_Accrual_Processed_Data procData
             JOIN #tmp_pool_final_raw_data rdata ON rdata.procdata_employeeaccrualid = procData.pool_accrual_id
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
      SET    procData.Total_Sick_Time_Availble = iif(rdata.front_load_hours > 0, rdata.front_load_hours, iif(isnull(rdata.rle_max_accrual_per_year, 0) = 0, procData.total_sick_time_availble
                                                                                                                                                            + procData.partial_hours,
                                                                                                                iif(procData.total_sick_time_availble
                                                                                                                    + procData.prev_year_sick_time_available
                                                                                                                    + procData.partial_hours <=
                                                                                                                    isnull(rdata.rle_max_accrual_per_year, 0),
procData.total_sick_time_availble
                                                                                                                + procData.partial_hours,
                                                                                                                iif(procData.total_sick_time_availble
                                                                                                                    + procData.prev_year_sick_time_available
                                                                                                                    + procData.partial_hours >
                                                                                                                    isnull(rdata.rle_max_accrual_per_year, 0)
                                                                                                                    AND procData.total_sick_time_availble
                                                                                                                        + procData.prev_year_sick_time_available <
                                                                                                                        isnull(rdata.rle_max_accrual_per_year, 0),
                                                                                                                procData.total_sick_time_availble + (
                                                                                                                isnull(rdata.rle_max_accrual_per_year, 0) - (
                                                                                                                procData.total_sick_time_availble
                                                                                                                + procData.prev_year_sick_time_available)),
                                                                                                                       isnull(rdata.rle_max_accrual_per_year, 0))))),
			 procData.Updated_On = GETDATE(),
		     procData.Updated_By =  @P_User_Id
      FROM   CapsPay.Pool_Sick_Time_Accrual_Processed_Data procData
             JOIN #tmp_pool_final_raw_data rdata ON rdata.procdata_employeeaccrualid = procData.pool_accrual_id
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
             AND isnull(procData.partial_hours, 0) > 0
             AND (procData.total_sick_time_availble
                  + procData.prev_year_sick_time_available) < isnull(rdata.rle_max_accrual_per_year, 0)

      UPDATE procData
      SET    procData.partial_hours = (((procData.total_worked_hours * rdata.accrual_rate) / (iif(isnull(rdata.accrual_min_hours, 0) != 0, rdata.accrual_min_hours, 1))) -
                                       procData.total_sick_time_availble),
			 procData.Updated_On = GETDATE(),
			 procData.Updated_By =  @P_User_Id
      FROM   CapsPay.Pool_Sick_Time_Accrual_Processed_Data procData
             JOIN #tmp_final_raw_data rdata ON rdata.procdata_employeeaccrualid = procData.pool_accrual_id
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
      SET    procData.Total_Sick_Time_Availble = iif(rdata.front_load_hours > 0, rdata.front_load_hours, iif(isnull(rdata.rle_max_accrual_per_year, 0) = 0, procData.total_sick_time_availble
                                                                                                                                                            + procData.partial_hours,
                                                                                                                iif(procData.total_sick_time_availble
                                                                                                                    + procData.prev_year_sick_time_available
                                                                                                                    + procData.partial_hours <=
                                                                                                                    isnull(rdata.rle_max_accrual_per_year, 0),
                                                                                                                procData.total_sick_time_availble
                                                                                                                + procData.partial_hours,
                                                                                                                iif(procData.total_sick_time_availble
                                                                                                                    + procData.prev_year_sick_time_available
                                                                                                                    + procData.partial_hours >
                                                                                                                    isnull(rdata.rle_max_accrual_per_year, 0)
                                                                                                                    AND procData.total_sick_time_availble
                                                                                                                        + procData.prev_year_sick_time_available <
                                                                                                                        isnull(rdata.rle_max_accrual_per_year, 0),
                                                                                                                procData.total_sick_time_availble + (
                                                                                                                isnull(rdata.rle_max_accrual_per_year, 0) - (
                                                                                                                procData.total_sick_time_availble
                                                                                                                + procData.prev_year_sick_time_available)),
                                                                                                                       isnull(rdata.rle_max_accrual_per_year, 0))))),
			 procData.Updated_On = GETDATE(),
		     procData.Updated_By =  @P_User_Id
      FROM   CapsPay.Pool_Sick_Time_Accrual_Processed_Data procData
             JOIN #tmp_pool_final_raw_data rdata ON rdata.procdata_employeeaccrualid = procData.pool_accrual_id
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
             AND isnull(procData.partial_hours, 0) < 0;

      /***************************************************************************************************************************************************/
      UPDATE procData
      SET    procData.prev_year_sick_time_available = iif(rdata.front_load_hours > 0, 0, CASE
                                                                                           WHEN rdata.isrehire = 1 THEN
                                                                                             iif (rdata.is_balance_carry_over = 1
                                                                                                  AND isnull(rdata.balance_carry_over_cap, 0) > 0
                                                                                                  AND (rdata.totalsicktimeavailable - rdata.totalsicktimetaken) >=
                                                                                                      isnull(rdata.balance_carry_over_cap, 0)
                                                                                             ,
                                                                                             isnull(
                                                                                             rdata.balance_carry_over_cap, 0), (
                                                                                                                            rdata.totalsicktimeavailable - rdata.totalsicktimetaken))
                                                                                           ELSE
                                                                                             iif (rdata.is_balance_carry_over = 1
                                                                                                  AND isnull(rdata.balance_carry_over_cap, 0) > 0
                                                                                                  AND ((procData.prev_year_sick_time_available
                                                                                                        + rdata.totalsicktimeavailable) - rdata.totalsicktimetaken) >=
                                                                                                      isnull(rdata.balance_carry_over_cap, 0)
                                                                                             ,
                                                                                             isnull(rdata.balance_carry_over_cap, 0), (
                                                                                                    (procData.prev_year_sick_time_available
                                                                                                     + rdata.totalsicktimeavailable) - rdata.totalsicktimetaken))
                                                                                         END),
             procData.Last_Worked_Date = iif(rData.lastworkeddate > procData.last_worked_date, rData.lastworkeddate, procData.last_worked_date),
             procData.Last_Paid_Date = rData.lastpaiddate,
             procData.Num_Worked_Days = rData.employeeworkdays,
             procData.Last_Run_Date = GETDATE(),
             procData.Is_Eligible = iif(isnull(rData.isforceeligibility, 0) = 1, 1, rData.iseligible),
             procData.tmp_id = 1,
             procData.Rehire_Date = isnull(rdata.rehiredate, procData.rehire_date),
             procData.First_Worked_Date = rdata.first_worked_date,
             procData.All_Years_Worked_Hours = rdata.all_years_worked_hours,
			 procData.Updated_On = GETDATE(),
			 procData.Updated_By =  @P_User_Id
      FROM   CapsPay.Pool_Sick_Time_Accrual_Processed_Data procData
             JOIN #tmp_pool_final_raw_data rdata ON rdata.procdata_employeeaccrualid = procData.pool_accrual_id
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
                  (client_sick_time_pool_id,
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
                   tmp_id,
                   first_worked_date,
                   all_years_worked_hours,
                   Updated_On,
		               Updated_By)
      SELECT DISTINCT
             sickRule.client_sick_time_pool_id,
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
                 iif (sickRule.is_balance_carry_over = 1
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
             sickRule.first_worked_date,
             sickRule.all_years_worked_hours,
             GETDATE(),
		         @P_User_Id
      FROM   #tmp_pool_final_data sickRule
      WHERE  sickRule.pool_accrual_id IS NULL
             AND sickRule.is_pool = 1
			 AND sickRule.client_sick_time_pool_id IS NOT NULL;

      SET @V_Row_Count = @V_Row_Count + @@ROWCOUNT;

      INSERT INTO CapsPay.Pool_Sick_Time_Accrual_Processed_History_Data
                  (client_sick_time_pool_id,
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
                   processed_week_number,
                   first_worked_date,
                   all_years_worked_hours)
      SELECT sickRule.client_sick_time_pool_id,
             sickRule.eoremployeeid,
             sickRule.workstate,
             sickRule.city,
             sickRule.totalworkedhours AS totalworkedhours,
             iif (sickRule.front_load_hours > 0, sickRule.front_load_hours, sickRule.totalsicktimeavailable) AS totalsicktimeavailable,
             sickRule.totalsicktimetaken AS totalsicktimetaken,
             sickRule.lastworkeddate,
             sickRule.lastpaiddate,
             sickRule.rehiredate,
             GETDATE(),
             sickRule.employeeworkdays,
             iif(isnull(sickRule.isforceeligibility, 0) = 1, 1, sickRule.iseligible),
             isnull(sickRule.prevyearsicktimeavailable, 0) AS prevyearsicktimeavailable,
             sickRule.partialhours,
             sickRule.rule_id,
             0,
             @V_Week_number,
             first_worked_date,
             all_years_worked_hours
      FROM   #tmp_pool_final_data sickRule
      WHERE  CASE
               WHEN EXISTS (SELECT 1
                            FROM   #tmpyear
                            WHERE  iteration = 1
                                   AND prev_data = 1) THEN
                 1
               ELSE
                 0
             END = 1
             AND sickRule.is_pool = 1
			 AND sickRule.client_sick_time_pool_id IS NOT NULL;

      INSERT INTO CapsPay.Pool_Sick_Time_Accrual_Processed_History_Data
                  (client_sick_time_pool_id,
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
                   processed_week_number,
                   first_worked_date,
                   all_years_worked_hours)
      SELECT sp.client_sick_time_pool_id,
             sp.eor_employee_id,
             sp.work_state,
             sp.city,
             sp.total_worked_hours AS totalworkedhours,
             sp.total_sick_time_availble AS totalsicktimeavailable,
             sp.total_sick_time_taken AS totalsicktimetaken,
             sp.last_worked_date,
             sp.last_paid_date,
             sp.rehire_date,
             sp.last_run_date,
             sp.num_worked_days,
             sp.is_eligible,
             sp.prev_year_sick_time_available AS prevyearsicktimeavailable,
             sp.partial_hours,
             sp.rule_id,
             0,
             @V_Week_number,
             sp.first_worked_date,
             sp.all_years_worked_hours
      FROM   #tmp_pool_final_data sickRule
      JOIN   CapsPay.Pool_Sick_Time_Accrual_Processed_Data sp ON sp.eor_employee_id = sickRule.eoremployeeid
                                                                 AND sp.rule_id = sickRule.rule_id
                                                                 AND sp.client_sick_time_pool_id = sickRule.client_sick_time_pool_id
      WHERE  CASE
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

			DECLARE @History_Pool_Id TABLE ( Eor_Employee_ID INT , Processed_Histort_Id INT )

            -- Maintain history
            INSERT INTO CapsPay.Pool_Sick_Time_Accrual_Processed_History_Data
                        (client_sick_time_pool_id,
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
                         first_worked_date,
                         all_years_worked_hours,
                         Updated_On,
		                     Updated_By)OUTPUT Inserted.Pool_Processeed_History_Id , Inserted.Eor_Employee_Id INTO @History_Pool_Id ( Processed_Histort_Id, Eor_Employee_ID )
            SELECT DISTINCT
                   sp.client_sick_time_pool_id,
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
                   @V_Week_number,
                   sp.first_worked_date,
                   sp.all_years_worked_hours,
                   GETDATE(),
		               @P_User_Id
            FROM   CapsPay.Pool_Sick_Time_Accrual_Processed_Data sp
            WHERE  sp.last_run_date = format(GETDATE(), 'yyyy-MM-dd')
                   AND sp.is_deleted = 0
                   AND isnull(sp.tmp_id, 0) = 1
                   AND CASE
                         WHEN EXISTS (SELECT 1
                                      FROM   #tmpyear
                                      WHERE  iteration = 2) THEN
                           1
                         ELSE
                           0
                       END = 1;

			INSERT INTO CapsPay.Sick_Time_Pay_Sheet		
						(								
							Pay_Sheet_Id,
							Sick_Time_Processed_History_Id,
							Eor_Employee_Id,
							Is_Deleted,
							Created_By,
							Created_On,
							Updated_On,
							Updated_By
						)
		    SELECT DISTINCT 
							tmp.Pay_Sheet_Id,
							hist.Processed_Histort_Id,
							tmp.Eor_Employee_ID,
							0,
							@P_User_Id,
							GETDATE(),
							NULL,
							NULL
			FROM #tmp_paysheet AS tmp
				INNER JOIN @History_Pool_Id AS hist
					ON tmp.Eor_Employee_ID = hist.Eor_Employee_Id
				INNER JOIN CapsPay.Ps_Pay_Sheet AS ps
					ON ps.Eor_Employee_Id = hist.Eor_Employee_ID
						AND ps.Pay_Sheet_Id = tmp.Pay_Sheet_Id
			WHERE ps.is_deleted = 0;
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

