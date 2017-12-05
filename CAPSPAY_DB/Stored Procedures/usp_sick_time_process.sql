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
      INSERT INTO CapsPay.Sick_Params_Temp
                  (invoice_groups,
                   rerun_start_date,
                   rerun_end_date,
                   run_on)
      VALUES      ( @P_Invoice_Group_Ids,-- Invoice_Groups - nvarchar(max)
                    @P_Rerun_Start_Date,-- Rerun_Start_Date - nvarchar(100)
                    @P_Rerun_End_Date,-- Rerun_End_Date - nvarchar(100)
                    GETDATE() -- Run_On - datetime
      )

      BEGIN TRANSACTION

      BEGIN TRY
          IF OBJECT_ID('tempdb..#tmp_emp_weekly_work_details') IS NOT NULL
            DROP TABLE #tmp_emp_weekly_work_details;

          IF OBJECT_ID('tempdb..#tmp_tch_id') IS NOT NULL
            DROP TABLE #tmp_tch_id;

          IF OBJECT_ID('tempdb..#tmp_int_data') IS NOT NULL
            DROP TABLE #tmp_int_data;

          IF OBJECT_ID('tempdb..#tmp_sick_data') IS NOT NULL
            DROP TABLE #tmp_sick_data;

          CREATE TABLE #tmp_tch_id
            (
               timecard_header_id     BIGINT,
               invoice_group_id       BIGINT,
               is_sick_time_processed BIT
            )

          DECLARE @V_Day_Number INT = 0;

          SET @V_Day_Number = DATEPART(DAYOFYEAR, GETDATE())

          -- Load weekly data
          EXECUTE [CapsPay].[usp_get_sick_time_data_for_weekly_processing]
            @P_Invoice_Group_Ids,
            @P_Rerun_Start_Date,
            @P_Rerun_End_Date;

          DECLARE @V_Row_Count INT = 0;
          DECLARE @V_Week_number INT = 0;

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
                    t1.worked_hours AS workedHours,
                    t1.total_worked_hours AS empTotalWorkedHrs,
                    t1.sick_time_applied_hours AS sickTimeAppliedHours,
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
                    t1.employee_work_days AS currentWorkDays,
                    ROW_NUMBER()
                      OVER (
                        ORDER BY t1.eor_employee_id, t1.client_id ) AS rowNumber
          INTO      #tmp_int_data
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
                                FROM   #tmp_int_data);

          SELECT eoremployeeid,
                 clientid,
                 workstate,
                 city,
                 MAX(totalsicktimetaken) AS totalSickTimeTaken,
                 SUM(workedhours) AS workedHours,
                 SUM(emptotalworkedhrs) AS empTotalWorkedHrs,
                 SUM(sicktimeappliedhours) AS sickTimeAppliedHours,
                 MAX(employeeworkdays) AS employeeWorkDays,
                 MAX(totalworkedhours) AS totalWorkedHours,
                 MAX(totalsicktimeavailable) AS totalSickTimeAvailable,
                 MAX(prevyearsicktimeavailable) AS prevYearSickTimeAvailable,
                 SUM(currentworkdays) AS currentWorkDays,
                 MAX(rownumber) AS rowNumber
          INTO   #tmp_sick_data
          FROM   #tmp_int_data
          GROUP  BY
            eoremployeeid,
            clientid,
            workstate,
            city

          SELECT t1.clientid,
                 t1.eoremployeeid,
                 t1.workstate,
                 t1.city,
                 t2.workedhours,
                 t2.emptotalworkedhrs,
                 t2.sicktimeappliedhours,
                 t1.lastworkeddate,
                 t1.firstworkeddate,
                 t1.lastpaiddate,
                 t1.hiredate,
                 t1.rehiredate,
                 t1.clientemployeecount,
                 t2.employeeworkdays,
                 t1.employeeaccrualid,
                 t1.previousworkeddate,
                 t2.totalworkedhours,
                 t2.totalsicktimeavailable,
                 t2.totalsicktimetaken,
                 t2.prevyearsicktimeavailable,
                 t1.partialhours,
                 t1.clientmax_accrual_per_year,
                 t1.processed_week_number,
                 t2.currentworkdays,
                 t1.rownumber
          INTO   #tmp_emp_weekly_work_details
          FROM   #tmp_int_data t1
          JOIN   #tmp_sick_data t2 ON t2.rownumber = t1.rownumber
                                      AND t2.eoremployeeid = t1.eoremployeeid
                                      AND t2.clientid = t1.clientid
                                      AND t2.workstate = t1.workstate
                                      AND t2.city = t1.city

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
                 city,
                 emptotalworkedhrs,
                 currentworkdays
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
                         sick.city,
                         empDetail.emptotalworkedhrs AS empTotalWorkedHrs,
                         empDetail.currentworkdays AS currentWorkDays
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
                         sick.city,
                         empDetail.emptotalworkedhrs AS empTotalWorkedHrs,
                         empDetail.currentworkdays AS currentWorkDays
                  FROM   CapsPay.Sick_Time_Accrual_Rule sick
                  JOIN   #tmp_emp_weekly_work_details empDetail ON empDetail.workstate = sick.state
                  WHERE  empDetail.workstate = sick.state
                         AND sick.city = ''
                         AND sick.is_deleted = 0
                         AND sick.is_active = 1
                         AND empDetail.employeeaccrualid IS NULL
                         AND ISNULL(empDetail.city, '') != ''
                         AND sick.effective_date <= GETDATE()) AS sickData;

          SELECT CASE
                   WHEN SUM(t1.workedhours) >= MAX(t1.accrual_min_hours) THEN
                     (SUM(t1.workedhours) / MAX(t1.accrual_min_hours)) * MAX(t1.accrual_rate)
                   ELSE
                     0
                 END AS Calculated_Sick_Time,
                 MAX(t1.totalsicktimeavailable)
                 + MAX(t1.prevyearsicktimeavailable) AS Current_Total,
                 IIF(t1.clientmax_accrual_per_year > 0, t1.clientmax_accrual_per_year, t1.max_accrual_per_year) AS max_accrual_per_year,
                 t1.rule_id,
                 t1.eoremployeeid,
                 SUM(t1.workedhours) AS workedhours,
                 t1.clientid,
                 t1.workstate,
                 t1.city,
                 SUM(t1.emptotalworkedhrs) AS empTotalWorkedHrs,
                 MAX(t1.currentworkdays) AS currentWorkDays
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
                 workedhours,
                 eoremployeeid,
                 employeeaccrualid,
                 lastworkeddate,
                 lastpaiddate,
                 employeeworkdays,
                 workstate,
                 prevyearsicktimeavailable,
                 clientid,
                 firstworkeddate,
                 prevworkeddate,
                 emptotalworkedhrs,
                 currentsicktimetaken,
                 prevhours
          INTO   #tmp_sick_details
          FROM   (SELECT    DISTINCT
                            sick.rule_id,
                            sick.city,
                            empDetail.totalsicktimeavailable
                            + empDetail.prevyearsicktimeavailable AS currentTotal,--Check for maximum accruals per year
                            (empDetail.totalsicktimetaken
                             + empDetail.sicktimeappliedhours) AS totalSickTimeTaken,
                            empDetail.workedhours AS workedHours,
                            empDetail.eoremployeeid,
                            pData.employee_accrual_id AS employeeaccrualid,
                            empDetail.lastworkeddate,
                            empDetail.lastpaiddate,
                            empDetail.employeeworkdays,
                            empDetail.workstate,
                            ISNULL(pData.last_worked_date, empDetail.lastworkeddate) AS prevWorkedDate,
                            empDetail.prevyearsicktimeavailable,
                            empDetail.clientid,
                            empDetail.firstworkeddate AS firstWorkedDate,
                            empDetail.emptotalworkedhrs AS empTotalWorkedHrs,
                            empDetail.totalworkedhours AS prevHours,
                            empDetail.sicktimeappliedhours AS currentSickTimeTaken
                  FROM      CapsPay.Sick_Time_Accrual_Rule sick
                  JOIN      #tmp_emp_weekly_work_details empDetail ON empDetail.workstate = sick.state
                  LEFT JOIN CapsPay.Sick_Time_Accrual_Processed_Data pData ON pData.rule_id = sick.rule_id
                                                                              AND empDetail.eoremployeeid = pData.eor_employee_id
                                                                              AND empDetail.clientid = pData.client_id
                                                                              AND pData.is_deleted = 0
                  WHERE     (empDetail.workstate = sick.state
                             AND (empDetail.city = sick.city))
                            AND sick.is_deleted = 0
                            AND sick.is_active = 1
                            AND sick.effective_date <= GETDATE()
                  UNION ALL
                  SELECT    DISTINCT
                            sick.rule_id,
                            sick.city,
                            empDetail.totalsicktimeavailable
                            + empDetail.prevyearsicktimeavailable AS currentTotal,--Check for maximum accruals per year
                            (empDetail.totalsicktimetaken
                             + empDetail.sicktimeappliedhours) AS totalSickTimeTaken,
                            empDetail.workedhours AS workedHours,
                            empDetail.eoremployeeid,
                            pData.employee_accrual_id AS employeeaccrualid,
                            empDetail.lastworkeddate,
                            empDetail.lastpaiddate,
                            empDetail.employeeworkdays,
                            empDetail.workstate,
                            ISNULL(pData.last_worked_date, empDetail.lastworkeddate) AS prevWorkedDate,
                            empDetail.prevyearsicktimeavailable,
                            empDetail.clientid,
                            empDetail.firstworkeddate AS firstWorkedDate,
                            empDetail.emptotalworkedhrs AS empTotalWorkedHrs,
                            empDetail.totalworkedhours AS prevHours,
                            empDetail.sicktimeappliedhours AS currentSickTimeTaken
                  FROM      CapsPay.Sick_Time_Accrual_Rule sick
                  JOIN      #tmp_emp_weekly_work_details empDetail ON empDetail.workstate = sick.state
                                                                      AND (empDetail.city = sick.city
                                                                            OR sick.city = '')
                  LEFT JOIN CapsPay.Sick_Time_Accrual_Processed_Data pData ON pData.rule_id = sick.rule_id
                                                                              AND empDetail.eoremployeeid = pData.eor_employee_id
                                                                              AND empDetail.clientid = pData.client_id
                                                                              AND pData.is_deleted = 0
                  WHERE     empDetail.workstate = sick.state
                            AND sick.is_deleted = 0
                            AND empDetail.employeeaccrualid IS NULL
                            AND sick.is_active = 1
                            AND sick.effective_date <= GETDATE()) AS sickdata1;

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
                 MAX(tmp.max_accrual_per_year) AS max_accrual_per_year,
                 MAX(tmp.current_total) AS currentTotal,
                 MAX(sick.employeeaccrualid) AS employeeaccrualid,
                 MAX(ISNULL(sick.prevyearsicktimeavailable, 0)) AS prevyearsicktimeavailable,
                 MIN(sick.firstworkeddate) AS firstWorkedDate,
                 MIN(sick.prevworkeddate) AS prevWorkedDate,
                 SUM(sick.emptotalworkedhrs) AS empTotalWorkedHrs,
                 MAX(tmp.currentworkdays) AS currentWorkDays,
                 MAX(sick.currentsicktimetaken) AS currentSickTimeTaken,
                 MAX(sick.prevhours) AS prevHours
          INTO   #tmp_aagrt
          FROM   #tmp_sick_details sick
          JOIN   #tmp_variables tmp ON tmp.eoremployeeid = sick.eoremployeeid
                                       AND tmp.rule_id = sick.rule_id
                                       AND tmp.clientid = sick.clientid
          GROUP  BY
            sick.eoremployeeid,
            sick.clientid,
            sick.rule_id,
            sick.workstate,
            sick.city

          SELECT aggr.employeeaccrualid,
                 eoremployeeid,
                 clientid,
                 aggr.rule_id,
                 workstate,
                 aggr.city,
                 CASE
                   WHEN (rle.is_carry_on_rehire = 1
                         AND DATEDIFF(DAY, aggr.prevworkeddate, lastworkeddate) > rle.rehired_days) THEN
                     CAST(aggr.emptotalworkedhrs AS DECIMAL(10, 2))
                   ELSE
                     totalworkedhours
                 END AS totalworkedhours,
                 CASE
                   WHEN (rle.is_carry_on_rehire = 1
                         AND DATEDIFF(DAY, aggr.prevworkeddate, lastworkeddate) > rle.rehired_days) THEN
                     IIF(aggr.emptotalworkedhrs >= accrual_min_hours, (aggr.emptotalworkedhrs / accrual_min_hours) * accrual_rate, 0)
                   WHEN aggr.calculated_sick_time
                        + aggr.prevyearsicktimeavailable >= aggr.max_accrual_per_year THEN
                     aggr.max_accrual_per_year
                   ELSE
                     aggr.calculated_sick_time
                 END AS totalsicktimeavailable,
                 CASE
                   WHEN (rle.is_carry_on_rehire = 1
                         AND DATEDIFF(DAY, aggr.prevworkeddate, lastworkeddate) > rle.rehired_days) THEN
                     currentworkdays
                   ELSE
                     employeeworkdays
                 END AS employeeworkdays,
                 lastworkeddate,
                 lastpaiddate,
                 CASE
                   WHEN (rle.is_carry_on_rehire = 1
                         AND DATEDIFF(DAY, aggr.prevworkeddate, lastworkeddate) > rle.rehired_days) THEN
                     currentsicktimetaken
                   ELSE
                     totalsicktimetaken
                 END AS totalsicktimetaken,
                 rle.max_accrual_per_year,
                 currenttotal,
                 CASE
                   WHEN (rle.is_carry_on_rehire = 1
                         AND DATEDIFF(DAY, aggr.prevworkeddate, lastworkeddate) > rle.rehired_days) THEN
                     0
                   ELSE
                     aggr.prevyearsicktimeavailable
                 END AS prevyearsicktimeavailable,
                 CASE
                   WHEN totalworkedhours + prevhours < rle.employee_min_work_hours -- min work hours
                         OR aggr.employeeworkdays < rle.employee_min_work_days -- min work Days
                         OR DATEDIFF(DAY, firstworkeddate, GETDATE()) < rle.wait_period_days --Wait period
                         OR ((rle.is_carry_on_rehire = 1)
                             AND DATEDIFF(DAY, aggr.prevworkeddate, lastworkeddate) > rle.rehired_days) THEN -- Rehire days
                     0
                   ELSE
                     1
                 END AS isEligible,
                 aggr.totalworkedhours % rle.accrual_min_hours AS partialHours,
                 CASE
                   WHEN (rle.is_carry_on_rehire = 1
                         AND DATEDIFF(DAY, aggr.prevworkeddate, lastworkeddate) > rle.rehired_days) THEN
                     1
                   ELSE
                     0
                 END AS isRehire
          INTO   #tmp_final_data
          FROM   #tmp_aagrt aggr
          JOIN   CapsPay.Sick_Time_Accrual_Rule rle ON rle.rule_id = aggr.rule_id
                                                       AND rle.is_deleted = 0

          -- Update Existing Processed Data 
          UPDATE procData
          SET    total_worked_hours = IIF(calcData.isrehire = 1, calcData.totalworkedhours, procData.total_worked_hours
                                                                                            + calcData.totalworkedhours),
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
                 JOIN #tmp_final_data calcData ON procData.employee_accrual_id = calcData.employeeaccrualid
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
          FROM   #tmp_final_data sickRule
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

          IF OBJECT_ID('tempdb..#tmp_aagrt') IS NOT NULL
            DROP TABLE #tmp_aagrt;

          IF OBJECT_ID('tempdb..#tmp_final_data') IS NOT NULL
            DROP TABLE #tmp_final_data;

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

          ---- Year End Process
          --IF @V_Day_Number = 1
          --  BEGIN
          --      UPDATE CapsPay.Sick_Time_Accrual_Processed_Data
          --      SET    last_run_date = GETDATE(),
          --             last_worked_date = GETDATE() - 1,
          --             prev_year_sick_time_available = IIF(t2.is_balance_carry_over = 1
          --                                                 AND t2.balance_carry_over_cap > 0, (CASE
          --                                                                                       WHEN (t1.total_sick_time_availble
          --                                                                                             + t1.prev_year_sick_time_available - t1.total_sick_time_taken) >= t2.max_accrual_per_year THEN
          --                                                                                         IIF(t2.max_accrual_per_year >= t2.balance_carry_over_cap, t2.balance_carry_over_cap,
          --                                                                                         t2.max_accrual_per_year)
          --                                                                                       WHEN (t1.total_sick_time_availble
          --                                                                                             + t1.prev_year_sick_time_available - t1.total_sick_time_taken) >= t2.balance_carry_over_cap THEN
          --                                                                                         t2.balance_carry_over_cap
          --                                                                                       ELSE
          --                                                                                         (t1.total_sick_time_availble
          --                                                                                          + t1.prev_year_sick_time_available - t1.total_sick_time_taken)
          --                                                                                     END), 0),
          --             total_worked_hours = 0,
          --             total_sick_time_availble = 0,
          --             total_sick_time_taken = 0
          --      FROM   CapsPay.Sick_Time_Accrual_Processed_Data t1
          --             INNER JOIN CapsPay.Sick_Time_Accrual_Rule t2 ON t1.rule_id = t2.rule_id
          --                                                             AND YEAR(t1.last_run_date) = YEAR(GETDATE())
          --                                                             AND t1.last_run_date != CONVERT(DATE, GETDATE(), 110);
          --      INSERT INTO CapsPay.Sick_Time_Accrual_Processed_History_Data
          --                  (client_id,
          --                   eor_employee_id,
          --                   work_state,
          --                   city,
          --                   total_worked_hours,
          --                   total_sick_time_availble,
          --                   total_sick_time_taken,
          --                   last_worked_date,
          --                   last_paid_date,
          --                   rehire_date,
          --                   last_run_date,
          --                   num_worked_days,
          --                   is_eligible,
          --                   prev_year_sick_time_available,
          --                   partial_hours,
          --                   rule_id)
          --      SELECT client_id,
          --             eor_employee_id,
          --             work_state,
          --             city,
          --             total_worked_hours,
          --             total_sick_time_availble,
          --             total_sick_time_taken,
          --             last_worked_date,
          --             last_paid_date,
          --             rehire_date,
          --             last_run_date,
          --             num_worked_days,
          --             is_eligible,
          --             prev_year_sick_time_available,
          --             partial_hours,
          --             rule_id
          --      FROM   CapsPay.Sick_Time_Accrual_Processed_Data
          --      WHERE  last_run_date = CONVERT(DATE, GETDATE(), 110)
          --  END
          COMMIT;
      END TRY

      BEGIN CATCH
          IF @@TRANCOUNT > 0
            ROLLBACK;

          THROW;
      END CATCH
  END; 
