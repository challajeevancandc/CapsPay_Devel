SET ANSI_NULLS ON

GO

SET QUOTED_IDENTIFIER ON

GO

CREATE PROCEDURE [CapsPay].[usp_sick_time_process] @P_Invoice_Group_Ids VARCHAR(MAX),
                                                   @P_Rerun_Start_Date  VARCHAR(100),
                                                   @P_Rerun_End_Date    VARCHAR(100),
                                                   @P_SSN               VARCHAR(20)
AS
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

<<<<<<< HEAD
<<<<<<< HEAD
  BEGIN
      --Audit
      INSERT INTO CapsPay.Sick_Time_Audit
                  (invoice_groups,
                   rerun_start_date,
                   rerun_end_date,
                   run_on)
      VALUES      ( @P_Invoice_Group_Ids,-- Invoice_Groups - nvarchar(max)
                    @P_Rerun_Start_Date,-- Rerun_Start_Date - nvarchar(100)
                    @P_Rerun_End_Date,-- Rerun_End_Date - nvarchar(100)
                    GETDATE() -- Run_On - datetime
      );

<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
||||||| parent of c4ef3c3c65... re #3714 Added Transaction 
=======
      BEGIN TRANSACTION

>>>>>>> c4ef3c3c65... re #3714 Added Transaction 
      BEGIN TRY
          BEGIN TRAN sick;

          IF OBJECT_ID('tempdb..#tmp_emp_weekly_work_details') IS NOT NULL
            DROP TABLE #tmp_emp_weekly_work_details;

          IF OBJECT_ID('tempdb..#tmp_tch_id') IS NOT NULL
            DROP TABLE #tmp_tch_id;

          IF OBJECT_ID('tempdb..#tmp_paysheet') IS NOT NULL
            DROP TABLE #tmp_paysheet;

          IF OBJECT_ID('tempdb..#tmpyear') IS NOT NULL
            DROP TABLE #tmpyear;

          IF OBJECT_ID('tempdb..#tmp_int_data') IS NOT NULL
            DROP TABLE #tmp_int_data;

          IF OBJECT_ID('tempdb..#tmp_sick_data') IS NOT NULL
            DROP TABLE #tmp_sick_data;

          IF OBJECT_ID('tempdb..#tmp_invg_id') IS NOT NULL
            DROP TABLE #tmp_invg_id;

          IF OBJECT_ID('tempdb..#tmp_processed_data') IS NOT NULL
            DROP TABLE #tmp_processed_data;

          IF OBJECT_ID('tempdb..#tmp_history_data') IS NOT NULL
            DROP TABLE #tmp_history_data;

          IF OBJECT_ID('tempdb..#tmp_old_data') IS NOT NULL
            DROP TABLE #tmp_old_data;

          IF OBJECT_ID('tempdb..#tmp_weekly_final_data') IS NOT NULL
            DROP TABLE #tmp_weekly_final_data;

          IF ISNULL(@P_Invoice_Group_Ids, '0') = '0'
              OR @P_Invoice_Group_Ids = ''
            SET @P_Invoice_Group_Ids = NULL;

          DECLARE @Sql NVARCHAR(MAX);
          DECLARE @P_Start_Date DATETIME;
          DECLARE @P_End_Date DATETIME;
          DECLARE @P_Last_Run_Date DATETIME;
          DECLARE @V_Prev_Data BIT;
          DECLARE @V_Cur_Data BIT;

          SET @P_Last_Run_Date = (SELECT MAX(last_run_date)
                                  FROM   CapsPay.Sick_Time_Accrual_Processed_Data
                                  WHERE  is_deleted = 0);

          IF @P_Rerun_Start_Date IS NOT NULL
             AND @P_Rerun_Start_Date != '0'
             AND @P_Rerun_Start_Date != ''
            SET @P_Start_Date = CONVERT(DATE, @P_Rerun_Start_Date);

          IF @P_Rerun_End_Date IS NOT NULL
             AND @P_Rerun_End_Date != '0'
             AND @P_Rerun_End_Date != ''
            SET @P_End_Date = CONVERT(DATE, @P_Rerun_End_Date);

          SET @P_SSN=IIF((@P_SSN = ''
                           OR @P_SSN = ' '), NULL, @P_SSN);

      /*below if condition is for rerunning invoice groups and date range, required*/
          --IF (@P_Invoice_Group_Ids IS NULL
          --    AND @P_Start_Date IS NOT NULL
          --    AND @P_End_Date IS NULL)
          --    OR (format(@P_End_Date, 'yyyy-MM-dd') < format(@P_Last_Run_Date, 'yyyy-MM-dd'))
          --  RETURN
          CREATE TABLE #tmp_invg_id
            (
               invoice_group_id BIGINT
            );

          SET @Sql = 'INSERT INTO #tmp_invg_id Select '
                     + REPLACE( @P_Invoice_Group_Ids, ',', ' UNION ALL Select ' );

          EXEC sys.sp_executesql
            @Sql;

          CREATE TABLE #tmp_tch_id
            (
               timecard_header_id     BIGINT,
               invoice_group_id       BIGINT,
               is_sick_time_processed BIT
            );

          DECLARE @V_Day_Number INT = 0;

<<<<<<< HEAD
          SET @V_Day_Number = DATEPART(DAYOFYEAR, GETDATE());

          CREATE TABLE #tmp_paysheet
            (
               pay_sheet_id           BIGINT,
               eor_employee_id        BIGINT,
               pay_date               DATE,
               invoice_group_id       BIGINT,
               client_id              BIGINT,
               eor_id                 TINYINT,
               is_sick_time_processed BIT
            );

          INSERT INTO #tmp_paysheet
          SELECT     DISTINCT
                     ps.pay_sheet_id,
                     ps.eor_employee_id,
                     ps.pay_date,
                     ps.invoice_group_id,
                     invg.client_id,
                     invg.eor_id,
                     0 AS is_sick_time_processed
          FROM       CapsPay.Ps_Pay_Sheet ps
          INNER JOIN CapsPay.Pr_Invoice_Group invg ON invg.invoice_group_id = ps.invoice_group_id
                                                      AND invg.is_deleted = 0
          WHERE      (@P_Invoice_Group_Ids IS NULL
                      AND ((@P_Start_Date IS NULL
                            AND (ps.pay_date BETWEEN FORMAT(GETDATE() - 7, 'yyyy-MM-dd') AND FORMAT(GETDATE(), 'yyyy-MM-dd')))
                            OR (@P_Start_Date IS NOT NULL
                                AND (ps.pay_date BETWEEN FORMAT(@P_Start_Date, 'yyyy-MM-dd') AND FORMAT(@P_End_Date, 'yyyy-MM-dd')))))
                     AND ps.is_deleted = 0
                     AND invg.is_sent_to_accounting = 1
                     AND (@P_SSN IS NULL
                           OR ps.ssn = @P_SSN)
          UNION ALL
          SELECT     DISTINCT
                     ps.pay_sheet_id,
                     ps.eor_employee_id,
                     ps.pay_date,
                     ps.invoice_group_id,
                     invg.client_id,
                     invg.eor_id,
                     0 AS is_sick_time_processed
          FROM       CapsPay.Ps_Pay_Sheet ps
          INNER JOIN CapsPay.Pr_Invoice_Group invg ON invg.invoice_group_id = ps.invoice_group_id
                                                      AND invg.is_deleted = 0
          WHERE      ps.invoice_group_id IN (SELECT *
                                             FROM   #tmp_invg_id)
                     AND ps.is_deleted = 0
                     AND invg.is_sent_to_accounting = 1
                     AND (@P_SSN IS NULL
                           OR ps.ssn = @P_SSN)

          SELECT sph.client_id,
                 sph.eor_employee_id,
                 sph.rule_id,
                 MAX(sph.last_worked_date) AS Last_Worked_Date
          INTO   #tmp_hist
          FROM   CapsPay.Sick_Time_Accrual_Processed_History_Data sph
          WHERE  sph.is_deleted = 0
||||||| parent of ad6f4147d7... re #3711 Implemented Client Sick time Rule Changes for Eligibility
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
                        ORDER BY t1.eor_employee_id, t1.client_id ) AS rowNumber
          INTO      #tmp_int_data
          FROM      CapsPay.Sick_Time_Accrual_Caps_Weekly_Data t1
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

<<<<<<< HEAD
<<<<<<< HEAD
          SELECT    DISTINCT
                    empDetail.totalworkedhours
                    + empDetail.workedhours AS workedhours,
                    empDetail.partialhours,
                    ISNULL(clsick.accrual_rate, sick.accrual_rate) AS accrual_rate,
                    ISNULL(clsick.accrual_min_hours, sick.accrual_min_hours) AS accrual_min_hours,
                    empDetail.totalsicktimeavailable,
                    empDetail.prevyearsicktimeavailable,
                    COALESCE(empSick.max_accrual_per_year, clsick.max_accrual_per_year, sick.max_accrual_per_year) AS max_accrual_per_year,
                    sick.rule_id,
                    empDetail.eoremployeeid,
                    empDetail.clientid,
                    empDetail.workstate,
                    sick.city,
                    empDetail.emptotalworkedhrs AS empTotalWorkedHrs,
                    empDetail.currentworkdays AS currentWorkDays,
                    ISNULL(clsick.is_carry_on_rehire, sick.is_carry_on_rehire) AS is_carry_on_rehire,
                    ISNULL(clsick.rehired_days, sick.rehired_days) AS rehired_days,
                    ISNULL(clsick.employee_min_work_hours, sick.employee_min_work_hours) AS employee_min_work_hours,
                    ISNULL(clsick.employee_min_work_days, sick.employee_min_work_days) AS employee_min_work_days,
                    ISNULL(clsick.wait_period_days, sick.wait_period_days) AS wait_period_days,
                    COALESCE(empSick.front_load_hours, clsick.front_load_all_employees, 0) AS Front_Load_Hours
          INTO      #tmp_sick_time_details
          FROM      CapsPay.Sick_Time_Accrual_Rule sick
          JOIN      #tmp_emp_weekly_work_details empDetail ON empDetail.workstate = sick.state
          LEFT JOIN CapsPay.Client_Sick_Time_Accrual_Rule clsick ON clsick.client_id = empDetail.clientid
                                                                    AND clsick.sick_time_rule_id = sick.rule_id
                                                                    AND clsick.is_active = 1
          LEFT JOIN CapsPay.Client_Employee_Sick_Time_Accrual empSick ON empSick.eor_employee_id = empDetail.eoremployeeid
                                                                         AND empSick.client_id = empDetail.clientid
                                                                         AND sick.rule_id = empSick.sick_time_rule_id
                                                                         AND empSick.is_apply_sick_time = 1
          WHERE     empDetail.workstate = sick.state
                    AND empDetail.city = sick.city
                    AND sick.is_deleted = 0
                    AND sick.is_active = 1
                    AND sick.effective_date <= GETDATE()

          SELECT CASE
                   WHEN SUM(t1.workedhours) >= MAX(t1.accrual_min_hours) THEN
                     (SUM(t1.workedhours) / MAX(t1.accrual_min_hours)) * MAX(t1.accrual_rate)
                   ELSE
                     0
                 END AS Calculated_Sick_Time,
                 MAX(t1.totalsicktimeavailable)
                 + MAX(t1.prevyearsicktimeavailable) AS Current_Total,
                 t1.max_accrual_per_year AS max_accrual_per_year,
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
            t1.rule_id,
            t1.max_accrual_per_year,
            t1.workstate,
            t1.city;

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
          INTO      #tmp_sick_details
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
=======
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
                        ORDER BY t1.eor_employee_id, t1.client_id ) AS rowNumber
          INTO      #tmp_int_data
          FROM      CapsPay.Sick_Time_Accrual_Caps_Weekly_Data t1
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

          SELECT    DISTINCT
                    empDetail.totalworkedhours
                    + empDetail.workedhours AS workedhours,
                    empDetail.partialhours,
                    ISNULL(clsick.accrual_rate, sick.accrual_rate) AS accrual_rate,
                    ISNULL(clsick.accrual_min_hours, sick.accrual_min_hours) AS accrual_min_hours,
                    empDetail.totalsicktimeavailable,
                    empDetail.prevyearsicktimeavailable,
                    COALESCE(empSick.max_accrual_per_year, clsick.max_accrual_per_year, sick.max_accrual_per_year) AS max_accrual_per_year,
                    sick.rule_id,
                    empDetail.eoremployeeid,
                    empDetail.clientid,
                    empDetail.workstate,
                    sick.city,
                    empDetail.emptotalworkedhrs AS empTotalWorkedHrs,
                    empDetail.currentworkdays AS currentWorkDays,
                    ISNULL(clsick.is_carry_on_rehire, sick.is_carry_on_rehire) AS is_carry_on_rehire,
                    ISNULL(clsick.rehired_days, sick.rehired_days) AS rehired_days,
                    ISNULL(clsick.employee_min_work_hours, sick.employee_min_work_hours) AS employee_min_work_hours,
                    ISNULL(clsick.employee_min_work_days, sick.employee_min_work_days) AS employee_min_work_days,
                    ISNULL(clsick.wait_period_days, sick.wait_period_days) AS wait_period_days,
                    COALESCE(empSick.front_load_hours, clsick.front_load_all_employees, 0) AS Front_Load_Hours
          INTO      #tmp_sick_time_details
          FROM      CapsPay.Sick_Time_Accrual_Rule sick
          JOIN      #tmp_emp_weekly_work_details empDetail ON empDetail.workstate = sick.state
          LEFT JOIN CapsPay.Client_Sick_Time_Accrual_Rule clsick ON clsick.client_id = empDetail.clientid
                                                                    AND clsick.sick_time_rule_id = sick.rule_id
                                                                    AND clsick.is_active = 1
                                                                    AND clsick.is_deleted = 0
          LEFT JOIN CapsPay.Client_Employee_Sick_Time_Accrual empSick ON empSick.eor_employee_id = empDetail.eoremployeeid
                                                                         AND empSick.client_id = empDetail.clientid
                                                                         AND sick.rule_id = empSick.sick_time_rule_id
                                                                         AND empSick.is_apply_sick_time = 1
                                                                         AND empSick.is_deleted = 0
          WHERE     empDetail.workstate = sick.state
                    AND empDetail.city = sick.city
                    AND sick.is_deleted = 0
                    AND sick.is_active = 1
                    AND sick.effective_date <= GETDATE()
||||||| parent of f278e1efd5... re #3711 Changed For 3484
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
          INTO   #tmp_sick_time_details
          FROM   CapsPay.Sick_Time_Accrual_Rule sick
          JOIN   #tmp_emp_weekly_work_details empDetail ON empDetail.workstate = sick.state
          WHERE  empDetail.workstate = sick.state
                 AND empDetail.city = sick.city
                 AND sick.is_deleted = 0
                 AND sick.is_active = 1
                 AND sick.effective_date <= GETDATE()
=======
          SELECT    DISTINCT
                    empDetail.totalworkedhours
                    + empDetail.workedhours AS workedhours,
                    empDetail.partialhours,
                    ISNULL(clsick.accrual_rate, sick.accrual_rate) AS accrual_rate,
                    ISNULL(clsick.accrual_min_hours, sick.accrual_min_hours) AS accrual_min_hours,
                    empDetail.totalsicktimeavailable,
                    empDetail.prevyearsicktimeavailable,
                    COALESCE(empSick.max_accrual_per_year, clsick.max_accrual_per_year, sick.max_accrual_per_year) AS max_accrual_per_year,
                    sick.rule_id,
                    empDetail.eoremployeeid,
                    empDetail.clientid,
                    empDetail.workstate,
                    sick.city,
                    empDetail.emptotalworkedhrs AS empTotalWorkedHrs,
                    empDetail.currentworkdays AS currentWorkDays,
                    ISNULL(clsick.is_carry_on_rehire, sick.is_carry_on_rehire) AS is_carry_on_rehire,
                    ISNULL(clsick.rehired_days, sick.rehired_days) AS rehired_days,
                    ISNULL(clsick.employee_min_work_hours, sick.employee_min_work_hours) AS employee_min_work_hours,
                    ISNULL(clsick.employee_min_work_days, sick.employee_min_work_days) AS employee_min_work_days,
                    ISNULL(clsick.wait_period_days, sick.wait_period_days) AS wait_period_days,
                    COALESCE(empSick.front_load_hours, clsick.front_load_all_employees, 0) AS Front_Load_Hours
          INTO      #tmp_sick_time_details
          FROM      CapsPay.Sick_Time_Accrual_Rule sick
          JOIN      #tmp_emp_weekly_work_details empDetail ON empDetail.workstate = sick.state
          LEFT JOIN CapsPay.Client_Sick_Time_Accrual_Rule clsick ON clsick.client_id = empDetail.clientid
                                                                    AND clsick.sick_time_rule_id = sick.rule_id
                                                                    AND clsick.is_active = 1
                                                                    AND clsick.is_deleted = 0
          LEFT JOIN CapsPay.Client_Employee_Sick_Time_Accrual empSick ON empSick.eor_employee_id = empDetail.eoremployeeid
                                                                         AND empSick.client_id = empDetail.clientid
                                                                         AND sick.rule_id = empSick.sick_time_rule_id
                                                                         AND empSick.is_apply_sick_time = 1
                                                                         AND empSick.is_deleted = 0
          WHERE     empDetail.workstate = sick.state
                    AND empDetail.city = sick.city
                    AND sick.is_deleted = 0
                    AND sick.is_active = 1
                    AND sick.effective_date <= GETDATE()
>>>>>>> f278e1efd5... re #3711 Changed For 3484
||||||| parent of 24ca4bde4a... re #3711 Changed For 3484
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
          INTO   #tmp_sick_time_details
          FROM   CapsPay.Sick_Time_Accrual_Rule sick
          JOIN   #tmp_emp_weekly_work_details empDetail ON empDetail.workstate = sick.state
          WHERE  empDetail.workstate = sick.state
                 AND empDetail.city = sick.city
                 AND sick.is_deleted = 0
                 AND sick.is_active = 1
                 AND sick.effective_date <= GETDATE()
=======
          SELECT    DISTINCT
                    empDetail.totalworkedhours
                    + empDetail.workedhours AS workedhours,
                    empDetail.partialhours,
                    ISNULL(clsick.accrual_rate, sick.accrual_rate) AS accrual_rate,
                    ISNULL(clsick.accrual_min_hours, sick.accrual_min_hours) AS accrual_min_hours,
                    empDetail.totalsicktimeavailable,
                    empDetail.prevyearsicktimeavailable,
                    COALESCE(empSick.max_accrual_per_year, clsick.max_accrual_per_year, sick.max_accrual_per_year) AS max_accrual_per_year,
                    sick.rule_id,
                    empDetail.eoremployeeid,
                    empDetail.clientid,
                    empDetail.workstate,
                    sick.city,
                    empDetail.emptotalworkedhrs AS empTotalWorkedHrs,
                    empDetail.currentworkdays AS currentWorkDays,
                    ISNULL(clsick.is_carry_on_rehire, sick.is_carry_on_rehire) AS is_carry_on_rehire,
                    ISNULL(clsick.rehired_days, sick.rehired_days) AS rehired_days,
                    ISNULL(clsick.employee_min_work_hours, sick.employee_min_work_hours) AS employee_min_work_hours,
                    ISNULL(clsick.employee_min_work_days, sick.employee_min_work_days) AS employee_min_work_days,
                    ISNULL(clsick.wait_period_days, sick.wait_period_days) AS wait_period_days,
                    COALESCE(empSick.front_load_hours, clsick.front_load_all_employees, 0) AS Front_Load_Hours
          INTO      #tmp_sick_time_details
          FROM      CapsPay.Sick_Time_Accrual_Rule sick
          JOIN      #tmp_emp_weekly_work_details empDetail ON empDetail.workstate = sick.state
          LEFT JOIN CapsPay.Client_Sick_Time_Accrual_Rule clsick ON clsick.client_id = empDetail.clientid
                                                                    AND clsick.sick_time_rule_id = sick.rule_id
                                                                    AND clsick.is_active = 1
                                                                    AND clsick.is_deleted = 0
          LEFT JOIN CapsPay.Client_Employee_Sick_Time_Accrual empSick ON empSick.eor_employee_id = empDetail.eoremployeeid
                                                                         AND empSick.client_id = empDetail.clientid
                                                                         AND sick.rule_id = empSick.sick_time_rule_id
                                                                         AND empSick.is_apply_sick_time = 1
                                                                         AND empSick.is_deleted = 0
          WHERE     empDetail.workstate = sick.state
                    AND empDetail.city = sick.city
                    AND sick.is_deleted = 0
                    AND sick.is_active = 1
                    AND sick.effective_date <= GETDATE()
>>>>>>> 24ca4bde4a... re #3711 Changed For 3484

          SELECT CASE
                   WHEN SUM(t1.workedhours) >= MAX(t1.accrual_min_hours) THEN
                     (SUM(t1.workedhours) / MAX(t1.accrual_min_hours)) * MAX(t1.accrual_rate)
                   ELSE
                     0
                 END AS Calculated_Sick_Time,
                 MAX(t1.totalsicktimeavailable)
                 + MAX(t1.prevyearsicktimeavailable) AS Current_Total,
                 t1.max_accrual_per_year AS max_accrual_per_year,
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
            t1.rule_id,
            t1.max_accrual_per_year,
            t1.workstate,
            t1.city;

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
          INTO      #tmp_sick_details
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
>>>>>>> ad6f4147d7... re #3711 Implemented Client Sick time Rule Changes for Eligibility
          GROUP  BY
<<<<<<< HEAD
            sph.client_id,
            sph.eor_employee_id,
            sph.rule_id;

          SELECT *
          INTO   #tmp_prev_hours
          FROM   (SELECT sp.client_id,
                         sp.rule_id,
                         ps.eor_employee_id,
                         sp.total_worked_hours
                  FROM   CapsPay.Sick_Time_Accrual_Processed_Data sp
                  JOIN   #tmp_paysheet ps ON ps.eor_employee_id = sp.eor_employee_id
                                             AND ps.client_id = sp.client_id
                  WHERE  sp.total_worked_hours != 0
                  UNION ALL
                  SELECT sp.client_id,
                         a.rule_id,
                         a.eor_employee_id,
                         sp.total_worked_hours
                  FROM   CapsPay.Sick_Time_Accrual_Caps_Weekly_Data sp
                  JOIN   (SELECT spw.client_id,
                                 spw.eor_employee_id,
                                 sr.rule_id,
                                 MAX(spw.accrual_data_id) AS Accrual_Data_Id
                          FROM   CapsPay.Sick_Time_Accrual_Caps_Weekly_Data spw
                          JOIN   #tmp_paysheet ps ON ps.client_id = spw.client_id
                                                     AND ps.eor_employee_id = spw.eor_employee_id
                          JOIN   CapsPay.Sick_Time_Accrual_Rule sr ON sr.state = spw.work_state
                                                                      AND sr.city = spw.city
                          JOIN   CapsPay.Sick_Time_Accrual_Processed_Data spa ON spa.eor_employee_id = spw.eor_employee_id
                                                                                 AND spa.client_id = spw.client_id
                                                                                 AND spa.rule_id = sr.rule_id
                          WHERE  spa.total_worked_hours = 0
                                 AND spw.total_worked_hours != 0
                          GROUP  BY
                           spw.client_id,
                           spw.eor_employee_id,
                           sr.rule_id) AS a ON a.accrual_data_id = sp.accrual_data_id) AS b;

          SELECT ISNULL(cur.client_id, hist.client_id) AS Client_Id,
                 ISNULL(cur.eor_employee_id, hist.eor_employee_id) AS Eor_Employee_Id,
                 ISNULL(cur.first_start_date, CONVERT(DATE, GETDATE())) AS first_start_date,
                 hist.last_worked_date,
                 cur.rule_id,
                 DATEDIFF(DAY, hist.last_worked_date, ISNULL(cur.first_start_date, CONVERT(DATE, GETDATE()))) AS dg
          INTO   #tmp_for_rehiregapcheck
          FROM   #tmp_hist AS hist
          JOIN   (SELECT     ig.client_id,
                             ps.eor_employee_id,
                             sickRule.rule_id,
                             MIN(tcg.work_start_date) AS first_start_date
                  FROM       CapsPay.Ps_Pay_Sheet ps
                  JOIN       #tmp_paysheet sheet ON ps.pay_sheet_id = sheet.pay_sheet_id
                  JOIN       CapsPay.Pr_Invoice_Group ig ON ig.invoice_group_id = ps.invoice_group_id
                                                            AND ig.is_deleted = 0
                  JOIN       CapsPay.Tc_Timecard_Header tch ON tch.pay_sheet_id = ps.pay_sheet_id
                                                               AND tch.is_deleted = 0
                  JOIN       CapsPay.Tc_Timecard_Gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                              AND tcg.is_deleted = 0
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
                  LEFT JOIN  CapsPay.Sick_Time_Accrual_Rule sickRule ON sickRule.state = tcg.work_state
                                                                        AND sickRule.is_deleted = 0
                                                                        AND (ISNULL(sickRule.city, '') = ISNULL(map.city, '')
                                                                              OR ISNULL(sickRule.city, '') = '')
                                                                        AND sickRule.is_deleted = 0
                                                                        AND sickrule.is_active = 1
                  WHERE      ps.is_deleted = 0
                             AND ig.is_sent_to_accounting = 1
                             AND (@P_SSN IS NULL
                                   OR ps.ssn = @P_SSN)
                  GROUP      BY
                   ig.client_id,
                   ps.eor_employee_id,
                   sickRule.rule_id) cur ON cur.client_id = hist.client_id
                                            AND cur.eor_employee_id = hist.eor_employee_id
                                            AND cur.rule_id = hist.rule_id

          DECLARE @yeprocess BIT = 0;

          SET @yeprocess=CASE
                           WHEN YEAR(@P_Last_Run_Date) + 1 = YEAR(GETDATE()) THEN
                             1
                           ELSE
                             0
                         END

          /*enable above condition for the variable @yeprocess for automated runs in production. And remove default value of the varialble*/
          IF @yeprocess = 1
||||||| parent of ad6f4147d7... re #3711 Implemented Client Sick time Rule Changes for Eligibility
            sick.eoremployeeid,
            sick.clientid,
            sick.rule_id,
            sick.workstate,
            sick.city

          SELECT     aggr.employeeaccrualid,
                     aggr.eoremployeeid,
                     aggr.clientid,
                     aggr.rule_id,
                     aggr.workstate,
                     aggr.city,
                     CASE
                       WHEN (sickRule.is_carry_on_rehire = 1
                             AND DATEDIFF(DAY, aggr.prevworkeddate, aggr.lastworkeddate) > sickRule.rehired_days) THEN
                         CAST(aggr.emptotalworkedhrs AS DECIMAL(10, 2))
                       ELSE
                         totalworkedhours
                     END AS totalworkedhours,
                     CASE
                       WHEN sickRule.front_load_hours > 0 THEN
                         sickRule.front_load_hours
                       WHEN (sickRule.is_carry_on_rehire = 1
                             AND DATEDIFF(DAY, aggr.prevworkeddate, lastworkeddate) > sickRule.rehired_days) THEN
                         IIF(aggr.emptotalworkedhrs >= sickRule.accrual_min_hours, (aggr.emptotalworkedhrs / sickRule.accrual_min_hours) * sickRule.accrual_rate, 0)
                       WHEN aggr.prevyearsicktimeavailable >= aggr.max_accrual_per_year THEN
                         0
                       WHEN aggr.calculated_sick_time
                            + aggr.prevyearsicktimeavailable >= aggr.max_accrual_per_year THEN
                         aggr.max_accrual_per_year
                       ELSE
                         aggr.calculated_sick_time
                     END AS totalsicktimeavailable,
                     CASE
                       WHEN (sickRule.is_carry_on_rehire = 1
                             AND DATEDIFF(DAY, aggr.prevworkeddate, lastworkeddate) > sickRule.rehired_days) THEN
                         aggr.currentworkdays
                       ELSE
                         employeeworkdays
                     END AS employeeworkdays,
                     aggr.lastworkeddate,
                     aggr.lastpaiddate,
                     CASE
                       WHEN (sickRule.is_carry_on_rehire = 1
                             AND DATEDIFF(DAY, aggr.prevworkeddate, lastworkeddate) > sickRule.rehired_days) THEN
                         currentsicktimetaken
                       ELSE
                         totalsicktimetaken
                     END AS totalsicktimetaken,
                     aggr.max_accrual_per_year,
                     currenttotal,
                     CASE
                       WHEN (sickRule.is_carry_on_rehire = 1
                             AND DATEDIFF(DAY, aggr.prevworkeddate, aggr.lastworkeddate) > sickRule.rehired_days) THEN
                         0
                       ELSE
                         aggr.prevyearsicktimeavailable
                     END AS prevyearsicktimeavailable,
                     CASE
                       WHEN totalworkedhours + prevhours < sickRule.employee_min_work_hours -- min work hours
                             OR aggr.employeeworkdays < sickRule.employee_min_work_days -- min work Days
                             OR DATEDIFF(DAY, firstworkeddate, GETDATE()) < sickRule.wait_period_days --Wait period
                             OR ((sickRule.is_carry_on_rehire = 1)
                                 AND DATEDIFF(DAY, aggr.prevworkeddate, lastworkeddate) > sickRule.rehired_days) THEN -- Rehire days
                         0
                       ELSE
                         1
                     END AS isEligible,
                     aggr.totalworkedhours % rle.accrual_min_hours AS partialHours,
                     CASE
                       WHEN (sickRule.is_carry_on_rehire = 1
                             AND DATEDIFF(DAY, aggr.prevworkeddate, lastworkeddate) > sickRule.rehired_days) THEN
                         1
                       ELSE
                         0
                     END AS isRehire
          INTO       #tmp_final_data
          FROM       #tmp_aagrt aggr
          JOIN       CapsPay.Sick_Time_Accrual_Rule rle ON rle.rule_id = aggr.rule_id
                                                           AND rle.is_deleted = 0
          INNER JOIN #tmp_sick_time_details sickRule ON sickRule.clientid = aggr.clientid
                                                        AND sickRule.eoremployeeid = aggr.eoremployeeid
                                                        AND sickRule.workstate = aggr.workstate
                                                        AND sickRule.city = aggr.city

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
=======
            sick.eoremployeeid,
            sick.clientid,
            sick.rule_id,
            sick.workstate,
            sick.city

          SELECT     aggr.employeeaccrualid,
                     aggr.eoremployeeid,
                     aggr.clientid,
                     aggr.rule_id,
                     aggr.workstate,
                     aggr.city,
                     CASE
                       WHEN (sickRule.is_carry_on_rehire = 1
                             AND DATEDIFF(DAY, aggr.prevworkeddate, aggr.lastworkeddate) > sickRule.rehired_days) THEN
                         CAST(aggr.emptotalworkedhrs AS DECIMAL(10, 2))
                       ELSE
                         totalworkedhours
                     END AS totalworkedhours,
                     CASE
                       WHEN sickRule.front_load_hours > 0 THEN
                         sickRule.front_load_hours
                       WHEN (sickRule.is_carry_on_rehire = 1
                             AND DATEDIFF(DAY, aggr.prevworkeddate, lastworkeddate) > sickRule.rehired_days) THEN
                         IIF(aggr.emptotalworkedhrs >= sickRule.accrual_min_hours, (aggr.emptotalworkedhrs / sickRule.accrual_min_hours) * sickRule.accrual_rate, 0)
                       WHEN aggr.prevyearsicktimeavailable >= aggr.max_accrual_per_year THEN
                         0
                       WHEN aggr.calculated_sick_time
                            + aggr.prevyearsicktimeavailable >= aggr.max_accrual_per_year THEN
                         aggr.max_accrual_per_year
                       ELSE
                         aggr.calculated_sick_time
                     END AS totalsicktimeavailable,
                     CASE
                       WHEN (sickRule.is_carry_on_rehire = 1
                             AND DATEDIFF(DAY, aggr.prevworkeddate, lastworkeddate) > sickRule.rehired_days) THEN
                         aggr.currentworkdays
                       ELSE
                         employeeworkdays
                     END AS employeeworkdays,
                     aggr.lastworkeddate,
                     aggr.lastpaiddate,
                     CASE
                       WHEN (sickRule.is_carry_on_rehire = 1
                             AND DATEDIFF(DAY, aggr.prevworkeddate, lastworkeddate) > sickRule.rehired_days) THEN
                         currentsicktimetaken
                       ELSE
                         totalsicktimetaken
                     END AS totalsicktimetaken,
                     aggr.max_accrual_per_year,
                     currenttotal,
                     CASE
                       WHEN (sickRule.is_carry_on_rehire = 1
                             AND DATEDIFF(DAY, aggr.prevworkeddate, aggr.lastworkeddate) > sickRule.rehired_days) THEN
                         0
                       ELSE
                         aggr.prevyearsicktimeavailable
                     END AS prevyearsicktimeavailable,
                     CASE
                       WHEN totalworkedhours + prevhours < sickRule.employee_min_work_hours -- min work hours
                             OR aggr.employeeworkdays < sickRule.employee_min_work_days -- min work Days
                             OR DATEDIFF(DAY, firstworkeddate, GETDATE()) < sickRule.wait_period_days --Wait period
                             OR ((sickRule.is_carry_on_rehire = 1)
                                 AND DATEDIFF(DAY, aggr.prevworkeddate, lastworkeddate) > sickRule.rehired_days) THEN -- Rehire days
                         0
                       ELSE
                         1
                     END AS isEligible,
                     aggr.totalworkedhours % rle.accrual_min_hours AS partialHours,
                     CASE
                       WHEN (sickRule.is_carry_on_rehire = 1
                             AND DATEDIFF(DAY, aggr.prevworkeddate, lastworkeddate) > sickRule.rehired_days) THEN
                         1
                       ELSE
                         0
                     END AS isRehire
          INTO       #tmp_final_data
          FROM       #tmp_aagrt aggr
          JOIN       CapsPay.Sick_Time_Accrual_Rule rle ON rle.rule_id = aggr.rule_id
                                                           AND rle.is_deleted = 0
          INNER JOIN #tmp_sick_time_details sickRule ON sickRule.clientid = aggr.clientid
                                                        AND sickRule.eoremployeeid = aggr.eoremployeeid
                                                        AND sickRule.workstate = aggr.workstate
                                                        AND sickRule.city = aggr.city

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
>>>>>>> ad6f4147d7... re #3711 Implemented Client Sick time Rule Changes for Eligibility
            BEGIN
                UPDATE CapsPay.Sick_Time_Accrual_Processed_Data
                SET    last_run_date = GETDATE(),
                       prev_year_sick_time_available = IIF(t2.is_balance_carry_over = 1
                                                           AND t2.balance_carry_over_cap > 0
                                                           AND ((CASE
                                                                   WHEN pt.dg IS NULL
                                                                        AND YEAR(hist.last_worked_date) = YEAR(GETDATE()) - 1 THEN
                                                                     DATEDIFF(DAY, hist.last_worked_date, CONVERT(DATE, GETDATE()))
                                                                   ELSE
                                                                     ISNULL(pt.dg, t2.rehired_days + 1)
                                                                 END <= t2.rehired_days)
                                                                 OR t2.is_carry_on_rehire = 0), (CASE
                                                                                                   WHEN (t1.total_sick_time_availble
                                                                                                         + t1.prev_year_sick_time_available - t1.total_sick_time_taken) >= t2.max_accrual_per_year
                                                                                                        AND t2.max_accrual_per_year > 0 THEN
                                                                                                     IIF(t2.max_accrual_per_year >= t2.balance_carry_over_cap, t2.balance_carry_over_cap,
                                                                                                     t2.max_accrual_per_year)
                                                                                                   WHEN (t1.total_sick_time_availble
                                                                                                         + t1.prev_year_sick_time_available - t1.total_sick_time_taken) >= t2.balance_carry_over_cap
                                                                                                 THEN
                                                                                                     t2.balance_carry_over_cap
                                                                                                   ELSE
                                                                                                     (t1.total_sick_time_availble
                                                                                                      + t1.prev_year_sick_time_available - t1.total_sick_time_taken)
                                                                                                 END), 0),
                       total_worked_hours = 0,
                       total_sick_time_availble = 0,
                       total_sick_time_taken = 0
                FROM   CapsPay.Sick_Time_Accrual_Processed_Data t1
                       INNER JOIN CapsPay.Sick_Time_Accrual_Rule t2 ON t1.rule_id = t2.rule_id
                                                                       AND t2.is_deleted = 0
                                                                       AND t2.is_active = 1
                       LEFT JOIN #tmp_for_rehiregapcheck AS pt ON pt.eor_employee_id = t1.eor_employee_id
                                                                  AND pt.client_id = t1.client_id
                                                                  AND pt.rule_id = t1.rule_id
                       LEFT JOIN #tmp_hist hist ON hist.client_id = t1.client_id
                                                   AND hist.eor_employee_id = t1.eor_employee_id
                                                   AND t2.is_deleted = 0
                                                   AND t1.is_deleted = 0
                WHERE  EXISTS(SELECT 1
                              FROM   capspay.Eo_Eor_Employee emp
                              JOIN   capspay.Eo_Eor_Employee_Master empm ON emp.eor_employee_master_id = empm.eor_employee_master_id
                                                                            AND empm.is_deleted = 0
                              WHERE  t1.eor_employee_id = emp.eor_employee_id
                                     AND emp.is_deleted = 0
                                     AND (@P_SSN IS NULL
                                           OR empm.ssn = @P_SSN))

                UPDATE sickproc
                SET    sickproc.Is_Eligible = 0
                FROM   CapsPay.Sick_Time_Accrual_Processed_Data AS sickproc
                       JOIN (SELECT DISTINCT
                                    sp.client_id,
                                    sp.eor_employee_id,
                                    sp.rule_id
                             FROM   CapsPay.Sick_Time_Accrual_Processed_Data sp
                             JOIN   CapsPay.Sick_Time_Accrual_Rule sr ON sr.rule_id = sp.rule_id
                                                                         AND sr.is_deleted = 0
                                                                         AND sr.is_active = 1
                             WHERE  NOT EXISTS (SELECT 1
                                                FROM   #tmp_for_rehiregapcheck ps
                                                WHERE  sp.eor_employee_id = ps.eor_employee_id
                                                       AND ps.rule_id = sp.rule_id)
                                    AND DATEDIFF(DAY, sp.last_worked_date, ISNULL(IIF(YEAR(@P_End_Date) = YEAR(GETDATE()), GETDATE(), @P_End_Date), CONVERT(DATE, GETDATE()))) > sr.rehired_days
                                    AND sr.is_carry_on_rehire = 1
                                    AND EXISTS(SELECT 1
                                               FROM   capspay.Eo_Eor_Employee emp
                                               JOIN   capspay.Eo_Eor_Employee_Master empm ON emp.eor_employee_master_id = empm.eor_employee_master_id
                                                                                             AND empm.is_deleted = 0
                                               WHERE  sp.eor_employee_id = emp.eor_employee_id -- TODO : check this Condition compared to Stage
                                                      AND emp.is_deleted = 0
                                                      AND (@P_SSN IS NULL
                                                            OR empm.ssn = @P_SSN))) AS a ON a.client_id = sickproc.client_id
                                                                                            AND a.eor_employee_id = sickproc.eor_employee_id
                                                                                            AND a.rule_id = sickproc.rule_id
                WHERE  sickproc.is_eligible = 1;
            END;

          INSERT INTO #tmp_tch_id
          SELECT DISTINCT
                 tch.timecard_header_id,
                 ps.invoice_group_id,
                 tch.is_sick_time_processed
          FROM   CapsPay.Tc_Timecard_Header tch
          JOIN   #tmp_paysheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                     AND ps.eor_employee_id = tch.eor_employee_id
          WHERE  tch.is_deleted = 0;

          /*
          UPDATE tch
          SET    tch.Is_Sick_Time_Processed = 0
          FROM   CapsPay.Tc_Timecard_Header tch
                 JOIN #tmp_tch_id tchid ON tchid.timecard_header_id = tch.Timecard_Header_Id;*/
          SET @V_Prev_Data = CASE
                               WHEN EXISTS (SELECT 1
                                            FROM   #tmp_tch_id tch
                                            JOIN   CapsPay.Tc_Timecard_Gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                                                    AND tcg.is_deleted = 0
                                            JOIN   CapsPay.Ps_Pay_Sheet ps ON ps.invoice_group_id = tch.invoice_group_id
                                                                              AND ps.is_deleted = 0
                                            WHERE  YEAR(tcg.work_start_date) = YEAR(ISNULL(@P_Start_Date, ps.pay_date)) - 1
                                                   AND YEAR(ISNULL(@P_Start_Date, ps.pay_date)) - 1 >= 2014) THEN
                                 1
                               ELSE
                                 0
                             END;
          SET @V_Cur_Data = CASE
                              WHEN EXISTS (SELECT 1
                                           FROM   #tmp_tch_id tch
                                           JOIN   CapsPay.Tc_Timecard_Gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                                                   AND tcg.is_deleted = 0
                                           JOIN   CapsPay.Ps_Pay_Sheet ps ON ps.invoice_group_id = tch.invoice_group_id
                                                                             AND ps.is_deleted = 0
                                           WHERE  YEAR(tcg.work_start_date) = YEAR(ISNULL(@P_Start_Date, ps.pay_date))) THEN
                                1
                              ELSE
                                0
                            END;

          SELECT MIN(ps.pay_date) AS minpaiddate,
                 MAX(ps.pay_date) AS maxpaiddate
          INTO   #tmp_igpaydates
          FROM   #tmp_paysheet tch
          JOIN   CapsPay.Ps_Pay_Sheet ps ON ps.invoice_group_id = tch.invoice_group_id
                                            AND ps.is_deleted = 0;

          DECLARE @minpaiddate DATE;
          DECLARE @maxpaiddate DATE;

          SELECT @minpaiddate = minpaiddate,
                 @maxpaiddate = maxpaiddate
          FROM   #tmp_igpaydates;

          DECLARE @i INT = 1;

          CREATE TABLE #tmpyear
            (
               curyear   INT,
               preyear   INT,
               iteration INT,
               prev_data BIT
            );

          IF (@V_Prev_Data = 1)
            BEGIN
                WHILE (@i <= CASE
                               WHEN @V_Prev_Data = 1
                                    AND @V_Cur_Data = 1 THEN
                                 2
                               ELSE
                                 1
                             END)
                  BEGIN
                      INSERT #tmpyear
                      SELECT YEAR(ISNULL(@P_Start_Date, @maxpaiddate)),
                             YEAR(ISNULL(@P_Start_Date, @minpaiddate)) - 1,
                             @i,
                             1;

                      -- Load weekly data
                      EXECUTE [CapsPay].[usp_get_sick_time_data_for_weekly_processing]
                        @P_Invoice_Group_Ids,
                        @P_Rerun_Start_Date,
                        @P_Rerun_End_Date;

                      EXECUTE [CapsPay].[usp_sick_time_calculations]
                        @P_Invoice_Group_Ids,
                        @P_Rerun_Start_Date,
                        @P_Rerun_End_Date;

                      TRUNCATE TABLE #tmpyear;

                      SET @i = @i + 1;
                  END;
            END;
          ELSE
            BEGIN
                INSERT #tmpyear
                SELECT YEAR(ISNULL(@P_Start_Date, @maxpaiddate)),
                       YEAR(ISNULL(@P_Start_Date, @minpaiddate)) - 1,
                       2,
                       0; --sending iteration as 2 by default as the data is of current year
                -- Load weekly data
                EXECUTE [CapsPay].[usp_get_sick_time_data_for_weekly_processing]
                  @P_Invoice_Group_Ids,
                  @P_Rerun_Start_Date,
                  @P_Rerun_End_Date;

                EXECUTE [CapsPay].[usp_sick_time_calculations]
                  @P_Invoice_Group_Ids,
                  @P_Rerun_Start_Date,
                  @P_Rerun_End_Date;
            END;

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
          WHERE  tch.is_deleted = 0;

          COMMIT TRAN sick;
      END TRY

      BEGIN CATCH
          IF @@TRANCOUNT > 0
            ROLLBACK TRAN sick;

          THROW;
      END CATCH;
  END; 
||||||| parent of b1a41211d3... re #3711 Fixed Client Sick Time Balance Carry over 
    BEGIN
        --Audit
        INSERT INTO CapsPay.Sick_Time_Audit (   invoice_groups ,
                                                rerun_start_date ,
                                                rerun_end_date ,
                                                run_on
                                            )
        VALUES (   @P_Invoice_Group_Ids , -- Invoice_Groups - nvarchar(max)
                   @P_Rerun_Start_Date ,  -- Rerun_Start_Date - nvarchar(100)
                   @P_Rerun_End_Date ,    -- Rerun_End_Date - nvarchar(100)
                   GETDATE()              -- Run_On - datetime
               );



        BEGIN TRY
            IF OBJECT_ID('tempdb..#tmp_emp_weekly_work_details') IS NOT NULL
                DROP TABLE #tmp_emp_weekly_work_details;

            IF OBJECT_ID('tempdb..#tmp_tch_id') IS NOT NULL
                DROP TABLE #tmp_tch_id;

            IF OBJECT_ID('tempdb..#tmp_paysheet') IS NOT NULL
                DROP TABLE #tmp_paysheet;

            IF OBJECT_ID('tempdb..#tmpyear') IS NOT NULL
                DROP TABLE #tmpyear;

            IF OBJECT_ID('tempdb..#tmp_int_data') IS NOT NULL
                DROP TABLE #tmp_int_data;

            IF OBJECT_ID('tempdb..#tmp_sick_data') IS NOT NULL
                DROP TABLE #tmp_sick_data;

            IF OBJECT_ID('tempdb..#tmp_invg_id') IS NOT NULL
                DROP TABLE #tmp_invg_id;

            IF OBJECT_ID('tempdb..#tmp_processed_data') IS NOT NULL
                DROP TABLE #tmp_processed_data;

            IF OBJECT_ID('tempdb..#tmp_history_data') IS NOT NULL
                DROP TABLE #tmp_history_data;

            IF OBJECT_ID('tempdb..#tmp_old_data') IS NOT NULL
                DROP TABLE #tmp_old_data;

            IF OBJECT_ID('tempdb..#tmp_weekly_final_data') IS NOT NULL
                DROP TABLE #tmp_weekly_final_data;

            IF ISNULL(@P_Invoice_Group_Ids, '0') = '0'
               OR @P_Invoice_Group_Ids = ''
                SET @P_Invoice_Group_Ids = NULL;

            DECLARE @Sql NVARCHAR(MAX);

            DECLARE @P_Start_Date DATETIME;
            DECLARE @P_End_Date DATETIME;
            DECLARE @P_Last_Run_Date DATETIME;
            DECLARE @V_Prev_Data BIT;
            DECLARE @V_Cur_Data BIT;

            SET @P_Last_Run_Date = (   SELECT MAX(Last_Run_Date)
                                       FROM   CapsPay.Sick_Time_Accrual_Processed_Data
                                       WHERE  is_deleted = 0
                                   );

            IF @P_Rerun_Start_Date IS NOT NULL
               AND @P_Rerun_Start_Date != '0'
               AND @P_Rerun_Start_Date != ''
                SET @P_Start_Date = CONVERT(DATE, @P_Rerun_Start_Date);

            IF @P_Rerun_End_Date IS NOT NULL
               AND @P_Rerun_End_Date != '0'
               AND @P_Rerun_End_Date != ''
                SET @P_End_Date = CONVERT(DATE, @P_Rerun_End_Date);

				/*below if condition is for rerunning invoice groups and date range, required*/
            --IF (@P_Invoice_Group_Ids IS NULL
            --    AND @P_Start_Date IS NOT NULL
            --    AND @P_End_Date IS NULL)
            --    OR (format(@P_End_Date, 'yyyy-MM-dd') < format(@P_Last_Run_Date, 'yyyy-MM-dd'))
            --  RETURN

            CREATE TABLE #tmp_invg_id
                (
                    invoice_group_id BIGINT
                );

            SET @Sql = 'INSERT INTO #tmp_invg_id Select '
                       + REPLACE(
                                    @P_Invoice_Group_Ids ,
                                    ',' ,
                                    ' UNION ALL Select '
                                );

            EXEC sys.sp_executesql @Sql;

            CREATE TABLE #tmp_tch_id
                (
                    timecard_header_id BIGINT ,
                    invoice_group_id BIGINT ,
                    is_sick_time_processed BIT
                );

            DECLARE @V_Day_Number INT = 0;

            SET @V_Day_Number = DATEPART(DAYOFYEAR, GETDATE());

            CREATE TABLE #tmp_paysheet
                (
                    pay_sheet_id BIGINT ,
                    eor_employee_id BIGINT ,
                    pay_date DATE ,
                    invoice_group_id BIGINT ,
                    Client_Id BIGINT ,
                    eor_id TINYINT ,
                    is_sick_time_processed BIT
                );



            INSERT INTO #tmp_paysheet
                        SELECT DISTINCT ps.Pay_Sheet_Id ,
                               ps.Eor_Employee_Id ,
                               ps.Pay_Date ,
                               ps.Invoice_Group_Id ,
                               invg.Client_Id ,
                               invg.Eor_Id ,
                               0 AS is_sick_time_processed
                        FROM   CapsPay.Ps_Pay_Sheet ps
                               INNER JOIN CapsPay.Pr_Invoice_Group invg ON invg.Invoice_Group_Id = ps.Invoice_Group_Id
                                                                           AND invg.Is_Deleted = 0
                        WHERE  (   @P_Invoice_Group_Ids IS NULL
                                   AND (   (   @P_Start_Date IS NULL
                                               AND ( ps.Pay_Date
                               BETWEEN FORMAT(GETDATE() - 7, 'yyyy-MM-dd') AND FORMAT(
                                                                                         GETDATE() ,
                                                                                         'yyyy-MM-dd'
                                                                                     )
                                                   )
                                           )
                                           OR (   @P_Start_Date IS NOT NULL
                                                  AND ( ps.Pay_Date
                               BETWEEN FORMAT(@P_Start_Date, 'yyyy-MM-dd') AND FORMAT(
                                                                                         @P_End_Date ,
                                                                                         'yyyy-MM-dd'
                                                                                     )
                                                      )
                                              )
                                       )
                               )
                               AND ps.Is_Deleted = 0
                               AND invg.Is_Sent_To_Accounting = 1
							   
      UNION ALL
      SELECT     DISTINCT
                 ps.pay_sheet_id,
                 ps.eor_employee_id,
                 ps.pay_date,
                 ps.invoice_group_id,invg.Client_Id,
                 invg.eor_id,
                 0 AS is_sick_time_processed
      FROM       CapsPay.Ps_Pay_Sheet ps
      INNER JOIN CapsPay.Pr_Invoice_Group invg ON invg.invoice_group_id = ps.invoice_group_id
                                                  AND invg.is_deleted = 0
      WHERE      ps.invoice_group_id IN (SELECT *
                                         FROM   #tmp_invg_id)
                 AND ps.is_deleted = 0
                 AND invg.is_sent_to_accounting = 1

            SELECT   sph.Client_Id ,
                     sph.Eor_Employee_Id ,sph.rule_id,
                     MAX(sph.Last_Worked_Date) AS Last_Worked_Date
            INTO     #tmp_hist
            FROM     CapsPay.Sick_Time_Accrual_Processed_History_Data sph
            WHERE    sph.is_deleted = 0
            GROUP BY sph.Client_Id ,
                     sph.Eor_Employee_Id,sph.rule_id;

            SELECT ISNULL(cur.Client_Id, hist.Client_Id) AS Client_Id ,
                   ISNULL(cur.Eor_Employee_Id, hist.Eor_Employee_Id) AS Eor_Employee_Id ,
                   ISNULL(cur.first_start_date, CONVERT(DATE, GETDATE())) AS first_start_date ,
                   hist.Last_Worked_Date ,cur.Rule_Id,
                   DATEDIFF(
                               DAY ,
                               hist.Last_Worked_Date,
                               ISNULL(
                                         cur.first_start_date ,
                                         CONVERT(DATE, GETDATE())
                                     )
                           ) AS dg
            INTO   #tmp_for_rehiregapcheck
            FROM   #tmp_hist AS hist
                   JOIN (   SELECT   ig.Client_Id ,
                                     ps.Eor_Employee_Id ,sickRule.Rule_Id,
                                     MIN(tcg.Work_Start_Date) AS first_start_date
                            FROM     CapsPay.Ps_Pay_Sheet ps
                                     JOIN #tmp_paysheet sheet ON ps.Pay_Sheet_Id = sheet.pay_sheet_id
                                     JOIN CapsPay.Pr_Invoice_Group ig ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
                                                                         AND ig.Is_Deleted = 0
                                     JOIN CapsPay.Tc_Timecard_Header tch ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
                                                                            AND tch.Is_Deleted = 0
                                     JOIN CapsPay.Tc_Timecard_Gross tcg ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
                                                                           AND tcg.Is_Deleted = 0
               INNER JOIN CapsPay.Pa_Batch pb ON pb.Batch_Id = tch.Batch_Id
                                                 AND pb.Is_Deleted = 0
               INNER JOIN CapsPay.Cl_Project cpl ON cpl.Project_Id = pb.Project_Id
                                                    AND cpl.Is_Deleted = 0
               INNER JOIN CapsPay.Em_Project_Employee epe ON epe.Project_Employee_Id = tch.Project_Employee_Id
                                                             AND epe.Is_Deleted = 0
               INNER JOIN CapsPay.Cl_Project_Location loc WITH ( NOLOCK ) ON loc.Project_Id = epe.Project_Id
                                                                             AND loc.Project_Location_Id = COALESCE(tcg.Project_Location_Id, tch.Project_Location_Id)
                                                                             AND loc.Is_Deleted = 0
               LEFT JOIN CapsPay.Sick_Time_City_Zip_Code_Mapping map WITH ( NOLOCK ) ON map.State = loc.State
                                                                                        AND loc.Zip
                                                                                        BETWEEN map.zip_from AND map.zip_to
                                                                                        AND ( tcg.Work_Start_Date >= map.effective_date )
               LEFT JOIN CapsPay.Sick_Time_Accrual_Rule sickRule ON sickRule.State = tcg.Work_State
                                                                    AND sickRule.Is_Deleted = 0 
                                                                    AND sickRule.City = COALESCE(map.City, '') AND sickRule.Is_Deleted=0 AND sickrule.Is_Active=1
                            WHERE    ps.Is_Deleted = 0
                                     AND ig.Is_Sent_To_Accounting = 1
                            GROUP BY ig.Client_Id ,
                                     ps.Eor_Employee_Id,sickRule.Rule_Id
                        ) cur ON cur.Client_Id = hist.Client_Id
                                 AND cur.Eor_Employee_Id = hist.Eor_Employee_Id AND cur.Rule_Id = hist.rule_id;

            DECLARE @yeprocess BIT = 0;
            SET @yeprocess=CASE WHEN YEAR(@P_Last_Run_Date)+1=YEAR(GETDATE()) THEN 1 ELSE 0 END
            /*enable above condition for the variable @yeprocess for automated runs in production. And remove default value of the varialble*/

            IF @yeprocess = 1
                BEGIN
                    UPDATE CapsPay.Sick_Time_Accrual_Processed_Data
                    SET    Last_Run_Date = GETDATE() ,
                           prev_year_sick_time_available = IIF(
                                                               t2.Is_Balance_Carry_Over = 1
                                                               AND t2.Balance_Carry_Over_Cap > 0
                                                               AND (   ( CASE WHEN pt.dg IS NULL
                                                                                   AND YEAR(hist.Last_Worked_Date) = YEAR(GETDATE())
                                                                                                                     - 1 THEN
                                                                                  DATEDIFF(
                                                                                              DAY ,
                                                                                              hist.Last_Worked_Date,
                                                                                              CONVERT(
                                                                                                         DATE ,
                                                                                                         GETDATE()
                                                                                                     )
                                                                                          )
                                                                              ELSE
                                                                                  ISNULL(
                                                                                            pt.dg ,
                                                                                            t2.Rehired_Days
                                                                                            + 1
                                                                                        )
                                                                         END <= t2.Rehired_Days
                                                                       )
                                                                       OR t2.Is_Carry_On_Rehire = 0
                                                                   ) ,
                                                               ( CASE WHEN ( t1.Total_Sick_Time_Availble
                                                                             + t1.prev_year_sick_time_available
                                                                             - t1.Total_Sick_Time_Taken
                                                                           ) >= t2.Max_Accrual_Per_Year THEN
                                                                          IIF(
                                                                              t2.Max_Accrual_Per_Year >= t2.Balance_Carry_Over_Cap ,
                                                                              t2.Balance_Carry_Over_Cap,
                                                                              t2.Max_Accrual_Per_Year)
                                                                      WHEN ( t1.Total_Sick_Time_Availble
                                                                             + t1.prev_year_sick_time_available
                                                                             - t1.Total_Sick_Time_Taken
                                                                           ) >= t2.Balance_Carry_Over_Cap THEN
                                                                          t2.Balance_Carry_Over_Cap
                                                                      ELSE
                                                               ( t1.Total_Sick_Time_Availble
                                                                 + t1.prev_year_sick_time_available
                                                                 - t1.Total_Sick_Time_Taken
                                                               )
                                                                 END
                                                               ) ,
                                                               0) ,
                           Total_Worked_Hours = 0 ,
                           Total_Sick_Time_Availble = 0 ,
                           Total_Sick_Time_Taken = 0
                    FROM   CapsPay.Sick_Time_Accrual_Processed_Data t1
                           INNER JOIN CapsPay.Sick_Time_Accrual_Rule t2 ON t1.rule_id = t2.Rule_Id AND t2.Is_Deleted=0 AND t2.Is_Active=1
                           LEFT JOIN #tmp_for_rehiregapcheck AS pt ON pt.Eor_Employee_Id = t1.Eor_Employee_Id
                                                                      AND pt.Client_Id = t1.Client_Id
																	  AND pt.Rule_Id = t1.rule_id
                           LEFT JOIN #tmp_hist hist ON hist.Client_Id = t1.Client_Id
                                                       AND hist.Eor_Employee_Id = t1.Eor_Employee_Id
                                                       AND t2.Is_Deleted = 0
                                                       AND t1.is_deleted = 0;



                    UPDATE sickproc
                    SET    sickproc.Is_Eligible = 0
                    FROM   CapsPay.Sick_Time_Accrual_Processed_Data AS sickproc
                           JOIN (   SELECT DISTINCT sp.Client_Id ,
                                           sp.Eor_Employee_Id ,
                                           sp.rule_id
                                    FROM   CapsPay.Sick_Time_Accrual_Processed_Data sp
                                           JOIN CapsPay.Sick_Time_Accrual_Rule sr ON sr.Rule_Id = sp.rule_id AND sr.Is_Deleted=0 AND sr.Is_Active=1
                                    WHERE  NOT EXISTS (   SELECT 1
                                                          FROM   #tmp_for_rehiregapcheck ps
                                                          WHERE  sp.Eor_Employee_Id = ps.eor_employee_id
														  AND ps.Rule_Id=sp.rule_id
                                                      )
                                           AND DATEDIFF(
                                                           DAY ,
                                                           sp.Last_Worked_Date,
                                                           ISNULL(
                                                                     IIF(
                                                                         YEAR(@P_End_Date) = YEAR(GETDATE()) ,
                                                                         GETDATE(),
                                                                         @P_End_Date) ,
                                                                     CONVERT(
                                                                                DATE ,
                                                                                GETDATE()
                                                                            )
                                                                 )
                                                       ) > sr.Rehired_Days
                                ) AS a ON a.Client_Id = sickproc.Client_Id
                                          AND a.Eor_Employee_Id = sickproc.Eor_Employee_Id
                                          AND a.rule_id = sickproc.rule_id
										  WHERE sickproc.Is_Eligible=1;
                END;





            INSERT INTO #tmp_tch_id
                        SELECT DISTINCT tch.Timecard_Header_Id ,
                               ps.invoice_group_id ,
                               tch.Is_Sick_Time_Processed
                        FROM   CapsPay.Tc_Timecard_Header tch
                               JOIN #tmp_paysheet ps ON ps.pay_sheet_id = tch.Pay_Sheet_Id
                                                        AND ps.eor_employee_id = tch.Eor_Employee_Id
                        WHERE  tch.Is_Deleted = 0;

            /*
			UPDATE tch
            SET    tch.Is_Sick_Time_Processed = 0
            FROM   CapsPay.Tc_Timecard_Header tch
                   JOIN #tmp_tch_id tchid ON tchid.timecard_header_id = tch.Timecard_Header_Id;*/


            SET @V_Prev_Data = CASE WHEN EXISTS (   SELECT 1
                                                    FROM   #tmp_tch_id tch
                                                           JOIN CapsPay.Tc_Timecard_Gross tcg ON tcg.Timecard_Header_Id = tch.timecard_header_id
                                                                                                 AND tcg.Is_Deleted = 0
                                                           JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Invoice_Group_Id = tch.invoice_group_id
                                                                                           AND ps.Is_Deleted = 0
                                                    WHERE  YEAR(tcg.Work_Start_Date) = YEAR(ISNULL(
                                                                                                      @P_Start_Date ,
                                                                                                      ps.Pay_Date
                                                                                                  )
                                                                                           )
                                                                                       - 1
                                                           AND YEAR(ISNULL(
                                                                              @P_Start_Date ,
                                                                              ps.Pay_Date
                                                                          )
                                                                   )
                                                               - 1 >= 2014
                                                ) THEN 1
                                    ELSE 0
                               END;

            SET @V_Cur_Data = CASE WHEN EXISTS (   SELECT 1
                                                   FROM   #tmp_tch_id tch
                                                          JOIN CapsPay.Tc_Timecard_Gross tcg ON tcg.Timecard_Header_Id = tch.timecard_header_id
                                                                                                AND tcg.Is_Deleted = 0
                                                          JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Invoice_Group_Id = tch.invoice_group_id
                                                                                          AND ps.Is_Deleted = 0
                                                   WHERE  YEAR(tcg.Work_Start_Date) = YEAR(ISNULL(
                                                                                                     @P_Start_Date ,
                                                                                                     ps.Pay_Date
                                                                                                 )
                                                                                          )
                                               ) THEN 1
                                   ELSE 0
                              END;


            SELECT MIN(ps.Pay_Date) AS minpaiddate ,
                   MAX(ps.Pay_Date) AS maxpaiddate
            INTO   #tmp_igpaydates
            FROM   #tmp_paysheet tch
                   JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Invoice_Group_Id = tch.invoice_group_id
                                                   AND ps.Is_Deleted = 0;


            DECLARE @minpaiddate DATE;
            DECLARE @maxpaiddate DATE;

            SELECT @minpaiddate = minpaiddate ,
                   @maxpaiddate = maxpaiddate
            FROM   #tmp_igpaydates;
            DECLARE @i INT = 1;

            CREATE TABLE #tmpyear
                (
                    curyear INT ,
                    preyear INT ,
                    iteration INT ,
                    prev_data BIT
                );


            IF ( @V_Prev_Data = 1 )
                BEGIN
                    WHILE ( @i <= CASE WHEN @V_Prev_Data = 1
                                            AND @V_Cur_Data = 1 THEN 2
                                       ELSE 1
                                  END
                          )
                        BEGIN
                            INSERT #tmpyear
                                   SELECT YEAR(ISNULL(
                                                         @P_Start_Date ,
                                                         @maxpaiddate
                                                     )
                                              ) ,
                                          YEAR(ISNULL(
                                                         @P_Start_Date ,
                                                         @minpaiddate
                                                     )
                                              ) - 1 ,
                                          @i ,
                                          1;

                            -- Load weekly data
                            EXECUTE [CapsPay].[usp_get_sick_time_data_for_weekly_processing] @P_Invoice_Group_Ids ,
                                                                                             @P_Rerun_Start_Date ,
                                                                                             @P_Rerun_End_Date;

                            EXECUTE [CapsPay].[usp_sick_time_calculations] @P_Invoice_Group_Ids ,
                                                                           @P_Rerun_Start_Date ,
                                                                           @P_Rerun_End_Date;
                            TRUNCATE TABLE #tmpyear;
                            SET @i = @i + 1;
                        END;
                END;
            ELSE
                BEGIN
                    INSERT #tmpyear
                           SELECT YEAR(ISNULL(@P_Start_Date, @maxpaiddate)) ,
                                  YEAR(ISNULL(@P_Start_Date, @minpaiddate))
                                  - 1 ,
                                  2 ,
                                  0; --sending iteration as 2 by default as the data is of current year

                    -- Load weekly data
                    EXECUTE [CapsPay].[usp_get_sick_time_data_for_weekly_processing] @P_Invoice_Group_Ids ,
                                                                                     @P_Rerun_Start_Date ,
                                                                                     @P_Rerun_End_Date;

                    EXECUTE [CapsPay].[usp_sick_time_calculations] @P_Invoice_Group_Ids ,
                                                                   @P_Rerun_Start_Date ,
                                                                   @P_Rerun_End_Date;
                END;

            -- Make Weekly data as processed
            UPDATE CapsPay.Sick_Time_Accrual_Caps_Weekly_Data
            SET    Is_Processed = 1
            WHERE  Is_Processed = 0
                   AND is_deleted = 0;

            -- Make TC as processed
            UPDATE tch
            SET    tch.Is_Sick_Time_Processed = 1
            FROM   CapsPay.Tc_Timecard_Header tch
                   JOIN #tmp_tch_id ptc ON ptc.timecard_header_id = tch.Timecard_Header_Id
            WHERE  tch.Is_Deleted = 0;

        END TRY
        BEGIN CATCH
            THROW;
        END CATCH;


    END;
=======
  BEGIN
      --Audit
      INSERT INTO CapsPay.Sick_Time_Audit
                  (invoice_groups,
                   rerun_start_date,
                   rerun_end_date,
                   run_on)
      VALUES      ( @P_Invoice_Group_Ids,-- Invoice_Groups - nvarchar(max)
                    @P_Rerun_Start_Date,-- Rerun_Start_Date - nvarchar(100)
                    @P_Rerun_End_Date,-- Rerun_End_Date - nvarchar(100)
                    GETDATE() -- Run_On - datetime
      );

      BEGIN TRY
          IF OBJECT_ID('tempdb..#tmp_emp_weekly_work_details') IS NOT NULL
            DROP TABLE #tmp_emp_weekly_work_details;

          IF OBJECT_ID('tempdb..#tmp_tch_id') IS NOT NULL
            DROP TABLE #tmp_tch_id;

          IF OBJECT_ID('tempdb..#tmp_paysheet') IS NOT NULL
            DROP TABLE #tmp_paysheet;

          IF OBJECT_ID('tempdb..#tmpyear') IS NOT NULL
            DROP TABLE #tmpyear;

          IF OBJECT_ID('tempdb..#tmp_int_data') IS NOT NULL
            DROP TABLE #tmp_int_data;

          IF OBJECT_ID('tempdb..#tmp_sick_data') IS NOT NULL
            DROP TABLE #tmp_sick_data;

          IF OBJECT_ID('tempdb..#tmp_invg_id') IS NOT NULL
            DROP TABLE #tmp_invg_id;

          IF OBJECT_ID('tempdb..#tmp_processed_data') IS NOT NULL
            DROP TABLE #tmp_processed_data;

          IF OBJECT_ID('tempdb..#tmp_history_data') IS NOT NULL
            DROP TABLE #tmp_history_data;

          IF OBJECT_ID('tempdb..#tmp_old_data') IS NOT NULL
            DROP TABLE #tmp_old_data;

          IF OBJECT_ID('tempdb..#tmp_weekly_final_data') IS NOT NULL
            DROP TABLE #tmp_weekly_final_data;

          IF ISNULL(@P_Invoice_Group_Ids, '0') = '0'
              OR @P_Invoice_Group_Ids = ''
            SET @P_Invoice_Group_Ids = NULL;

          DECLARE @Sql NVARCHAR(MAX);
          DECLARE @P_Start_Date DATETIME;
          DECLARE @P_End_Date DATETIME;
          DECLARE @P_Last_Run_Date DATETIME;
          DECLARE @V_Prev_Data BIT;
          DECLARE @V_Cur_Data BIT;

          SET @P_Last_Run_Date = (SELECT MAX(last_run_date)
                                  FROM   CapsPay.Sick_Time_Accrual_Processed_Data
                                  WHERE  is_deleted = 0);

          IF @P_Rerun_Start_Date IS NOT NULL
             AND @P_Rerun_Start_Date != '0'
             AND @P_Rerun_Start_Date != ''
            SET @P_Start_Date = CONVERT(DATE, @P_Rerun_Start_Date);

          IF @P_Rerun_End_Date IS NOT NULL
             AND @P_Rerun_End_Date != '0'
             AND @P_Rerun_End_Date != ''
            SET @P_End_Date = CONVERT(DATE, @P_Rerun_End_Date);

      /*below if condition is for rerunning invoice groups and date range, required*/
          --IF (@P_Invoice_Group_Ids IS NULL
          --    AND @P_Start_Date IS NOT NULL
          --    AND @P_End_Date IS NULL)
          --    OR (format(@P_End_Date, 'yyyy-MM-dd') < format(@P_Last_Run_Date, 'yyyy-MM-dd'))
          --  RETURN
          CREATE TABLE #tmp_invg_id
            (
               invoice_group_id BIGINT
            );

          SET @Sql = 'INSERT INTO #tmp_invg_id Select '
                     + REPLACE( @P_Invoice_Group_Ids, ',', ' UNION ALL Select ' );

          EXEC sys.sp_executesql
            @Sql;

          CREATE TABLE #tmp_tch_id
            (
               timecard_header_id     BIGINT,
               invoice_group_id       BIGINT,
               is_sick_time_processed BIT
            );

          DECLARE @V_Day_Number INT = 0;

          SET @V_Day_Number = DATEPART(DAYOFYEAR, GETDATE());

          CREATE TABLE #tmp_paysheet
            (
               pay_sheet_id           BIGINT,
               eor_employee_id        BIGINT,
               pay_date               DATE,
               invoice_group_id       BIGINT,
               client_id              BIGINT,
               eor_id                 TINYINT,
               is_sick_time_processed BIT
            );

          INSERT INTO #tmp_paysheet
          SELECT     DISTINCT
                     ps.pay_sheet_id,
                     ps.eor_employee_id,
                     ps.pay_date,
                     ps.invoice_group_id,
                     invg.client_id,
                     invg.eor_id,
                     0 AS is_sick_time_processed
          FROM       CapsPay.Ps_Pay_Sheet ps
          INNER JOIN CapsPay.Pr_Invoice_Group invg ON invg.invoice_group_id = ps.invoice_group_id
                                                      AND invg.is_deleted = 0
          WHERE      (@P_Invoice_Group_Ids IS NULL
                      AND ((@P_Start_Date IS NULL
                            AND (ps.pay_date BETWEEN FORMAT(GETDATE() - 7, 'yyyy-MM-dd') AND FORMAT(GETDATE(), 'yyyy-MM-dd')))
                            OR (@P_Start_Date IS NOT NULL
                                AND (ps.pay_date BETWEEN FORMAT(@P_Start_Date, 'yyyy-MM-dd') AND FORMAT(@P_End_Date, 'yyyy-MM-dd')))))
                     AND ps.is_deleted = 0
                     AND invg.is_sent_to_accounting = 1
          UNION ALL
          SELECT     DISTINCT
                     ps.pay_sheet_id,
                     ps.eor_employee_id,
                     ps.pay_date,
                     ps.invoice_group_id,
                     invg.client_id,
                     invg.eor_id,
                     0 AS is_sick_time_processed
          FROM       CapsPay.Ps_Pay_Sheet ps
          INNER JOIN CapsPay.Pr_Invoice_Group invg ON invg.invoice_group_id = ps.invoice_group_id
                                                      AND invg.is_deleted = 0
          WHERE      ps.invoice_group_id IN (SELECT *
                                             FROM   #tmp_invg_id)
                     AND ps.is_deleted = 0
                     AND invg.is_sent_to_accounting = 1

          SELECT sph.client_id,
                 sph.eor_employee_id,
                 sph.rule_id,
                 MAX(sph.last_worked_date) AS Last_Worked_Date
          INTO   #tmp_hist
          FROM   CapsPay.Sick_Time_Accrual_Processed_History_Data sph
          WHERE  sph.is_deleted = 0
          GROUP  BY
            sph.client_id,
            sph.eor_employee_id,
            sph.rule_id;

          SELECT ISNULL(cur.client_id, hist.client_id) AS Client_Id,
                 ISNULL(cur.eor_employee_id, hist.eor_employee_id) AS Eor_Employee_Id,
                 ISNULL(cur.first_start_date, CONVERT(DATE, GETDATE())) AS first_start_date,
                 hist.last_worked_date,
                 cur.rule_id,
                 DATEDIFF(DAY, hist.last_worked_date, ISNULL(cur.first_start_date, CONVERT(DATE, GETDATE()))) AS dg
          INTO   #tmp_for_rehiregapcheck
          FROM   #tmp_hist AS hist
          JOIN   (SELECT     ig.client_id,
                             ps.eor_employee_id,
                             sickRule.rule_id,
                             MIN(tcg.work_start_date) AS first_start_date
                  FROM       CapsPay.Ps_Pay_Sheet ps
                  JOIN       #tmp_paysheet sheet ON ps.pay_sheet_id = sheet.pay_sheet_id
                  JOIN       CapsPay.Pr_Invoice_Group ig ON ig.invoice_group_id = ps.invoice_group_id
                                                            AND ig.is_deleted = 0
                  JOIN       CapsPay.Tc_Timecard_Header tch ON tch.pay_sheet_id = ps.pay_sheet_id
                                                               AND tch.is_deleted = 0
                  JOIN       CapsPay.Tc_Timecard_Gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                              AND tcg.is_deleted = 0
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
                  LEFT JOIN  CapsPay.Sick_Time_Accrual_Rule sickRule ON sickRule.state = tcg.work_state
                                                                        AND sickRule.is_deleted = 0
                                                                        AND sickRule.city = COALESCE(map.city, '')
                                                                        AND sickRule.is_deleted = 0
                                                                        AND sickrule.is_active = 1
                  WHERE      ps.is_deleted = 0
                             AND ig.is_sent_to_accounting = 1
                  GROUP      BY
                   ig.client_id,
                   ps.eor_employee_id,
                   sickRule.rule_id) cur ON cur.client_id = hist.client_id
                                            AND cur.eor_employee_id = hist.eor_employee_id
                                            AND cur.rule_id = hist.rule_id;

          DECLARE @yeprocess BIT = 0;

          SET @yeprocess=CASE
                           WHEN YEAR(@P_Last_Run_Date) + 1 = YEAR(GETDATE()) THEN
                             1
                           ELSE
                             0
                         END

          /*enable above condition for the variable @yeprocess for automated runs in production. And remove default value of the varialble*/
          IF @yeprocess = 1
            BEGIN
                UPDATE CapsPay.Sick_Time_Accrual_Processed_Data
                SET    last_run_date = GETDATE(),
                       prev_year_sick_time_available = IIF(t2.is_balance_carry_over = 1
                                                           AND t2.balance_carry_over_cap > 0
                                                           AND ((CASE
                                                                   WHEN pt.dg IS NULL
                                                                        AND YEAR(hist.last_worked_date) = YEAR(GETDATE()) - 1 THEN
                                                                     DATEDIFF(DAY, hist.last_worked_date, CONVERT(DATE, GETDATE()))
                                                                   ELSE
                                                                     ISNULL(pt.dg, t2.rehired_days + 1)
                                                                 END <= t2.rehired_days)
                                                                 OR t2.is_carry_on_rehire = 0), (CASE
                                                                                                   WHEN (t1.total_sick_time_availble
                                                                                                         + t1.prev_year_sick_time_available - t1.total_sick_time_taken) >= t2.max_accrual_per_year THEN
                                                                                                     IIF(t2.max_accrual_per_year >= t2.balance_carry_over_cap, t2.balance_carry_over_cap,
                                                                                                     t2.max_accrual_per_year)
                                                                                                   WHEN (t1.total_sick_time_availble
                                                                                                         + t1.prev_year_sick_time_available - t1.total_sick_time_taken) >= t2.balance_carry_over_cap
                                                                                                 THEN
                                                                                                     t2.balance_carry_over_cap
                                                                                                   ELSE
                                                                                                     (t1.total_sick_time_availble
                                                                                                      + t1.prev_year_sick_time_available - t1.total_sick_time_taken)
                                                                                                 END), 0),
                       total_worked_hours = 0,
                       total_sick_time_availble = 0,
                       total_sick_time_taken = 0
                FROM   CapsPay.Sick_Time_Accrual_Processed_Data t1
                       INNER JOIN CapsPay.Sick_Time_Accrual_Rule t2 ON t1.rule_id = t2.rule_id
                                                                       AND t2.is_deleted = 0
                                                                       AND t2.is_active = 1
                       LEFT JOIN #tmp_for_rehiregapcheck AS pt ON pt.eor_employee_id = t1.eor_employee_id
                                                                  AND pt.client_id = t1.client_id
                                                                  AND pt.rule_id = t1.rule_id
                       LEFT JOIN #tmp_hist hist ON hist.client_id = t1.client_id
                                                   AND hist.eor_employee_id = t1.eor_employee_id
                                                   AND t2.is_deleted = 0
                                                   AND t1.is_deleted = 0;

                UPDATE sickproc
                SET    sickproc.Is_Eligible = 0
                FROM   CapsPay.Sick_Time_Accrual_Processed_Data AS sickproc
                       JOIN (SELECT DISTINCT
                                    sp.client_id,
                                    sp.eor_employee_id,
                                    sp.rule_id
                             FROM   CapsPay.Sick_Time_Accrual_Processed_Data sp
                             JOIN   CapsPay.Sick_Time_Accrual_Rule sr ON sr.rule_id = sp.rule_id
                                                                         AND sr.is_deleted = 0
                                                                         AND sr.is_active = 1
                             WHERE  NOT EXISTS (SELECT 1
                                                FROM   #tmp_for_rehiregapcheck ps
                                                WHERE  sp.eor_employee_id = ps.eor_employee_id
                                                       AND ps.rule_id = sp.rule_id)
                                    AND DATEDIFF(DAY, sp.last_worked_date, ISNULL(IIF(YEAR(@P_End_Date) = YEAR(GETDATE()), GETDATE(), @P_End_Date), CONVERT(DATE, GETDATE()))) > sr.rehired_days) AS a
                       ON
                       a.client_id = sickproc.client_id
                       AND
                                                                                   a.eor_employee_id = sickproc.eor_employee_id
                       AND
                                                                                   a.rule_id = sickproc.rule_id
                WHERE  sickproc.is_eligible = 1;
            END;

          INSERT INTO #tmp_tch_id
          SELECT DISTINCT
                 tch.timecard_header_id,
                 ps.invoice_group_id,
                 tch.is_sick_time_processed
          FROM   CapsPay.Tc_Timecard_Header tch
          JOIN   #tmp_paysheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                     AND ps.eor_employee_id = tch.eor_employee_id
          WHERE  tch.is_deleted = 0;

          /*
          UPDATE tch
          SET    tch.Is_Sick_Time_Processed = 0
          FROM   CapsPay.Tc_Timecard_Header tch
                 JOIN #tmp_tch_id tchid ON tchid.timecard_header_id = tch.Timecard_Header_Id;*/
          SET @V_Prev_Data = CASE
                               WHEN EXISTS (SELECT 1
                                            FROM   #tmp_tch_id tch
                                            JOIN   CapsPay.Tc_Timecard_Gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                                                    AND tcg.is_deleted = 0
                                            JOIN   CapsPay.Ps_Pay_Sheet ps ON ps.invoice_group_id = tch.invoice_group_id
                                                                              AND ps.is_deleted = 0
                                            WHERE  YEAR(tcg.work_start_date) = YEAR(ISNULL(@P_Start_Date, ps.pay_date)) - 1
                                                   AND YEAR(ISNULL(@P_Start_Date, ps.pay_date)) - 1 >= 2014) THEN
                                 1
                               ELSE
                                 0
                             END;
          SET @V_Cur_Data = CASE
                              WHEN EXISTS (SELECT 1
                                           FROM   #tmp_tch_id tch
                                           JOIN   CapsPay.Tc_Timecard_Gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                                                   AND tcg.is_deleted = 0
                                           JOIN   CapsPay.Ps_Pay_Sheet ps ON ps.invoice_group_id = tch.invoice_group_id
                                                                             AND ps.is_deleted = 0
                                           WHERE  YEAR(tcg.work_start_date) = YEAR(ISNULL(@P_Start_Date, ps.pay_date))) THEN
                                1
                              ELSE
                                0
                            END;

          SELECT MIN(ps.pay_date) AS minpaiddate,
                 MAX(ps.pay_date) AS maxpaiddate
          INTO   #tmp_igpaydates
          FROM   #tmp_paysheet tch
          JOIN   CapsPay.Ps_Pay_Sheet ps ON ps.invoice_group_id = tch.invoice_group_id
                                            AND ps.is_deleted = 0;

          DECLARE @minpaiddate DATE;
          DECLARE @maxpaiddate DATE;

          SELECT @minpaiddate = minpaiddate,
                 @maxpaiddate = maxpaiddate
          FROM   #tmp_igpaydates;

          DECLARE @i INT = 1;

          CREATE TABLE #tmpyear
            (
               curyear   INT,
               preyear   INT,
               iteration INT,
               prev_data BIT
            );

          IF (@V_Prev_Data = 1)
            BEGIN
                WHILE (@i <= CASE
                               WHEN @V_Prev_Data = 1
                                    AND @V_Cur_Data = 1 THEN
                                 2
                               ELSE
                                 1
                             END)
                  BEGIN
                      INSERT #tmpyear
                      SELECT YEAR(ISNULL(@P_Start_Date, @maxpaiddate)),
                             YEAR(ISNULL(@P_Start_Date, @minpaiddate)) - 1,
                             @i,
                             1;

                      -- Load weekly data
                      EXECUTE [CapsPay].[usp_get_sick_time_data_for_weekly_processing]
                        @P_Invoice_Group_Ids,
                        @P_Rerun_Start_Date,
                        @P_Rerun_End_Date;

                      EXECUTE [CapsPay].[usp_sick_time_calculations]
                        @P_Invoice_Group_Ids,
                        @P_Rerun_Start_Date,
                        @P_Rerun_End_Date;

                      TRUNCATE TABLE #tmpyear;

                      SET @i = @i + 1;
                  END;
            END;
          ELSE
            BEGIN
                INSERT #tmpyear
                SELECT YEAR(ISNULL(@P_Start_Date, @maxpaiddate)),
                       YEAR(ISNULL(@P_Start_Date, @minpaiddate)) - 1,
                       2,
                       0; --sending iteration as 2 by default as the data is of current year
                -- Load weekly data
                EXECUTE [CapsPay].[usp_get_sick_time_data_for_weekly_processing]
                  @P_Invoice_Group_Ids,
                  @P_Rerun_Start_Date,
                  @P_Rerun_End_Date;

                EXECUTE [CapsPay].[usp_sick_time_calculations]
                  @P_Invoice_Group_Ids,
                  @P_Rerun_Start_Date,
                  @P_Rerun_End_Date;
            END;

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
          WHERE  tch.is_deleted = 0;
      END TRY

      BEGIN CATCH
          THROW;
      END CATCH;
  END; 
>>>>>>> b1a41211d3... re #3711 Fixed Client Sick Time Balance Carry over 
||||||| parent of d8978f29f0... re #3711 Fixed Client Sick Time Balance Carry over 
    BEGIN
        --Audit
        INSERT INTO CapsPay.Sick_Time_Audit (   invoice_groups ,
                                                rerun_start_date ,
                                                rerun_end_date ,
                                                run_on
                                            )
        VALUES (   @P_Invoice_Group_Ids , -- Invoice_Groups - nvarchar(max)
                   @P_Rerun_Start_Date ,  -- Rerun_Start_Date - nvarchar(100)
                   @P_Rerun_End_Date ,    -- Rerun_End_Date - nvarchar(100)
                   GETDATE()              -- Run_On - datetime
               );



        BEGIN TRY
            IF OBJECT_ID('tempdb..#tmp_emp_weekly_work_details') IS NOT NULL
                DROP TABLE #tmp_emp_weekly_work_details;

            IF OBJECT_ID('tempdb..#tmp_tch_id') IS NOT NULL
                DROP TABLE #tmp_tch_id;

            IF OBJECT_ID('tempdb..#tmp_paysheet') IS NOT NULL
                DROP TABLE #tmp_paysheet;

            IF OBJECT_ID('tempdb..#tmpyear') IS NOT NULL
                DROP TABLE #tmpyear;

            IF OBJECT_ID('tempdb..#tmp_int_data') IS NOT NULL
                DROP TABLE #tmp_int_data;

            IF OBJECT_ID('tempdb..#tmp_sick_data') IS NOT NULL
                DROP TABLE #tmp_sick_data;

            IF OBJECT_ID('tempdb..#tmp_invg_id') IS NOT NULL
                DROP TABLE #tmp_invg_id;

            IF OBJECT_ID('tempdb..#tmp_processed_data') IS NOT NULL
                DROP TABLE #tmp_processed_data;

            IF OBJECT_ID('tempdb..#tmp_history_data') IS NOT NULL
                DROP TABLE #tmp_history_data;

            IF OBJECT_ID('tempdb..#tmp_old_data') IS NOT NULL
                DROP TABLE #tmp_old_data;

            IF OBJECT_ID('tempdb..#tmp_weekly_final_data') IS NOT NULL
                DROP TABLE #tmp_weekly_final_data;

            IF ISNULL(@P_Invoice_Group_Ids, '0') = '0'
               OR @P_Invoice_Group_Ids = ''
                SET @P_Invoice_Group_Ids = NULL;

            DECLARE @Sql NVARCHAR(MAX);

            DECLARE @P_Start_Date DATETIME;
            DECLARE @P_End_Date DATETIME;
            DECLARE @P_Last_Run_Date DATETIME;
            DECLARE @V_Prev_Data BIT;
            DECLARE @V_Cur_Data BIT;

            SET @P_Last_Run_Date = (   SELECT MAX(Last_Run_Date)
                                       FROM   CapsPay.Sick_Time_Accrual_Processed_Data
                                       WHERE  is_deleted = 0
                                   );

            IF @P_Rerun_Start_Date IS NOT NULL
               AND @P_Rerun_Start_Date != '0'
               AND @P_Rerun_Start_Date != ''
                SET @P_Start_Date = CONVERT(DATE, @P_Rerun_Start_Date);

            IF @P_Rerun_End_Date IS NOT NULL
               AND @P_Rerun_End_Date != '0'
               AND @P_Rerun_End_Date != ''
                SET @P_End_Date = CONVERT(DATE, @P_Rerun_End_Date);

				/*below if condition is for rerunning invoice groups and date range, required*/
            --IF (@P_Invoice_Group_Ids IS NULL
            --    AND @P_Start_Date IS NOT NULL
            --    AND @P_End_Date IS NULL)
            --    OR (format(@P_End_Date, 'yyyy-MM-dd') < format(@P_Last_Run_Date, 'yyyy-MM-dd'))
            --  RETURN

            CREATE TABLE #tmp_invg_id
                (
                    invoice_group_id BIGINT
                );

            SET @Sql = 'INSERT INTO #tmp_invg_id Select '
                       + REPLACE(
                                    @P_Invoice_Group_Ids ,
                                    ',' ,
                                    ' UNION ALL Select '
                                );

            EXEC sys.sp_executesql @Sql;

            CREATE TABLE #tmp_tch_id
                (
                    timecard_header_id BIGINT ,
                    invoice_group_id BIGINT ,
                    is_sick_time_processed BIT
                );

            DECLARE @V_Day_Number INT = 0;

            SET @V_Day_Number = DATEPART(DAYOFYEAR, GETDATE());

            CREATE TABLE #tmp_paysheet
                (
                    pay_sheet_id BIGINT ,
                    eor_employee_id BIGINT ,
                    pay_date DATE ,
                    invoice_group_id BIGINT ,
                    Client_Id BIGINT ,
                    eor_id TINYINT ,
                    is_sick_time_processed BIT
                );



            INSERT INTO #tmp_paysheet
                        SELECT DISTINCT ps.Pay_Sheet_Id ,
                               ps.Eor_Employee_Id ,
                               ps.Pay_Date ,
                               ps.Invoice_Group_Id ,
                               invg.Client_Id ,
                               invg.Eor_Id ,
                               0 AS is_sick_time_processed
                        FROM   CapsPay.Ps_Pay_Sheet ps
                               INNER JOIN CapsPay.Pr_Invoice_Group invg ON invg.Invoice_Group_Id = ps.Invoice_Group_Id
                                                                           AND invg.Is_Deleted = 0
                        WHERE  (   @P_Invoice_Group_Ids IS NULL
                                   AND (   (   @P_Start_Date IS NULL
                                               AND ( ps.Pay_Date
                               BETWEEN FORMAT(GETDATE() - 7, 'yyyy-MM-dd') AND FORMAT(
                                                                                         GETDATE() ,
                                                                                         'yyyy-MM-dd'
                                                                                     )
                                                   )
                                           )
                                           OR (   @P_Start_Date IS NOT NULL
                                                  AND ( ps.Pay_Date
                               BETWEEN FORMAT(@P_Start_Date, 'yyyy-MM-dd') AND FORMAT(
                                                                                         @P_End_Date ,
                                                                                         'yyyy-MM-dd'
                                                                                     )
                                                      )
                                              )
                                       )
                               )
                               AND ps.Is_Deleted = 0
                               AND invg.Is_Sent_To_Accounting = 1
							   
      UNION ALL
      SELECT     DISTINCT
                 ps.pay_sheet_id,
                 ps.eor_employee_id,
                 ps.pay_date,
                 ps.invoice_group_id,invg.Client_Id,
                 invg.eor_id,
                 0 AS is_sick_time_processed
      FROM       CapsPay.Ps_Pay_Sheet ps
      INNER JOIN CapsPay.Pr_Invoice_Group invg ON invg.invoice_group_id = ps.invoice_group_id
                                                  AND invg.is_deleted = 0
      WHERE      ps.invoice_group_id IN (SELECT *
                                         FROM   #tmp_invg_id)
                 AND ps.is_deleted = 0
                 AND invg.is_sent_to_accounting = 1

            SELECT   sph.Client_Id ,
                     sph.Eor_Employee_Id ,sph.rule_id,
                     MAX(sph.Last_Worked_Date) AS Last_Worked_Date
            INTO     #tmp_hist
            FROM     CapsPay.Sick_Time_Accrual_Processed_History_Data sph
            WHERE    sph.is_deleted = 0
            GROUP BY sph.Client_Id ,
                     sph.Eor_Employee_Id,sph.rule_id;

            SELECT ISNULL(cur.Client_Id, hist.Client_Id) AS Client_Id ,
                   ISNULL(cur.Eor_Employee_Id, hist.Eor_Employee_Id) AS Eor_Employee_Id ,
                   ISNULL(cur.first_start_date, CONVERT(DATE, GETDATE())) AS first_start_date ,
                   hist.Last_Worked_Date ,cur.Rule_Id,
                   DATEDIFF(
                               DAY ,
                               hist.Last_Worked_Date,
                               ISNULL(
                                         cur.first_start_date ,
                                         CONVERT(DATE, GETDATE())
                                     )
                           ) AS dg
            INTO   #tmp_for_rehiregapcheck
            FROM   #tmp_hist AS hist
                   JOIN (   SELECT   ig.Client_Id ,
                                     ps.Eor_Employee_Id ,sickRule.Rule_Id,
                                     MIN(tcg.Work_Start_Date) AS first_start_date
                            FROM     CapsPay.Ps_Pay_Sheet ps
                                     JOIN #tmp_paysheet sheet ON ps.Pay_Sheet_Id = sheet.pay_sheet_id
                                     JOIN CapsPay.Pr_Invoice_Group ig ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
                                                                         AND ig.Is_Deleted = 0
                                     JOIN CapsPay.Tc_Timecard_Header tch ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
                                                                            AND tch.Is_Deleted = 0
                                     JOIN CapsPay.Tc_Timecard_Gross tcg ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
                                                                           AND tcg.Is_Deleted = 0
               INNER JOIN CapsPay.Pa_Batch pb ON pb.Batch_Id = tch.Batch_Id
                                                 AND pb.Is_Deleted = 0
               INNER JOIN CapsPay.Cl_Project cpl ON cpl.Project_Id = pb.Project_Id
                                                    AND cpl.Is_Deleted = 0
               INNER JOIN CapsPay.Em_Project_Employee epe ON epe.Project_Employee_Id = tch.Project_Employee_Id
                                                             AND epe.Is_Deleted = 0
               INNER JOIN CapsPay.Cl_Project_Location loc WITH ( NOLOCK ) ON loc.Project_Id = epe.Project_Id
                                                                             AND loc.Project_Location_Id = COALESCE(tcg.Project_Location_Id, tch.Project_Location_Id)
                                                                             AND loc.Is_Deleted = 0
               LEFT JOIN CapsPay.Sick_Time_City_Zip_Code_Mapping map WITH ( NOLOCK ) ON map.State = loc.State
                                                                                        AND loc.Zip
                                                                                        BETWEEN map.zip_from AND map.zip_to
                                                                                        AND ( tcg.Work_Start_Date >= map.effective_date )
               LEFT JOIN CapsPay.Sick_Time_Accrual_Rule sickRule ON sickRule.State = tcg.Work_State
                                                                    AND sickRule.Is_Deleted = 0 
                                                                    AND sickRule.City = COALESCE(map.City, '') AND sickRule.Is_Deleted=0 AND sickrule.Is_Active=1
                            WHERE    ps.Is_Deleted = 0
                                     AND ig.Is_Sent_To_Accounting = 1
                            GROUP BY ig.Client_Id ,
                                     ps.Eor_Employee_Id,sickRule.Rule_Id
                        ) cur ON cur.Client_Id = hist.Client_Id
                                 AND cur.Eor_Employee_Id = hist.Eor_Employee_Id AND cur.Rule_Id = hist.rule_id;

            DECLARE @yeprocess BIT = 0;
            SET @yeprocess=CASE WHEN YEAR(@P_Last_Run_Date)+1=YEAR(GETDATE()) THEN 1 ELSE 0 END
            /*enable above condition for the variable @yeprocess for automated runs in production. And remove default value of the varialble*/

            IF @yeprocess = 1
                BEGIN
                    UPDATE CapsPay.Sick_Time_Accrual_Processed_Data
                    SET    Last_Run_Date = GETDATE() ,
                           prev_year_sick_time_available = IIF(
                                                               t2.Is_Balance_Carry_Over = 1
                                                               AND t2.Balance_Carry_Over_Cap > 0
                                                               AND (   ( CASE WHEN pt.dg IS NULL
                                                                                   AND YEAR(hist.Last_Worked_Date) = YEAR(GETDATE())
                                                                                                                     - 1 THEN
                                                                                  DATEDIFF(
                                                                                              DAY ,
                                                                                              hist.Last_Worked_Date,
                                                                                              CONVERT(
                                                                                                         DATE ,
                                                                                                         GETDATE()
                                                                                                     )
                                                                                          )
                                                                              ELSE
                                                                                  ISNULL(
                                                                                            pt.dg ,
                                                                                            t2.Rehired_Days
                                                                                            + 1
                                                                                        )
                                                                         END <= t2.Rehired_Days
                                                                       )
                                                                       OR t2.Is_Carry_On_Rehire = 0
                                                                   ) ,
                                                               ( CASE WHEN ( t1.Total_Sick_Time_Availble
                                                                             + t1.prev_year_sick_time_available
                                                                             - t1.Total_Sick_Time_Taken
                                                                           ) >= t2.Max_Accrual_Per_Year THEN
                                                                          IIF(
                                                                              t2.Max_Accrual_Per_Year >= t2.Balance_Carry_Over_Cap ,
                                                                              t2.Balance_Carry_Over_Cap,
                                                                              t2.Max_Accrual_Per_Year)
                                                                      WHEN ( t1.Total_Sick_Time_Availble
                                                                             + t1.prev_year_sick_time_available
                                                                             - t1.Total_Sick_Time_Taken
                                                                           ) >= t2.Balance_Carry_Over_Cap THEN
                                                                          t2.Balance_Carry_Over_Cap
                                                                      ELSE
                                                               ( t1.Total_Sick_Time_Availble
                                                                 + t1.prev_year_sick_time_available
                                                                 - t1.Total_Sick_Time_Taken
                                                               )
                                                                 END
                                                               ) ,
                                                               0) ,
                           Total_Worked_Hours = 0 ,
                           Total_Sick_Time_Availble = 0 ,
                           Total_Sick_Time_Taken = 0
                    FROM   CapsPay.Sick_Time_Accrual_Processed_Data t1
                           INNER JOIN CapsPay.Sick_Time_Accrual_Rule t2 ON t1.rule_id = t2.Rule_Id AND t2.Is_Deleted=0 AND t2.Is_Active=1
                           LEFT JOIN #tmp_for_rehiregapcheck AS pt ON pt.Eor_Employee_Id = t1.Eor_Employee_Id
                                                                      AND pt.Client_Id = t1.Client_Id
																	  AND pt.Rule_Id = t1.rule_id
                           LEFT JOIN #tmp_hist hist ON hist.Client_Id = t1.Client_Id
                                                       AND hist.Eor_Employee_Id = t1.Eor_Employee_Id
                                                       AND t2.Is_Deleted = 0
                                                       AND t1.is_deleted = 0;



                    UPDATE sickproc
                    SET    sickproc.Is_Eligible = 0
                    FROM   CapsPay.Sick_Time_Accrual_Processed_Data AS sickproc
                           JOIN (   SELECT DISTINCT sp.Client_Id ,
                                           sp.Eor_Employee_Id ,
                                           sp.rule_id
                                    FROM   CapsPay.Sick_Time_Accrual_Processed_Data sp
                                           JOIN CapsPay.Sick_Time_Accrual_Rule sr ON sr.Rule_Id = sp.rule_id AND sr.Is_Deleted=0 AND sr.Is_Active=1
                                    WHERE  NOT EXISTS (   SELECT 1
                                                          FROM   #tmp_for_rehiregapcheck ps
                                                          WHERE  sp.Eor_Employee_Id = ps.eor_employee_id
														  AND ps.Rule_Id=sp.rule_id
                                                      )
                                           AND DATEDIFF(
                                                           DAY ,
                                                           sp.Last_Worked_Date,
                                                           ISNULL(
                                                                     IIF(
                                                                         YEAR(@P_End_Date) = YEAR(GETDATE()) ,
                                                                         GETDATE(),
                                                                         @P_End_Date) ,
                                                                     CONVERT(
                                                                                DATE ,
                                                                                GETDATE()
                                                                            )
                                                                 )
                                                       ) > sr.Rehired_Days
                                ) AS a ON a.Client_Id = sickproc.Client_Id
                                          AND a.Eor_Employee_Id = sickproc.Eor_Employee_Id
                                          AND a.rule_id = sickproc.rule_id
										  WHERE sickproc.Is_Eligible=1;
                END;





            INSERT INTO #tmp_tch_id
                        SELECT DISTINCT tch.Timecard_Header_Id ,
                               ps.invoice_group_id ,
                               tch.Is_Sick_Time_Processed
                        FROM   CapsPay.Tc_Timecard_Header tch
                               JOIN #tmp_paysheet ps ON ps.pay_sheet_id = tch.Pay_Sheet_Id
                                                        AND ps.eor_employee_id = tch.Eor_Employee_Id
                        WHERE  tch.Is_Deleted = 0;

            /*
			UPDATE tch
            SET    tch.Is_Sick_Time_Processed = 0
            FROM   CapsPay.Tc_Timecard_Header tch
                   JOIN #tmp_tch_id tchid ON tchid.timecard_header_id = tch.Timecard_Header_Id;*/


            SET @V_Prev_Data = CASE WHEN EXISTS (   SELECT 1
                                                    FROM   #tmp_tch_id tch
                                                           JOIN CapsPay.Tc_Timecard_Gross tcg ON tcg.Timecard_Header_Id = tch.timecard_header_id
                                                                                                 AND tcg.Is_Deleted = 0
                                                           JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Invoice_Group_Id = tch.invoice_group_id
                                                                                           AND ps.Is_Deleted = 0
                                                    WHERE  YEAR(tcg.Work_Start_Date) = YEAR(ISNULL(
                                                                                                      @P_Start_Date ,
                                                                                                      ps.Pay_Date
                                                                                                  )
                                                                                           )
                                                                                       - 1
                                                           AND YEAR(ISNULL(
                                                                              @P_Start_Date ,
                                                                              ps.Pay_Date
                                                                          )
                                                                   )
                                                               - 1 >= 2014
                                                ) THEN 1
                                    ELSE 0
                               END;

            SET @V_Cur_Data = CASE WHEN EXISTS (   SELECT 1
                                                   FROM   #tmp_tch_id tch
                                                          JOIN CapsPay.Tc_Timecard_Gross tcg ON tcg.Timecard_Header_Id = tch.timecard_header_id
                                                                                                AND tcg.Is_Deleted = 0
                                                          JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Invoice_Group_Id = tch.invoice_group_id
                                                                                          AND ps.Is_Deleted = 0
                                                   WHERE  YEAR(tcg.Work_Start_Date) = YEAR(ISNULL(
                                                                                                     @P_Start_Date ,
                                                                                                     ps.Pay_Date
                                                                                                 )
                                                                                          )
                                               ) THEN 1
                                   ELSE 0
                              END;


            SELECT MIN(ps.Pay_Date) AS minpaiddate ,
                   MAX(ps.Pay_Date) AS maxpaiddate
            INTO   #tmp_igpaydates
            FROM   #tmp_paysheet tch
                   JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Invoice_Group_Id = tch.invoice_group_id
                                                   AND ps.Is_Deleted = 0;


            DECLARE @minpaiddate DATE;
            DECLARE @maxpaiddate DATE;

            SELECT @minpaiddate = minpaiddate ,
                   @maxpaiddate = maxpaiddate
            FROM   #tmp_igpaydates;
            DECLARE @i INT = 1;

            CREATE TABLE #tmpyear
                (
                    curyear INT ,
                    preyear INT ,
                    iteration INT ,
                    prev_data BIT
                );


            IF ( @V_Prev_Data = 1 )
                BEGIN
                    WHILE ( @i <= CASE WHEN @V_Prev_Data = 1
                                            AND @V_Cur_Data = 1 THEN 2
                                       ELSE 1
                                  END
                          )
                        BEGIN
                            INSERT #tmpyear
                                   SELECT YEAR(ISNULL(
                                                         @P_Start_Date ,
                                                         @maxpaiddate
                                                     )
                                              ) ,
                                          YEAR(ISNULL(
                                                         @P_Start_Date ,
                                                         @minpaiddate
                                                     )
                                              ) - 1 ,
                                          @i ,
                                          1;

                            -- Load weekly data
                            EXECUTE [CapsPay].[usp_get_sick_time_data_for_weekly_processing] @P_Invoice_Group_Ids ,
                                                                                             @P_Rerun_Start_Date ,
                                                                                             @P_Rerun_End_Date;

                            EXECUTE [CapsPay].[usp_sick_time_calculations] @P_Invoice_Group_Ids ,
                                                                           @P_Rerun_Start_Date ,
                                                                           @P_Rerun_End_Date;
                            TRUNCATE TABLE #tmpyear;
                            SET @i = @i + 1;
                        END;
                END;
            ELSE
                BEGIN
                    INSERT #tmpyear
                           SELECT YEAR(ISNULL(@P_Start_Date, @maxpaiddate)) ,
                                  YEAR(ISNULL(@P_Start_Date, @minpaiddate))
                                  - 1 ,
                                  2 ,
                                  0; --sending iteration as 2 by default as the data is of current year

                    -- Load weekly data
                    EXECUTE [CapsPay].[usp_get_sick_time_data_for_weekly_processing] @P_Invoice_Group_Ids ,
                                                                                     @P_Rerun_Start_Date ,
                                                                                     @P_Rerun_End_Date;

                    EXECUTE [CapsPay].[usp_sick_time_calculations] @P_Invoice_Group_Ids ,
                                                                   @P_Rerun_Start_Date ,
                                                                   @P_Rerun_End_Date;
                END;

            -- Make Weekly data as processed
            UPDATE CapsPay.Sick_Time_Accrual_Caps_Weekly_Data
            SET    Is_Processed = 1
            WHERE  Is_Processed = 0
                   AND is_deleted = 0;

            -- Make TC as processed
            UPDATE tch
            SET    tch.Is_Sick_Time_Processed = 1
            FROM   CapsPay.Tc_Timecard_Header tch
                   JOIN #tmp_tch_id ptc ON ptc.timecard_header_id = tch.Timecard_Header_Id
            WHERE  tch.Is_Deleted = 0;

        END TRY
        BEGIN CATCH
            THROW;
        END CATCH;


    END;
=======
  BEGIN
      --Audit
      INSERT INTO CapsPay.Sick_Time_Audit
                  (invoice_groups,
                   rerun_start_date,
                   rerun_end_date,
                   run_on)
      VALUES      ( @P_Invoice_Group_Ids,-- Invoice_Groups - nvarchar(max)
                    @P_Rerun_Start_Date,-- Rerun_Start_Date - nvarchar(100)
                    @P_Rerun_End_Date,-- Rerun_End_Date - nvarchar(100)
                    GETDATE() -- Run_On - datetime
      );

||||||| parent of 12e3f45b33... re #3711 Changed Code for Max accrual Per year
      BEGIN TRANSACTION

=======
>>>>>>> 12e3f45b33... re #3711 Changed Code for Max accrual Per year
||||||| parent of 61cc685dfd... re #3711 Changed Code for Max accrual Per year
      BEGIN TRANSACTION

=======
>>>>>>> 61cc685dfd... re #3711 Changed Code for Max accrual Per year
||||||| parent of f219e39a9a... re #3714 Added Transaction 
=======
      BEGIN TRANSACTION

>>>>>>> f219e39a9a... re #3714 Added Transaction 
      BEGIN TRY
          BEGIN TRAN sick;

          IF OBJECT_ID('tempdb..#tmp_emp_weekly_work_details') IS NOT NULL
            DROP TABLE #tmp_emp_weekly_work_details;

          IF OBJECT_ID('tempdb..#tmp_tch_id') IS NOT NULL
            DROP TABLE #tmp_tch_id;

          IF OBJECT_ID('tempdb..#tmp_paysheet') IS NOT NULL
            DROP TABLE #tmp_paysheet;

          IF OBJECT_ID('tempdb..#tmpyear') IS NOT NULL
            DROP TABLE #tmpyear;

          IF OBJECT_ID('tempdb..#tmp_int_data') IS NOT NULL
            DROP TABLE #tmp_int_data;

          IF OBJECT_ID('tempdb..#tmp_sick_data') IS NOT NULL
            DROP TABLE #tmp_sick_data;

          IF OBJECT_ID('tempdb..#tmp_invg_id') IS NOT NULL
            DROP TABLE #tmp_invg_id;

          IF OBJECT_ID('tempdb..#tmp_processed_data') IS NOT NULL
            DROP TABLE #tmp_processed_data;

          IF OBJECT_ID('tempdb..#tmp_history_data') IS NOT NULL
            DROP TABLE #tmp_history_data;

          IF OBJECT_ID('tempdb..#tmp_old_data') IS NOT NULL
            DROP TABLE #tmp_old_data;

          IF OBJECT_ID('tempdb..#tmp_weekly_final_data') IS NOT NULL
            DROP TABLE #tmp_weekly_final_data;

          IF ISNULL(@P_Invoice_Group_Ids, '0') = '0'
              OR @P_Invoice_Group_Ids = ''
            SET @P_Invoice_Group_Ids = NULL;

          DECLARE @Sql NVARCHAR(MAX);
          DECLARE @P_Start_Date DATETIME;
          DECLARE @P_End_Date DATETIME;
          DECLARE @P_Last_Run_Date DATETIME;
          DECLARE @V_Prev_Data BIT;
          DECLARE @V_Cur_Data BIT;

          SET @P_Last_Run_Date = (SELECT MAX(last_run_date)
                                  FROM   CapsPay.Sick_Time_Accrual_Processed_Data
                                  WHERE  is_deleted = 0);

          IF @P_Rerun_Start_Date IS NOT NULL
             AND @P_Rerun_Start_Date != '0'
             AND @P_Rerun_Start_Date != ''
            SET @P_Start_Date = CONVERT(DATE, @P_Rerun_Start_Date);

          IF @P_Rerun_End_Date IS NOT NULL
             AND @P_Rerun_End_Date != '0'
             AND @P_Rerun_End_Date != ''
            SET @P_End_Date = CONVERT(DATE, @P_Rerun_End_Date);

          SET @P_SSN=IIF((@P_SSN = ''
                           OR @P_SSN = ' '), NULL, @P_SSN);

      /*below if condition is for rerunning invoice groups and date range, required*/
          --IF (@P_Invoice_Group_Ids IS NULL
          --    AND @P_Start_Date IS NOT NULL
          --    AND @P_End_Date IS NULL)
          --    OR (format(@P_End_Date, 'yyyy-MM-dd') < format(@P_Last_Run_Date, 'yyyy-MM-dd'))
          --  RETURN
          CREATE TABLE #tmp_invg_id
            (
               invoice_group_id BIGINT
            );

          SET @Sql = 'INSERT INTO #tmp_invg_id Select '
                     + REPLACE( @P_Invoice_Group_Ids, ',', ' UNION ALL Select ' );

          EXEC sys.sp_executesql
            @Sql;

          CREATE TABLE #tmp_tch_id
            (
               timecard_header_id     BIGINT,
               invoice_group_id       BIGINT,
               is_sick_time_processed BIT
            );

          DECLARE @V_Day_Number INT = 0;

          SET @V_Day_Number = DATEPART(DAYOFYEAR, GETDATE());

          CREATE TABLE #tmp_paysheet
            (
               pay_sheet_id           BIGINT,
               eor_employee_id        BIGINT,
               pay_date               DATE,
               invoice_group_id       BIGINT,
               client_id              BIGINT,
               eor_id                 TINYINT,
               is_sick_time_processed BIT
            );

          INSERT INTO #tmp_paysheet
          SELECT     DISTINCT
                     ps.pay_sheet_id,
                     ps.eor_employee_id,
                     ps.pay_date,
                     ps.invoice_group_id,
                     invg.client_id,
                     invg.eor_id,
                     0 AS is_sick_time_processed
          FROM       CapsPay.Ps_Pay_Sheet ps
          INNER JOIN CapsPay.Pr_Invoice_Group invg ON invg.invoice_group_id = ps.invoice_group_id
                                                      AND invg.is_deleted = 0
          WHERE      (@P_Invoice_Group_Ids IS NULL
                      AND ((@P_Start_Date IS NULL
                            AND (ps.pay_date BETWEEN FORMAT(GETDATE() - 7, 'yyyy-MM-dd') AND FORMAT(GETDATE(), 'yyyy-MM-dd')))
                            OR (@P_Start_Date IS NOT NULL
                                AND (ps.pay_date BETWEEN FORMAT(@P_Start_Date, 'yyyy-MM-dd') AND FORMAT(@P_End_Date, 'yyyy-MM-dd')))))
                     AND ps.is_deleted = 0
                     AND invg.is_sent_to_accounting = 1
                     AND (@P_SSN IS NULL
                           OR ps.ssn = @P_SSN)
          UNION ALL
          SELECT     DISTINCT
                     ps.pay_sheet_id,
                     ps.eor_employee_id,
                     ps.pay_date,
                     ps.invoice_group_id,
                     invg.client_id,
                     invg.eor_id,
                     0 AS is_sick_time_processed
          FROM       CapsPay.Ps_Pay_Sheet ps
          INNER JOIN CapsPay.Pr_Invoice_Group invg ON invg.invoice_group_id = ps.invoice_group_id
                                                      AND invg.is_deleted = 0
          WHERE      ps.invoice_group_id IN (SELECT *
                                             FROM   #tmp_invg_id)
                     AND ps.is_deleted = 0
                     AND invg.is_sent_to_accounting = 1
                     AND (@P_SSN IS NULL
                           OR ps.ssn = @P_SSN)

          SELECT sph.client_id,
                 sph.eor_employee_id,
                 sph.rule_id,
                 MAX(sph.last_worked_date) AS Last_Worked_Date
          INTO   #tmp_hist
          FROM   CapsPay.Sick_Time_Accrual_Processed_History_Data sph
          WHERE  sph.is_deleted = 0
          GROUP  BY
            sph.client_id,
            sph.eor_employee_id,
            sph.rule_id;

          SELECT *
          INTO   #tmp_prev_hours
          FROM   (SELECT sp.client_id,
                         sp.rule_id,
                         ps.eor_employee_id,
                         sp.total_worked_hours
                  FROM   CapsPay.Sick_Time_Accrual_Processed_Data sp
                  JOIN   #tmp_paysheet ps ON ps.eor_employee_id = sp.eor_employee_id
                                             AND ps.client_id = sp.client_id
                  WHERE  sp.total_worked_hours != 0
                  UNION ALL
                  SELECT sp.client_id,
                         a.rule_id,
                         a.eor_employee_id,
                         sp.total_worked_hours
                  FROM   CapsPay.Sick_Time_Accrual_Caps_Weekly_Data sp
                  JOIN   (SELECT spw.client_id,
                                 spw.eor_employee_id,
                                 sr.rule_id,
                                 MAX(spw.accrual_data_id) AS Accrual_Data_Id
                          FROM   CapsPay.Sick_Time_Accrual_Caps_Weekly_Data spw
                          JOIN   #tmp_paysheet ps ON ps.client_id = spw.client_id
                                                     AND ps.eor_employee_id = spw.eor_employee_id
                          JOIN   CapsPay.Sick_Time_Accrual_Rule sr ON sr.state = spw.work_state
                                                                      AND sr.city = spw.city
                          JOIN   CapsPay.Sick_Time_Accrual_Processed_Data spa ON spa.eor_employee_id = spw.eor_employee_id
                                                                                 AND spa.client_id = spw.client_id
                                                                                 AND spa.rule_id = sr.rule_id
                          WHERE  spa.total_worked_hours = 0
                                 AND spw.total_worked_hours != 0
                          GROUP  BY
                           spw.client_id,
                           spw.eor_employee_id,
                           sr.rule_id) AS a ON a.accrual_data_id = sp.accrual_data_id) AS b;

          SELECT ISNULL(cur.client_id, hist.client_id) AS Client_Id,
                 ISNULL(cur.eor_employee_id, hist.eor_employee_id) AS Eor_Employee_Id,
                 ISNULL(cur.first_start_date, CONVERT(DATE, GETDATE())) AS first_start_date,
                 hist.last_worked_date,
                 cur.rule_id,
                 DATEDIFF(DAY, hist.last_worked_date, ISNULL(cur.first_start_date, CONVERT(DATE, GETDATE()))) AS dg
          INTO   #tmp_for_rehiregapcheck
          FROM   #tmp_hist AS hist
          JOIN   (SELECT     ig.client_id,
                             ps.eor_employee_id,
                             sickRule.rule_id,
                             MIN(tcg.work_start_date) AS first_start_date
                  FROM       CapsPay.Ps_Pay_Sheet ps
                  JOIN       #tmp_paysheet sheet ON ps.pay_sheet_id = sheet.pay_sheet_id
                  JOIN       CapsPay.Pr_Invoice_Group ig ON ig.invoice_group_id = ps.invoice_group_id
                                                            AND ig.is_deleted = 0
                  JOIN       CapsPay.Tc_Timecard_Header tch ON tch.pay_sheet_id = ps.pay_sheet_id
                                                               AND tch.is_deleted = 0
                  JOIN       CapsPay.Tc_Timecard_Gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                              AND tcg.is_deleted = 0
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
                  LEFT JOIN  CapsPay.Sick_Time_Accrual_Rule sickRule ON sickRule.state = tcg.work_state
                                                                        AND sickRule.is_deleted = 0
                                                                        AND (ISNULL(sickRule.city, '') = ISNULL(map.city, '')
                                                                              OR ISNULL(sickRule.city, '') = '')
                                                                        AND sickRule.is_deleted = 0
                                                                        AND sickrule.is_active = 1
                  WHERE      ps.is_deleted = 0
                             AND ig.is_sent_to_accounting = 1
                             AND (@P_SSN IS NULL
                                   OR ps.ssn = @P_SSN)
                  GROUP      BY
                   ig.client_id,
                   ps.eor_employee_id,
                   sickRule.rule_id) cur ON cur.client_id = hist.client_id
                                            AND cur.eor_employee_id = hist.eor_employee_id
                                            AND cur.rule_id = hist.rule_id

          DECLARE @yeprocess BIT = 0;

          SET @yeprocess=CASE
                           WHEN YEAR(@P_Last_Run_Date) + 1 = YEAR(GETDATE()) THEN
                             1
                           ELSE
                             0
                         END

          /*enable above condition for the variable @yeprocess for automated runs in production. And remove default value of the varialble*/
          IF @yeprocess = 1
            BEGIN
                UPDATE CapsPay.Sick_Time_Accrual_Processed_Data
                SET    last_run_date = GETDATE(),
                       prev_year_sick_time_available = IIF(t2.is_balance_carry_over = 1
                                                           AND t2.balance_carry_over_cap > 0
                                                           AND ((CASE
                                                                   WHEN pt.dg IS NULL
                                                                        AND YEAR(hist.last_worked_date) = YEAR(GETDATE()) - 1 THEN
                                                                     DATEDIFF(DAY, hist.last_worked_date, CONVERT(DATE, GETDATE()))
                                                                   ELSE
                                                                     ISNULL(pt.dg, t2.rehired_days + 1)
                                                                 END <= t2.rehired_days)
                                                                 OR t2.is_carry_on_rehire = 0), (CASE
                                                                                                   WHEN (t1.total_sick_time_availble
                                                                                                         + t1.prev_year_sick_time_available - t1.total_sick_time_taken) >= t2.max_accrual_per_year
                                                                                                        AND t2.max_accrual_per_year > 0 THEN
                                                                                                     IIF(t2.max_accrual_per_year >= t2.balance_carry_over_cap, t2.balance_carry_over_cap,
                                                                                                     t2.max_accrual_per_year)
                                                                                                   WHEN (t1.total_sick_time_availble
                                                                                                         + t1.prev_year_sick_time_available - t1.total_sick_time_taken) >= t2.balance_carry_over_cap
                                                                                                 THEN
                                                                                                     t2.balance_carry_over_cap
                                                                                                   ELSE
                                                                                                     (t1.total_sick_time_availble
                                                                                                      + t1.prev_year_sick_time_available - t1.total_sick_time_taken)
                                                                                                 END), 0),
                       total_worked_hours = 0,
                       total_sick_time_availble = 0,
                       total_sick_time_taken = 0
                FROM   CapsPay.Sick_Time_Accrual_Processed_Data t1
                       INNER JOIN CapsPay.Sick_Time_Accrual_Rule t2 ON t1.rule_id = t2.rule_id
                                                                       AND t2.is_deleted = 0
                                                                       AND t2.is_active = 1
                       LEFT JOIN #tmp_for_rehiregapcheck AS pt ON pt.eor_employee_id = t1.eor_employee_id
                                                                  AND pt.client_id = t1.client_id
                                                                  AND pt.rule_id = t1.rule_id
                       LEFT JOIN #tmp_hist hist ON hist.client_id = t1.client_id
                                                   AND hist.eor_employee_id = t1.eor_employee_id
                                                   AND t2.is_deleted = 0
                                                   AND t1.is_deleted = 0
                WHERE  EXISTS(SELECT 1
                              FROM   capspay.Eo_Eor_Employee emp
                              JOIN   capspay.Eo_Eor_Employee_Master empm ON emp.eor_employee_master_id = empm.eor_employee_master_id
                                                                            AND empm.is_deleted = 0
                              WHERE  t1.eor_employee_id = emp.eor_employee_id
                                     AND emp.is_deleted = 0
                                     AND (@P_SSN IS NULL
                                           OR empm.ssn = @P_SSN))

                UPDATE sickproc
                SET    sickproc.Is_Eligible = 0
                FROM   CapsPay.Sick_Time_Accrual_Processed_Data AS sickproc
                       JOIN (SELECT DISTINCT
                                    sp.client_id,
                                    sp.eor_employee_id,
                                    sp.rule_id
                             FROM   CapsPay.Sick_Time_Accrual_Processed_Data sp
                             JOIN   CapsPay.Sick_Time_Accrual_Rule sr ON sr.rule_id = sp.rule_id
                                                                         AND sr.is_deleted = 0
                                                                         AND sr.is_active = 1
                             WHERE  NOT EXISTS (SELECT 1
                                                FROM   #tmp_for_rehiregapcheck ps
                                                WHERE  sp.eor_employee_id = ps.eor_employee_id
                                                       AND ps.rule_id = sp.rule_id)
                                    AND DATEDIFF(DAY, sp.last_worked_date, ISNULL(IIF(YEAR(@P_End_Date) = YEAR(GETDATE()), GETDATE(), @P_End_Date), CONVERT(DATE, GETDATE()))) > sr.rehired_days
                                    AND sr.is_carry_on_rehire = 1
                                    AND EXISTS(SELECT 1
                                               FROM   capspay.Eo_Eor_Employee emp
                                               JOIN   capspay.Eo_Eor_Employee_Master empm ON emp.eor_employee_master_id = empm.eor_employee_master_id
                                                                                             AND empm.is_deleted = 0
                                               WHERE  sp.eor_employee_id = emp.eor_employee_id -- TODO : check this Condition compared to Stage
                                                      AND emp.is_deleted = 0
                                                      AND (@P_SSN IS NULL
                                                            OR empm.ssn = @P_SSN))) AS a ON a.client_id = sickproc.client_id
                                                                                            AND a.eor_employee_id = sickproc.eor_employee_id
                                                                                            AND a.rule_id = sickproc.rule_id
                WHERE  sickproc.is_eligible = 1;
            END;

          INSERT INTO #tmp_tch_id
          SELECT DISTINCT
                 tch.timecard_header_id,
                 ps.invoice_group_id,
                 tch.is_sick_time_processed
          FROM   CapsPay.Tc_Timecard_Header tch
          JOIN   #tmp_paysheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                     AND ps.eor_employee_id = tch.eor_employee_id
          WHERE  tch.is_deleted = 0;

          /*
          UPDATE tch
          SET    tch.Is_Sick_Time_Processed = 0
          FROM   CapsPay.Tc_Timecard_Header tch
                 JOIN #tmp_tch_id tchid ON tchid.timecard_header_id = tch.Timecard_Header_Id;*/
          SET @V_Prev_Data = CASE
                               WHEN EXISTS (SELECT 1
                                            FROM   #tmp_tch_id tch
                                            JOIN   CapsPay.Tc_Timecard_Gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                                                    AND tcg.is_deleted = 0
                                            JOIN   CapsPay.Ps_Pay_Sheet ps ON ps.invoice_group_id = tch.invoice_group_id
                                                                              AND ps.is_deleted = 0
                                            WHERE  YEAR(tcg.work_start_date) = YEAR(ISNULL(@P_Start_Date, ps.pay_date)) - 1
                                                   AND YEAR(ISNULL(@P_Start_Date, ps.pay_date)) - 1 >= 2014) THEN
                                 1
                               ELSE
                                 0
                             END;
          SET @V_Cur_Data = CASE
                              WHEN EXISTS (SELECT 1
                                           FROM   #tmp_tch_id tch
                                           JOIN   CapsPay.Tc_Timecard_Gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                                                   AND tcg.is_deleted = 0
                                           JOIN   CapsPay.Ps_Pay_Sheet ps ON ps.invoice_group_id = tch.invoice_group_id
                                                                             AND ps.is_deleted = 0
                                           WHERE  YEAR(tcg.work_start_date) = YEAR(ISNULL(@P_Start_Date, ps.pay_date))) THEN
                                1
                              ELSE
                                0
                            END;

          SELECT MIN(ps.pay_date) AS minpaiddate,
                 MAX(ps.pay_date) AS maxpaiddate
          INTO   #tmp_igpaydates
          FROM   #tmp_paysheet tch
          JOIN   CapsPay.Ps_Pay_Sheet ps ON ps.invoice_group_id = tch.invoice_group_id
                                            AND ps.is_deleted = 0;

          DECLARE @minpaiddate DATE;
          DECLARE @maxpaiddate DATE;

          SELECT @minpaiddate = minpaiddate,
                 @maxpaiddate = maxpaiddate
          FROM   #tmp_igpaydates;

          DECLARE @i INT = 1;

          CREATE TABLE #tmpyear
            (
               curyear   INT,
               preyear   INT,
               iteration INT,
               prev_data BIT
            );

          IF (@V_Prev_Data = 1)
            BEGIN
                WHILE (@i <= CASE
                               WHEN @V_Prev_Data = 1
                                    AND @V_Cur_Data = 1 THEN
                                 2
                               ELSE
                                 1
                             END)
                  BEGIN
                      INSERT #tmpyear
                      SELECT YEAR(ISNULL(@P_Start_Date, @maxpaiddate)),
                             YEAR(ISNULL(@P_Start_Date, @minpaiddate)) - 1,
                             @i,
                             1;

                      -- Load weekly data
                      EXECUTE [CapsPay].[usp_get_sick_time_data_for_weekly_processing]
                        @P_Invoice_Group_Ids,
                        @P_Rerun_Start_Date,
                        @P_Rerun_End_Date;

                      EXECUTE [CapsPay].[usp_sick_time_calculations]
                        @P_Invoice_Group_Ids,
                        @P_Rerun_Start_Date,
                        @P_Rerun_End_Date;

                      TRUNCATE TABLE #tmpyear;

                      SET @i = @i + 1;
                  END;
            END;
          ELSE
            BEGIN
                INSERT #tmpyear
                SELECT YEAR(ISNULL(@P_Start_Date, @maxpaiddate)),
                       YEAR(ISNULL(@P_Start_Date, @minpaiddate)) - 1,
                       2,
                       0; --sending iteration as 2 by default as the data is of current year
                -- Load weekly data
                EXECUTE [CapsPay].[usp_get_sick_time_data_for_weekly_processing]
                  @P_Invoice_Group_Ids,
                  @P_Rerun_Start_Date,
                  @P_Rerun_End_Date;

                EXECUTE [CapsPay].[usp_sick_time_calculations]
                  @P_Invoice_Group_Ids,
                  @P_Rerun_Start_Date,
                  @P_Rerun_End_Date;
            END;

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
          WHERE  tch.is_deleted = 0;

          COMMIT TRAN sick;
      END TRY

      BEGIN CATCH
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
||||||| parent of 12e3f45b33... re #3711 Changed Code for Max accrual Per year
          IF @@TRANCOUNT > 0
            ROLLBACK TRAN sick;

=======
          IF @@TRANCOUNT > 0
            ROLLBACK TRAN sick;

>>>>>>> 12e3f45b33... re #3711 Changed Code for Max accrual Per year
||||||| parent of c4ef3c3c65... re #3714 Added Transaction 
=======
          IF @@TRANCOUNT > 0
            ROLLBACK;

>>>>>>> c4ef3c3c65... re #3714 Added Transaction 
||||||| parent of f219e39a9a... re #3714 Added Transaction 
=======
          IF @@TRANCOUNT > 0
            ROLLBACK;

>>>>>>> f219e39a9a... re #3714 Added Transaction 
          THROW;
      END CATCH;
  END; 
>>>>>>> d8978f29f0... re #3711 Fixed Client Sick Time Balance Carry over 
