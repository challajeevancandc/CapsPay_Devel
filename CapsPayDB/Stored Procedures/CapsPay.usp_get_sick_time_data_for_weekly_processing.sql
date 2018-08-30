SET QUOTED_IDENTIFIER ON;

GO

SET ANSI_NULLS ON;

GO

CREATE PROCEDURE [CapsPay].[usp_get_sick_time_data_for_weekly_processing] @P_Invoice_Group_Ids VARCHAR(MAX),
                                                                          @P_Rerun_Start_Date  VARCHAR(100),
                                                                          @P_Rerun_End_Date    VARCHAR(100)
AS
    SET NOCOUNT ON;

  BEGIN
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
      DECLARE @V_Week_number INT;
      DECLARE @P_Start_Date DATETIME;
      DECLARE @P_End_Date DATETIME;
      DECLARE @P_Last_Run_Date DATETIME;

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

      IF OBJECT_ID('tempdb..#zz_hourly_cards_list') IS NOT NULL
        DROP TABLE #zz_hourly_cards_list;

      SELECT     tcg.Timecard_Header_Id,
                 tch.Batch_Id,
                 cpl.Client_Id,
                 pb.Project_Id,
                 tcg.Union_Local_Id,
                 sheet.eor_employee_id,
                 tcg.Work_Start_Date,
                 tcg.Work_End_Date,
                 tcg.Schedule_Occupation_Id,
                 tcg.Pay_Type_Code,
                 tcg.Actual_Work_Hours,
                 CASE
                   WHEN (tcg.Work_Start_Date >= sickRule.effective_date) THEN
                     tcg.Sick_Time_Hours
                   ELSE
                     0
                 END AS worked_hours,
                 tcg.Sick_Time_Hours AS total_worked_hours,
                 COALESCE(tcg.Location_Id, tch.Location_Id) AS location_id,
                 COALESCE(map.City, '') AS city,
                 loc.Zip,
                 tcg.Work_State,
                 sheet.pay_date,
                 tch.Timecard_Type_Id,
                 1 AS is_worked_hours,
                 CASE
                   WHEN (tcg.Work_Start_Date >= sickRule.effective_date) THEN
                     tcg.G_Hours
                   ELSE
                     0
                 END AS woe_worked_hours,
                 tcg.G_Hours AS woe_total_worked_hours,
                 CASE
                   WHEN (hso.Description LIKE '%EXEMPT%'
                         AND hso.Description NOT LIKE '%NON EXEMPT%') THEN
                     1
                   ELSE
                     0
                 END AS is_exempt,
                 CASE
                   WHEN pb.Batch_Type IN ('Adjustment', 'Reissue-Checks') THEN
                     1
                   ELSE
                     0
                 END is_adjustment
      INTO       #zz_hourly_cards_list
      FROM       #tmp_paysheet sheet
      INNER JOIN CapsPay.Tc_Timecard_Header tch WITH ( NOLOCK ) ON sheet.pay_sheet_id = tch.Pay_Sheet_Id
                                                                   AND tch.Is_Deleted = 0
                                                                   AND tch.Is_Sick_Time_Processed = 0
      INNER JOIN CapsPay.Tc_Timecard_Gross tcg WITH ( NOLOCK ) ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
                                                                  AND tcg.Is_Deleted = 0
      INNER JOIN CapsPay.Pa_Batch pb ON pb.Batch_Id = tch.Batch_Id
                                        AND pb.Is_Deleted = 0
      INNER JOIN CapsPay.Cl_Project cpl ON cpl.Project_Id = pb.Project_Id
                                           AND cpl.Is_Deleted = 0
      INNER JOIN CapsPay.Cl_Project_Location loc WITH ( NOLOCK ) ON loc.Project_Location_Id = COALESCE(tcg.Project_Location_Id, tch.Project_Location_Id)
                                                                    AND loc.Is_Deleted = 0
      INNER JOIN CapsPay.Pr_Pay_Type pt WITH ( NOLOCK ) ON pt.Pay_Type_Id = tcg.Pay_Type_Id
                                                           AND pt.Is_Deleted = 0
      INNER JOIN CapsPay.Em_Occupation eo WITH ( NOLOCK ) ON eo.Occupation_Id = tch.Occupation_Id
                                                             AND eo.Is_Deleted = 0
      INNER JOIN CapsPay.Hg_Schedule_Occupation hso WITH ( NOLOCK ) ON hso.Schedule_Occupation_Id = COALESCE(tcg.Schedule_Occupation_Id, eo.Schedule_Occupation_Id)
      LEFT JOIN  CapsPay.Sick_Time_City_Zip_Code_Mapping map WITH ( NOLOCK ) ON map.State = loc.State
                                                                                AND loc.Zip BETWEEN map.zip_from AND map.zip_to
                                                                                AND (tcg.Work_Start_Date >= map.effective_date)
      LEFT JOIN  #tmp_sick_accrual_rule sickRule ON sickRule.state = tcg.Work_State
                                                    AND sickRule.is_deleted = 0
                                                    AND sickrule.is_active = 1
                                                    AND sickRule.city = COALESCE(map.City, '')
      JOIN       CapsPay.Cl_Client cl ON cl.Client_Id = cpl.Client_Id
                                         AND cl.Is_Deleted = 0
      WHERE      pt.Is_Sicktime_Accrual = 1
                 AND cl.Is_Sick_Time_Accrual = 1
                 AND tch.Timecard_Type_Id != 5
                 AND YEAR(tcg.Work_Start_Date) = (SELECT CASE
                                                           WHEN iteration = 1
                                                                AND prev_data = 1 THEN
                                                             preyear
                                                           ELSE
                                                             curyear
                                                         END
                                                  FROM   #tmpyear)
                 AND loc.State IN (SELECT DISTINCT
                                          map.State
                                   FROM   #tmp_sick_accrual_rule
                                   WHERE  cl.Is_Active = 1
                                          AND cl.Is_Deleted = 0)
                 AND pt.Pay_Type NOT IN ('SICK', '91', '432', '328');

      INSERT INTO #zz_hourly_cards_list
      SELECT     tcg.Timecard_Header_Id,
                 tch.Batch_Id,
                 cpl.Client_Id,
                 pb.Project_Id,
                 tcg.Union_Local_Id,
                 sheet.eor_employee_id,
                 tcg.Work_Start_Date,
                 tcg.Work_End_Date,
                 tcg.Schedule_Occupation_Id,
                 tcg.Pay_Type_Code,
                 tcg.Actual_Work_Hours,
                 CASE
                   WHEN (tcg.Work_Start_Date >= sickRule.effective_date) THEN
                     COALESCE(tcg.Sick_Time_Hours, 0)
                   ELSE
                     0
                 END AS worked_hours,
                 COALESCE(tcg.Sick_Time_Hours, 0) AS total_worked_hours,
                 COALESCE(tcg.Location_Id, tch.Location_Id) AS location_id,
                 COALESCE(map.City, '') AS city,
                 loc.Zip,
                 tcg.Work_State,
                 sheet.pay_date,
                 tch.Timecard_Type_Id,
                 1 AS is_worked_hours,
                 CASE
                   WHEN (tcg.Work_Start_Date >= sickRule.effective_date) THEN
                     tcg.G_Hours
                   ELSE
                     0
                 END AS woe_worked_hours,
                 tcg.G_Hours AS woe_total_worked_hours,
                 CASE
                   WHEN (hso.Description LIKE '%EXEMPT%'
                         AND hso.Description NOT LIKE '%NON EXEMPT%') THEN
                     1
                   ELSE
                     0
                 END AS is_exempt,
                 CASE
                   WHEN pb.Batch_Type IN ('Adjustment', 'Reissue-Checks') THEN
                     1
                   ELSE
                     0
                 END is_adjustment
      FROM       #tmp_paysheet sheet
      INNER JOIN CapsPay.Tc_Timecard_Header tch WITH ( NOLOCK ) ON sheet.pay_sheet_id = tch.Pay_Sheet_Id
                                                                   AND tch.Is_Deleted = 0
                                                                   AND tch.Is_Sick_Time_Processed = 0
      INNER JOIN CapsPay.Tc_Timecard_Gross tcg WITH ( NOLOCK ) ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
                                                                  AND tcg.Is_Deleted = 0
                                                                  AND YEAR(tcg.Work_Start_Date) = (SELECT CASE
                                                                                                            WHEN iteration = 1
                                                                                                                 AND prev_data = 1 THEN
                                                                                                              preyear
                                                                                                            ELSE
                                                                                                              curyear
                                                                                                          END
                                                                                                   FROM   #tmpyear)
      INNER JOIN CapsPay.Pa_Batch pb ON pb.Batch_Id = tch.Batch_Id
                                        AND pb.Is_Deleted = 0
      INNER JOIN CapsPay.Cl_Project cpl ON cpl.Project_Id = pb.Project_Id
                                           AND cpl.Is_Deleted = 0
      INNER JOIN CapsPay.Cl_Project_Location loc WITH ( NOLOCK ) ON loc.Project_Location_Id = COALESCE(tcg.Project_Location_Id, tch.Project_Location_Id)
                                                                    AND loc.Is_Deleted = 0
      INNER JOIN CapsPay.Pr_Pay_Type pt WITH ( NOLOCK ) ON pt.Pay_Type_Id = tcg.Pay_Type_Id
                                                           AND pt.Is_Deleted = 0
      INNER JOIN CapsPay.Em_Occupation eo WITH ( NOLOCK ) ON eo.Occupation_Id = tch.Occupation_Id
                                                             AND eo.Is_Deleted = 0
      INNER JOIN CapsPay.Hg_Schedule_Occupation hso WITH ( NOLOCK ) ON hso.Schedule_Occupation_Id = COALESCE(tcg.Schedule_Occupation_Id, eo.Schedule_Occupation_Id)
                                                                       AND hso.Is_Deleted = 0
      LEFT JOIN  CapsPay.Sick_Time_City_Zip_Code_Mapping map WITH ( NOLOCK ) ON map.State = loc.State
                                                                                AND loc.Zip BETWEEN map.zip_from AND map.zip_to
                                                                                AND (tcg.Work_Start_Date >= map.effective_date)
      INNER JOIN #tmp_sick_accrual_rule sickRule ON sickRule.state = tcg.Work_State
                                                    AND sickRule.is_deleted = 0
                                                    AND sickrule.is_active = 1
                                                    AND sickRule.city = COALESCE(map.City, '')
      JOIN       CapsPay.Cl_Client cl ON cl.Client_Id = cpl.Client_Id
                                         AND cl.Is_Deleted = 0
      WHERE      tch.Timecard_Type_Id = 5
                 AND pt.Is_Sicktime_Accrual = 1
                 AND cl.Is_Sick_Time_Accrual = 1
                 AND YEAR(tcg.Work_Start_Date) = (SELECT CASE
                                                           WHEN iteration = 1
                                                                AND prev_data = 1 THEN
                                                             preyear
                                                           ELSE
                                                             curyear
                                                         END
                                                  FROM   #tmpyear)
                 AND loc.State IN (SELECT DISTINCT
                                          map.State
                                   FROM   #tmp_sick_accrual_rule
                                   WHERE  cl.Is_Active = 1
                                          AND cl.Is_Deleted = 0)
                 AND pt.Pay_Type NOT IN ('SICK', '91', '432', '328');

      INSERT INTO #zz_hourly_cards_list
      SELECT     tcg.Timecard_Header_Id,
                 tch.Batch_Id,
                 cpl.Client_Id,
                 pb.Project_Id,
                 tcg.Union_Local_Id,
                 sheet.eor_employee_id,
                 tcg.Work_Start_Date,
                 tcg.Work_End_Date,
                 tcg.Schedule_Occupation_Id,
                 tcg.Pay_Type_Code,
                 tcg.Actual_Work_Hours,
                 CASE
                   WHEN tcg.Work_Start_Date >= sickRule.effective_date THEN
                     tcg.Sick_Time_Hours
                   ELSE
                     0
                 END AS worked_hours,
                 tcg.Sick_Time_Hours AS total_worked_hours,
                 COALESCE(tcg.Location_Id, tch.Location_Id) AS location_id,
                 COALESCE(map.City, '') AS city,
                 loc.Zip,
                 tcg.Work_State,
                 sheet.pay_date,
                 tch.Timecard_Type_Id,
                 0 AS is_worked_hours,
                 CASE
                   WHEN (tcg.Work_Start_Date >= sickRule.effective_date) THEN
                     tcg.G_Hours
                   ELSE
                     0
                 END AS woe_worked_hours,
                 tcg.G_Hours AS woe_total_worked_hours,
                 CASE
                   WHEN ((hso.Description LIKE '%EXEMPT%'
                          AND hso.Description NOT LIKE '%NON EXEMPT%')
                          OR sheet.eor_id = 3) THEN
                     1
                   ELSE
                     0
                 END is_exempt,
                 CASE
                   WHEN pb.Batch_Type IN ('Adjustment', 'Reissue-Checks') THEN
                     1
                   ELSE
                     0
                 END is_adjustment
      FROM       #tmp_paysheet sheet
      INNER JOIN CapsPay.Tc_Timecard_Header tch WITH ( NOLOCK ) ON sheet.pay_sheet_id = tch.Pay_Sheet_Id
                                                                   AND tch.Is_Deleted = 0
                                                                   AND tch.Is_Sick_Time_Processed = 0
      INNER JOIN CapsPay.Tc_Timecard_Gross tcg WITH ( NOLOCK ) ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
                                                                  AND tcg.Is_Deleted = 0
      INNER JOIN CapsPay.Pa_Batch pb ON pb.Batch_Id = tch.Batch_Id
                                        AND pb.Is_Deleted = 0
      INNER JOIN CapsPay.Cl_Project cpl ON cpl.Project_Id = pb.Project_Id
                                           AND cpl.Is_Deleted = 0
      INNER JOIN CapsPay.Cl_Project_Location loc WITH ( NOLOCK ) ON loc.Project_Location_Id = COALESCE(tcg.Project_Location_Id, tch.Project_Location_Id)
                                                                    AND loc.Is_Deleted = 0
      INNER JOIN CapsPay.Pr_Pay_Type pt WITH ( NOLOCK ) ON pt.Pay_Type_Id = tcg.Pay_Type_Id
                                                           AND pt.Is_Deleted = 0
      INNER JOIN CapsPay.Em_Occupation eo WITH ( NOLOCK ) ON eo.Occupation_Id = tch.Occupation_Id
                                                             AND eo.Is_Deleted = 0
      INNER JOIN CapsPay.Hg_Schedule_Occupation hso WITH ( NOLOCK ) ON hso.Schedule_Occupation_Id = COALESCE(tcg.Schedule_Occupation_Id, eo.Schedule_Occupation_Id)
                                                                       AND hso.Is_Deleted = 0
      LEFT JOIN  CapsPay.Sick_Time_City_Zip_Code_Mapping map WITH ( NOLOCK ) ON map.State = loc.State
                                                                                AND loc.Zip BETWEEN map.zip_from AND map.zip_to
                                                                                AND (tcg.Work_Start_Date >= map.effective_date)
      INNER JOIN #tmp_sick_accrual_rule sickRule ON sickRule.state = tcg.Work_State
                                                    AND sickRule.is_deleted = 0
                                                    AND sickrule.is_active = 1
                                                    AND sickRule.city = COALESCE(map.City, '')
      JOIN       CapsPay.Cl_Client cl ON cl.Client_Id = cpl.Client_Id
                                         AND cl.Is_Deleted = 0
      WHERE      pt.Pay_Type IN ('SICK', '91', '432', '328', '004')
                 AND cl.Is_Sick_Time_Accrual = 1
                 AND YEAR(tcg.Work_Start_Date) = (SELECT CASE
                                                           WHEN iteration = 1
                                                                AND prev_data = 1 THEN
                                                             preyear
                                                           ELSE
                                                             curyear
                                                         END
                                                  FROM   #tmpyear)
                 AND loc.State IN (SELECT DISTINCT
                                          map.State
                                   FROM   #tmp_sick_accrual_rule
                                   WHERE  cl.Is_Active = 1
                                          AND cl.Is_Deleted = 0);

      -- Hard code for warner brothers
      UPDATE #zz_hourly_cards_list
      SET    city = ''
      WHERE  work_state = 'CA'
             AND client_id = 10057;

      IF OBJECT_ID('tempdb..#tmp_final_data') IS NOT NULL
        DROP TABLE #tmp_final_data;

      SELECT t.Timecard_Header_Id,
             t.Batch_Id,
             t.Client_Id,
             t.Project_Id,
             t.Union_Local_Id,
             t.Eor_Employee_Id,
             t.Work_Start_Date,
             t.Work_End_Date,
             ISNULL(LAG(t.Work_End_Date)
                      OVER (
                        PARTITION BY t.Eor_Employee_Id
                        ORDER BY t.Work_End_Date ), t.Work_Start_Date) AS prev_work_end_date,
             DATEDIFF(DAY, ISNULL(LAG(t.Work_End_Date)
                                    OVER (
                                      PARTITION BY t.Eor_Employee_Id
                                      ORDER BY t.Work_End_Date ), t.Work_Start_Date), t.Work_Start_Date) AS daysgap,
             ROW_NUMBER()
               OVER (
                 PARTITION BY t.Eor_Employee_Id
                 ORDER BY t.Work_End_Date ) AS rownum,
             t.Schedule_Occupation_Id,
             t.Pay_Type_Code,
             t.Actual_Work_Hours,
             t.worked_hours,
             t.total_worked_hours,
             t.location_id,
             t.city,
             t.Zip,
             t.Work_State,
             t.Pay_Date,
             t.Timecard_Type_Id,
             t.is_worked_hours,
             sa.rehired_days,
             sa.is_carry_on_rehire,
             0 AS is_delete
      INTO   #tmp_final_data
      FROM   #zz_hourly_cards_list t
      JOIN   #tmp_sick_accrual_rule sa ON t.Work_State = sa.state
                                          AND sa.city = t.city
                                          AND sa.is_active = 1
                                          AND sa.is_deleted = 0;

      IF OBJECT_ID('tempdb..#empmaxrecord') IS NOT NULL
        DROP TABLE #empmaxrecord;

      SELECT mr.Eor_Employee_Id,
             t.rownum
      INTO   #empmaxrecord
      FROM   #tmp_final_data t
      JOIN   (SELECT eor_employee_id,
                     MAX(rownum) AS maxrownum
              FROM   #tmp_final_data
              GROUP  BY
               eor_employee_id) AS mr ON mr.Eor_Employee_Id = t.Eor_Employee_Id
      WHERE  t.daysgap >= t.rehired_days
             AND t.is_carry_on_rehire = 1
             AND t.rehired_days > 0
             AND t.is_worked_hours = 1;

      UPDATE T
      SET    t.is_delete = 1
      FROM   #tmp_final_data t
             INNER JOIN #empmaxrecord e ON t.Eor_Employee_Id = e.Eor_Employee_Id
      WHERE  t.rownum < e.rownum;

      IF OBJECT_ID('tempdb..#zz_hourly_cards_list_final') IS NOT NULL
        DROP TABLE #zz_hourly_cards_list_final;

      SELECT     t1.Client_Id,
                 t1.Eor_Employee_Id,
                 MIN(t1.Work_Start_Date) AS work_start_date,
                 MAX(t1.Work_End_Date) AS work_end_date,
                 SUM(CASE
                       WHEN t1.is_worked_hours = 1 THEN
                         t1.total_worked_hours
                       ELSE
                         0
                     END) AS total_worked_hours,
                 SUM(CASE
                       WHEN t1.is_worked_hours = 1 THEN
                         t1.worked_hours
                       ELSE
                         0
                     END) AS worked_hours,
                 SUM(CASE
                       WHEN t1.is_worked_hours = 0 THEN
                         t1.worked_hours
                       ELSE
                         0
                     END) AS sick_time_applied_hours,
                 t1.Work_State,
                 t1.city,
                 MAX(t1.Pay_Date) AS pay_date
      INTO       #zz_hourly_cards_list_final
      FROM       #tmp_final_data t1
      INNER JOIN #tmp_sick_accrual_rule t2 ON COALESCE(t2.city, '') = COALESCE(t1.city, '')
                                              AND t1.Work_State = t2.state
                                              AND t2.is_deleted = 0
                                              AND t2.is_active = 1
      WHERE      t1.is_delete = 0
      GROUP      BY
        t1.Client_Id,
        t1.Eor_Employee_Id,
        t1.Work_State,
        t1.city;

      IF EXISTS (SELECT 1
                 FROM   #tmp_final_data tcf
                 JOIN   CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.Timecard_Header_Id = tcf.Timecard_Header_Id
                                                                      AND tcha.Is_Deleted = 0
                 WHERE  ISNULL(tcha.Is_Negative_Adjustment, 0) = 1)
        BEGIN
            UPDATE Zf
            SET    zf.work_end_date = a.Work_End_Date
            FROM   #zz_hourly_cards_list_final zf
                   JOIN (SELECT     tcf.Client_Id,
                                    tcf.Eor_Employee_Id,
                                    MAX(tcf.Work_End_Date) AS Work_End_Date,
                                    tcf.Work_State,
                                    tcf.city
                         FROM       #tmp_final_data tcf
                         LEFT JOIN  CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.Timecard_Header_Id = tcf.Timecard_Header_Id
                                                                                  AND tcha.Is_Deleted = 0
                         INNER JOIN #tmp_sick_accrual_rule t2 ON COALESCE(t2.city, '') = COALESCE(tcf.city, '')
                                                                 AND tcf.Work_State = t2.state
                                                                 AND t2.is_deleted = 0
                                                                 AND t2.is_active = 1
                         WHERE      ISNULL(tcha.Is_Negative_Adjustment, 0) = 0
                         GROUP      BY
                          tcf.Client_Id,
                          tcf.Eor_Employee_Id,
                          tcf.Work_State,
                          tcf.city) AS a ON a.Client_Id = zf.Client_Id
                                            AND a.Eor_Employee_Id = zf.Eor_Employee_Id
                                            AND a.Work_State = zf.Work_State
                                            AND ISNULL(a.city, '') = ISNULL(zf.city, '');
        END;

      SET @V_Week_number = (SELECT DATEPART(wk, (SELECT MIN(pay_date)
                                                 FROM   #zz_hourly_cards_list_final)));

      SELECT MIN(wdata.first_worked_date) AS work_start_date,
             wdata.Eor_Employee_Id,
             wdata.Client_Id,
             wdata.Work_State,
             wdata.City
      INTO   #tmp_prev_work_start_date
      FROM   CapsPay.Sick_Time_Accrual_Caps_Weekly_Data wdata
      JOIN   #zz_hourly_cards_list_final fdata ON wdata.Eor_Employee_Id = fdata.Eor_Employee_Id
                                                  AND wdata.Client_Id = fdata.Client_Id
                                                  AND wdata.Work_State = fdata.Work_State
                                                  AND (wdata.City = fdata.city
                                                        OR wdata.City = '')
                                                  AND wdata.is_deleted = 0
      GROUP  BY
        wdata.Eor_Employee_Id,
        wdata.Client_Id,
        wdata.Work_State,
        wdata.City;

      UPDATE Pws
      SET    pws.work_start_date = fempwd.work_start_date
      FROM   #first_work_date_empwd fempwd
             JOIN #tmp_prev_work_start_date pws ON fempwd.client_id = pws.Client_Id
                                                   AND fempwd.eor_employee_id = pws.Eor_Employee_Id
                                                   AND fempwd.work_state = pws.Work_State
                                                   AND fempwd.city = pws.City
      WHERE  pws.work_start_date != fempwd.work_start_date

      SELECT client_id,
             eor_employee_id,
             work_state,
             city,
             SUM(a.numberOfWorkDays) AS numberOfWorkDays,
             SUM(totalnumberofworkdays) AS totalNumberOfWorkDays
      INTO   #empdays
      FROM   (SELECT client_id,
                     eor_employee_id,
                     CASE
                       WHEN YEAR(work_start_date) = (SELECT DISTINCT
                                                            CASE
                                                              WHEN iteration = 1
                                                                   AND prev_data = 1 THEN
                                                                preyear
                                                              ELSE
                                                                curyear
                                                            END
                                                     FROM   #tmpyear) THEN
                         a.numberOfWorkDays
                       ELSE
                         0
                     END AS numberOfWorkDays,
                     totalnumberofworkdays AS totalNumberOfWorkDays,
                     work_state,
                     city
              FROM   #employee_work_days_final
              WHERE  is_deleted = 0) AS a
      GROUP  BY
        client_id,
        eor_employee_id,
        work_state,
        city;

      SELECT     DISTINCT
                 t1.Client_Id,
                 t1.Eor_Employee_Id,
                 t1.Work_State,
                 t1.city,
                 t1.worked_hours,
                 t1.sick_time_applied_hours,
                 t1.work_end_date,
                 ee.Eor_Hire_Date,
                 t1.pay_date,
                 t2.number_of_employees,
                 COALESCE(t3.numberOfWorkDays, 0) AS numberOfWorkDays,
                 COALESCE(t3.totalNumberOfWorkDays, 0) AS totalNumberOfWorkDays,
                 ISNULL(IIF(t1.work_start_date < prev.work_start_date, t1.work_start_date, prev.work_start_date), t1.work_start_date) AS first_worked_date,
                 @V_Week_number AS Processed_Week_Number,
                 t1.total_worked_hours,
                 CONVERT(DATE, NULL) AS Rehired_Date
      INTO       #tmp_weekly_final_data
      FROM       #zz_hourly_cards_list_final t1
      INNER JOIN CapsPay.Eo_Eor_Employee ee WITH ( NOLOCK ) ON ee.Eor_Employee_Id = t1.Eor_Employee_Id
      INNER JOIN (SELECT     ig.Client_Id AS client_id,
                             COUNT(DISTINCT sheet.Eor_Employee_Id) number_of_employees
                  FROM       CapsPay.Ps_Pay_Sheet sheet
                  INNER JOIN CapsPay.Pr_Invoice_Group ig WITH ( NOLOCK ) ON ig.Invoice_Group_Id = sheet.Invoice_Group_Id
                  WHERE      sheet.Is_Deleted = 0
                             AND ig.Is_Deleted = 0
                             AND sheet.Pay_Date >= '2014-01-01'
                  GROUP      BY
                   ig.Client_Id) t2 ON t2.client_id = t1.Client_Id
      LEFT JOIN  #tmp_prev_work_start_date AS prev ON prev.Eor_Employee_Id = t1.Eor_Employee_Id
                                                      AND prev.Client_Id = t1.Client_Id
                                                      AND prev.Work_State = t1.Work_State
                                                      AND prev.City = t1.city
      LEFT JOIN  #empdays t3 ON t3.client_id = t1.Client_Id
                                AND t3.eor_employee_id = t1.Eor_Employee_Id
                                AND t1.Work_State = t3.work_state
                                AND ISNULL(t1.city, '') = ISNULL(t3.city, '')
      WHERE      ee.Is_Deleted = 0;

      UPDATE Rg
      SET    rg.first_start_date = zf.work_start_date,
             rg.dg = ISNULL(DATEDIFF(DAY, Rg.last_worked_date, zf.work_start_date), 1)
      FROM   #tmp_for_rehiregapcheck rg
             JOIN #zz_hourly_cards_list_final zf ON zf.Client_Id = rg.client_id
                                                    AND zf.Eor_Employee_Id = rg.eor_employee_id
             JOIN #tmp_sick_accrual_rule sr ON sr.state = zf.Work_State
                                               AND sr.city = zf.city
                                               AND sr.rule_id = rg.rule_id
                                               AND sr.is_deleted = 0
                                               AND sr.is_active = 1
      WHERE  YEAR(first_start_date) != (SELECT CASE
                                                 WHEN iteration = 1
                                                      AND prev_data = 1 THEN
                                                   preyear
                                                 ELSE
                                                   curyear
                                               END
                                        FROM   #tmpyear);

  ;
      WITH lwdcheck
           AS (SELECT sw.Client_Id,
                      sw.Eor_Employee_Id,
                      sr.rule_id,
                      MAX(sw.Last_Worked_Date) AS Last_Worked_Date
               FROM   CapsPay.Sick_Time_Accrual_Caps_Weekly_Data sw
               JOIN   #tmp_sick_accrual_rule sr ON sr.city = sw.City
                                                   AND sr.state = sw.Work_State
                                                   AND sr.is_active = 1
                                                   AND sr.is_deleted = 0
               JOIN   #tmp_for_rehiregapcheck rg ON rg.client_id = sw.Client_Id
                                                    AND rg.eor_employee_id = sw.Eor_Employee_Id
                                                    AND rg.rule_id = sr.rule_id
               GROUP  BY
                sw.Client_Id,
                sw.Eor_Employee_Id,
                sr.rule_id)
      UPDATE Org
      SET    org.last_worked_date = a.Last_Worked_Date,
             org.dg = ISNULL(DATEDIFF(DAY, a.Last_Worked_Date, Org.first_start_date), 1)
      FROM   #tmp_for_rehiregapcheck org
             JOIN (SELECT sw.Client_Id,
                          sw.Eor_Employee_Id,
                          sw.rule_id,
                          sw.Last_Worked_Date AS Last_Worked_Date
                   FROM   lwdcheck sw
                   JOIN   #tmp_for_rehiregapcheck rg ON rg.client_id = sw.Client_Id
                                                        AND rg.eor_employee_id = sw.Eor_Employee_Id
                                                        AND rg.rule_id = sw.rule_id
                   WHERE  sw.Last_Worked_Date != rg.last_worked_date
                          AND NOT EXISTS (SELECT 1
                                          FROM   #tmpyear
                                          WHERE  iteration = 1
                                                 AND prev_data = 1)) AS a ON org.client_id = a.Client_Id
                                                                             AND org.eor_employee_id = a.Eor_Employee_Id
                                                                             AND org.rule_id = a.rule_id;

      UPDATE Wf
      SET    wf.first_worked_date = fempwd.work_start_date
      FROM   #tmp_weekly_final_data wf
             JOIN #first_work_date_empwd fempwd ON fempwd.client_id = wf.Client_Id
                                                   AND wf.Eor_Employee_Id = fempwd.eor_employee_id
                                                   AND wf.Work_State = fempwd.work_state
                                                   AND wf.city = fempwd.city

      IF OBJECT_ID('tempdb..#tmp_sick_time_accrual_caps_weekly_data') IS NOT NULL
        DROP TABLE #tmp_sick_time_accrual_caps_weekly_data

      SELECT     t1.Client_Id,
                 t1.Eor_Employee_Id,
                 t1.Work_State,
                 sickRule.city,
                 t1.worked_hours,
                 t1.sick_time_applied_hours,
                 t1.work_end_date,
                 t1.Eor_Hire_Date,
                 CONVERT(DATE, NULL) AS rehire_date,
                 t1.pay_date,
                 t1.number_of_employees,
                 t1.numberOfWorkDays,
                 t1.totalNumberOfWorkDays,
                 FORMAT(GETDATE(), 'yyyy-MM-dd') AS last_run_date,
                 0 AS is_processed,
                 t1.first_worked_date,
                 t1.Processed_Week_Number,
                 t1.total_worked_hours,
                 sickRule.rule_id
      INTO       #tmp_sick_time_accrual_caps_weekly_data
      FROM       #tmp_weekly_final_data t1
      INNER JOIN #tmp_sick_accrual_rule sickRule ON sickRule.state = t1.Work_State
                                                    AND (ISNULL(sickRule.city, '') = ISNULL(t1.city, '')
                                                          OR ISNULL(sickRule.city, '') = '')
                                                    AND sickRule.is_active = 1
                                                    AND sickRule.is_deleted = 0;

      UPDATE Sw
      SET    sw.totalNumberOfWorkDays = empd.totalNumberOfWorkDays
      FROM   #tmp_sick_time_accrual_caps_weekly_data sw
             JOIN #empdays empd ON sw.Client_Id = empd.client_id
                                   AND sw.Eor_Employee_Id = empd.eor_employee_id
                                   AND sw.Work_State = empd.work_state
                                   AND sw.city = empd.city
      WHERE  empd.city = ''
             AND sw.Work_State = 'CA'
             AND sw.totalNumberOfWorkDays != empd.totalNumberOfWorkDays

      INSERT INTO CapsPay.Sick_Time_Accrual_Caps_Weekly_Data
                  (client_id,
                   eor_employee_id,
                   work_state,
                   city,
                   worked_hours,
                   sick_time_applied_hours,
                   last_worked_date,
                   hire_date,
                   rehire_date,
                   last_paid_date,
                   client_employee_count,
                   employee_work_days,
                   last_run_date,
                   is_processed,
                   first_worked_date,
                   processed_week_number,
                   total_worked_hours,
                   total_worked_days)
      SELECT client_id,
             eor_employee_id,
             work_state,
             city,
             worked_hours,
             sick_time_applied_hours,
             work_end_date,
             eor_hire_date,
             rehire_date,
             pay_date,
             number_of_employees,
             numberofworkdays,
             last_run_date,
             is_processed,
             first_worked_date,
             processed_week_number,
             total_worked_hours,
             totalnumberofworkdays
      FROM   #tmp_sick_time_accrual_caps_weekly_data;
  END;

GO 
