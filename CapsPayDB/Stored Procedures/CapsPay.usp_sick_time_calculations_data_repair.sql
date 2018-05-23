SET QUOTED_IDENTIFIER ON;
SET ANSI_NULLS ON;
GO

CREATE PROCEDURE [CapsPay].[usp_sick_time_calculations_data_repair]
    @P_Invoice_Group_Ids VARCHAR(MAX) ,
    @P_Rerun_Start_Date VARCHAR(100) ,
    @P_Rerun_End_Date VARCHAR(100)
AS
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

    BEGIN


        IF EXISTS (   SELECT 1
                      FROM   #tmp_paysheet ps
                             LEFT JOIN #tmp_for_rehiregapcheck rg ON rg.Client_Id = ps.client_id
                                                                     AND rg.Eor_Employee_Id = ps.eor_employee_id
                      WHERE  rg.Eor_Employee_Id IS NULL
                  )
            BEGIN

                SELECT DISTINCT ps.client_id ,
                       ps.eor_employee_id
                INTO   #tmp_first_time_working_employees
                FROM   #tmp_paysheet ps
                       LEFT JOIN #tmp_for_rehiregapcheck rg ON rg.Client_Id = ps.client_id
                                                               AND rg.Eor_Employee_Id = ps.eor_employee_id
                WHERE  rg.Eor_Employee_Id IS NULL;



                INSERT INTO #tmp_for_rehiregapcheck
                            SELECT ISNULL(cur.Client_Id, hist.Client_Id) AS Client_Id ,
                                   ISNULL(
                                             cur.Eor_Employee_Id ,
                                             hist.Eor_Employee_Id
                                         ) AS Eor_Employee_Id ,
                                   ISNULL(
                                             cur.first_start_date ,
                                             CONVERT(DATE, GETDATE())
                                         ) AS first_start_date ,
                                   hist.Last_Worked_Date ,
                                   cur.Rule_Id ,
                                   ISNULL(
                                             DATEDIFF(
                                                         DAY ,
                                                         hist.Last_Worked_Date,
                                                         ISNULL(
                                                                   cur.first_start_date ,
                                                                   CONVERT(
                                                                              DATE ,
                                                                              GETDATE()
                                                                          )
                                                               )
                                                     ) ,
                                             0
                                         ) AS dg
                            FROM   CapsPay.Sick_Time_Accrual_Caps_Weekly_Data AS hist
                                   JOIN #tmp_first_time_working_employees ftwe ON ftwe.Client_Id = hist.Client_Id
                                                                                  AND ftwe.Eor_Employee_Id = hist.Eor_Employee_Id
                                   JOIN CapsPay.Sick_Time_Accrual_Rule swsr ON swsr.City = hist.City
                                                                               AND hist.Work_State = swsr.State
                                   JOIN (   SELECT   ig.Client_Id ,
                                                     ps.Eor_Employee_Id ,
                                                     sickRule.Rule_Id ,
                                                     MIN(tcg.Work_Start_Date) AS first_start_date
                                            FROM     CapsPay.Ps_Pay_Sheet ps
                                                     JOIN #tmp_paysheet sheet ON ps.Pay_Sheet_Id = sheet.Pay_Sheet_Id
                                                     JOIN CapsPay.Pr_Invoice_Group ig ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
                                                                                         AND ig.Is_Deleted = 0
                                                     JOIN #tmp_first_time_working_employees ftwe ON ftwe.Client_Id = ig.Client_Id
                                                                                                    AND ftwe.Eor_Employee_Id = sheet.Eor_Employee_Id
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
                                                                                                          AND (   ISNULL(
                                                                                                                            sickRule.City ,
                                                                                                                            ''
                                                                                                                        ) = ISNULL(
                                                                                                                                      map.City ,
                                                                                                                                      ''
                                                                                                                                  )
                                                                                                                  OR ISNULL(
                                                                                                                               sickRule.City ,
                                                                                                                               ''
                                                                                                                           ) = ''
                                                                                                              )
                                            WHERE    ps.Is_Deleted = 0
                                                     AND ig.Is_Sent_To_Accounting = 1
                                            GROUP BY ig.Client_Id ,
                                                     ps.Eor_Employee_Id ,
                                                     sickRule.Rule_Id
                                        ) cur ON cur.Client_Id = hist.Client_Id
                                                 AND cur.Eor_Employee_Id = hist.Eor_Employee_Id
                                                 AND cur.Rule_Id = swsr.Rule_Id;


            END;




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
                                                                       AND t3.Is_Deleted = 0
                 LEFT JOIN CapsPay.Client_Employee_Sick_Time_Accrual t4 ON t4.Client_Id = t1.Client_Id
                                                                           AND t4.Eor_Employee_Id = t1.Eor_Employee_Id
                 LEFT JOIN CapsPay.Sick_Time_Accrual_Processed_Data t2 ON t1.Client_Id = t2.Client_Id
                                                                          AND t2.is_deleted = 0
                                                                          AND t1.Eor_Employee_Id = t2.Eor_Employee_Id
                                                                          AND t1.Work_State = t2.Work_State
                                                                          AND COALESCE(t1.City, '') = COALESCE(t2.City, '')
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

        UPDATE empwd
        SET    empwd.lastWorkedDate = a.lastWorkedDate
        FROM   (   SELECT   intdata.clientId ,
                            intdata.eorEmployeeId ,
                            intdata.workState ,
                            intdata.city ,
                            MAX(intdata.lastWorkedDate) AS lastWorkedDate
                   FROM     #tmp_int_data intdata
                   GROUP BY intdata.clientId ,
                            intdata.eorEmployeeId ,
                            intdata.workState ,
                            intdata.city
               ) AS a
               JOIN #tmp_emp_weekly_work_details empwd ON empwd.clientId = a.clientId
                                                          AND empwd.eorEmployeeId = a.eorEmployeeId
                                                          AND empwd.workState = a.workState
                                                          AND empwd.city = a.city
        WHERE  empwd.lastWorkedDate != a.lastWorkedDate;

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
                                                                       sick.Accrual_Rate ,
                                                                       sick.Accrual_Min_Hours ,
                                                                       CONVERT(
                                                                                  DECIMAL(18, 6) ,
                                                                                  empDetail.totalSickTimeAvailable
                                                                              ) AS totalSickTimeAvailable ,
                                                                       CONVERT(
                                                                                  DECIMAL(18, 6) ,
                                                                                  empDetail.prevYearSickTimeAvailable
                                                                              ) AS prevYearSickTimeAvailable ,
                                                                       empDetail.clientmax_accrual_per_year ,
                                                                       sick.Max_Accrual_Per_Year ,
                                                                       sick.Rule_Id ,
                                                                       empDetail.eorEmployeeId ,
                                                                       empDetail.clientId ,
                                                                       empDetail.workState ,
                                                                       sick.City ,
                                                                       CONVERT(
                                                                                  DECIMAL(18, 6) ,
                                                                                  empDetail.empTotalWorkedHrs
                                                                              ) AS empTotalWorkedHrs ,
                                                                       empDetail.currentWorkDays AS currentWorkDays
        INTO                                                           #tmp_sick_time_details
        FROM                                                           CapsPay.Sick_Time_Accrual_Rule sick
                                                                       JOIN #tmp_emp_weekly_work_details empDetail ON empDetail.workState = sick.State
        WHERE                                                          empDetail.workState = sick.State
                                                                       AND empDetail.city = sick.City
                                                                       AND sick.Is_Deleted = 0
                                                                       AND sick.Is_Active = 1
                                                                       AND sick.Effective_Date <= GETDATE();


        SELECT   ( CONVERT(DECIMAL(18, 6), SUM(t1.workedhours))
                   / CONVERT(
                                DECIMAL(18, 6) ,
                                IIF(MAX(t1.Accrual_Min_Hours) = 0 ,
                                    1 ,
                                    MAX(t1.Accrual_Min_Hours))
                            )
                 ) * CONVERT(DECIMAL(18, 6), MAX(t1.Accrual_Rate)) AS Calculated_Sick_Time ,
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
                 t1.City ,
                 CONVERT(DECIMAL(18, 6), SUM(t1.empTotalWorkedHrs)) AS empTotalWorkedHrs ,
                 MAX(t1.currentWorkDays) AS currentWorkDays
        INTO     #tmp_variables
        FROM     #tmp_sick_time_details t1
        GROUP BY t1.eorEmployeeId ,
                 t1.clientId ,
                 t1.clientmax_accrual_per_year ,
                 t1.Rule_Id ,
                 t1.Max_Accrual_Per_Year ,
                 t1.workState ,
                 t1.City;

        SELECT DISTINCT sick.Rule_Id ,
               sick.City ,
               CONVERT(DECIMAL(18, 6), empDetail.totalSickTimeAvailable)
               + CONVERT(DECIMAL(18, 6), empDetail.prevYearSickTimeAvailable) AS currentTotal , --Check for maximum accruals per year
               ( /*CONVERT(DECIMAL(18, 6), empDetail.totalSickTimeTaken)
                 +*/
               CONVERT(DECIMAL(18, 6), empDetail.sickTimeAppliedHours)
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
               CONVERT(DECIMAL(18, 6), prev.Total_Worked_Hours) AS prevHours ,
               CONVERT(DECIMAL(18, 6), empDetail.sickTimeAppliedHours) AS currentSickTimeTaken
        INTO   #tmp_sick_details
        FROM   CapsPay.Sick_Time_Accrual_Rule sick
               JOIN #tmp_emp_weekly_work_details empDetail ON empDetail.workState = sick.State
               LEFT JOIN CapsPay.Sick_Time_Accrual_Processed_Data pData ON pData.rule_id = sick.Rule_Id
                                                                           AND empDetail.eorEmployeeId = pData.Eor_Employee_Id
                                                                           AND empDetail.clientId = pData.Client_Id
                                                                           AND pData.is_deleted = 0
               LEFT JOIN #tmp_prev_hours prev ON prev.Rule_Id = sick.Rule_Id
                                                 AND empDetail.eorEmployeeId = prev.Eor_Employee_Id
                                                 AND empDetail.clientId = prev.Client_Id
        WHERE  (   empDetail.workState = sick.State
                   AND ( empDetail.city = sick.City )
               )
               AND sick.Is_Deleted = 0
               AND sick.Is_Active = 1
               AND sick.Effective_Date <= GETDATE();

        SELECT   sick.eorEmployeeId ,
                 sick.clientId ,
                 sick.Rule_Id ,
                 sick.workState ,
                 sick.City ,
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
                 sick.City;

        SELECT aggr.employeeaccrualid ,
               eorEmployeeId ,
               clientId ,
               aggr.Rule_Id ,
               workState ,
               aggr.City ,
               CASE WHEN (   rle.is_carry_on_rehire = 1
                             AND DATEDIFF(
                                             DAY ,
                                             aggr.prevworkeddate,
                                             aggr.lastworkeddate
                                         ) > rle.rehired_days
                         ) THEN
                        CAST(aggr.emptotalworkedhrs AS DECIMAL(10, 2))
                    ELSE aggr.totalworkedhours
               END AS totalworkedhours ,
               CONVERT(
                          DECIMAL(18, 6) ,
                          CASE WHEN ( rle.is_carry_on_rehire = 1
                                      AND DATEDIFF(
                                                     DAY ,
                                                     aggr.prevworkeddate,
                                                     ISNULL(
                                                               rgp.first_start_date ,
                                                               lastworkeddate
                                                           )
                                                 ) > rle.rehired_days
                                    ) THEN
                                   IIF(
                                       aggr.calculated_sick_time > ISNULL(
                                                                             maxreachedemp.max_accrual_per_year ,
                                                                             rle.max_accrual_per_year
                                                                         )
                                       AND ISNULL(
                                                     maxreachedemp.max_accrual_per_year ,
                                                     rle.max_accrual_per_year
                                                 ) > 0 ,
                                       ISNULL(
                                                 maxreachedemp.max_accrual_per_year ,
                                                 rle.max_accrual_per_year
                                             ) ,
                                       aggr.calculated_sick_time)
                               WHEN ISNULL(
                                              maxreachedemp.max_accrual_per_year ,
                                              rle.max_accrual_per_year
                                          ) > 0
                                    AND ( maxreachedemp.total_sick_time_availble
                                          + IIF(
                                                maxreachedemp.prev_year_sick_time_available < 0 ,
                                                0 ,
                                                maxreachedemp.prev_year_sick_time_available) >= ISNULL(
                                                                                                          maxreachedemp.max_accrual_per_year ,
                                                                                                          rle.max_accrual_per_year
                                                                                                      )
                                        ) THEN
                                   0
                               ELSE
                                   CASE WHEN ISNULL(
                                                       maxreachedemp.max_accrual_per_year ,
                                                       rle.max_accrual_per_year
                                                   ) > 0
                                             AND ( aggr.prevyearsicktimeavailable >= ISNULL(
                                                                                               maxreachedemp.max_accrual_per_year ,
                                                                                               rle.max_accrual_per_year
                                                                                           )
                                                 ) THEN
                                            0
                                        WHEN ISNULL(
                                                       maxreachedemp.max_accrual_per_year ,
                                                       rle.max_accrual_per_year
                                                   ) > 0
                                             AND ( aggr.calculated_sick_time
                                                   + aggr.prevyearsicktimeavailable >= ISNULL(
                                                                                                 maxreachedemp.max_accrual_per_year ,
                                                                                                 rle.max_accrual_per_year
                                                                                             )
                                                 ) THEN
                                            IIF(
                                                ISNULL(
                                                          maxreachedemp.max_accrual_per_year ,
                                                          rle.max_accrual_per_year
                                                      ) > aggr.prevyearsicktimeavailable ,
                                                IIF(
                                                    aggr.prevyearsicktimeavailable < 0 ,
                                                    ISNULL(
                                                              maxreachedemp.max_accrual_per_year ,
                                                              rle.max_accrual_per_year
                                                          ) ,
                                                    ISNULL(
                                                              maxreachedemp.max_accrual_per_year ,
                                                              rle.max_accrual_per_year
                                                          )
                                                    - ( aggr.prevyearsicktimeavailable
                                                        + ISNULL(
                                                                    sprocess.Total_Sick_Time_Availble ,
                                                                    0
                                                                )
                                                      )),
                                                0)
                                        ELSE aggr.calculated_sick_time
                                   END
                          END
                      ) AS totalsicktimeavailable ,
               CASE WHEN (   rle.Is_Carry_On_Rehire = 1
                             AND DATEDIFF(
                                             DAY ,
                                             aggr.prevWorkedDate,
                                             ISNULL(
                                                       rgp.first_start_date ,
                                                       lastWorkedDate
                                                   )
                                         ) > rle.Rehired_Days
                         ) THEN currentWorkDays
                    ELSE employeeWorkDays
               END AS employeeworkdays ,
               lastWorkedDate ,
               lastPaidDate ,
               CONVERT(
                          DECIMAL(18, 6) ,
                          CASE WHEN ( rle.Is_Carry_On_Rehire = 1
                                      AND DATEDIFF(
                                                     DAY ,
                                                     aggr.prevWorkedDate,
                                                     ISNULL(
                                                               rgp.first_start_date ,
                                                               lastWorkedDate
                                                           )
                                                 ) > rle.Rehired_Days
                                    ) THEN currentSickTimeTaken
                               ELSE totalSickTimeTaken
                          END
                      ) AS totalsicktimetaken ,
               rle.Max_Accrual_Per_Year ,
               currentTotal ,
               CONVERT(
                          DECIMAL(18, 6) ,
                          CASE WHEN ( rle.Is_Carry_On_Rehire = 1
                                      AND DATEDIFF(
                                                     DAY ,
                                                     aggr.prevWorkedDate,
                                                     ISNULL(
                                                               rgp.first_start_date ,
                                                               lastWorkedDate
                                                           )
                                                 ) > rle.Rehired_Days
                                    ) THEN 0
                               ELSE aggr.prevyearsicktimeavailable
                          END
                      ) AS prevyearsicktimeavailable ,
               CASE WHEN (   rle.employee_min_work_hours > 0
                             OR rle.employee_min_work_days > 0
                             OR rle.wait_period_days > 0
                         )
                         AND (   (   ( aggr.totalworkedhours + aggr.prevhours < rle.employee_min_work_hours ) -- min work hours
                                     OR ( aggr.employeeworkdays < rle.employee_min_work_days ) -- min work Days
                                     OR ( DATEDIFF(
                                                      DAY ,
                                                      aggr.firstworkeddate,
                                                      GETDATE()
                                                  ) < rle.wait_period_days
                                        ) --Wait period
                                 )
                                 OR (   ( rle.is_carry_on_rehire = 1 )
                                        AND rgp.dg > rle.rehired_days
                                    )
                             ) THEN -- Rehire days
                        0
                    ELSE 1
               END AS isEligible ,
               --aggr.totalWorkedHours % rle.Accrual_Min_Hours AS partialHours ,

               /*CASE WHEN maxreachedemp.Total_Sick_Time_Availble
                                                                    + maxreachedemp.prev_year_sick_time_available >= maxreachedemp.Max_Accrual_Per_Year THEN
																	0
																	ELSE
			   CASE WHEN aggr.totalWorkedHours < rle.Accrual_Min_Hours THEN
                        aggr.totalWorkedHours
                    ELSE 0
               END END AS partialHours ,*/
               0 AS partialHours ,
               CASE WHEN (   rle.Is_Carry_On_Rehire = 1
                             AND DATEDIFF(
                                             DAY ,
                                             aggr.prevWorkedDate,
                                             ISNULL(
                                                       rgp.first_start_date ,
                                                       lastWorkedDate
                                                   )
                                         ) > rle.Rehired_Days
                         ) THEN 1
                    ELSE 0
               END AS isRehire
        INTO   #tmp_final_data
        FROM   #tmp_aagrt aggr
               JOIN CapsPay.Sick_Time_Accrual_Rule rle ON rle.Rule_Id = aggr.Rule_Id
                                                          AND rle.Is_Deleted = 0
               LEFT JOIN CapsPay.Sick_Time_Accrual_Processed_Data sprocess ON aggr.clientId = sprocess.Client_Id
                                                                              AND aggr.eorEmployeeId = sprocess.Eor_Employee_Id
                                                                              AND sprocess.rule_id = aggr.Rule_Id
               LEFT JOIN #tmp_for_rehiregapcheck rgp ON aggr.eorEmployeeId = rgp.Eor_Employee_Id
                                                        AND rgp.Client_Id = aggr.clientId
                                                        AND aggr.Rule_Id = rgp.Rule_Id
               LEFT JOIN (   SELECT DISTINCT sp.Client_Id ,
                                    sp.Eor_Employee_Id ,
                                    sp.rule_id ,
                                    sp.Total_Sick_Time_Availble ,
                                    sp.Total_Sick_Time_Taken ,
                                    sp.prev_year_sick_time_available ,
                                    sr.Max_Accrual_Per_Year
                             FROM   CapsPay.Sick_Time_Accrual_Processed_History_Data_Revised sp
                                    JOIN (   SELECT   sph.Client_Id ,
                                                      sph.Eor_Employee_Id ,
                                                      sph.rule_id ,
                                                      MAX(sph.Processeed_History_Id) AS Processeed_History_Id
                                             FROM     CapsPay.Sick_Time_Accrual_Processed_History_Data_Revised sph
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
                                    JOIN CapsPay.Sick_Time_Accrual_Rule sr ON sr.Rule_Id = sp.rule_id
                         ) AS maxreachedemp ON maxreachedemp.Client_Id = aggr.clientId
                                               AND maxreachedemp.Eor_Employee_Id = aggr.eorEmployeeId
                                               AND maxreachedemp.rule_id = aggr.rule_id;

CREATE INDEX IX_#tmp_final_data_employeeaccrualid ON #tmp_final_data(employeeaccrualid)
CREATE INDEX IX_#tmp_final_data_Rule_Id ON #tmp_final_data(Rule_Id)

        -- Update Existing Processed Data
        UPDATE procData
        SET    Total_Worked_Hours = IIF(calcData.isRehire = 1 ,
                                        calcData.totalworkedhours,
                                        procData.Total_Worked_Hours
                                        + calcData.totalworkedhours) ,
               Total_Sick_Time_Availble = IIF(calcData.isrehire = 0 ,
                                              IIF(
                                                  ( procData.Total_Sick_Time_Availble
                                                    + calcData.totalsicktimeavailable
                                                  ) > calcData.Max_Accrual_Per_Year
                                                  AND calcData.Max_Accrual_Per_Year > 0 ,
                                                  calcData.Max_Accrual_Per_Year,
                                                  procData.Total_Sick_Time_Availble
                                                  + calcData.totalsicktimeavailable),
                                              calcData.totalsicktimeavailable) ,
               Total_Sick_Time_Taken = IIF(calcData.isRehire = 0 ,
                                           procData.Total_Sick_Time_Taken
                                           + calcData.totalsicktimetaken,
                                           calcData.totalsicktimetaken) ,
               prev_year_sick_time_available = IIF(calcData.isrehire = 0 ,
                                                   procData.prev_year_sick_time_available,
                                                   0) ,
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
        SET    procData.prev_year_sick_time_available = CASE WHEN calcData.isrehire = 1 THEN
                                                                 IIF(
                                                                     sr.Is_Balance_Carry_Over = 1
                                                                     AND sr.Balance_Carry_Over_Cap > 0
                                                                     AND ( calcData.totalsicktimeavailable
                                                                           - calcData.totalsicktimetaken
                                                                         ) >= sr.Balance_Carry_Over_Cap ,
                                                                     sr.Balance_Carry_Over_Cap,
                                                                     ( calcData.totalsicktimeavailable
                                                                       - calcData.totalsicktimetaken
                                                                     ))
                                                             ELSE
                                                                 IIF(
                                                                     sr.Is_Balance_Carry_Over = 1
                                                                     AND sr.Balance_Carry_Over_Cap > 0
                                                                     AND (( procData.prev_year_sick_time_available
                                                                            + calcData.totalsicktimeavailable
                                                                          )
                                                                          - calcData.totalsicktimetaken
                                                                         ) >= sr.Balance_Carry_Over_Cap ,
                                                                     sr.Balance_Carry_Over_Cap,
                                                                     (( procData.prev_year_sick_time_available
                                                                        + calcData.totalsicktimeavailable
                                                                      )
                                                                      - calcData.totalsicktimetaken
                                                                     ))
                                                        END ,
               Last_Worked_Date = IIF(
                                      calcData.lastworkeddate > procData.Last_Worked_Date ,
                                      calcData.lastworkeddate,
                                      procData.Last_Worked_Date) ,
               Last_Paid_Date = calcData.lastpaiddate ,
               Num_Worked_Days = calcData.employeeworkdays ,
               Last_Run_Date = GETDATE() ,
               Is_Eligible = calcData.iseligible ,
               tmp_id = 1
        FROM   CapsPay.Sick_Time_Accrual_Processed_Data procData
               JOIN #tmp_final_data calcData ON procData.Employee_Accrual_Id = calcData.employeeaccrualid
                                                AND calcData.employeeaccrualid IS NOT NULL
               LEFT JOIN CapsPay.Sick_Time_Accrual_Rule sr ON sr.Rule_Id = calcData.rule_id
        WHERE  procData.is_deleted = 0
               AND YEAR(calcData.lastworkeddate) = (   SELECT CASE WHEN iteration = 1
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
                                    IIF(
                                        sr.Is_Balance_Carry_Over = 1
                                        AND sr.Balance_Carry_Over_Cap > 0
                                        AND ( sickRule.totalsicktimeavailable
                                              - sickRule.totalsicktimetaken
                                            ) >= sr.Balance_Carry_Over_Cap ,
                                        sr.Balance_Carry_Over_Cap,
                                        ( sickRule.totalsicktimeavailable
                                          - sickRule.totalsicktimetaken
                                        ))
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
                           LEFT JOIN CapsPay.Sick_Time_Accrual_Rule sr ON sr.Rule_Id = sickRule.Rule_Id
                    WHERE  sickRule.employeeaccrualid IS NULL;

        SET @V_Row_Count = @V_Row_Count + @@ROWCOUNT;

        INSERT INTO CapsPay.Sick_Time_Accrual_Processed_History_Data_Revised (   Client_Id ,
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
                INSERT INTO CapsPay.Sick_Time_Accrual_Processed_History_Data_Revised (   Client_Id ,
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

GO