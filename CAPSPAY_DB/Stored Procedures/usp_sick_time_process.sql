SET ANSI_NULLS ON;

GO

SET QUOTED_IDENTIFIER ON;

GO

-- =============================================
-- Author:		Arundhathi
-- Create date: 18/09/2017
-- Description:	Calculates Sick time hours.
-- =============================================
CREATE PROCEDURE [CapsPay].[usp_sick_time_process] @P_Invoice_Group_Ids VARCHAR(MAX),
                                                   @P_Rerun_Start_Date  VARCHAR(100),
                                                   @P_Rerun_End_Date    VARCHAR(100)
AS
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

  BEGIN
      BEGIN TRY
          IF OBJECT_ID('tempdb..#tmp_emp_weekly_work_details') IS NOT NULL
            DROP TABLE #tmp_emp_weekly_work_details;

          IF OBJECT_ID('tempdb..#tmp_tch_id') IS NOT NULL
            DROP TABLE #tmp_tch_id;

          DECLARE @V_Database_Name VARCHAR(100);

          SET @V_Database_Name = (SELECT DB_NAME());

          CREATE TABLE #tmp_tch_id
            (
               timecard_header_id     BIGINT,
               invoice_group_id       BIGINT,
               is_sick_time_processed BIT
            )

          -- Load weekly data
          EXECUTE [CapsPay].[usp_get_sick_time_data_for_weekly_processing]
            @P_Invoice_Group_Ids,
            @P_Rerun_Start_Date,
            @P_Rerun_End_Date;

          DECLARE @V_Count INT;
          DECLARE @V_Days INT;
          DECLARE @V_Row_Count INT = 0;
          DECLARE @V_Week_number INT = 0;

          -- Get Employee Weekly Work Details
          SELECT    DISTINCT
                    t1.client_id clientId,
                    t1.eor_employee_id AS eorEmployeeId,
                    t1.work_state AS workState,
                    CASE
                      WHEN t2.city IS NOT NULL THEN
                        t2.city
                      ELSE
                        t1.city
                    END AS city,
                    t1.worked_hours AS workedHours,
                    CASE
                      WHEN (ISNULL(t1.city, '') = ''
                            AND ISNULL(t1.sick_time_applied_hours, 0) != 0) THEN
                        t1.sick_time_applied_hours
                      WHEN (ISNULL(t2.city, '') = '') THEN
                        0
                      ELSE
                        t1.sick_time_applied_hours
                    END AS sickTimeAppliedHours,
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
                    COALESCE(t2.total_worked_hours, 0) AS totalWorkedHours,
                    COALESCE(t2.total_sick_time_availble, 0) AS totalSickTimeAvailable,
                    COALESCE(t2.total_sick_time_taken, 0) AS totalSickTimeTaken,
                    COALESCE(t2.prev_year_sick_time_available, 0) AS prevYearSickTimeAvailable,
                    COALESCE(t2.partial_hours, 0) AS partialHours,
                    COALESCE(t4.max_accrual_per_year, t3.max_accrual_per_year, 0) AS clientmax_accrual_per_year,
                    t1.processed_week_number AS Processed_Week_Number,
                    ROW_NUMBER()
                      OVER (
                        ORDER BY t1.eor_employee_id, t1.client_id ) AS rowNumber
          INTO      #tmp_emp_weekly_work_details
          FROM      CapsPay.Sick_Time_Accrual_Caps_Weekly_Data t1
          LEFT JOIN CapsPay.Client_Sick_Time_Accrual_Rule t3 ON t1.client_id = t3.client_id
                                                                AND t3.is_deleted = 0
          LEFT JOIN CapsPay.Client_Employee_Sick_Time_Accrual t4 ON t4.client_id = t1.client_id
                                                                    AND t4.eor_employee_id = t1.eor_employee_id
          LEFT JOIN CapsPay.Sick_Time_Accrual_Processed_Data t2 ON t1.client_id = t2.client_id
                                                                   AND t2.is_deleted = 0
                                                                   AND t1.eor_employee_id = t2.eor_employee_id
                                                                   AND t1.work_state = t2.work_state
                                                                   AND (COALESCE(t1.city, '') = COALESCE(t2.city, '')
                                                                         OR t2.city = '')
                                                                   AND t2.last_run_date = (SELECT MAX(t4.last_run_date)
                                                                                           FROM   CapsPay.Sick_Time_Accrual_Processed_Data t4
                                                                                           WHERE  t4.client_id = t2.client_id
                                                                                                  AND t4.eor_employee_id = t2.eor_employee_id
                                                                                                  AND t4.work_state = t2.work_state
                                                                                                  AND COALESCE(t4.city, '') = COALESCE(t2.city, '')
                                                                                                  AND t4.is_deleted = 0)
          WHERE     t1.is_processed = 0
                    AND t1.is_deleted = 0
          ORDER     BY
            t1.eor_employee_id;

          SET @V_Week_number = (SELECT MIN(processed_week_number)
                                FROM   #tmp_emp_weekly_work_details);
          SET @V_Count = (SELECT COUNT(DISTINCT eoremployeeid)
                          FROM   #tmp_emp_weekly_work_details);

          -- Iterate each employee and Apply Sick time Rules
          WHILE (@V_Count > 0)
            BEGIN
                SET @V_Count = @V_Count - 1;
                SET @V_Days = (SELECT COUNT(*)
                               FROM   #tmp_emp_weekly_work_details);

                SELECT workedhours,
                       partialhours,
                       accrual_rate,
                       accrual_min_hours,
                       totalsicktimeavailable,
                       prevyearsicktimeavailable,
                       clientmax_accrual_per_year,
                       max_accrual_per_year,
                       rule_id,
                       eoremployeeid,
                       clientid,
                       workstate,
                       city
                INTO   #tmp_sick_time_details
                FROM   (SELECT empDetail.totalworkedhours
                               + empDetail.workedhours AS workedhours,
                               empDetail.partialhours,
                               sick.accrual_rate,
                               sick.accrual_min_hours,
                               empDetail.totalsicktimeavailable,
                               empDetail.prevyearsicktimeavailable,
                               empDetail.clientmax_accrual_per_year,
                               sick.max_accrual_per_year,
                               sick.rule_id,
                               empDetail.eoremployeeid,
                               empDetail.clientid,
                               empDetail.workstate,
                               sick.city
                        FROM   CapsPay.Sick_Time_Accrual_Rule sick
                        JOIN   #tmp_emp_weekly_work_details empDetail ON empDetail.workstate = sick.state
                        WHERE  empDetail.workstate = sick.state
                               AND empDetail.city = sick.city
                               AND sick.is_deleted = 0
                               AND sick.is_active = 1
                               AND sick.effective_date <= GETDATE()
                        UNION ALL
                        SELECT empDetail.totalworkedhours
                               + empDetail.workedhours AS workedhours,
                               empDetail.partialhours,
                               sick.accrual_rate,
                               sick.accrual_min_hours,
                               empDetail.totalsicktimeavailable,
                               empDetail.prevyearsicktimeavailable,
                               empDetail.clientmax_accrual_per_year,
                               sick.max_accrual_per_year,
                               sick.rule_id,
                               empDetail.eoremployeeid,
                               empDetail.clientid,
                               empDetail.workstate,
                               sick.city
                        FROM   CapsPay.Sick_Time_Accrual_Rule sick
                        JOIN   #tmp_emp_weekly_work_details empDetail ON empDetail.workstate = sick.state
                        WHERE  empDetail.workstate = sick.state
                               AND sick.city = ''
                               AND sick.is_deleted = 0
                               AND sick.is_active = 1
                               AND empDetail.employeeaccrualid IS NULL
                               AND ISNULL(empDetail.city, '') != ''
                               AND sick.effective_date <= GETDATE()) AS sickData;

                SELECT (FLOOR((SUM(t1.workedhours) * MAX(t1.accrual_rate)) / MAX(t1.accrual_min_hours))) AS Calculated_Sick_Time,
                       MAX(t1.totalsicktimeavailable)
                       + MAX(t1.prevyearsicktimeavailable) AS Current_Total,
                       IIF(t1.clientmax_accrual_per_year > 0, t1.clientmax_accrual_per_year, t1.max_accrual_per_year) AS max_accrual_per_year,
                       t1.rule_id,
                       t1.eoremployeeid,
                       SUM(t1.workedhours) AS workedhours,
                       t1.clientid,
                       t1.workstate,
                       t1.city
                INTO   #tmp_variables
                FROM   #tmp_sick_time_details t1
                GROUP  BY
                  t1.eoremployeeid,
                  t1.clientid,
                  t1.clientmax_accrual_per_year,
                  t1.rule_id,
                  t1.max_accrual_per_year,
                  t1.workstate,
                  t1.city;

                SELECT DISTINCT
                       rule_id,
                       city,
                       currenttotal,
                       totalsicktimetaken,
                       totalworkedhours,
                       workedhours,
                       partialhours,
                       totalsicktimeavailable,
                       iseligible,
                       eoremployeeid,
                       employeeaccrualid,
                       lastworkeddate,
                       lastpaiddate,
                       employeeworkdays,
                       workstate,
                       prevyearsicktimeavailable,
                       clientid
                INTO   #tmp_sick_details
                FROM   (SELECT    DISTINCT
                                  sick.rule_id,
                                  sick.city,
                                  empDetail.totalsicktimeavailable
                                  + empDetail.prevyearsicktimeavailable AS currentTotal,--Check for maximum accruals per year
                                  CASE
                                    WHEN empDetail.rehiredate IS NOT NULL
                                         AND (sick.is_carry_on_rehire = 0
                                               OR @V_Days >= sick.rehired_days) THEN
                                      0
                                    ELSE
                                      (empDetail.totalsicktimetaken
                                       + empDetail.sicktimeappliedhours)
                                  END AS totalSickTimeTaken,
                                  CASE
                                    WHEN (sick.is_carry_on_rehire = 1
                                          AND DATEDIFF(DAY, pData.last_worked_date, empDetail.firstworkeddate) > sick.rehired_days) THEN
                                      empDetail.workedhours
                                    ELSE
                                      tmp.workedhours
                                  END AS totalWorkedHours,
                                  CASE
                                    WHEN (sick.is_carry_on_rehire = 1
                                          AND DATEDIFF(DAY, pData.last_worked_date, empDetail.firstworkeddate) > sick.rehired_days) THEN
                                      empDetail.workedhours
                                    ELSE
                                      (empDetail.workedhours
                                       + empDetail.partialhours)
                                  END AS workedHours,
                                  CASE
                                    WHEN tmp.current_total > tmp.max_accrual_per_year THEN
                                      0
                                    WHEN (sick.is_carry_on_rehire = 1
                                          AND DATEDIFF(DAY, pData.last_worked_date, empDetail.firstworkeddate) > sick.rehired_days) THEN
                                      CAST(empDetail.workedhours AS DECIMAL(10, 2)) - CAST(((FLOOR(empDetail.workedhours * sick.accrual_rate / sick.accrual_min_hours)) * sick.accrual_min_hours) AS
                                                                                           DECIMAL(10, 2))
                                    ELSE
                                      CAST(tmp.workedhours AS DECIMAL(10, 2)) - CAST((tmp.calculated_sick_time * sick.accrual_min_hours) AS DECIMAL(10, 2))
                                  END AS partialHours,
                                  CASE
                                    WHEN (sick.is_carry_on_rehire = 1
                                          AND DATEDIFF(DAY, pData.last_worked_date, empDetail.firstworkeddate) > sick.rehired_days) THEN
                                      FLOOR(empDetail.workedhours * sick.accrual_rate / sick.accrual_min_hours)
                                    WHEN tmp.current_total > tmp.max_accrual_per_year THEN
                                      tmp.max_accrual_per_year - empDetail.prevyearsicktimeavailable
                                    WHEN sick.max_accrual_per_year < (empDetail.totalsicktimeavailable
                                                                      + tmp.calculated_sick_time) THEN
                                      sick.max_accrual_per_year
                                    ELSE
                                      tmp.calculated_sick_time
                                  END AS totalSickTimeAvailable,
                                  CASE
                                    WHEN ((sick.is_carry_on_rehire = 1
                                           AND DATEDIFF(DAY, pData.last_worked_date, empDetail.firstworkeddate) > sick.rehired_days)
                                          AND ((empDetail.employeeworkdays - pData.num_worked_days) < sick.employee_min_work_days)
                                           OR ((empDetail.workedhours
                                                + empDetail.totalworkedhours) < sick.employee_min_work_hours)) THEN
                                      0
                                    WHEN empDetail.employeeworkdays >= sick.employee_min_work_days
                                         AND empDetail.employeeworkdays >= sick.wait_period_days
                                         AND (empDetail.workedhours
                                              + empDetail.totalworkedhours) >= sick.employee_min_work_hours
                                         AND (tmp.max_accrual_per_year - empDetail.prevyearsicktimeavailable) > 0 THEN
                                      1
                                    ELSE
                                      0
                                  END AS isEligible,
                                  empDetail.eoremployeeid,
                                  pData.employee_accrual_id AS employeeaccrualid,
                                  empDetail.lastworkeddate,
                                  empDetail.lastpaiddate,
                                  empDetail.employeeworkdays,
                                  empDetail.workstate,
                                  CASE
                                    WHEN (sick.is_carry_on_rehire = 1
                                          AND DATEDIFF(DAY, pData.last_worked_date, empDetail.firstworkeddate) > sick.rehired_days) THEN
                                      0
                                    ELSE
                                      empDetail.prevyearsicktimeavailable
                                  END AS prevyearsicktimeavailable,
                                  empDetail.clientid
                        FROM      CapsPay.Sick_Time_Accrual_Rule sick
                        JOIN      #tmp_emp_weekly_work_details empDetail ON empDetail.workstate = sick.state
                        LEFT JOIN CapsPay.Sick_Time_Accrual_Processed_Data pData ON pData.rule_id = sick.rule_id
                                                                                    AND empDetail.eoremployeeid = pData.eor_employee_id
                                                                                    AND empDetail.clientid = pData.client_id
                                                                                    AND pData.is_deleted = 0
                        JOIN      #tmp_variables tmp ON tmp.eoremployeeid = empDetail.eoremployeeid
                                                        AND tmp.rule_id = sick.rule_id
                                                        AND tmp.clientid = empDetail.clientid
                        WHERE     (empDetail.workstate = sick.state
                                   AND (empDetail.city = sick.city))
                                  AND sick.is_deleted = 0
                                  AND sick.is_active = 1
                                  AND sick.effective_date <= GETDATE()
                                  AND (sick.city IS NULL
                                        OR sick.city = '')
                        UNION ALL
                        SELECT    DISTINCT
                                  sick.rule_id,
                                  sick.city,
                                  empDetail.totalsicktimeavailable
                                  + empDetail.prevyearsicktimeavailable AS currentTotal,--Check for maximum accruals per year
                                  CASE
                                    WHEN empDetail.rehiredate IS NOT NULL
                                         AND (sick.is_carry_on_rehire = 0
                                               OR @V_Days >= sick.rehired_days) THEN
                                      0
                                    ELSE
                                      (empDetail.totalsicktimetaken
                                       + empDetail.sicktimeappliedhours)
                                  END AS totalSickTimeTaken,
                                  CASE
                                    WHEN (sick.is_carry_on_rehire = 1
                                          AND DATEDIFF(DAY, pData.last_worked_date, empDetail.firstworkeddate) > sick.rehired_days) THEN
                                      empDetail.workedhours
                                    ELSE
                                      tmp.workedhours
                                  END AS totalWorkedHours,
                                  CASE
                                    WHEN (sick.is_carry_on_rehire = 1
                                          AND DATEDIFF(DAY, pData.last_worked_date, empDetail.firstworkeddate) > sick.rehired_days) THEN
                                      empDetail.workedhours
                                    ELSE
                                      (empDetail.workedhours
                                       + empDetail.partialhours)
                                  END AS workedHours,
                                  CASE
                                    WHEN tmp.current_total > tmp.max_accrual_per_year THEN
                                      0
                                    WHEN (sick.is_carry_on_rehire = 1
                                          AND DATEDIFF(DAY, pData.last_worked_date, empDetail.firstworkeddate) > sick.rehired_days) THEN
                                      CAST(empDetail.workedhours AS DECIMAL(10, 2)) - CAST(((FLOOR(empDetail.workedhours * sick.accrual_rate / sick.accrual_min_hours)) * sick.accrual_min_hours) AS
                                                                                           DECIMAL(10, 2))
                                    ELSE
                                      CAST(tmp.workedhours AS DECIMAL(10, 2)) - CAST((tmp.calculated_sick_time * sick.accrual_min_hours) AS DECIMAL(10, 2))
                                  END AS partialHours,
                                  CASE
                                    WHEN (sick.is_carry_on_rehire = 1
                                          AND DATEDIFF(DAY, pData.last_worked_date, empDetail.firstworkeddate) > sick.rehired_days) THEN
                                      FLOOR(empDetail.workedhours * sick.accrual_rate / sick.accrual_min_hours)
                                    WHEN tmp.current_total > tmp.max_accrual_per_year THEN
                                      tmp.max_accrual_per_year - empDetail.prevyearsicktimeavailable
                                    WHEN sick.max_accrual_per_year < (empDetail.totalsicktimeavailable
                                                                      + tmp.calculated_sick_time) THEN
                                      sick.max_accrual_per_year
                                    ELSE
                                      tmp.calculated_sick_time
                                  END AS totalSickTimeAvailable,
                                  CASE
                                    WHEN ((sick.is_carry_on_rehire = 1
                                           AND DATEDIFF(DAY, pData.last_worked_date, empDetail.firstworkeddate) > sick.rehired_days)
                                          AND ((empDetail.employeeworkdays - pData.num_worked_days) < sick.employee_min_work_days)
                                           OR ((empDetail.totalworkedhours
                                                + empDetail.workedhours) < sick.employee_min_work_hours)) THEN
                                      0
                                    WHEN empDetail.employeeworkdays >= sick.employee_min_work_days
                                         AND empDetail.employeeworkdays >= sick.wait_period_days
                                         AND (empDetail.workedhours
                                              + empDetail.totalworkedhours) >= sick.employee_min_work_hours
                                         AND (tmp.max_accrual_per_year - empDetail.prevyearsicktimeavailable) > 0 THEN
                                      1
                                    ELSE
                                      0
                                  END AS isEligible,
                                  empDetail.eoremployeeid,
                                  pData.employee_accrual_id AS employeeaccrualid,
                                  empDetail.lastworkeddate,
                                  empDetail.lastpaiddate,
                                  empDetail.employeeworkdays,
                                  empDetail.workstate,
                                  CASE
                                    WHEN (sick.is_carry_on_rehire = 1
                                          AND DATEDIFF(DAY, pData.last_worked_date, empDetail.firstworkeddate) > sick.rehired_days) THEN
                                      0
                                    ELSE
                                      empDetail.prevyearsicktimeavailable
                                  END AS prevyearsicktimeavailable,
                                  empDetail.clientid
                        FROM      CapsPay.Sick_Time_Accrual_Rule sick
                        JOIN      #tmp_emp_weekly_work_details empDetail ON empDetail.workstate = sick.state
                        LEFT JOIN CapsPay.Sick_Time_Accrual_Processed_Data pData ON pData.rule_id = sick.rule_id
                                                                                    AND empDetail.eoremployeeid = pData.eor_employee_id
                                                                                    AND empDetail.clientid = pData.client_id
                                                                                    AND pData.is_deleted = 0
                        JOIN      #tmp_variables tmp ON tmp.eoremployeeid = empDetail.eoremployeeid
                                                        AND tmp.rule_id = sick.rule_id
                                                        AND tmp.clientid = empDetail.clientid
                        WHERE     empDetail.workstate = sick.state
                                  AND sick.city = ''
                                  AND ISNULL(empDetail.city, '') != ''
                                  AND sick.is_deleted = 0
                                  AND empDetail.employeeaccrualid IS NULL
                                  AND sick.is_active = 1
                                  AND sick.effective_date <= GETDATE()) AS sickdata1;

                SELECT rule_id,
                       city,
                       SUM(currenttotal) AS currentTotal,
                       SUM(totalsicktimetaken) AS totalSickTimeTaken,
                       SUM(totalworkedhours) AS totalWorkedHours,
                       SUM(workedhours) AS workedHours,
                       MAX(partialhours) AS partialHours,
                       MAX(totalsicktimeavailable) AS totalSickTimeAvailable,
                       iseligible,
                       eoremployeeid,
                       employeeaccrualid,
                       MAX(lastworkeddate) AS lastworkeddate,
                       MAX(lastpaiddate) AS lastpaiddate,
                       SUM(employeeworkdays) AS employeeworkdays,
                       workstate,
                       MAX(prevyearsicktimeavailable) AS prevyearsicktimeavailable,
                       clientid
                INTO   #tmp_emp_sick_rule
                FROM   #tmp_sick_details
                GROUP  BY
                  eoremployeeid,
                  clientid,
                  rule_id,
                  workstate,
                  city,
                  iseligible,
                  employeeaccrualid;

                -- Update Existing Processed Data 
                UPDATE procData
                SET    total_worked_hours = calcData.totalworkedhours,
                       total_sick_time_availble = calcData.totalsicktimeavailable,
                       total_sick_time_taken = calcData.totalsicktimetaken,
                       last_worked_date = calcData.lastworkeddate,
                       last_paid_date = calcData.lastpaiddate,
                       num_worked_days = calcData.employeeworkdays,
                       last_run_date = GETDATE(),
                       is_eligible = calcData.iseligible,
                       partial_hours = calcData.partialhours,
                       rule_id = calcData.rule_id,
                       Processed_Week_Number = @V_Week_number,
                       tmp_id = 1
                FROM   CapsPay.Sick_Time_Accrual_Processed_Data procData
                       JOIN #tmp_emp_sick_rule calcData ON procData.employee_accrual_id = calcData.employeeaccrualid
                                                           AND calcData.employeeaccrualid IS NOT NULL
                WHERE  procData.is_deleted = 0;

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
                SELECT clientid,
                       eoremployeeid,
                       workstate,
                       city,
                       totalworkedhours,
                       totalsicktimeavailable,
                       totalsicktimetaken,
                       lastworkeddate,
                       lastpaiddate,
                       NULL,
                       GETDATE(),
                       employeeworkdays,
                       iseligible,
                       prevyearsicktimeavailable,
                       partialhours,
                       rule_id,
                       @V_Week_number,
                       1
                FROM   #tmp_emp_sick_rule sickRule
                WHERE  sickRule.employeeaccrualid IS NULL;

                SET @V_Row_Count = @V_Row_Count + @@ROWCOUNT;

                IF OBJECT_ID('tempdb..#tmp_emp_sick_rule') IS NOT NULL
                  DROP TABLE #tmp_emp_sick_rule;

                IF OBJECT_ID('tempdb..#tmp_variables') IS NOT NULL
                  DROP TABLE #tmp_variables;

                IF OBJECT_ID('tempdb..#tmp_sick_time_details') IS NOT NULL
                  DROP TABLE #tmp_sick_time_details;

                IF OBJECT_ID('tempdb..#tmp_sick_details') IS NOT NULL
                  DROP TABLE #tmp_sick_details;
            END;

          IF @V_Row_Count > 0
            BEGIN
                -- Make Weekly data as processed
                UPDATE CapsPay.Sick_Time_Accrual_Caps_Weekly_Data
                SET    is_processed = 1
                WHERE  is_processed = 0
                       AND is_deleted = 0;

                -- Make TC as processed
                UPDATE tch
                SET    tch.Is_Sick_Time_Processed = 1
                FROM   CapsPay.Tc_Timecard_Header tch
                       JOIN #tmp_tch_id ptc ON ptc.timecard_header_id = tch.timecard_header_id
                WHERE  tch.is_deleted = 0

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
                       rehire_date,
                       last_run_date,
                       num_worked_days,
                       is_eligible,
                       prev_year_sick_time_available,
                       partial_hours,
                       rule_id,
                       @V_Week_number
                FROM   CapsPay.Sick_Time_Accrual_Processed_Data
                WHERE  last_run_date = FORMAT(GETDATE(), 'yyyy-MM-dd')
                       AND is_deleted = 0
                       AND ISNULL(tmp_id, 0) = 1;

                UPDATE CapsPay.Sick_Time_Accrual_Processed_Data
                SET    tmp_id = NULL
                WHERE  tmp_id = 1
                       AND is_deleted = 0
            END;
      END TRY

      BEGIN CATCH
          ROLLBACK;

          THROW;
      END CATCH
  END; 
