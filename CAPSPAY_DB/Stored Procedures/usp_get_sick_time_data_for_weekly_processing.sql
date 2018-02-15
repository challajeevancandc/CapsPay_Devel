SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO

CREATE PROCEDURE [CapsPay].[usp_get_sick_time_data_for_weekly_processing]
    @P_Invoice_Group_Ids VARCHAR(MAX) ,
    @P_Rerun_Start_Date VARCHAR(100) ,
    @P_Rerun_End_Date VARCHAR(100)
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




        /*
      IF (@P_Invoice_Group_Ids IS NOT NULL
          AND EXISTS (SELECT *
                      FROM   #tmp_tch_id
                      WHERE  is_sick_time_processed = 1))
          OR (@P_Start_Date IS NOT NULL
              AND @P_Invoice_Group_Ids IS NULL)
        BEGIN
            DECLARE @V_Row_Count INT = 0
            DECLARE @V_Hist_Count INT = 0

			

            UPDATE Ps
            SET    is_sick_time_processed = 1
            FROM   #tmp_paysheet ps
                   JOIN #tmp_tch_id tch ON ps.invoice_group_id = tch.invoice_group_id
                                           AND tch.is_sick_time_processed = 1




            SELECT DISTINCT
                   ps.eor_employee_id,
                   invg.client_id,
                   pdata.rule_id,
                   pdata.work_state,
                   pdata.city,
                   pdata.last_paid_date,
                   pdata.employee_accrual_id
            INTO   #tmp_processed_data
            FROM   #tmp_paysheet ps
            JOIN   CapsPay.Pr_Invoice_Group invg ON invg.invoice_group_id = ps.invoice_group_id
                                                    AND invg.is_deleted = 0
                                                    AND ps.is_sick_time_processed = 1
            JOIN   CapsPay.Tc_Timecard_Header tch ON tch.eor_employee_id = ps.eor_employee_id
                                                     AND tch.pay_sheet_id = ps.pay_sheet_id
                                                     AND tch.is_deleted = 0
                                                     AND tch.is_sick_time_processed = 1
            JOIN   CapsPay.Tc_Timecard_Gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                    AND tcg.is_deleted = 0
            JOIN   CapsPay.Sick_Time_Accrual_Processed_Data pdata ON pdata.eor_employee_id = ps.eor_employee_id
                                                                     AND pdata.client_id = invg.client_id
                                                                     AND pdata.work_state = tcg.work_state
                                                                     AND pdata.last_paid_date = ps.pay_date


            SELECT DISTINCT
                   hdata.processeed_history_id,
                   hdata.eor_employee_id,
                   hdata.client_id,
                   hdata.rule_id,
                   hdata.work_state,
                   hdata.city,
                   MAX(hdata.last_paid_date) AS last_paid_date,
                   row_number()
                     OVER(
                       PARTITION BY hdata.eor_employee_id, hdata.client_id, hdata.rule_id, hdata.work_state, hdata.city
                       ORDER BY processeed_history_id DESC) AS rowNumber
            INTO   #tmp_old_data
            FROM   CapsPay.Sick_Time_Accrual_Processed_History_Data hdata
            JOIN   #tmp_processed_data pdata ON pdata.eor_employee_id = hdata.eor_employee_id
                                                AND hdata.last_paid_date <= pdata.last_paid_date
                                                AND pdata.client_id = hdata.client_id
                                                AND pdata.rule_id = hdata.rule_id
                                                AND pdata.work_state = hdata.work_state
                                                AND isnull(pdata.city, '') = isnull(hdata.city, '')
            WHERE  hdata.is_deleted = 0
            GROUP  BY
              hdata.eor_employee_id,
              hdata.client_id,
              hdata.rule_id,
              hdata.work_state,
              hdata.city,
              hdata.processeed_history_id

			  

            SET @V_Hist_Count = (SELECT COUNT(*)
                                 FROM   #tmp_old_data)

            SELECT *
            INTO   #tmp_history_data
            FROM   #tmp_old_data
            WHERE  ((1 = (CASE
                            WHEN @V_Hist_Count > 1
                                 AND rownumber = 2 THEN
                              1
                            ELSE
                              0
                          END)
                     AND @P_Invoice_Group_Ids IS NOT NULL)
                     OR (@P_Invoice_Group_Ids IS NULL
                         AND last_paid_date >= @P_Start_Date))

            IF NOT EXISTS (SELECT *
                           FROM   #tmp_history_data)
              BEGIN
                  UPDATE hdata
                  SET    hdata.Is_Deleted = 1
                  FROM   #tmp_processed_data tmpdata
                         JOIN CapsPay.Sick_Time_Accrual_Processed_Data pdata ON pdata.employee_accrual_id = tmpdata.employee_accrual_id
                                                                                AND pdata.is_deleted = 0
                         JOIN CapsPay.Sick_Time_Accrual_Processed_History_Data hdata ON pdata.eor_employee_id = hdata.eor_employee_id
                                                                                        AND hdata.last_paid_date = pdata.last_paid_date
                                                                                        AND pdata.client_id = hdata.client_id
                                                                                        AND pdata.rule_id = hdata.rule_id
                                                                                        AND pdata.work_state = hdata.work_state
                                                                                        AND pdata.total_worked_hours = hdata.total_worked_hours
                                                                                        AND hdata.total_sick_time_availble = pdata.total_sick_time_availble
                                                                                        AND hdata.total_sick_time_taken = pdata.total_sick_time_taken
                                                                                        AND hdata.last_run_date = pdata.last_run_date
                                                                                        --AND hdata.processed_week_number = pdata.processed_week_number
                                                                                        AND ISNULL(pdata.city, '') = ISNULL(hdata.city, '')
                  WHERE  hdata.is_deleted = 0
              END

            UPDATE pdata
            SET    pdata.Total_Worked_Hours = isnull(hdata.total_worked_hours, 0),
                   pdata.Total_Sick_Time_Availble = isnull(hdata.total_sick_time_availble, 0),
                   pdata.Total_Sick_Time_Taken = isnull(hdata.total_sick_time_taken, 0),
                   pdata.Last_Worked_Date = hdata.last_worked_date,
                   pdata.Last_Paid_Date = hdata.last_paid_date,
                   pdata.Last_Run_Date = isnull(hdata.last_run_date, GETDATE()),
                   pdata.Num_Worked_Days = isnull(hdata.num_worked_days, 0),
                   pdata.Is_Eligible = isnull(hdata.is_eligible, 0),
                   pdata.prev_year_sick_time_available = isnull(hdata.prev_year_sick_time_available, 0),
                   pdata.partial_hours = isnull(hdata.partial_hours, 0),
                   is_deleted = (CASE
                                   WHEN hdata.processeed_history_id IS NULL THEN
                                     1
                                   ELSE
                                     0
                                 END)
            FROM   CapsPay.Sick_Time_Accrual_Processed_Data pdata
                   JOIN #tmp_processed_data tpdata ON tpdata.employee_accrual_id = pdata.employee_accrual_id
                   LEFT JOIN #tmp_history_data thdata ON thdata.eor_employee_id = tpdata.eor_employee_id
                                                         AND thdata.rule_id = pdata.rule_id
                                                         AND thdata.client_id = tpdata.client_id
                                                         AND thdata.work_state = tpdata.work_state
                                                         AND thdata.city = tpdata.city
                   LEFT JOIN CapsPay.Sick_Time_Accrual_Processed_History_Data hdata ON hdata.processeed_history_id = thdata.processeed_history_id
                                                                                       AND hdata.is_deleted = 0
                                                                                       AND ((@P_Invoice_Group_Ids IS NULL
                                                                                             AND hdata.last_paid_date <= @P_Start_Date)
                                                                                             OR @P_Invoice_Group_Ids IS NOT NULL)
				WHERE NOT EXISTS(SELECT 1 FROM #tmpyear WHERE iteration=1 AND prev_data=1)
				
            SET @V_Row_Count = @@ROWCOUNT

            IF @V_Row_Count > 0
              BEGIN		  

                  UPDATE tch
                  SET    tch.Is_Sick_Time_Processed = 0
                  FROM   CapsPay.Tc_Timecard_Header tch
                         JOIN #tmp_tch_id tmp ON tmp.timecard_header_id = tch.timecard_header_id
                  WHERE  tmp.is_sick_time_processed = 1
                         AND tch.is_deleted = 0

                  UPDATE hdata
                  SET    Is_Deleted = 1
                  FROM   CapsPay.Sick_Time_Accrual_Processed_History_Data hdata
                         JOIN #tmp_old_data hdt ON hdt.processeed_history_id = hdata.processeed_history_id
                         INNER JOIN #tmp_history_data tmp ON tmp.eor_employee_id = hdata.eor_employee_id
                  WHERE  hdata.is_deleted = 0
                         AND ((@P_Invoice_Group_Ids IS NULL
                               AND hdt.last_paid_date BETWEEN @P_Start_Date AND @P_End_Date)
                               OR (@P_Invoice_Group_Ids IS NOT NULL
                                   AND isnull(hdt.rownumber, 0) = 1))

                  UPDATE wdata
                  SET    wdata.Is_Deleted = 1
                  FROM   CapsPay.Sick_Time_Accrual_Processed_Data sdata
                         JOIN #tmp_processed_data pdata ON pdata.employee_accrual_id = sdata.employee_accrual_id
                         JOIN CapsPay.Sick_Time_Accrual_Caps_Weekly_Data wdata ON sdata.eor_employee_id = wdata.eor_employee_id
                                                                                  AND sdata.last_paid_date = wdata.last_paid_date
                                                                                  --AND (sdata.last_paid_date = wdata.last_paid_date OR (sdata.last_paid_date IS NULL AND sdata.Is_Deleted = 1)) 
                                                                                  AND sdata.client_id = wdata.client_id
                                                                                  AND sdata.work_state = wdata.work_state
                                                                                  AND sdata.city = wdata.city
                                                                                  AND wdata.last_run_date = sdata.last_run_date
              END
        END
*/
        IF OBJECT_ID('tempdb..#zz_hourly_cards_list') IS NOT NULL
            DROP TABLE #zz_hourly_cards_list;

        SELECT tcg.Timecard_Header_Id ,
               tch.Batch_Id ,
               cpl.Client_Id ,
               pb.Project_Id ,
               tcg.Union_Local_Id ,
               sheet.Eor_Employee_Id ,
               tcg.Work_Start_Date ,
               tcg.Work_End_Date ,
               tcg.Schedule_Occupation_Id ,
               tcg.Pay_Type_Code ,
               tcg.Actual_Work_Hours ,
               CASE WHEN (( tcg.Work_Start_Date >= sickRule.Effective_Date ))
                         AND (   tch.Rate_Units = 'H'
                                 OR hso.Description NOT LIKE '%EXEMPT%'
                             ) THEN tcg.G_Hours
                    WHEN (( tcg.Work_Start_Date >= sickRule.Effective_Date ))
                         AND (   tch.Rate_Units = 'D'
                                 OR tch.Rate_Units = 'W'
                             )
                         AND (   tcg.G_Hours = 1
                                 OR tcg.G_Hours = -1
                             )
                         AND hso.Description LIKE '%EXEMPT%' THEN
                        tcg.G_Hours * 8
                    WHEN (( tcg.Work_Start_Date >= sickRule.Effective_Date )) THEN
                        tcg.G_Hours
                    ELSE 0
               END AS worked_hours ,
               CASE WHEN (   tch.Rate_Units = 'H'
                             OR hso.Description NOT LIKE '%EXEMPT%'
                         ) THEN tcg.G_Hours
                    WHEN (   tch.Rate_Units = 'D'
                             OR tch.Rate_Units = 'W'
                         )
                         AND (   tcg.G_Hours = 1
                                 OR tcg.G_Hours = -1
                             )
                         AND hso.Description LIKE '%EXEMPT%' THEN
                        tcg.G_Hours * 8
                    ELSE tcg.G_Hours
               END AS total_worked_hours ,
               COALESCE(tcg.Location_Id, tch.Location_Id) AS location_id ,
               COALESCE(map.City, '') AS city ,
               loc.Zip ,
               tcg.Work_State ,
               sheet.Pay_Date ,
               tch.Timecard_Type_Id ,
               1 AS is_worked_hours
        INTO   #zz_hourly_cards_list
        FROM   #tmp_paysheet sheet
               INNER JOIN CapsPay.Tc_Timecard_Header tch WITH ( NOLOCK ) ON sheet.Pay_Sheet_Id = tch.Pay_Sheet_Id
                                                                            AND tch.Is_Deleted = 0
                                                                            AND tch.Is_Sick_Time_Processed = 0
               INNER JOIN CapsPay.Tc_Timecard_Gross tcg WITH ( NOLOCK ) ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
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
               INNER JOIN CapsPay.Pr_Pay_Type pt WITH ( NOLOCK ) ON pt.Pay_Type_Id = tcg.Pay_Type_Id
                                                                    AND pt.Is_Deleted = 0
               INNER JOIN CapsPay.Em_Occupation eo WITH ( NOLOCK ) ON eo.Occupation_Id = tch.Occupation_Id
                                                                      AND eo.Is_Deleted = 0
               INNER JOIN CapsPay.Hg_Schedule_Occupation hso WITH ( NOLOCK ) ON hso.Schedule_Occupation_Id = COALESCE(tcg.Schedule_Occupation_Id, eo.Schedule_Occupation_Id)
               LEFT JOIN CapsPay.Sick_Time_City_Zip_Code_Mapping map WITH ( NOLOCK ) ON map.State = loc.State
                                                                                        AND loc.Zip
                                                                                        BETWEEN map.zip_from AND map.zip_to
                                                                                        AND ( tcg.Work_Start_Date >= map.effective_date )
               LEFT JOIN CapsPay.Sick_Time_Accrual_Rule sickRule ON sickRule.State = tcg.Work_State
                                                                    AND sickRule.Is_Deleted = 0
                                                                    AND sickRule.City = COALESCE(map.City, '')
        WHERE  pt.Is_Sicktime_Accrual = 1
               AND cpl.Is_Sick_Time_Accrual = 1
               AND tch.Timecard_Type_Id != 5
               AND YEAR(tcg.Work_Start_Date) = (   SELECT CASE WHEN iteration = 1
                                                                    AND prev_data = 1 THEN
                                                                   preyear
                                                               ELSE curyear
                                                          END
                                                   FROM   #tmpyear
                                               )
               AND loc.State IN (   SELECT DISTINCT State
                                    FROM   CapsPay.Sick_Time_Accrual_Rule
                                    WHERE  Is_Active = 1
                                           AND Is_Deleted = 0
                                )
               AND pt.Pay_Type NOT IN ( 'SICK', '91', '432', '328' );

        INSERT INTO #zz_hourly_cards_list
                    SELECT tcg.Timecard_Header_Id ,
                           tch.Batch_Id ,
                           cpl.Client_Id ,
                           pb.Project_Id ,
                           tcg.Union_Local_Id ,
                           sheet.Eor_Employee_Id ,
                           tcg.Work_Start_Date ,
                           tcg.Work_End_Date ,
                           tcg.Schedule_Occupation_Id ,
                           tcg.Pay_Type_Code ,
                           tcg.Actual_Work_Hours ,
                           CASE WHEN (( tcg.Work_Start_Date >= sickRule.Effective_Date )) THEN
                                    COALESCE(tcg.Sick_Time_Hours, 0)
                                ELSE 0
                           END AS worked_hours ,
                           COALESCE(tcg.Sick_Time_Hours, 0) AS total_worked_hours ,
                           COALESCE(tcg.Location_Id, tch.Location_Id) AS location_id ,
                           COALESCE(map.City, '') AS city ,
                           loc.Zip ,
                           tcg.Work_State ,
                           sheet.Pay_Date ,
                           tch.Timecard_Type_Id ,
                           1 AS is_worked_hours
                    FROM   #tmp_paysheet sheet
                           INNER JOIN CapsPay.Tc_Timecard_Header tch WITH ( NOLOCK ) ON sheet.Pay_Sheet_Id = tch.Pay_Sheet_Id
                                                                                        AND tch.Is_Deleted = 0
                                                                                        AND tch.Is_Sick_Time_Processed = 0
                           INNER JOIN CapsPay.Tc_Timecard_Gross tcg WITH ( NOLOCK ) ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
                                                                                       AND tcg.Is_Deleted = 0
                                                                                       AND YEAR(tcg.Work_Start_Date) = (   SELECT CASE WHEN iteration = 1
                                                                                                                                            AND prev_data = 1 THEN
                                                                                                                                           preyear
                                                                                                                                       ELSE
                                                                                                                                           curyear
                                                                                                                                  END
                                                                                                                           FROM   #tmpyear
                                                                                                                       )
                           INNER JOIN CapsPay.Pa_Batch pb ON pb.Batch_Id = tch.Batch_Id
                                                             AND pb.Is_Deleted = 0
                           INNER JOIN CapsPay.Cl_Project cpl ON cpl.Project_Id = pb.Project_Id
                                                                AND cpl.Is_Deleted = 0
                           INNER JOIN CapsPay.Em_Project_Employee epe ON epe.Project_Employee_Id = tch.Project_Employee_Id
                                                                         AND epe.Is_Deleted = 0
                           INNER JOIN CapsPay.Cl_Project_Location loc WITH ( NOLOCK ) ON loc.Project_Id = epe.Project_Id
                                                                                         AND loc.Project_Location_Id = COALESCE(tcg.Project_Location_Id, tch.Project_Location_Id)
                                                                                         AND loc.Is_Deleted = 0
                           INNER JOIN CapsPay.Pr_Pay_Type pt WITH ( NOLOCK ) ON pt.Pay_Type_Id = tcg.Pay_Type_Id
                                                                                AND pt.Is_Deleted = 0
                           INNER JOIN CapsPay.Em_Occupation eo WITH ( NOLOCK ) ON eo.Occupation_Id = tch.Occupation_Id
                                                                                  AND eo.Is_Deleted = 0
                           INNER JOIN CapsPay.Hg_Schedule_Occupation hso WITH ( NOLOCK ) ON hso.Schedule_Occupation_Id = COALESCE(tcg.Schedule_Occupation_Id, eo.Schedule_Occupation_Id)
                                                                                            AND hso.Is_Deleted = 0
                           LEFT JOIN CapsPay.Sick_Time_City_Zip_Code_Mapping map WITH ( NOLOCK ) ON map.State = loc.State
                                                                                                    AND loc.Zip
                                                                                                    BETWEEN map.zip_from AND map.zip_to
                                                                                                    AND ( tcg.Work_Start_Date >= map.effective_date )
                           INNER JOIN CapsPay.Sick_Time_Accrual_Rule sickRule ON sickRule.State = tcg.Work_State
                                                                                 AND sickRule.Is_Deleted = 0
                                                                                 AND sickRule.City = COALESCE(map.City, '')
                    WHERE  tch.Timecard_Type_Id = 5
                           AND pt.Is_Sicktime_Accrual = 1
                           AND cpl.Is_Sick_Time_Accrual = 1
                           AND YEAR(tcg.Work_Start_Date) = (   SELECT CASE WHEN iteration = 1
                                                                                AND prev_data = 1 THEN
                                                                               preyear
                                                                           ELSE
                                                                               curyear
                                                                      END
                                                               FROM   #tmpyear
                                                           )
                           AND loc.State IN (   SELECT DISTINCT State
                                                FROM   CapsPay.Sick_Time_Accrual_Rule
                                                WHERE  Is_Active = 1
                                                       AND Is_Deleted = 0
                                            )
                           AND pt.Pay_Type NOT IN ( 'SICK', '91', '432', '328' );

        INSERT INTO #zz_hourly_cards_list
                    SELECT tcg.Timecard_Header_Id ,
                           tch.Batch_Id ,
                           cpl.Client_Id ,
                           pb.Project_Id ,
                           tcg.Union_Local_Id ,
                           sheet.Eor_Employee_Id ,
                           tcg.Work_Start_Date ,
                           tcg.Work_End_Date ,
                           tcg.Schedule_Occupation_Id ,
                           tcg.Pay_Type_Code ,
                           tcg.Actual_Work_Hours ,
                           CASE WHEN (   (   hso.Description LIKE '%EXEMPT%'
                                             AND hso.Description NOT LIKE '%NON EXEMPT%'
                                         )
                                         OR sheet.eor_id = 3
                                     )
                                     AND (( tcg.Work_Start_Date >= sickRule.Effective_Date )) THEN
                           ( CASE WHEN DATEDIFF(
                                                   DAY ,
                                                   tcg.Work_Start_Date,
                                                   tcg.Work_End_Date
                                               ) > 0
                                       AND tcg.G_Hours = 1 THEN
                                      tcg.G_Hours * 8
                                      * ( DATEDIFF(
                                                      DAY ,
                                                      tcg.Work_Start_Date,
                                                      tcg.Work_End_Date
                                                  ) + 1
                                        )
                                  WHEN tcg.G_Hours <= 1 THEN tcg.G_Hours * 8
                                  ELSE tcg.G_Hours
                             END
                           )
                                WHEN (( tcg.Work_Start_Date >= sickRule.Effective_Date )) THEN
                                    tcg.G_Hours
                                ELSE 0
                           END AS worked_hours ,
                           CASE WHEN (   (   hso.Description LIKE '%EXEMPT%'
                                             AND hso.Description NOT LIKE '%NON EXEMPT%'
                                         )
                                         OR sheet.eor_id = 3
                                     ) THEN
                           ( CASE WHEN DATEDIFF(
                                                   DAY ,
                                                   tcg.Work_Start_Date,
                                                   tcg.Work_End_Date
                                               ) > 0
                                       AND tcg.G_Hours = 1 THEN
                                      tcg.G_Hours * 8
                                      * ( DATEDIFF(
                                                      DAY ,
                                                      tcg.Work_Start_Date,
                                                      tcg.Work_End_Date
                                                  ) + 1
                                        )
                                  WHEN tcg.G_Hours <= 1 THEN tcg.G_Hours * 8
                                  ELSE tcg.G_Hours
                             END
                           )
                                ELSE tcg.G_Hours
                           END AS total_worked_hours ,
                           COALESCE(tcg.Location_Id, tch.Location_Id) AS location_id ,
                           COALESCE(map.City, '') AS city ,
                           loc.Zip ,
                           tcg.Work_State ,
                           sheet.Pay_Date ,
                           tch.Timecard_Type_Id ,
                           0 AS is_worked_hours
                    FROM   #tmp_paysheet sheet
                           INNER JOIN CapsPay.Tc_Timecard_Header tch WITH ( NOLOCK ) ON sheet.Pay_Sheet_Id = tch.Pay_Sheet_Id
                                                                                        AND tch.Is_Deleted = 0
                                                                                        AND tch.Is_Sick_Time_Processed = 0
                           INNER JOIN CapsPay.Tc_Timecard_Gross tcg WITH ( NOLOCK ) ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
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
                           INNER JOIN CapsPay.Pr_Pay_Type pt WITH ( NOLOCK ) ON pt.Pay_Type_Id = tcg.Pay_Type_Id
                                                                                AND pt.Is_Deleted = 0
                           INNER JOIN CapsPay.Em_Occupation eo WITH ( NOLOCK ) ON eo.Occupation_Id = tch.Occupation_Id
                                                                                  AND eo.Is_Deleted = 0
                           INNER JOIN CapsPay.Hg_Schedule_Occupation hso WITH ( NOLOCK ) ON hso.Schedule_Occupation_Id = COALESCE(tcg.Schedule_Occupation_Id, eo.Schedule_Occupation_Id)
                                                                                            AND hso.Is_Deleted = 0
                           LEFT JOIN CapsPay.Sick_Time_City_Zip_Code_Mapping map WITH ( NOLOCK ) ON map.State = loc.State
                                                                                                    AND loc.Zip
                                                                                                    BETWEEN map.zip_from AND map.zip_to
                                                                                                    AND ( tcg.Work_Start_Date >= map.effective_date )
                           INNER JOIN CapsPay.Sick_Time_Accrual_Rule sickRule ON sickRule.State = tcg.Work_State
                                                                                 AND sickRule.Is_Deleted = 0
                                                                                 AND sickRule.City = COALESCE(map.City, '')
                    WHERE  pt.Pay_Type IN ( 'SICK', '91', '432', '328', '004' )
                           AND cpl.Is_Sick_Time_Accrual = 1
                           AND YEAR(tcg.Work_Start_Date) = (   SELECT CASE WHEN iteration = 1
                                                                                AND prev_data = 1 THEN
                                                                               preyear
                                                                           ELSE
                                                                               curyear
                                                                      END
                                                               FROM   #tmpyear
                                                           )
                           AND loc.State IN (   SELECT DISTINCT State
                                                FROM   CapsPay.Sick_Time_Accrual_Rule
                                                WHERE  Is_Active = 1
                                                       AND Is_Deleted = 0
                                            );

        -- Hard code for warner brothers
        UPDATE #zz_hourly_cards_list
        SET    city = ''
        WHERE  Work_State = 'CA'
               AND Client_Id = 10057;

        IF OBJECT_ID('tempdb..#tmp_final_data') IS NOT NULL
            DROP TABLE #tmp_final_data;

        SELECT Timecard_Header_Id ,
               Batch_Id ,
               Client_Id ,
               Project_Id ,
               Union_Local_Id ,
               Eor_Employee_Id ,
               Work_Start_Date ,
               Work_End_Date ,
               ISNULL(
                         LAG(Work_End_Date) OVER ( PARTITION BY Eor_Employee_Id
                                                   ORDER BY Work_End_Date
                                                 ) ,
                         Work_Start_Date
                     ) AS prev_work_end_date ,
               DATEDIFF(
                           DAY ,
                           ISNULL(
                                     LAG(Work_End_Date) OVER ( PARTITION BY Eor_Employee_Id
                                                               ORDER BY Work_End_Date
                                                             ) ,
                                     Work_Start_Date
                                 ) ,
                           Work_Start_Date
                       ) AS daysgap ,
               ROW_NUMBER() OVER ( PARTITION BY Eor_Employee_Id
                                   ORDER BY Work_End_Date
                                 ) AS rownum ,
               Schedule_Occupation_Id ,
               Pay_Type_Code ,
               Actual_Work_Hours ,
               worked_hours ,
               total_worked_hours ,
               location_id ,
               t.city ,
               t.Zip ,
               Work_State ,
               Pay_Date ,
               Timecard_Type_Id ,
               is_worked_hours ,
               sa.Rehired_Days ,
               sa.Is_Carry_On_Rehire ,
               0 AS is_delete
        INTO   #tmp_final_data
        FROM   #zz_hourly_cards_list t
               JOIN CapsPay.Sick_Time_Accrual_Rule sa ON t.Work_State = sa.State
                                                         AND sa.city = t.city;

        IF OBJECT_ID('tempdb..#empmaxrecord') IS NOT NULL
            DROP TABLE #empmaxrecord;

        SELECT mr.Eor_Employee_Id ,
               t.rownum
        INTO   #empmaxrecord
        FROM   #tmp_final_data t
               JOIN (   SELECT   Eor_Employee_Id ,
                                 MAX(rownum) AS maxrownum
                        FROM     #tmp_final_data
                        GROUP BY Eor_Employee_Id
                    ) AS mr ON mr.Eor_Employee_Id = t.Eor_Employee_Id
        WHERE  t.daysgap >= t.Rehired_Days
               AND t.Is_Carry_On_Rehire = 1  AND t.is_worked_hours=1;

        UPDATE t
        SET    t.is_delete = 1
        FROM   #tmp_final_data t
               INNER JOIN #empmaxrecord e ON t.Eor_Employee_Id = e.Eor_Employee_Id
        WHERE  t.rownum < e.rownum;

        IF OBJECT_ID('tempdb..#zz_hourly_cards_list_final') IS NOT NULL
            DROP TABLE #zz_hourly_cards_list_final;

        SELECT   t1.Client_Id ,
                 t1.Eor_Employee_Id ,
                 MIN(t1.Work_Start_Date) AS work_start_date ,
                 MAX(t1.Work_End_Date) AS work_end_date ,
                 SUM(   CASE WHEN t1.is_worked_hours = 1 THEN
                                 t1.total_worked_hours
                             ELSE 0
                        END
                    ) AS total_worked_hours ,
                 SUM(   CASE WHEN t1.is_worked_hours = 1 THEN t1.worked_hours
                             ELSE 0
                        END
                    ) AS worked_hours ,
                 SUM(   CASE WHEN t1.is_worked_hours = 0 THEN t1.worked_hours
                             ELSE 0
                        END
                    ) AS sick_time_applied_hours ,
                 t1.Work_State ,
                 t1.city ,
                 MAX(t1.Pay_Date) AS pay_date
        INTO     #zz_hourly_cards_list_final
        FROM     #tmp_final_data t1
                 INNER JOIN CapsPay.Sick_Time_Accrual_Rule t2 ON COALESCE(t2.city, '') = COALESCE(t1.city, '')
                                                                 AND t1.Work_State = t2.State
                                                                 AND t2.Is_Deleted = 0
                                                                 AND t2.Is_Active = 1
        WHERE    t1.is_delete = 0
        GROUP BY t1.Client_Id ,
                 t1.Eor_Employee_Id ,
                 t1.Work_State ,
                 t1.city;

        IF OBJECT_ID('tempdb..#employee_work_days') IS NOT NULL
            DROP TABLE #employee_work_days;

        SELECT   ig.Client_Id AS client_id ,
                 sheet.Eor_Employee_Id AS eor_employee_id ,
                 tch.Batch_Id ,
                 tch.Timecard_Header_Id ,
                 tcg.Work_State ,
                 tcg.work_start_date ,
                 tcg.work_end_date ,
                 CASE WHEN ISNULL(MAX(tcha.Timecard_Header_Adjustment_Id), 0) != 0 THEN
                 ( DATEDIFF(DAY, tcg.work_start_date, tcg.work_end_date) + 1 )
                 * -1
                      ELSE
                          DATEDIFF(DAY, tcg.work_start_date, tcg.work_end_date)
                          + 1
                 END AS numberOfWorkDays ,
                 zip.city AS city
        INTO     #employee_work_days
        FROM     CapsPay.Ps_Pay_Sheet sheet WITH ( NOLOCK )
                 INNER JOIN #tmp_paysheet ps ON ps.Pay_Sheet_Id = sheet.Pay_Sheet_Id
                 INNER JOIN #zz_hourly_cards_list_final t1 ON t1.Eor_Employee_Id = sheet.Eor_Employee_Id
                 INNER JOIN CapsPay.Pr_Invoice_Group ig WITH ( NOLOCK ) ON ig.Invoice_Group_Id = sheet.Invoice_Group_Id
                 INNER JOIN (   SELECT DISTINCT Client_Id ,
                                       Work_State
                                FROM   #zz_hourly_cards_list_final
                            ) tf1 ON tf1.Client_Id = ig.Client_Id
                 INNER JOIN CapsPay.Tc_Timecard_Header tch WITH ( NOLOCK ) ON tch.Pay_Sheet_Id = sheet.Pay_Sheet_Id
                                                                              AND tch.Is_Sick_Time_Processed = 0
                 LEFT JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id
                                                                         AND tcha.Is_Deleted = 0
                                                                         AND tcha.Is_Negative_Adjustment = 1
                 INNER JOIN CapsPay.Tc_Timecard_Gross tcg WITH ( NOLOCK ) ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
                 INNER JOIN CapsPay.Cl_Project_Location loc WITH ( NOLOCK ) ON loc.Project_Location_Id = COALESCE(tcg.Project_Location_Id, tch.Project_Location_Id)
                                                                               AND loc.Is_Deleted = 0
                 INNER JOIN CapsPay.Sick_Time_Accrual_Rule sickRule ON sickRule.State = tcg.Work_State
                                                                       AND sickRule.Is_Deleted = 0
                 LEFT JOIN CapsPay.Sick_Time_City_Zip_Code_Mapping zip ON zip.State = loc.State
                                                                          AND (   loc.Zip
                                                                          BETWEEN zip.zip_from AND zip.zip_to
                                                                                  OR ISNULL(
                                                                                               zip.city ,
                                                                                               ''
                                                                                           ) = ''
                                                                              )
        WHERE    sheet.Is_Deleted = 0
                 AND ig.Is_Deleted = 0
                 AND tch.Is_Deleted = 0
                 AND tcg.Is_Deleted = 0
                 AND ig.Is_Sent_To_Accounting = 1
                 AND sheet.pay_date >= '2014-01-01'
                 AND tcg.work_start_date >= '2014-01-01'
        GROUP BY ig.Client_Id ,
                 sheet.Eor_Employee_Id ,
                 tch.Batch_Id ,
                 tch.Timecard_Header_Id ,
                 tcg.work_start_date ,
                 tcg.work_end_date ,
                 tcg.Work_State ,
                 zip.city;

        SET @V_Week_number = ( SELECT DATEPART(
                                                  wk ,
                                          (   SELECT MIN(pay_date)
                                              FROM   #zz_hourly_cards_list_final
                                          )
                                              )
                             );


        SELECT DISTINCT t1.Client_Id ,
               t1.Eor_Employee_Id ,
               t1.Work_State ,
               t1.city ,
               t1.worked_hours ,
               t1.sick_time_applied_hours ,
               t1.work_end_date ,
               ee.Eor_Hire_Date ,
               t1.pay_date ,
               t2.number_of_employees ,
               COALESCE(t3.numberOfWorkDays, 0) AS numberOfWorkDays ,
               ISNULL(prev.work_start_date, t1.work_start_date) AS first_worked_date ,
               @V_Week_number AS Processed_Week_Number ,
               t1.total_worked_hours
        INTO   #tmp_weekly_final_data
        FROM   #zz_hourly_cards_list_final t1
               INNER JOIN CapsPay.Eo_Eor_Employee ee WITH ( NOLOCK ) ON ee.Eor_Employee_Id = t1.Eor_Employee_Id
               INNER JOIN (   SELECT   ig.Client_Id AS client_id ,
                                       COUNT(DISTINCT sheet.Eor_Employee_Id) number_of_employees
                              FROM     CapsPay.Ps_Pay_Sheet sheet
                                       INNER JOIN CapsPay.Pr_Invoice_Group ig WITH ( NOLOCK ) ON ig.Invoice_Group_Id = sheet.Invoice_Group_Id
                              WHERE    sheet.Is_Deleted = 0
                                       AND ig.Is_Deleted = 0
                                       AND sheet.Pay_Date >= '2014-01-01'
                              GROUP BY ig.Client_Id
                          ) t2 ON t2.client_id = t1.Client_Id
               LEFT JOIN (   SELECT   MIN(wdata.first_worked_date) AS work_start_date ,
                                      wdata.Eor_Employee_Id ,
                                      wdata.Client_Id ,
                                      wdata.Work_State ,
                                      wdata.city
                             FROM     CapsPay.Sick_Time_Accrual_Caps_Weekly_Data wdata
                                      JOIN #zz_hourly_cards_list_final fdata ON wdata.Eor_Employee_Id = fdata.Eor_Employee_Id
                                                                                AND wdata.Client_Id = fdata.Client_Id
                                                                                AND wdata.Work_State = fdata.Work_State
                                                                                AND wdata.city = fdata.city
                                                                                AND wdata.is_deleted = 0
                             GROUP BY wdata.Eor_Employee_Id ,
                                      wdata.Client_Id ,
                                      wdata.Work_State ,
                                      wdata.city
                         ) AS prev ON prev.Eor_Employee_Id = t1.Eor_Employee_Id
                                      AND prev.Client_Id = t1.Client_Id
                                      AND prev.Work_State = t1.Work_State
                                      AND prev.city = t1.city
               LEFT JOIN (   SELECT   client_id ,
                                      eor_employee_id ,
                                      SUM(numberOfWorkDays) AS numberOfWorkDays ,
                                      work_state ,
                                      city
                             FROM     #employee_work_days
                             GROUP BY client_id ,
                                      eor_employee_id ,
                                      work_state ,
                                      city
                         ) t3 ON t3.Client_Id = t1.Client_Id
                                 AND t3.eor_employee_id = t1.Eor_Employee_Id
                                 AND t1.Work_State = t3.Work_State
                                 AND ISNULL(t1.city, '') = ISNULL(t3.city, '')
        WHERE  ee.Is_Deleted = 0;

		UPDATE wf
		SET wf.first_worked_date=rg.first_start_date
		FROM #tmp_weekly_final_data wf
		JOIN CapsPay.Sick_Time_Accrual_Rule sr ON wf.Work_State=sr.State AND ISNULL(wf.city,'')=sr.City
		JOIN #tmp_for_rehiregapcheck rg ON wf.Client_Id=rg.Client_Id
		AND wf.Eor_Employee_Id=rg.Eor_Employee_Id
		AND sr.Rule_Id=rg.Rule_Id

        INSERT INTO CapsPay.Sick_Time_Accrual_Caps_Weekly_Data (   Client_Id ,
                                                                   Eor_Employee_Id ,
                                                                   Work_State ,
                                                                   City ,
                                                                   Worked_Hours ,
                                                                   Sick_Time_Applied_Hours ,
                                                                   Last_Worked_Date ,
                                                                   Hire_Date ,
                                                                   Rehire_Date ,
                                                                   Last_Paid_Date ,
                                                                   Client_Employee_Count ,
                                                                   Employee_Work_Days ,
                                                                   Last_Run_Date ,
                                                                   Is_Processed ,
                                                                   first_worked_date ,
                                                                   processed_week_number ,
                                                                   total_worked_hours
                                                               )
                    SELECT t1.Client_Id ,
                           t1.Eor_Employee_Id ,
                           t1.Work_State ,
                           sickRule.city ,
                           t1.worked_hours ,
                           t1.sick_time_applied_hours ,
                           t1.work_end_date ,
                           t1.Eor_Hire_Date ,
                           NULL AS rehire_date ,
                           t1.pay_date ,
                           t1.number_of_employees ,
                           t1.numberOfWorkDays ,
                           FORMAT(GETDATE(), 'yyyy-MM-dd') AS last_run_date ,
                           0 AS is_processed ,
                           t1.first_worked_date ,
                           t1.Processed_Week_Number ,
                           t1.total_worked_hours
                    FROM   #tmp_weekly_final_data t1
                           INNER JOIN CapsPay.Sick_Time_Accrual_Rule sickRule ON sickRule.State = t1.Work_State
                                                                                 AND (   ISNULL(
                                                                                                   sickRule.city ,
                                                                                                   ''
                                                                                               ) = ISNULL(
                                                                                                             t1.city ,
                                                                                                             ''
                                                                                                         )
                                                                                         OR ISNULL(
                                                                                                      sickRule.city ,
                                                                                                      ''
                                                                                                  ) = ''
                                                                                     )
                                                                                 AND sickRule.Is_Active = 1
                                                                                 AND sickRule.Is_Deleted = 0;


    END;

