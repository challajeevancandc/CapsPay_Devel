SET QUOTED_IDENTIFIER ON

GO

SET ANSI_NULLS ON

GO

CREATE PROCEDURE [CapsPay].[usp_sick_time_calculations] @P_Invoice_Group_Ids VARCHAR(MAX),
                                                        @P_Rerun_Start_Date  VARCHAR(100),
                                                        @P_Rerun_End_Date    VARCHAR(100)
AS
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

  BEGIN
      -- Update Rehire days gap from weekly data
      IF EXISTS (SELECT    1
                 FROM      #tmp_paysheet ps
                 JOIN      CapsPay.Sick_Time_Accrual_Caps_Weekly_Data sw ON sw.client_id = ps.client_id
                                                                            AND sw.eor_employee_id = ps.eor_employee_id
                 JOIN      #tmp_sick_accrual_rule sr ON sr.state = sw.work_state
                                                        AND (sw.client_id = sr.clientid
                                                              OR sr.clientid = 0)
                                                        AND (sw.eor_employee_id = sr.eoremployeeid
                                                              OR sr.eoremployeeid = 0)
                                                        AND sr.city = sw.city
                                                        AND sr.is_deleted = 0
                                                        AND sr.is_active = 1
                 LEFT JOIN #tmp_for_rehiregapcheck rg ON rg.client_id = ps.client_id
                                                         AND rg.eor_employee_id = ps.eor_employee_id
                                                         AND rg.rule_id = sr.rule_id
                 WHERE     rg.eor_employee_id IS NULL)
        BEGIN
            SELECT    DISTINCT
                      ps.client_id,
                      ps.eor_employee_id
            INTO      #tmp_first_time_working_employees
            FROM      #tmp_paysheet ps
            JOIN      CapsPay.Sick_Time_Accrual_Caps_Weekly_Data sw ON sw.client_id = ps.client_id
                                                                       AND sw.eor_employee_id = ps.eor_employee_id
            JOIN      #tmp_sick_accrual_rule sr ON sr.state = sw.work_state
                                                   AND sr.city = sw.city
                                                   AND sr.is_deleted = 0
                                                   AND sr.is_active = 1
                                                   AND (sw.client_id = sr.clientid
                                                         OR sr.clientid = 0)
                                                   AND (sw.eor_employee_id = sr.eoremployeeid
                                                         OR sr.eoremployeeid = 0)
            LEFT JOIN #tmp_for_rehiregapcheck rg ON rg.client_id = ps.client_id
                                                    AND rg.eor_employee_id = ps.eor_employee_id
                                                    AND rg.rule_id = sr.rule_id
            WHERE     rg.eor_employee_id IS NULL;

            INSERT INTO #tmp_for_rehiregapcheck
            SELECT a.client_id,
                   a.eor_employee_id,
                   MIN(a.first_start_date) AS first_start_date,
                   MAX(a.last_worked_date) AS last_worked_date,
                   a.rule_id,
                   0 AS dg,
                   1 AS is_new
            FROM   (SELECT ISNULL(cur.client_id, hist.client_id) AS Client_Id,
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
                                                          AND (hist.client_id = swsr.clientid
                                                                OR swsr.clientid = 0)
                                                          AND (hist.eor_employee_id = swsr.eoremployeeid
                                                                OR swsr.eoremployeeid = 0)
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
                                                                          AND (sheet.client_id = sickRule.clientid
                                                                                OR sickRule.clientid = 0)
                                                                          AND (sheet.eor_employee_id = sickRule.eoremployeeid
                                                                                OR sickRule.eoremployeeid = 0)
                                                                          AND (ISNULL(sickRule.city, '') = ISNULL(map.city, '')
                                                                                OR ISNULL(sickRule.city, '') = '')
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
              a.client_id,
              a.eor_employee_id,
              a.rule_id;

            UPDATE #tmp_for_rehiregapcheck
            SET    dg = ISNULL(DATEDIFF(DAY, last_worked_date, first_start_date), 1)
            WHERE  is_new = 1
        END;

      SELECT a.client_id,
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
                     empd.eor_employee_id,
                     empd.work_state,
                     empd.city,
                     sr.rule_id,
                     sr.rehired_days,
                     sr.is_carry_on_rehire,
                     empd.work_start_date AS minworkstartdate,
                     ISNULL(empd.prev_work_end_date, empd.work_end_date) AS Prev_Work_End_Date
              FROM   #employee_work_days_final empd
              JOIN   #tmp_sick_accrual_rule sr ON empd.work_state = sr.state
                                                  AND empd.city = sr.city
                                                  AND (empd.client_id = sr.clientid
                                                        OR sr.clientid = 0)
                                                  AND (empd.eor_employee_id = sr.eoremployeeid
                                                        OR sr.eoremployeeid = 0)
                                                  AND sr.is_deleted = 0
                                                  AND sr.is_active = 1
                                                  AND empd.is_deleted = 0
              WHERE  YEAR(work_start_date) = (SELECT DISTINCT
                                                     curyear
                                              FROM   #tmpyear
                                              WHERE  iteration = 2)
                     AND sr.is_carry_on_rehire = 1
                     AND DATEDIFF(DAY, empd.prev_work_end_date, empd.work_start_date) > sr.rehired_days) AS a
      GROUP  BY
        a.client_id,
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
                                                 /*AND rg.is_new = 1*/
                                                 AND (rg.first_start_date != a.minworkstartdate
                                                       OR rg.last_worked_date != a.prev_work_end_date);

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
                                                       AND (sw.client_id = sr.clientid
                                                             OR sr.clientid = 0)
                                                       AND (sw.eor_employee_id = sr.eoremployeeid
                                                             OR sr.eoremployeeid = 0)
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

      IF OBJECT_ID('tempdb..#tmp_int_data') IS NOT NULL
        TRUNCATE TABLE #tmp_int_data;

      -- Get Employee Weekly Work Details
      SELECT    DISTINCT
                t1.client_id clientId,
                t1.eor_employee_id AS eorEmployeeId,
                t1.work_state AS workState,
                CASE
                  WHEN ISNULL(t2.city, '') = ''
                       AND t1.city IS NOT NULL THEN
                    t1.city
                  WHEN t2.city IS NOT NULL THEN
                    t2.city
                  ELSE
                    t1.city
                END AS city,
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
                --COALESCE(t4.max_accrual_per_year, t3.max_accrual_per_year, 0) AS clientmax_accrual_per_year,
                t1.processed_week_number AS Processed_Week_Number,
                t1.employee_work_days AS currentWorkDays,
                ROW_NUMBER()
                  OVER (
                    ORDER BY t1.eor_employee_id, t1.client_id ) AS rowNumber,
                t1.total_worked_days AS Total_Worked_Days
      INTO      #tmp_int_data
      FROM      CapsPay.Sick_Time_Accrual_Caps_Weekly_Data t1
      /*LEFT JOIN CapsPay.Client_Sick_Time_Accrual_Rule t3 ON t1.client_id = t3.client_id
                                                            AND t3.is_deleted = 0
      LEFT JOIN CapsPay.Client_Employee_Sick_Time_Accrual t4 ON t4.client_id = t1.client_id
                                                                AND t4.eor_employee_id = t1.eor_employee_id*/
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
      WHERE     t1.is_processed = 0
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

      SELECT    intdata.clientid,
                intdata.eoremployeeid,
                sickrule.rule_id,
                intdata.workstate,
                intdata.city
      INTO      #tmp_no_prev_list
      FROM      #tmp_int_data intdata
      JOIN      CapsPay.Sick_Time_Accrual_Rule sickrule ON sickrule.city = intdata.city
                                                           AND sickrule.state = intdata.workstate
      LEFT JOIN #tmp_prev_hours prev ON intdata.clientid = prev.client_id
                                        AND intdata.eoremployeeid = prev.eor_employee_id
                                        AND sickrule.rule_id = prev.rule_id
      WHERE     prev.eor_employee_id IS NULL;

      CREATE TABLE #tmp_new_employee_work_hours
        (
           client_id       BIGINT,
           eor_employee_id BIGINT,
           work_state      VARCHAR(100),
           city            VARCHAR(100),
           worked_hours    DECIMAL(18, 6),
           accrual_data_id BIGINT,
           rule_id         INT
        );

      INSERT INTO #tmp_new_employee_work_hours
      SELECT sw.client_id,
             sw.eor_employee_id,
             sw.work_state,
             sw.city,
             sw.worked_hours,
             sw.accrual_data_id,
             rule_id
      FROM   CapsPay.Sick_Time_Accrual_Caps_Weekly_Data sw
      JOIN   #tmp_no_prev_list ON #tmp_No_Prev_List.city = sw.city
                                  AND sw.work_state = sw.work_state
                                  AND sw.client_id = clientid
                                  AND eoremployeeid = sw.eor_employee_id
      WHERE  NOT EXISTS (SELECT 1
                         FROM   #tmp_new_employee_work_hours nsw
                         WHERE  nsw.accrual_data_id = sw.accrual_data_id);

      DELETE FROM #tmp_prev_hours
      WHERE  EXISTS (SELECT 1
                     FROM   #tmp_new_employee_work_hours new
                     WHERE  new.eor_employee_id = #tmp_Prev_Hours.eor_employee_id
                            AND new.client_id = #tmp_Prev_Hours.client_id
                            AND new.rule_id = #tmp_Prev_Hours.rule_id);

      INSERT INTO #tmp_prev_hours
      SELECT client_id,
             rule_id,
             eor_employee_id,
             SUM(worked_hours) AS Worked_Hours
      FROM   #tmp_new_employee_work_hours
      GROUP  BY
        client_id,
        rule_id,
        eor_employee_id;

      SET @V_Week_number = (SELECT MIN(processed_week_number)
                            FROM   #tmp_int_data);

      IF OBJECT_ID('tempdb..#tmp_sick_data') IS NOT NULL
        TRUNCATE TABLE #tmp_sick_data;

      SELECT eoremployeeid,
             clientid,
             workstate,
             city,
             MAX(totalsicktimetaken) AS totalSickTimeTaken,
             SUM(CONVERT(DECIMAL(18, 6), workedhours)) AS workedHours,
             SUM(CONVERT(DECIMAL(18, 6), emptotalworkedhrs)) AS empTotalWorkedHrs,
             SUM(CONVERT(DECIMAL(18, 6), sicktimeappliedhours)) AS sickTimeAppliedHours,
             MAX(total_worked_days) AS employeeWorkDays,
             MAX(CONVERT(DECIMAL(18, 6), totalworkedhours)) AS totalWorkedHours,
             MAX(CONVERT(DECIMAL(18, 6), totalsicktimeavailable)) AS totalSickTimeAvailable,
             MAX(CONVERT(DECIMAL(18, 6), prevyearsicktimeavailable)) AS prevYearSickTimeAvailable,
             SUM(currentworkdays) AS currentWorkDays,
             MAX(rownumber) AS rowNumber,
             MIN(firstworkeddate) AS firstWorkedDate
      INTO   #tmp_sick_data
      FROM   #tmp_int_data
      GROUP  BY
        eoremployeeid,
        clientid,
        workstate,
        city;

      UPDATE Pws
      SET    pws.firstworkeddate = fempwd.work_start_date
      FROM   #first_work_date_empwd fempwd
             JOIN #tmp_sick_data pws ON fempwd.client_id = pws.clientid
                                        AND fempwd.eor_employee_id = pws.eoremployeeid
                                        AND fempwd.work_state = pws.workstate
                                        AND fempwd.city = pws.city
      WHERE  Pws.firstworkeddate != fempwd.work_start_date

      IF OBJECT_ID('tempdb..#tmp_emp_weekly_work_details') IS NOT NULL
        TRUNCATE TABLE #tmp_emp_weekly_work_details;

      SELECT t1.clientid,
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
             -- t1.clientmax_accrual_per_year,
             t1.processed_week_number,
             t2.currentworkdays,
             t1.rownumber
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

      IF OBJECT_ID('tempdb..#tmp_sick_time_details') IS NOT NULL
        DROP TABLE #tmp_sick_time_details;

      SELECT    /*CONVERT(DECIMAL(18,6),empDetail.totalWorkedHours) +*/ CONVERT(DECIMAL(18, 6), empDetail.workedhours) AS workedhours,
                                                                        CONVERT(DECIMAL(18, 6), empDetail.partialhours) AS partialHours,
                                                                        sick.accrual_rate,
                                                                        sick.accrual_min_hours,
                                                                        CONVERT(DECIMAL(18, 6), empDetail.totalsicktimeavailable) AS totalSickTimeAvailable,
                                                                        CONVERT(DECIMAL(18, 6), empDetail.prevyearsicktimeavailable) AS prevYearSickTimeAvailable,
                                                                        -- sick.clientmax_accrual_per_year,
                                                                        ISNULL(warncap.max_accrual_per_year, sick.max_accrual_per_year) AS max_accrual_per_year,
                                                                        sick.rule_id,
                                                                        empDetail.eoremployeeid,
                                                                        empDetail.clientid,
                                                                        empDetail.workstate,
                                                                        sick.city,
                                                                        CONVERT(DECIMAL(18, 6), empDetail.emptotalworkedhrs) AS empTotalWorkedHrs,
                                                                        empDetail.currentworkdays AS currentWorkDays
      INTO      #tmp_sick_time_details
      FROM      #tmp_sick_accrual_rule sick
      JOIN      #tmp_emp_weekly_work_details empDetail ON empDetail.workstate = sick.state
      LEFT JOIN #tmp_client_cap warncap ON empDetail.clientid = warncap.client_id
                                           AND empDetail.workstate = warncap.work_state
                                           AND empDetail.city = warncap.city
      WHERE     empDetail.workstate = sick.state
                AND empDetail.city = sick.city
                AND sick.is_deleted = 0
                AND sick.is_active = 1
                AND sick.effective_date <= GETDATE()
                AND (empDetail.clientid = sick.clientid
                      OR sick.clientid = 0)
                AND (empDetail.eoremployeeid = sick.eoremployeeid
                      OR sick.eoremployeeid = 0);

      SELECT    (CONVERT(DECIMAL(18, 6), SUM(t1.workedhours)) / CONVERT(DECIMAL(18, 6), IIF(MAX(ISNULL(warncap.accrual_min_hours, t1.accrual_min_hours)) = 0, 1, MAX(
                                                                                                  ISNULL(warncap.accrual_min_hours, t1.accrual_min_hours))))) *
                CONVERT(DECIMAL(18, 6), MAX(t1.accrual_rate))
                AS
                Calculated_Sick_Time,
                CONVERT(DECIMAL(18, 6), MAX(t1.totalsicktimeavailable))
                + CONVERT(DECIMAL(18, 6), MAX(t1.prevyearsicktimeavailable)) AS Current_Total,
                t1.rule_id,
                t1.eoremployeeid,
                CONVERT(DECIMAL(18, 6), SUM(t1.workedhours)) AS workedhours,
                t1.clientid,
                t1.workstate,
                t1.city,
                CONVERT(DECIMAL(18, 6), SUM(t1.emptotalworkedhrs)) AS empTotalWorkedHrs,
                MAX(t1.currentworkdays) AS currentWorkDays
      INTO      #tmp_variables
      FROM      #tmp_sick_time_details t1
      LEFT JOIN #tmp_client_cap warncap ON t1.workstate = warncap.work_state
                                           AND t1.city = warncap.city
                                           AND t1.clientid = warncap.client_id
      GROUP     BY
        t1.eoremployeeid,
        t1.clientid,
        -- t1.clientmax_accrual_per_year,
        t1.rule_id,
        t1.max_accrual_per_year,
        t1.workstate,
        t1.city;

      SELECT    DISTINCT
                sick.rule_id,
                sick.city,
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
                empDetail.firstworkeddate AS firstWorkedDate,
                CONVERT(DECIMAL(18, 6), empDetail.emptotalworkedhrs) AS empTotalWorkedHrs,
                CONVERT(DECIMAL(18, 6), prev.total_worked_hours) AS prevHours,
                CONVERT(DECIMAL(18, 6), empDetail.sicktimeappliedhours) AS currentSickTimeTaken,
                empDetail.rehiredate
      INTO      #tmp_sick_details
      FROM      #tmp_sick_accrual_rule sick
      JOIN      #tmp_emp_weekly_work_details empDetail ON empDetail.workstate = sick.state
      LEFT JOIN CapsPay.Sick_Time_Accrual_Processed_Data pData ON pData.rule_id = sick.rule_id
                                                                  AND empDetail.eoremployeeid = pData.eor_employee_id
                                                                  AND empDetail.clientid = pData.client_id
                                                                  AND pData.is_deleted = 0
      LEFT JOIN #tmp_prev_hours prev ON prev.rule_id = sick.rule_id
                                        AND empDetail.eoremployeeid = prev.eor_employee_id
                                        AND empDetail.clientid = prev.client_id
      LEFT JOIN #tmp_emp_min_prev_date empdaysprevdate ON empdaysprevdate.rule_id = sick.rule_id
                                                          AND empdaysprevdate.eor_employee_id = empDetail.eoremployeeid
                                                          AND empdaysprevdate.client_id = empDetail.clientid
                                                          AND empdaysprevdate.work_state = empDetail.workstate
                                                          AND empdaysprevdate.city = empDetail.city
      WHERE     (empDetail.workstate = sick.state
                 AND (empDetail.city = sick.city))
                AND sick.is_deleted = 0
                AND sick.is_active = 1
                AND sick.effective_date <= GETDATE()
                AND (empDetail.clientid = sick.clientid
                      OR sick.clientid = 0)
                AND (empDetail.eoremployeeid = sick.eoremployeeid
                      OR sick.eoremployeeid = 0);

      SELECT sick.eoremployeeid,
             sick.clientid,
             sick.rule_id,
             sick.workstate,
             sick.city,
             SUM(sick.workedhours) AS totalWorkedHours,
             MAX(tmp.calculated_sick_time) AS totalSickTimeAvailable,
             SUM(sick.employeeworkdays) AS employeeWorkDays,
             MAX(sick.lastworkeddate) AS lastWorkedDate,
             MAX(sick.lastpaiddate) AS lastPaidDate,
             SUM(sick.totalsicktimetaken) AS totalSickTimeTaken,
             MAX(tmp.calculated_sick_time) AS Calculated_Sick_Time,
             MAX(rle.max_accrual_per_year) AS max_accrual_per_year,
             MAX(tmp.current_total) AS currentTotal,
             MAX(sick.employeeaccrualid) AS employeeaccrualid,
             MAX(ISNULL(sick.prevyearsicktimeavailable, 0)) AS prevyearsicktimeavailable,
             MAX(ISNULL(sick.previs_eligible, 0)) AS prevIs_Eligible,
             MIN(sick.firstworkeddate) AS firstWorkedDate,
             MIN(sick.prevworkeddate) AS prevWorkedDate,
             SUM(sick.emptotalworkedhrs) AS empTotalWorkedHrs,
             MAX(tmp.currentworkdays) AS currentWorkDays,
             MAX(sick.currentsicktimetaken) AS currentSickTimeTaken,
             MAX(sick.prevhours) AS prevHours,
             MAX(sick.rehiredate) AS rehireDate
      INTO   #tmp_aagrt
      FROM   #tmp_sick_details sick
      JOIN   #tmp_variables tmp ON tmp.eoremployeeid = sick.eoremployeeid
                                   AND tmp.rule_id = sick.rule_id
                                   AND tmp.clientid = sick.clientid
      JOIN   #tmp_sick_accrual_rule rle ON rle.rule_id = sick.rule_id
                                           AND (sick.clientid = rle.clientid
                                                 OR rle.clientid = 0)
                                           AND (sick.eoremployeeid = rle.eoremployeeid
                                                 OR rle.eoremployeeid = 0)
      GROUP  BY
        sick.eoremployeeid,
        sick.clientid,
        sick.rule_id,
        sick.workstate,
        sick.city;

      SELECT    aggr.employeeaccrualid,
                aggr.eoremployeeid,
                aggr.clientid,
                aggr.rule_id,
                aggr.workstate,
                aggr.city,
                CASE
                  WHEN (rle.is_carry_on_rehire = 1
                        AND DATEDIFF(DAY, aggr.prevworkeddate, aggr.lastworkeddate) > rle.rehired_days) THEN
                    CAST(aggr.emptotalworkedhrs AS DECIMAL(10, 2))
                  ELSE
                    aggr.totalworkedhours
                END AS totalworkedhours,
                CONVERT(DECIMAL(18, 6), IIF(rle.front_load_hours > 0, rle.front_load_hours, CASE
                                                                                              WHEN (rle.is_carry_on_rehire = 1
                                                                                                    AND DATEDIFF(DAY, aggr.prevworkeddate, ISNULL(rgp.first_start_date, lastworkeddate)) >
                                                                                                        rle.rehired_days)
                                                                                            THEN
                                                                                                IIF(aggr.calculated_sick_time > COALESCE(maxreachedemp.max_accrual_per_year,
                                                                                                                                warncap.max_accrual_per_year,
                                                                                                                                rle.max_accrual_per_year)
                                                                                                    AND COALESCE(maxreachedemp.max_accrual_per_year, warncap.max_accrual_per_year,
                                                                                                        rle.max_accrual_per_year) >
                                                                                                        0,
                                                                                                  COALESCE(maxreachedemp.max_accrual_per_year, warncap.max_accrual_per_year, rle.max_accrual_per_year),
                                                                                                aggr.calculated_sick_time)
                                                                                              WHEN COALESCE(maxreachedemp.max_accrual_per_year, warncap.max_accrual_per_year, rle.max_accrual_per_year)
                                                                                                   >
                                                                                                   0
                                                                                                   AND (maxreachedemp.total_sick_time_availble
                                                                                                        + IIF(/*this is for reduced work hours in adjustment batches*/aggr.calculated_sick_time<0,
                                                                                                        aggr.calculated_sick_time, 0) +
                                                                                                        + IIF( maxreachedemp.prev_year_sick_time_available < 0, 0,
                                                                                                        maxreachedemp.prev_year_sick_time_available) >=
                                                                                                            COALESCE(maxreachedemp.max_accrual_per_year, warncap.max_accrual_per_year,
                                                                                                            rle.max_accrual_per_year)) THEN
                                                                                                0
                                                                                              ELSE
                                                                                                CASE
                                                                                                  WHEN COALESCE(maxreachedemp.max_accrual_per_year, warncap.max_accrual_per_year,
                                                                                                       rle.max_accrual_per_year) >
                                                                                                       0
                                                                                                       AND (aggr.prevyearsicktimeavailable >= COALESCE(maxreachedemp.max_accrual_per_year,
                                                                                                                                              warncap.max_accrual_per_year,
                                                                                                                                              rle.max_accrual_per_year)) THEN
                                                                                                    0
                                                                                                  WHEN COALESCE(maxreachedemp.max_accrual_per_year, warncap.max_accrual_per_year,
                                                                                                       rle.max_accrual_per_year) >
                                                                                                       0
                                                                                                       AND (aggr.calculated_sick_time
                                                                                                            + aggr.prevyearsicktimeavailable >= COALESCE(maxreachedemp.max_accrual_per_year,
                                                                                                                                                warncap.max_accrual_per_year,
                                                                                                                                                rle.max_accrual_per_year)) THEN
                                                                                                    IIF(COALESCE(maxreachedemp.max_accrual_per_year, warncap.max_accrual_per_year,
                                                                                                        rle.max_accrual_per_year) >
                                                                                                        aggr.prevyearsicktimeavailable,
                                                                                                    IIF(
                                                                                                    aggr.prevyearsicktimeavailable < 0,
                                                                                                      COALESCE(
                                                                                                      maxreachedemp.max_accrual_per_year, warncap.max_accrual_per_year, rle.max_accrual_per_year),
                                                                                                    COALESCE(maxreachedemp.max_accrual_per_year,
                                                                                                    warncap.max_accrual_per_year, rle.max_accrual_per_year) - (ISNULL(aggr.prevyearsicktimeavailable, 0)
                                                                                                    + ISNULL(sprocess.total_sick_time_availble, 0))), 0)
                                                                                                  ELSE
                                                                                                    aggr.calculated_sick_time
                                                                                                END
                                                                                            END)) AS totalsicktimeavailable,
                CASE
                  WHEN ((rle.is_carry_on_rehire = 1)
                        AND rgp.dg > rle.rehired_days) THEN
                    currentworkdays
                  ELSE
                    employeeworkdays
                END AS employeeworkdays,
                lastworkeddate,
                lastpaiddate,
                CONVERT(DECIMAL(18, 6), CASE
                                          WHEN (rle.is_carry_on_rehire = 1
                                                AND DATEDIFF(DAY, aggr.prevworkeddate, ISNULL(rgp.first_start_date, lastworkeddate)) > rle.rehired_days) THEN
                                            currentsicktimetaken
                                          ELSE
                                            totalsicktimetaken
                                        END) AS totalsicktimetaken,
                COALESCE(maxreachedemp.max_accrual_per_year, warncap.max_accrual_per_year, rle.max_accrual_per_year) AS max_accrual_per_year,
                currenttotal,
                CONVERT(DECIMAL(18, 6), IIF(rle.front_load_hours > 0, 0, (CASE
                                                                            WHEN (rle.is_carry_on_rehire = 1
                                                                                  AND DATEDIFF(DAY, aggr.prevworkeddate, ISNULL(rgp.first_start_date, lastworkeddate)) > rle.rehired_days) THEN
                                                                              0
                                                                            ELSE
                                                                              aggr.prevyearsicktimeavailable
                                                                          END))) AS prevyearsicktimeavailable,
                CASE
                  WHEN (rle.employee_min_work_hours > 0
                         OR rle.employee_min_work_days > 0
                         OR rle.wait_period_days > 0)
                       AND ((ISNULL(aggr.totalworkedhours, 0)
                             + ISNULL(aggr.prevhours, 0) < rle.employee_min_work_hours) -- min work hours
                             OR (ISNULL(aggr.employeeworkdays, 0) < rle.employee_min_work_days) -- min work Days
                             OR (DATEDIFF(DAY, aggr.firstworkeddate, GETDATE()) < rle.wait_period_days)--Wait period					   
                           )
                       AND (rle.isforceeligibility = 0) THEN -- Rehire days
                    0
                  ELSE
                    1
                END AS isEligible,
                0 AS partialHours,
                CASE
                  WHEN (rle.is_carry_on_rehire = 1
                        AND DATEDIFF(DAY, aggr.prevworkeddate, ISNULL(rgp.first_start_date, lastworkeddate)) > rle.rehired_days) THEN
                    1
                  ELSE
                    0
                END AS isRehire,
                CASE
                  WHEN ((rle.is_carry_on_rehire = 1)
                        AND rgp.dg > rle.rehired_days) THEN
                    aggr.rehiredate
                  ELSE
                    NULL
                END AS rehireDate
      INTO      #tmp_final_data
      FROM      #tmp_aagrt aggr
      JOIN      #tmp_sick_accrual_rule rle ON rle.rule_id = aggr.rule_id
                                              AND rle.is_deleted = 0
                                              AND rle.is_active = 1
                                              AND (aggr.clientid = rle.clientid
                                                    OR rle.clientid = 0)
                                              AND (aggr.eoremployeeid = rle.eoremployeeid
                                                    OR rle.eoremployeeid = 0)
      LEFT JOIN CapsPay.Sick_Time_Accrual_Processed_Data sprocess ON aggr.clientid = sprocess.client_id
                                                                     AND aggr.eoremployeeid = sprocess.eor_employee_id
                                                                     AND sprocess.rule_id = aggr.rule_id
      LEFT JOIN #tmp_for_rehiregapcheck rgp ON aggr.eoremployeeid = rgp.eor_employee_id
                                               AND rgp.client_id = aggr.clientid
                                               AND aggr.rule_id = rgp.rule_id
      LEFT JOIN #tmp_client_cap warncap ON aggr.clientid = warncap.client_id
                                           AND aggr.rule_id = warncap.rule_id
      LEFT JOIN (SELECT    DISTINCT
                           sp.client_id,
                           sp.eor_employee_id,
                           sp.rule_id,
                           sp.total_sick_time_availble,
                           sp.total_sick_time_taken,
                           sp.prev_year_sick_time_available,
                           ISNULL(warncap.max_accrual_per_year, sr.max_accrual_per_year) AS max_accrual_per_year
                 FROM      CapsPay.Sick_Time_Accrual_Processed_History_Data sp
                 JOIN      (SELECT sph.client_id,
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
                 JOIN      #tmp_sick_accrual_rule sr ON sr.rule_id = sp.rule_id
                                                        AND sr.is_deleted = 0
                                                        AND sr.is_active = 1
                                                        -- AND (a.Client_Id = sr.clientid OR sr.clientid = 0)
                                                        AND (a.eor_employee_id = sr.eoremployeeid
                                                              OR sr.eoremployeeid = 0)
                 LEFT JOIN #tmp_client_cap warncap ON a.client_id = warncap.client_id
                                                      AND a.rule_id = warncap.rule_id) AS maxreachedemp ON maxreachedemp.client_id = aggr.clientid
                                                                                                           AND maxreachedemp.eor_employee_id = aggr.eoremployeeid
                                                                                                           AND maxreachedemp.rule_id = aggr.rule_id;

      CREATE INDEX IX_#tmp_final_data_employeeaccrualid
        ON #tmp_final_data(employeeaccrualid)

      CREATE INDEX IX_#tmp_final_data_Rule_Id
        ON #tmp_final_data(rule_id)

      -- Update Existing Processed Data
      UPDATE procData
      SET    Total_Worked_Hours = IIF(calcData.isrehire = 1, calcData.totalworkedhours, procData.total_worked_hours
                                                                                        + calcData.totalworkedhours),
             Total_Sick_Time_Availble = IIF(rle.front_load_hours > 0, rle.front_load_hours, IIF(calcData.isrehire = 0, IIF((procData.total_sick_time_availble
                                                                                                                            + calcData.totalsicktimeavailable
                                                                                                                            + prevyearsicktimeavailable) > calcData.max_accrual_per_year
                                                                                                                           AND calcData.max_accrual_per_year > 0
                                                                                                                           AND (procData.total_sick_time_availble
                                                                                                                                + calcData.totalsicktimeavailable) < calcData.max_accrual_per_year,
                                                                                                                                                  procData.total_sick_time_availble + (
                                                                                                                                                  calcData.max_accrual_per_year -
                                                                                                                                                  (procData.total_sick_time_availble
                                                                                                                                                   + prevyearsicktimeavailable)),
                                                                                                                       IIF(
                                                                                                                       (
                                                                                                                       procData.total_sick_time_availble
                                                                                                                       + calcData.totalsicktimeavailable) >
                                                                                                                       calcData.max_accrual_per_year
                                                                                                                       AND
                                                                                                                       calcData.max_accrual_per_year > 0,
                                                                                                                       calcData.max_accrual_per_year, procData.total_sick_time_availble
                                                                                                                                                      +
                                                                                                                                                  calcData.totalsicktimeavailable)),
  calcData.totalsicktimeavailable)),
  Total_Sick_Time_Taken = IIF(calcData.isrehire = 0, procData.total_sick_time_taken
  + calcData.totalsicktimetaken, calcData.totalsicktimetaken),
  prev_year_sick_time_available = IIF(rle.front_load_hours > 0, 0, IIF(calcData.isrehire = 0, procData.prev_year_sick_time_available, 0)),
  Last_Worked_Date = calcData.lastworkeddate,
  Last_Paid_Date = calcData.lastpaiddate,
  Num_Worked_Days = calcData.employeeworkdays,
  Last_Run_Date = GETDATE(),
  Is_Eligible = IIF(ISNULL(rle.isforceeligibility, 0) = 1, 1, iseligible),
  partial_hours = IIF(calcData.isrehire = 1, 0, procdata.partial_hours),
  rule_id = calcData.rule_id,
  processed_week_number = @V_Week_number,
  tmp_id = 1,
  procData.Rehire_Date = ISNULL(calcData.rehiredate, procData.rehire_date)
  FROM   CapsPay.Sick_Time_Accrual_Processed_Data procData
  JOIN #tmp_final_data calcData ON procData.employee_accrual_id = calcData.employeeaccrualid
  AND calcData.employeeaccrualid IS NOT NULL
  JOIN #tmp_sick_accrual_rule rle ON procData.rule_id = rle.rule_id
  AND (procData.eor_employee_id = rle.eoremployeeid
  OR rle.eoremployeeid = 0)
  AND (procData.client_id = rle.clientid
  OR rle.clientid = 0)
  AND calcData.rule_id = rle.rule_id
  WHERE  procData.is_deleted = 0
  AND YEAR(calcData.lastworkeddate) = (SELECT CASE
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

      SET @V_Row_Count = @V_Row_Count + @@ROWCOUNT;

      /*Partial Houors 1**********************************************************************************************************************************/
      UPDATE procData
      SET    procData.Total_Sick_Time_Availble = IIF(rle.front_load_hours > 0, rle.front_load_hours, IIF(ISNULL(warncap.max_accrual_per_year,rle.max_accrual_per_year)=0,procData.Total_Sick_Time_Availble+procData.partial_hours,
																								      IIF(procData.total_sick_time_availble
                                                                                                         + procData.prev_year_sick_time_available
                                                                                                         + procData.partial_hours <= ISNULL(warncap.max_accrual_per_year, rle.max_accrual_per_year),
                                                                                                            procData.total_sick_time_availble
                                                                                                            + procData.partial_hours,
                                                                                                                                                IIF(procData.total_sick_time_availble
                                                                                                                                                    + procData.prev_year_sick_time_available
                                                                                                                                                    + procData.partial_hours >
                                                                                                                                                    ISNULL(warncap.max_accrual_per_year,
                                                                                                                                                    rle.max_accrual_per_year)
                                                                                                                                                    AND procData.total_sick_time_availble
                                                                                                                                                        + procData.prev_year_sick_time_available <
                                                                                                            ISNULL(warncap.max_accrual_per_year, rle.max_accrual_per_year),
                                                                                                                                                procData.total_sick_time_availble +
                                                                                                                                                (ISNULL(warncap.max_accrual_per_year,
                                                                                                                                                 rle.max_accrual_per_year) -
                                                                                                                                                 (procData.total_sick_time_availble
                                                                                                                                                 + procData.prev_year_sick_time_available)),
                                                                                                            ISNULL (warncap.max_accrual_per_year, rle.max_accrual_per_year)))))
      FROM   CapsPay.Sick_Time_Accrual_Processed_Data procData
             JOIN #tmp_sick_accrual_rule rle ON rle.rule_id = procData.rule_id
                                                AND rle.is_deleted = 0
                                                AND rle.is_active = 1
                                                AND (procData.client_id = rle.clientid
                                                      OR rle.clientid = 0)
                                                AND (procData.eor_employee_id = rle.eoremployeeid
                                                      OR rle.eoremployeeid = 0)
             LEFT JOIN #tmp_client_cap warncap ON procData.client_id = warncap.client_id
                                                  AND procData.rule_id = warncap.rule_id
             JOIN #tmp_final_data calcData ON procData.employee_accrual_id = calcData.employeeaccrualid
                                              AND calcData.employeeaccrualid IS NOT NULL
      WHERE  procData.is_deleted = 0
             AND YEAR(calcData.lastworkeddate) = (SELECT CASE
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
                  + procData.prev_year_sick_time_available) < ISNULL(warncap.max_accrual_per_year, rle.max_accrual_per_year)

      UPDATE procData
      SET    procData.partial_hours = ((procData.total_worked_hours / IIF(ISNULL(warncap.accrual_min_hours, rle.accrual_min_hours) != 0, ISNULL(warncap.accrual_min_hours, rle.accrual_min_hours), 1)) -
                                              procData.total_sick_time_availble)
      FROM   CapsPay.Sick_Time_Accrual_Processed_Data procData
             JOIN #tmp_sick_accrual_rule rle ON rle.rule_id = procData.rule_id
                                                AND rle.is_deleted = 0
                                                AND rle.is_active = 1
                                                AND (procData.client_id = rle.clientid
                                                      OR rle.clientid = 0)
                                                AND (procData.eor_employee_id = rle.eoremployeeid
                                                      OR rle.eoremployeeid = 0)
             LEFT JOIN #tmp_client_cap warncap ON procData.client_id = warncap.client_id
                                                  AND procData.rule_id = warncap.rule_id
             JOIN #tmp_final_data calcData ON procData.employee_accrual_id = calcData.employeeaccrualid
                                              AND calcData.employeeaccrualid IS NOT NULL
      WHERE  procData.is_deleted = 0
             AND YEAR(calcData.lastworkeddate) = (SELECT CASE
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
      SET    procData.Total_Sick_Time_Availble = IIF(rle.front_load_hours > 0, rle.front_load_hours, IIF(ISNULL(warncap.max_accrual_per_year,rle.max_accrual_per_year)=0,procData.Total_Sick_Time_Availble+procData.partial_hours,
																										IIF(procData.total_sick_time_availble
                                                                                                         + procData.prev_year_sick_time_available
                                                                                                         + procData.partial_hours <= ISNULL(warncap.max_accrual_per_year, rle.max_accrual_per_year),
                                                                                                            procData.total_sick_time_availble
                                                                                                            + procData.partial_hours,
                                                                                                                                                IIF(procData.total_sick_time_availble
                                                                                                                                                    + procData.prev_year_sick_time_available
                                                                                                                                                    + procData.partial_hours >
                                                                                                                                                    ISNULL(warncap.max_accrual_per_year,
                                                                                                                                                    rle.max_accrual_per_year)
                                                                                                                                                    AND procData.total_sick_time_availble
                                                                                                                                                        + procData.prev_year_sick_time_available <
                                                                                                            ISNULL(warncap.max_accrual_per_year, rle.max_accrual_per_year),
                                                                                                                                                procData.total_sick_time_availble +
                                                                                                                                                (ISNULL(warncap.max_accrual_per_year,
                                                                                                                                                 rle.max_accrual_per_year) -
                                                                                                                                                 (procData.total_sick_time_availble
                                                                                                                                                 + procData.prev_year_sick_time_available)),
                                                                                                            ISNULL (warncap.max_accrual_per_year, rle.max_accrual_per_year)))))
      FROM   CapsPay.Sick_Time_Accrual_Processed_Data procData
             JOIN #tmp_sick_accrual_rule rle ON rle.rule_id = procData.rule_id
                                                AND rle.is_deleted = 0
                                                AND rle.is_active = 1
                                                AND (procData.client_id = rle.clientid
                                                      OR rle.clientid = 0)
                                                AND (procData.eor_employee_id = rle.eoremployeeid
                                                      OR rle.eoremployeeid = 0)
             LEFT JOIN #tmp_client_cap warncap ON procData.client_id = warncap.client_id
                                                  AND procData.rule_id = warncap.rule_id
             JOIN #tmp_final_data calcData ON procData.employee_accrual_id = calcData.employeeaccrualid
                                              AND calcData.employeeaccrualid IS NOT NULL
      WHERE  procData.is_deleted = 0
             AND YEAR(calcData.lastworkeddate) = (SELECT CASE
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
             AND ISNULL(procData.partial_hours, 0) < 0

      /***************************************************************************************************************************************************/
      UPDATE procData
      SET    procData.prev_year_sick_time_available = IIF(sr.front_load_hours > 0, 0, CASE
                                                                                        WHEN calcData.isrehire = 1 THEN
                                                                                          IIF (sr.is_balance_carry_over = 1
                                                                                               AND ISNULL(warncap.balance_carry_over_cap, sr.balance_carry_over_cap) > 0
                                                                                               AND (calcData.totalsicktimeavailable - calcData.totalsicktimetaken) >=
                                                                                                   ISNULL(warncap.balance_carry_over_cap, sr.balance_carry_over_cap),
                                                                                                                            ISNULL(warncap.balance_carry_over_cap, sr.balance_carry_over_cap),
                                                                                          (calcData.totalsicktimeavailable -
                                                                                          calcData.totalsicktimetaken))
                                                                                        ELSE
                                                                                          IIF (sr.is_balance_carry_over = 1
                                                                                               AND ISNULL(warncap.balance_carry_over_cap, sr.balance_carry_over_cap) > 0
                                                                                               AND ((procData.prev_year_sick_time_available
                                                                                                     + calcData.totalsicktimeavailable) - calcData.totalsicktimetaken) >=
                                                                                                   ISNULL(warncap.balance_carry_over_cap, sr.balance_carry_over_cap),
                                                                                                 ISNULL(warncap.balance_carry_over_cap, sr.balance_carry_over_cap), (
                                                                                          (procData.prev_year_sick_time_available
                                                                                          + calcData.totalsicktimeavailable) - calcData.totalsicktimetaken))
                                                                                      END),
             Last_Worked_Date = IIF(calcData.lastworkeddate > procData.last_worked_date, calcData.lastworkeddate, procData.last_worked_date),
             Last_Paid_Date = calcData.lastpaiddate,
             Num_Worked_Days = calcData.employeeworkdays,
             Last_Run_Date = GETDATE(),
             Is_Eligible = IIF(ISNULL(sr.isforceeligibility, 0) = 1, 1, calcData.iseligible),
             tmp_id = 1,
             procData.Rehire_Date = ISNULL(calcData.rehiredate, procData.rehire_date)
      FROM   CapsPay.Sick_Time_Accrual_Processed_Data procData
             JOIN #tmp_final_data calcData ON procData.employee_accrual_id = calcData.employeeaccrualid
                                              AND calcData.employeeaccrualid IS NOT NULL
             LEFT JOIN #tmp_sick_accrual_rule sr ON sr.rule_id = calcData.rule_id
                                                    AND sr.is_deleted = 0
                                                    AND sr.is_active = 1
                                                    AND (procData.client_id = sr.clientid
                                                          OR sr.clientid = 0)
                                                    AND (procData.eor_employee_id = sr.eoremployeeid
                                                          OR sr.eoremployeeid = 0)
             LEFT JOIN #tmp_client_cap warncap ON warncap.client_id = calcData.clientid
                                                  AND calcData.rule_id = warncap.rule_id
      WHERE  procData.is_deleted = 0
             AND YEAR(calcData.lastworkeddate) = (SELECT CASE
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
                   tmp_id)
      SELECT    sickRule.clientid,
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
                    totalworkedhours
                END AS totalworkedhours,
                IIF (sr.front_load_hours > 0, sr.front_load_hours, CASE
                                                                     WHEN EXISTS (SELECT 1
                                                                                  FROM   #tmpyear
                                                                                  WHERE  iteration = 1
                                                                                         AND prev_data = 1) THEN
                                                                       0
                                                                     ELSE
                                                                       totalsicktimeavailable
                                                                   END) AS totalsicktimeavailable,
                CASE
                  WHEN EXISTS (SELECT 1
                               FROM   #tmpyear
                               WHERE  iteration = 1
                                      AND prev_data = 1) THEN
                    0
                  ELSE
                    totalsicktimetaken
                END AS totalsicktimetaken,
                sickRule.lastworkeddate,
                sickRule.lastpaiddate,
                sickRule.rehiredate,
                GETDATE(),
                employeeworkdays,
                IIF(ISNULL(sr.isforceeligibility, 0) = 1, 1, iseligible),
                IIF(sr.front_load_hours > 0, 0, CASE
                                                  WHEN EXISTS (SELECT 1
                                                               FROM   #tmpyear
                                                               WHERE  iteration = 1
                                                                      AND prev_data = 1) THEN
                                                    IIF (sr.is_balance_carry_over = 1
                                                         AND ISNULL(warncap.balance_carry_over_cap, sr.balance_carry_over_cap) > 0
                                                         AND (sickRule.totalsicktimeavailable - sickRule.totalsicktimetaken) >= ISNULL(warncap.balance_carry_over_cap, sr.balance_carry_over_cap),
                                                                                                  ISNULL(warncap.balance_carry_over_cap, sr.balance_carry_over_cap), (
                                                    sickRule.totalsicktimeavailable - sickRule.totalsicktimetaken))
                                                  ELSE
                                                    prevyearsicktimeavailable
                                                END) AS prevyearsicktimeavailable,
                /*CASE WHEN EXISTS (   SELECT 1
                                     FROM   #tmpyear
                                     WHERE  iteration = 1
                                            AND prev_data = 1
                                 ) THEN 0
                     ELSE partialHours
                END ,*/
                0 AS partialHours,
                sickRule.rule_id,
                @V_Week_number,
                1
      FROM      #tmp_final_data sickRule
      LEFT JOIN #tmp_sick_accrual_rule sr ON sr.rule_id = sickRule.rule_id
                                             AND sr.is_deleted = 0
                                             AND sr.is_active = 1
                                             AND (sickRule.clientid = sr.clientid
                                                   OR sr.clientid = 0)
                                             AND (sickRule.eoremployeeid = sr.eoremployeeid
                                                   OR sr.eoremployeeid = 0)
      LEFT JOIN #tmp_client_cap warncap ON warncap.client_id = sickRule.clientid
                                           AND sickRule.rule_id = warncap.rule_id
      WHERE     sickRule.employeeaccrualid IS NULL;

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
                   processed_week_number)
      SELECT    sickRule.clientid,
                sickRule.eoremployeeid,
                sickRule.workstate,
                sickRule.city,
                sickRule.totalworkedhours AS totalworkedhours,
                IIF (sr.front_load_hours > 0, sr.front_load_hours, sickRule.totalsicktimeavailable) AS totalsicktimeavailable,
                sickRule.totalsicktimetaken AS totalsicktimetaken,
                sickRule.lastworkeddate,
                sickRule.lastpaiddate,
                sickRule.rehiredate,
                GETDATE(),
                sickRule.employeeworkdays,
                IIF(ISNULL(sr.isforceeligibility, 0) = 1, 1, iseligible),
                ISNULL(prevyearsicktimeavailable, 0) AS prevyearsicktimeavailable,
                sickRule.partialhours,
                sickRule.rule_id,
                0,
                @V_Week_number
      FROM      #tmp_final_data sickRule
      LEFT JOIN #tmp_sick_accrual_rule sr ON sr.rule_id = sickRule.rule_id
                                             AND sr.is_deleted = 0
                                             AND sr.is_active = 1
                                             AND (sickRule.clientid = sr.clientid
                                                   OR sr.clientid = 0)
                                             AND (sickRule.eoremployeeid = sr.eoremployeeid
                                                   OR sr.eoremployeeid = 0)
      WHERE     CASE
                  WHEN EXISTS (SELECT 1
                               FROM   #tmpyear
                               WHERE  iteration = 1
                                      AND prev_data = 1) THEN
                    1
                  ELSE
                    0
                END = 1;

      IF OBJECT_ID('tempdb..#tmp_emp_sick_rule') IS NOT NULL
        DROP TABLE #tmp_emp_sick_rule;

      IF OBJECT_ID('tempdb..#tmp_variables') IS NOT NULL
        DROP TABLE #tmp_variables;

      IF OBJECT_ID('tempdb..#tmp_sick_time_details') IS NOT NULL
        DROP TABLE #tmp_sick_time_details;

      IF OBJECT_ID('tempdb..#tmp_sick_details') IS NOT NULL
        DROP TABLE #tmp_sick_details;

      IF OBJECT_ID('tempdb..#tmp_aagrt') IS NOT NULL
        DROP TABLE #tmp_aagrt;

      IF OBJECT_ID('tempdb..#tmp_final_data') IS NOT NULL
        DROP TABLE #tmp_final_data;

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
                         processed_week_number)
            SELECT DISTINCT
                   client_id,
                   eor_employee_id,
                   work_state,
                   city,
                   total_worked_hours,
                   total_sick_time_availble,
                   total_sick_time_taken,
                   last_worked_date,
                   last_paid_date,
                   sp.rehire_date,
                   last_run_date,
                   num_worked_days,
                   is_eligible,
                   prev_year_sick_time_available,
                   partial_hours,
                   rule_id,
                   @V_Week_number
            FROM   CapsPay.Sick_Time_Accrual_Processed_Data sp
            WHERE  last_run_date = FORMAT(GETDATE(), 'yyyy-MM-dd')
                   AND is_deleted = 0
                   AND ISNULL(tmp_id, 0) = 1
                   AND CASE
                         WHEN EXISTS (SELECT 1
                                      FROM   #tmpyear
                                      WHERE  iteration = 2) THEN
                           1
                         ELSE
                           0
                       END = 1;

            UPDATE CapsPay.Sick_Time_Accrual_Processed_Data
            SET    tmp_id = NULL
            WHERE  tmp_id = 1
                   AND is_deleted = 0;
        END;
  END;

GO 
