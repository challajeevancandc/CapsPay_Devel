SET ANSI_NULLS ON;

GO

SET QUOTED_IDENTIFIER ON;

GO

-- =============================================
-- Author:		Arundhathi
-- Create date: 18/09/2017
-- Description:	Calculates Sick time hours.
-- =============================================
CREATE PROCEDURE [CapsPay].[usp_sick_time_process] @P_Invoice_Group_Id BIGINT
AS
    SET NOCOUNT ON

  BEGIN
      DECLARE @V_Database_Name VARCHAR(100);

      SET @V_Database_Name = (SELECT DB_NAME())

      --SELECT @V_Database_Name
      EXECUTE [CapsPay].[usp_get_sick_time_data_for_weekly_processing]
        @P_Invoice_Group_Id

      DECLARE @V_Count INT;
      DECLARE @V_Days INT;
      DECLARE @V_Row_Count INT = 0

      -- Get Employee Weekly Work Details
      SELECT    DISTINCT
                t1.client_id clientId,
                t1.eor_employee_id AS eorEmployeeId,
                t1.work_state AS workState,
                t1.city AS city,
                t1.worked_hours AS workedHours,
                t1.sick_time_applied_hours AS sickTimeAppliedHours,
                t1.last_worked_date AS lastWorkedDate,
                t1.first_worked_date AS firstWorkedDate,
                t1.last_paid_date AS lastPaidDate,
                t1.hire_date AS hireDate,
                t1.rehire_date AS rehireDate,
                t1.client_employee_count AS clientEmployeeCount,
                t1.employee_work_days AS employeeWorkDays,
                t2.employee_accrual_id employeeAccrualId,
                t2.last_worked_date AS previousWorkedDate,
                COALESCE(t2.total_worked_hours, 0) AS totalWorkedHours,
                COALESCE(t2.total_sick_time_availble, 0) AS totalSickTimeAvailable,
                COALESCE(t2.total_sick_time_taken, 0) AS totalSickTimeTaken,
                COALESCE(t2.prev_year_sick_time_available, 0) AS prevYearSickTimeAvailable,
                COALESCE(t2.partial_hours, 0) AS partialHours,
                COALESCE(t4.max_accrual_per_year, t3.max_accrual_per_year, 0) AS clientmax_accrual_per_year,
                ROW_NUMBER()
                  OVER (
                    ORDER BY t1.eor_employee_id, t1.client_id) AS rowNumber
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
                                                               AND COALESCE(t1.city, '') = COALESCE(t2.city, '')
                                                               AND t2.last_run_date = (SELECT MAX(t4.last_run_date)
                                                                                       FROM   CapsPay.Sick_Time_Accrual_Processed_Data t4
                                                                                       WHERE  t4.client_id = t2.client_id
                                                                                              AND t4.eor_employee_id = t2.eor_employee_id
                                                                                              AND t4.work_state = t2.work_state
                                                                                              AND COALESCE(t4.city, '') = COALESCE(t2.city, ''))
      WHERE     t1.is_processed = 0
                AND t1.is_deleted = 0
      ORDER     BY
        t1.eor_employee_id;

      SET @V_Count = (SELECT COUNT(DISTINCT eoremployeeid)
                      FROM   #tmp_emp_weekly_work_details)

      -- Iterate each employee and Apply Sick time Rules
      WHILE (@V_Count > 0)
        BEGIN
            SET @V_Days = (SELECT COUNT(*)
                           FROM   #tmp_emp_weekly_work_details)

            SELECT FLOOR(((empDetail.workedhours
                           + empDetail.partialhours) * sick.accrual_rate) / sick.accrual_min_hours) AS Calculated_Sick_Time,
                   empDetail.totalsicktimeavailable
                   + empDetail.prevyearsicktimeavailable AS Current_Total,
                   CASE
                     WHEN empDetail.clientmax_accrual_per_year > 0 THEN
                       empDetail.clientmax_accrual_per_year
                     ELSE
                       sick.max_accrual_per_year
                   END AS max_accrual_per_year,
                   sick.rule_id,
                   empDetail.eoremployeeid,
                   empDetail.workedhours
                   + empDetail.partialhours AS workedHours,
                   empDetail.clientid
            INTO   #tmp_variables
            FROM   CapsPay.Sick_Time_Accrual_Rule sick
            JOIN   #tmp_emp_weekly_work_details empDetail ON empDetail.workstate = sick.state
            WHERE  (empDetail.workstate = sick.state
                    AND (sick.city = ''
                          OR empDetail.city = sick.city))
                   AND sick.is_deleted = 0
                   AND sick.is_active = 1
                   AND sick.effective_date <= GETDATE();

            -- Carry On Rehire flag should cause the system to look at the Rehired Months field. 
            -- IF the employee does not work for that client again within the Rehired Days period, all sick time balances should be reset to 0 -- Rehire days 
            DECLARE @V_Available_Hours BIT = 0

            SET @V_Available_Hours = (SELECT CASE
                                               WHEN COUNT(DISTINCT rhire.eor_employee_id) > 0 THEN
                                                 1
                                               ELSE
                                                 0
                                             END
                                      FROM   #tmp_emp_weekly_work_details wrkDtls
                                      JOIN   #tmp_variables tmp ON tmp.eoremployeeid = wrkDtls.eoremployeeid
                                                                   AND tmp.clientid = wrkDtls.clientid --ADD clientId
                                      JOIN   CapsPay.Sick_Time_Accrual_Rule sickRule ON sickRule.rule_id = tmp.rule_id
                                                                                        AND sickRule.is_deleted = 0
                                                                                        AND sickRule.is_active = 1
                                      JOIN   CapsPay.Eo_Eor_Employee_Client_Rehire rhire ON rhire.client_id = wrkDtls.clientid
                                                                                            AND rhire.eor_employee_id = wrkDtls.eoremployeeid
                                                                                            AND rhire.is_deleted = 0
                                      WHERE  FORMAT(DATEADD(DAY, sickRule.rehired_days, rhire.rehire_date), 'yyyy-MM-dd') <= wrkDtls.firstworkeddate
                                             AND sickRule.is_carry_on_rehire = 1)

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
                        WHEN empDetail.rehiredate IS NOT NULL
                             AND (sick.is_carry_on_rehire = 0
                                   OR @V_Days >= sick.rehired_days) THEN
                          0
                        ELSE
                          empDetail.totalworkedhours
                          + empDetail.workedhours
                      END AS totalWorkedHours,
                      (empDetail.workedhours
                       + empDetail.partialhours) AS workedHours,
                      CASE
                        WHEN tmp.current_total > tmp.max_accrual_per_year THEN
                          0
                        ELSE
                          tmp.workedhours - (tmp.calculated_sick_time * sick.accrual_min_hours)
                      END AS partialHours,
                      CASE
                        WHEN tmp.current_total > tmp.max_accrual_per_year THEN
                          tmp.max_accrual_per_year - empDetail.prevyearsicktimeavailable
                        WHEN empDetail.rehiredate IS NOT NULL
                             AND (sick.is_carry_on_rehire = 0
                                   OR @V_Days >= sick.rehired_days) THEN
                          0
                        WHEN @V_Available_Hours = 1 THEN
                          tmp.calculated_sick_time
                        ELSE
                          empDetail.totalsicktimeavailable
                          + tmp.calculated_sick_time
                      END AS totalSickTimeAvailable,
                      CASE
                        WHEN empDetail.employeeworkdays >= sick.employee_min_work_days
                             AND empDetail.workedhours >= sick.employee_min_work_hours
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
                        WHEN @V_Available_Hours = 1 THEN
                          0
                        ELSE
                          empDetail.prevyearsicktimeavailable
                      END AS prevyearsicktimeavailable,
                      empDetail.clientid
            INTO      #tmp_emp_sick_rule
            FROM      CapsPay.Sick_Time_Accrual_Rule sick
            JOIN      #tmp_emp_weekly_work_details empDetail ON empDetail.workstate = sick.state
            LEFT JOIN CapsPay.Sick_Time_Accrual_Processed_Data pData ON pData.rule_id = sick.rule_id
                                                                        AND empDetail.eoremployeeid = pData.eor_employee_id
            JOIN      #tmp_variables tmp ON tmp.eoremployeeid = empDetail.eoremployeeid
                                            AND tmp.rule_id = sick.rule_id
            WHERE     (empDetail.workstate = sick.state
                       AND (sick.city = ''
                             OR empDetail.city = sick.city))
                      AND sick.is_deleted = 0
                      AND sick.is_active = 1
                      AND sick.effective_date <= GETDATE();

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
                   rule_id = calcData.rule_id
            FROM   CapsPay.Sick_Time_Accrual_Processed_Data procData
                   JOIN #tmp_emp_sick_rule calcData ON procData.employee_accrual_id = calcData.employeeaccrualid
                                                       AND calcData.employeeaccrualid IS NOT NULL

            SET @V_Row_Count = @V_Row_Count + @@ROWCOUNT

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
                         rule_id)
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
                   rule_id
            FROM   #tmp_emp_sick_rule sickRule
            WHERE  sickRule.employeeaccrualid IS NULL

            SET @V_Row_Count = @V_Row_Count + @@ROWCOUNT

            IF OBJECT_ID('tempdb..#tmp_emp_sick_rule') IS NOT NULL
              DROP TABLE #tmp_emp_sick_rule

            IF OBJECT_ID('tempdb..#tmp_variables') IS NOT NULL
              DROP TABLE #tmp_variables

            SET @V_Count = @V_Count - 1
        END

      IF @V_Row_Count > 0
        BEGIN
            -- Make Weekly data as processed
            UPDATE CapsPay.Sick_Time_Accrual_Caps_Weekly_Data
            SET    is_processed = 1
            WHERE  is_processed = 0
                   AND is_deleted = 0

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
                         rule_id)
            SELECT client_id,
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
                   rule_id
            FROM   CapsPay.Sick_Time_Accrual_Processed_Data
            WHERE  last_run_date = FORMAT(GETDATE(), 'yyyy-MM-dd')
                   AND is_deleted = 0
        END
  END; 
