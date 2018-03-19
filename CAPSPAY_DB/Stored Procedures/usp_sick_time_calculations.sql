SET ANSI_NULLS ON;

GO

SET QUOTED_IDENTIFIER ON;

GO

<<<<<<< HEAD
<<<<<<< HEAD
CREATE PROCEDURE [CapsPay].[usp_sick_time_calculations] @P_Invoice_Group_Ids VARCHAR(MAX),
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
                                                       @P_Rerun_Start_Date  VARCHAR(100),
                                                       @P_Rerun_End_Date    VARCHAR(100)
||||||| parent of f806484955... re #3711 changes For Client Sick time Rule
CREATE PROCEDURE [CapsPay].[usp_sick_time_calculations]
    @P_Invoice_Group_Ids VARCHAR(MAX) ,	
    @P_Rerun_Start_Date VARCHAR(100) ,
    @P_Rerun_End_Date VARCHAR(100)
=======
CREATE PROCEDURE [CapsPay].[usp_sick_time_calculations] @P_Invoice_Group_Ids VARCHAR(MAX),
                                                        @P_Rerun_Start_Date  VARCHAR(100),
                                                        @P_Rerun_End_Date    VARCHAR(100)
>>>>>>> f806484955... re #3711 changes For Client Sick time Rule
||||||| parent of dc552251da... re #3711 changes For Client Sick time Rule
CREATE PROCEDURE [CapsPay].[usp_sick_time_calculations]
    @P_Invoice_Group_Ids VARCHAR(MAX) ,	
    @P_Rerun_Start_Date VARCHAR(100) ,
    @P_Rerun_End_Date VARCHAR(100)
=======
CREATE PROCEDURE [CapsPay].[usp_sick_time_calculations] @P_Invoice_Group_Ids VARCHAR(MAX),
                                                        @P_Rerun_Start_Date  VARCHAR(100),
                                                        @P_Rerun_End_Date    VARCHAR(100)
>>>>>>> dc552251da... re #3711 changes For Client Sick time Rule
||||||| parent of 12e3f45b33... re #3711 Changed Code for Max accrual Per year
                                                       @P_Rerun_Start_Date  VARCHAR(100),
                                                       @P_Rerun_End_Date    VARCHAR(100)
=======
                                                        @P_Rerun_Start_Date  VARCHAR(100),
                                                        @P_Rerun_End_Date    VARCHAR(100)
>>>>>>> 12e3f45b33... re #3711 Changed Code for Max accrual Per year
||||||| parent of 61cc685dfd... re #3711 Changed Code for Max accrual Per year
                                                       @P_Rerun_Start_Date  VARCHAR(100),
                                                       @P_Rerun_End_Date    VARCHAR(100)
=======
                                                        @P_Rerun_Start_Date  VARCHAR(100),
                                                        @P_Rerun_End_Date    VARCHAR(100)
>>>>>>> 61cc685dfd... re #3711 Changed Code for Max accrual Per year
||||||| parent of bd4729fe5d... re 3711 changes for hot fixes
                                                        @P_Rerun_Start_Date  VARCHAR(100),
                                                        @P_Rerun_End_Date    VARCHAR(100)
=======
                                                       @P_Rerun_Start_Date  VARCHAR(100),
                                                       @P_Rerun_End_Date    VARCHAR(100)
>>>>>>> bd4729fe5d... re 3711 changes for hot fixes
||||||| parent of cbfb86a188... re 3711 changes for hot fixes
                                                        @P_Rerun_Start_Date  VARCHAR(100),
                                                        @P_Rerun_End_Date    VARCHAR(100)
=======
                                                       @P_Rerun_Start_Date  VARCHAR(100),
                                                       @P_Rerun_End_Date    VARCHAR(100)
>>>>>>> cbfb86a188... re 3711 changes for hot fixes
||||||| parent of c4ef3c3c65... re #3714 Added Transaction 
                                                        @P_Rerun_Start_Date  VARCHAR(100),
                                                        @P_Rerun_End_Date    VARCHAR(100)
=======
                                                       @P_Rerun_Start_Date  VARCHAR(100),
                                                       @P_Rerun_End_Date    VARCHAR(100)
>>>>>>> c4ef3c3c65... re #3714 Added Transaction 
||||||| parent of f219e39a9a... re #3714 Added Transaction 
                                                        @P_Rerun_Start_Date  VARCHAR(100),
                                                        @P_Rerun_End_Date    VARCHAR(100)
=======
                                                       @P_Rerun_Start_Date  VARCHAR(100),
                                                       @P_Rerun_End_Date    VARCHAR(100)
>>>>>>> f219e39a9a... re #3714 Added Transaction 
AS
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

<<<<<<< HEAD
<<<<<<< HEAD
  BEGIN
      DECLARE @V_Row_Count INT = 0;
      DECLARE @V_Week_number INT = 0;

      IF OBJECT_ID('tempdb..#tmp_int_data') IS NOT NULL
        TRUNCATE TABLE #tmp_int_data;

      -- Get Employee Weekly Work Details
      SELECT *,
             ROW_NUMBER()
               OVER (
                 ORDER BY a.eoremployeeid, a.clientid ) AS rowNumber
      INTO   #tmp_int_data
<<<<<<< HEAD
<<<<<<< HEAD
      FROM   (SELECT     DISTINCT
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
                         COALESCE(t4.max_accrual_per_year, t3.max_accrual_per_year, 0) AS max_accrual_per_year,
                         t1.processed_week_number AS Processed_Week_Number,
                         t1.employee_work_days AS currentWorkDays
              FROM       CapsPay.Sick_Time_Accrual_Caps_Weekly_Data t1
              INNER JOIN CapsPay.Sick_Time_Accrual_Rule srle ON t1.work_state = srle.state
                                                                AND COALESCE(t1.city, '') = COALESCE(srle.city, '')
                                                                AND srle.is_deleted = 0
                                                                AND srle.is_active = 1
              LEFT JOIN  CapsPay.Client_Sick_Time_Accrual_Rule t3 ON t1.client_id = t3.client_id
                                                                     AND srle.rule_id = t3.sick_time_rule_id
                                                                     AND t3.is_deleted = 0
                                                                     AND t3.is_active = 1
              LEFT JOIN  CapsPay.Client_Employee_Sick_Time_Accrual t4 ON t4.client_id = t1.client_id
                                                                         AND t4.eor_employee_id = t1.eor_employee_id
                                                                         AND srle.rule_id = t4.sick_time_rule_id
                                                                         AND t4.is_apply_sick_time = 1
                                                                         AND t4.is_deleted = 0
              LEFT JOIN  CapsPay.Sick_Time_Accrual_Processed_Data t2 ON t1.client_id = t2.client_id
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
              WHERE      t1.is_processed = 0
                         AND t1.is_deleted = 0
                         AND YEAR(t1.last_worked_date) = (SELECT CASE
                                                                   WHEN iteration = 1
                                                                        AND prev_data = 1 THEN
                                                                     preyear
                                                                   ELSE
                                                                     curyear
                                                                 END
                                                          FROM   #tmpyear)) AS a;
||||||| parent of 4c23e4b666... re #3711 Fixed Front load hours Issues and balance Carry over
      FROM   (SELECT    DISTINCT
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
                        COALESCE(t4.max_accrual_per_year, t3.max_accrual_per_year, 0) AS max_accrual_per_year,
                        t1.processed_week_number AS Processed_Week_Number,
                        t1.employee_work_days AS currentWorkDays
              FROM      CapsPay.Sick_Time_Accrual_Caps_Weekly_Data t1
              LEFT JOIN CapsPay.Client_Sick_Time_Accrual_Rule t3 ON t1.client_id = t3.client_id
                                                                    AND t3.is_deleted = 0
                                                                    AND t3.is_active = 1
              LEFT JOIN CapsPay.Client_Employee_Sick_Time_Accrual t4 ON t4.client_id = t1.client_id
                                                                        AND t4.eor_employee_id = t1.eor_employee_id
                                                                        AND t4.is_deleted = 0
              LEFT JOIN CapsPay.Sick_Time_Accrual_Processed_Data t2 ON t1.client_id = t2.client_id
                                                                       AND t2.is_deleted = 0
                                                                       AND t1.eor_employee_id = t2.eor_employee_id
                                                                       AND t1.work_state = t2.work_state
                                                                       AND COALESCE(t1.city, '') = COALESCE(t2.city, '')
                                                                       AND t2.last_worked_date <= t1.last_worked_date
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
                                                         FROM   #tmpyear)) AS a;
=======
      FROM   (SELECT     DISTINCT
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
                         COALESCE(t4.max_accrual_per_year, t3.max_accrual_per_year, 0) AS max_accrual_per_year,
                         t1.processed_week_number AS Processed_Week_Number,
                         t1.employee_work_days AS currentWorkDays
              FROM       CapsPay.Sick_Time_Accrual_Caps_Weekly_Data t1
              INNER JOIN CapsPay.Sick_Time_Accrual_Rule srle ON t1.work_state = srle.state
                                                                AND COALESCE(t1.city, '') = COALESCE(srle.city, '')
                                                                AND srle.is_deleted = 0
                                                                AND srle.is_active = 1
              LEFT JOIN  CapsPay.Client_Sick_Time_Accrual_Rule t3 ON t1.client_id = t3.client_id
                                                                     AND srle.rule_id = t3.sick_time_rule_id
                                                                     AND t3.is_deleted = 0
                                                                     AND t3.is_active = 1
              LEFT JOIN  CapsPay.Client_Employee_Sick_Time_Accrual t4 ON t4.client_id = t1.client_id
                                                                         AND t4.eor_employee_id = t1.eor_employee_id
                                                                         AND srle.rule_id = t4.sick_time_rule_id
                                                                         AND t4.is_apply_sick_time = 1
                                                                         AND t4.is_deleted = 0
              LEFT JOIN  CapsPay.Sick_Time_Accrual_Processed_Data t2 ON t1.client_id = t2.client_id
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
              WHERE      t1.is_processed = 0
                         AND t1.is_deleted = 0
                         AND YEAR(t1.last_worked_date) = (SELECT CASE
                                                                   WHEN iteration = 1
                                                                        AND prev_data = 1 THEN
                                                                     preyear
                                                                   ELSE
                                                                     curyear
                                                                 END
                                                          FROM   #tmpyear)) AS a;
>>>>>>> 4c23e4b666... re #3711 Fixed Front load hours Issues and balance Carry over
||||||| parent of ed189d6437... re #3711 Fixed Front load hours Issues and balance Carry over
      FROM   (SELECT    DISTINCT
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
                        COALESCE(t4.max_accrual_per_year, t3.max_accrual_per_year, 0) AS max_accrual_per_year,
                        t1.processed_week_number AS Processed_Week_Number,
                        t1.employee_work_days AS currentWorkDays
              FROM      CapsPay.Sick_Time_Accrual_Caps_Weekly_Data t1
              LEFT JOIN CapsPay.Client_Sick_Time_Accrual_Rule t3 ON t1.client_id = t3.client_id
                                                                    AND t3.is_deleted = 0
                                                                    AND t3.is_active = 1
              LEFT JOIN CapsPay.Client_Employee_Sick_Time_Accrual t4 ON t4.client_id = t1.client_id
                                                                        AND t4.eor_employee_id = t1.eor_employee_id
                                                                        AND t4.is_deleted = 0
              LEFT JOIN CapsPay.Sick_Time_Accrual_Processed_Data t2 ON t1.client_id = t2.client_id
                                                                       AND t2.is_deleted = 0
                                                                       AND t1.eor_employee_id = t2.eor_employee_id
                                                                       AND t1.work_state = t2.work_state
                                                                       AND COALESCE(t1.city, '') = COALESCE(t2.city, '')
                                                                       AND t2.last_worked_date <= t1.last_worked_date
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
                                                         FROM   #tmpyear)) AS a;
=======
      FROM   (SELECT     DISTINCT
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
                         COALESCE(t4.max_accrual_per_year, t3.max_accrual_per_year, 0) AS max_accrual_per_year,
                         t1.processed_week_number AS Processed_Week_Number,
                         t1.employee_work_days AS currentWorkDays
              FROM       CapsPay.Sick_Time_Accrual_Caps_Weekly_Data t1
              INNER JOIN CapsPay.Sick_Time_Accrual_Rule srle ON t1.work_state = srle.state
                                                                AND COALESCE(t1.city, '') = COALESCE(srle.city, '')
                                                                AND srle.is_deleted = 0
                                                                AND srle.is_active = 1
              LEFT JOIN  CapsPay.Client_Sick_Time_Accrual_Rule t3 ON t1.client_id = t3.client_id
                                                                     AND srle.rule_id = t3.sick_time_rule_id
                                                                     AND t3.is_deleted = 0
                                                                     AND t3.is_active = 1
              LEFT JOIN  CapsPay.Client_Employee_Sick_Time_Accrual t4 ON t4.client_id = t1.client_id
                                                                         AND t4.eor_employee_id = t1.eor_employee_id
                                                                         AND srle.rule_id = t4.sick_time_rule_id
                                                                         AND t4.is_apply_sick_time = 1
                                                                         AND t4.is_deleted = 0
              LEFT JOIN  CapsPay.Sick_Time_Accrual_Processed_Data t2 ON t1.client_id = t2.client_id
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
              WHERE      t1.is_processed = 0
                         AND t1.is_deleted = 0
                         AND YEAR(t1.last_worked_date) = (SELECT CASE
                                                                   WHEN iteration = 1
                                                                        AND prev_data = 1 THEN
                                                                     preyear
                                                                   ELSE
                                                                     curyear
                                                                 END
                                                          FROM   #tmpyear)) AS a;
>>>>>>> ed189d6437... re #3711 Fixed Front load hours Issues and balance Carry over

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
             MAX(employeeworkdays) AS employeeWorkDays,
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
             t1.max_accrual_per_year,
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

<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
      SELECT    CONVERT(DECIMAL(18, 6), empDetail.workedhours) AS workedhours,
                CONVERT(DECIMAL(18, 6), empDetail.partialhours) AS partialHours,
                ISNULL(clsick.accrual_rate, sick.accrual_rate) AS accrual_rate,
                ISNULL(clsick.accrual_min_hours, sick.accrual_min_hours) AS accrual_min_hours,
                CONVERT(DECIMAL(18, 6), empDetail.totalsicktimeavailable) AS totalSickTimeAvailable,
                CONVERT(DECIMAL(18, 6), empDetail.prevyearsicktimeavailable) AS prevYearSickTimeAvailable,
                COALESCE(empSick.max_accrual_per_year, clsick.max_accrual_per_year, sick.max_accrual_per_year) AS max_accrual_per_year,
                --  sick.Max_Accrual_Per_Year ,
                sick.rule_id,
                empDetail.eoremployeeid,
                empDetail.clientid,
                empDetail.workstate,
                sick.city,
                CONVERT(DECIMAL(18, 6), empDetail.emptotalworkedhrs) AS empTotalWorkedHrs,
                empDetail.currentworkdays AS currentWorkDays,
                ISNULL(clsick.is_carry_on_rehire, sick.is_carry_on_rehire) AS is_carry_on_rehire,
                ISNULL(clsick.rehired_days, sick.rehired_days) AS rehired_days,
                ISNULL(clsick.employee_min_work_hours, sick.employee_min_work_hours) AS employee_min_work_hours,
                ISNULL(clsick.employee_min_work_days, sick.employee_min_work_days) AS employee_min_work_days,
                ISNULL(clsick.wait_period_days, sick.wait_period_days) AS wait_period_days,
                CASE
                  WHEN EXISTS (SELECT 1
                               FROM   #tmpyear
                               WHERE  iteration = 1
                                      AND prev_data = 1)
                        OR YEAR(empDetail.lastworkeddate) != YEAR(GETDATE()) THEN
                    0
                  ELSE
                    COALESCE(empSick.front_load_hours, clsick.front_load_all_employees, 0)
                END AS Front_Load_Hours
||||||| parent of 4c23e4b666... re #3711 Fixed Front load hours Issues and balance Carry over
      SELECT    /*CONVERT(DECIMAL(18,6),empDetail.totalWorkedHours) +*/ CONVERT(DECIMAL(18, 6), empDetail.workedhours) AS workedhours,
                                                                        CONVERT(DECIMAL(18, 6), empDetail.partialhours) AS partialHours,
                                                                        ISNULL(clsick.accrual_rate, sick.accrual_rate) AS accrual_rate,
                                                                        ISNULL(clsick.accrual_min_hours, sick.accrual_min_hours) AS accrual_min_hours,
                                                                        CONVERT(DECIMAL(18, 6), empDetail.totalsicktimeavailable) AS totalSickTimeAvailable,
                                                                        CONVERT(DECIMAL(18, 6), empDetail.prevyearsicktimeavailable) AS prevYearSickTimeAvailable,
                                                                        COALESCE(empSick.max_accrual_per_year, clsick.max_accrual_per_year, sick.max_accrual_per_year) AS max_accrual_per_year,
                                                                        --  sick.Max_Accrual_Per_Year ,
                                                                        sick.rule_id,
                                                                        empDetail.eoremployeeid,
                                                                        empDetail.clientid,
                                                                        empDetail.workstate,
                                                                        sick.city,
                                                                        CONVERT(DECIMAL(18, 6), empDetail.emptotalworkedhrs) AS empTotalWorkedHrs,
                                                                        empDetail.currentworkdays AS currentWorkDays,
                                                                        ISNULL(clsick.is_carry_on_rehire, sick.is_carry_on_rehire) AS is_carry_on_rehire,
                                                                        ISNULL(clsick.rehired_days, sick.rehired_days) AS rehired_days,
                                                                        ISNULL(clsick.employee_min_work_hours, sick.employee_min_work_hours) AS employee_min_work_hours,
                                                                        ISNULL(clsick.employee_min_work_days, sick.employee_min_work_days) AS employee_min_work_days,
                                                                        ISNULL(clsick.wait_period_days, sick.wait_period_days) AS wait_period_days,
<<<<<<< HEAD
                                                                        COALESCE(empSick.front_load_hours, clsick.front_load_all_employees, 0) AS Front_Load_Hours
=======
      SELECT    /*CONVERT(DECIMAL(18,6),empDetail.totalWorkedHours) +*/ CONVERT(DECIMAL(18, 6), empDetail.workedhours) AS workedhours,
                                                                        CONVERT(DECIMAL(18, 6), empDetail.partialhours) AS partialHours,
                                                                        ISNULL(clsick.accrual_rate, sick.accrual_rate) AS accrual_rate,
                                                                        ISNULL(clsick.accrual_min_hours, sick.accrual_min_hours) AS accrual_min_hours,
                                                                        CONVERT(DECIMAL(18, 6), empDetail.totalsicktimeavailable) AS totalSickTimeAvailable,
                                                                        CONVERT(DECIMAL(18, 6), empDetail.prevyearsicktimeavailable) AS prevYearSickTimeAvailable,
                                                                        COALESCE(empSick.max_accrual_per_year, clsick.max_accrual_per_year, sick.max_accrual_per_year) AS max_accrual_per_year,
                                                                        --  sick.Max_Accrual_Per_Year ,
                                                                        sick.rule_id,
                                                                        empDetail.eoremployeeid,
                                                                        empDetail.clientid,
                                                                        empDetail.workstate,
                                                                        sick.city,
                                                                        CONVERT(DECIMAL(18, 6), empDetail.emptotalworkedhrs) AS empTotalWorkedHrs,
                                                                        empDetail.currentworkdays AS currentWorkDays,
                                                                        ISNULL(clsick.is_carry_on_rehire, sick.is_carry_on_rehire) AS is_carry_on_rehire,
                                                                        ISNULL(clsick.rehired_days, sick.rehired_days) AS rehired_days,
                                                                        ISNULL(clsick.employee_min_work_hours, sick.employee_min_work_hours) AS employee_min_work_hours,
                                                                        ISNULL(clsick.employee_min_work_days, sick.employee_min_work_days) AS employee_min_work_days,
                                                                        ISNULL(clsick.wait_period_days, sick.wait_period_days) AS wait_period_days,
                                                                        CASE
                                                                          WHEN EXISTS (SELECT 1
                                                                                       FROM   #tmpyear
                                                                                       WHERE  iteration = 1
                                                                                              AND prev_data = 1) THEN
                                                                            0
                                                                          ELSE
                                                                            COALESCE(empSick.front_load_hours, clsick.front_load_all_employees, 0)
                                                                        END AS Front_Load_Hours
>>>>>>> 4c23e4b666... re #3711 Fixed Front load hours Issues and balance Carry over
||||||| parent of ed189d6437... re #3711 Fixed Front load hours Issues and balance Carry over
                                                                        COALESCE(empSick.front_load_hours, clsick.front_load_all_employees, 0) AS Front_Load_Hours
=======
                                                                        CASE
                                                                          WHEN EXISTS (SELECT 1
                                                                                       FROM   #tmpyear
                                                                                       WHERE  iteration = 1
                                                                                              AND prev_data = 1) THEN
                                                                            0
                                                                          ELSE
                                                                            COALESCE(empSick.front_load_hours, clsick.front_load_all_employees, 0)
                                                                        END AS Front_Load_Hours
>>>>>>> ed189d6437... re #3711 Fixed Front load hours Issues and balance Carry over
||||||| parent of c4ef3c3c65... re #3714 Added Transaction 
      SELECT    /*CONVERT(DECIMAL(18,6),empDetail.totalWorkedHours) +*/ CONVERT(DECIMAL(18, 6), empDetail.workedhours) AS workedhours,
                                                                        CONVERT(DECIMAL(18, 6), empDetail.partialhours) AS partialHours,
                                                                        ISNULL(clsick.accrual_rate, sick.accrual_rate) AS accrual_rate,
                                                                        ISNULL(clsick.accrual_min_hours, sick.accrual_min_hours) AS accrual_min_hours,
                                                                        CONVERT(DECIMAL(18, 6), empDetail.totalsicktimeavailable) AS totalSickTimeAvailable,
                                                                        CONVERT(DECIMAL(18, 6), empDetail.prevyearsicktimeavailable) AS prevYearSickTimeAvailable,
                                                                        COALESCE(empSick.max_accrual_per_year, clsick.max_accrual_per_year, sick.max_accrual_per_year) AS max_accrual_per_year,
                                                                        --  sick.Max_Accrual_Per_Year ,
                                                                        sick.rule_id,
                                                                        empDetail.eoremployeeid,
                                                                        empDetail.clientid,
                                                                        empDetail.workstate,
                                                                        sick.city,
                                                                        CONVERT(DECIMAL(18, 6), empDetail.emptotalworkedhrs) AS empTotalWorkedHrs,
                                                                        empDetail.currentworkdays AS currentWorkDays,
                                                                        ISNULL(clsick.is_carry_on_rehire, sick.is_carry_on_rehire) AS is_carry_on_rehire,
                                                                        ISNULL(clsick.rehired_days, sick.rehired_days) AS rehired_days,
                                                                        ISNULL(clsick.employee_min_work_hours, sick.employee_min_work_hours) AS employee_min_work_hours,
                                                                        ISNULL(clsick.employee_min_work_days, sick.employee_min_work_days) AS employee_min_work_days,
                                                                        ISNULL(clsick.wait_period_days, sick.wait_period_days) AS wait_period_days,
                                                                        CASE
                                                                          WHEN EXISTS (SELECT 1
                                                                                       FROM   #tmpyear
                                                                                       WHERE  iteration = 1
                                                                                              AND prev_data = 1) THEN
                                                                            0
                                                                          ELSE
                                                                            COALESCE(empSick.front_load_hours, clsick.front_load_all_employees, 0)
                                                                        END AS Front_Load_Hours
=======
      SELECT    CONVERT(DECIMAL(18, 6), empDetail.workedhours) AS workedhours,
                CONVERT(DECIMAL(18, 6), empDetail.partialhours) AS partialHours,
                ISNULL(clsick.accrual_rate, sick.accrual_rate) AS accrual_rate,
                ISNULL(clsick.accrual_min_hours, sick.accrual_min_hours) AS accrual_min_hours,
                CONVERT(DECIMAL(18, 6), empDetail.totalsicktimeavailable) AS totalSickTimeAvailable,
                CONVERT(DECIMAL(18, 6), empDetail.prevyearsicktimeavailable) AS prevYearSickTimeAvailable,
                COALESCE(empSick.max_accrual_per_year, clsick.max_accrual_per_year, sick.max_accrual_per_year) AS max_accrual_per_year,
                --  sick.Max_Accrual_Per_Year ,
                sick.rule_id,
                empDetail.eoremployeeid,
                empDetail.clientid,
                empDetail.workstate,
                sick.city,
                CONVERT(DECIMAL(18, 6), empDetail.emptotalworkedhrs) AS empTotalWorkedHrs,
                empDetail.currentworkdays AS currentWorkDays,
                ISNULL(clsick.is_carry_on_rehire, sick.is_carry_on_rehire) AS is_carry_on_rehire,
                ISNULL(clsick.rehired_days, sick.rehired_days) AS rehired_days,
                ISNULL(clsick.employee_min_work_hours, sick.employee_min_work_hours) AS employee_min_work_hours,
                ISNULL(clsick.employee_min_work_days, sick.employee_min_work_days) AS employee_min_work_days,
                ISNULL(clsick.wait_period_days, sick.wait_period_days) AS wait_period_days,
                CASE
                  WHEN EXISTS (SELECT 1
                               FROM   #tmpyear
                               WHERE  iteration = 1
                                      AND prev_data = 1) THEN
                    0
                  ELSE
                    COALESCE(empSick.front_load_hours, clsick.front_load_all_employees, 0)
                END AS Front_Load_Hours
>>>>>>> c4ef3c3c65... re #3714 Added Transaction 
      INTO      #tmp_sick_time_details
      FROM      CapsPay.Sick_Time_Accrual_Rule sick
      JOIN      #tmp_emp_weekly_work_details empDetail ON empDetail.workstate = sick.state
                                                          AND sick.is_deleted = 0
                                                          AND sick.is_active = 1
      LEFT JOIN CapsPay.Client_Sick_Time_Accrual_Rule clsick ON clsick.client_id = empDetail.clientid
                                                                AND clsick.sick_time_rule_id = sick.rule_id
                                                                AND clsick.is_active = 1
                                                                AND clsick.is_deleted = 0
                                                                AND clsick.effective_date <= empDetail.lastworkeddate
      LEFT JOIN CapsPay.Client_Employee_Sick_Time_Accrual empSick ON empSick.eor_employee_id = empDetail.eoremployeeid
                                                                     AND empSick.client_id = empDetail.clientid
                                                                     AND sick.rule_id = empSick.sick_time_rule_id
                                                                     AND empSick.is_apply_sick_time = 1
                                                                     AND empSick.is_deleted = 0
      WHERE     empDetail.workstate = sick.state
                AND empDetail.city = sick.city
                AND sick.is_deleted = 0
                AND sick.is_active = 1
                AND sick.effective_date <= GETDATE();

<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
      SELECT CASE
               WHEN MAX(t1.accrual_min_hours) > 0 THEN
                 (CONVERT(DECIMAL(18, 6), SUM(t1.workedhours)) / CONVERT(DECIMAL(18, 6), MAX(t1.accrual_min_hours))) * CONVERT(DECIMAL(18, 6), MAX(t1.accrual_rate))
               ELSE
                 0
             END AS Calculated_Sick_Time,
             CONVERT(DECIMAL(18, 6), MAX(t1.totalsicktimeavailable))
             + CONVERT(DECIMAL(18, 6), MAX(t1.prevyearsicktimeavailable)) AS Current_Total,
<<<<<<< HEAD
<<<<<<< HEAD
             t1.max_accrual_per_year AS max_accrual_per_year,
             t1.rule_id,
             t1.eoremployeeid,
             CONVERT(DECIMAL(18, 6), SUM(t1.workedhours)) AS workedhours,
             t1.clientid,
             t1.workstate,
             t1.city,
             CONVERT(DECIMAL(18, 6), SUM(t1.emptotalworkedhrs)) AS empTotalWorkedHrs,
             MAX(t1.currentworkdays) AS currentWorkDays
||||||| parent of b1a41211d3... re #3711 Fixed Client Sick Time Balance Carry over 
      SELECT /*CASE WHEN CONVERT(DECIMAL(18, 6), SUM(t1.workedhours)) >= CONVERT(
<<<<<<< HEAD
                                                                                                                          DECIMAL(18, 6) ,
                                                                                                                          MAX(t1.Accrual_Min_Hours)
                                                                                                                      ) THEN
                                                ( CONVERT(DECIMAL(18, 6), SUM(t1.workedhours))
                                                  / CONVERT(DECIMAL(18, 6), MAX(t1.Accrual_Min_Hours))
                                                )
                                                * CONVERT(DECIMAL(18, 6), MAX(t1.Accrual_Rate))
                                                          ELSE 0
                                                     END AS Calculated_Sick_Time ,*/ (CONVERT(DECIMAL(18, 6), SUM(t1.workedhours)) / CONVERT(DECIMAL(18, 6), MAX(t1.accrual_min_hours))) * CONVERT(
                                                                           DECIMAL(18, 6), MAX(t1.accrual_rate)) AS Calculated_Sick_Time,
                                                                               CONVERT(DECIMAL(18, 6), MAX(t1.totalsicktimeavailable))
                                                                               + CONVERT(DECIMAL(18, 6), MAX(t1.prevyearsicktimeavailable)) AS Current_Total,
                                                                               IIF(t1.max_accrual_per_year > 0, t1.max_accrual_per_year, t1.max_accrual_per_year) AS max_accrual_per_year,
                                                                               t1.rule_id,
                                                                               t1.eoremployeeid,
                                                                               CONVERT(DECIMAL(18, 6), SUM(t1.workedhours)) AS workedhours,
                                                                               t1.clientid,
                                                                               t1.workstate,
                                                                               t1.city,
                                                                               CONVERT(DECIMAL(18, 6), SUM(t1.emptotalworkedhrs)) AS empTotalWorkedHrs,
                                                                               MAX(t1.currentworkdays) AS currentWorkDays
=======
      SELECT /*CASE WHEN CONVERT(DECIMAL(18, 6), SUM(t1.workedhours)) >= CONVERT(
                                                                                                                                                              DECIMAL(18, 6) ,
                                                                                                                                                              MAX(t1.Accrual_Min_Hours)
                                                                                                                                                          ) THEN
                                                                                    ( CONVERT(DECIMAL(18, 6), SUM(t1.workedhours))
                                                                                      / CONVERT(DECIMAL(18, 6), MAX(t1.Accrual_Min_Hours))
                                                                                    )
                                                                                    * CONVERT(DECIMAL(18, 6), MAX(t1.Accrual_Rate))
                                                                                              ELSE 0
                                                                                         END AS Calculated_Sick_Time ,*/
      (CONVERT(DECIMAL(18, 6), SUM(t1.workedhours)) / CONVERT(DECIMAL(18, 6), MAX(t1.accrual_min_hours))) * CONVERT(DECIMAL(18, 6), MAX(t1.accrual_rate)) AS Calculated_Sick_Time,
      CONVERT(DECIMAL(18, 6), MAX(t1.totalsicktimeavailable))
      + CONVERT(DECIMAL(18, 6), MAX(t1.prevyearsicktimeavailable)) AS Current_Total,
      IIF(t1.max_accrual_per_year > 0, t1.max_accrual_per_year, t1.max_accrual_per_year) AS max_accrual_per_year,
      t1.rule_id,
      t1.eoremployeeid,
      CONVERT(DECIMAL(18, 6), SUM(t1.workedhours)) AS workedhours,
      t1.clientid,
      t1.workstate,
      t1.city,
      CONVERT(DECIMAL(18, 6), SUM(t1.emptotalworkedhrs)) AS empTotalWorkedHrs,
      MAX(t1.currentworkdays) AS currentWorkDays
>>>>>>> b1a41211d3... re #3711 Fixed Client Sick Time Balance Carry over 
||||||| parent of d8978f29f0... re #3711 Fixed Client Sick Time Balance Carry over 
                                                                                                                          DECIMAL(18, 6) ,
                                                                                                                          MAX(t1.Accrual_Min_Hours)
                                                                                                                      ) THEN
                                                ( CONVERT(DECIMAL(18, 6), SUM(t1.workedhours))
                                                  / CONVERT(DECIMAL(18, 6), MAX(t1.Accrual_Min_Hours))
                                                )
                                                * CONVERT(DECIMAL(18, 6), MAX(t1.Accrual_Rate))
                                                          ELSE 0
                                                     END AS Calculated_Sick_Time ,*/ (CONVERT(DECIMAL(18, 6), SUM(t1.workedhours)) / CONVERT(DECIMAL(18, 6), MAX(t1.accrual_min_hours))) * CONVERT(
                                                                           DECIMAL(18, 6), MAX(t1.accrual_rate)) AS Calculated_Sick_Time,
                                                                               CONVERT(DECIMAL(18, 6), MAX(t1.totalsicktimeavailable))
                                                                               + CONVERT(DECIMAL(18, 6), MAX(t1.prevyearsicktimeavailable)) AS Current_Total,
                                                                               IIF(t1.max_accrual_per_year > 0, t1.max_accrual_per_year, t1.max_accrual_per_year) AS max_accrual_per_year,
                                                                               t1.rule_id,
                                                                               t1.eoremployeeid,
                                                                               CONVERT(DECIMAL(18, 6), SUM(t1.workedhours)) AS workedhours,
                                                                               t1.clientid,
                                                                               t1.workstate,
                                                                               t1.city,
                                                                               CONVERT(DECIMAL(18, 6), SUM(t1.emptotalworkedhrs)) AS empTotalWorkedHrs,
                                                                               MAX(t1.currentworkdays) AS currentWorkDays
=======
                                                                                                                                                              DECIMAL(18, 6) ,
                                                                                                                                                              MAX(t1.Accrual_Min_Hours)
                                                                                                                                                          ) THEN
                                                                                    ( CONVERT(DECIMAL(18, 6), SUM(t1.workedhours))
                                                                                      / CONVERT(DECIMAL(18, 6), MAX(t1.Accrual_Min_Hours))
                                                                                    )
                                                                                    * CONVERT(DECIMAL(18, 6), MAX(t1.Accrual_Rate))
                                                                                              ELSE 0
                                                                                         END AS Calculated_Sick_Time ,*/
      (CONVERT(DECIMAL(18, 6), SUM(t1.workedhours)) / CONVERT(DECIMAL(18, 6), MAX(t1.accrual_min_hours))) * CONVERT(DECIMAL(18, 6), MAX(t1.accrual_rate)) AS Calculated_Sick_Time,
      CONVERT(DECIMAL(18, 6), MAX(t1.totalsicktimeavailable))
      + CONVERT(DECIMAL(18, 6), MAX(t1.prevyearsicktimeavailable)) AS Current_Total,
      IIF(t1.max_accrual_per_year > 0, t1.max_accrual_per_year, t1.max_accrual_per_year) AS max_accrual_per_year,
      t1.rule_id,
      t1.eoremployeeid,
      CONVERT(DECIMAL(18, 6), SUM(t1.workedhours)) AS workedhours,
      t1.clientid,
      t1.workstate,
      t1.city,
      CONVERT(DECIMAL(18, 6), SUM(t1.emptotalworkedhrs)) AS empTotalWorkedHrs,
      MAX(t1.currentworkdays) AS currentWorkDays
>>>>>>> d8978f29f0... re #3711 Fixed Client Sick Time Balance Carry over 
||||||| parent of 4c23e4b666... re #3711 Fixed Front load hours Issues and balance Carry over
      SELECT /*CASE WHEN CONVERT(DECIMAL(18, 6), SUM(t1.workedhours)) >= CONVERT(
                                                                                                                                                              DECIMAL(18, 6) ,
                                                                                                                                                              MAX(t1.Accrual_Min_Hours)
                                                                                                                                                          ) THEN
                                                                                    ( CONVERT(DECIMAL(18, 6), SUM(t1.workedhours))
                                                                                      / CONVERT(DECIMAL(18, 6), MAX(t1.Accrual_Min_Hours))
                                                                                    )
                                                                                    * CONVERT(DECIMAL(18, 6), MAX(t1.Accrual_Rate))
                                                                                              ELSE 0
                                                                                         END AS Calculated_Sick_Time ,*/
      (CONVERT(DECIMAL(18, 6), SUM(t1.workedhours)) / CONVERT(DECIMAL(18, 6), MAX(t1.accrual_min_hours))) * CONVERT(DECIMAL(18, 6), MAX(t1.accrual_rate)) AS Calculated_Sick_Time,
      CONVERT(DECIMAL(18, 6), MAX(t1.totalsicktimeavailable))
      + CONVERT(DECIMAL(18, 6), MAX(t1.prevyearsicktimeavailable)) AS Current_Total,
      IIF(t1.max_accrual_per_year > 0, t1.max_accrual_per_year, t1.max_accrual_per_year) AS max_accrual_per_year,
      t1.rule_id,
      t1.eoremployeeid,
      CONVERT(DECIMAL(18, 6), SUM(t1.workedhours)) AS workedhours,
      t1.clientid,
      t1.workstate,
      t1.city,
      CONVERT(DECIMAL(18, 6), SUM(t1.emptotalworkedhrs)) AS empTotalWorkedHrs,
      MAX(t1.currentworkdays) AS currentWorkDays
=======
      SELECT (CONVERT(DECIMAL(18, 6), SUM(t1.workedhours)) / CONVERT(DECIMAL(18, 6), MAX(t1.accrual_min_hours))) * CONVERT(DECIMAL(18, 6), MAX(t1.accrual_rate)) AS Calculated_Sick_Time,
             CONVERT(DECIMAL(18, 6), MAX(t1.totalsicktimeavailable))
             + CONVERT(DECIMAL(18, 6), MAX(t1.prevyearsicktimeavailable)) AS Current_Total,
             IIF(t1.max_accrual_per_year > 0, t1.max_accrual_per_year, t1.max_accrual_per_year) AS max_accrual_per_year,
             t1.rule_id,
             t1.eoremployeeid,
             CONVERT(DECIMAL(18, 6), SUM(t1.workedhours)) AS workedhours,
             t1.clientid,
             t1.workstate,
             t1.city,
             CONVERT(DECIMAL(18, 6), SUM(t1.emptotalworkedhrs)) AS empTotalWorkedHrs,
             MAX(t1.currentworkdays) AS currentWorkDays
>>>>>>> 4c23e4b666... re #3711 Fixed Front load hours Issues and balance Carry over
||||||| parent of ed189d6437... re #3711 Fixed Front load hours Issues and balance Carry over
      SELECT /*CASE WHEN CONVERT(DECIMAL(18, 6), SUM(t1.workedhours)) >= CONVERT(
                                                                                                                                                              DECIMAL(18, 6) ,
                                                                                                                                                              MAX(t1.Accrual_Min_Hours)
                                                                                                                                                          ) THEN
                                                                                    ( CONVERT(DECIMAL(18, 6), SUM(t1.workedhours))
                                                                                      / CONVERT(DECIMAL(18, 6), MAX(t1.Accrual_Min_Hours))
                                                                                    )
                                                                                    * CONVERT(DECIMAL(18, 6), MAX(t1.Accrual_Rate))
                                                                                              ELSE 0
                                                                                         END AS Calculated_Sick_Time ,*/
      (CONVERT(DECIMAL(18, 6), SUM(t1.workedhours)) / CONVERT(DECIMAL(18, 6), MAX(t1.accrual_min_hours))) * CONVERT(DECIMAL(18, 6), MAX(t1.accrual_rate)) AS Calculated_Sick_Time,
      CONVERT(DECIMAL(18, 6), MAX(t1.totalsicktimeavailable))
      + CONVERT(DECIMAL(18, 6), MAX(t1.prevyearsicktimeavailable)) AS Current_Total,
      IIF(t1.max_accrual_per_year > 0, t1.max_accrual_per_year, t1.max_accrual_per_year) AS max_accrual_per_year,
      t1.rule_id,
      t1.eoremployeeid,
      CONVERT(DECIMAL(18, 6), SUM(t1.workedhours)) AS workedhours,
      t1.clientid,
      t1.workstate,
      t1.city,
      CONVERT(DECIMAL(18, 6), SUM(t1.emptotalworkedhrs)) AS empTotalWorkedHrs,
      MAX(t1.currentworkdays) AS currentWorkDays
=======
      SELECT (CONVERT(DECIMAL(18, 6), SUM(t1.workedhours)) / CONVERT(DECIMAL(18, 6), MAX(t1.accrual_min_hours))) * CONVERT(DECIMAL(18, 6), MAX(t1.accrual_rate)) AS Calculated_Sick_Time,
||||||| parent of c4ef3c3c65... re #3714 Added Transaction 
      SELECT (CONVERT(DECIMAL(18, 6), SUM(t1.workedhours)) / CONVERT(DECIMAL(18, 6), MAX(t1.accrual_min_hours))) * CONVERT(DECIMAL(18, 6), MAX(t1.accrual_rate)) AS Calculated_Sick_Time,
=======
      SELECT CASE
               WHEN MAX(t1.accrual_min_hours) > 0 THEN
                 (CONVERT(DECIMAL(18, 6), SUM(t1.workedhours)) / CONVERT(DECIMAL(18, 6), MAX(t1.accrual_min_hours))) * CONVERT(DECIMAL(18, 6), MAX(t1.accrual_rate))
               ELSE
                 0
             END AS Calculated_Sick_Time,
>>>>>>> c4ef3c3c65... re #3714 Added Transaction 
             CONVERT(DECIMAL(18, 6), MAX(t1.totalsicktimeavailable))
             + CONVERT(DECIMAL(18, 6), MAX(t1.prevyearsicktimeavailable)) AS Current_Total,
             IIF(t1.max_accrual_per_year > 0, t1.max_accrual_per_year, t1.max_accrual_per_year) AS max_accrual_per_year,
||||||| parent of e132a1ddf5... re #3711 Eligibility Changes
             IIF(t1.max_accrual_per_year > 0, t1.max_accrual_per_year, t1.max_accrual_per_year) AS max_accrual_per_year,
=======
             t1.max_accrual_per_year AS max_accrual_per_year,
>>>>>>> e132a1ddf5... re #3711 Eligibility Changes
||||||| parent of 1ba0eb5625... re #3711 Eligibility Changes
             IIF(t1.max_accrual_per_year > 0, t1.max_accrual_per_year, t1.max_accrual_per_year) AS max_accrual_per_year,
=======
             t1.max_accrual_per_year AS max_accrual_per_year,
>>>>>>> 1ba0eb5625... re #3711 Eligibility Changes
             t1.rule_id,
             t1.eoremployeeid,
             CONVERT(DECIMAL(18, 6), SUM(t1.workedhours)) AS workedhours,
             t1.clientid,
             t1.workstate,
             t1.city,
             CONVERT(DECIMAL(18, 6), SUM(t1.emptotalworkedhrs)) AS empTotalWorkedHrs,
             MAX(t1.currentworkdays) AS currentWorkDays
>>>>>>> ed189d6437... re #3711 Fixed Front load hours Issues and balance Carry over
      INTO   #tmp_variables
      FROM   #tmp_sick_time_details t1
      GROUP  BY
        t1.eoremployeeid,
        t1.clientid,
        t1.max_accrual_per_year,
        t1.rule_id,
        t1.workstate,
        t1.city;

      SELECT    DISTINCT
                sick.rule_id,
                sick.city,
                CONVERT(DECIMAL(18, 6), empDetail.totalsicktimeavailable)
                + CONVERT(DECIMAL(18, 6), empDetail.prevyearsicktimeavailable) AS currentTotal,--Check for maximum accruals per year
                (/*CONVERT(DECIMAL(18, 6), empDetail.totalsicktimetaken) +*/ CONVERT(DECIMAL(18, 6), empDetail.sicktimeappliedhours)) AS totalSickTimeTaken,
                CONVERT(DECIMAL(18, 6), empDetail.workedhours) AS workedHours,
                empDetail.eoremployeeid,
                pData.employee_accrual_id AS employeeaccrualid,
                empDetail.lastworkeddate,
                empDetail.lastpaiddate,
                empDetail.employeeworkdays,
                empDetail.workstate,
                ISNULL(pData.last_worked_date, empDetail.lastworkeddate) AS prevWorkedDate,
                CONVERT(INT, pData.is_eligible) AS prevIs_Eligible,
                CONVERT(DECIMAL(18, 6), empDetail.prevyearsicktimeavailable) AS prevYearSickTimeAvailable,
                empDetail.clientid,
                empDetail.firstworkeddate AS firstWorkedDate,
                CONVERT(DECIMAL(18, 6), empDetail.emptotalworkedhrs) AS empTotalWorkedHrs,
                CONVERT(DECIMAL(18, 6), prev.total_worked_hours) AS prevHours,
                CONVERT(DECIMAL(18, 6), empDetail.sicktimeappliedhours) AS currentSickTimeTaken
      INTO      #tmp_sick_details
      FROM      CapsPay.Sick_Time_Accrual_Rule sick
      JOIN      #tmp_emp_weekly_work_details empDetail ON empDetail.workstate = sick.state
                                                          AND sick.is_deleted = 0
                                                          AND sick.is_active = 1
      LEFT JOIN CapsPay.Sick_Time_Accrual_Processed_Data pData ON pData.rule_id = sick.rule_id
                                                                  AND empDetail.eoremployeeid = pData.eor_employee_id
                                                                  AND empDetail.clientid = pData.client_id
                                                                  AND pData.is_deleted = 0
      LEFT JOIN #tmp_prev_hours prev ON prev.rule_id = sick.rule_id
                                        AND empDetail.eoremployeeid = prev.eor_employee_id
                                        AND empDetail.clientid = prev.client_id
      WHERE     (empDetail.workstate = sick.state
                 AND (empDetail.city = sick.city))
                AND sick.is_deleted = 0
                AND sick.is_active = 1
                AND sick.effective_date <= GETDATE();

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
             MAX(ISNULL(sick.previs_eligible, 0)) AS prevIs_Eligible,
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
        sick.city;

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
                     aggr.totalworkedhours
                 END AS totalworkedhours,
                 CONVERT(DECIMAL(18, 6), CASE
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
                                           WHEN (sickRule.is_carry_on_rehire = 1
                                                 AND DATEDIFF(DAY, aggr.prevworkeddate, ISNULL(rgp.first_start_date, lastworkeddate)) > sickRule.rehired_days) THEN
                                             IIF(aggr.calculated_sick_time > aggr.max_accrual_per_year
                                                 AND aggr.max_accrual_per_year > 0, aggr.max_accrual_per_year, aggr.calculated_sick_time)
                                           WHEN aggr.max_accrual_per_year > 0
                                                AND (maxreachedemp.total_sick_time_availble
                                                     + IIF( maxreachedemp.prev_year_sick_time_available < 0, 0, maxreachedemp.prev_year_sick_time_available) >= aggr.max_accrual_per_year) THEN
||||||| parent of 4c23e4b666... re #3711 Fixed Front load hours Issues and balance Carry over
                                           WHEN sickRule.front_load_hours > 0 THEN
                                             sickRule.front_load_hours
||||||| parent of ed189d6437... re #3711 Fixed Front load hours Issues and balance Carry over
                                           WHEN sickRule.front_load_hours > 0 THEN
                                             sickRule.front_load_hours
=======
>>>>>>> ed189d6437... re #3711 Fixed Front load hours Issues and balance Carry over
                                           WHEN maxreachedemp.total_sick_time_availble
                                                + IIF( maxreachedemp.prev_year_sick_time_available < 0, 0, maxreachedemp.prev_year_sick_time_available) >= maxreachedemp.max_accrual_per_year THEN
=======
                                           WHEN maxreachedemp.total_sick_time_availble
                                                + IIF( maxreachedemp.prev_year_sick_time_available < 0, 0, maxreachedemp.prev_year_sick_time_available) >= maxreachedemp.max_accrual_per_year THEN
>>>>>>> 4c23e4b666... re #3711 Fixed Front load hours Issues and balance Carry over
||||||| parent of 31911e51fc... re #3711 Fixed rehire Days and Front load scenarios
                                           WHEN maxreachedemp.total_sick_time_availble
                                                + IIF( maxreachedemp.prev_year_sick_time_available < 0, 0, maxreachedemp.prev_year_sick_time_available) >= maxreachedemp.max_accrual_per_year THEN
=======
                                           WHEN CASE WHEN (sickRule.is_carry_on_rehire = 1 AND rgp.dg > sickRule.rehired_days) THEN 0 ELSE maxreachedemp.total_sick_time_availble END + IIF( CASE WHEN
                                                (sickRule.is_carry_on_rehire = 1 AND
                                                rgp.dg >
                                                sickRule.rehired_days) THEN 0 ELSE maxreachedemp.prev_year_sick_time_available END < 0, 0, CASE WHEN (sickRule.is_carry_on_rehire = 1 AND rgp.dg >
                                                sickRule.rehired_days)
                                                THEN 0 ELSE
                                                maxreachedemp.prev_year_sick_time_available END) >= maxreachedemp.max_accrual_per_year THEN
>>>>>>> 31911e51fc... re #3711 Fixed rehire Days and Front load scenarios
||||||| parent of 1d8527d444... re #3711 Fixed rehire Days and Front load scenarios
                                           WHEN maxreachedemp.total_sick_time_availble
                                                + IIF( maxreachedemp.prev_year_sick_time_available < 0, 0, maxreachedemp.prev_year_sick_time_available) >= maxreachedemp.max_accrual_per_year THEN
=======
                                           WHEN CASE WHEN (sickRule.is_carry_on_rehire = 1 AND rgp.dg > sickRule.rehired_days) THEN 0 ELSE maxreachedemp.total_sick_time_availble END + IIF( CASE WHEN
                                                (sickRule.is_carry_on_rehire = 1 AND
                                                rgp.dg >
                                                sickRule.rehired_days) THEN 0 ELSE maxreachedemp.prev_year_sick_time_available END < 0, 0, CASE WHEN (sickRule.is_carry_on_rehire = 1 AND rgp.dg >
                                                sickRule.rehired_days)
                                                THEN 0 ELSE
                                                maxreachedemp.prev_year_sick_time_available END) >= maxreachedemp.max_accrual_per_year THEN
>>>>>>> 1d8527d444... re #3711 Fixed rehire Days and Front load scenarios
||||||| parent of 6fd2750ca1... re 3711 Changes Moving From Stage 
                                           WHEN CASE WHEN (sickRule.is_carry_on_rehire = 1 AND rgp.dg > sickRule.rehired_days) THEN 0 ELSE maxreachedemp.total_sick_time_availble END + IIF( CASE WHEN
                                                (sickRule.is_carry_on_rehire = 1 AND
                                                rgp.dg >
                                                sickRule.rehired_days) THEN 0 ELSE maxreachedemp.prev_year_sick_time_available END < 0, 0, CASE WHEN (sickRule.is_carry_on_rehire = 1 AND rgp.dg >
                                                sickRule.rehired_days)
                                                THEN 0 ELSE
                                                maxreachedemp.prev_year_sick_time_available END) >= maxreachedemp.max_accrual_per_year THEN
=======
                                           WHEN (sickRule.is_carry_on_rehire = 1
                                                 AND DATEDIFF(DAY, aggr.prevworkeddate, ISNULL(rgp.first_start_date, lastworkeddate)) > sickRule.rehired_days) THEN
                                             IIF(aggr.calculated_sick_time > aggr.max_accrual_per_year
                                                 AND aggr.max_accrual_per_year > 0, aggr.max_accrual_per_year, aggr.calculated_sick_time)
                                           WHEN aggr.max_accrual_per_year > 0
                                                AND (maxreachedemp.total_sick_time_availble
                                                     + IIF( maxreachedemp.prev_year_sick_time_available < 0, 0, maxreachedemp.prev_year_sick_time_available) >= maxreachedemp.max_accrual_per_year) THEN
>>>>>>> 6fd2750ca1... re 3711 Changes Moving From Stage 
||||||| parent of 1066e25979... re 3711 Changes Moving From Stage 
                                           WHEN CASE WHEN (sickRule.is_carry_on_rehire = 1 AND rgp.dg > sickRule.rehired_days) THEN 0 ELSE maxreachedemp.total_sick_time_availble END + IIF( CASE WHEN
                                                (sickRule.is_carry_on_rehire = 1 AND
                                                rgp.dg >
                                                sickRule.rehired_days) THEN 0 ELSE maxreachedemp.prev_year_sick_time_available END < 0, 0, CASE WHEN (sickRule.is_carry_on_rehire = 1 AND rgp.dg >
                                                sickRule.rehired_days)
                                                THEN 0 ELSE
                                                maxreachedemp.prev_year_sick_time_available END) >= maxreachedemp.max_accrual_per_year THEN
=======
                                           WHEN (sickRule.is_carry_on_rehire = 1
                                                 AND DATEDIFF(DAY, aggr.prevworkeddate, ISNULL(rgp.first_start_date, lastworkeddate)) > sickRule.rehired_days) THEN
                                             IIF(aggr.calculated_sick_time > aggr.max_accrual_per_year
                                                 AND aggr.max_accrual_per_year > 0, aggr.max_accrual_per_year, aggr.calculated_sick_time)
                                           WHEN aggr.max_accrual_per_year > 0
                                                AND (maxreachedemp.total_sick_time_availble
<<<<<<< HEAD
<<<<<<< HEAD
                                                     + IIF( maxreachedemp.prev_year_sick_time_available < 0, 0, maxreachedemp.prev_year_sick_time_available) >= maxreachedemp.max_accrual_per_year) THEN
>>>>>>> 1066e25979... re 3711 Changes Moving From Stage 
||||||| parent of e132a1ddf5... re #3711 Eligibility Changes
                                                     + IIF( maxreachedemp.prev_year_sick_time_available < 0, 0, maxreachedemp.prev_year_sick_time_available) >= maxreachedemp.max_accrual_per_year) THEN
=======
                                                     + IIF( maxreachedemp.prev_year_sick_time_available < 0, 0, maxreachedemp.prev_year_sick_time_available) >= aggr.max_accrual_per_year) THEN
>>>>>>> e132a1ddf5... re #3711 Eligibility Changes
||||||| parent of 1ba0eb5625... re #3711 Eligibility Changes
                                                     + IIF( maxreachedemp.prev_year_sick_time_available < 0, 0, maxreachedemp.prev_year_sick_time_available) >= maxreachedemp.max_accrual_per_year) THEN
=======
                                                     + IIF( maxreachedemp.prev_year_sick_time_available < 0, 0, maxreachedemp.prev_year_sick_time_available) >= aggr.max_accrual_per_year) THEN
>>>>>>> 1ba0eb5625... re #3711 Eligibility Changes
                                             0
                                           ELSE
<<<<<<< HEAD
<<<<<<< HEAD
                                             CASE
<<<<<<< HEAD
                                               WHEN aggr.max_accrual_per_year > 0
                                                    AND (aggr.prevyearsicktimeavailable >= aggr.max_accrual_per_year) THEN
||||||| parent of b1a41211d3... re #3711 Fixed Client Sick Time Balance Carry over 
                                             CASE /*WHEN ( rle.Is_Carry_On_Rehire = 1
                                                                                                                                                                                         AND DATEDIFF(
                                                                                                                                                                                                        DAY ,
                                                                                                                                                                                                        aggr.prevWorkedDate,
                                                                                                                                                                                                        ISNULL(
                                                                                                                                                                                                                  rgp.first_start_date ,
                                                                                                                                                                                                                  lastWorkedDate
                                                                                                                                                                                                              )
                                                                                                                                                                                                    ) > rle.Rehired_Days
                                                                                                                                                                                       ) THEN
                                                                                                                                                                                      IIF(
                                                                                                                                                                                          aggr.empTotalWorkedHrs >= Accrual_Min_Hours ,
                                                                                                                                                                                          ( aggr.empTotalWorkedHrs
                                                                                                                                                                                            / Accrual_Min_Hours
                                                                                                                                                                                          ) * Accrual_Rate,
                                                                                                                                                                                          0)*/
||||||| parent of d8978f29f0... re #3711 Fixed Client Sick Time Balance Carry over 
                                             CASE /*WHEN ( rle.Is_Carry_On_Rehire = 1
                                                                                                                                                                                         AND DATEDIFF(
                                                                                                                                                                                                        DAY ,
                                                                                                                                                                                                        aggr.prevWorkedDate,
                                                                                                                                                                                                        ISNULL(
                                                                                                                                                                                                                  rgp.first_start_date ,
                                                                                                                                                                                                                  lastWorkedDate
                                                                                                                                                                                                              )
                                                                                                                                                                                                    ) > rle.Rehired_Days
                                                                                                                                                                                       ) THEN
                                                                                                                                                                                      IIF(
                                                                                                                                                                                          aggr.empTotalWorkedHrs >= Accrual_Min_Hours ,
                                                                                                                                                                                          ( aggr.empTotalWorkedHrs
                                                                                                                                                                                            / Accrual_Min_Hours
                                                                                                                                                                                          ) * Accrual_Rate,
                                                                                                                                                                                          0)*/
=======
                                             CASE
<<<<<<< HEAD
                                               /*WHEN ( rle.Is_Carry_On_Rehire = 1
                                                                                                                                                                                                                                       AND DATEDIFF(
                                                                                                                                                                                                                                                      DAY ,
                                                                                                                                                                                                                                                      aggr.prevWorkedDate,
                                                                                                                                                                                                                                                      ISNULL(
                                                                                                                                                                                                                                                                rgp.first_start_date ,
                                                                                                                                                                                                                                                                lastWorkedDate
                                                                                                                                                                                                                                                            )
                                                                                                                                                                                                                                                  ) > rle.Rehired_Days
                                                                                                                                                                                                                                     ) THEN
                                                                                                                                                                                                                                    IIF(
                                                                                                                                                                                                                                        aggr.empTotalWorkedHrs >= Accrual_Min_Hours ,
                                                                                                                                                                                                                                        ( aggr.empTotalWorkedHrs
                                                                                                                                                                                                                                          / Accrual_Min_Hours
                                                                                                                                                                                                                                        ) * Accrual_Rate,
                                                                                                                                                                                                                                        0)*/
>>>>>>> d8978f29f0... re #3711 Fixed Client Sick Time Balance Carry over 
||||||| parent of ed189d6437... re #3711 Fixed Front load hours Issues and balance Carry over
                                               /*WHEN ( rle.Is_Carry_On_Rehire = 1
                                                                                                                                                                                                                                       AND DATEDIFF(
                                                                                                                                                                                                                                                      DAY ,
                                                                                                                                                                                                                                                      aggr.prevWorkedDate,
                                                                                                                                                                                                                                                      ISNULL(
                                                                                                                                                                                                                                                                rgp.first_start_date ,
                                                                                                                                                                                                                                                                lastWorkedDate
                                                                                                                                                                                                                                                            )
                                                                                                                                                                                                                                                  ) > rle.Rehired_Days
                                                                                                                                                                                                                                     ) THEN
                                                                                                                                                                                                                                    IIF(
                                                                                                                                                                                                                                        aggr.empTotalWorkedHrs >= Accrual_Min_Hours ,
                                                                                                                                                                                                                                        ( aggr.empTotalWorkedHrs
                                                                                                                                                                                                                                          / Accrual_Min_Hours
                                                                                                                                                                                                                                        ) * Accrual_Rate,
                                                                                                                                                                                                                                        0)*/
=======
>>>>>>> ed189d6437... re #3711 Fixed Front load hours Issues and balance Carry over
                                               WHEN aggr.prevyearsicktimeavailable >= aggr.max_accrual_per_year THEN
=======
                                             CASE
<<<<<<< HEAD
                                               WHEN aggr.prevyearsicktimeavailable >= aggr.max_accrual_per_year THEN
>>>>>>> b1a41211d3... re #3711 Fixed Client Sick Time Balance Carry over 
||||||| parent of 6fd2750ca1... re 3711 Changes Moving From Stage 
                                               WHEN aggr.prevyearsicktimeavailable >= aggr.max_accrual_per_year THEN
=======
                                               WHEN aggr.max_accrual_per_year > 0
                                                    AND (aggr.prevyearsicktimeavailable >= aggr.max_accrual_per_year) THEN
>>>>>>> 6fd2750ca1... re 3711 Changes Moving From Stage 
||||||| parent of 1066e25979... re 3711 Changes Moving From Stage 
                                               WHEN aggr.prevyearsicktimeavailable >= aggr.max_accrual_per_year THEN
=======
                                               WHEN aggr.max_accrual_per_year > 0
                                                    AND (aggr.prevyearsicktimeavailable >= aggr.max_accrual_per_year) THEN
>>>>>>> 1066e25979... re 3711 Changes Moving From Stage 
                                                 0
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
                                               WHEN sickRule.front_load_hours > 0
                                                    AND sickRule.front_load_hours < aggr.max_accrual_per_year THEN
                                                 IIF(aggr.prevyearsicktimeavailable > 0, (sickRule.front_load_hours - aggr.prevyearsicktimeavailable), sickRule.front_load_hours)
                                               WHEN aggr.max_accrual_per_year > 0
                                                    AND IIF(sickRule.front_load_hours > 0, sickRule.front_load_hours, aggr.calculated_sick_time)
                                                        + aggr.prevyearsicktimeavailable >= aggr.max_accrual_per_year THEN
||||||| parent of 4c23e4b666... re #3711 Fixed Front load hours Issues and balance Carry over
                                               WHEN aggr.calculated_sick_time
||||||| parent of ed189d6437... re #3711 Fixed Front load hours Issues and balance Carry over
                                               WHEN aggr.calculated_sick_time
=======
||||||| parent of 1d8527d444... re #3711 Fixed rehire Days and Front load scenarios
=======
                                               WHEN sickRule.front_load_hours > 0
                                                    AND sickRule.front_load_hours < aggr.max_accrual_per_year THEN
                                                 IIF(aggr.prevyearsicktimeavailable > 0, (sickRule.front_load_hours - aggr.prevyearsicktimeavailable), sickRule.front_load_hours)
>>>>>>> 1d8527d444... re #3711 Fixed rehire Days and Front load scenarios
                                               WHEN IIF(sickRule.front_load_hours > 0, sickRule.front_load_hours, aggr.calculated_sick_time)
>>>>>>> ed189d6437... re #3711 Fixed Front load hours Issues and balance Carry over
                                                    + aggr.prevyearsicktimeavailable >= aggr.max_accrual_per_year THEN
<<<<<<< HEAD
                                                 /*aggr.max_accrual_per_year*/
=======
||||||| parent of 31911e51fc... re #3711 Fixed rehire Days and Front load scenarios
=======
                                               WHEN sickRule.front_load_hours > 0
                                                    AND sickRule.front_load_hours < aggr.max_accrual_per_year THEN
                                                 IIF(aggr.prevyearsicktimeavailable > 0, (sickRule.front_load_hours - aggr.prevyearsicktimeavailable), sickRule.front_load_hours)
>>>>>>> 31911e51fc... re #3711 Fixed rehire Days and Front load scenarios
                                               WHEN IIF(sickRule.front_load_hours > 0, sickRule.front_load_hours, aggr.calculated_sick_time)
                                                    + aggr.prevyearsicktimeavailable >= aggr.max_accrual_per_year THEN
>>>>>>> 4c23e4b666... re #3711 Fixed Front load hours Issues and balance Carry over
||||||| parent of ed189d6437... re #3711 Fixed Front load hours Issues and balance Carry over
                                                 /*aggr.max_accrual_per_year*/
=======
>>>>>>> ed189d6437... re #3711 Fixed Front load hours Issues and balance Carry over
||||||| parent of 6fd2750ca1... re 3711 Changes Moving From Stage 
                                               WHEN sickRule.front_load_hours > 0
                                                    AND sickRule.front_load_hours < aggr.max_accrual_per_year THEN
                                                 IIF(aggr.prevyearsicktimeavailable > 0, (sickRule.front_load_hours - aggr.prevyearsicktimeavailable), sickRule.front_load_hours)
                                               WHEN IIF(sickRule.front_load_hours > 0, sickRule.front_load_hours, aggr.calculated_sick_time)
                                                    + aggr.prevyearsicktimeavailable >= aggr.max_accrual_per_year THEN
=======
||||||| parent of cbfb86a188... re 3711 changes for hot fixes
=======
                                               WHEN sickRule.front_load_hours > 0
                                                    AND sickRule.front_load_hours < aggr.max_accrual_per_year THEN
                                                 IIF(aggr.prevyearsicktimeavailable > 0, (sickRule.front_load_hours - aggr.prevyearsicktimeavailable), sickRule.front_load_hours)
>>>>>>> cbfb86a188... re 3711 changes for hot fixes
                                               WHEN aggr.max_accrual_per_year > 0
<<<<<<< HEAD
                                                    AND (aggr.calculated_sick_time
                                                         + aggr.prevyearsicktimeavailable >= aggr.max_accrual_per_year) THEN
>>>>>>> 6fd2750ca1... re 3711 Changes Moving From Stage 
||||||| parent of 1066e25979... re 3711 Changes Moving From Stage 
                                               WHEN sickRule.front_load_hours > 0
                                                    AND sickRule.front_load_hours < aggr.max_accrual_per_year THEN
                                                 IIF(aggr.prevyearsicktimeavailable > 0, (sickRule.front_load_hours - aggr.prevyearsicktimeavailable), sickRule.front_load_hours)
                                               WHEN IIF(sickRule.front_load_hours > 0, sickRule.front_load_hours, aggr.calculated_sick_time)
                                                    + aggr.prevyearsicktimeavailable >= aggr.max_accrual_per_year THEN
=======
||||||| parent of bd4729fe5d... re 3711 changes for hot fixes
=======
                                               WHEN sickRule.front_load_hours > 0
                                                    AND sickRule.front_load_hours < aggr.max_accrual_per_year THEN
                                                 IIF(aggr.prevyearsicktimeavailable > 0, (sickRule.front_load_hours - aggr.prevyearsicktimeavailable), sickRule.front_load_hours)
>>>>>>> bd4729fe5d... re 3711 changes for hot fixes
                                               WHEN aggr.max_accrual_per_year > 0
<<<<<<< HEAD
                                                    AND (aggr.calculated_sick_time
                                                         + aggr.prevyearsicktimeavailable >= aggr.max_accrual_per_year) THEN
>>>>>>> 1066e25979... re 3711 Changes Moving From Stage 
||||||| parent of bd4729fe5d... re 3711 changes for hot fixes
                                                    AND (aggr.calculated_sick_time
                                                         + aggr.prevyearsicktimeavailable >= aggr.max_accrual_per_year) THEN
=======
                                                    AND IIF(sickRule.front_load_hours > 0, sickRule.front_load_hours, aggr.calculated_sick_time)
                                                        + aggr.prevyearsicktimeavailable >= aggr.max_accrual_per_year THEN
>>>>>>> bd4729fe5d... re 3711 changes for hot fixes
||||||| parent of cbfb86a188... re 3711 changes for hot fixes
                                                    AND (aggr.calculated_sick_time
                                                         + aggr.prevyearsicktimeavailable >= aggr.max_accrual_per_year) THEN
=======
                                                    AND IIF(sickRule.front_load_hours > 0, sickRule.front_load_hours, aggr.calculated_sick_time)
                                                        + aggr.prevyearsicktimeavailable >= aggr.max_accrual_per_year THEN
>>>>>>> cbfb86a188... re 3711 changes for hot fixes
                                                 IIF(aggr.max_accrual_per_year > aggr.prevyearsicktimeavailable, IIF(aggr.prevyearsicktimeavailable < 0, aggr.max_accrual_per_year,
                                                                                                                 aggr.max_accrual_per_year - aggr.prevyearsicktimeavailable),
                                                 0)
                                               ELSE
                                                 IIF(sickRule.front_load_hours > 0, sickRule.front_load_hours, aggr.calculated_sick_time)
                                             END
                                         END) AS totalsicktimeavailable,
                 /* CONVERT(DECIMAL(18, 6), CASE
                                            WHEN CASE WHEN (sickRule.is_carry_on_rehire = 1 AND rgp.dg > sickRule.rehired_days) THEN 0 ELSE maxreachedemp.total_sick_time_availble END + IIF( CASE WHEN
                                                 (sickRule.is_carry_on_rehire = 1 AND
                                                 rgp.dg >
                                                 sickRule.rehired_days) THEN 0 ELSE maxreachedemp.prev_year_sick_time_available END < 0, 0, CASE WHEN (sickRule.is_carry_on_rehire = 1 AND rgp.dg >
                                                 sickRule.rehired_days)
                                                 THEN 0 ELSE
                                                 maxreachedemp.prev_year_sick_time_available END) >= maxreachedemp.max_accrual_per_year THEN
                                              0
                                            ELSE
                                              CASE
                                                WHEN aggr.prevyearsicktimeavailable >= aggr.max_accrual_per_year THEN
                                                  0
                                                WHEN sickRule.front_load_hours > 0
                                                     AND sickRule.front_load_hours < aggr.max_accrual_per_year THEN
                                                  IIF(aggr.prevyearsicktimeavailable > 0, (sickRule.front_load_hours - aggr.prevyearsicktimeavailable), sickRule.front_load_hours)
                                                WHEN IIF(sickRule.front_load_hours > 0, sickRule.front_load_hours, aggr.calculated_sick_time)
                                                     + aggr.prevyearsicktimeavailable >= aggr.max_accrual_per_year THEN
                                                  IIF(aggr.max_accrual_per_year > aggr.prevyearsicktimeavailable, IIF(aggr.prevyearsicktimeavailable < 0, aggr.max_accrual_per_year,
                                                                                                                  aggr.max_accrual_per_year - aggr.prevyearsicktimeavailable),
                                                  0)
                                                ELSE
                                                  IIF(sickRule.front_load_hours > 0, sickRule.front_load_hours, aggr.calculated_sick_time)
                                              END
                                          END) AS totalsicktimeavailable,*/
                 CASE
                   WHEN (sickRule.is_carry_on_rehire = 1
                         AND DATEDIFF(DAY, aggr.prevworkeddate, ISNULL(rgp.first_start_date, aggr.lastworkeddate)) > sickRule.rehired_days) THEN
                     aggr.currentworkdays
                   ELSE
                     aggr.employeeworkdays
                 END AS employeeworkdays,
                 aggr.lastworkeddate,
                 aggr.lastpaiddate,
                 CONVERT(DECIMAL(18, 6), CASE
                                           WHEN (sickRule.is_carry_on_rehire = 1
                                                 AND DATEDIFF(DAY, aggr.prevworkeddate, ISNULL(rgp.first_start_date, aggr.lastworkeddate)) > sickRule.rehired_days) THEN
                                             currentsicktimetaken
                                           ELSE
                                             totalsicktimetaken
                                         END) AS totalsicktimetaken,
                 sickRule.max_accrual_per_year,
                 currenttotal,
                 CONVERT(DECIMAL(18, 6), CASE
                                           WHEN (sickRule.is_carry_on_rehire = 1
                                                 AND DATEDIFF(DAY, aggr.prevworkeddate, ISNULL(rgp.first_start_date, aggr.lastworkeddate)) > sickRule.rehired_days) THEN
                                             0
                                           ELSE
                                             aggr.prevyearsicktimeavailable
                                         END) AS prevyearsicktimeavailable,
                 CASE
                   WHEN ISNULL(sickRule.front_load_hours, 0) > 0 THEN -- Front Load hours
                     1
                   WHEN (aggr.totalworkedhours + aggr.prevhours < sickRule.employee_min_work_hours -- min work hours
                          OR aggr.employeeworkdays < sickRule.employee_min_work_days -- min work Days
                          OR DATEDIFF(DAY, aggr.firstworkeddate, GETDATE()) < sickRule.wait_period_days--Wait period
                        )
                         OR ((sickRule.is_carry_on_rehire = 1)
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
                             AND rgp.dg > sickRule.rehired_days) THEN -- Rehire days
||||||| parent of 31911e51fc... re #3711 Fixed rehire Days and Front load scenarios
                             AND DATEDIFF(DAY, aggr.lastworkeddate, GETDATE()) > sickRule.rehired_days
||||||| parent of 1d8527d444... re #3711 Fixed rehire Days and Front load scenarios
                             AND DATEDIFF(DAY, aggr.lastworkeddate, GETDATE()) > sickRule.rehired_days
=======
                             AND rgp.dg > sickRule.rehired_days
>>>>>>> 1d8527d444... re #3711 Fixed rehire Days and Front load scenarios
                             AND aggr.previs_eligible = 1) THEN -- Rehire days
=======
                             AND rgp.dg > sickRule.rehired_days
                             AND aggr.previs_eligible = 1) THEN -- Rehire days
>>>>>>> 31911e51fc... re #3711 Fixed rehire Days and Front load scenarios
||||||| parent of 6fd2750ca1... re 3711 Changes Moving From Stage 
                             AND rgp.dg > sickRule.rehired_days
                             AND aggr.previs_eligible = 1) THEN -- Rehire days
=======
                             AND rgp.dg > sickRule.rehired_days) THEN -- Rehire days
>>>>>>> 6fd2750ca1... re 3711 Changes Moving From Stage 
||||||| parent of 1066e25979... re 3711 Changes Moving From Stage 
                             AND rgp.dg > sickRule.rehired_days
                             AND aggr.previs_eligible = 1) THEN -- Rehire days
=======
                             AND rgp.dg > sickRule.rehired_days) THEN -- Rehire days
>>>>>>> 1066e25979... re 3711 Changes Moving From Stage 
                     0
                   ELSE
                     1
                 END AS isEligible,
                 0 AS partialHours,
                 CASE
                   WHEN (sickRule.is_carry_on_rehire = 1
                         AND rgp.dg > sickRule.rehired_days) THEN
                     1
                   ELSE
                     0
                 END AS isRehire
      INTO       #tmp_final_data
      FROM       #tmp_aagrt aggr
      JOIN       CapsPay.Sick_Time_Accrual_Rule rle ON rle.rule_id = aggr.rule_id
                                                       AND rle.is_deleted = 0
                                                       AND rle.is_deleted = 0
                                                       AND rle.is_active = 1
      LEFT JOIN  #tmp_for_rehiregapcheck rgp ON aggr.eoremployeeid = rgp.eor_employee_id
                                                AND rgp.client_id = aggr.clientid
                                                AND aggr.rule_id = rgp.rule_id
      INNER JOIN #tmp_sick_time_details sickRule ON sickRule.clientid = aggr.clientid
                                                    AND sickRule.eoremployeeid = aggr.eoremployeeid
                                                    AND sickRule.workstate = aggr.workstate
                                                    AND sickRule.city = aggr.city
      LEFT JOIN  (SELECT DISTINCT
                         sp.client_id,
                         sp.eor_employee_id,
                         sp.rule_id,
                         sp.total_sick_time_availble,
                         sp.total_sick_time_taken,
                         sp.prev_year_sick_time_available,
                         sr.max_accrual_per_year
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
                  JOIN   CapsPay.Sick_Time_Accrual_Rule sr ON sr.rule_id = sp.rule_id
                                                              AND sr.is_deleted = 0
                                                              AND sr.is_active = 1) AS maxreachedemp ON maxreachedemp.client_id = aggr.clientid
                                                                                                        AND maxreachedemp.eor_employee_id = aggr.eoremployeeid
                                                                                                        AND maxreachedemp.rule_id = aggr.rule_id;

      -- Update Existing Processed Data
      UPDATE procData
      SET    Total_Worked_Hours = IIF(calcData.isrehire = 1, calcData.totalworkedhours, procData.total_worked_hours
                                                                                        + calcData.totalworkedhours),
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
             prev_year_sick_time_available = IIF(calcData.isrehire = 0, procData.prev_year_sick_time_available, 0),
             Total_Sick_Time_Availble = IIF(calcData.isrehire = 0, IIF(calcData.max_accrual_per_year > 0
                                                                       AND calcData.max_accrual_per_year < (procData.total_sick_time_availble
                                                                                                            + calcData.totalsicktimeavailable), max_accrual_per_year, (procData.total_sick_time_availble
                                                                                                                                                                       +
                                        calcData.totalsicktimeavailable)),
                                        IIF(
                                                                   calcData.max_accrual_per_year > 0
                                                                   AND calcData.max_accrual_per_year < calcData.totalsicktimeavailable, max_accrual_per_year, calcData.totalsicktimeavailable)),
||||||| parent of 12e3f45b33... re #3711 Changed Code for Max accrual Per year
             Total_Sick_Time_Availble = IIF(calcData.isrehire = 0, procData.total_sick_time_availble
                                                                   + calcData.totalsicktimeavailable, calcData.totalsicktimeavailable),
=======
             Total_Sick_Time_Availble = IIF(calcData.isrehire = 0, IIF(calcData.max_accrual_per_year > 0
                                                                       AND calcData.max_accrual_per_year < (procData.total_sick_time_availble
                                                                                                            + calcData.totalsicktimeavailable), max_accrual_per_year, (procData.total_sick_time_availble
                                                                                                                                                                       +
                                        calcData.totalsicktimeavailable)),
                                        IIF(
                                                                   calcData.max_accrual_per_year > 0
                                                                   AND calcData.max_accrual_per_year < calcData.totalsicktimeavailable, max_accrual_per_year, calcData.totalsicktimeavailable)),
>>>>>>> 12e3f45b33... re #3711 Changed Code for Max accrual Per year
||||||| parent of 61cc685dfd... re #3711 Changed Code for Max accrual Per year
             Total_Sick_Time_Availble = IIF(calcData.isrehire = 0, procData.total_sick_time_availble
                                                                   + calcData.totalsicktimeavailable, calcData.totalsicktimeavailable),
=======
||||||| parent of 6fd2750ca1... re 3711 Changes Moving From Stage 
=======
             prev_year_sick_time_available = IIF(calcData.isrehire = 0, procData.prev_year_sick_time_available, 0),
>>>>>>> 6fd2750ca1... re 3711 Changes Moving From Stage 
||||||| parent of 1066e25979... re 3711 Changes Moving From Stage 
=======
             prev_year_sick_time_available = IIF(calcData.isrehire = 0, procData.prev_year_sick_time_available, 0),
>>>>>>> 1066e25979... re 3711 Changes Moving From Stage 
             Total_Sick_Time_Availble = IIF(calcData.isrehire = 0, IIF(calcData.max_accrual_per_year > 0
                                                                       AND calcData.max_accrual_per_year < (procData.total_sick_time_availble
                                                                                                            + calcData.totalsicktimeavailable), max_accrual_per_year, (procData.total_sick_time_availble
                                                                                                                                                                       +
                                        calcData.totalsicktimeavailable)),
                                        IIF(
                                                                   calcData.max_accrual_per_year > 0
                                                                   AND calcData.max_accrual_per_year < calcData.totalsicktimeavailable, max_accrual_per_year, calcData.totalsicktimeavailable)),
>>>>>>> 61cc685dfd... re #3711 Changed Code for Max accrual Per year
             Total_Sick_Time_Taken = IIF(calcData.isrehire = 0, procData.total_sick_time_taken
                                                                + calcData.totalsicktimetaken, calcData.totalsicktimetaken),
             Last_Worked_Date = calcData.lastworkeddate,
             Last_Paid_Date = calcData.lastpaiddate,
             Num_Worked_Days = calcData.employeeworkdays,
             Last_Run_Date = GETDATE(),
             Is_Eligible = calcData.iseligible,
             --partial_hours = calcData.partialHours ,
             partial_hours = 0,
             rule_id = calcData.rule_id,
             processed_week_number = @V_Week_number,
             tmp_id = 1
      FROM   CapsPay.Sick_Time_Accrual_Processed_Data procData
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

      SET @V_Row_Count = @V_Row_Count + @@ROWCOUNT;

      UPDATE procData
      SET    Last_Worked_Date = calcData.lastworkeddate,
             Last_Paid_Date = calcData.lastpaiddate,
             Last_Run_Date = GETDATE(),
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
             procData.prev_year_sick_time_available = CASE
                                                        WHEN calcData.isrehire = 1 THEN
                                                          IIF (sr.is_balance_carry_over = 1
                                                               AND sr.balance_carry_over_cap > 0
                                                               AND (calcData.totalsicktimeavailable - calcData.totalsicktimetaken) >= sr.balance_carry_over_cap, sr.balance_carry_over_cap,
                                                          (calcData.totalsicktimeavailable - calcData.totalsicktimetaken))
                                                        ELSE
                                                          IIF (sr.is_balance_carry_over = 1
                                                               AND sr.balance_carry_over_cap > 0
                                                               AND ((procData.prev_year_sick_time_available
                                                                     + calcData.totalsicktimeavailable) - calcData.totalsicktimetaken) >= sr.balance_carry_over_cap, sr.balance_carry_over_cap,
                                                                 ((procData.prev_year_sick_time_available
                                                                   + calcData.totalsicktimeavailable) - calcData.totalsicktimetaken))
                                                      END,
             tmp_id = 1
||||||| parent of d8978f29f0... re #3711 Fixed Client Sick Time Balance Carry over 
             procData.prev_year_sick_time_available = (procData.prev_year_sick_time_available
                                                       + calcData.totalsicktimeavailable) - calcData.totalsicktimetaken,
             /*+ ISNULL(
                                                                (( calcData.partialHours
                                                                   * CONVERT(
                                                                                DECIMAL(18, 6) ,
                                                                                sr.Accrual_Rate
                                                                            )
                                                                 )
                                                                 / CONVERT(
                                                                              DECIMAL(18, 6) ,
                                                                              sr.Accrual_Min_Hours
                                                                          )
                                                                ) ,
                                                                0
                                                            )*/
             tmp_id = 1 /*,
                                                                                    procData.partial_hours = 0*/
=======
             procData.prev_year_sick_time_available = (procData.prev_year_sick_time_available
                                                       + calcData.totalsicktimeavailable) - calcData.totalsicktimetaken,
||||||| parent of 6fd2750ca1... re 3711 Changes Moving From Stage 
             procData.prev_year_sick_time_available = (procData.prev_year_sick_time_available
                                                       + calcData.totalsicktimeavailable) - calcData.totalsicktimetaken,
=======
             procData.prev_year_sick_time_available = CASE
                                                        WHEN calcData.isrehire = 1 THEN
                                                          IIF (sr.is_balance_carry_over = 1
                                                               AND sr.balance_carry_over_cap > 0
                                                               AND (calcData.totalsicktimeavailable - calcData.totalsicktimetaken) >= sr.balance_carry_over_cap, sr.balance_carry_over_cap,
                                                          (calcData.totalsicktimeavailable - calcData.totalsicktimetaken))
                                                        ELSE
                                                          IIF (sr.is_balance_carry_over = 1
                                                               AND sr.balance_carry_over_cap > 0
                                                               AND ((procData.prev_year_sick_time_available
                                                                     + calcData.totalsicktimeavailable) - calcData.totalsicktimetaken) >= sr.balance_carry_over_cap, sr.balance_carry_over_cap,
                                                                 ((procData.prev_year_sick_time_available
                                                                   + calcData.totalsicktimeavailable) - calcData.totalsicktimetaken))
                                                      END,
>>>>>>> 6fd2750ca1... re 3711 Changes Moving From Stage 
||||||| parent of 1066e25979... re 3711 Changes Moving From Stage 
             procData.prev_year_sick_time_available = (procData.prev_year_sick_time_available
                                                       + calcData.totalsicktimeavailable) - calcData.totalsicktimetaken,
=======
             procData.prev_year_sick_time_available = CASE
                                                        WHEN calcData.isrehire = 1 THEN
                                                          IIF (sr.is_balance_carry_over = 1
                                                               AND sr.balance_carry_over_cap > 0
                                                               AND (calcData.totalsicktimeavailable - calcData.totalsicktimetaken) >= sr.balance_carry_over_cap, sr.balance_carry_over_cap,
                                                          (calcData.totalsicktimeavailable - calcData.totalsicktimetaken))
                                                        ELSE
                                                          IIF (sr.is_balance_carry_over = 1
                                                               AND sr.balance_carry_over_cap > 0
                                                               AND ((procData.prev_year_sick_time_available
                                                                     + calcData.totalsicktimeavailable) - calcData.totalsicktimetaken) >= sr.balance_carry_over_cap, sr.balance_carry_over_cap,
                                                                 ((procData.prev_year_sick_time_available
                                                                   + calcData.totalsicktimeavailable) - calcData.totalsicktimetaken))
                                                      END,
>>>>>>> 1066e25979... re 3711 Changes Moving From Stage 
             tmp_id = 1
>>>>>>> d8978f29f0... re #3711 Fixed Client Sick Time Balance Carry over 
      FROM   CapsPay.Sick_Time_Accrual_Processed_Data procData
             JOIN #tmp_final_data calcData ON procData.employee_accrual_id = calcData.employeeaccrualid
                                              AND calcData.employeeaccrualid IS NOT NULL
             LEFT JOIN CapsPay.Sick_Time_Accrual_Rule sr ON sr.rule_id = calcData.rule_id
                                                            AND sr.is_deleted = 0
                                                            AND sr.is_active = 1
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
<<<<<<< HEAD
      SELECT     sickRule.clientid,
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
                 CASE
                   WHEN EXISTS (SELECT 1
                                FROM   #tmpyear
                                WHERE  iteration = 1
                                       AND prev_data = 1) THEN
                     0
                   ELSE
                     totalsicktimeavailable
                 END AS totalsicktimeavailable,
                 CASE
                   WHEN EXISTS (SELECT 1
                                FROM   #tmpyear
                                WHERE  iteration = 1
                                       AND prev_data = 1) THEN
                     0
                   ELSE
                     totalsicktimetaken
                 END AS totalsicktimetaken,
                 sickRule.lastworkeddate AS lastworkeddate,
                 sickRule.lastpaiddate AS lastpaiddate,
                 employeeworkdays,
                 iseligible,
                 CASE
                   WHEN EXISTS (SELECT 1
                                FROM   #tmpyear
                                WHERE  iteration = 1
                                       AND prev_data = 1) THEN
                     IIF (sr.is_balance_carry_over = 1
                          AND sr.balance_carry_over_cap > 0
                          AND (sickRule.totalsicktimeavailable - sickRule.totalsicktimetaken) >= sr.balance_carry_over_cap, sr.balance_carry_over_cap, (
                     sickRule.totalsicktimeavailable - sickRule.totalsicktimetaken))
                   ELSE
                     prevyearsicktimeavailable
                 END AS prevyearsicktimeavailable,
                 0 AS partialHours,
                 sickRule.rule_id
      INTO       #tmp_fdata
      FROM       #tmp_final_data sickRule
      INNER JOIN CapsPay.Sick_Time_Accrual_Rule sr ON sr.rule_id = sickRule.rule_id
                                                      AND sr.is_deleted = 0
                                                      AND sr.is_active = 1
      WHERE      sickRule.employeeaccrualid IS NULL;

||||||| parent of d8978f29f0... re #3711 Fixed Client Sick Time Balance Carry over 
=======
      SELECT     sickRule.clientid,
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
                 CASE
                   WHEN EXISTS (SELECT 1
                                FROM   #tmpyear
                                WHERE  iteration = 1
                                       AND prev_data = 1) THEN
                     0
                   ELSE
                     totalsicktimeavailable
                 END AS totalsicktimeavailable,
                 CASE
                   WHEN EXISTS (SELECT 1
                                FROM   #tmpyear
                                WHERE  iteration = 1
                                       AND prev_data = 1) THEN
                     0
                   ELSE
                     totalsicktimetaken
                 END AS totalsicktimetaken,
                 sickRule.lastworkeddate AS lastworkeddate,
                 sickRule.lastpaiddate AS lastpaiddate,
                 employeeworkdays,
                 iseligible,
                 CASE
                   WHEN EXISTS (SELECT 1
                                FROM   #tmpyear
                                WHERE  iteration = 1
                                       AND prev_data = 1) THEN
                     ISNULL(prevyearsicktimeavailable, 0)
                     + ISNULL(totalsicktimeavailable, 0)
                     + ISNULL( (( sickRule.partialhours * sr.accrual_rate ) / sr.accrual_min_hours ), 0 )
                   ELSE
                     prevyearsicktimeavailable
                 END AS prevyearsicktimeavailable,
                 0 AS partialHours,
                 sickRule.rule_id
      INTO       #tmp_fdata
      FROM       #tmp_final_data sickRule
      INNER JOIN CapsPay.Sick_Time_Accrual_Rule sr ON sr.rule_id = sickRule.rule_id
                                                      AND sr.is_deleted = 0
                                                      AND sr.is_active = 1
      WHERE      sickRule.employeeaccrualid IS NULL;

>>>>>>> d8978f29f0... re #3711 Fixed Client Sick Time Balance Carry over 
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
<<<<<<< HEAD
      SELECT     fd.clientid,
                 fd.eoremployeeid,
                 fd.workstate,
                 fd.city,
                 fd.totalworkedhours,
                 fd.totalsicktimeavailable,
                 fd.totalsicktimetaken,
                 fd.lastworkeddate,
                 fd.lastpaiddate,
                 NULL,
                 GETDATE(),
                 fd.employeeworkdays,
                 fd.iseligible,
                 CASE
                   WHEN ISNULL(csRule.is_balance_carry_over, 0) = 1 THEN
                     IIF(ISNULL(csRule.balance_carry_over_cap, 0) > fd.prevyearsicktimeavailable, fd.prevyearsicktimeavailable, csRule.balance_carry_over_cap)
                   WHEN ISNULL(srle.is_balance_carry_over, 0) = 1 THEN
                     IIF(ISNULL(srle.balance_carry_over_cap, 0) > fd.prevyearsicktimeavailable, fd.prevyearsicktimeavailable, srle.balance_carry_over_cap)
                   ELSE
                     fd.prevyearsicktimeavailable
                 END AS prevyearsicktimeavailable,
                 0,
                 fd.rule_id,
                 @V_Week_number,
                 1
      FROM       #tmp_fdata fd
      INNER JOIN CapsPay.Sick_Time_Accrual_Rule srle ON srle.rule_id = fd.rule_id
                                                        AND srle.is_deleted = 0
                                                        AND srle.is_active = 1
      LEFT JOIN  CapsPay.Client_Sick_Time_Accrual_Rule csRule ON csRule.sick_time_rule_id = fd.rule_id
                                                                 AND csRule.is_deleted = 0
                                                                 AND csRule.is_active = 1
                                                                 AND csRule.client_id = fd.clientid
<<<<<<< HEAD
||||||| parent of d8978f29f0... re #3711 Fixed Client Sick Time Balance Carry over 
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
                CASE
                  WHEN EXISTS (SELECT 1
                               FROM   #tmpyear
                               WHERE  iteration = 1
                                      AND prev_data = 1) THEN
                    0
                  ELSE
                    totalsicktimeavailable
                END AS totalsicktimeavailable,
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
                NULL,
                GETDATE(),
                employeeworkdays,
                iseligible,
                CASE
                  WHEN EXISTS (SELECT 1
                               FROM   #tmpyear
                               WHERE  iteration = 1
                                      AND prev_data = 1) THEN
                    ISNULL(prevyearsicktimeavailable, 0)
                    + ISNULL(totalsicktimeavailable, 0)
                    + ISNULL( (( sickRule.partialhours * sr.accrual_rate ) / sr.accrual_min_hours ), 0 )
                  ELSE
                    prevyearsicktimeavailable
                END AS prevyearsicktimeavailable,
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
      LEFT JOIN CapsPay.Sick_Time_Accrual_Rule sr ON sr.rule_id = sickRule.rule_id
                                                     AND sr.is_deleted = 0
                                                     AND sr.is_active = 1
      WHERE     sickRule.employeeaccrualid IS NULL;
=======
      SELECT     fd.clientid,
                 fd.eoremployeeid,
                 fd.workstate,
                 fd.city,
                 fd.totalworkedhours,
                 fd.totalsicktimeavailable,
                 fd.totalsicktimetaken,
                 fd.lastworkeddate,
                 fd.lastpaiddate,
                 NULL,
                 GETDATE(),
                 fd.employeeworkdays,
                 fd.iseligible,
                 CASE
                   WHEN ISNULL(csRule.is_balance_carry_over, 0) = 1 THEN
                     IIF(ISNULL(csRule.balance_carry_over_cap, 0) > fd.prevyearsicktimeavailable, fd.prevyearsicktimeavailable, csRule.balance_carry_over_cap)
                   WHEN ISNULL(srle.is_balance_carry_over, 0) = 1 THEN
                     IIF(ISNULL(srle.balance_carry_over_cap, 0) > fd.prevyearsicktimeavailable, fd.prevyearsicktimeavailable, srle.balance_carry_over_cap)
                   ELSE
                     fd.prevyearsicktimeavailable
                 END AS prevyearsicktimeavailable,
                 0,
                 fd.rule_id,
                 @V_Week_number,
                 1
      FROM       #tmp_fdata fd
      INNER JOIN CapsPay.Sick_Time_Accrual_Rule srle ON srle.rule_id = fd.rule_id
                                                        AND srle.is_deleted = 0 -- AND srle.Is_Active = 1
      LEFT JOIN  CapsPay.Client_Sick_Time_Accrual_Rule csRule ON csRule.sick_time_rule_id = fd.rule_id
                                                                 AND csRule.is_deleted = 0
                                                                 AND csRule.is_active = 1
                                                                 AND csRule.client_id = fd.clientid
>>>>>>> d8978f29f0... re #3711 Fixed Client Sick Time Balance Carry over 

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
<<<<<<< HEAD
<<<<<<< HEAD
      SELECT     fd.clientid,
                 fd.eoremployeeid,
                 fd.workstate,
                 fd.city,
                 fd.totalworkedhours AS totalworkedhours,
                 fd.totalsicktimeavailable AS totalsicktimeavailable,
                 fd.totalsicktimetaken AS totalsicktimetaken,
                 fd.lastworkeddate,
                 fd.lastpaiddate,
                 NULL,
                 GETDATE(),
                 fd.employeeworkdays,
                 fd.iseligible,
                 CASE
                   WHEN ISNULL(csrule.is_balance_carry_over, 0) = 1 THEN
                     IIF(ISNULL(csrule.balance_carry_over_cap, 0) > fd.prevyearsicktimeavailable, fd.prevyearsicktimeavailable, csrule.balance_carry_over_cap)
                   WHEN ISNULL(srle.is_balance_carry_over, 0) = 1 THEN
                     IIF(ISNULL(srle.balance_carry_over_cap, 0) > fd.prevyearsicktimeavailable, fd.prevyearsicktimeavailable, srle.balance_carry_over_cap)
                   ELSE
                     fd.prevyearsicktimeavailable
                 END AS prevyearsicktimeavailable,
                 fd.partialhours,
                 fd.rule_id,
                 0,
                 @V_Week_number
      FROM       #tmp_fdata fd
||||||| parent of ed189d6437... re #3711 Fixed Front load hours Issues and balance Carry over
      SELECT fd.clientid,
             fd.eoremployeeid,
             fd.workstate,
             fd.city,
             fd.totalworkedhours AS totalworkedhours,
             fd.totalsicktimeavailable AS totalsicktimeavailable,
             fd.totalsicktimetaken AS totalsicktimetaken,
             fd.lastworkeddate,
             fd.lastpaiddate,
             NULL,
             GETDATE(),
             fd.employeeworkdays,
             fd.iseligible,
             CASE
               WHEN ISNULL(csrule.is_balance_carry_over, 0) = 1 THEN
                 IIF(ISNULL(csrule.balance_carry_over_cap, 0) > fd.prevyearsicktimeavailable, fd.prevyearsicktimeavailable, csrule.balance_carry_over_cap)
               WHEN ISNULL(srle.is_balance_carry_over, 0) = 1 THEN
                 IIF(ISNULL(srle.balance_carry_over_cap, 0) > fd.prevyearsicktimeavailable, fd.prevyearsicktimeavailable, srle.balance_carry_over_cap)
               ELSE
                 fd.prevyearsicktimeavailable
             END AS prevyearsicktimeavailable,
             fd.partialhours,
             fd.rule_id,
             0,
             @V_Week_number
      FROM   #tmp_fdata fd
=======
      SELECT     fd.clientid,
                 fd.eoremployeeid,
                 fd.workstate,
                 fd.city,
                 fd.totalworkedhours AS totalworkedhours,
                 fd.totalsicktimeavailable AS totalsicktimeavailable,
                 fd.totalsicktimetaken AS totalsicktimetaken,
                 fd.lastworkeddate,
                 fd.lastpaiddate,
                 NULL,
                 GETDATE(),
                 fd.employeeworkdays,
                 fd.iseligible,
                 CASE
                   WHEN ISNULL(csrule.is_balance_carry_over, 0) = 1 THEN
                     IIF(ISNULL(csrule.balance_carry_over_cap, 0) > fd.prevyearsicktimeavailable, fd.prevyearsicktimeavailable, csrule.balance_carry_over_cap)
                   WHEN ISNULL(srle.is_balance_carry_over, 0) = 1 THEN
                     IIF(ISNULL(srle.balance_carry_over_cap, 0) > fd.prevyearsicktimeavailable, fd.prevyearsicktimeavailable, srle.balance_carry_over_cap)
                   ELSE
                     fd.prevyearsicktimeavailable
                 END AS prevyearsicktimeavailable,
                 fd.partialhours,
                 fd.rule_id,
                 0,
                 @V_Week_number
      FROM       #tmp_fdata fd
>>>>>>> ed189d6437... re #3711 Fixed Front load hours Issues and balance Carry over
      INNER JOIN CapsPay.Sick_Time_Accrual_Rule srle ON srle.rule_id = fd.rule_id
<<<<<<< HEAD
                                                        AND srle.is_deleted = 0
                                                        AND srle.is_active = 1
||||||| parent of ed189d6437... re #3711 Fixed Front load hours Issues and balance Carry over
                                                        AND srle.is_deleted = 0 -- AND srle.Is_Active = 1
=======
                                                        AND srle.is_deleted = 0
>>>>>>> ed189d6437... re #3711 Fixed Front load hours Issues and balance Carry over
      LEFT JOIN  CapsPay.Client_Sick_Time_Accrual_Rule csRule ON csRule.sick_time_rule_id = fd.rule_id
                                                                 AND csRule.is_deleted = 0
                                                                 AND csRule.is_active = 1
                                                                 AND csRule.client_id = fd.clientid
<<<<<<< HEAD
      WHERE      CASE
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
                   rehire_date,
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
||||||| parent of f806484955... re #3711 changes For Client Sick time Rule
    BEGIN

        DECLARE @V_Row_Count INT = 0;
        DECLARE @V_Week_number INT = 0;

        IF OBJECT_ID('tempdb..#tmp_int_data') IS NOT NULL
            TRUNCATE TABLE #tmp_int_data;

        -- Get Employee Weekly Work Details
        SELECT   DISTINCT t1.Client_Id clientId ,
                 t1.Eor_Employee_Id AS eorEmployeeId ,
                 t1.Work_State AS workState ,
                 CASE WHEN ISNULL(t2.City, '') = ''
                           AND t1.City IS NOT NULL THEN t1.City
                      WHEN t2.City IS NOT NULL THEN t2.City
                      ELSE t1.City
                 END AS city ,
                 CONVERT(DECIMAL(18, 6), t1.Worked_Hours) AS workedHours ,
                 CONVERT(DECIMAL(18, 6), t1.total_worked_hours) AS empTotalWorkedHrs ,
                 CONVERT(DECIMAL(18, 6), t1.Sick_Time_Applied_Hours) AS sickTimeAppliedHours ,
                 t1.Last_Worked_Date AS lastWorkedDate ,
                 t1.first_worked_date AS firstWorkedDate ,
                 t1.Last_Paid_Date AS lastPaidDate ,
                 t1.Hire_Date AS hireDate ,
                 t1.Rehire_Date AS rehireDate ,
                 t1.Client_Employee_Count AS clientEmployeeCount ,
                 ( t1.Employee_Work_Days + ISNULL(t2.Num_Worked_Days, 0)) AS employeeWorkDays ,
                 t2.Employee_Accrual_Id employeeAccrualId ,
                 t2.Last_Worked_Date AS previousWorkedDate ,
                 CASE WHEN t1.Work_State IS NOT NULL
                           AND ISNULL(t2.City, '') = ISNULL(t1.City, '') THEN
                          COALESCE(t2.Total_Worked_Hours, 0)
                      ELSE 0
                 END AS totalWorkedHours ,
                 COALESCE(t2.Total_Sick_Time_Availble, 0) AS totalSickTimeAvailable ,
                 COALESCE(t2.Total_Sick_Time_Taken, 0) AS totalSickTimeTaken ,
                 COALESCE(t2.prev_year_sick_time_available, 0) AS prevYearSickTimeAvailable ,
                 COALESCE(t2.partial_hours, 0) AS partialHours ,
                 COALESCE(t4.Max_Accrual_Per_Year, t3.Max_Accrual_Per_Year, 0) AS clientmax_accrual_per_year ,
                 t1.processed_week_number AS Processed_Week_Number ,
                 t1.Employee_Work_Days AS currentWorkDays ,
                 ROW_NUMBER() OVER ( ORDER BY t1.Eor_Employee_Id ,
                                              t1.Client_Id
                                   ) AS rowNumber
        INTO     #tmp_int_data
        FROM     CapsPay.Sick_Time_Accrual_Caps_Weekly_Data t1
                 LEFT JOIN CapsPay.Client_Sick_Time_Accrual_Rule t3 ON t1.Client_Id = t3.Client_Id
                                                                       AND t3.Is_Deleted = 0 AND t3.Is_Active=1
                 LEFT JOIN CapsPay.Client_Employee_Sick_Time_Accrual t4 ON t4.Client_Id = t1.Client_Id
                                                                           AND t4.Eor_Employee_Id = t1.Eor_Employee_Id
                 LEFT JOIN CapsPay.Sick_Time_Accrual_Processed_Data t2 ON t1.Client_Id = t2.Client_Id
                                                                          AND t2.is_deleted = 0
                                                                          AND t1.Eor_Employee_Id = t2.Eor_Employee_Id
                                                                          AND t1.Work_State = t2.Work_State
                                                                          AND COALESCE(t1.City, '') = COALESCE(t2.City, '')
                                                                          AND t2.Last_Worked_Date <= t1.Last_Worked_Date
                                                                          AND t2.Last_Run_Date = (   SELECT MAX(t4.Last_Run_Date)
                                                                                                     FROM   CapsPay.Sick_Time_Accrual_Processed_Data t4
                                                                                                     WHERE  t4.Client_Id = t2.Client_Id
                                                                                                            AND t4.Eor_Employee_Id = t2.Eor_Employee_Id
                                                                                                            AND t4.Work_State = t2.Work_State
                                                                                                            AND COALESCE(t4.City, '') = COALESCE(t2.City, '')
                                                                                                            AND t4.is_deleted = 0
                                                                                                 )
        WHERE    t1.Is_Processed = 0
                 AND t1.is_deleted = 0
                 AND YEAR(t1.Last_Worked_Date) = (   SELECT CASE WHEN iteration = 1
                                                                      AND prev_data = 1 THEN
                                                                     preyear
                                                                 ELSE curyear
                                                            END
                                                     FROM   #tmpyear
                                                 )
        ORDER BY t1.Eor_Employee_Id;


        SET @V_Week_number = (   SELECT MIN(Processed_Week_Number)
                                 FROM   #tmp_int_data
                             );
        IF OBJECT_ID('tempdb..#tmp_sick_data') IS NOT NULL
            TRUNCATE TABLE #tmp_sick_data;
        SELECT   eorEmployeeId ,
                 clientId ,
                 workState ,
                 city ,
                 MAX(totalSickTimeTaken) AS totalSickTimeTaken ,
                 SUM(CONVERT(DECIMAL(18, 6), workedHours)) AS workedHours ,
                 SUM(CONVERT(DECIMAL(18, 6), empTotalWorkedHrs)) AS empTotalWorkedHrs ,
                 SUM(CONVERT(DECIMAL(18, 6), sickTimeAppliedHours)) AS sickTimeAppliedHours ,
                 MAX(employeeWorkDays) AS employeeWorkDays ,
                 MAX(CONVERT(DECIMAL(18, 6), totalWorkedHours)) AS totalWorkedHours ,
                 MAX(CONVERT(DECIMAL(18, 6), totalSickTimeAvailable)) AS totalSickTimeAvailable ,
                 MAX(CONVERT(DECIMAL(18, 6), prevYearSickTimeAvailable)) AS prevYearSickTimeAvailable ,
                 SUM(currentWorkDays) AS currentWorkDays ,
                 MAX(rowNumber) AS rowNumber ,
                 MIN(firstWorkedDate) AS firstWorkedDate
        INTO     #tmp_sick_data
        FROM     #tmp_int_data
        GROUP BY eorEmployeeId ,
                 clientId ,
                 workState ,
                 city;

        IF OBJECT_ID('tempdb..#tmp_emp_weekly_work_details') IS NOT NULL
            TRUNCATE TABLE #tmp_emp_weekly_work_details;

        SELECT t1.clientId ,
               t1.eorEmployeeId ,
               t1.workState ,
               t1.city ,
               CONVERT(DECIMAL(18, 6), t2.workedHours) AS workedHours ,
               CONVERT(DECIMAL(18, 6), t2.empTotalWorkedHrs) AS empTotalWorkedHrs ,
               CONVERT(DECIMAL(18, 6), t2.sickTimeAppliedHours) AS sickTimeAppliedHours ,
               t1.lastWorkedDate ,
               t2.firstWorkedDate ,
               t1.lastPaidDate ,
               t1.hireDate ,
               t1.rehireDate ,
               t1.clientEmployeeCount ,
               t2.employeeWorkDays ,
               t1.employeeAccrualId ,
               t1.previousWorkedDate ,
               CONVERT(DECIMAL(18, 6), t2.totalWorkedHours) AS totalWorkedHours ,
               CONVERT(DECIMAL(18, 6), t2.totalSickTimeAvailable) AS totalSickTimeAvailable ,
               CONVERT(DECIMAL(18, 6), t2.totalSickTimeTaken) AS totalSickTimeTaken ,
               CONVERT(DECIMAL(18, 6), t2.prevYearSickTimeAvailable) AS prevYearSickTimeAvailable ,
               CONVERT(DECIMAL(18, 6), t1.partialHours) AS partialHours ,
               t1.clientmax_accrual_per_year ,
               t1.Processed_Week_Number ,
               t2.currentWorkDays ,
               t1.rowNumber
        INTO   #tmp_emp_weekly_work_details
        FROM   #tmp_int_data t1
               JOIN #tmp_sick_data t2 ON t2.rowNumber = t1.rowNumber
                                         AND t2.eorEmployeeId = t1.eorEmployeeId
                                         AND t2.clientId = t1.clientId
                                         AND t2.workState = t1.workState
                                         AND t2.city = t1.city;

        IF OBJECT_ID('tempdb..#tmp_sick_time_details') IS NOT NULL
            DROP TABLE #tmp_sick_time_details;

        SELECT /*CONVERT(DECIMAL(18,6),empDetail.totalWorkedHours) +*/ CONVERT(
                                                                                  DECIMAL(18, 6) ,
                                                                                  empDetail.workedHours
                                                                              ) AS workedhours ,
                                                                       CONVERT(
                                                                                  DECIMAL(18, 6) ,
                                                                                  empDetail.partialHours
                                                                              ) AS partialHours ,
                    ISNULL(clsick.accrual_rate, sick.accrual_rate) AS accrual_rate,
                    ISNULL(clsick.accrual_min_hours, sick.accrual_min_hours) AS accrual_min_hours,
                                                                       CONVERT(
                                                                                  DECIMAL(18, 6) ,
                                                                                  empDetail.totalSickTimeAvailable
                                                                              ) AS totalSickTimeAvailable ,
                                                                       CONVERT(
                                                                                  DECIMAL(18, 6) ,
                                                                                  empDetail.prevYearSickTimeAvailable
                                                                              ) AS prevYearSickTimeAvailable ,
                                                                       COALESCE(empSick.max_accrual_per_year, clsick.max_accrual_per_year, sick.max_accrual_per_year) AS max_accrual_per_year,
                                                                       sick.Max_Accrual_Per_Year ,
                                                                       sick.Rule_Id ,
                                                                       empDetail.eorEmployeeId ,
                                                                       empDetail.clientId ,
                                                                       empDetail.workState ,
                                                                       sick.city ,
                                                                       CONVERT(
                                                                                  DECIMAL(18, 6) ,
                                                                                  empDetail.empTotalWorkedHrs
                                                                              ) AS empTotalWorkedHrs ,
                                                                       empDetail.currentWorkDays AS currentWorkDays,
ISNULL(clsick.is_carry_on_rehire, sick.is_carry_on_rehire) AS is_carry_on_rehire,
                    ISNULL(clsick.rehired_days, sick.rehired_days) AS rehired_days,
                    ISNULL(clsick.employee_min_work_hours, sick.employee_min_work_hours) AS employee_min_work_hours,
                    ISNULL(clsick.employee_min_work_days, sick.employee_min_work_days) AS employee_min_work_days,
                    ISNULL(clsick.wait_period_days, sick.wait_period_days) AS wait_period_days,
                    COALESCE(empSick.front_load_hours, clsick.front_load_all_employees, 0) AS Front_Load_Hours
        INTO                                                           #tmp_sick_time_details
        FROM                                                           CapsPay.Sick_Time_Accrual_Rule sick
                                                                       JOIN #tmp_emp_weekly_work_details empDetail ON empDetail.workState = sick.State AND sick.Is_Deleted=0 AND sick.Is_Active=1
          LEFT JOIN CapsPay.Client_Sick_Time_Accrual_Rule clsick ON clsick.client_id = empDetail.clientid
                                                                    AND clsick.sick_time_rule_id = sick.rule_id
                                                                    AND clsick.is_active = 1
                                                                    AND clsick.is_deleted = 0
          LEFT JOIN CapsPay.Client_Employee_Sick_Time_Accrual empSick ON empSick.eor_employee_id = empDetail.eoremployeeid
                                                                         AND empSick.client_id = empDetail.clientid
                                                                         AND sick.rule_id = empSick.sick_time_rule_id
                                                                         AND empSick.is_apply_sick_time = 1
                                                                         AND empSick.is_deleted = 0
        WHERE                                                          empDetail.workState = sick.State
                                                                       AND empDetail.city = sick.city
                                                                       AND sick.Is_Deleted = 0
                                                                       AND sick.Is_Active = 1
                                                                       AND sick.Effective_Date <= GETDATE();


        SELECT /*CASE WHEN CONVERT(DECIMAL(18, 6), SUM(t1.workedhours)) >= CONVERT(
                                                                                      DECIMAL(18, 6) ,
                                                                                      MAX(t1.Accrual_Min_Hours)
                                                                                  ) THEN
            ( CONVERT(DECIMAL(18, 6), SUM(t1.workedhours))
              / CONVERT(DECIMAL(18, 6), MAX(t1.Accrual_Min_Hours))
            )
            * CONVERT(DECIMAL(18, 6), MAX(t1.Accrual_Rate))
                      ELSE 0
                 END AS Calculated_Sick_Time ,*/

                 ( CONVERT(DECIMAL(18, 6), SUM(t1.workedhours))
                   / CONVERT(DECIMAL(18, 6), MAX(t1.Accrual_Min_Hours))
                 )
                 * CONVERT(DECIMAL(18, 6), MAX(t1.Accrual_Rate)) AS Calculated_Sick_Time ,
                 CONVERT(DECIMAL(18, 6), MAX(t1.totalSickTimeAvailable))
                 + CONVERT(DECIMAL(18, 6), MAX(t1.prevYearSickTimeAvailable)) AS Current_Total ,
                 IIF(t1.clientmax_accrual_per_year > 0 ,
                     t1.clientmax_accrual_per_year,
                     t1.Max_Accrual_Per_Year) AS max_accrual_per_year ,
                 t1.Rule_Id ,
                 t1.eorEmployeeId ,
                 CONVERT(DECIMAL(18, 6), SUM(t1.workedhours)) AS workedhours ,
                 t1.clientId ,
                 t1.workState ,
                 t1.city ,
                 CONVERT(DECIMAL(18, 6), SUM(t1.empTotalWorkedHrs)) AS empTotalWorkedHrs ,
                 MAX(t1.currentWorkDays) AS currentWorkDays
        INTO     #tmp_variables
        FROM     #tmp_sick_time_details t1
        GROUP BY t1.eorEmployeeId ,
                 t1.clientId ,
                 IIF(t1.clientmax_accrual_per_year > 0 ,
                     t1.clientmax_accrual_per_year,
                     t1.Max_Accrual_Per_Year),
                 t1.Rule_Id ,
                 t1.workState ,
                 t1.city;

        SELECT DISTINCT sick.Rule_Id ,
               sick.city ,
               CONVERT(DECIMAL(18, 6), empDetail.totalSickTimeAvailable)
               + CONVERT(DECIMAL(18, 6), empDetail.prevYearSickTimeAvailable) AS currentTotal , --Check for maximum accruals per year
               ( CONVERT(DECIMAL(18, 6), empDetail.totalSickTimeTaken)
                 + CONVERT(DECIMAL(18, 6), empDetail.sickTimeAppliedHours)
               ) AS totalSickTimeTaken ,
               CONVERT(DECIMAL(18, 6), empDetail.workedHours) AS workedHours ,
               empDetail.eorEmployeeId ,
               pData.Employee_Accrual_Id AS employeeaccrualid ,
               empDetail.lastWorkedDate ,
               empDetail.lastPaidDate ,
               empDetail.employeeWorkDays ,
               empDetail.workState ,
               ISNULL(pData.Last_Worked_Date, empDetail.lastWorkedDate) AS prevWorkedDate ,
               CONVERT(INT, pData.Is_Eligible) AS prevIs_Eligible ,
               CONVERT(DECIMAL(18, 6), empDetail.prevYearSickTimeAvailable) AS prevYearSickTimeAvailable ,
               empDetail.clientId ,
               empDetail.firstWorkedDate AS firstWorkedDate ,
               CONVERT(DECIMAL(18, 6), empDetail.empTotalWorkedHrs) AS empTotalWorkedHrs ,
               CONVERT(DECIMAL(18, 6), empDetail.totalWorkedHours) AS prevHours ,
               CONVERT(DECIMAL(18, 6), empDetail.sickTimeAppliedHours) AS currentSickTimeTaken
        INTO   #tmp_sick_details
        FROM   CapsPay.Sick_Time_Accrual_Rule sick
               JOIN #tmp_emp_weekly_work_details empDetail ON empDetail.workState = sick.State AND sick.Is_Deleted=0 AND sick.Is_Active=1
               LEFT JOIN CapsPay.Sick_Time_Accrual_Processed_Data pData ON pData.rule_id = sick.Rule_Id
                                                                           AND empDetail.eorEmployeeId = pData.Eor_Employee_Id
                                                                           AND empDetail.clientId = pData.Client_Id
                                                                           AND pData.is_deleted = 0
        WHERE  (   empDetail.workState = sick.State
                   AND ( empDetail.city = sick.city )
               )
               AND sick.Is_Deleted = 0
               AND sick.Is_Active = 1
               AND sick.Effective_Date <= GETDATE();

        SELECT   sick.eorEmployeeId ,
                 sick.clientId ,
                 sick.Rule_Id ,
                 sick.workState ,
                 sick.city ,
                 SUM(sick.workedHours) AS totalWorkedHours ,
                 MAX(tmp.Calculated_Sick_Time) AS totalSickTimeAvailable ,
                 SUM(sick.employeeWorkDays) AS employeeWorkDays ,
                 MAX(sick.lastWorkedDate) AS lastWorkedDate ,
                 MAX(sick.lastPaidDate) AS lastPaidDate ,
                 SUM(sick.totalSickTimeTaken) AS totalSickTimeTaken ,
                 MAX(tmp.Calculated_Sick_Time) AS Calculated_Sick_Time ,
                 MAX(tmp.max_accrual_per_year) AS max_accrual_per_year ,
                 MAX(tmp.Current_Total) AS currentTotal ,
                 MAX(sick.employeeaccrualid) AS employeeaccrualid ,
                 MAX(ISNULL(sick.prevYearSickTimeAvailable, 0)) AS prevyearsicktimeavailable ,
                 MAX(ISNULL(sick.prevIs_Eligible, 0)) AS prevIs_Eligible ,
                 MIN(sick.firstWorkedDate) AS firstWorkedDate ,
                 MIN(sick.prevWorkedDate) AS prevWorkedDate ,
                 SUM(sick.empTotalWorkedHrs) AS empTotalWorkedHrs ,
                 MAX(tmp.currentWorkDays) AS currentWorkDays ,
                 MAX(sick.currentSickTimeTaken) AS currentSickTimeTaken ,
                 MAX(sick.prevHours) AS prevHours
        INTO     #tmp_aagrt
        FROM     #tmp_sick_details sick
                 JOIN #tmp_variables tmp ON tmp.eorEmployeeId = sick.eorEmployeeId
                                            AND tmp.Rule_Id = sick.Rule_Id
                                            AND tmp.clientId = sick.clientId
        GROUP BY sick.eorEmployeeId ,
                 sick.clientId ,
                 sick.Rule_Id ,
                 sick.workState ,
                 sick.city;

        SELECT aggr.employeeaccrualid ,
               aggr.eorEmployeeId ,
               aggr.clientId ,
               aggr.Rule_Id ,
               aggr.workState ,
               aggr.City ,
                     CASE
                       WHEN (sickRule.is_carry_on_rehire = 1
                             AND DATEDIFF(DAY, aggr.prevworkeddate, aggr.lastworkeddate) > sickRule.rehired_days) THEN
                         CAST(aggr.emptotalworkedhrs AS DECIMAL(10, 2))
                       ELSE
                         aggr.totalworkedhours
                     END AS totalworkedhours,
               CONVERT(
                          DECIMAL(18, 6) ,
                          CASE 
						  WHEN sickRule.front_load_hours > 0 THEN
                         sickRule.front_load_hours
						  
						  WHEN maxreachedemp.Total_Sick_Time_Availble
                                    + IIF(
                                          maxreachedemp.prev_year_sick_time_available < 0 ,
                                          0 ,
                                          maxreachedemp.prev_year_sick_time_available) >= maxreachedemp.Max_Accrual_Per_Year THEN
                                   0
                               ELSE
                                   CASE /*WHEN ( rle.Is_Carry_On_Rehire = 1
                                      AND DATEDIFF(
                                                     DAY ,
                                                     aggr.prevWorkedDate,
                                                     ISNULL(
                                                               rgp.first_start_date ,
                                                               lastWorkedDate
                                                           )
                                                 ) > rle.Rehired_Days
                                    ) THEN
                                   IIF(
                                       aggr.empTotalWorkedHrs >= Accrual_Min_Hours ,
                                       ( aggr.empTotalWorkedHrs
                                         / Accrual_Min_Hours
                                       ) * Accrual_Rate,
                                       0)*/
                                        WHEN aggr.prevyearsicktimeavailable >= aggr.max_accrual_per_year THEN
                                            0
                                        WHEN aggr.Calculated_Sick_Time
                                             + aggr.prevyearsicktimeavailable >= aggr.max_accrual_per_year THEN
                                            /*aggr.max_accrual_per_year*/
                                            IIF(
                                                aggr.max_accrual_per_year > aggr.prevyearsicktimeavailable ,
                                                IIF(
                                                    aggr.prevyearsicktimeavailable < 0 ,
                                                    aggr.max_accrual_per_year,
                                                    aggr.max_accrual_per_year
                                                    - aggr.prevyearsicktimeavailable),
                                                0)
                                        ELSE aggr.Calculated_Sick_Time
                                   END
                          END
                      ) AS totalsicktimeavailable ,
               CASE WHEN (   sickRule.Is_Carry_On_Rehire = 1
                             AND DATEDIFF(
                                             DAY ,
                                             aggr.prevWorkedDate,
                                             ISNULL(
                                                       rgp.first_start_date ,
                                                       aggr.lastWorkedDate
                                                   )
                                         ) > sickRule.Rehired_Days
                         ) THEN aggr.currentWorkDays
                    ELSE aggr.employeeWorkDays
               END AS employeeworkdays ,
               aggr.lastWorkedDate ,
               aggr.lastPaidDate ,
               CONVERT(
                          DECIMAL(18, 6) ,
                          CASE WHEN ( sickRule.Is_Carry_On_Rehire = 1
                                      AND DATEDIFF(
                                                     DAY ,
                                                     aggr.prevWorkedDate,
                                                     ISNULL(
                                                               rgp.first_start_date ,
                                                               aggr.lastWorkedDate
                                                           )
                                                 ) > sickRule.Rehired_Days
                                    ) THEN currentSickTimeTaken
                               ELSE totalSickTimeTaken
                          END
                      ) AS totalsicktimetaken ,
               sickRule.Max_Accrual_Per_Year ,
               currentTotal ,
               CONVERT(
                          DECIMAL(18, 6) ,
                          CASE WHEN ( sickRule.Is_Carry_On_Rehire = 1
                                      AND DATEDIFF(
                                                     DAY ,
                                                     aggr.prevWorkedDate,
                                                     ISNULL(
                                                               rgp.first_start_date ,
                                                               aggr.lastWorkedDate
                                                           )
                                                 ) > sickRule.Rehired_Days
                                    ) THEN 0
                               ELSE aggr.prevyearsicktimeavailable
                          END
                      ) AS prevyearsicktimeavailable ,
               CASE WHEN (   (   aggr.totalWorkedHours + aggr.prevHours < sickRule.Employee_Min_Work_Hours -- min work hours
                                 OR aggr.employeeWorkDays < sickRule.Employee_Min_Work_Days -- min work Days
                                 OR DATEDIFF(DAY, aggr.firstWorkedDate, GETDATE()) < sickRule.Wait_Period_Days --Wait period
                             )
<<<<<<< HEAD
<<<<<<< HEAD
                             AND aggr.prevIs_Eligible = 0
||||||| parent of dc552251da... re #3711 changes For Client Sick time Rule
    BEGIN
||||||| parent of e600a90018... re #3714 client sick time changes
                             AND prevIs_Eligible = 0
||||||| parent of 461af6e6a9... re #3714 client sick time changes
                             AND prevIs_Eligible = 0
=======
                             AND aggr.prevIs_Eligible = 0
>>>>>>> 461af6e6a9... re #3714 client sick time changes
                         )
                         OR (   ( sickRule.Is_Carry_On_Rehire = 1 )
                                AND DATEDIFF(
                                                DAY ,
                                                aggr.lastWorkedDate,
                                                GETDATE()
                                            ) > sickRule.Rehired_Days
                                AND aggr.prevIs_Eligible = 1
                            ) THEN -- Rehire days

                        0
                    ELSE 1
               END AS isEligible ,
               0 AS partialHours ,
               CASE WHEN (   sickRule.Is_Carry_On_Rehire = 1
                             AND DATEDIFF(
                                             DAY ,
                                             aggr.prevWorkedDate,
                                             ISNULL(
                                                       rgp.first_start_date ,
                                                       aggr.lastWorkedDate
                                                   )
                                         ) > sickRule.Rehired_Days
                         ) THEN 1
                    ELSE 0
               END AS isRehire
        INTO   #tmp_final_data
        FROM   #tmp_aagrt aggr
               JOIN CapsPay.Sick_Time_Accrual_Rule rle ON rle.Rule_Id = aggr.Rule_Id
                                                          AND rle.Is_Deleted = 0 AND rle.Is_Deleted=0 AND rle.Is_Active=1
               LEFT JOIN #tmp_for_rehiregapcheck rgp ON aggr.eorEmployeeId = rgp.Eor_Employee_Id
                                                        AND rgp.Client_Id = aggr.clientId
														AND aggr.Rule_Id=rgp.Rule_Id
          INNER JOIN #tmp_sick_time_details sickRule ON sickRule.clientid = aggr.clientid
                                                        AND sickRule.eoremployeeid = aggr.eoremployeeid
                                                        AND sickRule.workstate = aggr.workstate
                                                        AND sickRule.city = aggr.city
               LEFT JOIN (   SELECT DISTINCT sp.Client_Id ,
                                    sp.Eor_Employee_Id ,
                                    sp.rule_id ,
                                    sp.Total_Sick_Time_Availble ,
                                    sp.Total_Sick_Time_Taken ,
                                    sp.prev_year_sick_time_available ,
                                    sr.Max_Accrual_Per_Year
                             FROM   CapsPay.Sick_Time_Accrual_Processed_History_Data sp
                                    JOIN (   SELECT   sph.Client_Id ,
                                                      sph.Eor_Employee_Id ,
                                                      sph.rule_id ,
                                                      MAX(sph.Processeed_History_Id) AS Processeed_History_Id
                                             FROM     CapsPay.Sick_Time_Accrual_Processed_History_Data sph
                                             WHERE    YEAR(sph.Last_Worked_Date) = (   SELECT CASE WHEN iteration = 1
                                                                                                        AND prev_data = 1 THEN
                                                                                                       preyear
                                                                                                   ELSE
                                                                                                       curyear
                                                                                              END
                                                                                       FROM   #tmpyear
                                                                                   )
                                             GROUP BY sph.Client_Id ,
                                                      sph.Eor_Employee_Id ,
                                                      sph.rule_id
                                         ) AS a ON a.Processeed_History_Id = sp.Processeed_History_Id
                                    JOIN CapsPay.Sick_Time_Accrual_Rule sr ON sr.Rule_Id = sp.rule_id AND sr.Is_Deleted=0 AND sr.Is_Active=1
                         ) AS maxreachedemp ON maxreachedemp.Client_Id = aggr.clientId
                                               AND maxreachedemp.Eor_Employee_Id = aggr.eorEmployeeId
                                               AND maxreachedemp.rule_id = aggr.Rule_Id;

        -- Update Existing Processed Data
        UPDATE procData
        SET    Total_Worked_Hours = IIF(calcData.isRehire = 1 ,
                                        calcData.totalworkedhours,
                                        procData.Total_Worked_Hours
                                        + calcData.totalworkedhours) ,
               Total_Sick_Time_Availble = IIF(calcData.isRehire=0, procData.Total_Sick_Time_Availble+calcData.totalsicktimeavailable,calcData.totalsicktimeavailable) ,
               Total_Sick_Time_Taken = IIF(calcData.isRehire=0, procData.Total_Sick_Time_Taken+calcData.totalsicktimetaken ,calcData.totalsicktimetaken),
               Last_Worked_Date = calcData.lastWorkedDate ,
               Last_Paid_Date = calcData.lastPaidDate ,
               Num_Worked_Days = calcData.employeeworkdays ,
               Last_Run_Date = GETDATE() ,
               Is_Eligible = calcData.isEligible ,
               --partial_hours = calcData.partialHours ,
               partial_hours = 0 ,
               rule_id = calcData.rule_id ,
               processed_week_number = @V_Week_number ,
               tmp_id = 1
        FROM   CapsPay.Sick_Time_Accrual_Processed_Data procData
               JOIN #tmp_final_data calcData ON procData.Employee_Accrual_Id = calcData.employeeaccrualid
                                                AND calcData.employeeaccrualid IS NOT NULL
        WHERE  procData.is_deleted = 0
               AND YEAR(calcData.lastWorkedDate) = (   SELECT CASE WHEN iteration = 1
                                                                        AND prev_data = 1 THEN
                                                                       preyear
                                                                   ELSE
                                                                       curyear
                                                              END
                                                       FROM   #tmpyear
                                                   )
               AND NOT EXISTS (   SELECT 1
                                  FROM   #tmpyear
                                  WHERE  iteration = 1
                                         AND prev_data = 1
                              );
        SET @V_Row_Count = @V_Row_Count + @@ROWCOUNT;
=======
                             AND aggr.prevIs_Eligible = 0
                         )
                         OR (   ( sickRule.Is_Carry_On_Rehire = 1 )
                                AND DATEDIFF(
                                                DAY ,
                                                aggr.lastWorkedDate,
                                                GETDATE()
                                            ) > sickRule.Rehired_Days
                                AND aggr.prevIs_Eligible = 1
                            ) THEN -- Rehire days

                        0
                    ELSE 1
               END AS isEligible ,
               0 AS partialHours ,
               CASE WHEN (   sickRule.Is_Carry_On_Rehire = 1
                             AND DATEDIFF(
                                             DAY ,
                                             aggr.prevWorkedDate,
                                             ISNULL(
                                                       rgp.first_start_date ,
                                                       aggr.lastWorkedDate
                                                   )
                                         ) > sickRule.Rehired_Days
                         ) THEN 1
                    ELSE 0
               END AS isRehire
        INTO   #tmp_final_data
        FROM   #tmp_aagrt aggr
               JOIN CapsPay.Sick_Time_Accrual_Rule rle ON rle.Rule_Id = aggr.Rule_Id
                                                          AND rle.Is_Deleted = 0 AND rle.Is_Deleted=0 AND rle.Is_Active=1
               LEFT JOIN #tmp_for_rehiregapcheck rgp ON aggr.eorEmployeeId = rgp.Eor_Employee_Id
                                                        AND rgp.Client_Id = aggr.clientId
														AND aggr.Rule_Id=rgp.Rule_Id
          INNER JOIN #tmp_sick_time_details sickRule ON sickRule.clientid = aggr.clientid
                                                        AND sickRule.eoremployeeid = aggr.eoremployeeid
                                                        AND sickRule.workstate = aggr.workstate
                                                        AND sickRule.city = aggr.city
               LEFT JOIN (   SELECT DISTINCT sp.Client_Id ,
                                    sp.Eor_Employee_Id ,
                                    sp.rule_id ,
                                    sp.Total_Sick_Time_Availble ,
                                    sp.Total_Sick_Time_Taken ,
                                    sp.prev_year_sick_time_available ,
                                    sr.Max_Accrual_Per_Year
                             FROM   CapsPay.Sick_Time_Accrual_Processed_History_Data sp
                                    JOIN (   SELECT   sph.Client_Id ,
                                                      sph.Eor_Employee_Id ,
                                                      sph.rule_id ,
                                                      MAX(sph.Processeed_History_Id) AS Processeed_History_Id
                                             FROM     CapsPay.Sick_Time_Accrual_Processed_History_Data sph
                                             WHERE    YEAR(sph.Last_Worked_Date) = (   SELECT CASE WHEN iteration = 1
                                                                                                        AND prev_data = 1 THEN
                                                                                                       preyear
                                                                                                   ELSE
                                                                                                       curyear
                                                                                              END
                                                                                       FROM   #tmpyear
                                                                                   )
                                             GROUP BY sph.Client_Id ,
                                                      sph.Eor_Employee_Id ,
                                                      sph.rule_id
                                         ) AS a ON a.Processeed_History_Id = sp.Processeed_History_Id
                                    JOIN CapsPay.Sick_Time_Accrual_Rule sr ON sr.Rule_Id = sp.rule_id AND sr.Is_Deleted=0 AND sr.Is_Active=1
                         ) AS maxreachedemp ON maxreachedemp.Client_Id = aggr.clientId
                                               AND maxreachedemp.Eor_Employee_Id = aggr.eorEmployeeId
                                               AND maxreachedemp.rule_id = aggr.Rule_Id;

        -- Update Existing Processed Data
        UPDATE procData
        SET    Total_Worked_Hours = IIF(calcData.isRehire = 1 ,
                                        calcData.totalworkedhours,
                                        procData.Total_Worked_Hours
                                        + calcData.totalworkedhours) ,
               Total_Sick_Time_Availble = IIF(calcData.isRehire=0, procData.Total_Sick_Time_Availble+calcData.totalsicktimeavailable,calcData.totalsicktimeavailable) ,
               Total_Sick_Time_Taken = IIF(calcData.isRehire=0, procData.Total_Sick_Time_Taken+calcData.totalsicktimetaken ,calcData.totalsicktimetaken),
               Last_Worked_Date = calcData.lastWorkedDate ,
               Last_Paid_Date = calcData.lastPaidDate ,
               Num_Worked_Days = calcData.employeeworkdays ,
               Last_Run_Date = GETDATE() ,
               Is_Eligible = calcData.isEligible ,
               --partial_hours = calcData.partialHours ,
               partial_hours = 0 ,
               rule_id = calcData.rule_id ,
               processed_week_number = @V_Week_number ,
               tmp_id = 1
        FROM   CapsPay.Sick_Time_Accrual_Processed_Data procData
               JOIN #tmp_final_data calcData ON procData.Employee_Accrual_Id = calcData.employeeaccrualid
                                                AND calcData.employeeaccrualid IS NOT NULL
        WHERE  procData.is_deleted = 0
               AND YEAR(calcData.lastWorkedDate) = (   SELECT CASE WHEN iteration = 1
                                                                        AND prev_data = 1 THEN
                                                                       preyear
                                                                   ELSE
                                                                       curyear
                                                              END
                                                       FROM   #tmpyear
                                                   )
               AND NOT EXISTS (   SELECT 1
                                  FROM   #tmpyear
                                  WHERE  iteration = 1
                                         AND prev_data = 1
                              );
        SET @V_Row_Count = @V_Row_Count + @@ROWCOUNT;
>>>>>>> e600a90018... re #3714 client sick time changes

<<<<<<< HEAD
        DECLARE @V_Row_Count INT = 0;
        DECLARE @V_Week_number INT = 0;
||||||| parent of e600a90018... re #3714 client sick time changes
        UPDATE procData
        SET    Last_Worked_Date = calcData.lastWorkedDate ,
               Last_Paid_Date = calcData.lastPaidDate ,
               Last_Run_Date = GETDATE() ,
               procData.prev_year_sick_time_available = ( procData.prev_year_sick_time_available
                                                          + calcData.totalsicktimeavailable
                                                        )
                                                        - calcData.totalsicktimetaken ,
                          /*+ ISNULL(
                                                                             (( calcData.partialHours
                                                                                * CONVERT(
                                                                                             DECIMAL(18, 6) ,
                                                                                             sr.Accrual_Rate
                                                                                         )
                                                                              )
                                                                              / CONVERT(
                                                                                           DECIMAL(18, 6) ,
                                                                                           sr.Accrual_Min_Hours
                                                                                       )
                                                                             ) ,
                                                                             0
                                                                         )*/
               tmp_id = 1 /*,
               procData.partial_hours = 0*/
        FROM   CapsPay.Sick_Time_Accrual_Processed_Data procData
               JOIN #tmp_final_data calcData ON procData.Employee_Accrual_Id = calcData.employeeaccrualid
                                                AND calcData.employeeaccrualid IS NOT NULL
               LEFT JOIN CapsPay.Sick_Time_Accrual_Rule sr ON sr.Rule_Id = calcData.rule_id AND sr.Is_Deleted=0 AND sr.Is_Active=1
        WHERE  procData.is_deleted = 0
               AND YEAR(calcData.lastWorkedDate) = (   SELECT CASE WHEN iteration = 1
                                                                        AND prev_data = 1 THEN
                                                                       preyear
                                                                   ELSE
                                                                       curyear
                                                              END
                                                       FROM   #tmpyear
                                                   )
               AND EXISTS (   SELECT 1
                              FROM   #tmpyear
                              WHERE  iteration = 1
                                     AND prev_data = 1
                          );
=======
        UPDATE procData
        SET    Last_Worked_Date = calcData.lastWorkedDate ,
               Last_Paid_Date = calcData.lastPaidDate ,
               Last_Run_Date = GETDATE() ,
               procData.prev_year_sick_time_available = ( procData.prev_year_sick_time_available
                                                          + calcData.totalsicktimeavailable
                                                        )
                                                        - calcData.totalsicktimetaken ,
                          /*+ ISNULL(
                                                                             (( calcData.partialHours
                                                                                * CONVERT(
                                                                                             DECIMAL(18, 6) ,
                                                                                             sr.Accrual_Rate
                                                                                         )
                                                                              )
                                                                              / CONVERT(
                                                                                           DECIMAL(18, 6) ,
                                                                                           sr.Accrual_Min_Hours
                                                                                       )
                                                                             ) ,
                                                                             0
                                                                         )*/
               tmp_id = 1 /*,
               procData.partial_hours = 0*/
        FROM   CapsPay.Sick_Time_Accrual_Processed_Data procData
               JOIN #tmp_final_data calcData ON procData.Employee_Accrual_Id = calcData.employeeaccrualid
                                                AND calcData.employeeaccrualid IS NOT NULL
               LEFT JOIN CapsPay.Sick_Time_Accrual_Rule sr ON sr.Rule_Id = calcData.rule_id AND sr.Is_Deleted=0 AND sr.Is_Active=1
        WHERE  procData.is_deleted = 0
               AND YEAR(calcData.lastWorkedDate) = (   SELECT CASE WHEN iteration = 1
                                                                        AND prev_data = 1 THEN
                                                                       preyear
                                                                   ELSE
                                                                       curyear
                                                              END
                                                       FROM   #tmpyear
                                                   )
               AND EXISTS (   SELECT 1
                              FROM   #tmpyear
                              WHERE  iteration = 1
                                     AND prev_data = 1
                          );
>>>>>>> e600a90018... re #3714 client sick time changes

        IF OBJECT_ID('tempdb..#tmp_int_data') IS NOT NULL
            TRUNCATE TABLE #tmp_int_data;

        -- Get Employee Weekly Work Details
        SELECT   DISTINCT t1.Client_Id clientId ,
                 t1.Eor_Employee_Id AS eorEmployeeId ,
                 t1.Work_State AS workState ,
                 CASE WHEN ISNULL(t2.City, '') = ''
                           AND t1.City IS NOT NULL THEN t1.City
                      WHEN t2.City IS NOT NULL THEN t2.City
                      ELSE t1.City
                 END AS city ,
                 CONVERT(DECIMAL(18, 6), t1.Worked_Hours) AS workedHours ,
                 CONVERT(DECIMAL(18, 6), t1.total_worked_hours) AS empTotalWorkedHrs ,
                 CONVERT(DECIMAL(18, 6), t1.Sick_Time_Applied_Hours) AS sickTimeAppliedHours ,
                 t1.Last_Worked_Date AS lastWorkedDate ,
                 t1.first_worked_date AS firstWorkedDate ,
                 t1.Last_Paid_Date AS lastPaidDate ,
                 t1.Hire_Date AS hireDate ,
                 t1.Rehire_Date AS rehireDate ,
                 t1.Client_Employee_Count AS clientEmployeeCount ,
                 ( t1.Employee_Work_Days + ISNULL(t2.Num_Worked_Days, 0)) AS employeeWorkDays ,
                 t2.Employee_Accrual_Id employeeAccrualId ,
                 t2.Last_Worked_Date AS previousWorkedDate ,
                 CASE WHEN t1.Work_State IS NOT NULL
                           AND ISNULL(t2.City, '') = ISNULL(t1.City, '') THEN
                          COALESCE(t2.Total_Worked_Hours, 0)
                      ELSE 0
                 END AS totalWorkedHours ,
                 COALESCE(t2.Total_Sick_Time_Availble, 0) AS totalSickTimeAvailable ,
                 COALESCE(t2.Total_Sick_Time_Taken, 0) AS totalSickTimeTaken ,
                 COALESCE(t2.prev_year_sick_time_available, 0) AS prevYearSickTimeAvailable ,
                 COALESCE(t2.partial_hours, 0) AS partialHours ,
                 COALESCE(t4.Max_Accrual_Per_Year, t3.Max_Accrual_Per_Year, 0) AS clientmax_accrual_per_year ,
                 t1.processed_week_number AS Processed_Week_Number ,
                 t1.Employee_Work_Days AS currentWorkDays ,
                 ROW_NUMBER() OVER ( ORDER BY t1.Eor_Employee_Id ,
                                              t1.Client_Id
                                   ) AS rowNumber
        INTO     #tmp_int_data
        FROM     CapsPay.Sick_Time_Accrual_Caps_Weekly_Data t1
                 LEFT JOIN CapsPay.Client_Sick_Time_Accrual_Rule t3 ON t1.Client_Id = t3.Client_Id
                                                                       AND t3.Is_Deleted = 0 AND t3.Is_Active=1
                 LEFT JOIN CapsPay.Client_Employee_Sick_Time_Accrual t4 ON t4.Client_Id = t1.Client_Id
                                                                           AND t4.Eor_Employee_Id = t1.Eor_Employee_Id
                 LEFT JOIN CapsPay.Sick_Time_Accrual_Processed_Data t2 ON t1.Client_Id = t2.Client_Id
                                                                          AND t2.is_deleted = 0
                                                                          AND t1.Eor_Employee_Id = t2.Eor_Employee_Id
                                                                          AND t1.Work_State = t2.Work_State
                                                                          AND COALESCE(t1.City, '') = COALESCE(t2.City, '')
                                                                          AND t2.Last_Worked_Date <= t1.Last_Worked_Date
                                                                          AND t2.Last_Run_Date = (   SELECT MAX(t4.Last_Run_Date)
                                                                                                     FROM   CapsPay.Sick_Time_Accrual_Processed_Data t4
                                                                                                     WHERE  t4.Client_Id = t2.Client_Id
                                                                                                            AND t4.Eor_Employee_Id = t2.Eor_Employee_Id
                                                                                                            AND t4.Work_State = t2.Work_State
                                                                                                            AND COALESCE(t4.City, '') = COALESCE(t2.City, '')
                                                                                                            AND t4.is_deleted = 0
                                                                                                 )
        WHERE    t1.Is_Processed = 0
                 AND t1.is_deleted = 0
                 AND YEAR(t1.Last_Worked_Date) = (   SELECT CASE WHEN iteration = 1
                                                                      AND prev_data = 1 THEN
                                                                     preyear
                                                                 ELSE curyear
                                                            END
                                                     FROM   #tmpyear
                                                 )
        ORDER BY t1.Eor_Employee_Id;


        SET @V_Week_number = (   SELECT MIN(Processed_Week_Number)
                                 FROM   #tmp_int_data
                             );
        IF OBJECT_ID('tempdb..#tmp_sick_data') IS NOT NULL
            TRUNCATE TABLE #tmp_sick_data;
        SELECT   eorEmployeeId ,
                 clientId ,
                 workState ,
                 city ,
                 MAX(totalSickTimeTaken) AS totalSickTimeTaken ,
                 SUM(CONVERT(DECIMAL(18, 6), workedHours)) AS workedHours ,
                 SUM(CONVERT(DECIMAL(18, 6), empTotalWorkedHrs)) AS empTotalWorkedHrs ,
                 SUM(CONVERT(DECIMAL(18, 6), sickTimeAppliedHours)) AS sickTimeAppliedHours ,
                 MAX(employeeWorkDays) AS employeeWorkDays ,
                 MAX(CONVERT(DECIMAL(18, 6), totalWorkedHours)) AS totalWorkedHours ,
                 MAX(CONVERT(DECIMAL(18, 6), totalSickTimeAvailable)) AS totalSickTimeAvailable ,
                 MAX(CONVERT(DECIMAL(18, 6), prevYearSickTimeAvailable)) AS prevYearSickTimeAvailable ,
                 SUM(currentWorkDays) AS currentWorkDays ,
                 MAX(rowNumber) AS rowNumber ,
                 MIN(firstWorkedDate) AS firstWorkedDate
        INTO     #tmp_sick_data
        FROM     #tmp_int_data
        GROUP BY eorEmployeeId ,
                 clientId ,
                 workState ,
                 city;

        IF OBJECT_ID('tempdb..#tmp_emp_weekly_work_details') IS NOT NULL
            TRUNCATE TABLE #tmp_emp_weekly_work_details;

        SELECT t1.clientId ,
               t1.eorEmployeeId ,
               t1.workState ,
               t1.city ,
               CONVERT(DECIMAL(18, 6), t2.workedHours) AS workedHours ,
               CONVERT(DECIMAL(18, 6), t2.empTotalWorkedHrs) AS empTotalWorkedHrs ,
               CONVERT(DECIMAL(18, 6), t2.sickTimeAppliedHours) AS sickTimeAppliedHours ,
               t1.lastWorkedDate ,
               t2.firstWorkedDate ,
               t1.lastPaidDate ,
               t1.hireDate ,
               t1.rehireDate ,
               t1.clientEmployeeCount ,
               t2.employeeWorkDays ,
               t1.employeeAccrualId ,
               t1.previousWorkedDate ,
               CONVERT(DECIMAL(18, 6), t2.totalWorkedHours) AS totalWorkedHours ,
               CONVERT(DECIMAL(18, 6), t2.totalSickTimeAvailable) AS totalSickTimeAvailable ,
               CONVERT(DECIMAL(18, 6), t2.totalSickTimeTaken) AS totalSickTimeTaken ,
               CONVERT(DECIMAL(18, 6), t2.prevYearSickTimeAvailable) AS prevYearSickTimeAvailable ,
               CONVERT(DECIMAL(18, 6), t1.partialHours) AS partialHours ,
               t1.clientmax_accrual_per_year ,
               t1.Processed_Week_Number ,
               t2.currentWorkDays ,
               t1.rowNumber
        INTO   #tmp_emp_weekly_work_details
        FROM   #tmp_int_data t1
               JOIN #tmp_sick_data t2 ON t2.rowNumber = t1.rowNumber
                                         AND t2.eorEmployeeId = t1.eorEmployeeId
                                         AND t2.clientId = t1.clientId
                                         AND t2.workState = t1.workState
                                         AND t2.city = t1.city;

        IF OBJECT_ID('tempdb..#tmp_sick_time_details') IS NOT NULL
            DROP TABLE #tmp_sick_time_details;

        SELECT /*CONVERT(DECIMAL(18,6),empDetail.totalWorkedHours) +*/ CONVERT(
                                                                                  DECIMAL(18, 6) ,
                                                                                  empDetail.workedHours
                                                                              ) AS workedhours ,
                                                                       CONVERT(
                                                                                  DECIMAL(18, 6) ,
                                                                                  empDetail.partialHours
                                                                              ) AS partialHours ,
                    ISNULL(clsick.accrual_rate, sick.accrual_rate) AS accrual_rate,
                    ISNULL(clsick.accrual_min_hours, sick.accrual_min_hours) AS accrual_min_hours,
                                                                       CONVERT(
                                                                                  DECIMAL(18, 6) ,
                                                                                  empDetail.totalSickTimeAvailable
                                                                              ) AS totalSickTimeAvailable ,
                                                                       CONVERT(
                                                                                  DECIMAL(18, 6) ,
                                                                                  empDetail.prevYearSickTimeAvailable
                                                                              ) AS prevYearSickTimeAvailable ,
                                                                       COALESCE(empSick.max_accrual_per_year, clsick.max_accrual_per_year, sick.max_accrual_per_year) AS max_accrual_per_year,
                                                                       sick.Max_Accrual_Per_Year ,
                                                                       sick.Rule_Id ,
                                                                       empDetail.eorEmployeeId ,
                                                                       empDetail.clientId ,
                                                                       empDetail.workState ,
                                                                       sick.city ,
                                                                       CONVERT(
                                                                                  DECIMAL(18, 6) ,
                                                                                  empDetail.empTotalWorkedHrs
                                                                              ) AS empTotalWorkedHrs ,
                                                                       empDetail.currentWorkDays AS currentWorkDays,
ISNULL(clsick.is_carry_on_rehire, sick.is_carry_on_rehire) AS is_carry_on_rehire,
                    ISNULL(clsick.rehired_days, sick.rehired_days) AS rehired_days,
                    ISNULL(clsick.employee_min_work_hours, sick.employee_min_work_hours) AS employee_min_work_hours,
                    ISNULL(clsick.employee_min_work_days, sick.employee_min_work_days) AS employee_min_work_days,
                    ISNULL(clsick.wait_period_days, sick.wait_period_days) AS wait_period_days,
                    COALESCE(empSick.front_load_hours, clsick.front_load_all_employees, 0) AS Front_Load_Hours
        INTO                                                           #tmp_sick_time_details
        FROM                                                           CapsPay.Sick_Time_Accrual_Rule sick
                                                                       JOIN #tmp_emp_weekly_work_details empDetail ON empDetail.workState = sick.State AND sick.Is_Deleted=0 AND sick.Is_Active=1
          LEFT JOIN CapsPay.Client_Sick_Time_Accrual_Rule clsick ON clsick.client_id = empDetail.clientid
                                                                    AND clsick.sick_time_rule_id = sick.rule_id
                                                                    AND clsick.is_active = 1
                                                                    AND clsick.is_deleted = 0
          LEFT JOIN CapsPay.Client_Employee_Sick_Time_Accrual empSick ON empSick.eor_employee_id = empDetail.eoremployeeid
                                                                         AND empSick.client_id = empDetail.clientid
                                                                         AND sick.rule_id = empSick.sick_time_rule_id
                                                                         AND empSick.is_apply_sick_time = 1
                                                                         AND empSick.is_deleted = 0
        WHERE                                                          empDetail.workState = sick.State
                                                                       AND empDetail.city = sick.city
                                                                       AND sick.Is_Deleted = 0
                                                                       AND sick.Is_Active = 1
                                                                       AND sick.Effective_Date <= GETDATE();


        SELECT /*CASE WHEN CONVERT(DECIMAL(18, 6), SUM(t1.workedhours)) >= CONVERT(
                                                                                      DECIMAL(18, 6) ,
                                                                                      MAX(t1.Accrual_Min_Hours)
                                                                                  ) THEN
            ( CONVERT(DECIMAL(18, 6), SUM(t1.workedhours))
              / CONVERT(DECIMAL(18, 6), MAX(t1.Accrual_Min_Hours))
            )
            * CONVERT(DECIMAL(18, 6), MAX(t1.Accrual_Rate))
                      ELSE 0
                 END AS Calculated_Sick_Time ,*/

                 ( CONVERT(DECIMAL(18, 6), SUM(t1.workedhours))
                   / CONVERT(DECIMAL(18, 6), MAX(t1.Accrual_Min_Hours))
                 )
                 * CONVERT(DECIMAL(18, 6), MAX(t1.Accrual_Rate)) AS Calculated_Sick_Time ,
                 CONVERT(DECIMAL(18, 6), MAX(t1.totalSickTimeAvailable))
                 + CONVERT(DECIMAL(18, 6), MAX(t1.prevYearSickTimeAvailable)) AS Current_Total ,
                 IIF(t1.clientmax_accrual_per_year > 0 ,
                     t1.clientmax_accrual_per_year,
                     t1.Max_Accrual_Per_Year) AS max_accrual_per_year ,
                 t1.Rule_Id ,
                 t1.eorEmployeeId ,
                 CONVERT(DECIMAL(18, 6), SUM(t1.workedhours)) AS workedhours ,
                 t1.clientId ,
                 t1.workState ,
                 t1.city ,
                 CONVERT(DECIMAL(18, 6), SUM(t1.empTotalWorkedHrs)) AS empTotalWorkedHrs ,
                 MAX(t1.currentWorkDays) AS currentWorkDays
        INTO     #tmp_variables
        FROM     #tmp_sick_time_details t1
        GROUP BY t1.eorEmployeeId ,
                 t1.clientId ,
                 IIF(t1.clientmax_accrual_per_year > 0 ,
                     t1.clientmax_accrual_per_year,
                     t1.Max_Accrual_Per_Year),
                 t1.Rule_Id ,
                 t1.workState ,
                 t1.city;

        SELECT DISTINCT sick.Rule_Id ,
               sick.city ,
               CONVERT(DECIMAL(18, 6), empDetail.totalSickTimeAvailable)
               + CONVERT(DECIMAL(18, 6), empDetail.prevYearSickTimeAvailable) AS currentTotal , --Check for maximum accruals per year
               ( CONVERT(DECIMAL(18, 6), empDetail.totalSickTimeTaken)
                 + CONVERT(DECIMAL(18, 6), empDetail.sickTimeAppliedHours)
               ) AS totalSickTimeTaken ,
               CONVERT(DECIMAL(18, 6), empDetail.workedHours) AS workedHours ,
               empDetail.eorEmployeeId ,
               pData.Employee_Accrual_Id AS employeeaccrualid ,
               empDetail.lastWorkedDate ,
               empDetail.lastPaidDate ,
               empDetail.employeeWorkDays ,
               empDetail.workState ,
               ISNULL(pData.Last_Worked_Date, empDetail.lastWorkedDate) AS prevWorkedDate ,
               CONVERT(INT, pData.Is_Eligible) AS prevIs_Eligible ,
               CONVERT(DECIMAL(18, 6), empDetail.prevYearSickTimeAvailable) AS prevYearSickTimeAvailable ,
               empDetail.clientId ,
               empDetail.firstWorkedDate AS firstWorkedDate ,
               CONVERT(DECIMAL(18, 6), empDetail.empTotalWorkedHrs) AS empTotalWorkedHrs ,
               CONVERT(DECIMAL(18, 6), empDetail.totalWorkedHours) AS prevHours ,
               CONVERT(DECIMAL(18, 6), empDetail.sickTimeAppliedHours) AS currentSickTimeTaken
        INTO   #tmp_sick_details
        FROM   CapsPay.Sick_Time_Accrual_Rule sick
               JOIN #tmp_emp_weekly_work_details empDetail ON empDetail.workState = sick.State AND sick.Is_Deleted=0 AND sick.Is_Active=1
               LEFT JOIN CapsPay.Sick_Time_Accrual_Processed_Data pData ON pData.rule_id = sick.Rule_Id
                                                                           AND empDetail.eorEmployeeId = pData.Eor_Employee_Id
                                                                           AND empDetail.clientId = pData.Client_Id
                                                                           AND pData.is_deleted = 0
        WHERE  (   empDetail.workState = sick.State
                   AND ( empDetail.city = sick.city )
               )
               AND sick.Is_Deleted = 0
               AND sick.Is_Active = 1
               AND sick.Effective_Date <= GETDATE();

        SELECT   sick.eorEmployeeId ,
                 sick.clientId ,
                 sick.Rule_Id ,
                 sick.workState ,
                 sick.city ,
                 SUM(sick.workedHours) AS totalWorkedHours ,
                 MAX(tmp.Calculated_Sick_Time) AS totalSickTimeAvailable ,
                 SUM(sick.employeeWorkDays) AS employeeWorkDays ,
                 MAX(sick.lastWorkedDate) AS lastWorkedDate ,
                 MAX(sick.lastPaidDate) AS lastPaidDate ,
                 SUM(sick.totalSickTimeTaken) AS totalSickTimeTaken ,
                 MAX(tmp.Calculated_Sick_Time) AS Calculated_Sick_Time ,
                 MAX(tmp.max_accrual_per_year) AS max_accrual_per_year ,
                 MAX(tmp.Current_Total) AS currentTotal ,
                 MAX(sick.employeeaccrualid) AS employeeaccrualid ,
                 MAX(ISNULL(sick.prevYearSickTimeAvailable, 0)) AS prevyearsicktimeavailable ,
                 MAX(ISNULL(sick.prevIs_Eligible, 0)) AS prevIs_Eligible ,
                 MIN(sick.firstWorkedDate) AS firstWorkedDate ,
                 MIN(sick.prevWorkedDate) AS prevWorkedDate ,
                 SUM(sick.empTotalWorkedHrs) AS empTotalWorkedHrs ,
                 MAX(tmp.currentWorkDays) AS currentWorkDays ,
                 MAX(sick.currentSickTimeTaken) AS currentSickTimeTaken ,
                 MAX(sick.prevHours) AS prevHours
        INTO     #tmp_aagrt
        FROM     #tmp_sick_details sick
                 JOIN #tmp_variables tmp ON tmp.eorEmployeeId = sick.eorEmployeeId
                                            AND tmp.Rule_Id = sick.Rule_Id
                                            AND tmp.clientId = sick.clientId
        GROUP BY sick.eorEmployeeId ,
                 sick.clientId ,
                 sick.Rule_Id ,
                 sick.workState ,
                 sick.city;

        SELECT aggr.employeeaccrualid ,
               aggr.eorEmployeeId ,
               aggr.clientId ,
               aggr.Rule_Id ,
               aggr.workState ,
               aggr.City ,
                     CASE
                       WHEN (sickRule.is_carry_on_rehire = 1
                             AND DATEDIFF(DAY, aggr.prevworkeddate, aggr.lastworkeddate) > sickRule.rehired_days) THEN
                         CAST(aggr.emptotalworkedhrs AS DECIMAL(10, 2))
                       ELSE
                         aggr.totalworkedhours
                     END AS totalworkedhours,
               CONVERT(
                          DECIMAL(18, 6) ,
                          CASE 
						  WHEN sickRule.front_load_hours > 0 THEN
                         sickRule.front_load_hours
						  
						  WHEN maxreachedemp.Total_Sick_Time_Availble
                                    + IIF(
                                          maxreachedemp.prev_year_sick_time_available < 0 ,
                                          0 ,
                                          maxreachedemp.prev_year_sick_time_available) >= maxreachedemp.Max_Accrual_Per_Year THEN
                                   0
                               ELSE
                                   CASE /*WHEN ( rle.Is_Carry_On_Rehire = 1
                                      AND DATEDIFF(
                                                     DAY ,
                                                     aggr.prevWorkedDate,
                                                     ISNULL(
                                                               rgp.first_start_date ,
                                                               lastWorkedDate
                                                           )
                                                 ) > rle.Rehired_Days
                                    ) THEN
                                   IIF(
                                       aggr.empTotalWorkedHrs >= Accrual_Min_Hours ,
                                       ( aggr.empTotalWorkedHrs
                                         / Accrual_Min_Hours
                                       ) * Accrual_Rate,
                                       0)*/
                                        WHEN aggr.prevyearsicktimeavailable >= aggr.max_accrual_per_year THEN
                                            0
                                        WHEN aggr.Calculated_Sick_Time
                                             + aggr.prevyearsicktimeavailable >= aggr.max_accrual_per_year THEN
                                            /*aggr.max_accrual_per_year*/
                                            IIF(
                                                aggr.max_accrual_per_year > aggr.prevyearsicktimeavailable ,
                                                IIF(
                                                    aggr.prevyearsicktimeavailable < 0 ,
                                                    aggr.max_accrual_per_year,
                                                    aggr.max_accrual_per_year
                                                    - aggr.prevyearsicktimeavailable),
                                                0)
                                        ELSE aggr.Calculated_Sick_Time
                                   END
                          END
                      ) AS totalsicktimeavailable ,
               CASE WHEN (   sickRule.Is_Carry_On_Rehire = 1
                             AND DATEDIFF(
                                             DAY ,
                                             aggr.prevWorkedDate,
                                             ISNULL(
                                                       rgp.first_start_date ,
                                                       aggr.lastWorkedDate
                                                   )
                                         ) > sickRule.Rehired_Days
                         ) THEN aggr.currentWorkDays
                    ELSE aggr.employeeWorkDays
               END AS employeeworkdays ,
               aggr.lastWorkedDate ,
               aggr.lastPaidDate ,
               CONVERT(
                          DECIMAL(18, 6) ,
                          CASE WHEN ( sickRule.Is_Carry_On_Rehire = 1
                                      AND DATEDIFF(
                                                     DAY ,
                                                     aggr.prevWorkedDate,
                                                     ISNULL(
                                                               rgp.first_start_date ,
                                                               aggr.lastWorkedDate
                                                           )
                                                 ) > sickRule.Rehired_Days
                                    ) THEN currentSickTimeTaken
                               ELSE totalSickTimeTaken
                          END
                      ) AS totalsicktimetaken ,
               sickRule.Max_Accrual_Per_Year ,
               currentTotal ,
               CONVERT(
                          DECIMAL(18, 6) ,
                          CASE WHEN ( sickRule.Is_Carry_On_Rehire = 1
                                      AND DATEDIFF(
                                                     DAY ,
                                                     aggr.prevWorkedDate,
                                                     ISNULL(
                                                               rgp.first_start_date ,
                                                               aggr.lastWorkedDate
                                                           )
                                                 ) > sickRule.Rehired_Days
                                    ) THEN 0
                               ELSE aggr.prevyearsicktimeavailable
                          END
                      ) AS prevyearsicktimeavailable ,
               CASE WHEN (   (   aggr.totalWorkedHours + aggr.prevHours < sickRule.Employee_Min_Work_Hours -- min work hours
                                 OR aggr.employeeWorkDays < sickRule.Employee_Min_Work_Days -- min work Days
                                 OR DATEDIFF(DAY, aggr.firstWorkedDate, GETDATE()) < sickRule.Wait_Period_Days --Wait period
                             )
                             AND aggr.prevIs_Eligible = 0
=======
  BEGIN
      DECLARE @V_Row_Count INT = 0;
      DECLARE @V_Week_number INT = 0;

      IF OBJECT_ID('tempdb..#tmp_int_data') IS NOT NULL
        TRUNCATE TABLE #tmp_int_data;

      -- Get Employee Weekly Work Details
      SELECT *,
             ROW_NUMBER()
               OVER (
                 ORDER BY a.eoremployeeid, a.clientid ) AS rowNumber
      INTO   #tmp_int_data
      FROM   (SELECT    DISTINCT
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
                        COALESCE(t4.max_accrual_per_year, t3.max_accrual_per_year, 0) AS max_accrual_per_year,
                        t1.processed_week_number AS Processed_Week_Number,
                        t1.employee_work_days AS currentWorkDays
              FROM      CapsPay.Sick_Time_Accrual_Caps_Weekly_Data t1
              LEFT JOIN CapsPay.Client_Sick_Time_Accrual_Rule t3 ON t1.client_id = t3.client_id
                                                                    AND t3.is_deleted = 0
                                                                    AND t3.is_active = 1
              LEFT JOIN CapsPay.Client_Employee_Sick_Time_Accrual t4 ON t4.client_id = t1.client_id
                                                                        AND t4.eor_employee_id = t1.eor_employee_id
                                                                        AND t4.is_deleted = 0
              LEFT JOIN CapsPay.Sick_Time_Accrual_Processed_Data t2 ON t1.client_id = t2.client_id
                                                                       AND t2.is_deleted = 0
                                                                       AND t1.eor_employee_id = t2.eor_employee_id
                                                                       AND t1.work_state = t2.work_state
                                                                       AND COALESCE(t1.city, '') = COALESCE(t2.city, '')
                                                                       AND t2.last_worked_date <= t1.last_worked_date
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
                                                         FROM   #tmpyear)) AS a;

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
             MAX(employeeworkdays) AS employeeWorkDays,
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
             t1.max_accrual_per_year,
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

      IF OBJECT_ID('tempdb..#tmp_sick_time_details') IS NOT NULL
        DROP TABLE #tmp_sick_time_details;

      SELECT    /*CONVERT(DECIMAL(18,6),empDetail.totalWorkedHours) +*/ CONVERT(DECIMAL(18, 6), empDetail.workedhours) AS workedhours,
                                                                        CONVERT(DECIMAL(18, 6), empDetail.partialhours) AS partialHours,
                                                                        ISNULL(clsick.accrual_rate, sick.accrual_rate) AS accrual_rate,
                                                                        ISNULL(clsick.accrual_min_hours, sick.accrual_min_hours) AS accrual_min_hours,
                                                                        CONVERT(DECIMAL(18, 6), empDetail.totalsicktimeavailable) AS totalSickTimeAvailable,
                                                                        CONVERT(DECIMAL(18, 6), empDetail.prevyearsicktimeavailable) AS prevYearSickTimeAvailable,
                                                                        COALESCE(empSick.max_accrual_per_year, clsick.max_accrual_per_year, sick.max_accrual_per_year) AS max_accrual_per_year,
                                                                        --  sick.Max_Accrual_Per_Year ,
                                                                        sick.rule_id,
                                                                        empDetail.eoremployeeid,
                                                                        empDetail.clientid,
                                                                        empDetail.workstate,
                                                                        sick.city,
                                                                        CONVERT(DECIMAL(18, 6), empDetail.emptotalworkedhrs) AS empTotalWorkedHrs,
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
                                                          AND sick.is_deleted = 0
                                                          AND sick.is_active = 1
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
                AND sick.effective_date <= GETDATE();

      SELECT /*CASE WHEN CONVERT(DECIMAL(18, 6), SUM(t1.workedhours)) >= CONVERT(
                                                                                                                          DECIMAL(18, 6) ,
                                                                                                                          MAX(t1.Accrual_Min_Hours)
                                                                                                                      ) THEN
                                                ( CONVERT(DECIMAL(18, 6), SUM(t1.workedhours))
                                                  / CONVERT(DECIMAL(18, 6), MAX(t1.Accrual_Min_Hours))
                                                )
                                                * CONVERT(DECIMAL(18, 6), MAX(t1.Accrual_Rate))
                                                          ELSE 0
                                                     END AS Calculated_Sick_Time ,*/ (CONVERT(DECIMAL(18, 6), SUM(t1.workedhours)) / CONVERT(DECIMAL(18, 6), MAX(t1.accrual_min_hours))) * CONVERT(
                                                                           DECIMAL(18, 6), MAX(t1.accrual_rate)) AS Calculated_Sick_Time,
                                                                               CONVERT(DECIMAL(18, 6), MAX(t1.totalsicktimeavailable))
                                                                               + CONVERT(DECIMAL(18, 6), MAX(t1.prevyearsicktimeavailable)) AS Current_Total,
                                                                               IIF(t1.max_accrual_per_year > 0, t1.max_accrual_per_year, t1.max_accrual_per_year) AS max_accrual_per_year,
                                                                               t1.rule_id,
                                                                               t1.eoremployeeid,
                                                                               CONVERT(DECIMAL(18, 6), SUM(t1.workedhours)) AS workedhours,
                                                                               t1.clientid,
                                                                               t1.workstate,
                                                                               t1.city,
                                                                               CONVERT(DECIMAL(18, 6), SUM(t1.emptotalworkedhrs)) AS empTotalWorkedHrs,
                                                                               MAX(t1.currentworkdays) AS currentWorkDays
      INTO   #tmp_variables
      FROM   #tmp_sick_time_details t1
      GROUP  BY
        t1.eoremployeeid,
        t1.clientid,
        IIF(t1.max_accrual_per_year > 0, t1.max_accrual_per_year, t1.max_accrual_per_year),
        t1.rule_id,
        t1.workstate,
        t1.city;

      SELECT    DISTINCT
                sick.rule_id,
                sick.city,
                CONVERT(DECIMAL(18, 6), empDetail.totalsicktimeavailable)
                + CONVERT(DECIMAL(18, 6), empDetail.prevyearsicktimeavailable) AS currentTotal,--Check for maximum accruals per year
                (CONVERT(DECIMAL(18, 6), empDetail.totalsicktimetaken)
                 + CONVERT(DECIMAL(18, 6), empDetail.sicktimeappliedhours)) AS totalSickTimeTaken,
                CONVERT(DECIMAL(18, 6), empDetail.workedhours) AS workedHours,
                empDetail.eoremployeeid,
                pData.employee_accrual_id AS employeeaccrualid,
                empDetail.lastworkeddate,
                empDetail.lastpaiddate,
                empDetail.employeeworkdays,
                empDetail.workstate,
                ISNULL(pData.last_worked_date, empDetail.lastworkeddate) AS prevWorkedDate,
                CONVERT(INT, pData.is_eligible) AS prevIs_Eligible,
                CONVERT(DECIMAL(18, 6), empDetail.prevyearsicktimeavailable) AS prevYearSickTimeAvailable,
                empDetail.clientid,
                empDetail.firstworkeddate AS firstWorkedDate,
                CONVERT(DECIMAL(18, 6), empDetail.emptotalworkedhrs) AS empTotalWorkedHrs,
                CONVERT(DECIMAL(18, 6), empDetail.totalworkedhours) AS prevHours,
                CONVERT(DECIMAL(18, 6), empDetail.sicktimeappliedhours) AS currentSickTimeTaken
      INTO      #tmp_sick_details
      FROM      CapsPay.Sick_Time_Accrual_Rule sick
      JOIN      #tmp_emp_weekly_work_details empDetail ON empDetail.workstate = sick.state
                                                          AND sick.is_deleted = 0
                                                          AND sick.is_active = 1
      LEFT JOIN CapsPay.Sick_Time_Accrual_Processed_Data pData ON pData.rule_id = sick.rule_id
                                                                  AND empDetail.eoremployeeid = pData.eor_employee_id
                                                                  AND empDetail.clientid = pData.client_id
                                                                  AND pData.is_deleted = 0
      WHERE     (empDetail.workstate = sick.state
                 AND (empDetail.city = sick.city))
                AND sick.is_deleted = 0
                AND sick.is_active = 1
                AND sick.effective_date <= GETDATE();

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
             MAX(ISNULL(sick.previs_eligible, 0)) AS prevIs_Eligible,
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
        sick.city;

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
                     aggr.totalworkedhours
                 END AS totalworkedhours,
                 CONVERT(DECIMAL(18, 6), CASE
                                           WHEN sickRule.front_load_hours > 0 THEN
                                             sickRule.front_load_hours
                                           WHEN maxreachedemp.total_sick_time_availble
                                                + IIF( maxreachedemp.prev_year_sick_time_available < 0, 0, maxreachedemp.prev_year_sick_time_available) >= maxreachedemp.max_accrual_per_year THEN
                                             0
                                           ELSE
                                             CASE /*WHEN ( rle.Is_Carry_On_Rehire = 1
                                                                                                                                                                                         AND DATEDIFF(
                                                                                                                                                                                                        DAY ,
                                                                                                                                                                                                        aggr.prevWorkedDate,
                                                                                                                                                                                                        ISNULL(
                                                                                                                                                                                                                  rgp.first_start_date ,
                                                                                                                                                                                                                  lastWorkedDate
                                                                                                                                                                                                              )
                                                                                                                                                                                                    ) > rle.Rehired_Days
                                                                                                                                                                                       ) THEN
                                                                                                                                                                                      IIF(
                                                                                                                                                                                          aggr.empTotalWorkedHrs >= Accrual_Min_Hours ,
                                                                                                                                                                                          ( aggr.empTotalWorkedHrs
                                                                                                                                                                                            / Accrual_Min_Hours
                                                                                                                                                                                          ) * Accrual_Rate,
                                                                                                                                                                                          0)*/
                                               WHEN aggr.prevyearsicktimeavailable >= aggr.max_accrual_per_year THEN
                                                 0
                                               WHEN aggr.calculated_sick_time
                                                    + aggr.prevyearsicktimeavailable >= aggr.max_accrual_per_year THEN
                                                 /*aggr.max_accrual_per_year*/
                                                 IIF(aggr.max_accrual_per_year > aggr.prevyearsicktimeavailable, IIF(aggr.prevyearsicktimeavailable < 0, aggr.max_accrual_per_year,
                                                                                                                 aggr.max_accrual_per_year - aggr.prevyearsicktimeavailable),
                                                 0)
                                               ELSE
                                                 aggr.calculated_sick_time
                                             END
                                         END) AS totalsicktimeavailable,
                 CASE
                   WHEN (sickRule.is_carry_on_rehire = 1
                         AND DATEDIFF(DAY, aggr.prevworkeddate, ISNULL(rgp.first_start_date, aggr.lastworkeddate)) > sickRule.rehired_days) THEN
                     aggr.currentworkdays
                   ELSE
                     aggr.employeeworkdays
                 END AS employeeworkdays,
                 aggr.lastworkeddate,
                 aggr.lastpaiddate,
                 CONVERT(DECIMAL(18, 6), CASE
                                           WHEN (sickRule.is_carry_on_rehire = 1
                                                 AND DATEDIFF(DAY, aggr.prevworkeddate, ISNULL(rgp.first_start_date, aggr.lastworkeddate)) > sickRule.rehired_days) THEN
                                             currentsicktimetaken
                                           ELSE
                                             totalsicktimetaken
                                         END) AS totalsicktimetaken,
                 sickRule.max_accrual_per_year,
                 currenttotal,
                 CONVERT(DECIMAL(18, 6), CASE
                                           WHEN (sickRule.is_carry_on_rehire = 1
                                                 AND DATEDIFF(DAY, aggr.prevworkeddate, ISNULL(rgp.first_start_date, aggr.lastworkeddate)) > sickRule.rehired_days) THEN
                                             0
                                           ELSE
                                             aggr.prevyearsicktimeavailable
                                         END) AS prevyearsicktimeavailable,
                 CASE
                   WHEN ((aggr.totalworkedhours + aggr.prevhours < sickRule.employee_min_work_hours -- min work hours
                           OR aggr.employeeworkdays < sickRule.employee_min_work_days -- min work Days
                           OR DATEDIFF(DAY, aggr.firstworkeddate, GETDATE()) < sickRule.wait_period_days--Wait period
>>>>>>> dc552251da... re #3711 changes For Client Sick time Rule
                         )
<<<<<<< HEAD
                         OR (   ( sickRule.Is_Carry_On_Rehire = 1 )
                                AND DATEDIFF(
                                                DAY ,
                                                aggr.lastWorkedDate,
                                                GETDATE()
                                            ) > sickRule.Rehired_Days
                                AND aggr.prevIs_Eligible = 1
                            ) THEN -- Rehire days

                        0
                    ELSE 1
               END AS isEligible ,
               0 AS partialHours ,
               CASE WHEN (   sickRule.Is_Carry_On_Rehire = 1
                             AND DATEDIFF(
                                             DAY ,
                                             aggr.prevWorkedDate,
                                             ISNULL(
                                                       rgp.first_start_date ,
                                                       aggr.lastWorkedDate
                                                   )
                                         ) > sickRule.Rehired_Days
                         ) THEN 1
                    ELSE 0
               END AS isRehire
        INTO   #tmp_final_data
        FROM   #tmp_aagrt aggr
               JOIN CapsPay.Sick_Time_Accrual_Rule rle ON rle.Rule_Id = aggr.Rule_Id
                                                          AND rle.Is_Deleted = 0 AND rle.Is_Deleted=0 AND rle.Is_Active=1
               LEFT JOIN #tmp_for_rehiregapcheck rgp ON aggr.eorEmployeeId = rgp.Eor_Employee_Id
                                                        AND rgp.Client_Id = aggr.clientId
														AND aggr.Rule_Id=rgp.Rule_Id
          INNER JOIN #tmp_sick_time_details sickRule ON sickRule.clientid = aggr.clientid
                                                        AND sickRule.eoremployeeid = aggr.eoremployeeid
                                                        AND sickRule.workstate = aggr.workstate
                                                        AND sickRule.city = aggr.city
               LEFT JOIN (   SELECT DISTINCT sp.Client_Id ,
                                    sp.Eor_Employee_Id ,
                                    sp.rule_id ,
                                    sp.Total_Sick_Time_Availble ,
                                    sp.Total_Sick_Time_Taken ,
                                    sp.prev_year_sick_time_available ,
                                    sr.Max_Accrual_Per_Year
                             FROM   CapsPay.Sick_Time_Accrual_Processed_History_Data sp
                                    JOIN (   SELECT   sph.Client_Id ,
                                                      sph.Eor_Employee_Id ,
                                                      sph.rule_id ,
                                                      MAX(sph.Processeed_History_Id) AS Processeed_History_Id
                                             FROM     CapsPay.Sick_Time_Accrual_Processed_History_Data sph
                                             WHERE    YEAR(sph.Last_Worked_Date) = (   SELECT CASE WHEN iteration = 1
                                                                                                        AND prev_data = 1 THEN
                                                                                                       preyear
                                                                                                   ELSE
                                                                                                       curyear
                                                                                              END
                                                                                       FROM   #tmpyear
                                                                                   )
                                             GROUP BY sph.Client_Id ,
                                                      sph.Eor_Employee_Id ,
                                                      sph.rule_id
                                         ) AS a ON a.Processeed_History_Id = sp.Processeed_History_Id
                                    JOIN CapsPay.Sick_Time_Accrual_Rule sr ON sr.Rule_Id = sp.rule_id AND sr.Is_Deleted=0 AND sr.Is_Active=1
                         ) AS maxreachedemp ON maxreachedemp.Client_Id = aggr.clientId
                                               AND maxreachedemp.Eor_Employee_Id = aggr.eorEmployeeId
                                               AND maxreachedemp.rule_id = aggr.Rule_Id;

        -- Update Existing Processed Data
        UPDATE procData
        SET    Total_Worked_Hours = IIF(calcData.isRehire = 1 ,
                                        calcData.totalworkedhours,
                                        procData.Total_Worked_Hours
                                        + calcData.totalworkedhours) ,
               Total_Sick_Time_Availble = IIF(calcData.isRehire=0, procData.Total_Sick_Time_Availble+calcData.totalsicktimeavailable,calcData.totalsicktimeavailable) ,
               Total_Sick_Time_Taken = IIF(calcData.isRehire=0, procData.Total_Sick_Time_Taken+calcData.totalsicktimetaken ,calcData.totalsicktimetaken),
               Last_Worked_Date = calcData.lastWorkedDate ,
               Last_Paid_Date = calcData.lastPaidDate ,
               Num_Worked_Days = calcData.employeeworkdays ,
               Last_Run_Date = GETDATE() ,
               Is_Eligible = calcData.isEligible ,
               --partial_hours = calcData.partialHours ,
               partial_hours = 0 ,
               rule_id = calcData.rule_id ,
               processed_week_number = @V_Week_number ,
               tmp_id = 1
        FROM   CapsPay.Sick_Time_Accrual_Processed_Data procData
               JOIN #tmp_final_data calcData ON procData.Employee_Accrual_Id = calcData.employeeaccrualid
                                                AND calcData.employeeaccrualid IS NOT NULL
        WHERE  procData.is_deleted = 0
               AND YEAR(calcData.lastWorkedDate) = (   SELECT CASE WHEN iteration = 1
                                                                        AND prev_data = 1 THEN
                                                                       preyear
                                                                   ELSE
                                                                       curyear
                                                              END
                                                       FROM   #tmpyear
                                                   )
               AND NOT EXISTS (   SELECT 1
                                  FROM   #tmpyear
                                  WHERE  iteration = 1
                                         AND prev_data = 1
                              );
        SET @V_Row_Count = @V_Row_Count + @@ROWCOUNT;

        UPDATE procData
        SET    Last_Worked_Date = calcData.lastWorkedDate ,
               Last_Paid_Date = calcData.lastPaidDate ,
               Last_Run_Date = GETDATE() ,
               procData.prev_year_sick_time_available = ( procData.prev_year_sick_time_available
                                                          + calcData.totalsicktimeavailable
                                                        )
                                                        - calcData.totalsicktimetaken ,
                          /*+ ISNULL(
                                                                             (( calcData.partialHours
                                                                                * CONVERT(
                                                                                             DECIMAL(18, 6) ,
                                                                                             sr.Accrual_Rate
                                                                                         )
                                                                              )
                                                                              / CONVERT(
                                                                                           DECIMAL(18, 6) ,
                                                                                           sr.Accrual_Min_Hours
                                                                                       )
                                                                             ) ,
                                                                             0
                                                                         )*/
               tmp_id = 1 /*,
               procData.partial_hours = 0*/
        FROM   CapsPay.Sick_Time_Accrual_Processed_Data procData
               JOIN #tmp_final_data calcData ON procData.Employee_Accrual_Id = calcData.employeeaccrualid
                                                AND calcData.employeeaccrualid IS NOT NULL
               LEFT JOIN CapsPay.Sick_Time_Accrual_Rule sr ON sr.Rule_Id = calcData.rule_id AND sr.Is_Deleted=0 AND sr.Is_Active=1
        WHERE  procData.is_deleted = 0
               AND YEAR(calcData.lastWorkedDate) = (   SELECT CASE WHEN iteration = 1
                                                                        AND prev_data = 1 THEN
                                                                       preyear
                                                                   ELSE
                                                                       curyear
                                                              END
                                                       FROM   #tmpyear
                                                   )
               AND EXISTS (   SELECT 1
                              FROM   #tmpyear
                              WHERE  iteration = 1
                                     AND prev_data = 1
                          );

        SET @V_Row_Count = @V_Row_Count + @@ROWCOUNT;

        -- Load new Processed data
        INSERT INTO CapsPay.Sick_Time_Accrual_Processed_Data (   Client_Id ,
                                                                 Eor_Employee_Id ,
                                                                 Work_State ,
                                                                 City ,
                                                                 Total_Worked_Hours ,
                                                                 Total_Sick_Time_Availble ,
                                                                 Total_Sick_Time_Taken ,
                                                                 Last_Worked_Date ,
                                                                 Last_Paid_Date ,
                                                                 Rehire_Date ,
                                                                 Last_Run_Date ,
                                                                 Num_Worked_Days ,
                                                                 Is_Eligible ,
                                                                 prev_year_sick_time_available ,
                                                                 partial_hours ,
                                                                 rule_id ,
                                                                 processed_week_number ,
                                                                 tmp_id
                                                             )
                    SELECT sickRule.clientId ,
                           sickRule.eorEmployeeId ,
                           sickRule.workState ,
                           sickRule.City ,
                           CASE WHEN EXISTS (   SELECT 1
                                                FROM   #tmpyear
                                                WHERE  iteration = 1
                                                       AND prev_data = 1
                                            ) THEN 0
                                ELSE totalworkedhours
                           END AS totalworkedhours ,
                           CASE WHEN EXISTS (   SELECT 1
                                                FROM   #tmpyear
                                                WHERE  iteration = 1
                                                       AND prev_data = 1
                                            ) THEN 0
                                ELSE totalsicktimeavailable
                           END AS totalsicktimeavailable ,
                           CASE WHEN EXISTS (   SELECT 1
                                                FROM   #tmpyear
                                                WHERE  iteration = 1
                                                       AND prev_data = 1
                                            ) THEN 0
                                ELSE totalsicktimetaken
                           END AS totalsicktimetaken ,
                           sickRule.lastWorkedDate ,
                           sickRule.lastPaidDate ,
                           NULL ,
                           GETDATE() ,
                           employeeworkdays ,
                           isEligible ,
                           CASE WHEN EXISTS (   SELECT 1
                                                FROM   #tmpyear
                                                WHERE  iteration = 1
                                                       AND prev_data = 1
                                            ) THEN
                                    ISNULL(prevyearsicktimeavailable, 0)
                                    + ISNULL(totalsicktimeavailable, 0)
                                    + ISNULL(
                                                (( sickRule.partialHours
                                                   * sr.Accrual_Rate
                                                 )
                                                 / sr.Accrual_Min_Hours
                                                ) ,
                                                0
                                            )
                                ELSE prevyearsicktimeavailable
                           END AS prevyearsicktimeavailable ,
                           /*CASE WHEN EXISTS (   SELECT 1
                                                FROM   #tmpyear
                                                WHERE  iteration = 1
                                                       AND prev_data = 1
                                            ) THEN 0
                                ELSE partialHours
                           END ,*/
                           0 AS partialHours ,
                           sickRule.Rule_Id ,
                           @V_Week_number ,
=======
  BEGIN
      DECLARE @V_Row_Count INT = 0;
      DECLARE @V_Week_number INT = 0;

      IF OBJECT_ID('tempdb..#tmp_int_data') IS NOT NULL
        TRUNCATE TABLE #tmp_int_data;

      -- Get Employee Weekly Work Details
      SELECT *,
             ROW_NUMBER()
               OVER (
                 ORDER BY a.eoremployeeid, a.clientid ) AS rowNumber
      INTO   #tmp_int_data
      FROM   (SELECT    DISTINCT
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
                        COALESCE(t4.max_accrual_per_year, t3.max_accrual_per_year, 0) AS max_accrual_per_year,
                        t1.processed_week_number AS Processed_Week_Number,
                        t1.employee_work_days AS currentWorkDays
              FROM      CapsPay.Sick_Time_Accrual_Caps_Weekly_Data t1
              LEFT JOIN CapsPay.Client_Sick_Time_Accrual_Rule t3 ON t1.client_id = t3.client_id
                                                                    AND t3.is_deleted = 0
                                                                    AND t3.is_active = 1
              LEFT JOIN CapsPay.Client_Employee_Sick_Time_Accrual t4 ON t4.client_id = t1.client_id
                                                                        AND t4.eor_employee_id = t1.eor_employee_id
                                                                        AND t4.is_deleted = 0
              LEFT JOIN CapsPay.Sick_Time_Accrual_Processed_Data t2 ON t1.client_id = t2.client_id
                                                                       AND t2.is_deleted = 0
                                                                       AND t1.eor_employee_id = t2.eor_employee_id
                                                                       AND t1.work_state = t2.work_state
                                                                       AND COALESCE(t1.city, '') = COALESCE(t2.city, '')
                                                                       AND t2.last_worked_date <= t1.last_worked_date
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
                                                         FROM   #tmpyear)) AS a;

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
             MAX(employeeworkdays) AS employeeWorkDays,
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
             t1.max_accrual_per_year,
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

      IF OBJECT_ID('tempdb..#tmp_sick_time_details') IS NOT NULL
        DROP TABLE #tmp_sick_time_details;

      SELECT    /*CONVERT(DECIMAL(18,6),empDetail.totalWorkedHours) +*/ CONVERT(DECIMAL(18, 6), empDetail.workedhours) AS workedhours,
                                                                        CONVERT(DECIMAL(18, 6), empDetail.partialhours) AS partialHours,
                                                                        ISNULL(clsick.accrual_rate, sick.accrual_rate) AS accrual_rate,
                                                                        ISNULL(clsick.accrual_min_hours, sick.accrual_min_hours) AS accrual_min_hours,
                                                                        CONVERT(DECIMAL(18, 6), empDetail.totalsicktimeavailable) AS totalSickTimeAvailable,
                                                                        CONVERT(DECIMAL(18, 6), empDetail.prevyearsicktimeavailable) AS prevYearSickTimeAvailable,
                                                                        COALESCE(empSick.max_accrual_per_year, clsick.max_accrual_per_year, sick.max_accrual_per_year) AS max_accrual_per_year,
                                                                        --  sick.Max_Accrual_Per_Year ,
                                                                        sick.rule_id,
                                                                        empDetail.eoremployeeid,
                                                                        empDetail.clientid,
                                                                        empDetail.workstate,
                                                                        sick.city,
                                                                        CONVERT(DECIMAL(18, 6), empDetail.emptotalworkedhrs) AS empTotalWorkedHrs,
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
                                                          AND sick.is_deleted = 0
                                                          AND sick.is_active = 1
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
                AND sick.effective_date <= GETDATE();

      SELECT /*CASE WHEN CONVERT(DECIMAL(18, 6), SUM(t1.workedhours)) >= CONVERT(
                                                                                                                          DECIMAL(18, 6) ,
                                                                                                                          MAX(t1.Accrual_Min_Hours)
                                                                                                                      ) THEN
                                                ( CONVERT(DECIMAL(18, 6), SUM(t1.workedhours))
                                                  / CONVERT(DECIMAL(18, 6), MAX(t1.Accrual_Min_Hours))
                                                )
                                                * CONVERT(DECIMAL(18, 6), MAX(t1.Accrual_Rate))
                                                          ELSE 0
                                                     END AS Calculated_Sick_Time ,*/ (CONVERT(DECIMAL(18, 6), SUM(t1.workedhours)) / CONVERT(DECIMAL(18, 6), MAX(t1.accrual_min_hours))) * CONVERT(
                                                                           DECIMAL(18, 6), MAX(t1.accrual_rate)) AS Calculated_Sick_Time,
                                                                               CONVERT(DECIMAL(18, 6), MAX(t1.totalsicktimeavailable))
                                                                               + CONVERT(DECIMAL(18, 6), MAX(t1.prevyearsicktimeavailable)) AS Current_Total,
                                                                               IIF(t1.max_accrual_per_year > 0, t1.max_accrual_per_year, t1.max_accrual_per_year) AS max_accrual_per_year,
                                                                               t1.rule_id,
                                                                               t1.eoremployeeid,
                                                                               CONVERT(DECIMAL(18, 6), SUM(t1.workedhours)) AS workedhours,
                                                                               t1.clientid,
                                                                               t1.workstate,
                                                                               t1.city,
                                                                               CONVERT(DECIMAL(18, 6), SUM(t1.emptotalworkedhrs)) AS empTotalWorkedHrs,
                                                                               MAX(t1.currentworkdays) AS currentWorkDays
      INTO   #tmp_variables
      FROM   #tmp_sick_time_details t1
      GROUP  BY
        t1.eoremployeeid,
        t1.clientid,
        IIF(t1.max_accrual_per_year > 0, t1.max_accrual_per_year, t1.max_accrual_per_year),
        t1.rule_id,
        t1.workstate,
        t1.city;

      SELECT    DISTINCT
                sick.rule_id,
                sick.city,
                CONVERT(DECIMAL(18, 6), empDetail.totalsicktimeavailable)
                + CONVERT(DECIMAL(18, 6), empDetail.prevyearsicktimeavailable) AS currentTotal,--Check for maximum accruals per year
                (CONVERT(DECIMAL(18, 6), empDetail.totalsicktimetaken)
                 + CONVERT(DECIMAL(18, 6), empDetail.sicktimeappliedhours)) AS totalSickTimeTaken,
                CONVERT(DECIMAL(18, 6), empDetail.workedhours) AS workedHours,
                empDetail.eoremployeeid,
                pData.employee_accrual_id AS employeeaccrualid,
                empDetail.lastworkeddate,
                empDetail.lastpaiddate,
                empDetail.employeeworkdays,
                empDetail.workstate,
                ISNULL(pData.last_worked_date, empDetail.lastworkeddate) AS prevWorkedDate,
                CONVERT(INT, pData.is_eligible) AS prevIs_Eligible,
                CONVERT(DECIMAL(18, 6), empDetail.prevyearsicktimeavailable) AS prevYearSickTimeAvailable,
                empDetail.clientid,
                empDetail.firstworkeddate AS firstWorkedDate,
                CONVERT(DECIMAL(18, 6), empDetail.emptotalworkedhrs) AS empTotalWorkedHrs,
                CONVERT(DECIMAL(18, 6), empDetail.totalworkedhours) AS prevHours,
                CONVERT(DECIMAL(18, 6), empDetail.sicktimeappliedhours) AS currentSickTimeTaken
      INTO      #tmp_sick_details
      FROM      CapsPay.Sick_Time_Accrual_Rule sick
      JOIN      #tmp_emp_weekly_work_details empDetail ON empDetail.workstate = sick.state
                                                          AND sick.is_deleted = 0
                                                          AND sick.is_active = 1
      LEFT JOIN CapsPay.Sick_Time_Accrual_Processed_Data pData ON pData.rule_id = sick.rule_id
                                                                  AND empDetail.eoremployeeid = pData.eor_employee_id
                                                                  AND empDetail.clientid = pData.client_id
                                                                  AND pData.is_deleted = 0
      WHERE     (empDetail.workstate = sick.state
                 AND (empDetail.city = sick.city))
                AND sick.is_deleted = 0
                AND sick.is_active = 1
                AND sick.effective_date <= GETDATE();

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
             MAX(ISNULL(sick.previs_eligible, 0)) AS prevIs_Eligible,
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
        sick.city;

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
                     aggr.totalworkedhours
                 END AS totalworkedhours,
                 CONVERT(DECIMAL(18, 6), CASE
                                           WHEN sickRule.front_load_hours > 0 THEN
                                             sickRule.front_load_hours
                                           WHEN maxreachedemp.total_sick_time_availble
                                                + IIF( maxreachedemp.prev_year_sick_time_available < 0, 0, maxreachedemp.prev_year_sick_time_available) >= maxreachedemp.max_accrual_per_year THEN
                                             0
                                           ELSE
                                             CASE /*WHEN ( rle.Is_Carry_On_Rehire = 1
                                                                                                                                                                                         AND DATEDIFF(
                                                                                                                                                                                                        DAY ,
                                                                                                                                                                                                        aggr.prevWorkedDate,
                                                                                                                                                                                                        ISNULL(
                                                                                                                                                                                                                  rgp.first_start_date ,
                                                                                                                                                                                                                  lastWorkedDate
                                                                                                                                                                                                              )
                                                                                                                                                                                                    ) > rle.Rehired_Days
                                                                                                                                                                                       ) THEN
                                                                                                                                                                                      IIF(
                                                                                                                                                                                          aggr.empTotalWorkedHrs >= Accrual_Min_Hours ,
                                                                                                                                                                                          ( aggr.empTotalWorkedHrs
                                                                                                                                                                                            / Accrual_Min_Hours
                                                                                                                                                                                          ) * Accrual_Rate,
                                                                                                                                                                                          0)*/
                                               WHEN aggr.prevyearsicktimeavailable >= aggr.max_accrual_per_year THEN
                                                 0
                                               WHEN aggr.calculated_sick_time
                                                    + aggr.prevyearsicktimeavailable >= aggr.max_accrual_per_year THEN
                                                 /*aggr.max_accrual_per_year*/
                                                 IIF(aggr.max_accrual_per_year > aggr.prevyearsicktimeavailable, IIF(aggr.prevyearsicktimeavailable < 0, aggr.max_accrual_per_year,
                                                                                                                 aggr.max_accrual_per_year - aggr.prevyearsicktimeavailable),
                                                 0)
                                               ELSE
                                                 aggr.calculated_sick_time
                                             END
                                         END) AS totalsicktimeavailable,
                 CASE
                   WHEN (sickRule.is_carry_on_rehire = 1
                         AND DATEDIFF(DAY, aggr.prevworkeddate, ISNULL(rgp.first_start_date, aggr.lastworkeddate)) > sickRule.rehired_days) THEN
                     aggr.currentworkdays
                   ELSE
                     aggr.employeeworkdays
                 END AS employeeworkdays,
                 aggr.lastworkeddate,
                 aggr.lastpaiddate,
                 CONVERT(DECIMAL(18, 6), CASE
                                           WHEN (sickRule.is_carry_on_rehire = 1
                                                 AND DATEDIFF(DAY, aggr.prevworkeddate, ISNULL(rgp.first_start_date, aggr.lastworkeddate)) > sickRule.rehired_days) THEN
                                             currentsicktimetaken
                                           ELSE
                                             totalsicktimetaken
                                         END) AS totalsicktimetaken,
                 sickRule.max_accrual_per_year,
                 currenttotal,
                 CONVERT(DECIMAL(18, 6), CASE
                                           WHEN (sickRule.is_carry_on_rehire = 1
                                                 AND DATEDIFF(DAY, aggr.prevworkeddate, ISNULL(rgp.first_start_date, aggr.lastworkeddate)) > sickRule.rehired_days) THEN
                                             0
                                           ELSE
                                             aggr.prevyearsicktimeavailable
                                         END) AS prevyearsicktimeavailable,
                 CASE
                   WHEN ((aggr.totalworkedhours + aggr.prevhours < sickRule.employee_min_work_hours -- min work hours
                           OR aggr.employeeworkdays < sickRule.employee_min_work_days -- min work Days
                           OR DATEDIFF(DAY, aggr.firstworkeddate, GETDATE()) < sickRule.wait_period_days--Wait period
                         )
                         AND aggr.previs_eligible = 0)
                         OR ((sickRule.is_carry_on_rehire = 1)
                             AND DATEDIFF(DAY, aggr.lastworkeddate, GETDATE()) > sickRule.rehired_days
                             AND aggr.previs_eligible = 1) THEN -- Rehire days
                     0
                   ELSE
                     1
                 END AS isEligible,
                 0 AS partialHours,
                 CASE
                   WHEN (sickRule.is_carry_on_rehire = 1
                         AND DATEDIFF(DAY, aggr.prevworkeddate, ISNULL(rgp.first_start_date, aggr.lastworkeddate)) > sickRule.rehired_days) THEN
                     1
                   ELSE
                     0
                 END AS isRehire
      INTO       #tmp_final_data
      FROM       #tmp_aagrt aggr
      JOIN       CapsPay.Sick_Time_Accrual_Rule rle ON rle.rule_id = aggr.rule_id
                                                       AND rle.is_deleted = 0
                                                       AND rle.is_deleted = 0
                                                       AND rle.is_active = 1
      LEFT JOIN  #tmp_for_rehiregapcheck rgp ON aggr.eoremployeeid = rgp.eor_employee_id
                                                AND rgp.client_id = aggr.clientid
                                                AND aggr.rule_id = rgp.rule_id
      INNER JOIN #tmp_sick_time_details sickRule ON sickRule.clientid = aggr.clientid
                                                    AND sickRule.eoremployeeid = aggr.eoremployeeid
                                                    AND sickRule.workstate = aggr.workstate
                                                    AND sickRule.city = aggr.city
      LEFT JOIN  (SELECT DISTINCT
                         sp.client_id,
                         sp.eor_employee_id,
                         sp.rule_id,
                         sp.total_sick_time_availble,
                         sp.total_sick_time_taken,
                         sp.prev_year_sick_time_available,
                         sr.max_accrual_per_year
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
                  JOIN   CapsPay.Sick_Time_Accrual_Rule sr ON sr.rule_id = sp.rule_id
                                                              AND sr.is_deleted = 0
                                                              AND sr.is_active = 1) AS maxreachedemp ON maxreachedemp.client_id = aggr.clientid
                                                                                                        AND maxreachedemp.eor_employee_id = aggr.eoremployeeid
                                                                                                        AND maxreachedemp.rule_id = aggr.rule_id;

      -- Update Existing Processed Data
      UPDATE procData
      SET    Total_Worked_Hours = IIF(calcData.isrehire = 1, calcData.totalworkedhours, procData.total_worked_hours
                                                                                        + calcData.totalworkedhours),
             Total_Sick_Time_Availble = IIF(calcData.isrehire = 0, procData.total_sick_time_availble
                                                                   + calcData.totalsicktimeavailable, calcData.totalsicktimeavailable),
             Total_Sick_Time_Taken = IIF(calcData.isrehire = 0, procData.total_sick_time_taken
                                                                + calcData.totalsicktimetaken, calcData.totalsicktimetaken),
             Last_Worked_Date = calcData.lastworkeddate,
             Last_Paid_Date = calcData.lastpaiddate,
             Num_Worked_Days = calcData.employeeworkdays,
             Last_Run_Date = GETDATE(),
             Is_Eligible = calcData.iseligible,
             --partial_hours = calcData.partialHours ,
             partial_hours = 0,
             rule_id = calcData.rule_id,
             processed_week_number = @V_Week_number,
             tmp_id = 1
      FROM   CapsPay.Sick_Time_Accrual_Processed_Data procData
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

      SET @V_Row_Count = @V_Row_Count + @@ROWCOUNT;

      UPDATE procData
      SET    Last_Worked_Date = calcData.lastworkeddate,
             Last_Paid_Date = calcData.lastpaiddate,
             Last_Run_Date = GETDATE(),
             procData.prev_year_sick_time_available = (procData.prev_year_sick_time_available
                                                       + calcData.totalsicktimeavailable) - calcData.totalsicktimetaken,
             /*+ ISNULL(
                                                                (( calcData.partialHours
                                                                   * CONVERT(
                                                                                DECIMAL(18, 6) ,
                                                                                sr.Accrual_Rate
                                                                            )
                                                                 )
                                                                 / CONVERT(
                                                                              DECIMAL(18, 6) ,
                                                                              sr.Accrual_Min_Hours
                                                                          )
                                                                ) ,
                                                                0
                                                            )*/
             tmp_id = 1 /*,
                                                                                    procData.partial_hours = 0*/
      FROM   CapsPay.Sick_Time_Accrual_Processed_Data procData
             JOIN #tmp_final_data calcData ON procData.employee_accrual_id = calcData.employeeaccrualid
                                              AND calcData.employeeaccrualid IS NOT NULL
             LEFT JOIN CapsPay.Sick_Time_Accrual_Rule sr ON sr.rule_id = calcData.rule_id
                                                            AND sr.is_deleted = 0
                                                            AND sr.is_active = 1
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
                CASE
                  WHEN EXISTS (SELECT 1
                               FROM   #tmpyear
                               WHERE  iteration = 1
                                      AND prev_data = 1) THEN
                    0
                  ELSE
                    totalsicktimeavailable
                END AS totalsicktimeavailable,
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
                NULL,
                GETDATE(),
                employeeworkdays,
                iseligible,
                CASE
                  WHEN EXISTS (SELECT 1
                               FROM   #tmpyear
                               WHERE  iteration = 1
                                      AND prev_data = 1) THEN
                    ISNULL(prevyearsicktimeavailable, 0)
                    + ISNULL(totalsicktimeavailable, 0)
                    + ISNULL( (( sickRule.partialhours * sr.accrual_rate ) / sr.accrual_min_hours ), 0 )
                  ELSE
                    prevyearsicktimeavailable
                END AS prevyearsicktimeavailable,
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
      LEFT JOIN CapsPay.Sick_Time_Accrual_Rule sr ON sr.rule_id = sickRule.rule_id
                                                     AND sr.is_deleted = 0
                                                     AND sr.is_active = 1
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
      SELECT clientid,
             eoremployeeid,
             workstate,
             city,
             totalworkedhours AS totalworkedhours,
             totalsicktimeavailable AS totalsicktimeavailable,
             totalsicktimetaken AS totalsicktimetaken,
             lastworkeddate,
             lastpaiddate,
             NULL,
             GETDATE(),
             employeeworkdays,
             iseligible,
             ISNULL(prevyearsicktimeavailable, 0) AS prevyearsicktimeavailable,
             partialhours,
             rule_id,
             0,
             @V_Week_number
      FROM   #tmp_final_data sickRule
      WHERE  CASE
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
                   rehire_date,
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
>>>>>>> f806484955... re #3711 changes For Client Sick time Rule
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
||||||| parent of dc552251da... re #3711 changes For Client Sick time Rule
                         OR (   ( sickRule.Is_Carry_On_Rehire = 1 )
                                AND DATEDIFF(
                                                DAY ,
                                                aggr.lastWorkedDate,
                                                GETDATE()
                                            ) > sickRule.Rehired_Days
                                AND aggr.prevIs_Eligible = 1
                            ) THEN -- Rehire days

                        0
                    ELSE 1
               END AS isEligible ,
               0 AS partialHours ,
               CASE WHEN (   sickRule.Is_Carry_On_Rehire = 1
                             AND DATEDIFF(
                                             DAY ,
                                             aggr.prevWorkedDate,
                                             ISNULL(
                                                       rgp.first_start_date ,
                                                       aggr.lastWorkedDate
                                                   )
                                         ) > sickRule.Rehired_Days
                         ) THEN 1
                    ELSE 0
               END AS isRehire
        INTO   #tmp_final_data
        FROM   #tmp_aagrt aggr
               JOIN CapsPay.Sick_Time_Accrual_Rule rle ON rle.Rule_Id = aggr.Rule_Id
                                                          AND rle.Is_Deleted = 0 AND rle.Is_Deleted=0 AND rle.Is_Active=1
               LEFT JOIN #tmp_for_rehiregapcheck rgp ON aggr.eorEmployeeId = rgp.Eor_Employee_Id
                                                        AND rgp.Client_Id = aggr.clientId
														AND aggr.Rule_Id=rgp.Rule_Id
          INNER JOIN #tmp_sick_time_details sickRule ON sickRule.clientid = aggr.clientid
                                                        AND sickRule.eoremployeeid = aggr.eoremployeeid
                                                        AND sickRule.workstate = aggr.workstate
                                                        AND sickRule.city = aggr.city
               LEFT JOIN (   SELECT DISTINCT sp.Client_Id ,
                                    sp.Eor_Employee_Id ,
                                    sp.rule_id ,
                                    sp.Total_Sick_Time_Availble ,
                                    sp.Total_Sick_Time_Taken ,
                                    sp.prev_year_sick_time_available ,
                                    sr.Max_Accrual_Per_Year
                             FROM   CapsPay.Sick_Time_Accrual_Processed_History_Data sp
                                    JOIN (   SELECT   sph.Client_Id ,
                                                      sph.Eor_Employee_Id ,
                                                      sph.rule_id ,
                                                      MAX(sph.Processeed_History_Id) AS Processeed_History_Id
                                             FROM     CapsPay.Sick_Time_Accrual_Processed_History_Data sph
                                             WHERE    YEAR(sph.Last_Worked_Date) = (   SELECT CASE WHEN iteration = 1
                                                                                                        AND prev_data = 1 THEN
                                                                                                       preyear
                                                                                                   ELSE
                                                                                                       curyear
                                                                                              END
                                                                                       FROM   #tmpyear
                                                                                   )
                                             GROUP BY sph.Client_Id ,
                                                      sph.Eor_Employee_Id ,
                                                      sph.rule_id
                                         ) AS a ON a.Processeed_History_Id = sp.Processeed_History_Id
                                    JOIN CapsPay.Sick_Time_Accrual_Rule sr ON sr.Rule_Id = sp.rule_id AND sr.Is_Deleted=0 AND sr.Is_Active=1
                         ) AS maxreachedemp ON maxreachedemp.Client_Id = aggr.clientId
                                               AND maxreachedemp.Eor_Employee_Id = aggr.eorEmployeeId
                                               AND maxreachedemp.rule_id = aggr.Rule_Id;
||||||| parent of f219e39a9a... re #3714 Added Transaction 
      SELECT    /*CONVERT(DECIMAL(18,6),empDetail.totalWorkedHours) +*/ CONVERT(DECIMAL(18, 6), empDetail.workedhours) AS workedhours,
                                                                        CONVERT(DECIMAL(18, 6), empDetail.partialhours) AS partialHours,
                                                                        ISNULL(clsick.accrual_rate, sick.accrual_rate) AS accrual_rate,
                                                                        ISNULL(clsick.accrual_min_hours, sick.accrual_min_hours) AS accrual_min_hours,
                                                                        CONVERT(DECIMAL(18, 6), empDetail.totalsicktimeavailable) AS totalSickTimeAvailable,
                                                                        CONVERT(DECIMAL(18, 6), empDetail.prevyearsicktimeavailable) AS prevYearSickTimeAvailable,
                                                                        COALESCE(empSick.max_accrual_per_year, clsick.max_accrual_per_year, sick.max_accrual_per_year) AS max_accrual_per_year,
                                                                        --  sick.Max_Accrual_Per_Year ,
                                                                        sick.rule_id,
                                                                        empDetail.eoremployeeid,
                                                                        empDetail.clientid,
                                                                        empDetail.workstate,
                                                                        sick.city,
                                                                        CONVERT(DECIMAL(18, 6), empDetail.emptotalworkedhrs) AS empTotalWorkedHrs,
                                                                        empDetail.currentworkdays AS currentWorkDays,
                                                                        ISNULL(clsick.is_carry_on_rehire, sick.is_carry_on_rehire) AS is_carry_on_rehire,
                                                                        ISNULL(clsick.rehired_days, sick.rehired_days) AS rehired_days,
                                                                        ISNULL(clsick.employee_min_work_hours, sick.employee_min_work_hours) AS employee_min_work_hours,
                                                                        ISNULL(clsick.employee_min_work_days, sick.employee_min_work_days) AS employee_min_work_days,
                                                                        ISNULL(clsick.wait_period_days, sick.wait_period_days) AS wait_period_days,
                                                                        CASE
                                                                          WHEN EXISTS (SELECT 1
                                                                                       FROM   #tmpyear
                                                                                       WHERE  iteration = 1
                                                                                              AND prev_data = 1) THEN
                                                                            0
                                                                          ELSE
                                                                            COALESCE(empSick.front_load_hours, clsick.front_load_all_employees, 0)
                                                                        END AS Front_Load_Hours
      INTO      #tmp_sick_time_details
      FROM      CapsPay.Sick_Time_Accrual_Rule sick
      JOIN      #tmp_emp_weekly_work_details empDetail ON empDetail.workstate = sick.state
                                                          AND sick.is_deleted = 0
                                                          AND sick.is_active = 1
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
                AND sick.effective_date <= GETDATE();
=======
      SELECT    CONVERT(DECIMAL(18, 6), empDetail.workedhours) AS workedhours,
                CONVERT(DECIMAL(18, 6), empDetail.partialhours) AS partialHours,
                ISNULL(clsick.accrual_rate, sick.accrual_rate) AS accrual_rate,
                ISNULL(clsick.accrual_min_hours, sick.accrual_min_hours) AS accrual_min_hours,
                CONVERT(DECIMAL(18, 6), empDetail.totalsicktimeavailable) AS totalSickTimeAvailable,
                CONVERT(DECIMAL(18, 6), empDetail.prevyearsicktimeavailable) AS prevYearSickTimeAvailable,
                COALESCE(empSick.max_accrual_per_year, clsick.max_accrual_per_year, sick.max_accrual_per_year) AS max_accrual_per_year,
                --  sick.Max_Accrual_Per_Year ,
                sick.rule_id,
                empDetail.eoremployeeid,
                empDetail.clientid,
                empDetail.workstate,
                sick.city,
                CONVERT(DECIMAL(18, 6), empDetail.emptotalworkedhrs) AS empTotalWorkedHrs,
                empDetail.currentworkdays AS currentWorkDays,
                ISNULL(clsick.is_carry_on_rehire, sick.is_carry_on_rehire) AS is_carry_on_rehire,
                ISNULL(clsick.rehired_days, sick.rehired_days) AS rehired_days,
                ISNULL(clsick.employee_min_work_hours, sick.employee_min_work_hours) AS employee_min_work_hours,
                ISNULL(clsick.employee_min_work_days, sick.employee_min_work_days) AS employee_min_work_days,
                ISNULL(clsick.wait_period_days, sick.wait_period_days) AS wait_period_days,
                CASE
                  WHEN EXISTS (SELECT 1
                               FROM   #tmpyear
                               WHERE  iteration = 1
                                      AND prev_data = 1)
                        OR YEAR(empDetail.lastworkeddate) != YEAR(GETDATE()) THEN
                    0
                  ELSE
                    COALESCE(empSick.front_load_hours, clsick.front_load_all_employees, 0)
                END AS Front_Load_Hours
      INTO      #tmp_sick_time_details
      FROM      CapsPay.Sick_Time_Accrual_Rule sick
      JOIN      #tmp_emp_weekly_work_details empDetail ON empDetail.workstate = sick.state
                                                          AND sick.is_deleted = 0
                                                          AND sick.is_active = 1
      LEFT JOIN CapsPay.Client_Sick_Time_Accrual_Rule clsick ON clsick.client_id = empDetail.clientid
                                                                AND clsick.sick_time_rule_id = sick.rule_id
                                                                AND clsick.is_active = 1
                                                                AND clsick.is_deleted = 0
                                                                AND clsick.effective_date <= empDetail.lastworkeddate
      LEFT JOIN CapsPay.Client_Employee_Sick_Time_Accrual empSick ON empSick.eor_employee_id = empDetail.eoremployeeid
                                                                     AND empSick.client_id = empDetail.clientid
                                                                     AND sick.rule_id = empSick.sick_time_rule_id
                                                                     AND empSick.is_apply_sick_time = 1
                                                                     AND empSick.is_deleted = 0
      WHERE     empDetail.workstate = sick.state
                AND empDetail.city = sick.city
                AND sick.is_deleted = 0
                AND sick.is_active = 1
                AND sick.effective_date <= GETDATE();
>>>>>>> f219e39a9a... re #3714 Added Transaction 

<<<<<<< HEAD
        -- Update Existing Processed Data
        UPDATE procData
        SET    Total_Worked_Hours = IIF(calcData.isRehire = 1 ,
                                        calcData.totalworkedhours,
                                        procData.Total_Worked_Hours
                                        + calcData.totalworkedhours) ,
               Total_Sick_Time_Availble = IIF(calcData.isRehire=0, procData.Total_Sick_Time_Availble+calcData.totalsicktimeavailable,calcData.totalsicktimeavailable) ,
               Total_Sick_Time_Taken = IIF(calcData.isRehire=0, procData.Total_Sick_Time_Taken+calcData.totalsicktimetaken ,calcData.totalsicktimetaken),
               Last_Worked_Date = calcData.lastWorkedDate ,
               Last_Paid_Date = calcData.lastPaidDate ,
               Num_Worked_Days = calcData.employeeworkdays ,
               Last_Run_Date = GETDATE() ,
               Is_Eligible = calcData.isEligible ,
               --partial_hours = calcData.partialHours ,
               partial_hours = 0 ,
               rule_id = calcData.rule_id ,
               processed_week_number = @V_Week_number ,
               tmp_id = 1
        FROM   CapsPay.Sick_Time_Accrual_Processed_Data procData
               JOIN #tmp_final_data calcData ON procData.Employee_Accrual_Id = calcData.employeeaccrualid
                                                AND calcData.employeeaccrualid IS NOT NULL
        WHERE  procData.is_deleted = 0
               AND YEAR(calcData.lastWorkedDate) = (   SELECT CASE WHEN iteration = 1
                                                                        AND prev_data = 1 THEN
                                                                       preyear
                                                                   ELSE
                                                                       curyear
                                                              END
                                                       FROM   #tmpyear
                                                   )
               AND NOT EXISTS (   SELECT 1
                                  FROM   #tmpyear
                                  WHERE  iteration = 1
                                         AND prev_data = 1
                              );
        SET @V_Row_Count = @V_Row_Count + @@ROWCOUNT;
||||||| parent of f219e39a9a... re #3714 Added Transaction 
      SELECT (CONVERT(DECIMAL(18, 6), SUM(t1.workedhours)) / CONVERT(DECIMAL(18, 6), MAX(t1.accrual_min_hours))) * CONVERT(DECIMAL(18, 6), MAX(t1.accrual_rate)) AS Calculated_Sick_Time,
             CONVERT(DECIMAL(18, 6), MAX(t1.totalsicktimeavailable))
             + CONVERT(DECIMAL(18, 6), MAX(t1.prevyearsicktimeavailable)) AS Current_Total,
             IIF(t1.max_accrual_per_year > 0, t1.max_accrual_per_year, t1.max_accrual_per_year) AS max_accrual_per_year,
             t1.rule_id,
             t1.eoremployeeid,
             CONVERT(DECIMAL(18, 6), SUM(t1.workedhours)) AS workedhours,
             t1.clientid,
             t1.workstate,
             t1.city,
             CONVERT(DECIMAL(18, 6), SUM(t1.emptotalworkedhrs)) AS empTotalWorkedHrs,
             MAX(t1.currentworkdays) AS currentWorkDays
      INTO   #tmp_variables
      FROM   #tmp_sick_time_details t1
      GROUP  BY
        t1.eoremployeeid,
        t1.clientid,
        IIF(t1.max_accrual_per_year > 0, t1.max_accrual_per_year, t1.max_accrual_per_year),
        t1.rule_id,
        t1.workstate,
        t1.city;
=======
      SELECT CASE
               WHEN MAX(t1.accrual_min_hours) > 0 THEN
                 (CONVERT(DECIMAL(18, 6), SUM(t1.workedhours)) / CONVERT(DECIMAL(18, 6), MAX(t1.accrual_min_hours))) * CONVERT(DECIMAL(18, 6), MAX(t1.accrual_rate))
               ELSE
                 0
             END AS Calculated_Sick_Time,
             CONVERT(DECIMAL(18, 6), MAX(t1.totalsicktimeavailable))
             + CONVERT(DECIMAL(18, 6), MAX(t1.prevyearsicktimeavailable)) AS Current_Total,
             IIF(t1.max_accrual_per_year > 0, t1.max_accrual_per_year, t1.max_accrual_per_year) AS max_accrual_per_year,
             t1.rule_id,
             t1.eoremployeeid,
             CONVERT(DECIMAL(18, 6), SUM(t1.workedhours)) AS workedhours,
             t1.clientid,
             t1.workstate,
             t1.city,
             CONVERT(DECIMAL(18, 6), SUM(t1.emptotalworkedhrs)) AS empTotalWorkedHrs,
             MAX(t1.currentworkdays) AS currentWorkDays
      INTO   #tmp_variables
      FROM   #tmp_sick_time_details t1
      GROUP  BY
        t1.eoremployeeid,
        t1.clientid,
        IIF(t1.max_accrual_per_year > 0, t1.max_accrual_per_year, t1.max_accrual_per_year),
        t1.rule_id,
        t1.workstate,
        t1.city;
>>>>>>> f219e39a9a... re #3714 Added Transaction 

<<<<<<< HEAD
        UPDATE procData
        SET    Last_Worked_Date = calcData.lastWorkedDate ,
               Last_Paid_Date = calcData.lastPaidDate ,
               Last_Run_Date = GETDATE() ,
               procData.prev_year_sick_time_available = ( procData.prev_year_sick_time_available
                                                          + calcData.totalsicktimeavailable
                                                        )
                                                        - calcData.totalsicktimetaken ,
                          /*+ ISNULL(
                                                                             (( calcData.partialHours
                                                                                * CONVERT(
                                                                                             DECIMAL(18, 6) ,
                                                                                             sr.Accrual_Rate
                                                                                         )
                                                                              )
                                                                              / CONVERT(
                                                                                           DECIMAL(18, 6) ,
                                                                                           sr.Accrual_Min_Hours
                                                                                       )
                                                                             ) ,
                                                                             0
                                                                         )*/
               tmp_id = 1 /*,
               procData.partial_hours = 0*/
        FROM   CapsPay.Sick_Time_Accrual_Processed_Data procData
               JOIN #tmp_final_data calcData ON procData.Employee_Accrual_Id = calcData.employeeaccrualid
                                                AND calcData.employeeaccrualid IS NOT NULL
               LEFT JOIN CapsPay.Sick_Time_Accrual_Rule sr ON sr.Rule_Id = calcData.rule_id AND sr.Is_Deleted=0 AND sr.Is_Active=1
        WHERE  procData.is_deleted = 0
               AND YEAR(calcData.lastWorkedDate) = (   SELECT CASE WHEN iteration = 1
                                                                        AND prev_data = 1 THEN
                                                                       preyear
                                                                   ELSE
                                                                       curyear
                                                              END
                                                       FROM   #tmpyear
                                                   )
               AND EXISTS (   SELECT 1
                              FROM   #tmpyear
                              WHERE  iteration = 1
                                     AND prev_data = 1
                          );
||||||| parent of 946ca49865... re #3714 Fixed Sick time taken Scenario
      SELECT    DISTINCT
                sick.rule_id,
                sick.city,
                CONVERT(DECIMAL(18, 6), empDetail.totalsicktimeavailable)
                + CONVERT(DECIMAL(18, 6), empDetail.prevyearsicktimeavailable) AS currentTotal,--Check for maximum accruals per year
                (/*CONVERT(DECIMAL(18, 6), empDetail.totalsicktimetaken) +*/ CONVERT(DECIMAL(18, 6), empDetail.sicktimeappliedhours)) AS totalSickTimeTaken,
                CONVERT(DECIMAL(18, 6), empDetail.workedhours) AS workedHours,
                empDetail.eoremployeeid,
                pData.employee_accrual_id AS employeeaccrualid,
                empDetail.lastworkeddate,
                empDetail.lastpaiddate,
                empDetail.employeeworkdays,
                empDetail.workstate,
                ISNULL(pData.last_worked_date, empDetail.lastworkeddate) AS prevWorkedDate,
                CONVERT(INT, pData.is_eligible) AS prevIs_Eligible,
                CONVERT(DECIMAL(18, 6), empDetail.prevyearsicktimeavailable) AS prevYearSickTimeAvailable,
                empDetail.clientid,
                empDetail.firstworkeddate AS firstWorkedDate,
                CONVERT(DECIMAL(18, 6), empDetail.emptotalworkedhrs) AS empTotalWorkedHrs,
                CONVERT(DECIMAL(18, 6), empDetail.totalworkedhours) AS prevHours,
                CONVERT(DECIMAL(18, 6), empDetail.sicktimeappliedhours) AS currentSickTimeTaken
      INTO      #tmp_sick_details
      FROM      CapsPay.Sick_Time_Accrual_Rule sick
      JOIN      #tmp_emp_weekly_work_details empDetail ON empDetail.workstate = sick.state
                                                          AND sick.is_deleted = 0
                                                          AND sick.is_active = 1
      LEFT JOIN CapsPay.Sick_Time_Accrual_Processed_Data pData ON pData.rule_id = sick.rule_id
                                                                  AND empDetail.eoremployeeid = pData.eor_employee_id
                                                                  AND empDetail.clientid = pData.client_id
                                                                  AND pData.is_deleted = 0
      WHERE     (empDetail.workstate = sick.state
                 AND (empDetail.city = sick.city))
                AND sick.is_deleted = 0
                AND sick.is_active = 1
                AND sick.effective_date <= GETDATE();
=======
      SELECT    DISTINCT
                sick.rule_id,
                sick.city,
                CONVERT(DECIMAL(18, 6), empDetail.totalsicktimeavailable)
                + CONVERT(DECIMAL(18, 6), empDetail.prevyearsicktimeavailable) AS currentTotal,--Check for maximum accruals per year
                (/*CONVERT(DECIMAL(18, 6), empDetail.totalsicktimetaken) +*/ CONVERT(DECIMAL(18, 6), empDetail.sicktimeappliedhours)) AS totalSickTimeTaken,
                CONVERT(DECIMAL(18, 6), empDetail.workedhours) AS workedHours,
                empDetail.eoremployeeid,
                pData.employee_accrual_id AS employeeaccrualid,
                empDetail.lastworkeddate,
                empDetail.lastpaiddate,
                empDetail.employeeworkdays,
                empDetail.workstate,
                ISNULL(pData.last_worked_date, empDetail.lastworkeddate) AS prevWorkedDate,
                CONVERT(INT, pData.is_eligible) AS prevIs_Eligible,
                CONVERT(DECIMAL(18, 6), empDetail.prevyearsicktimeavailable) AS prevYearSickTimeAvailable,
                empDetail.clientid,
                empDetail.firstworkeddate AS firstWorkedDate,
                CONVERT(DECIMAL(18, 6), empDetail.emptotalworkedhrs) AS empTotalWorkedHrs,
                CONVERT(DECIMAL(18, 6), empDetail.totalworkedhours) AS prevHours,
                CONVERT(DECIMAL(18, 6), empDetail.sicktimeappliedhours) AS currentSickTimeTaken
      INTO      #tmp_sick_details
      FROM      CapsPay.Sick_Time_Accrual_Rule sick
      JOIN      #tmp_emp_weekly_work_details empDetail ON empDetail.workstate = sick.state
                                                          AND sick.is_deleted = 0
                                                          AND sick.is_active = 1
      LEFT JOIN CapsPay.Sick_Time_Accrual_Processed_Data pData ON pData.rule_id = sick.rule_id
                                                                  AND empDetail.eoremployeeid = pData.eor_employee_id
                                                                  AND empDetail.clientid = pData.client_id
                                                                  AND pData.is_deleted = 0
      WHERE     (empDetail.workstate = sick.state
                 AND (empDetail.city = sick.city))
                AND sick.is_deleted = 0
                AND sick.is_active = 1
                AND sick.effective_date <= GETDATE();
>>>>>>> 946ca49865... re #3714 Fixed Sick time taken Scenario

        SET @V_Row_Count = @V_Row_Count + @@ROWCOUNT;

<<<<<<< HEAD
        -- Load new Processed data
        INSERT INTO CapsPay.Sick_Time_Accrual_Processed_Data (   Client_Id ,
                                                                 Eor_Employee_Id ,
                                                                 Work_State ,
                                                                 City ,
                                                                 Total_Worked_Hours ,
                                                                 Total_Sick_Time_Availble ,
                                                                 Total_Sick_Time_Taken ,
                                                                 Last_Worked_Date ,
                                                                 Last_Paid_Date ,
                                                                 Rehire_Date ,
                                                                 Last_Run_Date ,
                                                                 Num_Worked_Days ,
                                                                 Is_Eligible ,
                                                                 prev_year_sick_time_available ,
                                                                 partial_hours ,
                                                                 rule_id ,
                                                                 processed_week_number ,
                                                                 tmp_id
                                                             )
                    SELECT sickRule.clientId ,
                           sickRule.eorEmployeeId ,
                           sickRule.workState ,
                           sickRule.City ,
                           CASE WHEN EXISTS (   SELECT 1
                                                FROM   #tmpyear
                                                WHERE  iteration = 1
                                                       AND prev_data = 1
                                            ) THEN 0
                                ELSE totalworkedhours
                           END AS totalworkedhours ,
                           CASE WHEN EXISTS (   SELECT 1
                                                FROM   #tmpyear
                                                WHERE  iteration = 1
                                                       AND prev_data = 1
                                            ) THEN 0
                                ELSE totalsicktimeavailable
                           END AS totalsicktimeavailable ,
                           CASE WHEN EXISTS (   SELECT 1
                                                FROM   #tmpyear
                                                WHERE  iteration = 1
                                                       AND prev_data = 1
                                            ) THEN 0
                                ELSE totalsicktimetaken
                           END AS totalsicktimetaken ,
                           sickRule.lastWorkedDate ,
                           sickRule.lastPaidDate ,
                           NULL ,
                           GETDATE() ,
                           employeeworkdays ,
                           isEligible ,
                           CASE WHEN EXISTS (   SELECT 1
                                                FROM   #tmpyear
                                                WHERE  iteration = 1
                                                       AND prev_data = 1
                                            ) THEN
                                    ISNULL(prevyearsicktimeavailable, 0)
                                    + ISNULL(totalsicktimeavailable, 0)
                                    + ISNULL(
                                                (( sickRule.partialHours
                                                   * sr.Accrual_Rate
                                                 )
                                                 / sr.Accrual_Min_Hours
                                                ) ,
                                                0
                                            )
                                ELSE prevyearsicktimeavailable
                           END AS prevyearsicktimeavailable ,
                           /*CASE WHEN EXISTS (   SELECT 1
                                                FROM   #tmpyear
                                                WHERE  iteration = 1
                                                       AND prev_data = 1
                                            ) THEN 0
                                ELSE partialHours
                           END ,*/
                           0 AS partialHours ,
                           sickRule.Rule_Id ,
                           @V_Week_number ,
                           1
                    FROM   #tmp_final_data sickRule
                           LEFT JOIN CapsPay.Sick_Time_Accrual_Rule sr ON sr.Rule_Id = sickRule.Rule_Id AND sr.Is_Deleted=0 AND sr.Is_Active=1
                    WHERE  sickRule.employeeaccrualid IS NULL;

        SET @V_Row_Count = @V_Row_Count + @@ROWCOUNT;

        INSERT INTO CapsPay.Sick_Time_Accrual_Processed_History_Data (   Client_Id ,
                                                                         Eor_Employee_Id ,
                                                                         Work_State ,
                                                                         City ,
                                                                         Total_Worked_Hours ,
                                                                         Total_Sick_Time_Availble ,
                                                                         Total_Sick_Time_Taken ,
                                                                         Last_Worked_Date ,
                                                                         Last_Paid_Date ,
                                                                         Rehire_Date ,
                                                                         Last_Run_Date ,
                                                                         Num_Worked_Days ,
                                                                         Is_Eligible ,
                                                                         prev_year_sick_time_available ,
                                                                         partial_hours ,
                                                                         rule_id ,
                                                                         is_deleted ,
                                                                         processed_week_number
                                                                     )
                    SELECT clientId ,
                           eorEmployeeId ,
                           workState ,
                           City ,
                           totalworkedhours AS totalworkedhours ,
                           totalsicktimeavailable AS totalsicktimeavailable ,
                           totalsicktimetaken AS totalsicktimetaken ,
                           lastWorkedDate ,
                           lastPaidDate ,
                           NULL ,
                           GETDATE() ,
                           employeeworkdays ,
                           isEligible ,
                           ISNULL(prevyearsicktimeavailable, 0) AS prevyearsicktimeavailable ,
                           partialHours ,
                           rule_id ,
                           0 ,
                           @V_Week_number
                    FROM   #tmp_final_data sickRule
                    WHERE  CASE WHEN EXISTS (   SELECT 1
                                                FROM   #tmpyear
                                                WHERE  iteration = 1
                                                       AND prev_data = 1
                                            ) THEN 1
                                ELSE 0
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
                INSERT INTO CapsPay.Sick_Time_Accrual_Processed_History_Data (   Client_Id ,
                                                                                 Eor_Employee_Id ,
                                                                                 Work_State ,
                                                                                 City ,
                                                                                 Total_Worked_Hours ,
                                                                                 Total_Sick_Time_Availble ,
                                                                                 Total_Sick_Time_Taken ,
                                                                                 Last_Worked_Date ,
                                                                                 Last_Paid_Date ,
                                                                                 Rehire_Date ,
                                                                                 Last_Run_Date ,
                                                                                 Num_Worked_Days ,
                                                                                 Is_Eligible ,
                                                                                 prev_year_sick_time_available ,
                                                                                 partial_hours ,
                                                                                 rule_id ,
                                                                                 processed_week_number
                                                                             )
                            SELECT DISTINCT Client_Id ,
                                   Eor_Employee_Id ,
                                   Work_State ,
                                   City ,
                                   Total_Worked_Hours ,
                                   Total_Sick_Time_Availble ,
                                   Total_Sick_Time_Taken ,
                                   Last_Worked_Date ,
                                   Last_Paid_Date ,
                                   Rehire_Date ,
                                   Last_Run_Date ,
                                   Num_Worked_Days ,
                                   Is_Eligible ,
                                   prev_year_sick_time_available ,
                                   partial_hours ,
                                   rule_id ,
                                   @V_Week_number
                            FROM   CapsPay.Sick_Time_Accrual_Processed_Data sp
                            WHERE  Last_Run_Date = FORMAT(
                                                             GETDATE() ,
                                                             'yyyy-MM-dd'
                                                         )
                                   AND is_deleted = 0
                                   AND ISNULL(tmp_id, 0) = 1
                                   AND CASE WHEN EXISTS (   SELECT 1
                                                            FROM   #tmpyear
                                                            WHERE  iteration = 2
                                                        ) THEN 1
                                            ELSE 0
                                       END = 1;

                UPDATE CapsPay.Sick_Time_Accrual_Processed_Data
                SET    tmp_id = NULL
                WHERE  tmp_id = 1
                       AND is_deleted = 0;
            END;


    END;
=======
||||||| parent of 32a3588495... re #3714 Changed Eligibility based on Front Load hours 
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
                     aggr.totalworkedhours
                 END AS totalworkedhours,
                 CONVERT(DECIMAL(18, 6), CASE
                                           WHEN CASE WHEN (sickRule.is_carry_on_rehire = 1 AND rgp.dg > sickRule.rehired_days) THEN 0 ELSE maxreachedemp.total_sick_time_availble END + IIF( CASE WHEN
                                                (sickRule.is_carry_on_rehire = 1 AND
                                                rgp.dg >
                                                sickRule.rehired_days) THEN 0 ELSE maxreachedemp.prev_year_sick_time_available END < 0, 0, CASE WHEN (sickRule.is_carry_on_rehire = 1 AND rgp.dg >
                                                sickRule.rehired_days)
                                                THEN 0 ELSE
                                                maxreachedemp.prev_year_sick_time_available END) >= maxreachedemp.max_accrual_per_year THEN
                                             0
                                           ELSE
                                             CASE
                                               WHEN aggr.prevyearsicktimeavailable >= aggr.max_accrual_per_year THEN
                                                 0
                                               WHEN sickRule.front_load_hours > 0
                                                    AND sickRule.front_load_hours < aggr.max_accrual_per_year THEN
                                                 IIF(aggr.prevyearsicktimeavailable > 0, (sickRule.front_load_hours - aggr.prevyearsicktimeavailable), sickRule.front_load_hours)
                                               WHEN IIF(sickRule.front_load_hours > 0, sickRule.front_load_hours, aggr.calculated_sick_time)
                                                    + aggr.prevyearsicktimeavailable >= aggr.max_accrual_per_year THEN
                                                 IIF(aggr.max_accrual_per_year > aggr.prevyearsicktimeavailable, IIF(aggr.prevyearsicktimeavailable < 0, aggr.max_accrual_per_year,
                                                                                                                 aggr.max_accrual_per_year - aggr.prevyearsicktimeavailable),
                                                 0)
                                               ELSE
                                                 IIF(sickRule.front_load_hours > 0, sickRule.front_load_hours, aggr.calculated_sick_time)
                                             END
                                         END) AS totalsicktimeavailable,
                 CASE
                   WHEN (sickRule.is_carry_on_rehire = 1
                         AND DATEDIFF(DAY, aggr.prevworkeddate, ISNULL(rgp.first_start_date, aggr.lastworkeddate)) > sickRule.rehired_days) THEN
                     aggr.currentworkdays
                   ELSE
                     aggr.employeeworkdays
                 END AS employeeworkdays,
                 aggr.lastworkeddate,
                 aggr.lastpaiddate,
                 CONVERT(DECIMAL(18, 6), CASE
                                           WHEN (sickRule.is_carry_on_rehire = 1
                                                 AND DATEDIFF(DAY, aggr.prevworkeddate, ISNULL(rgp.first_start_date, aggr.lastworkeddate)) > sickRule.rehired_days) THEN
                                             currentsicktimetaken
                                           ELSE
                                             totalsicktimetaken
                                         END) AS totalsicktimetaken,
                 sickRule.max_accrual_per_year,
                 currenttotal,
                 CONVERT(DECIMAL(18, 6), CASE
                                           WHEN (sickRule.is_carry_on_rehire = 1
                                                 AND DATEDIFF(DAY, aggr.prevworkeddate, ISNULL(rgp.first_start_date, aggr.lastworkeddate)) > sickRule.rehired_days) THEN
                                             0
                                           ELSE
                                             aggr.prevyearsicktimeavailable
                                         END) AS prevyearsicktimeavailable,
                 CASE
                   WHEN ((aggr.totalworkedhours + aggr.prevhours < sickRule.employee_min_work_hours -- min work hours
                           OR aggr.employeeworkdays < sickRule.employee_min_work_days -- min work Days
                           OR DATEDIFF(DAY, aggr.firstworkeddate, GETDATE()) < sickRule.wait_period_days--Wait period
                         )
=======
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
                     aggr.totalworkedhours
                 END AS totalworkedhours,
                 CONVERT(DECIMAL(18, 6), CASE
                                           WHEN CASE WHEN (sickRule.is_carry_on_rehire = 1 AND rgp.dg > sickRule.rehired_days) THEN 0 ELSE maxreachedemp.total_sick_time_availble END + IIF( CASE WHEN
                                                (sickRule.is_carry_on_rehire = 1 AND
                                                rgp.dg >
                                                sickRule.rehired_days) THEN 0 ELSE maxreachedemp.prev_year_sick_time_available END < 0, 0, CASE WHEN (sickRule.is_carry_on_rehire = 1 AND rgp.dg >
                                                sickRule.rehired_days)
                                                THEN 0 ELSE
                                                maxreachedemp.prev_year_sick_time_available END) >= maxreachedemp.max_accrual_per_year THEN
                                             0
                                           ELSE
                                             CASE
                                               WHEN aggr.prevyearsicktimeavailable >= aggr.max_accrual_per_year THEN
                                                 0
                                               WHEN sickRule.front_load_hours > 0
                                                    AND sickRule.front_load_hours < aggr.max_accrual_per_year THEN
                                                 IIF(aggr.prevyearsicktimeavailable > 0, (sickRule.front_load_hours - aggr.prevyearsicktimeavailable), sickRule.front_load_hours)
                                               WHEN IIF(sickRule.front_load_hours > 0, sickRule.front_load_hours, aggr.calculated_sick_time)
                                                    + aggr.prevyearsicktimeavailable >= aggr.max_accrual_per_year THEN
                                                 IIF(aggr.max_accrual_per_year > aggr.prevyearsicktimeavailable, IIF(aggr.prevyearsicktimeavailable < 0, aggr.max_accrual_per_year,
                                                                                                                 aggr.max_accrual_per_year - aggr.prevyearsicktimeavailable),
                                                 0)
                                               ELSE
                                                 IIF(sickRule.front_load_hours > 0, sickRule.front_load_hours, aggr.calculated_sick_time)
                                             END
                                         END) AS totalsicktimeavailable,
                 CASE
                   WHEN (sickRule.is_carry_on_rehire = 1
                         AND DATEDIFF(DAY, aggr.prevworkeddate, ISNULL(rgp.first_start_date, aggr.lastworkeddate)) > sickRule.rehired_days) THEN
                     aggr.currentworkdays
                   ELSE
                     aggr.employeeworkdays
                 END AS employeeworkdays,
                 aggr.lastworkeddate,
                 aggr.lastpaiddate,
                 CONVERT(DECIMAL(18, 6), CASE
                                           WHEN (sickRule.is_carry_on_rehire = 1
                                                 AND DATEDIFF(DAY, aggr.prevworkeddate, ISNULL(rgp.first_start_date, aggr.lastworkeddate)) > sickRule.rehired_days) THEN
                                             currentsicktimetaken
                                           ELSE
                                             totalsicktimetaken
                                         END) AS totalsicktimetaken,
                 sickRule.max_accrual_per_year,
                 currenttotal,
                 CONVERT(DECIMAL(18, 6), CASE
                                           WHEN (sickRule.is_carry_on_rehire = 1
                                                 AND DATEDIFF(DAY, aggr.prevworkeddate, ISNULL(rgp.first_start_date, aggr.lastworkeddate)) > sickRule.rehired_days) THEN
                                             0
                                           ELSE
                                             aggr.prevyearsicktimeavailable
                                         END) AS prevyearsicktimeavailable,
                 CASE
                   WHEN ISNULL(sickRule.front_load_hours, 0) > 0 THEN -- Front Load hours
                     1
                   WHEN ((aggr.totalworkedhours + aggr.prevhours < sickRule.employee_min_work_hours -- min work hours
                           OR aggr.employeeworkdays < sickRule.employee_min_work_days -- min work Days
                           OR DATEDIFF(DAY, aggr.firstworkeddate, GETDATE()) < sickRule.wait_period_days--Wait period
                         )
>>>>>>> 32a3588495... re #3714 Changed Eligibility based on Front Load hours 
                         AND aggr.previs_eligible = 0)
                         OR ((sickRule.is_carry_on_rehire = 1)
                             AND DATEDIFF(DAY, aggr.lastworkeddate, GETDATE()) > sickRule.rehired_days
                             AND aggr.previs_eligible = 1) THEN -- Rehire days
                     0
                   ELSE
                     1
                 END AS isEligible,
                 0 AS partialHours,
                 CASE
                   WHEN (sickRule.is_carry_on_rehire = 1
                         AND DATEDIFF(DAY, aggr.prevworkeddate, ISNULL(rgp.first_start_date, aggr.lastworkeddate)) > sickRule.rehired_days) THEN
                     1
                   ELSE
                     0
                 END AS isRehire
      INTO       #tmp_final_data
      FROM       #tmp_aagrt aggr
      JOIN       CapsPay.Sick_Time_Accrual_Rule rle ON rle.rule_id = aggr.rule_id
                                                       AND rle.is_deleted = 0
                                                       AND rle.is_deleted = 0
                                                       AND rle.is_active = 1
      LEFT JOIN  #tmp_for_rehiregapcheck rgp ON aggr.eoremployeeid = rgp.eor_employee_id
                                                AND rgp.client_id = aggr.clientid
                                                AND aggr.rule_id = rgp.rule_id
      INNER JOIN #tmp_sick_time_details sickRule ON sickRule.clientid = aggr.clientid
                                                    AND sickRule.eoremployeeid = aggr.eoremployeeid
                                                    AND sickRule.workstate = aggr.workstate
                                                    AND sickRule.city = aggr.city
      LEFT JOIN  (SELECT DISTINCT
                         sp.client_id,
                         sp.eor_employee_id,
                         sp.rule_id,
                         sp.total_sick_time_availble,
                         sp.total_sick_time_taken,
                         sp.prev_year_sick_time_available,
                         sr.max_accrual_per_year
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
                  JOIN   CapsPay.Sick_Time_Accrual_Rule sr ON sr.rule_id = sp.rule_id
                                                              AND sr.is_deleted = 0
                                                              AND sr.is_active = 1) AS maxreachedemp ON maxreachedemp.client_id = aggr.clientid
                                                                                                        AND maxreachedemp.eor_employee_id = aggr.eoremployeeid
                                                                                                        AND maxreachedemp.rule_id = aggr.rule_id;

      -- Update Existing Processed Data
      UPDATE procData
      SET    Total_Worked_Hours = IIF(calcData.isrehire = 1, calcData.totalworkedhours, procData.total_worked_hours
                                                                                        + calcData.totalworkedhours),
             Total_Sick_Time_Availble = IIF(calcData.isrehire = 0, procData.total_sick_time_availble
                                                                   + calcData.totalsicktimeavailable, calcData.totalsicktimeavailable),
             Total_Sick_Time_Taken = IIF(calcData.isrehire = 0, procData.total_sick_time_taken
                                                                + calcData.totalsicktimetaken, calcData.totalsicktimetaken),
             Last_Worked_Date = calcData.lastworkeddate,
             Last_Paid_Date = calcData.lastpaiddate,
             Num_Worked_Days = calcData.employeeworkdays,
             Last_Run_Date = GETDATE(),
             Is_Eligible = calcData.iseligible,
             --partial_hours = calcData.partialHours ,
             partial_hours = 0,
             rule_id = calcData.rule_id,
             processed_week_number = @V_Week_number,
             tmp_id = 1
      FROM   CapsPay.Sick_Time_Accrual_Processed_Data procData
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

      SET @V_Row_Count = @V_Row_Count + @@ROWCOUNT;

      UPDATE procData
      SET    Last_Worked_Date = calcData.lastworkeddate,
             Last_Paid_Date = calcData.lastpaiddate,
             Last_Run_Date = GETDATE(),
             procData.prev_year_sick_time_available = (procData.prev_year_sick_time_available
                                                       + calcData.totalsicktimeavailable) - calcData.totalsicktimetaken,
             tmp_id = 1
      FROM   CapsPay.Sick_Time_Accrual_Processed_Data procData
             JOIN #tmp_final_data calcData ON procData.employee_accrual_id = calcData.employeeaccrualid
                                              AND calcData.employeeaccrualid IS NOT NULL
             LEFT JOIN CapsPay.Sick_Time_Accrual_Rule sr ON sr.rule_id = calcData.rule_id
                                                            AND sr.is_deleted = 0
                                                            AND sr.is_active = 1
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
      SELECT     sickRule.clientid,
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
                 CASE
                   WHEN EXISTS (SELECT 1
                                FROM   #tmpyear
                                WHERE  iteration = 1
                                       AND prev_data = 1) THEN
                     0
                   ELSE
                     totalsicktimeavailable
                 END AS totalsicktimeavailable,
                 CASE
                   WHEN EXISTS (SELECT 1
                                FROM   #tmpyear
                                WHERE  iteration = 1
                                       AND prev_data = 1) THEN
                     0
                   ELSE
                     totalsicktimetaken
                 END AS totalsicktimetaken,
                 sickRule.lastworkeddate AS lastworkeddate,
                 sickRule.lastpaiddate AS lastpaiddate,
                 employeeworkdays,
                 iseligible,
                 CASE
                   WHEN EXISTS (SELECT 1
                                FROM   #tmpyear
                                WHERE  iteration = 1
                                       AND prev_data = 1) THEN
                     ISNULL(prevyearsicktimeavailable, 0)
                     + ISNULL(totalsicktimeavailable, 0)
                     + ISNULL( (( sickRule.partialhours * sr.accrual_rate ) / sr.accrual_min_hours ), 0 )
                   ELSE
                     prevyearsicktimeavailable
                 END AS prevyearsicktimeavailable,
                 0 AS partialHours,
                 sickRule.rule_id
      INTO       #tmp_fdata
      FROM       #tmp_final_data sickRule
      INNER JOIN CapsPay.Sick_Time_Accrual_Rule sr ON sr.rule_id = sickRule.rule_id
                                                      AND sr.is_deleted = 0
                                                      AND sr.is_active = 1
      WHERE      sickRule.employeeaccrualid IS NULL;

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
      SELECT     fd.clientid,
                 fd.eoremployeeid,
                 fd.workstate,
                 fd.city,
                 fd.totalworkedhours,
                 fd.totalsicktimeavailable,
                 fd.totalsicktimetaken,
                 fd.lastworkeddate,
                 fd.lastpaiddate,
                 NULL,
                 GETDATE(),
                 fd.employeeworkdays,
                 fd.iseligible,
                 CASE
                   WHEN ISNULL(csRule.is_balance_carry_over, 0) = 1 THEN
                     IIF(ISNULL(csRule.balance_carry_over_cap, 0) > fd.prevyearsicktimeavailable, fd.prevyearsicktimeavailable, csRule.balance_carry_over_cap)
                   WHEN ISNULL(srle.is_balance_carry_over, 0) = 1 THEN
                     IIF(ISNULL(srle.balance_carry_over_cap, 0) > fd.prevyearsicktimeavailable, fd.prevyearsicktimeavailable, srle.balance_carry_over_cap)
                   ELSE
                     fd.prevyearsicktimeavailable
                 END AS prevyearsicktimeavailable,
                 0,
                 fd.rule_id,
                 @V_Week_number,
                 1
      FROM       #tmp_fdata fd
      INNER JOIN CapsPay.Sick_Time_Accrual_Rule srle ON srle.rule_id = fd.rule_id
                                                        AND srle.is_deleted = 0
                                                        AND srle.is_active = 1
      LEFT JOIN  CapsPay.Client_Sick_Time_Accrual_Rule csRule ON csRule.sick_time_rule_id = fd.rule_id
                                                                 AND csRule.is_deleted = 0
                                                                 AND csRule.is_active = 1
                                                                 AND csRule.client_id = fd.clientid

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
      SELECT fd.clientid,
             fd.eoremployeeid,
             fd.workstate,
             fd.city,
             fd.totalworkedhours AS totalworkedhours,
             fd.totalsicktimeavailable AS totalsicktimeavailable,
             fd.totalsicktimetaken AS totalsicktimetaken,
             fd.lastworkeddate,
             fd.lastpaiddate,
             NULL,
             GETDATE(),
             fd.employeeworkdays,
             fd.iseligible,
             CASE
               WHEN ISNULL(csrule.is_balance_carry_over, 0) = 1 THEN
                 IIF(ISNULL(csrule.balance_carry_over_cap, 0) > fd.prevyearsicktimeavailable, fd.prevyearsicktimeavailable, csrule.balance_carry_over_cap)
               WHEN ISNULL(srle.is_balance_carry_over, 0) = 1 THEN
                 IIF(ISNULL(srle.balance_carry_over_cap, 0) > fd.prevyearsicktimeavailable, fd.prevyearsicktimeavailable, srle.balance_carry_over_cap)
               ELSE
                 fd.prevyearsicktimeavailable
             END AS prevyearsicktimeavailable,
             fd.partialhours,
             fd.rule_id,
||||||| parent of d8978f29f0... re #3711 Fixed Client Sick Time Balance Carry over 
      SELECT clientid,
             eoremployeeid,
             workstate,
             city,
             totalworkedhours AS totalworkedhours,
             totalsicktimeavailable AS totalsicktimeavailable,
             totalsicktimetaken AS totalsicktimetaken,
             lastworkeddate,
             lastpaiddate,
             NULL,
             GETDATE(),
             employeeworkdays,
             iseligible,
             ISNULL(prevyearsicktimeavailable, 0) AS prevyearsicktimeavailable,
             partialhours,
             rule_id,
=======
      SELECT fd.clientid,
             fd.eoremployeeid,
             fd.workstate,
             fd.city,
             fd.totalworkedhours AS totalworkedhours,
             fd.totalsicktimeavailable AS totalsicktimeavailable,
             fd.totalsicktimetaken AS totalsicktimetaken,
             fd.lastworkeddate,
             fd.lastpaiddate,
             NULL,
             GETDATE(),
             fd.employeeworkdays,
             fd.iseligible,
             CASE
               WHEN ISNULL(csrule.is_balance_carry_over, 0) = 1 THEN
                 IIF(ISNULL(csrule.balance_carry_over_cap, 0) > fd.prevyearsicktimeavailable, fd.prevyearsicktimeavailable, csrule.balance_carry_over_cap)
               WHEN ISNULL(srle.is_balance_carry_over, 0) = 1 THEN
                 IIF(ISNULL(srle.balance_carry_over_cap, 0) > fd.prevyearsicktimeavailable, fd.prevyearsicktimeavailable, srle.balance_carry_over_cap)
               ELSE
                 fd.prevyearsicktimeavailable
             END AS prevyearsicktimeavailable,
             fd.partialhours,
             fd.rule_id,
>>>>>>> d8978f29f0... re #3711 Fixed Client Sick Time Balance Carry over 
             0,
             @V_Week_number
      FROM   #tmp_fdata fd
||||||| parent of 4c23e4b666... re #3711 Fixed Front load hours Issues and balance Carry over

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
      SELECT fd.clientid,
             fd.eoremployeeid,
             fd.workstate,
             fd.city,
             fd.totalworkedhours AS totalworkedhours,
             fd.totalsicktimeavailable AS totalsicktimeavailable,
             fd.totalsicktimetaken AS totalsicktimetaken,
             fd.lastworkeddate,
             fd.lastpaiddate,
             NULL,
             GETDATE(),
             fd.employeeworkdays,
             fd.iseligible,
             CASE
               WHEN ISNULL(csrule.is_balance_carry_over, 0) = 1 THEN
                 IIF(ISNULL(csrule.balance_carry_over_cap, 0) > fd.prevyearsicktimeavailable, fd.prevyearsicktimeavailable, csrule.balance_carry_over_cap)
               WHEN ISNULL(srle.is_balance_carry_over, 0) = 1 THEN
                 IIF(ISNULL(srle.balance_carry_over_cap, 0) > fd.prevyearsicktimeavailable, fd.prevyearsicktimeavailable, srle.balance_carry_over_cap)
               ELSE
                 fd.prevyearsicktimeavailable
             END AS prevyearsicktimeavailable,
             fd.partialhours,
             fd.rule_id,
             0,
             @V_Week_number
      FROM   #tmp_fdata fd
=======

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
      SELECT     fd.clientid,
                 fd.eoremployeeid,
                 fd.workstate,
                 fd.city,
                 fd.totalworkedhours AS totalworkedhours,
                 fd.totalsicktimeavailable AS totalsicktimeavailable,
                 fd.totalsicktimetaken AS totalsicktimetaken,
                 fd.lastworkeddate,
                 fd.lastpaiddate,
                 NULL,
                 GETDATE(),
                 fd.employeeworkdays,
                 fd.iseligible,
                 CASE
                   WHEN ISNULL(csrule.is_balance_carry_over, 0) = 1 THEN
                     IIF(ISNULL(csrule.balance_carry_over_cap, 0) > fd.prevyearsicktimeavailable, fd.prevyearsicktimeavailable, csrule.balance_carry_over_cap)
                   WHEN ISNULL(srle.is_balance_carry_over, 0) = 1 THEN
                     IIF(ISNULL(srle.balance_carry_over_cap, 0) > fd.prevyearsicktimeavailable, fd.prevyearsicktimeavailable, srle.balance_carry_over_cap)
                   ELSE
                     fd.prevyearsicktimeavailable
                 END AS prevyearsicktimeavailable,
                 fd.partialhours,
                 fd.rule_id,
                 0,
                 @V_Week_number
      FROM       #tmp_fdata fd
>>>>>>> 4c23e4b666... re #3711 Fixed Front load hours Issues and balance Carry over
      INNER JOIN CapsPay.Sick_Time_Accrual_Rule srle ON srle.rule_id = fd.rule_id
                                                        AND srle.is_deleted = 0
                                                        AND srle.is_active = 1
      LEFT JOIN  CapsPay.Client_Sick_Time_Accrual_Rule csRule ON csRule.sick_time_rule_id = fd.rule_id
                                                                 AND csRule.is_deleted = 0
                                                                 AND csRule.is_active = 1
                                                                 AND csRule.client_id = fd.clientid
      WHERE      CASE
                   WHEN EXISTS (SELECT 1
                                FROM   #tmpyear
                                WHERE  iteration = 1
                                       AND prev_data = 1) THEN
                     1
                   ELSE
                     0
                 END = 1;
||||||| parent of ed189d6437... re #3711 Fixed Front load hours Issues and balance Carry over
      WHERE  CASE
               WHEN EXISTS (SELECT 1
                            FROM   #tmpyear
                            WHERE  iteration = 1
                                   AND prev_data = 1) THEN
                 1
               ELSE
                 0
             END = 1;
=======
      WHERE      CASE
                   WHEN EXISTS (SELECT 1
                                FROM   #tmpyear
                                WHERE  iteration = 1
                                       AND prev_data = 1) THEN
                     1
                   ELSE
                     0
                 END = 1;
>>>>>>> ed189d6437... re #3711 Fixed Front load hours Issues and balance Carry over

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
                   rehire_date,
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
>>>>>>> dc552251da... re #3711 changes For Client Sick time Rule
