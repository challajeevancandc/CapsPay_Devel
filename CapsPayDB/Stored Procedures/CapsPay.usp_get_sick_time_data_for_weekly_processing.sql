<<<<<<< HEAD
<<<<<<< HEAD
SET QUOTED_IDENTIFIER ON;
||||||| parent of 7bdd599a7c... re #3714 #3711 Reverted Changes
SET ANSI_NULLS ON;
=======
SET QUOTED_IDENTIFIER ON
>>>>>>> 7bdd599a7c... re #3714 #3711 Reverted Changes
||||||| parent of 74fb353597... re #3714 #3711 Reverted Changes
SET ANSI_NULLS ON;
=======
SET QUOTED_IDENTIFIER ON
>>>>>>> 74fb353597... re #3714 #3711 Reverted Changes

GO

<<<<<<< HEAD
<<<<<<< HEAD
SET ANSI_NULLS ON;
||||||| parent of 7bdd599a7c... re #3714 #3711 Reverted Changes
SET QUOTED_IDENTIFIER ON;
=======
SET ANSI_NULLS ON
>>>>>>> 7bdd599a7c... re #3714 #3711 Reverted Changes
||||||| parent of 74fb353597... re #3714 #3711 Reverted Changes
SET QUOTED_IDENTIFIER ON;
=======
SET ANSI_NULLS ON
>>>>>>> 74fb353597... re #3714 #3711 Reverted Changes

GO

CREATE PROCEDURE [CapsPay].[usp_get_sick_time_data_for_weekly_processing] @P_Invoice_Group_Ids VARCHAR(MAX),
                                                                         @P_Rerun_Start_Date  VARCHAR(100),
                                                                         @P_Rerun_End_Date    VARCHAR(100)
AS
    SET NOCOUNT ON;

<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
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
               CASE WHEN ( tcg.Work_Start_Date >= sickRule.Effective_Date ) THEN
                        tcg.Sick_Time_Hours
                    ELSE 0
               END AS worked_hours ,
               tcg.Sick_Time_Hours AS total_worked_hours ,
               COALESCE(tcg.Location_Id, tch.Location_Id) AS location_id ,
               COALESCE(map.City, '') AS city ,
               loc.Zip ,
               tcg.Work_State ,
               sheet.Pay_Date ,
               tch.Timecard_Type_Id ,
               1 AS is_worked_hours ,
               CASE WHEN ( tcg.Work_Start_Date >= sickRule.Effective_Date ) THEN
                        tcg.G_Hours
                    ELSE 0
               END AS woe_worked_hours ,
               tcg.G_Hours AS woe_total_worked_hours ,
               CASE WHEN (   hso.Description LIKE '%EXEMPT%'
                             AND hso.Description NOT LIKE '%NON EXEMPT%'
                         ) THEN 1
                    ELSE 0
               END AS is_exempt ,
               CASE WHEN pb.Batch_Type IN ( 'Adjustment', 'Reissue-Checks' ) THEN
                        1
                    ELSE 0
               END is_adjustment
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
               INNER JOIN CapsPay.Cl_Project_Location loc WITH ( NOLOCK ) ON loc.Project_Location_Id = COALESCE(tcg.Project_Location_Id, tch.Project_Location_Id)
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
               LEFT JOIN #tmp_sick_accrual_rule sickRule ON sickRule.State = tcg.Work_State
                                                                    AND sickRule.Is_Deleted = 0 AND sickrule.Is_Active=1
                                                                    AND sickRule.City = COALESCE(map.City, '')
               JOIN CapsPay.Cl_Client cl ON cl.Client_Id = cpl.Client_Id
                                            AND cl.Is_Deleted = 0
        WHERE  pt.Is_Sicktime_Accrual = 1
               AND cl.Is_Sick_Time_Accrual = 1
               AND tch.Timecard_Type_Id != 5
               AND YEAR(tcg.Work_Start_Date) = (   SELECT CASE WHEN iteration = 1
                                                                    AND prev_data = 1 THEN
                                                                   preyear
                                                               ELSE curyear
                                                          END
                                                   FROM   #tmpyear
                                               )
               AND loc.State IN (   SELECT DISTINCT State
                                    FROM   #tmp_sick_accrual_rule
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
                           CASE WHEN ( tcg.Work_Start_Date >= sickRule.Effective_Date ) THEN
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
                           1 AS is_worked_hours ,
                           CASE WHEN ( tcg.Work_Start_Date >= sickRule.Effective_Date ) THEN
                                    tcg.G_Hours
                                ELSE 0
                           END AS woe_worked_hours ,
                           tcg.G_Hours AS woe_total_worked_hours ,
                           CASE WHEN (   hso.Description LIKE '%EXEMPT%'
                                         AND hso.Description NOT LIKE '%NON EXEMPT%'
                                     ) THEN 1
                                ELSE 0
                           END AS is_exempt ,
                           CASE WHEN pb.Batch_Type IN ( 'Adjustment' ,
                                                        'Reissue-Checks'
                                                      ) THEN
                                    1
                                ELSE 0
                           END is_adjustment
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
                           INNER JOIN CapsPay.Cl_Project_Location loc WITH ( NOLOCK ) ON loc.Project_Location_Id = COALESCE(tcg.Project_Location_Id, tch.Project_Location_Id)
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
                           INNER JOIN #tmp_sick_accrual_rule sickRule ON sickRule.State = tcg.Work_State
                                                                                 AND sickRule.Is_Deleted = 0 AND sickrule.Is_Active=1
                                                                                 AND sickRule.City = COALESCE(map.City, '')
                           JOIN CapsPay.Cl_Client cl ON cl.Client_Id = cpl.Client_Id
                                                        AND cl.Is_Deleted = 0
                    WHERE  tch.Timecard_Type_Id = 5
                           AND pt.Is_Sicktime_Accrual = 1
                           AND cl.Is_Sick_Time_Accrual = 1
                           AND YEAR(tcg.Work_Start_Date) = (   SELECT CASE WHEN iteration = 1
                                                                                AND prev_data = 1 THEN
                                                                               preyear
                                                                           ELSE
                                                                               curyear
                                                                      END
                                                               FROM   #tmpyear
                                                           )
                           AND loc.State IN (   SELECT DISTINCT State
                                                FROM   #tmp_sick_accrual_rule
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
                           CASE WHEN tcg.Work_Start_Date >= sickRule.Effective_Date THEN tcg.Sick_Time_Hours
                                  ELSE 0
                             END AS worked_hours ,
                           tcg.Sick_Time_Hours AS total_worked_hours ,
                           COALESCE(tcg.Location_Id, tch.Location_Id) AS location_id ,
                           COALESCE(map.City, '') AS city ,
                           loc.Zip ,
                           tcg.Work_State ,
                           sheet.Pay_Date ,
                           tch.Timecard_Type_Id ,
                           0 AS is_worked_hours ,
                           CASE WHEN ( tcg.Work_Start_Date >= sickRule.Effective_Date ) THEN
                                    tcg.G_Hours
                                ELSE 0
                           END AS woe_worked_hours ,
                           tcg.G_Hours AS woe_total_worked_hours ,
                           CASE WHEN (   (   hso.Description LIKE '%EXEMPT%'
                                             AND hso.Description NOT LIKE '%NON EXEMPT%'
                                         )
                                         OR sheet.Eor_Id = 3
                                     ) THEN 1
                                ELSE 0
                           END is_exempt ,
                           CASE WHEN pb.Batch_Type IN ( 'Adjustment' ,
                                                        'Reissue-Checks'
                                                      ) THEN
                                    1
                                ELSE 0
                           END is_adjustment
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
                           INNER JOIN CapsPay.Cl_Project_Location loc WITH ( NOLOCK ) ON loc.Project_Location_Id = COALESCE(tcg.Project_Location_Id, tch.Project_Location_Id)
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
                           INNER JOIN #tmp_sick_accrual_rule sickRule ON sickRule.State = tcg.Work_State
                                                                                 AND sickRule.Is_Deleted = 0 AND sickrule.Is_Active=1
                                                                                 AND sickRule.City = COALESCE(map.City, '')
                           JOIN CapsPay.Cl_Client cl ON cl.Client_Id = cpl.Client_Id
                                                        AND cl.Is_Deleted = 0
                    WHERE  pt.Pay_Type IN ( 'SICK', '91', '432', '328', '004' )
                           AND cl.Is_Sick_Time_Accrual = 1
                           AND YEAR(tcg.Work_Start_Date) = (   SELECT CASE WHEN iteration = 1
                                                                                AND prev_data = 1 THEN
                                                                               preyear
                                                                           ELSE
                                                                               curyear
                                                                      END
                                                               FROM   #tmpyear
                                                           )
                           AND loc.State IN (   SELECT DISTINCT State
                                                FROM   #tmp_sick_accrual_rule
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
               JOIN #tmp_sick_accrual_rule sa ON t.Work_State = sa.State
                                                         AND sa.City = t.city AND sa.Is_Active=1
                                                         AND sa.Is_Deleted = 0;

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
               AND t.Is_Carry_On_Rehire = 1
               AND t.Rehired_Days > 0
               AND t.is_worked_hours = 1;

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
                 INNER JOIN #tmp_sick_accrual_rule t2 ON COALESCE(t2.City, '') = COALESCE(t1.city, '')
                                                                 AND t1.Work_State = t2.State
                                                                 AND t2.Is_Deleted = 0
                                                                 AND t2.Is_Active = 1
        WHERE    t1.is_delete = 0
        GROUP BY t1.Client_Id ,
                 t1.Eor_Employee_Id ,
                 t1.Work_State ,
                 t1.city;

        IF EXISTS (   SELECT 1
                      FROM   #tmp_final_data tcf
                             JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.Timecard_Header_Id = tcf.Timecard_Header_Id
                                                                                AND tcha.Is_Deleted = 0
                      WHERE  ISNULL(tcha.Is_Negative_Adjustment, 0) = 1
                  )
            BEGIN
                UPDATE zf
                SET    work_end_date = a.Work_End_Date
                FROM   #zz_hourly_cards_list_final zf
                       JOIN (   SELECT   tcf.Client_Id ,
                                         tcf.Eor_Employee_Id ,
                                         MAX(tcf.Work_End_Date) AS Work_End_Date ,
                                         tcf.Work_State ,
                                         tcf.city
                                FROM     #tmp_final_data tcf
                                         LEFT JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.Timecard_Header_Id = tcf.Timecard_Header_Id
                                                                                                 AND tcha.Is_Deleted = 0
                                         INNER JOIN #tmp_sick_accrual_rule t2 ON COALESCE(t2.City, '') = COALESCE(tcf.city, '')
                                                                                         AND tcf.Work_State = t2.State
                                                                                         AND t2.Is_Deleted = 0
                                                                                         AND t2.Is_Active = 1
                                WHERE    ISNULL(tcha.Is_Negative_Adjustment, 0) = 0
                                GROUP BY tcf.Client_Id ,
                                         tcf.Eor_Employee_Id ,
                                         tcf.Work_State ,
                                         tcf.city
                            ) AS a ON a.Client_Id = zf.Client_Id
                                      AND a.Eor_Employee_Id = zf.Eor_Employee_Id
                                      AND a.Work_State = zf.Work_State
                                      AND ISNULL(a.city, '') = ISNULL(
                                                                         zf.city ,
                                                                         ''
                                                                     );
            END;

        SET @V_Week_number = ( SELECT DATEPART(
                                                  wk ,
                                          (   SELECT MIN(pay_date)
                                              FROM   #zz_hourly_cards_list_final
                                          )
                                              )
                             );

        SELECT   MIN(wdata.first_worked_date) AS work_start_date ,
                 wdata.Eor_Employee_Id ,
                 wdata.Client_Id ,
                 wdata.Work_State ,
                 wdata.City
        INTO     #tmp_prev_work_start_date
        FROM     CapsPay.Sick_Time_Accrual_Caps_Weekly_Data wdata
                 JOIN #zz_hourly_cards_list_final fdata ON wdata.Eor_Employee_Id = fdata.Eor_Employee_Id
                                                           AND wdata.Client_Id = fdata.Client_Id
                                                           AND wdata.Work_State = fdata.Work_State
                                                           AND (   wdata.City = fdata.city
                                                                   OR wdata.City = ''
                                                               )
                                                           AND wdata.is_deleted = 0
        GROUP BY wdata.Eor_Employee_Id ,
                 wdata.Client_Id ,
                 wdata.Work_State ,
                 wdata.City;

		UPDATE pws SET pws.work_start_date=fempwd.Work_Start_Date
		FROM #first_work_date_empwd fempwd
		JOIN #tmp_prev_work_start_date pws ON fempwd.client_id=pws.Client_Id AND fempwd.eor_employee_id=pws.Eor_Employee_Id AND fempwd.work_state=pws.Work_State AND fempwd.city=pws.City
		WHERE pws.work_start_date!=fempwd.Work_Start_Date


		SELECT   client_id ,
				 eor_employee_id ,
				 work_state ,
				 city ,
				 SUM(a.numberOfWorkDays) AS numberOfWorkDays ,
				 SUM(totalNumberOfWorkDays) AS totalNumberOfWorkDays
		INTO     #empdays
		FROM     (   SELECT client_id ,
							eor_employee_id ,
							CASE WHEN YEAR(Work_Start_Date) = (   SELECT DISTINCT CASE WHEN iteration = 1
																							AND prev_data = 1 THEN
																						   preyear
																					   ELSE
																						   curyear
																				  END
																  FROM   #tmpyear
															  ) THEN numberOfWorkDays
								 ELSE 0
							END AS numberOfWorkDays ,
							totalNumberOfWorkDays AS totalNumberOfWorkDays ,
							work_state ,
							city
					 FROM   #employee_work_days_final
					 WHERE is_deleted=0
				 ) AS a
		GROUP BY client_id ,
				 eor_employee_id ,
				 work_state ,
				 city;
				 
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
			   COALESCE(t3.totalNumberOfWorkDays, 0) AS totalNumberOfWorkDays ,
               ISNULL(IIF(t1.work_start_date<prev.work_start_date,t1.work_start_date,prev.work_start_date), t1.work_start_date) AS first_worked_date ,
               @V_Week_number AS Processed_Week_Number ,
               t1.total_worked_hours,CONVERT(DATE,NULL) AS Rehired_Date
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
               LEFT JOIN #tmp_prev_work_start_date AS prev ON prev.Eor_Employee_Id = t1.Eor_Employee_Id
                                                              AND prev.Client_Id = t1.Client_Id
                                                              AND prev.Work_State = t1.Work_State
                                                              AND prev.City = t1.city
               LEFT JOIN #empdays t3 ON t3.Client_Id = t1.Client_Id
                                 AND t3.eor_employee_id = t1.Eor_Employee_Id
                                 AND t1.Work_State = t3.Work_State
                                 AND ISNULL(t1.city, '') = ISNULL(t3.city, '')
        WHERE  ee.Is_Deleted = 0;


        UPDATE rg
        SET    rg.first_start_date = zf.work_start_date ,
               rg.dg = ISNULL(DATEDIFF(DAY, rg.last_worked_date, zf.work_start_date),1)
        FROM   #tmp_for_rehiregapcheck rg
               JOIN #zz_hourly_cards_list_final zf ON zf.Client_Id = rg.client_id
                                                      AND zf.Eor_Employee_Id = rg.Eor_Employee_Id
               JOIN #tmp_sick_accrual_rule sr ON sr.State = zf.Work_State
                                                         AND sr.City = zf.city
                                                         AND sr.Rule_Id = rg.rule_id
														 AND sr.Is_Deleted=0 AND sr.Is_Active=1
        WHERE  YEAR(first_start_date) != (   SELECT CASE WHEN iteration = 1
                                                              AND prev_data = 1 THEN
||||||| parent of 7bdd599a7c... re #3714 #3711 Reverted Changes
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

      SELECT     tcg.timecard_header_id,
                 tch.batch_id,
                 cpl.client_id,
                 pb.project_id,
                 tcg.union_local_id,
                 sheet.eor_employee_id,
                 tcg.work_start_date,
                 tcg.work_end_date,
                 tcg.schedule_occupation_id,
                 tcg.pay_type_code,
                 tcg.actual_work_hours,
                 CASE
                   WHEN (tcg.work_start_date >= sickRule.effective_date)
                        AND (tch.rate_units = 'H'
                              OR hso.description NOT LIKE '%EXEMPT%') THEN
                     tcg.g_hours
                   WHEN (tcg.work_start_date >= sickRule.effective_date)
                        AND (tch.rate_units = 'D'
                              OR tch.rate_units = 'W')
                        AND (tcg.g_hours = 1
                              OR tcg.g_hours = -1)
                        AND hso.description LIKE '%EXEMPT%' THEN
                     tcg.g_hours * 8
                   WHEN (tcg.work_start_date >= sickRule.effective_date) THEN
                     tcg.g_hours
                   ELSE
                     0
                 END AS worked_hours,
                 CASE
                   WHEN (tch.rate_units = 'H'
                          OR hso.description NOT LIKE '%EXEMPT%') THEN
                     tcg.g_hours
                   WHEN (tch.rate_units = 'D'
                          OR tch.rate_units = 'W')
                        AND (tcg.g_hours = 1
                              OR tcg.g_hours = -1)
                        AND hso.description LIKE '%EXEMPT%' THEN
                     tcg.g_hours * 8
                   ELSE
                     tcg.g_hours
                 END AS total_worked_hours,
                 COALESCE(tcg.location_id, tch.location_id) AS location_id,
                 COALESCE(map.city, '') AS city,
                 loc.zip,
                 tcg.work_state,
                 sheet.pay_date,
                 tch.timecard_type_id,
                 1 AS is_worked_hours,
                 CASE
                   WHEN (tch.rate_units = 'D'
                          OR tch.rate_units = 'W')
                        AND (tcg.g_hours = 1
                              OR tcg.g_hours = -1)
                        AND hso.description LIKE '%EXEMPT%'
                        AND hso.description NOT LIKE '%NON EXEMPT%' THEN
                     0
                   ELSE
                     1
                 END AS is_exempt
      INTO       #zz_hourly_cards_list
      FROM       #tmp_paysheet sheet
      INNER JOIN CapsPay.Tc_Timecard_Header tch WITH ( NOLOCK ) ON sheet.pay_sheet_id = tch.pay_sheet_id
                                                                   AND tch.is_deleted = 0
                                                                   AND tch.is_sick_time_processed = 0
      INNER JOIN CapsPay.Tc_Timecard_Gross tcg WITH ( NOLOCK ) ON tcg.timecard_header_id = tch.timecard_header_id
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
      INNER JOIN CapsPay.Pr_Pay_Type pt WITH ( NOLOCK ) ON pt.pay_type_id = tcg.pay_type_id
                                                           AND pt.is_deleted = 0
      INNER JOIN CapsPay.Em_Occupation eo WITH ( NOLOCK ) ON eo.occupation_id = tch.occupation_id
                                                             AND eo.is_deleted = 0
      INNER JOIN CapsPay.Hg_Schedule_Occupation hso WITH ( NOLOCK ) ON hso.schedule_occupation_id = COALESCE(tcg.schedule_occupation_id, eo.schedule_occupation_id)
      LEFT JOIN  CapsPay.Sick_Time_City_Zip_Code_Mapping map WITH ( NOLOCK ) ON map.state = loc.state
                                                                                AND loc.zip BETWEEN map.zip_from AND map.zip_to
                                                                                AND (tcg.work_start_date >= map.effective_date)
      LEFT JOIN  CapsPay.Sick_Time_Accrual_Rule sickRule ON sickRule.state = tcg.work_state
                                                            AND sickRule.is_deleted = 0
                                                            AND sickRule.city = COALESCE(map.city, '')
      WHERE      pt.is_sicktime_accrual = 1
                 AND cpl.is_sick_time_accrual = 1
                 AND tch.timecard_type_id != 5
                 AND YEAR(tcg.work_start_date) = (SELECT CASE
                                                           WHEN iteration = 1
                                                                AND prev_data = 1 THEN
=======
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

      SELECT     tcg.timecard_header_id,
                 tch.batch_id,
                 cpl.client_id,
                 pb.project_id,
                 tcg.union_local_id,
                 sheet.eor_employee_id,
                 tcg.work_start_date,
                 tcg.work_end_date,
                 tcg.schedule_occupation_id,
                 tcg.pay_type_code,
                 tcg.actual_work_hours,
                 CASE
                   WHEN (tcg.work_start_date >= sickRule.effective_date)
                        AND (tch.rate_units = 'H'
                              OR hso.description NOT LIKE '%EXEMPT%') THEN
                     tcg.g_hours
                   WHEN (tcg.work_start_date >= sickRule.effective_date)
                        AND (tch.rate_units = 'D'
                              OR tch.rate_units = 'W')
                        AND (tcg.g_hours = 1
                              OR tcg.g_hours = -1)
                        AND hso.description LIKE '%EXEMPT%' THEN
                     tcg.g_hours * 8
                   WHEN (tcg.work_start_date >= sickRule.effective_date) THEN
                     tcg.g_hours
                   ELSE
                     0
                 END AS worked_hours,
                 CASE
                   WHEN (tch.rate_units = 'H'
                          OR hso.description NOT LIKE '%EXEMPT%') THEN
                     tcg.g_hours
                   WHEN (tch.rate_units = 'D'
                          OR tch.rate_units = 'W')
                        AND (tcg.g_hours = 1
                              OR tcg.g_hours = -1)
                        AND hso.description LIKE '%EXEMPT%' THEN
                     tcg.g_hours * 8
                   ELSE
                     tcg.g_hours
                 END AS total_worked_hours,
                 COALESCE(tcg.location_id, tch.location_id) AS location_id,
                 COALESCE(map.city, '') AS city,
                 loc.zip,
                 tcg.work_state,
                 sheet.pay_date,
                 tch.timecard_type_id,
                 1 AS is_worked_hours,
                 CASE
                   WHEN (tch.rate_units = 'D'
                          OR tch.rate_units = 'W')
                        AND (tcg.g_hours = 1
                              OR tcg.g_hours = -1)
                        AND hso.description LIKE '%EXEMPT%'
                        AND hso.description NOT LIKE '%NON EXEMPT%' THEN
                     0
                   ELSE
                     1
                 END AS is_exempt
      INTO       #zz_hourly_cards_list
      FROM       #tmp_paysheet sheet
      INNER JOIN CapsPay.Tc_Timecard_Header tch WITH ( NOLOCK ) ON sheet.pay_sheet_id = tch.pay_sheet_id
                                                                   AND tch.is_deleted = 0
                                                                   AND tch.is_sick_time_processed = 0
      INNER JOIN CapsPay.Tc_Timecard_Gross tcg WITH ( NOLOCK ) ON tcg.timecard_header_id = tch.timecard_header_id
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
      INNER JOIN CapsPay.Pr_Pay_Type pt WITH ( NOLOCK ) ON pt.pay_type_id = tcg.pay_type_id
                                                           AND pt.is_deleted = 0
      INNER JOIN CapsPay.Em_Occupation eo WITH ( NOLOCK ) ON eo.occupation_id = tch.occupation_id
                                                             AND eo.is_deleted = 0
      INNER JOIN CapsPay.Hg_Schedule_Occupation hso WITH ( NOLOCK ) ON hso.schedule_occupation_id = COALESCE(tcg.schedule_occupation_id, eo.schedule_occupation_id)
      LEFT JOIN  CapsPay.Sick_Time_City_Zip_Code_Mapping map WITH ( NOLOCK ) ON map.state = loc.state
                                                                                AND loc.zip BETWEEN map.zip_from AND map.zip_to
                                                                                AND (tcg.work_start_date >= map.effective_date)
      LEFT JOIN  CapsPay.Sick_Time_Accrual_Rule sickRule ON sickRule.state = tcg.work_state
                                                            AND sickRule.is_deleted = 0
                                                            AND sickRule.city = COALESCE(map.city, '')
      WHERE      pt.is_sicktime_accrual = 1
                 AND cpl.is_sick_time_accrual = 1
                 AND tch.timecard_type_id != 5
                 AND YEAR(tcg.work_start_date) = (SELECT CASE
                                                           WHEN iteration = 1
                                                                AND prev_data = 1 THEN
>>>>>>> 7bdd599a7c... re #3714 #3711 Reverted Changes
||||||| parent of 780df50e65... re #3714 #3711 Chnages for Client and Client Employee Sick time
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
               CASE WHEN ( tcg.Work_Start_Date >= sickRule.Effective_Date ) THEN
                        tcg.Sick_Time_Hours
                    ELSE 0
               END AS worked_hours ,
               tcg.Sick_Time_Hours AS total_worked_hours ,
               COALESCE(tcg.Location_Id, tch.Location_Id) AS location_id ,
               COALESCE(map.City, '') AS city ,
               loc.Zip ,
               tcg.Work_State ,
               sheet.Pay_Date ,
               tch.Timecard_Type_Id ,
               1 AS is_worked_hours ,
               CASE WHEN ( tcg.Work_Start_Date >= sickRule.Effective_Date ) THEN
                        tcg.G_Hours
                    ELSE 0
               END AS woe_worked_hours ,
               tcg.G_Hours AS woe_total_worked_hours ,
               CASE WHEN (   hso.Description LIKE '%EXEMPT%'
                             AND hso.Description NOT LIKE '%NON EXEMPT%'
                         ) THEN 1
                    ELSE 0
               END AS is_exempt ,
               CASE WHEN pb.Batch_Type IN ( 'Adjustment', 'Reissue-Checks' ) THEN
                        1
                    ELSE 0
               END is_adjustment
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
               INNER JOIN CapsPay.Cl_Project_Location loc WITH ( NOLOCK ) ON loc.Project_Location_Id = COALESCE(tcg.Project_Location_Id, tch.Project_Location_Id)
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
               LEFT JOIN #tmp_sick_accrual_rule sickRule ON sickRule.State = tcg.Work_State
                                                                    AND sickRule.Is_Deleted = 0 AND sickrule.Is_Active=1
                                                                    AND sickRule.City = COALESCE(map.City, '')
               JOIN CapsPay.Cl_Client cl ON cl.Client_Id = cpl.Client_Id
                                            AND cl.Is_Deleted = 0
        WHERE  pt.Is_Sicktime_Accrual = 1
               AND cl.Is_Sick_Time_Accrual = 1
               AND tch.Timecard_Type_Id != 5
               AND YEAR(tcg.Work_Start_Date) = (   SELECT CASE WHEN iteration = 1
                                                                    AND prev_data = 1 THEN
                                                                   preyear
                                                               ELSE curyear
                                                          END
                                                   FROM   #tmpyear
                                               )
               AND loc.State IN (   SELECT DISTINCT State
                                    FROM   #tmp_sick_accrual_rule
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
                           CASE WHEN ( tcg.Work_Start_Date >= sickRule.Effective_Date ) THEN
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
                           1 AS is_worked_hours ,
                           CASE WHEN ( tcg.Work_Start_Date >= sickRule.Effective_Date ) THEN
                                    tcg.G_Hours
                                ELSE 0
                           END AS woe_worked_hours ,
                           tcg.G_Hours AS woe_total_worked_hours ,
                           CASE WHEN (   hso.Description LIKE '%EXEMPT%'
                                         AND hso.Description NOT LIKE '%NON EXEMPT%'
                                     ) THEN 1
                                ELSE 0
                           END AS is_exempt ,
                           CASE WHEN pb.Batch_Type IN ( 'Adjustment' ,
                                                        'Reissue-Checks'
                                                      ) THEN
                                    1
                                ELSE 0
                           END is_adjustment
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
                           INNER JOIN CapsPay.Cl_Project_Location loc WITH ( NOLOCK ) ON loc.Project_Location_Id = COALESCE(tcg.Project_Location_Id, tch.Project_Location_Id)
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
                           INNER JOIN #tmp_sick_accrual_rule sickRule ON sickRule.State = tcg.Work_State
                                                                                 AND sickRule.Is_Deleted = 0 AND sickrule.Is_Active=1
                                                                                 AND sickRule.City = COALESCE(map.City, '')
                           JOIN CapsPay.Cl_Client cl ON cl.Client_Id = cpl.Client_Id
                                                        AND cl.Is_Deleted = 0
                    WHERE  tch.Timecard_Type_Id = 5
                           AND pt.Is_Sicktime_Accrual = 1
                           AND cl.Is_Sick_Time_Accrual = 1
                           AND YEAR(tcg.Work_Start_Date) = (   SELECT CASE WHEN iteration = 1
                                                                                AND prev_data = 1 THEN
                                                                               preyear
                                                                           ELSE
                                                                               curyear
                                                                      END
                                                               FROM   #tmpyear
                                                           )
                           AND loc.State IN (   SELECT DISTINCT State
                                                FROM   #tmp_sick_accrual_rule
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
                           CASE WHEN tcg.Work_Start_Date >= sickRule.Effective_Date THEN tcg.Sick_Time_Hours
                                  ELSE 0
                             END AS worked_hours ,
                           tcg.Sick_Time_Hours AS total_worked_hours ,
                           COALESCE(tcg.Location_Id, tch.Location_Id) AS location_id ,
                           COALESCE(map.City, '') AS city ,
                           loc.Zip ,
                           tcg.Work_State ,
                           sheet.Pay_Date ,
                           tch.Timecard_Type_Id ,
                           0 AS is_worked_hours ,
                           CASE WHEN ( tcg.Work_Start_Date >= sickRule.Effective_Date ) THEN
                                    tcg.G_Hours
                                ELSE 0
                           END AS woe_worked_hours ,
                           tcg.G_Hours AS woe_total_worked_hours ,
                           CASE WHEN (   (   hso.Description LIKE '%EXEMPT%'
                                             AND hso.Description NOT LIKE '%NON EXEMPT%'
                                         )
                                         OR sheet.Eor_Id = 3
                                     ) THEN 1
                                ELSE 0
                           END is_exempt ,
                           CASE WHEN pb.Batch_Type IN ( 'Adjustment' ,
                                                        'Reissue-Checks'
                                                      ) THEN
                                    1
                                ELSE 0
                           END is_adjustment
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
                           INNER JOIN CapsPay.Cl_Project_Location loc WITH ( NOLOCK ) ON loc.Project_Location_Id = COALESCE(tcg.Project_Location_Id, tch.Project_Location_Id)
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
                           INNER JOIN #tmp_sick_accrual_rule sickRule ON sickRule.State = tcg.Work_State
                                                                                 AND sickRule.Is_Deleted = 0 AND sickrule.Is_Active=1
                                                                                 AND sickRule.City = COALESCE(map.City, '')
                           JOIN CapsPay.Cl_Client cl ON cl.Client_Id = cpl.Client_Id
                                                        AND cl.Is_Deleted = 0
                    WHERE  pt.Pay_Type IN ( 'SICK', '91', '432', '328', '004' )
                           AND cl.Is_Sick_Time_Accrual = 1
                           AND YEAR(tcg.Work_Start_Date) = (   SELECT CASE WHEN iteration = 1
                                                                                AND prev_data = 1 THEN
                                                                               preyear
                                                                           ELSE
                                                                               curyear
                                                                      END
                                                               FROM   #tmpyear
                                                           )
                           AND loc.State IN (   SELECT DISTINCT State
                                                FROM   #tmp_sick_accrual_rule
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
               JOIN #tmp_sick_accrual_rule sa ON t.Work_State = sa.State
                                                         AND sa.City = t.city AND sa.Is_Active=1
                                                         AND sa.Is_Deleted = 0;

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
               AND t.Is_Carry_On_Rehire = 1
               AND t.Rehired_Days > 0
               AND t.is_worked_hours = 1;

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
                 INNER JOIN #tmp_sick_accrual_rule t2 ON COALESCE(t2.City, '') = COALESCE(t1.city, '')
                                                                 AND t1.Work_State = t2.State
                                                                 AND t2.Is_Deleted = 0
                                                                 AND t2.Is_Active = 1
        WHERE    t1.is_delete = 0
        GROUP BY t1.Client_Id ,
                 t1.Eor_Employee_Id ,
                 t1.Work_State ,
                 t1.city;

        IF EXISTS (   SELECT 1
                      FROM   #tmp_final_data tcf
                             JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.Timecard_Header_Id = tcf.Timecard_Header_Id
                                                                                AND tcha.Is_Deleted = 0
                      WHERE  ISNULL(tcha.Is_Negative_Adjustment, 0) = 1
                  )
            BEGIN
                UPDATE zf
                SET    work_end_date = a.Work_End_Date
                FROM   #zz_hourly_cards_list_final zf
                       JOIN (   SELECT   tcf.Client_Id ,
                                         tcf.Eor_Employee_Id ,
                                         MAX(tcf.Work_End_Date) AS Work_End_Date ,
                                         tcf.Work_State ,
                                         tcf.city
                                FROM     #tmp_final_data tcf
                                         LEFT JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.Timecard_Header_Id = tcf.Timecard_Header_Id
                                                                                                 AND tcha.Is_Deleted = 0
                                         INNER JOIN #tmp_sick_accrual_rule t2 ON COALESCE(t2.City, '') = COALESCE(tcf.city, '')
                                                                                         AND tcf.Work_State = t2.State
                                                                                         AND t2.Is_Deleted = 0
                                                                                         AND t2.Is_Active = 1
                                WHERE    ISNULL(tcha.Is_Negative_Adjustment, 0) = 0
                                GROUP BY tcf.Client_Id ,
                                         tcf.Eor_Employee_Id ,
                                         tcf.Work_State ,
                                         tcf.city
                            ) AS a ON a.Client_Id = zf.Client_Id
                                      AND a.Eor_Employee_Id = zf.Eor_Employee_Id
                                      AND a.Work_State = zf.Work_State
                                      AND ISNULL(a.city, '') = ISNULL(
                                                                         zf.city ,
                                                                         ''
                                                                     );
            END;

        SET @V_Week_number = ( SELECT DATEPART(
                                                  wk ,
                                          (   SELECT MIN(pay_date)
                                              FROM   #zz_hourly_cards_list_final
                                          )
                                              )
                             );

        SELECT   MIN(wdata.first_worked_date) AS work_start_date ,
                 wdata.Eor_Employee_Id ,
                 wdata.Client_Id ,
                 wdata.Work_State ,
                 wdata.City
        INTO     #tmp_prev_work_start_date
        FROM     CapsPay.Sick_Time_Accrual_Caps_Weekly_Data wdata
                 JOIN #zz_hourly_cards_list_final fdata ON wdata.Eor_Employee_Id = fdata.Eor_Employee_Id
                                                           AND wdata.Client_Id = fdata.Client_Id
                                                           AND wdata.Work_State = fdata.Work_State
                                                           AND (   wdata.City = fdata.city
                                                                   OR wdata.City = ''
                                                               )
                                                           AND wdata.is_deleted = 0
        GROUP BY wdata.Eor_Employee_Id ,
                 wdata.Client_Id ,
                 wdata.Work_State ,
                 wdata.City;

		UPDATE pws SET pws.work_start_date=fempwd.Work_Start_Date
		FROM #first_work_date_empwd fempwd
		JOIN #tmp_prev_work_start_date pws ON fempwd.client_id=pws.Client_Id AND fempwd.eor_employee_id=pws.Eor_Employee_Id AND fempwd.work_state=pws.Work_State AND fempwd.city=pws.City
		WHERE pws.work_start_date!=fempwd.Work_Start_Date


		SELECT   client_id ,
				 eor_employee_id ,
				 work_state ,
				 city ,
				 SUM(a.numberOfWorkDays) AS numberOfWorkDays ,
				 SUM(totalNumberOfWorkDays) AS totalNumberOfWorkDays
		INTO     #empdays
		FROM     (   SELECT client_id ,
							eor_employee_id ,
							CASE WHEN YEAR(Work_Start_Date) = (   SELECT DISTINCT CASE WHEN iteration = 1
																							AND prev_data = 1 THEN
																						   preyear
																					   ELSE
																						   curyear
																				  END
																  FROM   #tmpyear
															  ) THEN numberOfWorkDays
								 ELSE 0
							END AS numberOfWorkDays ,
							totalNumberOfWorkDays AS totalNumberOfWorkDays ,
							work_state ,
							city
					 FROM   #employee_work_days_final
					 WHERE is_deleted=0
				 ) AS a
		GROUP BY client_id ,
				 eor_employee_id ,
				 work_state ,
				 city;
				 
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
			   COALESCE(t3.totalNumberOfWorkDays, 0) AS totalNumberOfWorkDays ,
               ISNULL(IIF(t1.work_start_date<prev.work_start_date,t1.work_start_date,prev.work_start_date), t1.work_start_date) AS first_worked_date ,
               @V_Week_number AS Processed_Week_Number ,
               t1.total_worked_hours,CONVERT(DATE,NULL) AS Rehired_Date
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
               LEFT JOIN #tmp_prev_work_start_date AS prev ON prev.Eor_Employee_Id = t1.Eor_Employee_Id
                                                              AND prev.Client_Id = t1.Client_Id
                                                              AND prev.Work_State = t1.Work_State
                                                              AND prev.City = t1.city
               LEFT JOIN #empdays t3 ON t3.Client_Id = t1.Client_Id
                                 AND t3.eor_employee_id = t1.Eor_Employee_Id
                                 AND t1.Work_State = t3.Work_State
                                 AND ISNULL(t1.city, '') = ISNULL(t3.city, '')
        WHERE  ee.Is_Deleted = 0;


        UPDATE rg
        SET    rg.first_start_date = zf.work_start_date ,
               rg.dg = ISNULL(DATEDIFF(DAY, rg.last_worked_date, zf.work_start_date),1)
        FROM   #tmp_for_rehiregapcheck rg
               JOIN #zz_hourly_cards_list_final zf ON zf.Client_Id = rg.client_id
                                                      AND zf.Eor_Employee_Id = rg.Eor_Employee_Id
               JOIN #tmp_sick_accrual_rule sr ON sr.State = zf.Work_State
                                                         AND sr.City = zf.city
                                                         AND sr.Rule_Id = rg.rule_id
														 AND sr.Is_Deleted=0 AND sr.Is_Active=1
        WHERE  YEAR(first_start_date) != (   SELECT CASE WHEN iteration = 1
                                                              AND prev_data = 1 THEN
=======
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

      SELECT     tcg.timecard_header_id,
                 tch.batch_id,
                 cpl.client_id,
                 pb.project_id,
                 tcg.union_local_id,
                 sheet.eor_employee_id,
                 tcg.work_start_date,
                 tcg.work_end_date,
                 tcg.schedule_occupation_id,
                 tcg.pay_type_code,
                 tcg.actual_work_hours,
                 CASE
                   WHEN (tcg.work_start_date >= sickRule.effective_date) THEN
                     tcg.sick_time_hours
                   ELSE
                     0
                 END AS worked_hours,
                 tcg.sick_time_hours AS total_worked_hours,
                 COALESCE(tcg.location_id, tch.location_id) AS location_id,
                 COALESCE(map.city, '') AS city,
                 loc.zip,
                 tcg.work_state,
                 sheet.pay_date,
                 tch.timecard_type_id,
                 1 AS is_worked_hours,
                 CASE
                   WHEN (tcg.work_start_date >= sickRule.effective_date) THEN
                     tcg.g_hours
                   ELSE
                     0
                 END AS woe_worked_hours,
                 tcg.g_hours AS woe_total_worked_hours,
                 CASE
                   WHEN (hso.description LIKE '%EXEMPT%'
                         AND hso.description NOT LIKE '%NON EXEMPT%') THEN
                     1
                   ELSE
                     0
                 END AS is_exempt,
                 CASE
                   WHEN pb.batch_type IN ('Adjustment', 'Reissue-Checks') THEN
                     1
                   ELSE
                     0
                 END is_adjustment
      INTO       #zz_hourly_cards_list
      FROM       #tmp_paysheet sheet
      INNER JOIN CapsPay.Tc_Timecard_Header tch WITH ( NOLOCK ) ON sheet.pay_sheet_id = tch.pay_sheet_id
                                                                   AND tch.is_deleted = 0
                                                                   AND tch.is_sick_time_processed = 0
      INNER JOIN CapsPay.Tc_Timecard_Gross tcg WITH ( NOLOCK ) ON tcg.timecard_header_id = tch.timecard_header_id
                                                                  AND tcg.is_deleted = 0
      INNER JOIN CapsPay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                        AND pb.is_deleted = 0
      INNER JOIN CapsPay.Cl_Project cpl ON cpl.project_id = pb.project_id
                                           AND cpl.is_deleted = 0
      INNER JOIN CapsPay.Cl_Project_Location loc WITH ( NOLOCK ) ON loc.project_location_id = COALESCE(tcg.project_location_id, tch.project_location_id)
                                                                    AND loc.is_deleted = 0
      INNER JOIN CapsPay.Pr_Pay_Type pt WITH ( NOLOCK ) ON pt.pay_type_id = tcg.pay_type_id
                                                           AND pt.is_deleted = 0
      INNER JOIN CapsPay.Em_Occupation eo WITH ( NOLOCK ) ON eo.occupation_id = tch.occupation_id
                                                             AND eo.is_deleted = 0
      INNER JOIN CapsPay.Hg_Schedule_Occupation hso WITH ( NOLOCK ) ON hso.schedule_occupation_id = COALESCE(tcg.schedule_occupation_id, eo.schedule_occupation_id)
      LEFT JOIN  CapsPay.Sick_Time_City_Zip_Code_Mapping map WITH ( NOLOCK ) ON map.state = loc.state
                                                                                AND loc.zip BETWEEN map.zip_from AND map.zip_to
                                                                                AND (tcg.work_start_date >= map.effective_date)
      LEFT JOIN  #tmp_sick_accrual_rule sickRule ON sickRule.state = tcg.work_state
                                                    AND sickRule.is_deleted = 0
                                                    AND sickrule.is_active = 1
                                                    AND sickRule.city = COALESCE(map.city, '')
                                                    AND (cpl.client_id = sickRule.clientid
                                                          OR sickRule.clientid = 0)
                                                    AND (sheet.eor_employee_id = sickRule.eoremployeeid
                                                          OR sickRule.eoremployeeid = 0)
      JOIN       CapsPay.Cl_Client cl ON cl.client_id = cpl.client_id
                                         AND cl.is_deleted = 0
      WHERE      pt.is_sicktime_accrual = 1
                 AND cl.is_sick_time_accrual = 1
                 AND tch.timecard_type_id != 5
                 AND YEAR(tcg.work_start_date) = (SELECT CASE
                                                           WHEN iteration = 1
                                                                AND prev_data = 1 THEN
>>>>>>> 780df50e65... re #3714 #3711 Chnages for Client and Client Employee Sick time
||||||| parent of 16b1677131... revert 3714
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

      SELECT     tcg.timecard_header_id,
                 tch.batch_id,
                 cpl.client_id,
                 pb.project_id,
                 tcg.union_local_id,
                 sheet.eor_employee_id,
                 tcg.work_start_date,
                 tcg.work_end_date,
                 tcg.schedule_occupation_id,
                 tcg.pay_type_code,
                 tcg.actual_work_hours,
                 CASE
                   WHEN (tcg.work_start_date >= sickRule.effective_date) THEN
                     tcg.sick_time_hours
                   ELSE
                     0
                 END AS worked_hours,
                 tcg.sick_time_hours AS total_worked_hours,
                 COALESCE(tcg.location_id, tch.location_id) AS location_id,
                 COALESCE(map.city, '') AS city,
                 loc.zip,
                 tcg.work_state,
                 sheet.pay_date,
                 tch.timecard_type_id,
                 1 AS is_worked_hours,
                 CASE
                   WHEN (tcg.work_start_date >= sickRule.effective_date) THEN
                     tcg.g_hours
                   ELSE
                     0
                 END AS woe_worked_hours,
                 tcg.g_hours AS woe_total_worked_hours,
                 CASE
                   WHEN (hso.description LIKE '%EXEMPT%'
                         AND hso.description NOT LIKE '%NON EXEMPT%') THEN
                     1
                   ELSE
                     0
                 END AS is_exempt,
                 CASE
                   WHEN pb.batch_type IN ('Adjustment', 'Reissue-Checks') THEN
                     1
                   ELSE
                     0
                 END is_adjustment
      INTO       #zz_hourly_cards_list
      FROM       #tmp_paysheet sheet
      INNER JOIN CapsPay.Tc_Timecard_Header tch WITH ( NOLOCK ) ON sheet.pay_sheet_id = tch.pay_sheet_id
                                                                   AND tch.is_deleted = 0
                                                                   AND tch.is_sick_time_processed = 0
      INNER JOIN CapsPay.Tc_Timecard_Gross tcg WITH ( NOLOCK ) ON tcg.timecard_header_id = tch.timecard_header_id
                                                                  AND tcg.is_deleted = 0
      INNER JOIN CapsPay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                        AND pb.is_deleted = 0
      INNER JOIN CapsPay.Cl_Project cpl ON cpl.project_id = pb.project_id
                                           AND cpl.is_deleted = 0
      INNER JOIN CapsPay.Cl_Project_Location loc WITH ( NOLOCK ) ON loc.project_location_id = COALESCE(tcg.project_location_id, tch.project_location_id)
                                                                    AND loc.is_deleted = 0
      INNER JOIN CapsPay.Pr_Pay_Type pt WITH ( NOLOCK ) ON pt.pay_type_id = tcg.pay_type_id
                                                           AND pt.is_deleted = 0
      INNER JOIN CapsPay.Em_Occupation eo WITH ( NOLOCK ) ON eo.occupation_id = tch.occupation_id
                                                             AND eo.is_deleted = 0
      INNER JOIN CapsPay.Hg_Schedule_Occupation hso WITH ( NOLOCK ) ON hso.schedule_occupation_id = COALESCE(tcg.schedule_occupation_id, eo.schedule_occupation_id)
      LEFT JOIN  CapsPay.Sick_Time_City_Zip_Code_Mapping map WITH ( NOLOCK ) ON map.state = loc.state
                                                                                AND loc.zip BETWEEN map.zip_from AND map.zip_to
                                                                                AND (tcg.work_start_date >= map.effective_date)
      LEFT JOIN  #tmp_sick_accrual_rule sickRule ON sickRule.state = tcg.work_state
                                                    AND sickRule.is_deleted = 0
                                                    AND sickrule.is_active = 1
                                                    AND sickRule.city = COALESCE(map.city, '')
                                                    AND (cpl.client_id = sickRule.clientid
                                                          OR sickRule.clientid = 0)
                                                    AND (sheet.eor_employee_id = sickRule.eoremployeeid
                                                          OR sickRule.eoremployeeid = 0)
      JOIN       CapsPay.Cl_Client cl ON cl.client_id = cpl.client_id
                                         AND cl.is_deleted = 0
      WHERE      pt.is_sicktime_accrual = 1
                 AND cl.is_sick_time_accrual = 1
                 AND tch.timecard_type_id != 5
                 AND YEAR(tcg.work_start_date) = (SELECT CASE
                                                           WHEN iteration = 1
                                                                AND prev_data = 1 THEN
                                                             preyear
                                                           ELSE
                                                             curyear
                                                         END
                                                  FROM   #tmpyear)
                 AND loc.state IN (SELECT DISTINCT
                                          state
                                   FROM   #tmp_sick_accrual_rule
                                   WHERE  cl.is_active = 1
                                          AND cl.is_deleted = 0)
                 AND pt.pay_type NOT IN ('SICK', '91', '432', '328');

      INSERT INTO #zz_hourly_cards_list
      SELECT     tcg.timecard_header_id,
                 tch.batch_id,
                 cpl.client_id,
                 pb.project_id,
                 tcg.union_local_id,
                 sheet.eor_employee_id,
                 tcg.work_start_date,
                 tcg.work_end_date,
                 tcg.schedule_occupation_id,
                 tcg.pay_type_code,
                 tcg.actual_work_hours,
                 CASE
                   WHEN (tcg.work_start_date >= sickRule.effective_date) THEN
                     COALESCE(tcg.sick_time_hours, 0)
                   ELSE
                     0
                 END AS worked_hours,
                 COALESCE(tcg.sick_time_hours, 0) AS total_worked_hours,
                 COALESCE(tcg.location_id, tch.location_id) AS location_id,
                 COALESCE(map.city, '') AS city,
                 loc.zip,
                 tcg.work_state,
                 sheet.pay_date,
                 tch.timecard_type_id,
                 1 AS is_worked_hours,
                 CASE
                   WHEN (tcg.work_start_date >= sickRule.effective_date) THEN
                     tcg.g_hours
                   ELSE
                     0
                 END AS woe_worked_hours,
                 tcg.g_hours AS woe_total_worked_hours,
                 CASE
                   WHEN (hso.description LIKE '%EXEMPT%'
                         AND hso.description NOT LIKE '%NON EXEMPT%') THEN
                     1
                   ELSE
                     0
                 END AS is_exempt,
                 CASE
                   WHEN pb.batch_type IN ('Adjustment', 'Reissue-Checks') THEN
                     1
                   ELSE
                     0
                 END is_adjustment
      FROM       #tmp_paysheet sheet
      INNER JOIN CapsPay.Tc_Timecard_Header tch WITH ( NOLOCK ) ON sheet.pay_sheet_id = tch.pay_sheet_id
                                                                   AND tch.is_deleted = 0
                                                                   AND tch.is_sick_time_processed = 0
      INNER JOIN CapsPay.Tc_Timecard_Gross tcg WITH ( NOLOCK ) ON tcg.timecard_header_id = tch.timecard_header_id
                                                                  AND tcg.is_deleted = 0
                                                                  AND YEAR(tcg.work_start_date) = (SELECT CASE
                                                                                                            WHEN iteration = 1
                                                                                                                 AND prev_data = 1 THEN
                                                                                                              preyear
                                                                                                            ELSE
                                                                                                              curyear
                                                                                                          END
                                                                                                   FROM   #tmpyear)
      INNER JOIN CapsPay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                        AND pb.is_deleted = 0
      INNER JOIN CapsPay.Cl_Project cpl ON cpl.project_id = pb.project_id
                                           AND cpl.is_deleted = 0
      INNER JOIN CapsPay.Cl_Project_Location loc WITH ( NOLOCK ) ON loc.project_location_id = COALESCE(tcg.project_location_id, tch.project_location_id)
                                                                    AND loc.is_deleted = 0
      INNER JOIN CapsPay.Pr_Pay_Type pt WITH ( NOLOCK ) ON pt.pay_type_id = tcg.pay_type_id
                                                           AND pt.is_deleted = 0
      INNER JOIN CapsPay.Em_Occupation eo WITH ( NOLOCK ) ON eo.occupation_id = tch.occupation_id
                                                             AND eo.is_deleted = 0
      INNER JOIN CapsPay.Hg_Schedule_Occupation hso WITH ( NOLOCK ) ON hso.schedule_occupation_id = COALESCE(tcg.schedule_occupation_id, eo.schedule_occupation_id)
                                                                       AND hso.is_deleted = 0
      LEFT JOIN  CapsPay.Sick_Time_City_Zip_Code_Mapping map WITH ( NOLOCK ) ON map.state = loc.state
                                                                                AND loc.zip BETWEEN map.zip_from AND map.zip_to
                                                                                AND (tcg.work_start_date >= map.effective_date)
      INNER JOIN #tmp_sick_accrual_rule sickRule ON sickRule.state = tcg.work_state
                                                    AND sickRule.is_deleted = 0
                                                    AND sickrule.is_active = 1
                                                    AND sickRule.city = COALESCE(map.city, '')
                                                    AND (sheet.client_id = sickRule.clientid
                                                          OR sickRule.clientid = 0)
                                                    AND (sheet.eor_employee_id = sickRule.eoremployeeid
                                                          OR sickRule.eoremployeeid = 0)
      JOIN       CapsPay.Cl_Client cl ON cl.client_id = cpl.client_id
                                         AND cl.is_deleted = 0
      WHERE      tch.timecard_type_id = 5
                 AND pt.is_sicktime_accrual = 1
                 AND cl.is_sick_time_accrual = 1
                 AND YEAR(tcg.work_start_date) = (SELECT CASE
                                                           WHEN iteration = 1
                                                                AND prev_data = 1 THEN
                                                             preyear
                                                           ELSE
                                                             curyear
                                                         END
                                                  FROM   #tmpyear)
                 AND loc.state IN (SELECT DISTINCT
                                          state
                                   FROM   #tmp_sick_accrual_rule
                                   WHERE  cl.is_active = 1
                                          AND cl.is_deleted = 0)
                 AND pt.pay_type NOT IN ('SICK', '91', '432', '328');

      INSERT INTO #zz_hourly_cards_list
      SELECT     tcg.timecard_header_id,
                 tch.batch_id,
                 cpl.client_id,
                 pb.project_id,
                 tcg.union_local_id,
                 sheet.eor_employee_id,
                 tcg.work_start_date,
                 tcg.work_end_date,
                 tcg.schedule_occupation_id,
                 tcg.pay_type_code,
                 tcg.actual_work_hours,
                 CASE
                   WHEN tcg.work_start_date >= sickRule.effective_date THEN
                     tcg.sick_time_hours
                   ELSE
                     0
                 END AS worked_hours,
                 tcg.sick_time_hours AS total_worked_hours,
                 COALESCE(tcg.location_id, tch.location_id) AS location_id,
                 COALESCE(map.city, '') AS city,
                 loc.zip,
                 tcg.work_state,
                 sheet.pay_date,
                 tch.timecard_type_id,
                 0 AS is_worked_hours,
                 CASE
                   WHEN (tcg.work_start_date >= sickRule.effective_date) THEN
                     tcg.g_hours
                   ELSE
                     0
                 END AS woe_worked_hours,
                 tcg.g_hours AS woe_total_worked_hours,
                 CASE
                   WHEN ((hso.description LIKE '%EXEMPT%'
                          AND hso.description NOT LIKE '%NON EXEMPT%')
                          OR sheet.eor_id = 3) THEN
                     1
                   ELSE
                     0
                 END is_exempt,
                 CASE
                   WHEN pb.batch_type IN ('Adjustment', 'Reissue-Checks') THEN
                     1
                   ELSE
                     0
                 END is_adjustment
      FROM       #tmp_paysheet sheet
      INNER JOIN CapsPay.Tc_Timecard_Header tch WITH ( NOLOCK ) ON sheet.pay_sheet_id = tch.pay_sheet_id
                                                                   AND tch.is_deleted = 0
                                                                   AND tch.is_sick_time_processed = 0
      INNER JOIN CapsPay.Tc_Timecard_Gross tcg WITH ( NOLOCK ) ON tcg.timecard_header_id = tch.timecard_header_id
                                                                  AND tcg.is_deleted = 0
      INNER JOIN CapsPay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                        AND pb.is_deleted = 0
      INNER JOIN CapsPay.Cl_Project cpl ON cpl.project_id = pb.project_id
                                           AND cpl.is_deleted = 0
      INNER JOIN CapsPay.Cl_Project_Location loc WITH ( NOLOCK ) ON loc.project_location_id = COALESCE(tcg.project_location_id, tch.project_location_id)
                                                                    AND loc.is_deleted = 0
      INNER JOIN CapsPay.Pr_Pay_Type pt WITH ( NOLOCK ) ON pt.pay_type_id = tcg.pay_type_id
                                                           AND pt.is_deleted = 0
      INNER JOIN CapsPay.Em_Occupation eo WITH ( NOLOCK ) ON eo.occupation_id = tch.occupation_id
                                                             AND eo.is_deleted = 0
      INNER JOIN CapsPay.Hg_Schedule_Occupation hso WITH ( NOLOCK ) ON hso.schedule_occupation_id = COALESCE(tcg.schedule_occupation_id, eo.schedule_occupation_id)
                                                                       AND hso.is_deleted = 0
      LEFT JOIN  CapsPay.Sick_Time_City_Zip_Code_Mapping map WITH ( NOLOCK ) ON map.state = loc.state
                                                                                AND loc.zip BETWEEN map.zip_from AND map.zip_to
                                                                                AND (tcg.work_start_date >= map.effective_date)
      INNER JOIN #tmp_sick_accrual_rule sickRule ON sickRule.state = tcg.work_state
                                                    AND sickRule.is_deleted = 0
                                                    AND sickrule.is_active = 1
                                                    AND sickRule.city = COALESCE(map.city, '')
                                                    AND (sheet.client_id = sickRule.clientid
                                                          OR sickRule.clientid = 0)
                                                    AND (sheet.eor_employee_id = sickRule.eoremployeeid
                                                          OR sickRule.eoremployeeid = 0)
      JOIN       CapsPay.Cl_Client cl ON cl.client_id = cpl.client_id
                                         AND cl.is_deleted = 0
      WHERE      pt.pay_type IN ('SICK', '91', '432', '328', '004')
                 AND cl.is_sick_time_accrual = 1
                 AND YEAR(tcg.work_start_date) = (SELECT CASE
                                                           WHEN iteration = 1
                                                                AND prev_data = 1 THEN
=======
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
               CASE WHEN ( tcg.Work_Start_Date >= sickRule.Effective_Date ) THEN
                        tcg.Sick_Time_Hours
                    ELSE 0
               END AS worked_hours ,
               tcg.Sick_Time_Hours AS total_worked_hours ,
               COALESCE(tcg.Location_Id, tch.Location_Id) AS location_id ,
               COALESCE(map.City, '') AS city ,
               loc.Zip ,
               tcg.Work_State ,
               sheet.Pay_Date ,
               tch.Timecard_Type_Id ,
               1 AS is_worked_hours ,
               CASE WHEN ( tcg.Work_Start_Date >= sickRule.Effective_Date ) THEN
                        tcg.G_Hours
                    ELSE 0
               END AS woe_worked_hours ,
               tcg.G_Hours AS woe_total_worked_hours ,
               CASE WHEN (   hso.Description LIKE '%EXEMPT%'
                             AND hso.Description NOT LIKE '%NON EXEMPT%'
                         ) THEN 1
                    ELSE 0
               END AS is_exempt ,
               CASE WHEN pb.Batch_Type IN ( 'Adjustment', 'Reissue-Checks' ) THEN
                        1
                    ELSE 0
               END is_adjustment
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
               INNER JOIN CapsPay.Cl_Project_Location loc WITH ( NOLOCK ) ON loc.Project_Location_Id = COALESCE(tcg.Project_Location_Id, tch.Project_Location_Id)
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
               LEFT JOIN #tmp_sick_accrual_rule sickRule ON sickRule.State = tcg.Work_State
                                                                    AND sickRule.Is_Deleted = 0 AND sickrule.Is_Active=1
                                                                    AND sickRule.City = COALESCE(map.City, '')
               JOIN CapsPay.Cl_Client cl ON cl.Client_Id = cpl.Client_Id
                                            AND cl.Is_Deleted = 0
        WHERE  pt.Is_Sicktime_Accrual = 1
               AND cl.Is_Sick_Time_Accrual = 1
               AND tch.Timecard_Type_Id != 5
               AND YEAR(tcg.Work_Start_Date) = (   SELECT CASE WHEN iteration = 1
                                                                    AND prev_data = 1 THEN
                                                                   preyear
                                                               ELSE curyear
                                                          END
                                                   FROM   #tmpyear
                                               )
               AND loc.State IN (   SELECT DISTINCT State
                                    FROM   #tmp_sick_accrual_rule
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
                           CASE WHEN ( tcg.Work_Start_Date >= sickRule.Effective_Date ) THEN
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
                           1 AS is_worked_hours ,
                           CASE WHEN ( tcg.Work_Start_Date >= sickRule.Effective_Date ) THEN
                                    tcg.G_Hours
                                ELSE 0
                           END AS woe_worked_hours ,
                           tcg.G_Hours AS woe_total_worked_hours ,
                           CASE WHEN (   hso.Description LIKE '%EXEMPT%'
                                         AND hso.Description NOT LIKE '%NON EXEMPT%'
                                     ) THEN 1
                                ELSE 0
                           END AS is_exempt ,
                           CASE WHEN pb.Batch_Type IN ( 'Adjustment' ,
                                                        'Reissue-Checks'
                                                      ) THEN
                                    1
                                ELSE 0
                           END is_adjustment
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
                           INNER JOIN CapsPay.Cl_Project_Location loc WITH ( NOLOCK ) ON loc.Project_Location_Id = COALESCE(tcg.Project_Location_Id, tch.Project_Location_Id)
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
                           INNER JOIN #tmp_sick_accrual_rule sickRule ON sickRule.State = tcg.Work_State
                                                                                 AND sickRule.Is_Deleted = 0 AND sickrule.Is_Active=1
                                                                                 AND sickRule.City = COALESCE(map.City, '')
                           JOIN CapsPay.Cl_Client cl ON cl.Client_Id = cpl.Client_Id
                                                        AND cl.Is_Deleted = 0
                    WHERE  tch.Timecard_Type_Id = 5
                           AND pt.Is_Sicktime_Accrual = 1
                           AND cl.Is_Sick_Time_Accrual = 1
                           AND YEAR(tcg.Work_Start_Date) = (   SELECT CASE WHEN iteration = 1
                                                                                AND prev_data = 1 THEN
                                                                               preyear
                                                                           ELSE
                                                                               curyear
                                                                      END
                                                               FROM   #tmpyear
                                                           )
                           AND loc.State IN (   SELECT DISTINCT State
                                                FROM   #tmp_sick_accrual_rule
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
                           CASE WHEN tcg.Work_Start_Date >= sickRule.Effective_Date THEN tcg.Sick_Time_Hours
                                  ELSE 0
                             END AS worked_hours ,
                           tcg.Sick_Time_Hours AS total_worked_hours ,
                           COALESCE(tcg.Location_Id, tch.Location_Id) AS location_id ,
                           COALESCE(map.City, '') AS city ,
                           loc.Zip ,
                           tcg.Work_State ,
                           sheet.Pay_Date ,
                           tch.Timecard_Type_Id ,
                           0 AS is_worked_hours ,
                           CASE WHEN ( tcg.Work_Start_Date >= sickRule.Effective_Date ) THEN
                                    tcg.G_Hours
                                ELSE 0
                           END AS woe_worked_hours ,
                           tcg.G_Hours AS woe_total_worked_hours ,
                           CASE WHEN (   (   hso.Description LIKE '%EXEMPT%'
                                             AND hso.Description NOT LIKE '%NON EXEMPT%'
                                         )
                                         OR sheet.Eor_Id = 3
                                     ) THEN 1
                                ELSE 0
                           END is_exempt ,
                           CASE WHEN pb.Batch_Type IN ( 'Adjustment' ,
                                                        'Reissue-Checks'
                                                      ) THEN
                                    1
                                ELSE 0
                           END is_adjustment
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
                           INNER JOIN CapsPay.Cl_Project_Location loc WITH ( NOLOCK ) ON loc.Project_Location_Id = COALESCE(tcg.Project_Location_Id, tch.Project_Location_Id)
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
                           INNER JOIN #tmp_sick_accrual_rule sickRule ON sickRule.State = tcg.Work_State
                                                                                 AND sickRule.Is_Deleted = 0 AND sickrule.Is_Active=1
                                                                                 AND sickRule.City = COALESCE(map.City, '')
                           JOIN CapsPay.Cl_Client cl ON cl.Client_Id = cpl.Client_Id
                                                        AND cl.Is_Deleted = 0
                    WHERE  pt.Pay_Type IN ( 'SICK', '91', '432', '328', '004' )
                           AND cl.Is_Sick_Time_Accrual = 1
                           AND YEAR(tcg.Work_Start_Date) = (   SELECT CASE WHEN iteration = 1
                                                                                AND prev_data = 1 THEN
                                                                               preyear
                                                                           ELSE
                                                                               curyear
                                                                      END
                                                               FROM   #tmpyear
                                                           )
                           AND loc.State IN (   SELECT DISTINCT State
                                                FROM   #tmp_sick_accrual_rule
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
               JOIN #tmp_sick_accrual_rule sa ON t.Work_State = sa.State
                                                         AND sa.City = t.city AND sa.Is_Active=1
                                                         AND sa.Is_Deleted = 0;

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
               AND t.Is_Carry_On_Rehire = 1
               AND t.Rehired_Days > 0
               AND t.is_worked_hours = 1;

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
                 INNER JOIN #tmp_sick_accrual_rule t2 ON COALESCE(t2.City, '') = COALESCE(t1.city, '')
                                                                 AND t1.Work_State = t2.State
                                                                 AND t2.Is_Deleted = 0
                                                                 AND t2.Is_Active = 1
        WHERE    t1.is_delete = 0
        GROUP BY t1.Client_Id ,
                 t1.Eor_Employee_Id ,
                 t1.Work_State ,
                 t1.city;

        IF EXISTS (   SELECT 1
                      FROM   #tmp_final_data tcf
                             JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.Timecard_Header_Id = tcf.Timecard_Header_Id
                                                                                AND tcha.Is_Deleted = 0
                      WHERE  ISNULL(tcha.Is_Negative_Adjustment, 0) = 1
                  )
            BEGIN
                UPDATE zf
                SET    work_end_date = a.Work_End_Date
                FROM   #zz_hourly_cards_list_final zf
                       JOIN (   SELECT   tcf.Client_Id ,
                                         tcf.Eor_Employee_Id ,
                                         MAX(tcf.Work_End_Date) AS Work_End_Date ,
                                         tcf.Work_State ,
                                         tcf.city
                                FROM     #tmp_final_data tcf
                                         LEFT JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.Timecard_Header_Id = tcf.Timecard_Header_Id
                                                                                                 AND tcha.Is_Deleted = 0
                                         INNER JOIN #tmp_sick_accrual_rule t2 ON COALESCE(t2.City, '') = COALESCE(tcf.city, '')
                                                                                         AND tcf.Work_State = t2.State
                                                                                         AND t2.Is_Deleted = 0
                                                                                         AND t2.Is_Active = 1
                                WHERE    ISNULL(tcha.Is_Negative_Adjustment, 0) = 0
                                GROUP BY tcf.Client_Id ,
                                         tcf.Eor_Employee_Id ,
                                         tcf.Work_State ,
                                         tcf.city
                            ) AS a ON a.Client_Id = zf.Client_Id
                                      AND a.Eor_Employee_Id = zf.Eor_Employee_Id
                                      AND a.Work_State = zf.Work_State
                                      AND ISNULL(a.city, '') = ISNULL(
                                                                         zf.city ,
                                                                         ''
                                                                     );
            END;

        SET @V_Week_number = ( SELECT DATEPART(
                                                  wk ,
                                          (   SELECT MIN(pay_date)
                                              FROM   #zz_hourly_cards_list_final
                                          )
                                              )
                             );

        SELECT   MIN(wdata.first_worked_date) AS work_start_date ,
                 wdata.Eor_Employee_Id ,
                 wdata.Client_Id ,
                 wdata.Work_State ,
                 wdata.City
        INTO     #tmp_prev_work_start_date
        FROM     CapsPay.Sick_Time_Accrual_Caps_Weekly_Data wdata
                 JOIN #zz_hourly_cards_list_final fdata ON wdata.Eor_Employee_Id = fdata.Eor_Employee_Id
                                                           AND wdata.Client_Id = fdata.Client_Id
                                                           AND wdata.Work_State = fdata.Work_State
                                                           AND (   wdata.City = fdata.city
                                                                   OR wdata.City = ''
                                                               )
                                                           AND wdata.is_deleted = 0
        GROUP BY wdata.Eor_Employee_Id ,
                 wdata.Client_Id ,
                 wdata.Work_State ,
                 wdata.City;

		UPDATE pws SET pws.work_start_date=fempwd.Work_Start_Date
		FROM #first_work_date_empwd fempwd
		JOIN #tmp_prev_work_start_date pws ON fempwd.client_id=pws.Client_Id AND fempwd.eor_employee_id=pws.Eor_Employee_Id AND fempwd.work_state=pws.Work_State AND fempwd.city=pws.City
		WHERE pws.work_start_date!=fempwd.Work_Start_Date


		SELECT   client_id ,
				 eor_employee_id ,
				 work_state ,
				 city ,
				 SUM(a.numberOfWorkDays) AS numberOfWorkDays ,
				 SUM(totalNumberOfWorkDays) AS totalNumberOfWorkDays
		INTO     #empdays
		FROM     (   SELECT client_id ,
							eor_employee_id ,
							CASE WHEN YEAR(Work_Start_Date) = (   SELECT DISTINCT CASE WHEN iteration = 1
																							AND prev_data = 1 THEN
																						   preyear
																					   ELSE
																						   curyear
																				  END
																  FROM   #tmpyear
															  ) THEN numberOfWorkDays
								 ELSE 0
							END AS numberOfWorkDays ,
							totalNumberOfWorkDays AS totalNumberOfWorkDays ,
							work_state ,
							city
					 FROM   #employee_work_days_final
					 WHERE is_deleted=0
				 ) AS a
		GROUP BY client_id ,
				 eor_employee_id ,
				 work_state ,
				 city;
				 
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
			   COALESCE(t3.totalNumberOfWorkDays, 0) AS totalNumberOfWorkDays ,
               ISNULL(IIF(t1.work_start_date<prev.work_start_date,t1.work_start_date,prev.work_start_date), t1.work_start_date) AS first_worked_date ,
               @V_Week_number AS Processed_Week_Number ,
               t1.total_worked_hours,CONVERT(DATE,NULL) AS Rehired_Date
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
               LEFT JOIN #tmp_prev_work_start_date AS prev ON prev.Eor_Employee_Id = t1.Eor_Employee_Id
                                                              AND prev.Client_Id = t1.Client_Id
                                                              AND prev.Work_State = t1.Work_State
                                                              AND prev.City = t1.city
               LEFT JOIN #empdays t3 ON t3.Client_Id = t1.Client_Id
                                 AND t3.eor_employee_id = t1.Eor_Employee_Id
                                 AND t1.Work_State = t3.Work_State
                                 AND ISNULL(t1.city, '') = ISNULL(t3.city, '')
        WHERE  ee.Is_Deleted = 0;


        UPDATE rg
        SET    rg.first_start_date = zf.work_start_date ,
               rg.dg = ISNULL(DATEDIFF(DAY, rg.last_worked_date, zf.work_start_date),1)
        FROM   #tmp_for_rehiregapcheck rg
               JOIN #zz_hourly_cards_list_final zf ON zf.Client_Id = rg.client_id
                                                      AND zf.Eor_Employee_Id = rg.Eor_Employee_Id
               JOIN #tmp_sick_accrual_rule sr ON sr.State = zf.Work_State
                                                         AND sr.City = zf.city
                                                         AND sr.Rule_Id = rg.rule_id
														 AND sr.Is_Deleted=0 AND sr.Is_Active=1
        WHERE  YEAR(first_start_date) != (   SELECT CASE WHEN iteration = 1
                                                              AND prev_data = 1 THEN
>>>>>>> 16b1677131... revert 3714
                                                             preyear
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
                                                         ELSE curyear
                                                    END
                                             FROM   #tmpyear
                                         );

		;WITH lwdcheck
		AS(SELECT   sw.Client_Id ,
                    sw.Eor_Employee_Id ,
                    sr.Rule_Id ,
                    MAX(sw.Last_Worked_Date) AS Last_Worked_Date
        FROM     CapsPay.Sick_Time_Accrual_Caps_Weekly_Data sw
                    JOIN #tmp_sick_accrual_rule sr ON sr.City = sw.City
                                                            AND sr.State = sw.Work_State
															AND sr.Is_Active=1 AND sr.Is_Deleted=0
                    JOIN #tmp_for_rehiregapcheck rg ON rg.Client_Id = sw.Client_Id
                                                    AND rg.Eor_Employee_Id = sw.Eor_Employee_Id
                                                    AND rg.Rule_Id = sr.Rule_Id
													GROUP BY sw.Client_Id ,
                    sw.Eor_Employee_Id ,
                    sr.Rule_Id )

        UPDATE org
        SET    org.last_worked_date = a.Last_Worked_Date ,
               org.dg = ISNULL(DATEDIFF(DAY, a.Last_Worked_Date, org.first_start_date),1)
        FROM   #tmp_for_rehiregapcheck org
               JOIN (   SELECT   sw.Client_Id ,
                                 sw.Eor_Employee_Id ,
                                 sw.Rule_Id ,
                                 sw.Last_Worked_Date AS Last_Worked_Date
                        FROM     lwdcheck sw
                                 JOIN #tmp_for_rehiregapcheck rg ON rg.Client_Id = sw.Client_Id
                                                                    AND rg.Eor_Employee_Id = sw.Eor_Employee_Id
                                                                    AND rg.Rule_Id = sw.Rule_Id
                        WHERE    sw.Last_Worked_Date != rg.Last_Worked_Date
                                 AND NOT EXISTS (   SELECT 1
                                                    FROM   #tmpyear
                                                    WHERE  iteration = 1
                                                           AND prev_data = 1
                                                )
                    ) AS a ON org.client_id = a.Client_Id
                              AND org.eor_employee_id = a.Eor_Employee_Id
                              AND org.rule_id = a.Rule_Id;


        UPDATE wf
        SET    wf.first_worked_date = fempwd.work_start_date
        FROM   #tmp_weekly_final_data wf
		JOIN #first_work_date_empwd fempwd ON fempwd.client_id=wf.Client_Id AND wf.Eor_Employee_Id=fempwd.Eor_Employee_Id
		AND wf.Work_State=fempwd.Work_State AND wf.city=fempwd.city


		IF OBJECT_ID('tempdb..#tmp_sick_time_accrual_caps_weekly_data') IS NOT NULL
		DROP TABLE #tmp_sick_time_accrual_caps_weekly_data

        SELECT t1.Client_Id ,
               t1.Eor_Employee_Id ,
               t1.Work_State ,
               sickRule.City ,
               t1.worked_hours ,
               t1.sick_time_applied_hours ,
               t1.work_end_date ,
               t1.Eor_Hire_Date ,
               CONVERT(DATE, NULL) AS rehire_date ,
               t1.pay_date ,
               t1.number_of_employees ,
               t1.numberOfWorkDays ,
			   t1.totalNumberOfWorkDays ,
               FORMAT(GETDATE(), 'yyyy-MM-dd') AS last_run_date ,
               0 AS is_processed ,
               t1.first_worked_date ,
               t1.Processed_Week_Number ,
               t1.total_worked_hours ,
               sickRule.Rule_Id
        INTO   #tmp_sick_time_accrual_caps_weekly_data
        FROM   #tmp_weekly_final_data t1
               INNER JOIN #tmp_sick_accrual_rule sickRule ON sickRule.State = t1.Work_State
                                                                     AND (   ISNULL(
                                                                                       sickRule.City ,
                                                                                       ''
                                                                                   ) = ISNULL(
                                                                                                 t1.city ,
                                                                                                 ''
                                                                                             )
                                                                             OR ISNULL(
                                                                                          sickRule.City ,
                                                                                          ''
                                                                                      ) = ''
                                                                         )
                                                                     AND sickRule.Is_Active = 1
                                                                     AND sickRule.Is_Deleted = 0;

		UPDATE sw SET sw.totalNumberOfWorkDays=empd.totalNumberOfWorkDays
		FROM #tmp_sick_time_accrual_caps_weekly_data sw
		JOIN #empdays empd ON sw.Client_Id=empd.Client_Id
		AND sw.Eor_Employee_Id=empd.Eor_Employee_Id AND sw.Work_State=empd.work_state AND sw.City=empd.city
		WHERE  empd.city='' AND sw.Work_State='CA'
		AND sw.totalNumberOfWorkDays!=empd.totalNumberOfWorkDays
		
		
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
                                                                   total_worked_hours,Total_Worked_Days
                                                               )
                    SELECT Client_Id ,
                           Eor_Employee_Id ,
                           Work_State ,
                           City ,
                           worked_hours ,
                           sick_time_applied_hours ,
                           work_end_date ,
                           Eor_Hire_Date ,
                           rehire_date ,
                           pay_date ,
                           number_of_employees ,
                           numberOfWorkDays ,
                           last_run_date ,
                           is_processed ,
                           first_worked_date ,
                           Processed_Week_Number ,
                           total_worked_hours,totalNumberOfWorkDays
                    FROM   #tmp_sick_time_accrual_caps_weekly_data;
    END;

||||||| parent of 7bdd599a7c... re #3714 #3711 Reverted Changes
                                                           ELSE
                                                             curyear
                                                         END
                                                  FROM   #tmpyear)
                 AND loc.state IN (SELECT DISTINCT
                                          state
                                   FROM   CapsPay.Sick_Time_Accrual_Rule
                                   WHERE  is_active = 1
                                          AND is_deleted = 0)
                 AND pt.pay_type NOT IN ('SICK', '91', '432', '328');

      INSERT INTO #zz_hourly_cards_list
      SELECT     tcg.timecard_header_id,
                 tch.batch_id,
                 cpl.client_id,
                 pb.project_id,
                 tcg.union_local_id,
                 sheet.eor_employee_id,
                 tcg.work_start_date,
                 tcg.work_end_date,
                 tcg.schedule_occupation_id,
                 tcg.pay_type_code,
                 tcg.actual_work_hours,
                 CASE
                   WHEN (tcg.work_start_date >= sickRule.effective_date) THEN
                     COALESCE(tcg.sick_time_hours, 0)
                   ELSE
                     0
                 END AS worked_hours,
                 COALESCE(tcg.sick_time_hours, 0) AS total_worked_hours,
                 COALESCE(tcg.location_id, tch.location_id) AS location_id,
                 COALESCE(map.city, '') AS city,
                 loc.zip,
                 tcg.work_state,
                 sheet.pay_date,
                 tch.timecard_type_id,
                 1 AS is_worked_hours,
                 CASE
                   WHEN (hso.description LIKE '%EXEMPT%'
                         AND hso.description NOT LIKE '%NON EXEMPT%') THEN
                     0
                   ELSE
                     1
                 END AS is_exempt
      FROM       #tmp_paysheet sheet
      INNER JOIN CapsPay.Tc_Timecard_Header tch WITH ( NOLOCK ) ON sheet.pay_sheet_id = tch.pay_sheet_id
                                                                   AND tch.is_deleted = 0
                                                                   AND tch.is_sick_time_processed = 0
      INNER JOIN CapsPay.Tc_Timecard_Gross tcg WITH ( NOLOCK ) ON tcg.timecard_header_id = tch.timecard_header_id
                                                                  AND tcg.is_deleted = 0
                                                                  AND YEAR(tcg.work_start_date) = (SELECT CASE
                                                                                                            WHEN iteration = 1
                                                                                                                 AND prev_data = 1 THEN
                                                                                                              preyear
                                                                                                            ELSE
                                                                                                              curyear
                                                                                                          END
                                                                                                   FROM   #tmpyear)
      INNER JOIN CapsPay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                        AND pb.is_deleted = 0
      INNER JOIN CapsPay.Cl_Project cpl ON cpl.project_id = pb.project_id
                                           AND cpl.is_deleted = 0
      INNER JOIN CapsPay.Em_Project_Employee epe ON epe.project_employee_id = tch.project_employee_id
                                                    AND epe.is_deleted = 0
      INNER JOIN CapsPay.Cl_Project_Location loc WITH ( NOLOCK ) ON loc.project_id = epe.project_id
                                                                    AND loc.project_location_id = COALESCE(tcg.project_location_id, tch.project_location_id)
                                                                    AND loc.is_deleted = 0
      INNER JOIN CapsPay.Pr_Pay_Type pt WITH ( NOLOCK ) ON pt.pay_type_id = tcg.pay_type_id
                                                           AND pt.is_deleted = 0
      INNER JOIN CapsPay.Em_Occupation eo WITH ( NOLOCK ) ON eo.occupation_id = tch.occupation_id
                                                             AND eo.is_deleted = 0
      INNER JOIN CapsPay.Hg_Schedule_Occupation hso WITH ( NOLOCK ) ON hso.schedule_occupation_id = COALESCE(tcg.schedule_occupation_id, eo.schedule_occupation_id)
                                                                       AND hso.is_deleted = 0
      LEFT JOIN  CapsPay.Sick_Time_City_Zip_Code_Mapping map WITH ( NOLOCK ) ON map.state = loc.state
                                                                                AND loc.zip BETWEEN map.zip_from AND map.zip_to
                                                                                AND (tcg.work_start_date >= map.effective_date)
      INNER JOIN CapsPay.Sick_Time_Accrual_Rule sickRule ON sickRule.state = tcg.work_state
                                                            AND sickRule.is_deleted = 0
                                                            AND sickRule.city = COALESCE(map.city, '')
      WHERE      tch.timecard_type_id = 5
                 AND pt.is_sicktime_accrual = 1
                 AND cpl.is_sick_time_accrual = 1
                 AND YEAR(tcg.work_start_date) = (SELECT CASE
                                                           WHEN iteration = 1
                                                                AND prev_data = 1 THEN
                                                             preyear
                                                           ELSE
                                                             curyear
                                                         END
                                                  FROM   #tmpyear)
                 AND loc.state IN (SELECT DISTINCT
                                          state
                                   FROM   CapsPay.Sick_Time_Accrual_Rule
                                   WHERE  is_active = 1
                                          AND is_deleted = 0)
                 AND pt.pay_type NOT IN ('SICK', '91', '432', '328');

      INSERT INTO #zz_hourly_cards_list
      SELECT     tcg.timecard_header_id,
                 tch.batch_id,
                 cpl.client_id,
                 pb.project_id,
                 tcg.union_local_id,
                 sheet.eor_employee_id,
                 tcg.work_start_date,
                 tcg.work_end_date,
                 tcg.schedule_occupation_id,
                 tcg.pay_type_code,
                 tcg.actual_work_hours,
                 CASE
                   WHEN ((hso.description LIKE '%EXEMPT%'
                          AND hso.description NOT LIKE '%NON EXEMPT%')
                          OR sheet.eor_id = 3)
                        AND (tcg.work_start_date >= sickRule.effective_date) THEN
                     (CASE
                        WHEN DATEDIFF(DAY, tcg.work_start_date, tcg.work_end_date) > 0
                             AND tcg.g_hours = 1 THEN
                          tcg.g_hours * 8 * (DATEDIFF( DAY, tcg.work_start_date, tcg.work_end_date )
                                             + 1)
                        WHEN tcg.g_hours <= 1 THEN
                          tcg.g_hours * 8
                        ELSE
                          tcg.g_hours
                      END)
                   WHEN (tcg.work_start_date >= sickRule.effective_date) THEN
                     tcg.g_hours
                   ELSE
                     0
                 END AS worked_hours,
                 CASE
                   WHEN ((hso.description LIKE '%EXEMPT%'
                          AND hso.description NOT LIKE '%NON EXEMPT%')
                          OR sheet.eor_id = 3) THEN
                     (CASE
                        WHEN DATEDIFF(DAY, tcg.work_start_date, tcg.work_end_date) > 0
                             AND tcg.g_hours = 1 THEN
                          tcg.g_hours * 8 * (DATEDIFF( DAY, tcg.work_start_date, tcg.work_end_date )
                                             + 1)
                        WHEN tcg.g_hours <= 1 THEN
                          tcg.g_hours * 8
                        ELSE
                          tcg.g_hours
                      END)
                   ELSE
                     tcg.g_hours
                 END AS total_worked_hours,
                 COALESCE(tcg.location_id, tch.location_id) AS location_id,
                 COALESCE(map.city, '') AS city,
                 loc.zip,
                 tcg.work_state,
                 sheet.pay_date,
                 tch.timecard_type_id,
                 0 AS is_worked_hours,
                 CASE
                   WHEN ((hso.description LIKE '%EXEMPT%'
                          AND hso.description NOT LIKE '%NON EXEMPT%')
                          OR sheet.eor_id = 3) THEN
                     1
                   ELSE
                     0
                 END is_exempt
      FROM       #tmp_paysheet sheet
      INNER JOIN CapsPay.Tc_Timecard_Header tch WITH ( NOLOCK ) ON sheet.pay_sheet_id = tch.pay_sheet_id
                                                                   AND tch.is_deleted = 0
                                                                   AND tch.is_sick_time_processed = 0
      INNER JOIN CapsPay.Tc_Timecard_Gross tcg WITH ( NOLOCK ) ON tcg.timecard_header_id = tch.timecard_header_id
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
      INNER JOIN CapsPay.Pr_Pay_Type pt WITH ( NOLOCK ) ON pt.pay_type_id = tcg.pay_type_id
                                                           AND pt.is_deleted = 0
      INNER JOIN CapsPay.Em_Occupation eo WITH ( NOLOCK ) ON eo.occupation_id = tch.occupation_id
                                                             AND eo.is_deleted = 0
      INNER JOIN CapsPay.Hg_Schedule_Occupation hso WITH ( NOLOCK ) ON hso.schedule_occupation_id = COALESCE(tcg.schedule_occupation_id, eo.schedule_occupation_id)
                                                                       AND hso.is_deleted = 0
      LEFT JOIN  CapsPay.Sick_Time_City_Zip_Code_Mapping map WITH ( NOLOCK ) ON map.state = loc.state
                                                                                AND loc.zip BETWEEN map.zip_from AND map.zip_to
                                                                                AND (tcg.work_start_date >= map.effective_date)
      INNER JOIN CapsPay.Sick_Time_Accrual_Rule sickRule ON sickRule.state = tcg.work_state
                                                            AND sickRule.is_deleted = 0
                                                            AND sickRule.city = COALESCE(map.city, '')
      WHERE      pt.pay_type IN ('SICK', '91', '432', '328', '004')
                 AND cpl.is_sick_time_accrual = 1
                 AND YEAR(tcg.work_start_date) = (SELECT CASE
                                                           WHEN iteration = 1
                                                                AND prev_data = 1 THEN
                                                             preyear
                                                           ELSE
                                                             curyear
                                                         END
                                                  FROM   #tmpyear)
<<<<<<< HEAD
                 AND loc.state IN (SELECT DISTINCT
                                          state
                                   FROM   CapsPay.Sick_Time_Accrual_Rule
                                   WHERE  is_active = 1
                                          AND is_deleted = 0);

      /*Below Update statement is to fix for exempt employees if pay units more than one on the same day*/
      UPDATE T
      SET    t.worked_hours = T.actual_work_hours,
             t.total_worked_hours = T.actual_work_hours
      FROM   #zz_hourly_cards_list t
             JOIN (SELECT eor_employee_id,
                          work_start_date
                   FROM   #zz_hourly_cards_list
                   WHERE  is_worked_hours = 0
                          AND is_exempt = 1
                   GROUP  BY
                    eor_employee_id,
                    work_start_date
                   HAVING
                    COUNT(*) > 1) AS a ON a.eor_employee_id = t.eor_employee_id
                                          AND a.work_start_date = t.work_start_date
      WHERE  T.is_worked_hours = 0
             AND T.is_exempt = 1
             AND T.actual_work_hours != T.worked_hours

      -- Hard code for warner brothers
      UPDATE #zz_hourly_cards_list
      SET    city = ''
      WHERE  work_state = 'CA'
             AND client_id = 10057;

      IF OBJECT_ID('tempdb..#tmp_final_data') IS NOT NULL
        DROP TABLE #tmp_final_data;

      SELECT timecard_header_id,
             batch_id,
             client_id,
             project_id,
             union_local_id,
             eor_employee_id,
             work_start_date,
             work_end_date,
             ISNULL(LAG(work_end_date)
                      OVER (
                        PARTITION BY eor_employee_id
                        ORDER BY work_end_date ), work_start_date) AS prev_work_end_date,
             DATEDIFF(DAY, ISNULL(LAG(work_end_date)
                                    OVER (
                                      PARTITION BY eor_employee_id
                                      ORDER BY work_end_date ), work_start_date), work_start_date) AS daysgap,
             ROW_NUMBER()
               OVER (
                 PARTITION BY eor_employee_id
                 ORDER BY work_end_date ) AS rownum,
             schedule_occupation_id,
             pay_type_code,
             actual_work_hours,
             worked_hours,
             total_worked_hours,
             location_id,
             t.city,
             t.zip,
             work_state,
             pay_date,
             timecard_type_id,
             is_worked_hours,
             sa.rehired_days,
             sa.is_carry_on_rehire,
             0 AS is_delete
      INTO   #tmp_final_data
      FROM   #zz_hourly_cards_list t
      JOIN   CapsPay.Sick_Time_Accrual_Rule sa ON t.work_state = sa.state
                                                  AND sa.city = t.city
                                                  AND sa.is_deleted = 0;

      IF OBJECT_ID('tempdb..#empmaxrecord') IS NOT NULL
        DROP TABLE #empmaxrecord;

      SELECT mr.eor_employee_id,
             t.rownum
      INTO   #empmaxrecord
      FROM   #tmp_final_data t
      JOIN   (SELECT eor_employee_id,
                     MAX(rownum) AS maxrownum
              FROM   #tmp_final_data
              GROUP  BY
               eor_employee_id) AS mr ON mr.eor_employee_id = t.eor_employee_id
      WHERE  t.daysgap >= t.rehired_days
             AND t.is_carry_on_rehire = 1
             AND t.is_worked_hours = 1;

      UPDATE T
      SET    t.is_delete = 1
      FROM   #tmp_final_data t
             INNER JOIN #empmaxrecord e ON t.eor_employee_id = e.eor_employee_id
      WHERE  T.rownum < e.rownum;

      IF OBJECT_ID('tempdb..#zz_hourly_cards_list_final') IS NOT NULL
        DROP TABLE #zz_hourly_cards_list_final;

      SELECT     t1.client_id,
                 t1.eor_employee_id,
                 MIN(t1.work_start_date) AS work_start_date,
                 MAX(t1.work_end_date) AS work_end_date,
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
                 t1.work_state,
                 t1.city,
                 MAX(t1.pay_date) AS pay_date
      INTO       #zz_hourly_cards_list_final
      FROM       #tmp_final_data t1
      INNER JOIN CapsPay.Sick_Time_Accrual_Rule t2 ON COALESCE(t2.city, '') = COALESCE(t1.city, '')
                                                      AND t1.work_state = t2.state
                                                      AND t2.is_deleted = 0
                                                      AND t2.is_active = 1
      WHERE      t1.is_delete = 0
      GROUP      BY
        t1.client_id,
        t1.eor_employee_id,
        t1.work_state,
        t1.city;

      IF EXISTS(SELECT 1
                FROM   #tmp_final_data tcf
                JOIN   CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tcf.timecard_header_id
                                                                     AND tcha.is_deleted = 0
                WHERE  ISNULL(tcha.is_negative_adjustment, 0) = 1)
        BEGIN
            UPDATE Zf
            SET    work_end_date = a.work_end_date
            FROM   #zz_hourly_cards_list_final zf
                   JOIN (SELECT     tcf.client_id,
                                    tcf.eor_employee_id,
                                    MAX(tcf.work_end_date) AS Work_End_Date,
                                    tcf.work_state,
                                    tcf.city
                         FROM       #tmp_final_data tcf
                         LEFT JOIN  CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tcf.timecard_header_id
                                                                                  AND tcha.is_deleted = 0
                         INNER JOIN CapsPay.Sick_Time_Accrual_Rule t2 ON COALESCE(t2.city, '') = COALESCE(tcf.city, '')
                                                                         AND tcf.work_state = t2.state
                                                                         AND t2.is_deleted = 0
                                                                         AND t2.is_active = 1
                         WHERE      ISNULL(tcha.is_negative_adjustment, 0) = 0
                         GROUP      BY
                          tcf.client_id,
                          tcf.eor_employee_id,
                          tcf.work_state,
                          tcf.city) AS a ON a.client_id = zf.client_id
                                            AND a.eor_employee_id = zf.eor_employee_id
                                            AND a.work_state = zf.work_state
                                            AND ISNULL(a.city, '') = ISNULL(zf.city, '')
        END

      IF OBJECT_ID('tempdb..#employee_work_days') IS NOT NULL
        DROP TABLE #employee_work_days;

      SELECT     ig.client_id AS client_id,
                 sheet.eor_employee_id AS eor_employee_id,
                 tch.batch_id,
                 tch.timecard_header_id,
                 tcg.work_state,
                 tcg.work_start_date,
                 tcg.work_end_date,
                 CASE
                   WHEN ISNULL(MAX(tcha.timecard_header_adjustment_id), 0) != 0 THEN
                     (DATEDIFF(DAY, tcg.work_start_date, tcg.work_end_date)
                      + 1) * -1
                   ELSE
                     DATEDIFF(DAY, tcg.work_start_date, tcg.work_end_date)
                     + 1
                 END AS numberOfWorkDays,
                 zip.city AS city
      INTO       #employee_work_days
      FROM       CapsPay.Ps_Pay_Sheet sheet WITH ( NOLOCK )
      INNER JOIN #tmp_paysheet ps ON ps.pay_sheet_id = sheet.pay_sheet_id
      INNER JOIN #zz_hourly_cards_list_final t1 ON t1.eor_employee_id = sheet.eor_employee_id
      INNER JOIN CapsPay.Pr_Invoice_Group ig WITH ( NOLOCK ) ON ig.invoice_group_id = sheet.invoice_group_id
      INNER JOIN (SELECT DISTINCT
                         client_id,
                         work_state
                  FROM   #zz_hourly_cards_list_final) tf1 ON tf1.client_id = ig.client_id
      INNER JOIN CapsPay.Tc_Timecard_Header tch WITH ( NOLOCK ) ON tch.pay_sheet_id = sheet.pay_sheet_id
                                                                   AND tch.is_sick_time_processed = 0
      LEFT JOIN  CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                               AND tcha.is_deleted = 0
                                                               AND tcha.is_negative_adjustment = 1
      INNER JOIN CapsPay.Tc_Timecard_Gross tcg WITH ( NOLOCK ) ON tcg.timecard_header_id = tch.timecard_header_id
      INNER JOIN CapsPay.Cl_Project_Location loc WITH ( NOLOCK ) ON loc.project_location_id = COALESCE(tcg.project_location_id, tch.project_location_id)
                                                                    AND loc.is_deleted = 0
      INNER JOIN CapsPay.Sick_Time_Accrual_Rule sickRule ON sickRule.state = tcg.work_state
                                                            AND sickRule.is_deleted = 0
      LEFT JOIN  CapsPay.Sick_Time_City_Zip_Code_Mapping zip ON zip.state = loc.state
                                                                AND (loc.zip BETWEEN zip.zip_from AND zip.zip_to
                                                                      OR ISNULL(zip.city, '') = '')
      WHERE      sheet.is_deleted = 0
                 AND ig.is_deleted = 0
                 AND tch.is_deleted = 0
                 AND tcg.is_deleted = 0
                 AND ig.is_sent_to_accounting = 1
                 AND sheet.pay_date >= '2014-01-01'
                 AND tcg.work_start_date >= '2014-01-01'
                 AND YEAR(tcg.work_start_date) = (SELECT CASE
                                                           WHEN iteration = 1
                                                                AND prev_data = 1 THEN
                                                             preyear
                                                           ELSE
                                                             curyear
                                                         END
                                                  FROM   #tmpyear)
      GROUP      BY
        ig.client_id,
        sheet.eor_employee_id,
        tch.batch_id,
        tch.timecard_header_id,
        tcg.work_start_date,
        tcg.work_end_date,
        tcg.work_state,
        zip.city;

      SET @V_Week_number = (SELECT DATEPART(wk, (SELECT MIN(pay_date)
                                                 FROM   #zz_hourly_cards_list_final)));

      SELECT MIN(wdata.first_worked_date) AS work_start_date,
             wdata.eor_employee_id,
             wdata.client_id,
             wdata.work_state,
             wdata.city
      INTO   #tmp_prev_work_start_date
      FROM   CapsPay.Sick_Time_Accrual_Caps_Weekly_Data wdata
      JOIN   #zz_hourly_cards_list_final fdata ON wdata.eor_employee_id = fdata.eor_employee_id
                                                  AND wdata.client_id = fdata.client_id
                                                  AND wdata.work_state = fdata.work_state
                                                  AND (wdata.city = fdata.city
                                                        OR wdata.city = '')
                                                  AND wdata.is_deleted = 0
      GROUP  BY
        wdata.eor_employee_id,
        wdata.client_id,
        wdata.work_state,
        wdata.city

      SELECT     DISTINCT
                 t1.client_id,
                 t1.eor_employee_id,
                 t1.work_state,
                 t1.city,
                 t1.worked_hours,
                 t1.sick_time_applied_hours,
                 t1.work_end_date,
                 ee.eor_hire_date,
                 t1.pay_date,
                 t2.number_of_employees,
                 COALESCE(t3.numberofworkdays, 0) AS numberOfWorkDays,
                 ISNULL(prev.work_start_date, t1.work_start_date) AS first_worked_date,
                 @V_Week_number AS Processed_Week_Number,
                 t1.total_worked_hours
      INTO       #tmp_weekly_final_data
      FROM       #zz_hourly_cards_list_final t1
      INNER JOIN CapsPay.Eo_Eor_Employee ee WITH ( NOLOCK ) ON ee.eor_employee_id = t1.eor_employee_id
      INNER JOIN (SELECT     ig.client_id AS client_id,
                             COUNT(DISTINCT sheet.eor_employee_id) number_of_employees
                  FROM       CapsPay.Ps_Pay_Sheet sheet
                  INNER JOIN CapsPay.Pr_Invoice_Group ig WITH ( NOLOCK ) ON ig.invoice_group_id = sheet.invoice_group_id
                  WHERE      sheet.is_deleted = 0
                             AND ig.is_deleted = 0
                             AND sheet.pay_date >= '2014-01-01'
                  GROUP      BY
                   ig.client_id) t2 ON t2.client_id = t1.client_id
      LEFT JOIN  #tmp_prev_work_start_date AS prev ON prev.eor_employee_id = t1.eor_employee_id
                                                      AND prev.client_id = t1.client_id
                                                      AND prev.work_state = t1.work_state
                                                      AND prev.city = t1.city
      LEFT JOIN  (SELECT client_id,
                         eor_employee_id,
                         SUM(numberofworkdays) AS numberOfWorkDays,
                         work_state,
                         city
                  FROM   #employee_work_days
                  GROUP  BY
                   client_id,
                   eor_employee_id,
                   work_state,
                   city) t3 ON t3.client_id = t1.client_id
                               AND t3.eor_employee_id = t1.eor_employee_id
                               AND t1.work_state = t3.work_state
                               AND ISNULL(t1.city, '') = ISNULL(t3.city, '')
      WHERE      ee.is_deleted = 0;

      UPDATE Wf
      SET    wf.first_worked_date = rg.first_start_date
      FROM   #tmp_weekly_final_data wf
             JOIN CapsPay.Sick_Time_Accrual_Rule sr ON wf.work_state = sr.state
                                                       AND ISNULL(wf.city, '') = sr.city
             JOIN #tmp_for_rehiregapcheck rg ON wf.client_id = rg.client_id
                                                AND wf.eor_employee_id = rg.eor_employee_id
                                                AND sr.rule_id = rg.rule_id
                                                AND sr.is_deleted = 0
      WHERE  sr.is_carry_on_rehire = 1
             AND rg.dg > sr.rehired_days

      SELECT     t1.client_id,
                 t1.eor_employee_id,
                 t1.work_state,
                 sickRule.city,
                 t1.worked_hours,
                 t1.sick_time_applied_hours,
                 t1.work_end_date,
                 t1.eor_hire_date,
                 CONVERT(DATE, NULL) AS rehire_date,
                 t1.pay_date,
                 t1.number_of_employees,
                 t1.numberofworkdays,
                 FORMAT(GETDATE(), 'yyyy-MM-dd') AS last_run_date,
                 0 AS is_processed,
                 t1.first_worked_date,
                 t1.processed_week_number,
                 t1.total_worked_hours,
                 sickRule.rule_id
      INTO       #tmp_sick_time_accrual_caps_weekly_data
      FROM       #tmp_weekly_final_data t1
      INNER JOIN CapsPay.Sick_Time_Accrual_Rule sickRule ON sickRule.state = t1.work_state
                                                            AND (ISNULL(sickRule.city, '') = ISNULL(t1.city, '')
                                                                  OR ISNULL(sickRule.city, '') = '')
                                                            AND sickRule.is_active = 1
                                                            AND sickRule.is_deleted = 0;

      UPDATE Sw
      SET    sw.first_worked_date = IIF(sr.is_carry_on_rehire = 1
                                        AND rg.dg > sr.rehired_days, Sw.first_worked_date, prev.work_start_date)
      FROM   #tmp_sick_time_accrual_caps_weekly_data sw
             JOIN #tmp_prev_work_start_date prev ON prev.client_id = sw.client_id
                                                    AND prev.eor_employee_id = sw.eor_employee_id
                                                    AND prev.work_state = sw.work_state
                                                    AND prev.city = sw.city
             JOIN #tmp_for_rehiregapcheck rg ON sw.client_id = rg.client_id
                                                AND sw.eor_employee_id = rg.eor_employee_id
                                                AND sw.rule_id = rg.rule_id
             JOIN CapsPay.Sick_Time_Accrual_Rule sr ON sr.rule_id = rg.rule_id
      WHERE  Sw.work_state = 'CA'
             AND Sw.first_worked_date != prev.work_start_date
             AND Sw.city = ''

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
                   total_worked_hours)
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
             total_worked_hours
      FROM   #tmp_sick_time_accrual_caps_weekly_data;
<<<<<<< HEAD
  END; 
=======
                                                           ELSE
                                                             curyear
                                                         END
                                                  FROM   #tmpyear)
                 AND loc.state IN (SELECT DISTINCT
                                          state
                                   FROM   CapsPay.Sick_Time_Accrual_Rule
                                   WHERE  is_active = 1
                                          AND is_deleted = 0)
                 AND pt.pay_type NOT IN ('SICK', '91', '432', '328');

      INSERT INTO #zz_hourly_cards_list
      SELECT     tcg.timecard_header_id,
                 tch.batch_id,
                 cpl.client_id,
                 pb.project_id,
                 tcg.union_local_id,
                 sheet.eor_employee_id,
                 tcg.work_start_date,
                 tcg.work_end_date,
                 tcg.schedule_occupation_id,
                 tcg.pay_type_code,
                 tcg.actual_work_hours,
                 CASE
                   WHEN (tcg.work_start_date >= sickRule.effective_date) THEN
                     COALESCE(tcg.sick_time_hours, 0)
                   ELSE
                     0
                 END AS worked_hours,
                 COALESCE(tcg.sick_time_hours, 0) AS total_worked_hours,
                 COALESCE(tcg.location_id, tch.location_id) AS location_id,
                 COALESCE(map.city, '') AS city,
                 loc.zip,
                 tcg.work_state,
                 sheet.pay_date,
                 tch.timecard_type_id,
                 1 AS is_worked_hours,
                 CASE
                   WHEN (hso.description LIKE '%EXEMPT%'
                         AND hso.description NOT LIKE '%NON EXEMPT%') THEN
                     0
                   ELSE
                     1
                 END AS is_exempt
      FROM       #tmp_paysheet sheet
      INNER JOIN CapsPay.Tc_Timecard_Header tch WITH ( NOLOCK ) ON sheet.pay_sheet_id = tch.pay_sheet_id
                                                                   AND tch.is_deleted = 0
                                                                   AND tch.is_sick_time_processed = 0
      INNER JOIN CapsPay.Tc_Timecard_Gross tcg WITH ( NOLOCK ) ON tcg.timecard_header_id = tch.timecard_header_id
                                                                  AND tcg.is_deleted = 0
                                                                  AND YEAR(tcg.work_start_date) = (SELECT CASE
                                                                                                            WHEN iteration = 1
                                                                                                                 AND prev_data = 1 THEN
                                                                                                              preyear
                                                                                                            ELSE
                                                                                                              curyear
                                                                                                          END
                                                                                                   FROM   #tmpyear)
      INNER JOIN CapsPay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                        AND pb.is_deleted = 0
      INNER JOIN CapsPay.Cl_Project cpl ON cpl.project_id = pb.project_id
                                           AND cpl.is_deleted = 0
      INNER JOIN CapsPay.Em_Project_Employee epe ON epe.project_employee_id = tch.project_employee_id
                                                    AND epe.is_deleted = 0
      INNER JOIN CapsPay.Cl_Project_Location loc WITH ( NOLOCK ) ON loc.project_id = epe.project_id
                                                                    AND loc.project_location_id = COALESCE(tcg.project_location_id, tch.project_location_id)
                                                                    AND loc.is_deleted = 0
      INNER JOIN CapsPay.Pr_Pay_Type pt WITH ( NOLOCK ) ON pt.pay_type_id = tcg.pay_type_id
                                                           AND pt.is_deleted = 0
      INNER JOIN CapsPay.Em_Occupation eo WITH ( NOLOCK ) ON eo.occupation_id = tch.occupation_id
                                                             AND eo.is_deleted = 0
      INNER JOIN CapsPay.Hg_Schedule_Occupation hso WITH ( NOLOCK ) ON hso.schedule_occupation_id = COALESCE(tcg.schedule_occupation_id, eo.schedule_occupation_id)
                                                                       AND hso.is_deleted = 0
      LEFT JOIN  CapsPay.Sick_Time_City_Zip_Code_Mapping map WITH ( NOLOCK ) ON map.state = loc.state
                                                                                AND loc.zip BETWEEN map.zip_from AND map.zip_to
                                                                                AND (tcg.work_start_date >= map.effective_date)
      INNER JOIN CapsPay.Sick_Time_Accrual_Rule sickRule ON sickRule.state = tcg.work_state
                                                            AND sickRule.is_deleted = 0
                                                            AND sickRule.city = COALESCE(map.city, '')
      WHERE      tch.timecard_type_id = 5
                 AND pt.is_sicktime_accrual = 1
                 AND cpl.is_sick_time_accrual = 1
                 AND YEAR(tcg.work_start_date) = (SELECT CASE
                                                           WHEN iteration = 1
                                                                AND prev_data = 1 THEN
                                                             preyear
                                                           ELSE
                                                             curyear
                                                         END
                                                  FROM   #tmpyear)
                 AND loc.state IN (SELECT DISTINCT
                                          state
                                   FROM   CapsPay.Sick_Time_Accrual_Rule
                                   WHERE  is_active = 1
                                          AND is_deleted = 0)
                 AND pt.pay_type NOT IN ('SICK', '91', '432', '328');

      INSERT INTO #zz_hourly_cards_list
      SELECT     tcg.timecard_header_id,
                 tch.batch_id,
                 cpl.client_id,
                 pb.project_id,
                 tcg.union_local_id,
                 sheet.eor_employee_id,
                 tcg.work_start_date,
                 tcg.work_end_date,
                 tcg.schedule_occupation_id,
                 tcg.pay_type_code,
                 tcg.actual_work_hours,
                 CASE
                   WHEN ((hso.description LIKE '%EXEMPT%'
                          AND hso.description NOT LIKE '%NON EXEMPT%')
                          OR sheet.eor_id = 3)
                        AND (tcg.work_start_date >= sickRule.effective_date) THEN
                     (CASE
                        WHEN DATEDIFF(DAY, tcg.work_start_date, tcg.work_end_date) > 0
                             AND tcg.g_hours = 1 THEN
                          tcg.g_hours * 8 * (DATEDIFF( DAY, tcg.work_start_date, tcg.work_end_date )
                                             + 1)
                        WHEN tcg.g_hours <= 1 THEN
                          tcg.g_hours * 8
                        ELSE
                          tcg.g_hours
                      END)
                   WHEN (tcg.work_start_date >= sickRule.effective_date) THEN
                     tcg.g_hours
                   ELSE
                     0
                 END AS worked_hours,
                 CASE
                   WHEN ((hso.description LIKE '%EXEMPT%'
                          AND hso.description NOT LIKE '%NON EXEMPT%')
                          OR sheet.eor_id = 3) THEN
                     (CASE
                        WHEN DATEDIFF(DAY, tcg.work_start_date, tcg.work_end_date) > 0
                             AND tcg.g_hours = 1 THEN
                          tcg.g_hours * 8 * (DATEDIFF( DAY, tcg.work_start_date, tcg.work_end_date )
                                             + 1)
                        WHEN tcg.g_hours <= 1 THEN
                          tcg.g_hours * 8
                        ELSE
                          tcg.g_hours
                      END)
                   ELSE
                     tcg.g_hours
                 END AS total_worked_hours,
                 COALESCE(tcg.location_id, tch.location_id) AS location_id,
                 COALESCE(map.city, '') AS city,
                 loc.zip,
                 tcg.work_state,
                 sheet.pay_date,
                 tch.timecard_type_id,
                 0 AS is_worked_hours,
                 CASE
                   WHEN ((hso.description LIKE '%EXEMPT%'
                          AND hso.description NOT LIKE '%NON EXEMPT%')
                          OR sheet.eor_id = 3) THEN
                     1
                   ELSE
                     0
                 END is_exempt
      FROM       #tmp_paysheet sheet
      INNER JOIN CapsPay.Tc_Timecard_Header tch WITH ( NOLOCK ) ON sheet.pay_sheet_id = tch.pay_sheet_id
                                                                   AND tch.is_deleted = 0
                                                                   AND tch.is_sick_time_processed = 0
      INNER JOIN CapsPay.Tc_Timecard_Gross tcg WITH ( NOLOCK ) ON tcg.timecard_header_id = tch.timecard_header_id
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
      INNER JOIN CapsPay.Pr_Pay_Type pt WITH ( NOLOCK ) ON pt.pay_type_id = tcg.pay_type_id
                                                           AND pt.is_deleted = 0
      INNER JOIN CapsPay.Em_Occupation eo WITH ( NOLOCK ) ON eo.occupation_id = tch.occupation_id
                                                             AND eo.is_deleted = 0
      INNER JOIN CapsPay.Hg_Schedule_Occupation hso WITH ( NOLOCK ) ON hso.schedule_occupation_id = COALESCE(tcg.schedule_occupation_id, eo.schedule_occupation_id)
                                                                       AND hso.is_deleted = 0
      LEFT JOIN  CapsPay.Sick_Time_City_Zip_Code_Mapping map WITH ( NOLOCK ) ON map.state = loc.state
                                                                                AND loc.zip BETWEEN map.zip_from AND map.zip_to
                                                                                AND (tcg.work_start_date >= map.effective_date)
      INNER JOIN CapsPay.Sick_Time_Accrual_Rule sickRule ON sickRule.state = tcg.work_state
                                                            AND sickRule.is_deleted = 0
                                                            AND sickRule.city = COALESCE(map.city, '')
      WHERE      pt.pay_type IN ('SICK', '91', '432', '328', '004')
                 AND cpl.is_sick_time_accrual = 1
                 AND YEAR(tcg.work_start_date) = (SELECT CASE
                                                           WHEN iteration = 1
                                                                AND prev_data = 1 THEN
                                                             preyear
                                                           ELSE
                                                             curyear
                                                         END
                                                  FROM   #tmpyear)
                 AND loc.state IN (SELECT DISTINCT
                                          state
                                   FROM   CapsPay.Sick_Time_Accrual_Rule
                                   WHERE  is_active = 1
                                          AND is_deleted = 0);

      /*Below Update statement is to fix for exempt employees if pay units more than one on the same day*/
      UPDATE T
      SET    t.worked_hours = T.actual_work_hours,
             t.total_worked_hours = T.actual_work_hours
      FROM   #zz_hourly_cards_list t
             JOIN (SELECT eor_employee_id,
                          work_start_date
                   FROM   #zz_hourly_cards_list
                   WHERE  is_worked_hours = 0
                          AND is_exempt = 1
                   GROUP  BY
                    eor_employee_id,
                    work_start_date
                   HAVING
                    COUNT(*) > 1) AS a ON a.eor_employee_id = t.eor_employee_id
                                          AND a.work_start_date = t.work_start_date
      WHERE  T.is_worked_hours = 0
             AND T.is_exempt = 1
             AND T.actual_work_hours != T.worked_hours

      -- Hard code for warner brothers
      UPDATE #zz_hourly_cards_list
      SET    city = ''
      WHERE  work_state = 'CA'
             AND client_id = 10057;

      IF OBJECT_ID('tempdb..#tmp_final_data') IS NOT NULL
        DROP TABLE #tmp_final_data;

      SELECT timecard_header_id,
             batch_id,
             client_id,
             project_id,
             union_local_id,
             eor_employee_id,
             work_start_date,
             work_end_date,
             ISNULL(LAG(work_end_date)
                      OVER (
                        PARTITION BY eor_employee_id
                        ORDER BY work_end_date ), work_start_date) AS prev_work_end_date,
             DATEDIFF(DAY, ISNULL(LAG(work_end_date)
                                    OVER (
                                      PARTITION BY eor_employee_id
                                      ORDER BY work_end_date ), work_start_date), work_start_date) AS daysgap,
             ROW_NUMBER()
               OVER (
                 PARTITION BY eor_employee_id
                 ORDER BY work_end_date ) AS rownum,
             schedule_occupation_id,
             pay_type_code,
             actual_work_hours,
             worked_hours,
             total_worked_hours,
             location_id,
             t.city,
             t.zip,
             work_state,
             pay_date,
             timecard_type_id,
             is_worked_hours,
             sa.rehired_days,
             sa.is_carry_on_rehire,
             0 AS is_delete
      INTO   #tmp_final_data
      FROM   #zz_hourly_cards_list t
      JOIN   CapsPay.Sick_Time_Accrual_Rule sa ON t.work_state = sa.state
                                                  AND sa.city = t.city
                                                  AND sa.is_deleted = 0;

      IF OBJECT_ID('tempdb..#empmaxrecord') IS NOT NULL
        DROP TABLE #empmaxrecord;

      SELECT mr.eor_employee_id,
             t.rownum
      INTO   #empmaxrecord
      FROM   #tmp_final_data t
      JOIN   (SELECT eor_employee_id,
                     MAX(rownum) AS maxrownum
              FROM   #tmp_final_data
              GROUP  BY
               eor_employee_id) AS mr ON mr.eor_employee_id = t.eor_employee_id
      WHERE  t.daysgap >= t.rehired_days
             AND t.is_carry_on_rehire = 1
             AND t.is_worked_hours = 1;

      UPDATE T
      SET    t.is_delete = 1
      FROM   #tmp_final_data t
             INNER JOIN #empmaxrecord e ON t.eor_employee_id = e.eor_employee_id
      WHERE  T.rownum < e.rownum;

      IF OBJECT_ID('tempdb..#zz_hourly_cards_list_final') IS NOT NULL
        DROP TABLE #zz_hourly_cards_list_final;

      SELECT     t1.client_id,
                 t1.eor_employee_id,
                 MIN(t1.work_start_date) AS work_start_date,
                 MAX(t1.work_end_date) AS work_end_date,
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
                 t1.work_state,
                 t1.city,
                 MAX(t1.pay_date) AS pay_date
      INTO       #zz_hourly_cards_list_final
      FROM       #tmp_final_data t1
      INNER JOIN CapsPay.Sick_Time_Accrual_Rule t2 ON COALESCE(t2.city, '') = COALESCE(t1.city, '')
                                                      AND t1.work_state = t2.state
                                                      AND t2.is_deleted = 0
                                                      AND t2.is_active = 1
      WHERE      t1.is_delete = 0
      GROUP      BY
        t1.client_id,
        t1.eor_employee_id,
        t1.work_state,
        t1.city;

      IF EXISTS(SELECT 1
                FROM   #tmp_final_data tcf
                JOIN   CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tcf.timecard_header_id
                                                                     AND tcha.is_deleted = 0
                WHERE  ISNULL(tcha.is_negative_adjustment, 0) = 1)
        BEGIN
            UPDATE Zf
            SET    work_end_date = a.work_end_date
            FROM   #zz_hourly_cards_list_final zf
                   JOIN (SELECT     tcf.client_id,
                                    tcf.eor_employee_id,
                                    MAX(tcf.work_end_date) AS Work_End_Date,
                                    tcf.work_state,
                                    tcf.city
                         FROM       #tmp_final_data tcf
                         LEFT JOIN  CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tcf.timecard_header_id
                                                                                  AND tcha.is_deleted = 0
                         INNER JOIN CapsPay.Sick_Time_Accrual_Rule t2 ON COALESCE(t2.city, '') = COALESCE(tcf.city, '')
                                                                         AND tcf.work_state = t2.state
                                                                         AND t2.is_deleted = 0
                                                                         AND t2.is_active = 1
                         WHERE      ISNULL(tcha.is_negative_adjustment, 0) = 0
                         GROUP      BY
                          tcf.client_id,
                          tcf.eor_employee_id,
                          tcf.work_state,
                          tcf.city) AS a ON a.client_id = zf.client_id
                                            AND a.eor_employee_id = zf.eor_employee_id
                                            AND a.work_state = zf.work_state
                                            AND ISNULL(a.city, '') = ISNULL(zf.city, '')
        END

      IF OBJECT_ID('tempdb..#employee_work_days') IS NOT NULL
        DROP TABLE #employee_work_days;

      SELECT     ig.client_id AS client_id,
                 sheet.eor_employee_id AS eor_employee_id,
                 tch.batch_id,
                 tch.timecard_header_id,
                 tcg.work_state,
                 tcg.work_start_date,
                 tcg.work_end_date,
                 CASE
                   WHEN ISNULL(MAX(tcha.timecard_header_adjustment_id), 0) != 0 THEN
                     (DATEDIFF(DAY, tcg.work_start_date, tcg.work_end_date)
                      + 1) * -1
                   ELSE
                     DATEDIFF(DAY, tcg.work_start_date, tcg.work_end_date)
                     + 1
                 END AS numberOfWorkDays,
                 zip.city AS city
      INTO       #employee_work_days
      FROM       CapsPay.Ps_Pay_Sheet sheet WITH ( NOLOCK )
      INNER JOIN #tmp_paysheet ps ON ps.pay_sheet_id = sheet.pay_sheet_id
      INNER JOIN #zz_hourly_cards_list_final t1 ON t1.eor_employee_id = sheet.eor_employee_id
      INNER JOIN CapsPay.Pr_Invoice_Group ig WITH ( NOLOCK ) ON ig.invoice_group_id = sheet.invoice_group_id
      INNER JOIN (SELECT DISTINCT
                         client_id,
                         work_state
                  FROM   #zz_hourly_cards_list_final) tf1 ON tf1.client_id = ig.client_id
      INNER JOIN CapsPay.Tc_Timecard_Header tch WITH ( NOLOCK ) ON tch.pay_sheet_id = sheet.pay_sheet_id
                                                                   AND tch.is_sick_time_processed = 0
      LEFT JOIN  CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                               AND tcha.is_deleted = 0
                                                               AND tcha.is_negative_adjustment = 1
      INNER JOIN CapsPay.Tc_Timecard_Gross tcg WITH ( NOLOCK ) ON tcg.timecard_header_id = tch.timecard_header_id
      INNER JOIN CapsPay.Cl_Project_Location loc WITH ( NOLOCK ) ON loc.project_location_id = COALESCE(tcg.project_location_id, tch.project_location_id)
                                                                    AND loc.is_deleted = 0
      INNER JOIN CapsPay.Sick_Time_Accrual_Rule sickRule ON sickRule.state = tcg.work_state
                                                            AND sickRule.is_deleted = 0
      LEFT JOIN  CapsPay.Sick_Time_City_Zip_Code_Mapping zip ON zip.state = loc.state
                                                                AND (loc.zip BETWEEN zip.zip_from AND zip.zip_to
                                                                      OR ISNULL(zip.city, '') = '')
      WHERE      sheet.is_deleted = 0
                 AND ig.is_deleted = 0
                 AND tch.is_deleted = 0
                 AND tcg.is_deleted = 0
                 AND ig.is_sent_to_accounting = 1
                 AND sheet.pay_date >= '2014-01-01'
                 AND tcg.work_start_date >= '2014-01-01'
                 AND YEAR(tcg.work_start_date) = (SELECT CASE
                                                           WHEN iteration = 1
                                                                AND prev_data = 1 THEN
                                                             preyear
                                                           ELSE
                                                             curyear
                                                         END
                                                  FROM   #tmpyear)
      GROUP      BY
        ig.client_id,
        sheet.eor_employee_id,
        tch.batch_id,
        tch.timecard_header_id,
        tcg.work_start_date,
        tcg.work_end_date,
        tcg.work_state,
        zip.city;

      SET @V_Week_number = (SELECT DATEPART(wk, (SELECT MIN(pay_date)
                                                 FROM   #zz_hourly_cards_list_final)));

      SELECT MIN(wdata.first_worked_date) AS work_start_date,
             wdata.eor_employee_id,
             wdata.client_id,
             wdata.work_state,
             wdata.city
      INTO   #tmp_prev_work_start_date
      FROM   CapsPay.Sick_Time_Accrual_Caps_Weekly_Data wdata
      JOIN   #zz_hourly_cards_list_final fdata ON wdata.eor_employee_id = fdata.eor_employee_id
                                                  AND wdata.client_id = fdata.client_id
                                                  AND wdata.work_state = fdata.work_state
                                                  AND (wdata.city = fdata.city
                                                        OR wdata.city = '')
                                                  AND wdata.is_deleted = 0
      GROUP  BY
        wdata.eor_employee_id,
        wdata.client_id,
        wdata.work_state,
        wdata.city

      SELECT     DISTINCT
                 t1.client_id,
                 t1.eor_employee_id,
                 t1.work_state,
                 t1.city,
                 t1.worked_hours,
                 t1.sick_time_applied_hours,
                 t1.work_end_date,
                 ee.eor_hire_date,
                 t1.pay_date,
                 t2.number_of_employees,
                 COALESCE(t3.numberofworkdays, 0) AS numberOfWorkDays,
                 ISNULL(prev.work_start_date, t1.work_start_date) AS first_worked_date,
                 @V_Week_number AS Processed_Week_Number,
                 t1.total_worked_hours
      INTO       #tmp_weekly_final_data
      FROM       #zz_hourly_cards_list_final t1
      INNER JOIN CapsPay.Eo_Eor_Employee ee WITH ( NOLOCK ) ON ee.eor_employee_id = t1.eor_employee_id
      INNER JOIN (SELECT     ig.client_id AS client_id,
                             COUNT(DISTINCT sheet.eor_employee_id) number_of_employees
                  FROM       CapsPay.Ps_Pay_Sheet sheet
                  INNER JOIN CapsPay.Pr_Invoice_Group ig WITH ( NOLOCK ) ON ig.invoice_group_id = sheet.invoice_group_id
                  WHERE      sheet.is_deleted = 0
                             AND ig.is_deleted = 0
                             AND sheet.pay_date >= '2014-01-01'
                  GROUP      BY
                   ig.client_id) t2 ON t2.client_id = t1.client_id
      LEFT JOIN  #tmp_prev_work_start_date AS prev ON prev.eor_employee_id = t1.eor_employee_id
                                                      AND prev.client_id = t1.client_id
                                                      AND prev.work_state = t1.work_state
                                                      AND prev.city = t1.city
      LEFT JOIN  (SELECT client_id,
                         eor_employee_id,
                         SUM(numberofworkdays) AS numberOfWorkDays,
                         work_state,
                         city
                  FROM   #employee_work_days
                  GROUP  BY
                   client_id,
                   eor_employee_id,
                   work_state,
                   city) t3 ON t3.client_id = t1.client_id
                               AND t3.eor_employee_id = t1.eor_employee_id
                               AND t1.work_state = t3.work_state
                               AND ISNULL(t1.city, '') = ISNULL(t3.city, '')
      WHERE      ee.is_deleted = 0;

      UPDATE Wf
      SET    wf.first_worked_date = rg.first_start_date
      FROM   #tmp_weekly_final_data wf
             JOIN CapsPay.Sick_Time_Accrual_Rule sr ON wf.work_state = sr.state
                                                       AND ISNULL(wf.city, '') = sr.city
             JOIN #tmp_for_rehiregapcheck rg ON wf.client_id = rg.client_id
                                                AND wf.eor_employee_id = rg.eor_employee_id
                                                AND sr.rule_id = rg.rule_id
                                                AND sr.is_deleted = 0
      WHERE  sr.is_carry_on_rehire = 1
             AND rg.dg > sr.rehired_days

      SELECT     t1.client_id,
                 t1.eor_employee_id,
                 t1.work_state,
                 sickRule.city,
                 t1.worked_hours,
                 t1.sick_time_applied_hours,
                 t1.work_end_date,
                 t1.eor_hire_date,
                 CONVERT(DATE, NULL) AS rehire_date,
                 t1.pay_date,
                 t1.number_of_employees,
                 t1.numberofworkdays,
                 FORMAT(GETDATE(), 'yyyy-MM-dd') AS last_run_date,
                 0 AS is_processed,
                 t1.first_worked_date,
                 t1.processed_week_number,
                 t1.total_worked_hours,
                 sickRule.rule_id
      INTO       #tmp_sick_time_accrual_caps_weekly_data
      FROM       #tmp_weekly_final_data t1
      INNER JOIN CapsPay.Sick_Time_Accrual_Rule sickRule ON sickRule.state = t1.work_state
                                                            AND (ISNULL(sickRule.city, '') = ISNULL(t1.city, '')
                                                                  OR ISNULL(sickRule.city, '') = '')
                                                            AND sickRule.is_active = 1
                                                            AND sickRule.is_deleted = 0;

      UPDATE Sw
      SET    sw.first_worked_date = IIF(sr.is_carry_on_rehire = 1
                                        AND rg.dg > sr.rehired_days, Sw.first_worked_date, prev.work_start_date)
      FROM   #tmp_sick_time_accrual_caps_weekly_data sw
             JOIN #tmp_prev_work_start_date prev ON prev.client_id = sw.client_id
                                                    AND prev.eor_employee_id = sw.eor_employee_id
                                                    AND prev.work_state = sw.work_state
                                                    AND prev.city = sw.city
             JOIN #tmp_for_rehiregapcheck rg ON sw.client_id = rg.client_id
                                                AND sw.eor_employee_id = rg.eor_employee_id
                                                AND sw.rule_id = rg.rule_id
             JOIN CapsPay.Sick_Time_Accrual_Rule sr ON sr.rule_id = rg.rule_id
      WHERE  Sw.work_state = 'CA'
             AND Sw.first_worked_date != prev.work_start_date
             AND Sw.city = ''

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
                   total_worked_hours)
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
             total_worked_hours
      FROM   #tmp_sick_time_accrual_caps_weekly_data;
  END;

GO 
>>>>>>> 7bdd599a7c... re #3714 #3711 Reverted Changes
||||||| parent of 74fb353597... re #3714 #3711 Reverted Changes
  END; 
=======
  END;

GO 
>>>>>>> 74fb353597... re #3714 #3711 Reverted Changes
||||||| parent of 780df50e65... re #3714 #3711 Chnages for Client and Client Employee Sick time
                                                         ELSE curyear
                                                    END
                                             FROM   #tmpyear
                                         );

		;WITH lwdcheck
		AS(SELECT   sw.Client_Id ,
                    sw.Eor_Employee_Id ,
                    sr.Rule_Id ,
                    MAX(sw.Last_Worked_Date) AS Last_Worked_Date
        FROM     CapsPay.Sick_Time_Accrual_Caps_Weekly_Data sw
                    JOIN #tmp_sick_accrual_rule sr ON sr.City = sw.City
                                                            AND sr.State = sw.Work_State
															AND sr.Is_Active=1 AND sr.Is_Deleted=0
                    JOIN #tmp_for_rehiregapcheck rg ON rg.Client_Id = sw.Client_Id
                                                    AND rg.Eor_Employee_Id = sw.Eor_Employee_Id
                                                    AND rg.Rule_Id = sr.Rule_Id
													GROUP BY sw.Client_Id ,
                    sw.Eor_Employee_Id ,
                    sr.Rule_Id )

        UPDATE org
        SET    org.last_worked_date = a.Last_Worked_Date ,
               org.dg = ISNULL(DATEDIFF(DAY, a.Last_Worked_Date, org.first_start_date),1)
        FROM   #tmp_for_rehiregapcheck org
               JOIN (   SELECT   sw.Client_Id ,
                                 sw.Eor_Employee_Id ,
                                 sw.Rule_Id ,
                                 sw.Last_Worked_Date AS Last_Worked_Date
                        FROM     lwdcheck sw
                                 JOIN #tmp_for_rehiregapcheck rg ON rg.Client_Id = sw.Client_Id
                                                                    AND rg.Eor_Employee_Id = sw.Eor_Employee_Id
                                                                    AND rg.Rule_Id = sw.Rule_Id
                        WHERE    sw.Last_Worked_Date != rg.Last_Worked_Date
                                 AND NOT EXISTS (   SELECT 1
                                                    FROM   #tmpyear
                                                    WHERE  iteration = 1
                                                           AND prev_data = 1
                                                )
                    ) AS a ON org.client_id = a.Client_Id
                              AND org.eor_employee_id = a.Eor_Employee_Id
                              AND org.rule_id = a.Rule_Id;


        UPDATE wf
        SET    wf.first_worked_date = fempwd.work_start_date
        FROM   #tmp_weekly_final_data wf
		JOIN #first_work_date_empwd fempwd ON fempwd.client_id=wf.Client_Id AND wf.Eor_Employee_Id=fempwd.Eor_Employee_Id
		AND wf.Work_State=fempwd.Work_State AND wf.city=fempwd.city


		IF OBJECT_ID('tempdb..#tmp_sick_time_accrual_caps_weekly_data') IS NOT NULL
		DROP TABLE #tmp_sick_time_accrual_caps_weekly_data

        SELECT t1.Client_Id ,
               t1.Eor_Employee_Id ,
               t1.Work_State ,
               sickRule.City ,
               t1.worked_hours ,
               t1.sick_time_applied_hours ,
               t1.work_end_date ,
               t1.Eor_Hire_Date ,
               CONVERT(DATE, NULL) AS rehire_date ,
               t1.pay_date ,
               t1.number_of_employees ,
               t1.numberOfWorkDays ,
			   t1.totalNumberOfWorkDays ,
               FORMAT(GETDATE(), 'yyyy-MM-dd') AS last_run_date ,
               0 AS is_processed ,
               t1.first_worked_date ,
               t1.Processed_Week_Number ,
               t1.total_worked_hours ,
               sickRule.Rule_Id
        INTO   #tmp_sick_time_accrual_caps_weekly_data
        FROM   #tmp_weekly_final_data t1
               INNER JOIN #tmp_sick_accrual_rule sickRule ON sickRule.State = t1.Work_State
                                                                     AND (   ISNULL(
                                                                                       sickRule.City ,
                                                                                       ''
                                                                                   ) = ISNULL(
                                                                                                 t1.city ,
                                                                                                 ''
                                                                                             )
                                                                             OR ISNULL(
                                                                                          sickRule.City ,
                                                                                          ''
                                                                                      ) = ''
                                                                         )
                                                                     AND sickRule.Is_Active = 1
                                                                     AND sickRule.Is_Deleted = 0;

		UPDATE sw SET sw.totalNumberOfWorkDays=empd.totalNumberOfWorkDays
		FROM #tmp_sick_time_accrual_caps_weekly_data sw
		JOIN #empdays empd ON sw.Client_Id=empd.Client_Id
		AND sw.Eor_Employee_Id=empd.Eor_Employee_Id AND sw.Work_State=empd.work_state AND sw.City=empd.city
		WHERE  empd.city='' AND sw.Work_State='CA'
		AND sw.totalNumberOfWorkDays!=empd.totalNumberOfWorkDays
		
		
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
                                                                   total_worked_hours,Total_Worked_Days
                                                               )
                    SELECT Client_Id ,
                           Eor_Employee_Id ,
                           Work_State ,
                           City ,
                           worked_hours ,
                           sick_time_applied_hours ,
                           work_end_date ,
                           Eor_Hire_Date ,
                           rehire_date ,
                           pay_date ,
                           number_of_employees ,
                           numberOfWorkDays ,
                           last_run_date ,
                           is_processed ,
                           first_worked_date ,
                           Processed_Week_Number ,
                           total_worked_hours,totalNumberOfWorkDays
                    FROM   #tmp_sick_time_accrual_caps_weekly_data;
    END;

<<<<<<< HEAD
GO
=======
||||||| parent of 8a282d614a... 3711 effective date scenario
      SELECT     tcg.timecard_header_id,
                 tch.batch_id,
                 cpl.client_id,
                 pb.project_id,
                 tcg.union_local_id,
                 sheet.eor_employee_id,
                 tcg.work_start_date,
                 tcg.work_end_date,
                 tcg.schedule_occupation_id,
                 tcg.pay_type_code,
                 tcg.actual_work_hours,
                 CASE
                   WHEN (tcg.work_start_date >= sickRule.effective_date) THEN
                     tcg.sick_time_hours
                   ELSE
                     0
                 END AS worked_hours,
                 tcg.sick_time_hours AS total_worked_hours,
                 COALESCE(tcg.location_id, tch.location_id) AS location_id,
                 COALESCE(map.city, '') AS city,
                 loc.zip,
                 tcg.work_state,
                 sheet.pay_date,
                 tch.timecard_type_id,
                 1 AS is_worked_hours,
                 CASE
                   WHEN (tcg.work_start_date >= sickRule.effective_date) THEN
                     tcg.g_hours
                   ELSE
                     0
                 END AS woe_worked_hours,
                 tcg.g_hours AS woe_total_worked_hours,
                 CASE
                   WHEN (hso.description LIKE '%EXEMPT%'
                         AND hso.description NOT LIKE '%NON EXEMPT%') THEN
                     1
                   ELSE
                     0
                 END AS is_exempt,
                 CASE
                   WHEN pb.batch_type IN ('Adjustment', 'Reissue-Checks') THEN
                     1
                   ELSE
                     0
                 END is_adjustment
      INTO       #zz_hourly_cards_list
      FROM       #tmp_paysheet sheet
      INNER JOIN CapsPay.Tc_Timecard_Header tch WITH ( NOLOCK ) ON sheet.pay_sheet_id = tch.pay_sheet_id
                                                                   AND tch.is_deleted = 0
                                                                   AND tch.is_sick_time_processed = 0
      INNER JOIN CapsPay.Tc_Timecard_Gross tcg WITH ( NOLOCK ) ON tcg.timecard_header_id = tch.timecard_header_id
                                                                  AND tcg.is_deleted = 0
      INNER JOIN CapsPay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                        AND pb.is_deleted = 0
      INNER JOIN CapsPay.Cl_Project cpl ON cpl.project_id = pb.project_id
                                           AND cpl.is_deleted = 0
      INNER JOIN CapsPay.Cl_Project_Location loc WITH ( NOLOCK ) ON loc.project_location_id = COALESCE(tcg.project_location_id, tch.project_location_id)
                                                                    AND loc.is_deleted = 0
      INNER JOIN CapsPay.Pr_Pay_Type pt WITH ( NOLOCK ) ON pt.pay_type_id = tcg.pay_type_id
                                                           AND pt.is_deleted = 0
      INNER JOIN CapsPay.Em_Occupation eo WITH ( NOLOCK ) ON eo.occupation_id = tch.occupation_id
                                                             AND eo.is_deleted = 0
      INNER JOIN CapsPay.Hg_Schedule_Occupation hso WITH ( NOLOCK ) ON hso.schedule_occupation_id = COALESCE(tcg.schedule_occupation_id, eo.schedule_occupation_id)
      LEFT JOIN  CapsPay.Sick_Time_City_Zip_Code_Mapping map WITH ( NOLOCK ) ON map.state = loc.state
                                                                                AND loc.zip BETWEEN map.zip_from AND map.zip_to
                                                                                AND (tcg.work_start_date >= map.effective_date)
      LEFT JOIN  #tmp_sick_accrual_rule sickRule ON sickRule.state = tcg.work_state
                                                    AND sickRule.is_deleted = 0
                                                    AND sickrule.is_active = 1
                                                    AND sickRule.city = COALESCE(map.city, '')
                                                    AND ((sheet.eor_employee_id = sickRule.eoremployeeid
                                                          AND sheet.client_id = sickRule.clientid
                                                          AND sickRule.client_employee_sick_time_accrual_id IS NOT NULL) -- Client emp sick rule
                                                          OR (sheet.client_id = sickRule.clientid
                                                              AND sickRule.client_sick_time_rule_id IS NOT NULL) -- Client sick rule
                                                          OR (sickRule.eoremployeeid IS NULL
                                                              AND sickRule.clientid IS NULL))-- Standard sick rule
      JOIN       CapsPay.Cl_Client cl ON cl.client_id = cpl.client_id
                                         AND cl.is_deleted = 0
      WHERE      pt.is_sicktime_accrual = 1
                 AND cl.is_sick_time_accrual = 1
                 AND tch.timecard_type_id != 5
                 AND YEAR(tcg.work_start_date) = (SELECT CASE
                                                           WHEN iteration = 1
                                                                AND prev_data = 1 THEN
                                                             preyear
=======
      SELECT     tcg.timecard_header_id,
                 tch.batch_id,
                 cpl.client_id,
                 pb.project_id,
                 tcg.union_local_id,
                 sheet.eor_employee_id,
                 tcg.work_start_date,
                 tcg.work_end_date,
                 tcg.schedule_occupation_id,
                 tcg.pay_type_code,
                 tcg.actual_work_hours,
                 CASE
                   WHEN (tcg.work_start_date >= sickRule.effective_date) THEN
                     tcg.sick_time_hours
                   ELSE
                     0
                 END AS worked_hours,
                 tcg.sick_time_hours AS total_worked_hours,
                 COALESCE(tcg.location_id, tch.location_id) AS location_id,
                 COALESCE(map.city, '') AS city,
                 loc.zip,
                 tcg.work_state,
                 sheet.pay_date,
                 tch.timecard_type_id,
                 1 AS is_worked_hours,
                 CASE
                   WHEN (tcg.work_start_date >= sickRule.effective_date) THEN
                     tcg.g_hours
                   ELSE
                     0
                 END AS woe_worked_hours,
                 tcg.g_hours AS woe_total_worked_hours,
                 CASE
                   WHEN (hso.description LIKE '%EXEMPT%'
                         AND hso.description NOT LIKE '%NON EXEMPT%') THEN
                     1
                   ELSE
                     0
                 END AS is_exempt,
                 CASE
                   WHEN pb.batch_type IN ('Adjustment', 'Reissue-Checks') THEN
                     1
                   ELSE
                     0
                 END is_adjustment,
				 NULL AS Rule_Id,
				 NULL AS client_sick_time_rule_id,
				 NULL AS client_employee_sick_time_accrual_id
      INTO       #zz_hourly_cards_list
      FROM       #tmp_paysheet sheet
      INNER JOIN CapsPay.Tc_Timecard_Header tch WITH ( NOLOCK ) ON sheet.pay_sheet_id = tch.pay_sheet_id
                                                                   AND tch.is_deleted = 0
                                                                   AND tch.is_sick_time_processed = 0
      INNER JOIN CapsPay.Tc_Timecard_Gross tcg WITH ( NOLOCK ) ON tcg.timecard_header_id = tch.timecard_header_id
                                                                  AND tcg.is_deleted = 0
      INNER JOIN CapsPay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                        AND pb.is_deleted = 0
      INNER JOIN CapsPay.Cl_Project cpl ON cpl.project_id = pb.project_id
                                           AND cpl.is_deleted = 0
      INNER JOIN CapsPay.Cl_Project_Location loc WITH ( NOLOCK ) ON loc.project_location_id = COALESCE(tcg.project_location_id, tch.project_location_id)
                                                                    AND loc.is_deleted = 0
      INNER JOIN CapsPay.Pr_Pay_Type pt WITH ( NOLOCK ) ON pt.pay_type_id = tcg.pay_type_id
                                                           AND pt.is_deleted = 0
      INNER JOIN CapsPay.Em_Occupation eo WITH ( NOLOCK ) ON eo.occupation_id = tch.occupation_id
                                                             AND eo.is_deleted = 0
      INNER JOIN CapsPay.Hg_Schedule_Occupation hso WITH ( NOLOCK ) ON hso.schedule_occupation_id = COALESCE(tcg.schedule_occupation_id, eo.schedule_occupation_id)
      LEFT JOIN  CapsPay.Sick_Time_City_Zip_Code_Mapping map WITH ( NOLOCK ) ON map.state = loc.state
                                                                                AND loc.zip BETWEEN map.zip_from AND map.zip_to
                                                                                AND (tcg.work_start_date >= map.effective_date)
      LEFT JOIN  #tmp_sick_accrual_rule sickRule ON sickRule.state = tcg.work_state
                                                    AND sickRule.is_deleted = 0
                                                    AND sickrule.is_active = 1
                                                    AND sickRule.city = COALESCE(map.city, '')
                                                    AND ((sheet.eor_employee_id = sickRule.eoremployeeid
                                                          AND sheet.client_id = sickRule.clientid
                                                          AND sickRule.client_employee_sick_time_accrual_id IS NOT NULL) -- Client emp sick rule
                                                          OR (sheet.client_id = sickRule.clientid
                                                              AND sickRule.client_sick_time_rule_id IS NOT NULL) -- Client sick rule
                                                          OR (sickRule.eoremployeeid IS NULL
                                                              AND sickRule.clientid IS NULL))-- Standard sick rule
      JOIN       CapsPay.Cl_Client cl ON cl.client_id = cpl.client_id
                                         AND cl.is_deleted = 0
      WHERE      pt.is_sicktime_accrual = 1
                 AND cl.is_sick_time_accrual = 1
                 AND tch.timecard_type_id != 5
                 AND YEAR(tcg.work_start_date) = (SELECT CASE
                                                           WHEN iteration = 1
                                                                AND prev_data = 1 THEN
                                                             preyear
>>>>>>> 8a282d614a... 3711 effective date scenario
                                                           ELSE
                                                             curyear
                                                         END
                                                  FROM   #tmpyear)
                 AND loc.State IN (SELECT DISTINCT
                                          map.State
||||||| parent of e73c9ea113... re #3714 3711 Changes for Client Employee and client sick time work hours
                 AND loc.State IN (SELECT DISTINCT
                                          State
=======
                 AND loc.state IN (SELECT DISTINCT
                                          state
>>>>>>> e73c9ea113... re #3714 3711 Changes for Client Employee and client sick time work hours
                                   FROM   #tmp_sick_accrual_rule
                                   WHERE  cl.is_active = 1
                                          AND cl.is_deleted = 0)
                 AND pt.pay_type NOT IN ('SICK', '91', '432', '328');

      INSERT INTO #zz_hourly_cards_list
      SELECT     tcg.timecard_header_id,
                 tch.batch_id,
                 cpl.client_id,
                 pb.project_id,
                 tcg.union_local_id,
                 sheet.eor_employee_id,
                 tcg.work_start_date,
                 tcg.work_end_date,
                 tcg.schedule_occupation_id,
                 tcg.pay_type_code,
                 tcg.actual_work_hours,
                 CASE
                   WHEN (tcg.work_start_date >= sickRule.effective_date) THEN
                     COALESCE(tcg.sick_time_hours, 0)
                   ELSE
                     0
                 END AS worked_hours,
                 COALESCE(tcg.sick_time_hours, 0) AS total_worked_hours,
                 COALESCE(tcg.location_id, tch.location_id) AS location_id,
                 COALESCE(map.city, '') AS city,
                 loc.zip,
                 tcg.work_state,
                 sheet.pay_date,
                 tch.timecard_type_id,
                 1 AS is_worked_hours,
                 CASE
                   WHEN (tcg.work_start_date >= sickRule.effective_date) THEN
                     tcg.g_hours
                   ELSE
                     0
                 END AS woe_worked_hours,
                 tcg.g_hours AS woe_total_worked_hours,
                 CASE
                   WHEN (hso.description LIKE '%EXEMPT%'
                         AND hso.description NOT LIKE '%NON EXEMPT%') THEN
                     1
                   ELSE
                     0
                 END AS is_exempt,
                 CASE
                   WHEN pb.batch_type IN ('Adjustment', 'Reissue-Checks') THEN
                     1
                   ELSE
                     0
                 END is_adjustment,
				 NULL AS Rule_Id,
				 NULL AS client_sick_time_rule_id,
				 NULL AS client_employee_sick_time_accrual_id
      FROM       #tmp_paysheet sheet
      INNER JOIN CapsPay.Tc_Timecard_Header tch WITH ( NOLOCK ) ON sheet.pay_sheet_id = tch.pay_sheet_id
                                                                   AND tch.is_deleted = 0
                                                                   AND tch.is_sick_time_processed = 0
      INNER JOIN CapsPay.Tc_Timecard_Gross tcg WITH ( NOLOCK ) ON tcg.timecard_header_id = tch.timecard_header_id
                                                                  AND tcg.is_deleted = 0
                                                                  AND YEAR(tcg.work_start_date) = (SELECT CASE
                                                                                                            WHEN iteration = 1
                                                                                                                 AND prev_data = 1 THEN
                                                                                                              preyear
                                                                                                            ELSE
                                                                                                              curyear
                                                                                                          END
                                                                                                   FROM   #tmpyear)
      INNER JOIN CapsPay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                        AND pb.is_deleted = 0
      INNER JOIN CapsPay.Cl_Project cpl ON cpl.project_id = pb.project_id
                                           AND cpl.is_deleted = 0
      INNER JOIN CapsPay.Cl_Project_Location loc WITH ( NOLOCK ) ON loc.project_location_id = COALESCE(tcg.project_location_id, tch.project_location_id)
                                                                    AND loc.is_deleted = 0
      INNER JOIN CapsPay.Pr_Pay_Type pt WITH ( NOLOCK ) ON pt.pay_type_id = tcg.pay_type_id
                                                           AND pt.is_deleted = 0
      INNER JOIN CapsPay.Em_Occupation eo WITH ( NOLOCK ) ON eo.occupation_id = tch.occupation_id
                                                             AND eo.is_deleted = 0
      INNER JOIN CapsPay.Hg_Schedule_Occupation hso WITH ( NOLOCK ) ON hso.schedule_occupation_id = COALESCE(tcg.schedule_occupation_id, eo.schedule_occupation_id)
                                                                       AND hso.is_deleted = 0
      LEFT JOIN  CapsPay.Sick_Time_City_Zip_Code_Mapping map WITH ( NOLOCK ) ON map.state = loc.state
                                                                                AND loc.zip BETWEEN map.zip_from AND map.zip_to
                                                                                AND (tcg.work_start_date >= map.effective_date)
      INNER JOIN #tmp_sick_accrual_rule sickRule ON sickRule.state = tcg.work_state
                                                    AND sickRule.is_deleted = 0
                                                    AND sickrule.is_active = 1
                                                    AND sickRule.city = COALESCE(map.city, '')
                                                    AND (sheet.client_id = sickRule.clientid
                                                          OR sickRule.clientid = 0)
                                                    AND (sheet.eor_employee_id = sickRule.eoremployeeid
                                                          OR sickRule.eoremployeeid = 0)
      JOIN       CapsPay.Cl_Client cl ON cl.client_id = cpl.client_id
                                         AND cl.is_deleted = 0
      WHERE      tch.timecard_type_id = 5
                 AND pt.is_sicktime_accrual = 1
                 AND cl.is_sick_time_accrual = 1
                 AND YEAR(tcg.work_start_date) = (SELECT CASE
                                                           WHEN iteration = 1
                                                                AND prev_data = 1 THEN
                                                             preyear
                                                           ELSE
                                                             curyear
                                                         END
                                                  FROM   #tmpyear)
<<<<<<< HEAD
                 AND loc.State IN (SELECT DISTINCT
                                          map.State
||||||| parent of e73c9ea113... re #3714 3711 Changes for Client Employee and client sick time work hours
                 AND loc.State IN (SELECT DISTINCT
                                          State
=======
                 AND loc.state IN (SELECT DISTINCT
                                          state
>>>>>>> e73c9ea113... re #3714 3711 Changes for Client Employee and client sick time work hours
                                   FROM   #tmp_sick_accrual_rule
                                   WHERE  cl.is_active = 1
                                          AND cl.is_deleted = 0)
                 AND pt.pay_type NOT IN ('SICK', '91', '432', '328');

      INSERT INTO #zz_hourly_cards_list
      SELECT     tcg.timecard_header_id,
                 tch.batch_id,
                 cpl.client_id,
                 pb.project_id,
                 tcg.union_local_id,
                 sheet.eor_employee_id,
                 tcg.work_start_date,
                 tcg.work_end_date,
                 tcg.schedule_occupation_id,
                 tcg.pay_type_code,
                 tcg.actual_work_hours,
                 CASE
                   WHEN tcg.work_start_date >= sickRule.effective_date THEN
                     tcg.sick_time_hours
                   ELSE
                     0
                 END AS worked_hours,
                 tcg.sick_time_hours AS total_worked_hours,
                 COALESCE(tcg.location_id, tch.location_id) AS location_id,
                 COALESCE(map.city, '') AS city,
                 loc.zip,
                 tcg.work_state,
                 sheet.pay_date,
                 tch.timecard_type_id,
                 0 AS is_worked_hours,
                 CASE
                   WHEN (tcg.work_start_date >= sickRule.effective_date) THEN
                     tcg.g_hours
                   ELSE
                     0
                 END AS woe_worked_hours,
                 tcg.g_hours AS woe_total_worked_hours,
                 CASE
                   WHEN ((hso.description LIKE '%EXEMPT%'
                          AND hso.description NOT LIKE '%NON EXEMPT%')
                          OR sheet.eor_id = 3) THEN
                     1
                   ELSE
                     0
                 END is_exempt,
                 CASE
                   WHEN pb.batch_type IN ('Adjustment', 'Reissue-Checks') THEN
                     1
                   ELSE				   
                     0
                 END is_adjustment,
				 NULL AS Rule_Id,
				 NULL AS client_sick_time_rule_id,
				 NULL AS client_employee_sick_time_accrual_id
      FROM       #tmp_paysheet sheet
      INNER JOIN CapsPay.Tc_Timecard_Header tch WITH ( NOLOCK ) ON sheet.pay_sheet_id = tch.pay_sheet_id
                                                                   AND tch.is_deleted = 0
                                                                   AND tch.is_sick_time_processed = 0
      INNER JOIN CapsPay.Tc_Timecard_Gross tcg WITH ( NOLOCK ) ON tcg.timecard_header_id = tch.timecard_header_id
                                                                  AND tcg.is_deleted = 0
      INNER JOIN CapsPay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                        AND pb.is_deleted = 0
      INNER JOIN CapsPay.Cl_Project cpl ON cpl.project_id = pb.project_id
                                           AND cpl.is_deleted = 0
      INNER JOIN CapsPay.Cl_Project_Location loc WITH ( NOLOCK ) ON loc.project_location_id = COALESCE(tcg.project_location_id, tch.project_location_id)
                                                                    AND loc.is_deleted = 0
      INNER JOIN CapsPay.Pr_Pay_Type pt WITH ( NOLOCK ) ON pt.pay_type_id = tcg.pay_type_id
                                                           AND pt.is_deleted = 0
      INNER JOIN CapsPay.Em_Occupation eo WITH ( NOLOCK ) ON eo.occupation_id = tch.occupation_id
                                                             AND eo.is_deleted = 0
      INNER JOIN CapsPay.Hg_Schedule_Occupation hso WITH ( NOLOCK ) ON hso.schedule_occupation_id = COALESCE(tcg.schedule_occupation_id, eo.schedule_occupation_id)
                                                                       AND hso.is_deleted = 0
      LEFT JOIN  CapsPay.Sick_Time_City_Zip_Code_Mapping map WITH ( NOLOCK ) ON map.state = loc.state
                                                                                AND loc.zip BETWEEN map.zip_from AND map.zip_to
                                                                                AND (tcg.work_start_date >= map.effective_date)
      INNER JOIN #tmp_sick_accrual_rule sickRule ON sickRule.state = tcg.work_state
                                                    AND sickRule.is_deleted = 0
                                                    AND sickrule.is_active = 1
                                                    AND sickRule.city = COALESCE(map.city, '')
                                                    AND (sheet.client_id = sickRule.clientid
                                                          OR sickRule.clientid = 0)
                                                    AND (sheet.eor_employee_id = sickRule.eoremployeeid
                                                          OR sickRule.eoremployeeid = 0)
      JOIN       CapsPay.Cl_Client cl ON cl.client_id = cpl.client_id
                                         AND cl.is_deleted = 0
      WHERE      pt.pay_type IN ('SICK', '91', '432', '328', '004')
                 AND cl.is_sick_time_accrual = 1
                 AND YEAR(tcg.work_start_date) = (SELECT CASE
                                                           WHEN iteration = 1
                                                                AND prev_data = 1 THEN
                                                             preyear
                                                           ELSE
                                                             curyear
                                                         END
                                                  FROM   #tmpyear)
<<<<<<< HEAD
                 AND loc.State IN (SELECT DISTINCT
                                          map.State
||||||| parent of e73c9ea113... re #3714 3711 Changes for Client Employee and client sick time work hours
                 AND loc.State IN (SELECT DISTINCT
                                          State
=======
                 AND loc.state IN (SELECT DISTINCT
                                          state
>>>>>>> e73c9ea113... re #3714 3711 Changes for Client Employee and client sick time work hours
                                   FROM   #tmp_sick_accrual_rule
                                   WHERE  cl.is_active = 1
                                          AND cl.is_deleted = 0);

	  SELECT tcg.Client_Id,tcg.Eor_Employee_Id,tcg.Work_State,tcg.Work_Start_Date,tcg.Work_End_Date,tcg.city,MAX(sickrule.effective_date) AS effective_date
	  INTO #tmp_sick_rule_effective_date
	  FROM #zz_hourly_cards_list tcg
	  INNER JOIN #tmp_sick_accrual_rule sickRule ON sickRule.state = tcg.Work_State
                                                    AND sickRule.is_deleted = 0
                                                    AND sickrule.is_active = 1
                                                    AND sickRule.city = COALESCE(tcg.city, '')
                                                    AND ((tcg.Eor_Employee_Id = sickRule.eoremployeeid
                                                          AND tcg.Client_Id = sickRule.clientid
                                                          AND sickRule.client_employee_sick_time_accrual_id IS NOT NULL) -- Client emp sick rule
                                                          OR (tcg.Client_Id = sickRule.clientid
                                                              AND sickRule.client_sick_time_rule_id IS NOT NULL) -- Client sick rule
                                                          OR (sickRule.eoremployeeid IS NULL
                                                              AND sickRule.clientid IS NULL))-- Standard sick rule
	  WHERE tcg.Work_Start_Date>=sickrule.effective_date
	  GROUP BY tcg.Client_Id,tcg.Eor_Employee_Id,tcg.Work_State,tcg.city,tcg.Work_Start_Date,tcg.Work_End_Date
	  
	  UPDATE tcg SET tcg.Rule_Id=sickrule.rule_id,tcg.client_sick_time_rule_id=sickrule.client_sick_time_rule_id,tcg.client_employee_sick_time_accrual_id=sickrule.client_employee_sick_time_accrual_id
	  FROM #zz_hourly_cards_list tcg
	  INNER JOIN #tmp_sick_accrual_rule sickRule ON sickRule.state = tcg.Work_State
                                                    AND sickRule.is_deleted = 0
                                                    AND sickrule.is_active = 1
                                                    AND sickRule.city = COALESCE(tcg.city, '')
                                                    AND ((tcg.Eor_Employee_Id = sickRule.eoremployeeid
                                                          AND tcg.Client_Id = sickRule.clientid
                                                          AND sickRule.client_employee_sick_time_accrual_id IS NOT NULL) -- Client emp sick rule
                                                          OR (tcg.Client_Id = sickRule.clientid
                                                              AND sickRule.client_sick_time_rule_id IS NOT NULL) -- Client sick rule
                                                          OR (sickRule.eoremployeeid IS NULL
                                                              AND sickRule.clientid IS NULL))-- Standard sick rule
	  INNER JOIN #tmp_sick_rule_effective_date sreff ON sreff.Client_Id = tcg.Client_Id AND sreff.Eor_Employee_Id = tcg.Eor_Employee_Id AND sreff.Work_State = tcg.Work_State AND sreff.city = tcg.city
	  AND sreff.effective_date=sickrule.effective_date AND sreff.Work_Start_Date = tcg.Work_Start_Date AND sreff.Work_End_Date = tcg.Work_End_Date

      -- Hard code for warner brothers
      UPDATE #zz_hourly_cards_list
      SET    city = ''
      WHERE  work_state = 'CA'
             AND client_id = 10057;

      IF OBJECT_ID('tempdb..#tmp_final_data') IS NOT NULL
        DROP TABLE #tmp_final_data;

      SELECT t.timecard_header_id,
             t.batch_id,
             t.client_id,
             t.project_id,
             t.union_local_id,
             t.eor_employee_id,
             t.work_start_date,
             t.work_end_date,
             ISNULL(LAG(t.work_end_date)
                      OVER (
                        PARTITION BY t.eor_employee_id
                        ORDER BY t.work_end_date ), t.work_start_date) AS prev_work_end_date,
             DATEDIFF(DAY, ISNULL(LAG(t.work_end_date)
                                    OVER (
                                      PARTITION BY t.eor_employee_id
                                      ORDER BY t.work_end_date ), t.work_start_date), t.work_start_date) AS daysgap,
             ROW_NUMBER()
               OVER (
                 PARTITION BY t.eor_employee_id
                 ORDER BY t.work_end_date ) AS rownum,
             t.schedule_occupation_id,
             t.pay_type_code,
             t.actual_work_hours,
             t.worked_hours,
             t.total_worked_hours,
             t.location_id,
             t.city,
             t.zip,
             t.work_state,
             t.pay_date,
             t.timecard_type_id,
             t.is_worked_hours,
             sa.rehired_days,
             sa.is_carry_on_rehire,
<<<<<<< HEAD
             0 AS is_delete
      INTO   #tmp_final_data
||||||| parent of 8a282d614a... 3711 effective date scenario
             0 AS is_delete,
             rule_id
      INTO   #tmp_final_rows
=======
             0 AS is_delete,
			 t.Rule_Id,
			 t.client_sick_time_rule_id,
			 t.client_employee_sick_time_accrual_id
      INTO   #tmp_final_rows
>>>>>>> 8a282d614a... 3711 effective date scenario
      FROM   #zz_hourly_cards_list t
      JOIN   #tmp_sick_accrual_rule sa ON t.work_state = sa.state
                                          AND sa.city = t.city
                                          AND sa.is_active = 1
                                          AND sa.is_deleted = 0
<<<<<<< HEAD
                                          AND (t.client_id = sa.clientid
                                                OR sa.clientid = 0)
                                          AND (t.eor_employee_id = sa.eoremployeeid
                                                OR sa.eoremployeeid = 0);
||||||| parent of 8a282d614a... 3711 effective date scenario
                                          AND ((t.eor_employee_id = sa.eoremployeeid
                                                AND t.client_id = sa.clientid
                                                AND sa.client_employee_sick_time_accrual_id IS NOT NULL) -- Client emp sick rule
                                                OR (t.client_id = sa.clientid
                                                    AND sa.client_sick_time_rule_id IS NOT NULL) -- Client sick rule
                                                OR (sa.eoremployeeid IS NULL
                                                    AND sa.clientid IS NULL))-- Standard sick rule;
      SELECT *,
             ISNULL(LAG(t.work_end_date)
                      OVER (
                        PARTITION BY t.eor_employee_id
                        ORDER BY t.work_end_date ), t.work_start_date) AS prev_work_end_date,
             DATEDIFF(DAY, ISNULL(LAG(t.work_end_date)
                                    OVER (
                                      PARTITION BY t.eor_employee_id
                                      ORDER BY t.work_end_date ), t.work_start_date), t.work_start_date) AS daysgap,
             ROW_NUMBER()
               OVER (
                 PARTITION BY t.eor_employee_id
                 ORDER BY t.work_end_date ) AS rownum
      INTO   #tmp_final_data
      FROM   #tmp_final_rows t;
=======
                                          AND ((t.eor_employee_id = sa.eoremployeeid
                                                AND t.client_id = sa.clientid
                                                AND sa.client_employee_sick_time_accrual_id IS NOT NULL) -- Client emp sick rule
                                                OR (t.client_id = sa.clientid
                                                    AND sa.client_sick_time_rule_id IS NOT NULL) -- Client sick rule
                                                OR (sa.eoremployeeid IS NULL
                                                    AND sa.clientid IS NULL))-- Standard sick rule;


      SELECT *,
             ISNULL(LAG(t.work_end_date)
                      OVER (
                        PARTITION BY t.eor_employee_id
                        ORDER BY t.work_end_date ), t.work_start_date) AS prev_work_end_date,
             DATEDIFF(DAY, ISNULL(LAG(t.work_end_date)
                                    OVER (
                                      PARTITION BY t.eor_employee_id
                                      ORDER BY t.work_end_date ), t.work_start_date), t.work_start_date) AS daysgap,
             ROW_NUMBER()
               OVER (
                 PARTITION BY t.eor_employee_id
                 ORDER BY t.work_end_date ) AS rownum
      INTO   #tmp_final_data
      FROM   #tmp_final_rows t;
>>>>>>> 8a282d614a... 3711 effective date scenario

      IF OBJECT_ID('tempdb..#empmaxrecord') IS NOT NULL
        DROP TABLE #empmaxrecord;

      SELECT mr.eor_employee_id,
             t.rownum
      INTO   #empmaxrecord
      FROM   #tmp_final_data t
      JOIN   (SELECT eor_employee_id,
                     MAX(rownum) AS maxrownum
              FROM   #tmp_final_data
              GROUP  BY
               eor_employee_id) AS mr ON mr.eor_employee_id = t.eor_employee_id
      WHERE  t.daysgap >= t.rehired_days
             AND t.is_carry_on_rehire = 1
             AND t.rehired_days > 0
             AND t.is_worked_hours = 1;

      UPDATE T
      SET    t.is_delete = 1
      FROM   #tmp_final_data t
             INNER JOIN #empmaxrecord e ON t.eor_employee_id = e.eor_employee_id
      WHERE  T.rownum < e.rownum;

      IF OBJECT_ID('tempdb..#zz_hourly_cards_list_final') IS NOT NULL
        DROP TABLE #zz_hourly_cards_list_final;

      SELECT     t1.client_id,
                 t1.eor_employee_id,
                 MIN(t1.work_start_date) AS work_start_date,
                 MAX(t1.work_end_date) AS work_end_date,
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
                 t1.work_state,
                 t1.city,
<<<<<<< HEAD
                 MAX(t1.pay_date) AS pay_date
      INTO       #zz_hourly_cards_list_final
||||||| parent of 8a282d614a... 3711 effective date scenario
                 t1.pay_date AS pay_date,
                 t2.rule_id
      INTO       #zz_hrc_list_final
=======
                 t1.pay_date AS pay_date,
                 t1.rule_id,t1.client_sick_time_rule_id,t1.client_employee_sick_time_accrual_id
      INTO       #zz_hrc_list_final
>>>>>>> 8a282d614a... 3711 effective date scenario
      FROM       #tmp_final_data t1
<<<<<<< HEAD
      INNER JOIN #tmp_sick_accrual_rule t2 ON COALESCE(t2.city, '') = COALESCE(t1.city, '')
                                              AND t1.work_state = t2.state
                                              AND t2.is_deleted = 0
                                              AND t2.is_active = 1
                                              AND (t1.client_id = t2.clientid
                                                    OR t2.clientid = 0)
                                              AND (t1.eor_employee_id = t2.eoremployeeid
                                                    OR t2.eoremployeeid = 0)
||||||| parent of 8a282d614a... 3711 effective date scenario
      INNER JOIN #tmp_sick_accrual_rule t2 ON COALESCE(t2.city, '') = COALESCE(t1.city, '')
                                              AND t1.work_state = t2.state
                                              AND t2.is_deleted = 0
                                              AND t2.is_active = 1
                                              AND ((t1.eor_employee_id = t2.eoremployeeid
                                                    AND t1.client_id = t2.clientid
                                                    AND t2.client_employee_sick_time_accrual_id IS NOT NULL) -- Client emp sick rule
                                                    OR (t1.client_id = t2.clientid
                                                        AND t2.client_sick_time_rule_id IS NOT NULL) -- Client sick rule
                                                    OR (t2.eoremployeeid IS NULL
                                                        AND t2.clientid IS NULL))-- Standard sick rule
=======
      --INNER JOIN #tmp_sick_accrual_rule t2 ON COALESCE(t2.city, '') = COALESCE(t1.city, '')
      --                                        AND t1.work_state = t2.state
      --                                        AND t2.is_deleted = 0
      --                                        AND t2.is_active = 1
      --                                        AND ((t1.eor_employee_id = t2.eoremployeeid
      --                                              AND t1.client_id = t2.clientid
      --                                              AND t2.client_employee_sick_time_accrual_id IS NOT NULL) -- Client emp sick rule
      --                                              OR (t1.client_id = t2.clientid
      --                                                  AND t2.client_sick_time_rule_id IS NOT NULL) -- Client sick rule
      --                                              OR (t2.eoremployeeid IS NULL
      --                                                  AND t2.clientid IS NULL))-- Standard sick rule
>>>>>>> 8a282d614a... 3711 effective date scenario
      WHERE      t1.is_delete = 0
<<<<<<< HEAD
      GROUP      BY
||||||| parent of 8a282d614a... 3711 effective date scenario

      SELECT t1.client_id,
             t1.eor_employee_id,
             MIN(t1.work_start_date) AS work_start_date,
             MAX(t1.work_end_date) AS work_end_date,
             SUM(total_worked_hours) AS total_worked_hours,
             SUM(worked_hours) AS worked_hours,
             SUM(sick_time_applied_hours) AS sick_time_applied_hours,
             t1.work_state,
             t1.city,
             MAX(t1.pay_date) AS pay_date
      INTO   #zz_hourly_cards_list_final
      FROM   #zz_hrc_list_final t1
      GROUP  BY
=======
	  
      SELECT t1.client_id,
             t1.eor_employee_id,
             MIN(t1.work_start_date) AS work_start_date,
             MAX(t1.work_end_date) AS work_end_date,
             SUM(total_worked_hours) AS total_worked_hours,
             SUM(worked_hours) AS worked_hours,
             SUM(sick_time_applied_hours) AS sick_time_applied_hours,
             t1.work_state,
             t1.city,
             MAX(t1.pay_date) AS pay_date,
			 t1.Rule_Id,t1.client_sick_time_rule_id,t1.client_employee_sick_time_accrual_id
      INTO   #zz_hourly_cards_list_final
      FROM   #zz_hrc_list_final t1
      GROUP  BY
>>>>>>> 8a282d614a... 3711 effective date scenario
        t1.client_id,
        t1.eor_employee_id,
        t1.work_state,
<<<<<<< HEAD
        t1.city,t1.Rule_Id,t1.client_sick_time_rule_id,t1.client_employee_sick_time_accrual_id
||||||| parent of a02213c5d9... re 3714 sick Time Changes Moved to red gate folder
        t1.city;

      IF EXISTS(SELECT 1
                FROM   #tmp_final_data tcf
                JOIN   CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tcf.timecard_header_id
                                                                     AND tcha.is_deleted = 0
                WHERE  ISNULL(tcha.is_negative_adjustment, 0) = 1)
        BEGIN
            UPDATE Zf
            SET    work_end_date = a.work_end_date
            FROM   #zz_hourly_cards_list_final zf
                   JOIN (SELECT     tcf.client_id,
                                    tcf.eor_employee_id,
                                    MAX(tcf.work_end_date) AS Work_End_Date,
                                    tcf.work_state,
                                    tcf.city
                         FROM       #tmp_final_data tcf
                         LEFT JOIN  CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tcf.timecard_header_id
                                                                                  AND tcha.is_deleted = 0
                         INNER JOIN CapsPay.Sick_Time_Accrual_Rule t2 ON COALESCE(t2.city, '') = COALESCE(tcf.city, '')
                                                                         AND tcf.work_state = t2.state
                                                                         AND t2.is_deleted = 0
                                                                         AND t2.is_active = 1
                         WHERE      ISNULL(tcha.is_negative_adjustment, 0) = 0
                         GROUP      BY
                          tcf.client_id,
                          tcf.eor_employee_id,
                          tcf.work_state,
                          tcf.city) AS a ON a.client_id = zf.client_id
                                            AND a.eor_employee_id = zf.eor_employee_id
                                            AND a.work_state = zf.work_state
                                            AND ISNULL(a.city, '') = ISNULL(zf.city, '')
        END

      IF OBJECT_ID('tempdb..#employee_work_days') IS NOT NULL
        DROP TABLE #employee_work_days;
=======
        t1.city;

      IF EXISTS(SELECT 1
                FROM   #tmp_final_data tcf
                JOIN   CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tcf.timecard_header_id
                                                                     AND tcha.is_deleted = 0
                WHERE  ISNULL(tcha.is_negative_adjustment, 0) = 1)
        BEGIN
            UPDATE Zf
            SET    work_end_date = a.work_end_date
            FROM   #zz_hourly_cards_list_final zf
                   JOIN (SELECT     tcf.client_id,
                                    tcf.eor_employee_id,
                                    MAX(tcf.work_end_date) AS Work_End_Date,
                                    tcf.work_state,
                                    tcf.city
                         FROM       #tmp_final_data tcf
                         LEFT JOIN  CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tcf.timecard_header_id
                                                                                  AND tcha.is_deleted = 0
                         INNER JOIN CapsPay.Sick_Time_Accrual_Rule t2 ON COALESCE(t2.city, '') = COALESCE(tcf.city, '')
                                                                         AND tcf.work_state = t2.state
                                                                         AND t2.is_deleted = 0
                                                                         AND t2.is_active = 1
                         WHERE      ISNULL(tcha.is_negative_adjustment, 0) = 0
                         GROUP      BY
                          tcf.client_id,
                          tcf.eor_employee_id,
                          tcf.work_state,
                          tcf.city) AS a ON a.client_id = zf.client_id
                                            AND a.eor_employee_id = zf.eor_employee_id
                                            AND a.work_state = zf.work_state
                                            AND ISNULL(a.city, '') = ISNULL(zf.city, '')
        END

      IF OBJECT_ID('tempdb..#employee_work_days') IS NOT NULL
        DROP TABLE #employee_work_days;
>>>>>>> a02213c5d9... re 3714 sick Time Changes Moved to red gate folder

<<<<<<< HEAD
      IF EXISTS (SELECT 1
                 FROM   #tmp_final_data tcf
                 JOIN   CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tcf.timecard_header_id
                                                                      AND tcha.is_deleted = 0
                 WHERE  ISNULL(tcha.is_negative_adjustment, 0) = 1)
        BEGIN
            UPDATE Zf
            SET    zf.work_end_date = a.work_end_date
            FROM   #zz_hourly_cards_list_final zf
                   JOIN (SELECT     tcf.client_id,
                                    tcf.eor_employee_id,
                                    MAX(tcf.work_end_date) AS Work_End_Date,
                                    tcf.work_state,
                                    tcf.city
                         FROM       #tmp_final_data tcf
                         LEFT JOIN  CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tcf.timecard_header_id
                                                                                  AND tcha.is_deleted = 0
                         INNER JOIN #tmp_sick_accrual_rule t2 ON COALESCE(t2.city, '') = COALESCE(tcf.city, '')
                                                                 AND tcf.work_state = t2.state
                                                                 AND t2.is_deleted = 0
                                                                 AND t2.is_active = 1
                                                                 AND (tcf.client_id = t2.clientid
                                                                       OR t2.clientid = 0)
                                                                 AND (tcf.eor_employee_id = t2.eoremployeeid
                                                                       OR t2.eoremployeeid = 0)
                         WHERE      ISNULL(tcha.is_negative_adjustment, 0) = 0
                         GROUP      BY
                          tcf.client_id,
                          tcf.eor_employee_id,
                          tcf.work_state,
                          tcf.city) AS a ON a.client_id = zf.client_id
                                            AND a.eor_employee_id = zf.eor_employee_id
                                            AND a.work_state = zf.work_state
                                            AND ISNULL(a.city, '') = ISNULL(zf.city, '');
        END;
||||||| parent of a02213c5d9... re 3714 sick Time Changes Moved to red gate folder
      SELECT     ig.client_id AS client_id,
                 sheet.eor_employee_id AS eor_employee_id,
                 tch.batch_id,
                 tch.timecard_header_id,
                 tcg.work_state,
                 tcg.work_start_date,
                 tcg.work_end_date,
                 CASE
                   WHEN ISNULL(MAX(tcha.timecard_header_adjustment_id), 0) != 0 THEN
                     (DATEDIFF(DAY, tcg.work_start_date, tcg.work_end_date)
                      + 1) * -1
                   ELSE
                     DATEDIFF(DAY, tcg.work_start_date, tcg.work_end_date)
                     + 1
                 END AS numberOfWorkDays,
                 zip.city AS city
      INTO       #employee_work_days
      FROM       CapsPay.Ps_Pay_Sheet sheet WITH ( NOLOCK )
      INNER JOIN #tmp_paysheet ps ON ps.pay_sheet_id = sheet.pay_sheet_id
      INNER JOIN #zz_hourly_cards_list_final t1 ON t1.eor_employee_id = sheet.eor_employee_id
      INNER JOIN CapsPay.Pr_Invoice_Group ig WITH ( NOLOCK ) ON ig.invoice_group_id = sheet.invoice_group_id
      INNER JOIN (SELECT DISTINCT
                         client_id,
                         work_state
                  FROM   #zz_hourly_cards_list_final) tf1 ON tf1.client_id = ig.client_id
      INNER JOIN CapsPay.Tc_Timecard_Header tch WITH ( NOLOCK ) ON tch.pay_sheet_id = sheet.pay_sheet_id
                                                                   AND tch.is_sick_time_processed = 0
      LEFT JOIN  CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                               AND tcha.is_deleted = 0
                                                               AND tcha.is_negative_adjustment = 1
      INNER JOIN CapsPay.Tc_Timecard_Gross tcg WITH ( NOLOCK ) ON tcg.timecard_header_id = tch.timecard_header_id
      INNER JOIN CapsPay.Cl_Project_Location loc WITH ( NOLOCK ) ON loc.project_location_id = COALESCE(tcg.project_location_id, tch.project_location_id)
                                                                    AND loc.is_deleted = 0
      INNER JOIN CapsPay.Sick_Time_Accrual_Rule sickRule ON sickRule.state = tcg.work_state
                                                            AND sickRule.is_deleted = 0
                                                            AND sickrule.is_active = 1
      LEFT JOIN  CapsPay.Sick_Time_City_Zip_Code_Mapping zip ON zip.state = loc.state
                                                                AND (loc.zip BETWEEN zip.zip_from AND zip.zip_to
                                                                      OR ISNULL(zip.city, '') = '')
      WHERE      sheet.is_deleted = 0
                 AND ig.is_deleted = 0
                 AND tch.is_deleted = 0
                 AND tcg.is_deleted = 0
                 AND ig.is_sent_to_accounting = 1
                 AND sheet.pay_date >= '2014-01-01'
                 AND tcg.work_start_date >= '2014-01-01'
      GROUP      BY
        ig.client_id,
        sheet.eor_employee_id,
        tch.batch_id,
        tch.timecard_header_id,
        tcg.work_start_date,
        tcg.work_end_date,
        tcg.work_state,
        zip.city;
=======
      SELECT     ig.client_id AS client_id,
                 sheet.eor_employee_id AS eor_employee_id,
                 tch.batch_id,
                 tch.timecard_header_id,
                 tcg.work_state,
                 tcg.work_start_date,
                 tcg.work_end_date,
                 CASE
                   WHEN ISNULL(MAX(tcha.timecard_header_adjustment_id), 0) != 0 THEN
                     (DATEDIFF(DAY, tcg.work_start_date, tcg.work_end_date)
                      + 1) * -1
                   ELSE
                     DATEDIFF(DAY, tcg.work_start_date, tcg.work_end_date)
                     + 1
                 END AS numberOfWorkDays,
                 zip.city AS city
      INTO       #employee_work_days
      FROM       CapsPay.Ps_Pay_Sheet sheet WITH ( NOLOCK )
      INNER JOIN #tmp_paysheet ps ON ps.pay_sheet_id = sheet.pay_sheet_id
      INNER JOIN #zz_hourly_cards_list_final t1 ON t1.eor_employee_id = sheet.eor_employee_id
      INNER JOIN CapsPay.Pr_Invoice_Group ig WITH ( NOLOCK ) ON ig.invoice_group_id = sheet.invoice_group_id
      INNER JOIN (SELECT DISTINCT
                         client_id,
                         work_state
                  FROM   #zz_hourly_cards_list_final) tf1 ON tf1.client_id = ig.client_id
      INNER JOIN CapsPay.Tc_Timecard_Header tch WITH ( NOLOCK ) ON tch.pay_sheet_id = sheet.pay_sheet_id
                                                                   AND tch.is_sick_time_processed = 0
      LEFT JOIN  CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                               AND tcha.is_deleted = 0
                                                               AND tcha.is_negative_adjustment = 1
      INNER JOIN CapsPay.Tc_Timecard_Gross tcg WITH ( NOLOCK ) ON tcg.timecard_header_id = tch.timecard_header_id
      INNER JOIN CapsPay.Cl_Project_Location loc WITH ( NOLOCK ) ON loc.project_location_id = COALESCE(tcg.project_location_id, tch.project_location_id)
                                                                    AND loc.is_deleted = 0
      INNER JOIN CapsPay.Sick_Time_Accrual_Rule sickRule ON sickRule.state = tcg.work_state
                                                            AND sickRule.is_deleted = 0
                                                            AND sickrule.is_active = 1
      LEFT JOIN  CapsPay.Sick_Time_City_Zip_Code_Mapping zip ON zip.state = loc.state
                                                                AND (loc.zip BETWEEN zip.zip_from AND zip.zip_to
                                                                      OR ISNULL(zip.city, '') = '')
      WHERE      sheet.is_deleted = 0
                 AND ig.is_deleted = 0
                 AND tch.is_deleted = 0
                 AND tcg.is_deleted = 0
                 AND ig.is_sent_to_accounting = 1
                 AND sheet.pay_date >= '2014-01-01'
                 AND tcg.work_start_date >= '2014-01-01'
                 AND YEAR(tcg.work_start_date) = (SELECT CASE
                                                           WHEN iteration = 1
                                                                AND prev_data = 1 THEN
                                                             preyear
                                                           ELSE
                                                             curyear
                                                         END
                                                  FROM   #tmpyear)
      GROUP      BY
        ig.client_id,
        sheet.eor_employee_id,
        tch.batch_id,
        tch.timecard_header_id,
        tcg.work_start_date,
        tcg.work_end_date,
        tcg.work_state,
        zip.city;
>>>>>>> a02213c5d9... re 3714 sick Time Changes Moved to red gate folder

      SET @V_Week_number = (SELECT DATEPART(wk, (SELECT MIN(pay_date)
                                                 FROM   #zz_hourly_cards_list_final)));

<<<<<<< HEAD
<<<<<<< HEAD
      SELECT MIN(wdata.first_worked_date) AS work_start_date,
             wdata.eor_employee_id,
             wdata.client_id,
             wdata.work_state,
             wdata.city
      INTO   #tmp_prev_work_start_date
      FROM   CapsPay.Sick_Time_Accrual_Caps_Weekly_Data wdata
      JOIN   #zz_hourly_cards_list_final fdata ON wdata.eor_employee_id = fdata.eor_employee_id
                                                  AND wdata.client_id = fdata.client_id
                                                  AND wdata.work_state = fdata.work_state
                                                  AND (wdata.city = fdata.city
                                                        OR wdata.city = '')
                                                  AND wdata.is_deleted = 0
      GROUP  BY
        wdata.eor_employee_id,
        wdata.client_id,
        wdata.work_state,
        wdata.city;

      UPDATE Pws
      SET    pws.work_start_date = fempwd.work_start_date
      FROM   #first_work_date_empwd fempwd
             JOIN #tmp_prev_work_start_date pws ON fempwd.client_id = pws.client_id
                                                   AND fempwd.eor_employee_id = pws.eor_employee_id
                                                   AND fempwd.work_state = pws.work_state
                                                   AND fempwd.city = pws.city
      WHERE  Pws.work_start_date != fempwd.work_start_date

      SELECT client_id,
             eor_employee_id,
             work_state,
             city,
             SUM(a.numberofworkdays) AS numberOfWorkDays,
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
<<<<<<< HEAD
                         a.numberOfWorkDays
||||||| parent of e73c9ea113... re #3714 3711 Changes for Client Employee and client sick time work hours
                         numberOfWorkDays
=======
                         numberofworkdays
>>>>>>> e73c9ea113... re #3714 3711 Changes for Client Employee and client sick time work hours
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

||||||| parent of a02213c5d9... re 3714 sick Time Changes Moved to red gate folder
=======
      SELECT MIN(wdata.first_worked_date) AS work_start_date,
             wdata.eor_employee_id,
             wdata.client_id,
             wdata.work_state,
             wdata.city
      INTO   #tmp_prev_work_start_date
      FROM   CapsPay.Sick_Time_Accrual_Caps_Weekly_Data wdata
      JOIN   #zz_hourly_cards_list_final fdata ON wdata.eor_employee_id = fdata.eor_employee_id
                                                  AND wdata.client_id = fdata.client_id
                                                  AND wdata.work_state = fdata.work_state
                                                  AND (wdata.city = fdata.city
                                                        OR wdata.city = '')
                                                  AND wdata.is_deleted = 0
      GROUP  BY
        wdata.eor_employee_id,
        wdata.client_id,
        wdata.work_state,
        wdata.city

>>>>>>> a02213c5d9... re 3714 sick Time Changes Moved to red gate folder
||||||| parent of 65b7af96a5... re 3714 sick Time Changes Moved to red gate folder
=======
      SELECT MIN(wdata.first_worked_date) AS work_start_date,
             wdata.eor_employee_id,
             wdata.client_id,
             wdata.work_state,
             wdata.city
      INTO   #tmp_prev_work_start_date
      FROM   CapsPay.Sick_Time_Accrual_Caps_Weekly_Data wdata
      JOIN   #zz_hourly_cards_list_final fdata ON wdata.eor_employee_id = fdata.eor_employee_id
                                                  AND wdata.client_id = fdata.client_id
                                                  AND wdata.work_state = fdata.work_state
                                                  AND (wdata.city = fdata.city
                                                        OR wdata.city = '')
                                                  AND wdata.is_deleted = 0
      GROUP  BY
        wdata.eor_employee_id,
        wdata.client_id,
        wdata.work_state,
        wdata.city

>>>>>>> 65b7af96a5... re 3714 sick Time Changes Moved to red gate folder
      SELECT     DISTINCT
                 t1.client_id,
                 t1.eor_employee_id,
                 t1.work_state,
                 t1.city,
                 t1.worked_hours,
                 t1.sick_time_applied_hours,
                 t1.work_end_date,
                 ee.eor_hire_date,
                 t1.pay_date,
                 t2.number_of_employees,
                 COALESCE(t3.numberofworkdays, 0) AS numberOfWorkDays,
                 COALESCE(t3.totalnumberofworkdays, 0) AS totalNumberOfWorkDays,
                 ISNULL(IIF(t1.work_start_date < prev.work_start_date, t1.work_start_date, prev.work_start_date), t1.work_start_date) AS first_worked_date,
                 @V_Week_number AS Processed_Week_Number,
                 t1.total_worked_hours,
                 CONVERT(DATE, NULL) AS Rehired_Date,
				 t1.rule_id,t1.client_sick_time_rule_id,t1.client_employee_sick_time_accrual_id
      INTO       #tmp_weekly_final_data
      FROM       #zz_hourly_cards_list_final t1
      INNER JOIN CapsPay.Eo_Eor_Employee ee WITH ( NOLOCK ) ON ee.eor_employee_id = t1.eor_employee_id
      INNER JOIN (SELECT     ig.client_id AS client_id,
                             COUNT(DISTINCT sheet.eor_employee_id) number_of_employees
                  FROM       CapsPay.Ps_Pay_Sheet sheet
                  INNER JOIN CapsPay.Pr_Invoice_Group ig WITH ( NOLOCK ) ON ig.invoice_group_id = sheet.invoice_group_id
                  WHERE      sheet.is_deleted = 0
                             AND ig.is_deleted = 0
                             AND sheet.pay_date >= '2014-01-01'
                  GROUP      BY
                   ig.client_id) t2 ON t2.client_id = t1.client_id
<<<<<<< HEAD
<<<<<<< HEAD
      LEFT JOIN  #tmp_prev_work_start_date AS prev ON prev.eor_employee_id = t1.eor_employee_id
                                                      AND prev.client_id = t1.client_id
                                                      AND prev.work_state = t1.work_state
                                                      AND prev.city = t1.city
      LEFT JOIN  #empdays t3 ON t3.client_id = t1.client_id
                                AND t3.eor_employee_id = t1.eor_employee_id
                                AND t1.work_state = t3.work_state
                                AND ISNULL(t1.city, '') = ISNULL(t3.city, '')
||||||| parent of a02213c5d9... re 3714 sick Time Changes Moved to red gate folder
      LEFT JOIN  (SELECT MIN(wdata.first_worked_date) AS work_start_date,
                         wdata.eor_employee_id,
                         wdata.client_id,
                         wdata.work_state,
                         wdata.city
                  FROM   CapsPay.Sick_Time_Accrual_Caps_Weekly_Data wdata
                  JOIN   #zz_hourly_cards_list_final fdata ON wdata.eor_employee_id = fdata.eor_employee_id
                                                              AND wdata.client_id = fdata.client_id
                                                              AND wdata.work_state = fdata.work_state
                                                              AND wdata.city = fdata.city
                                                              AND wdata.is_deleted = 0
                  GROUP  BY
                   wdata.eor_employee_id,
                   wdata.client_id,
                   wdata.work_state,
                   wdata.city) AS prev ON prev.eor_employee_id = t1.eor_employee_id
                                          AND prev.client_id = t1.client_id
                                          AND prev.work_state = t1.work_state
                                          AND prev.city = t1.city
||||||| parent of 65b7af96a5... re 3714 sick Time Changes Moved to red gate folder
      LEFT JOIN  (SELECT MIN(wdata.first_worked_date) AS work_start_date,
                         wdata.eor_employee_id,
                         wdata.client_id,
                         wdata.work_state,
                         wdata.city
                  FROM   CapsPay.Sick_Time_Accrual_Caps_Weekly_Data wdata
                  JOIN   #zz_hourly_cards_list_final fdata ON wdata.eor_employee_id = fdata.eor_employee_id
                                                              AND wdata.client_id = fdata.client_id
                                                              AND wdata.work_state = fdata.work_state
                                                              AND wdata.city = fdata.city
                                                              AND wdata.is_deleted = 0
                  GROUP  BY
                   wdata.eor_employee_id,
                   wdata.client_id,
                   wdata.work_state,
                   wdata.city) AS prev ON prev.eor_employee_id = t1.eor_employee_id
                                          AND prev.client_id = t1.client_id
                                          AND prev.work_state = t1.work_state
                                          AND prev.city = t1.city
=======
      LEFT JOIN  #tmp_prev_work_start_date AS prev ON prev.eor_employee_id = t1.eor_employee_id
                                                      AND prev.client_id = t1.client_id
                                                      AND prev.work_state = t1.work_state
                                                      AND prev.city = t1.city
>>>>>>> 65b7af96a5... re 3714 sick Time Changes Moved to red gate folder
      LEFT JOIN  (SELECT client_id,
                         eor_employee_id,
                         SUM(numberofworkdays) AS numberOfWorkDays,
                         work_state,
                         city
                  FROM   #employee_work_days
                  GROUP  BY
                   client_id,
                   eor_employee_id,
                   work_state,
                   city) t3 ON t3.client_id = t1.client_id
                               AND t3.eor_employee_id = t1.eor_employee_id
                               AND t1.work_state = t3.work_state
                               AND ISNULL(t1.city, '') = ISNULL(t3.city, '')
=======
      LEFT JOIN  #tmp_prev_work_start_date AS prev ON prev.eor_employee_id = t1.eor_employee_id
                                                      AND prev.client_id = t1.client_id
                                                      AND prev.work_state = t1.work_state
                                                      AND prev.city = t1.city
      LEFT JOIN  (SELECT client_id,
                         eor_employee_id,
                         SUM(numberofworkdays) AS numberOfWorkDays,
                         work_state,
                         city
                  FROM   #employee_work_days
                  GROUP  BY
                   client_id,
                   eor_employee_id,
                   work_state,
                   city) t3 ON t3.client_id = t1.client_id
                               AND t3.eor_employee_id = t1.eor_employee_id
                               AND t1.work_state = t3.work_state
                               AND ISNULL(t1.city, '') = ISNULL(t3.city, '')
>>>>>>> a02213c5d9... re 3714 sick Time Changes Moved to red gate folder
      WHERE      ee.is_deleted = 0;

<<<<<<< HEAD
<<<<<<< HEAD
      UPDATE Rg
      SET    rg.first_start_date = zf.work_start_date,
             rg.dg = ISNULL(DATEDIFF(DAY, Rg.last_worked_date, zf.work_start_date), 1)
      FROM   #tmp_for_rehiregapcheck rg
             JOIN #zz_hourly_cards_list_final zf ON zf.client_id = rg.client_id
                                                    AND zf.eor_employee_id = rg.eor_employee_id
             JOIN #tmp_sick_accrual_rule sr ON sr.state = zf.work_state
                                               AND sr.city = zf.city
                                               AND sr.rule_id = rg.rule_id
                                               AND sr.is_deleted = 0
                                               AND sr.is_active = 1
                                               AND (zf.client_id = sr.clientid
                                                     OR sr.clientid = 0)
                                               AND (zf.eor_employee_id = sr.eoremployeeid
                                                     OR sr.eoremployeeid = 0)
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
           AS (SELECT sw.client_id,
                      sw.eor_employee_id,
                      sr.rule_id,
                      MAX(sw.last_worked_date) AS Last_Worked_Date
               FROM   CapsPay.Sick_Time_Accrual_Caps_Weekly_Data sw
               JOIN   #tmp_sick_accrual_rule sr ON sr.city = sw.city
                                                   AND sr.state = sw.work_state
                                                   AND sr.is_active = 1
                                                   AND sr.is_deleted = 0
                                                   AND (sw.client_id = sr.clientid
                                                         OR sr.clientid = 0)
                                                   AND (sw.eor_employee_id = sr.eoremployeeid
                                                         OR sr.eoremployeeid = 0)
               JOIN   #tmp_for_rehiregapcheck rg ON rg.client_id = sw.client_id
                                                    AND rg.eor_employee_id = sw.eor_employee_id
                                                    AND rg.rule_id = sr.rule_id
               GROUP  BY
                sw.client_id,
                sw.eor_employee_id,
                sr.rule_id)
      UPDATE Org
      SET    org.last_worked_date = a.last_worked_date,
             org.dg = ISNULL(DATEDIFF(DAY, a.last_worked_date, Org.first_start_date), 1)
      FROM   #tmp_for_rehiregapcheck org
             JOIN (SELECT sw.client_id,
                          sw.eor_employee_id,
                          sw.rule_id,
                          sw.last_worked_date AS Last_Worked_Date
                   FROM   lwdcheck sw
                   JOIN   #tmp_for_rehiregapcheck rg ON rg.client_id = sw.client_id
                                                        AND rg.eor_employee_id = sw.eor_employee_id
                                                        AND rg.rule_id = sw.rule_id
                   WHERE  sw.last_worked_date != rg.last_worked_date
                          AND NOT EXISTS (SELECT 1
                                          FROM   #tmpyear
                                          WHERE  iteration = 1
                                                 AND prev_data = 1)) AS a ON org.client_id = a.client_id
                                                                             AND org.eor_employee_id = a.eor_employee_id
                                                                             AND org.rule_id = a.rule_id;

      UPDATE Wf
      SET    wf.first_worked_date = fempwd.work_start_date
      FROM   #tmp_weekly_final_data wf
             JOIN #first_work_date_empwd fempwd ON fempwd.client_id = wf.client_id
                                                   AND wf.eor_employee_id = fempwd.eor_employee_id
                                                   AND wf.work_state = fempwd.work_state
                                                   AND wf.city = fempwd.city

      IF OBJECT_ID('tempdb..#tmp_sick_time_accrual_caps_weekly_data') IS NOT NULL
        DROP TABLE #tmp_sick_time_accrual_caps_weekly_data
	SELECT *
	INTO       #tmp_sick_time_weekly_data
	FROM (
      SELECT     t1.client_id,
                 t1.eor_employee_id,
                 t1.work_state,
                 NULL as city,
                 t1.worked_hours,
                 t1.sick_time_applied_hours,
                 t1.work_end_date,
                 t1.eor_hire_date,
                 CONVERT(DATE, NULL) AS rehire_date,
                 t1.pay_date,
                 t1.number_of_employees,
                 t1.numberofworkdays,
                 t1.totalnumberofworkdays,
                 FORMAT(GETDATE(), 'yyyy-MM-dd') AS last_run_date,
                 0 AS is_processed,
                 t1.first_worked_date,
                 t1.processed_week_number,
                 t1.total_worked_hours,
<<<<<<< HEAD
                 sickRule.rule_id
      INTO       #tmp_sick_time_accrual_caps_weekly_data
||||||| parent of 8a282d614a... 3711 effective date scenario
                 sickRule.rule_id
      INTO       #tmp_sick_time_weekly_data
=======
                 t1.rule_id,t1.client_sick_time_rule_id,t1.client_employee_sick_time_accrual_id      
>>>>>>> 8a282d614a... 3711 effective date scenario
      FROM       #tmp_weekly_final_data t1
<<<<<<< HEAD
      INNER JOIN #tmp_sick_accrual_rule sickRule ON sickRule.state = t1.work_state
                                                    AND (ISNULL(sickRule.city, '') = ISNULL(t1.city, '')
                                                          OR ISNULL(sickRule.city, '') = '')
                                                    AND sickRule.is_active = 1
                                                    AND sickRule.is_deleted = 0
                                                    AND (t1.client_id = sickRule.clientid
                                                          OR sickRule.clientid = 0)
                                                    AND (t1.eor_employee_id = sickRule.eoremployeeid
                                                          OR sickRule.eoremployeeid = 0);
||||||| parent of 8a282d614a... 3711 effective date scenario
      INNER JOIN #tmp_sick_accrual_rule sickRule ON sickRule.state = t1.work_state
                                                    AND (ISNULL(sickRule.city, '') = ISNULL(t1.city, '')
                                                          OR ISNULL(sickRule.city, '') = '')
                                                    AND sickRule.is_active = 1
                                                    AND sickRule.is_deleted = 0
                                                    AND ((t1.eor_employee_id = sickRule.eoremployeeid
                                                          AND t1.client_id = sickRule.clientid
                                                          AND sickRule.client_employee_sick_time_accrual_id IS NOT NULL) -- Client emp sick rule
                                                          OR (t1.client_id = sickRule.clientid
                                                              AND sickRule.client_sick_time_rule_id IS NOT NULL) -- Client sick rule
                                                          OR (sickRule.eoremployeeid IS NULL
                                                              AND sickRule.clientid IS NULL))-- Standard sick rule;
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
             totalnumberofworkdays,
             last_run_date,
             is_processed,
             first_worked_date,
             processed_week_number,
             total_worked_hours,
             rule_id
      INTO   #tmp_ca_without_city
      FROM   #tmp_sick_time_weekly_data
      WHERE  city IS NULL
              OR city = ''

      SELECT DISTINCT
             client_id,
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
             totalnumberofworkdays,
             last_run_date,
             is_processed,
             first_worked_date,
             processed_week_number,
             total_worked_hours,
             rule_id
      INTO   #tmp_ca_with_city
      FROM   #tmp_sick_time_weekly_data
      WHERE  city IS NOT NULL
             AND city != ''

      SELECT *
      INTO   #tmp_sick_time_accrual_caps_weekly_data
      FROM   (SELECT client_id,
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
                     totalnumberofworkdays,
                     last_run_date,
                     is_processed,
                     first_worked_date,
                     processed_week_number,
                     total_worked_hours,
                     rule_id
              FROM   #tmp_ca_without_city
              UNION ALL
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
                     totalnumberofworkdays,
                     last_run_date,
                     is_processed,
                     first_worked_date,
                     processed_week_number,
                     total_worked_hours,
                     rule_id
              FROM   #tmp_ca_with_city) AS a
=======
	  WHERE t1.Work_State='CA' AND t1.city!=''
	  UNION ALL
	        SELECT     t1.client_id,
                 t1.eor_employee_id,
                 t1.work_state,
                 t1.city,
                 t1.worked_hours,
                 t1.sick_time_applied_hours,
                 t1.work_end_date,
                 t1.eor_hire_date,
                 CONVERT(DATE, NULL) AS rehire_date,
                 t1.pay_date,
                 t1.number_of_employees,
                 t1.numberofworkdays,
                 t1.totalnumberofworkdays,
                 FORMAT(GETDATE(), 'yyyy-MM-dd') AS last_run_date,
                 0 AS is_processed,
                 t1.first_worked_date,
                 t1.processed_week_number,
                 t1.total_worked_hours,
                 t1.rule_id,t1.client_sick_time_rule_id,t1.client_employee_sick_time_accrual_id      
      FROM       #tmp_weekly_final_data t1) AS a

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
             totalnumberofworkdays,
             last_run_date,
             is_processed,
             first_worked_date,
             processed_week_number,
             total_worked_hours,
             rule_id,client_sick_time_rule_id,client_employee_sick_time_accrual_id
      INTO   #tmp_ca_without_city
      FROM   #tmp_sick_time_weekly_data
      WHERE  city IS NULL
              OR city = ''

      SELECT DISTINCT
             client_id,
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
             totalnumberofworkdays,
             last_run_date,
             is_processed,
             first_worked_date,
             processed_week_number,
             total_worked_hours,
             rule_id,client_sick_time_rule_id,client_employee_sick_time_accrual_id
      INTO   #tmp_ca_with_city
      FROM   #tmp_sick_time_weekly_data
      WHERE  city IS NOT NULL
             AND city != ''
			 
      SELECT *
      INTO   #tmp_sick_time_accrual_caps_weekly_data
      FROM   (SELECT client_id,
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
                     totalnumberofworkdays,
                     last_run_date,
                     is_processed,
                     first_worked_date,
                     processed_week_number,
                     total_worked_hours,
                     rule_id,client_sick_time_rule_id,client_employee_sick_time_accrual_id
              FROM   #tmp_ca_without_city
              UNION ALL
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
                     totalnumberofworkdays,
                     last_run_date,
                     is_processed,
                     first_worked_date,
                     processed_week_number,
                     total_worked_hours,
                     rule_id,client_sick_time_rule_id,client_employee_sick_time_accrual_id
              FROM   #tmp_ca_with_city) AS a
>>>>>>> 8a282d614a... 3711 effective date scenario

      UPDATE Sw
      SET    sw.totalnumberofworkdays = empd.totalnumberofworkdays
      FROM   #tmp_sick_time_accrual_caps_weekly_data sw
             JOIN #empdays empd ON sw.client_id = empd.client_id
                                   AND sw.eor_employee_id = empd.eor_employee_id
                                   AND sw.work_state = empd.work_state
                                   AND sw.city = empd.city
      WHERE  empd.city = ''
             AND Sw.work_state = 'CA'
             AND Sw.totalnumberofworkdays != empd.totalnumberofworkdays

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
                   total_worked_days,Rule_Id,Client_Sick_Time_Rule_Id,Client_Employee_Sick_Time_Accrual_Id)
      SELECT client_id,
             eor_employee_id,
             work_state,
             ISNULL(city,''),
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
             totalnumberofworkdays,CASE WHEN work_state='CA' AND ISNULL(city,'')='' THEN 1 ELSE Rule_Id END,client_sick_time_rule_id,client_employee_sick_time_accrual_id
      FROM   #tmp_sick_time_accrual_caps_weekly_data;
  END;

GO 
>>>>>>> 780df50e65... re #3714 #3711 Chnages for Client and Client Employee Sick time
||||||| parent of a02213c5d9... re 3714 sick Time Changes Moved to red gate folder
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
                   total_worked_hours)
||||||| parent of 65b7af96a5... re 3714 sick Time Changes Moved to red gate folder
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
                   total_worked_hours)
=======
      UPDATE Wf
      SET    wf.first_worked_date = rg.first_start_date
      FROM   #tmp_weekly_final_data wf
             JOIN CapsPay.Sick_Time_Accrual_Rule sr ON wf.work_state = sr.state
                                                       AND ISNULL(wf.city, '') = sr.city
             JOIN #tmp_for_rehiregapcheck rg ON wf.client_id = rg.client_id
                                                AND wf.eor_employee_id = rg.eor_employee_id
                                                AND sr.rule_id = rg.rule_id
                                                AND sr.is_deleted = 0
      WHERE  sr.is_carry_on_rehire = 1
             AND rg.dg > sr.rehired_days

>>>>>>> 65b7af96a5... re 3714 sick Time Changes Moved to red gate folder
      SELECT     t1.client_id,
                 t1.eor_employee_id,
                 t1.work_state,
                 sickRule.city,
                 t1.worked_hours,
                 t1.sick_time_applied_hours,
                 t1.work_end_date,
                 t1.eor_hire_date,
                 CONVERT(DATE, NULL) AS rehire_date,
                 t1.pay_date,
                 t1.number_of_employees,
                 t1.numberofworkdays,
                 FORMAT(GETDATE(), 'yyyy-MM-dd') AS last_run_date,
                 0 AS is_processed,
                 t1.first_worked_date,
                 t1.processed_week_number,
                 t1.total_worked_hours
      INTO       #tmp_sick_time_accrual_caps_weekly_data
      FROM       #tmp_weekly_final_data t1
      INNER JOIN CapsPay.Sick_Time_Accrual_Rule sickRule ON sickRule.state = t1.work_state
                                                            AND (ISNULL(sickRule.city, '') = ISNULL(t1.city, '')
                                                                  OR ISNULL(sickRule.city, '') = '')
                                                            AND sickRule.is_active = 1
                                                            AND sickRule.is_deleted = 0;

      UPDATE Sw
      SET    sw.first_worked_date = prev.work_start_date
      FROM   #tmp_sick_time_accrual_caps_weekly_data sw
             JOIN #tmp_prev_work_start_date prev ON prev.client_id = sw.client_id
                                                    AND prev.eor_employee_id = sw.eor_employee_id
                                                    AND prev.work_state = sw.work_state
                                                    AND prev.city = sw.city
      WHERE  Sw.work_state = 'CA'
             AND Sw.first_worked_date != prev.work_start_date
             AND Sw.city = ''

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
                   total_worked_hours)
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
             total_worked_hours
      FROM   #tmp_sick_time_accrual_caps_weekly_data;
  END; 
=======
      UPDATE Wf
      SET    wf.first_worked_date = rg.first_start_date
      FROM   #tmp_weekly_final_data wf
             JOIN CapsPay.Sick_Time_Accrual_Rule sr ON wf.work_state = sr.state
                                                       AND ISNULL(wf.city, '') = sr.city
             JOIN #tmp_for_rehiregapcheck rg ON wf.client_id = rg.client_id
                                                AND wf.eor_employee_id = rg.eor_employee_id
                                                AND sr.rule_id = rg.rule_id
                                                AND sr.is_deleted = 0
      WHERE  sr.is_carry_on_rehire = 1
             AND rg.dg > sr.rehired_days

      SELECT     t1.client_id,
                 t1.eor_employee_id,
                 t1.work_state,
                 sickRule.city,
                 t1.worked_hours,
                 t1.sick_time_applied_hours,
                 t1.work_end_date,
                 t1.eor_hire_date,
                 CONVERT(DATE, NULL) AS rehire_date,
                 t1.pay_date,
                 t1.number_of_employees,
                 t1.numberofworkdays,
                 FORMAT(GETDATE(), 'yyyy-MM-dd') AS last_run_date,
                 0 AS is_processed,
                 t1.first_worked_date,
                 t1.processed_week_number,
                 t1.total_worked_hours
      INTO       #tmp_sick_time_accrual_caps_weekly_data
      FROM       #tmp_weekly_final_data t1
      INNER JOIN CapsPay.Sick_Time_Accrual_Rule sickRule ON sickRule.state = t1.work_state
                                                            AND (ISNULL(sickRule.city, '') = ISNULL(t1.city, '')
                                                                  OR ISNULL(sickRule.city, '') = '')
                                                            AND sickRule.is_active = 1
                                                            AND sickRule.is_deleted = 0;

      UPDATE Sw
      SET    sw.first_worked_date = prev.work_start_date
      FROM   #tmp_sick_time_accrual_caps_weekly_data sw
             JOIN #tmp_prev_work_start_date prev ON prev.client_id = sw.client_id
                                                    AND prev.eor_employee_id = sw.eor_employee_id
                                                    AND prev.work_state = sw.work_state
                                                    AND prev.city = sw.city
      WHERE  Sw.work_state = 'CA'
             AND Sw.first_worked_date != prev.work_start_date
             AND Sw.city = ''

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
                   total_worked_hours)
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
             total_worked_hours
      FROM   #tmp_sick_time_accrual_caps_weekly_data;
  END; 
>>>>>>> a02213c5d9... re 3714 sick Time Changes Moved to red gate folder
||||||| parent of 16b1677131... revert 3714
                                                           ELSE
                                                             curyear
                                                         END
                                                  FROM   #tmpyear)
                 AND loc.state IN (SELECT DISTINCT
                                          state
                                   FROM   #tmp_sick_accrual_rule
                                   WHERE  cl.is_active = 1
                                          AND cl.is_deleted = 0);

      -- Hard code for warner brothers
      UPDATE #zz_hourly_cards_list
      SET    city = ''
      WHERE  work_state = 'CA'
             AND client_id = 10057;

      IF OBJECT_ID('tempdb..#tmp_final_data') IS NOT NULL
        DROP TABLE #tmp_final_data;

      SELECT t.timecard_header_id,
             t.batch_id,
             t.client_id,
             t.project_id,
             t.union_local_id,
             t.eor_employee_id,
             t.work_start_date,
             t.work_end_date,
             ISNULL(LAG(t.work_end_date)
                      OVER (
                        PARTITION BY t.eor_employee_id
                        ORDER BY t.work_end_date ), t.work_start_date) AS prev_work_end_date,
             DATEDIFF(DAY, ISNULL(LAG(t.work_end_date)
                                    OVER (
                                      PARTITION BY t.eor_employee_id
                                      ORDER BY t.work_end_date ), t.work_start_date), t.work_start_date) AS daysgap,
             ROW_NUMBER()
               OVER (
                 PARTITION BY t.eor_employee_id
                 ORDER BY t.work_end_date ) AS rownum,
             t.schedule_occupation_id,
             t.pay_type_code,
             t.actual_work_hours,
             t.worked_hours,
             t.total_worked_hours,
             t.location_id,
             t.city,
             t.zip,
             t.work_state,
             t.pay_date,
             t.timecard_type_id,
             t.is_worked_hours,
             sa.rehired_days,
             sa.is_carry_on_rehire,
             0 AS is_delete
      INTO   #tmp_final_data
      FROM   #zz_hourly_cards_list t
      JOIN   #tmp_sick_accrual_rule sa ON t.work_state = sa.state
                                          AND sa.city = t.city
                                          AND sa.is_active = 1
                                          AND sa.is_deleted = 0
                                          AND (t.client_id = sa.clientid
                                                OR sa.clientid = 0)
                                          AND (t.eor_employee_id = sa.eoremployeeid
                                                OR sa.eoremployeeid = 0);

      IF OBJECT_ID('tempdb..#empmaxrecord') IS NOT NULL
        DROP TABLE #empmaxrecord;

      SELECT mr.eor_employee_id,
             t.rownum
      INTO   #empmaxrecord
      FROM   #tmp_final_data t
      JOIN   (SELECT eor_employee_id,
                     MAX(rownum) AS maxrownum
              FROM   #tmp_final_data
              GROUP  BY
               eor_employee_id) AS mr ON mr.eor_employee_id = t.eor_employee_id
      WHERE  t.daysgap >= t.rehired_days
             AND t.is_carry_on_rehire = 1
             AND t.rehired_days > 0
             AND t.is_worked_hours = 1;

      UPDATE T
      SET    t.is_delete = 1
      FROM   #tmp_final_data t
             INNER JOIN #empmaxrecord e ON t.eor_employee_id = e.eor_employee_id
      WHERE  T.rownum < e.rownum;

      IF OBJECT_ID('tempdb..#zz_hourly_cards_list_final') IS NOT NULL
        DROP TABLE #zz_hourly_cards_list_final;

      SELECT     t1.client_id,
                 t1.eor_employee_id,
                 MIN(t1.work_start_date) AS work_start_date,
                 MAX(t1.work_end_date) AS work_end_date,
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
                 t1.work_state,
                 t1.city,
                 MAX(t1.pay_date) AS pay_date
      INTO       #zz_hourly_cards_list_final
      FROM       #tmp_final_data t1
      INNER JOIN #tmp_sick_accrual_rule t2 ON COALESCE(t2.city, '') = COALESCE(t1.city, '')
                                              AND t1.work_state = t2.state
                                              AND t2.is_deleted = 0
                                              AND t2.is_active = 1
                                              AND (t1.client_id = t2.clientid
                                                    OR t2.clientid = 0)
                                              AND (t1.eor_employee_id = t2.eoremployeeid
                                                    OR t2.eoremployeeid = 0)
      WHERE      t1.is_delete = 0
      GROUP      BY
        t1.client_id,
        t1.eor_employee_id,
        t1.work_state,
        t1.city;

      IF EXISTS (SELECT 1
                 FROM   #tmp_final_data tcf
                 JOIN   CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tcf.timecard_header_id
                                                                      AND tcha.is_deleted = 0
                 WHERE  ISNULL(tcha.is_negative_adjustment, 0) = 1)
        BEGIN
            UPDATE Zf
            SET    zf.work_end_date = a.work_end_date
            FROM   #zz_hourly_cards_list_final zf
                   JOIN (SELECT     tcf.client_id,
                                    tcf.eor_employee_id,
                                    MAX(tcf.work_end_date) AS Work_End_Date,
                                    tcf.work_state,
                                    tcf.city
                         FROM       #tmp_final_data tcf
                         LEFT JOIN  CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tcf.timecard_header_id
                                                                                  AND tcha.is_deleted = 0
                         INNER JOIN #tmp_sick_accrual_rule t2 ON COALESCE(t2.city, '') = COALESCE(tcf.city, '')
                                                                 AND tcf.work_state = t2.state
                                                                 AND t2.is_deleted = 0
                                                                 AND t2.is_active = 1
                                                                 AND (tcf.client_id = t2.clientid
                                                                       OR t2.clientid = 0)
                                                                 AND (tcf.eor_employee_id = t2.eoremployeeid
                                                                       OR t2.eoremployeeid = 0)
                         WHERE      ISNULL(tcha.is_negative_adjustment, 0) = 0
                         GROUP      BY
                          tcf.client_id,
                          tcf.eor_employee_id,
                          tcf.work_state,
                          tcf.city) AS a ON a.client_id = zf.client_id
                                            AND a.eor_employee_id = zf.eor_employee_id
                                            AND a.work_state = zf.work_state
                                            AND ISNULL(a.city, '') = ISNULL(zf.city, '');
        END;

      SET @V_Week_number = (SELECT DATEPART(wk, (SELECT MIN(pay_date)
                                                 FROM   #zz_hourly_cards_list_final)));

      SELECT MIN(wdata.first_worked_date) AS work_start_date,
             wdata.eor_employee_id,
             wdata.client_id,
             wdata.work_state,
             wdata.city
      INTO   #tmp_prev_work_start_date
      FROM   CapsPay.Sick_Time_Accrual_Caps_Weekly_Data wdata
      JOIN   #zz_hourly_cards_list_final fdata ON wdata.eor_employee_id = fdata.eor_employee_id
                                                  AND wdata.client_id = fdata.client_id
                                                  AND wdata.work_state = fdata.work_state
                                                  AND (wdata.city = fdata.city
                                                        OR wdata.city = '')
                                                  AND wdata.is_deleted = 0
      GROUP  BY
        wdata.eor_employee_id,
        wdata.client_id,
        wdata.work_state,
        wdata.city;

      UPDATE Pws
      SET    pws.work_start_date = fempwd.work_start_date
      FROM   #first_work_date_empwd fempwd
             JOIN #tmp_prev_work_start_date pws ON fempwd.client_id = pws.client_id
                                                   AND fempwd.eor_employee_id = pws.eor_employee_id
                                                   AND fempwd.work_state = pws.work_state
                                                   AND fempwd.city = pws.city
      WHERE  Pws.work_start_date != fempwd.work_start_date

      SELECT client_id,
             eor_employee_id,
             work_state,
             city,
             SUM(a.numberofworkdays) AS numberOfWorkDays,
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
                         numberofworkdays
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
                 t1.client_id,
                 t1.eor_employee_id,
                 t1.work_state,
                 t1.city,
                 t1.worked_hours,
                 t1.sick_time_applied_hours,
                 t1.work_end_date,
                 ee.eor_hire_date,
                 t1.pay_date,
                 t2.number_of_employees,
                 COALESCE(t3.numberofworkdays, 0) AS numberOfWorkDays,
                 COALESCE(t3.totalnumberofworkdays, 0) AS totalNumberOfWorkDays,
                 ISNULL(IIF(t1.work_start_date < prev.work_start_date, t1.work_start_date, prev.work_start_date), t1.work_start_date) AS first_worked_date,
                 @V_Week_number AS Processed_Week_Number,
                 t1.total_worked_hours,
                 CONVERT(DATE, NULL) AS Rehired_Date
      INTO       #tmp_weekly_final_data
      FROM       #zz_hourly_cards_list_final t1
      INNER JOIN CapsPay.Eo_Eor_Employee ee WITH ( NOLOCK ) ON ee.eor_employee_id = t1.eor_employee_id
      INNER JOIN (SELECT     ig.client_id AS client_id,
                             COUNT(DISTINCT sheet.eor_employee_id) number_of_employees
                  FROM       CapsPay.Ps_Pay_Sheet sheet
                  INNER JOIN CapsPay.Pr_Invoice_Group ig WITH ( NOLOCK ) ON ig.invoice_group_id = sheet.invoice_group_id
                  WHERE      sheet.is_deleted = 0
                             AND ig.is_deleted = 0
                             AND sheet.pay_date >= '2014-01-01'
                  GROUP      BY
                   ig.client_id) t2 ON t2.client_id = t1.client_id
      LEFT JOIN  #tmp_prev_work_start_date AS prev ON prev.eor_employee_id = t1.eor_employee_id
                                                      AND prev.client_id = t1.client_id
                                                      AND prev.work_state = t1.work_state
                                                      AND prev.city = t1.city
      LEFT JOIN  #empdays t3 ON t3.client_id = t1.client_id
                                AND t3.eor_employee_id = t1.eor_employee_id
                                AND t1.work_state = t3.work_state
                                AND ISNULL(t1.city, '') = ISNULL(t3.city, '')
      WHERE      ee.is_deleted = 0;

      UPDATE Rg
      SET    rg.first_start_date = zf.work_start_date,
             rg.dg = ISNULL(DATEDIFF(DAY, Rg.last_worked_date, zf.work_start_date), 1)
      FROM   #tmp_for_rehiregapcheck rg
             JOIN #zz_hourly_cards_list_final zf ON zf.client_id = rg.client_id
                                                    AND zf.eor_employee_id = rg.eor_employee_id
             JOIN #tmp_sick_accrual_rule sr ON sr.state = zf.work_state
                                               AND sr.city = zf.city
                                               AND sr.rule_id = rg.rule_id
                                               AND sr.is_deleted = 0
                                               AND sr.is_active = 1
                                               AND (zf.client_id = sr.clientid
                                                     OR sr.clientid = 0)
                                               AND (zf.eor_employee_id = sr.eoremployeeid
                                                     OR sr.eoremployeeid = 0)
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
           AS (SELECT sw.client_id,
                      sw.eor_employee_id,
                      sr.rule_id,
                      MAX(sw.last_worked_date) AS Last_Worked_Date
               FROM   CapsPay.Sick_Time_Accrual_Caps_Weekly_Data sw
               JOIN   #tmp_sick_accrual_rule sr ON sr.city = sw.city
                                                   AND sr.state = sw.work_state
                                                   AND sr.is_active = 1
                                                   AND sr.is_deleted = 0
                                                   AND (sw.client_id = sr.clientid
                                                         OR sr.clientid = 0)
                                                   AND (sw.eor_employee_id = sr.eoremployeeid
                                                         OR sr.eoremployeeid = 0)
               JOIN   #tmp_for_rehiregapcheck rg ON rg.client_id = sw.client_id
                                                    AND rg.eor_employee_id = sw.eor_employee_id
                                                    AND rg.rule_id = sr.rule_id
               GROUP  BY
                sw.client_id,
                sw.eor_employee_id,
                sr.rule_id)
      UPDATE Org
      SET    org.last_worked_date = a.last_worked_date,
             org.dg = ISNULL(DATEDIFF(DAY, a.last_worked_date, Org.first_start_date), 1)
      FROM   #tmp_for_rehiregapcheck org
             JOIN (SELECT sw.client_id,
                          sw.eor_employee_id,
                          sw.rule_id,
                          sw.last_worked_date AS Last_Worked_Date
                   FROM   lwdcheck sw
                   JOIN   #tmp_for_rehiregapcheck rg ON rg.client_id = sw.client_id
                                                        AND rg.eor_employee_id = sw.eor_employee_id
                                                        AND rg.rule_id = sw.rule_id
                   WHERE  sw.last_worked_date != rg.last_worked_date
                          AND NOT EXISTS (SELECT 1
                                          FROM   #tmpyear
                                          WHERE  iteration = 1
                                                 AND prev_data = 1)) AS a ON org.client_id = a.client_id
                                                                             AND org.eor_employee_id = a.eor_employee_id
                                                                             AND org.rule_id = a.rule_id;

      UPDATE Wf
      SET    wf.first_worked_date = fempwd.work_start_date
      FROM   #tmp_weekly_final_data wf
             JOIN #first_work_date_empwd fempwd ON fempwd.client_id = wf.client_id
                                                   AND wf.eor_employee_id = fempwd.eor_employee_id
                                                   AND wf.work_state = fempwd.work_state
                                                   AND wf.city = fempwd.city

      IF OBJECT_ID('tempdb..#tmp_sick_time_accrual_caps_weekly_data') IS NOT NULL
        DROP TABLE #tmp_sick_time_accrual_caps_weekly_data

      SELECT     t1.client_id,
                 t1.eor_employee_id,
                 t1.work_state,
                 sickRule.city,
                 t1.worked_hours,
                 t1.sick_time_applied_hours,
                 t1.work_end_date,
                 t1.eor_hire_date,
                 CONVERT(DATE, NULL) AS rehire_date,
                 t1.pay_date,
                 t1.number_of_employees,
                 t1.numberofworkdays,
                 t1.totalnumberofworkdays,
                 FORMAT(GETDATE(), 'yyyy-MM-dd') AS last_run_date,
                 0 AS is_processed,
                 t1.first_worked_date,
                 t1.processed_week_number,
                 t1.total_worked_hours,
                 sickRule.rule_id
      INTO       #tmp_sick_time_accrual_caps_weekly_data
      FROM       #tmp_weekly_final_data t1
      INNER JOIN #tmp_sick_accrual_rule sickRule ON sickRule.state = t1.work_state
                                                    AND (ISNULL(sickRule.city, '') = ISNULL(t1.city, '')
                                                          OR ISNULL(sickRule.city, '') = '')
                                                    AND sickRule.is_active = 1
                                                    AND sickRule.is_deleted = 0
                                                    AND (t1.client_id = sickRule.clientid
                                                          OR sickRule.clientid = 0)
                                                    AND (t1.eor_employee_id = sickRule.eoremployeeid
                                                          OR sickRule.eoremployeeid = 0);

      UPDATE Sw
      SET    sw.totalnumberofworkdays = empd.totalnumberofworkdays
      FROM   #tmp_sick_time_accrual_caps_weekly_data sw
             JOIN #empdays empd ON sw.client_id = empd.client_id
                                   AND sw.eor_employee_id = empd.eor_employee_id
                                   AND sw.work_state = empd.work_state
                                   AND sw.city = empd.city
      WHERE  empd.city = ''
             AND Sw.work_state = 'CA'
             AND Sw.totalnumberofworkdays != empd.totalnumberofworkdays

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
=======
                                                         ELSE curyear
                                                    END
                                             FROM   #tmpyear
                                         );

		;WITH lwdcheck
		AS(SELECT   sw.Client_Id ,
                    sw.Eor_Employee_Id ,
                    sr.Rule_Id ,
                    MAX(sw.Last_Worked_Date) AS Last_Worked_Date
        FROM     CapsPay.Sick_Time_Accrual_Caps_Weekly_Data sw
                    JOIN #tmp_sick_accrual_rule sr ON sr.City = sw.City
                                                            AND sr.State = sw.Work_State
															AND sr.Is_Active=1 AND sr.Is_Deleted=0
                    JOIN #tmp_for_rehiregapcheck rg ON rg.Client_Id = sw.Client_Id
                                                    AND rg.Eor_Employee_Id = sw.Eor_Employee_Id
                                                    AND rg.Rule_Id = sr.Rule_Id
													GROUP BY sw.Client_Id ,
                    sw.Eor_Employee_Id ,
                    sr.Rule_Id )

        UPDATE org
        SET    org.last_worked_date = a.Last_Worked_Date ,
               org.dg = ISNULL(DATEDIFF(DAY, a.Last_Worked_Date, org.first_start_date),1)
        FROM   #tmp_for_rehiregapcheck org
               JOIN (   SELECT   sw.Client_Id ,
                                 sw.Eor_Employee_Id ,
                                 sw.Rule_Id ,
                                 sw.Last_Worked_Date AS Last_Worked_Date
                        FROM     lwdcheck sw
                                 JOIN #tmp_for_rehiregapcheck rg ON rg.Client_Id = sw.Client_Id
                                                                    AND rg.Eor_Employee_Id = sw.Eor_Employee_Id
                                                                    AND rg.Rule_Id = sw.Rule_Id
                        WHERE    sw.Last_Worked_Date != rg.Last_Worked_Date
                                 AND NOT EXISTS (   SELECT 1
                                                    FROM   #tmpyear
                                                    WHERE  iteration = 1
                                                           AND prev_data = 1
                                                )
                    ) AS a ON org.client_id = a.Client_Id
                              AND org.eor_employee_id = a.Eor_Employee_Id
                              AND org.rule_id = a.Rule_Id;


        UPDATE wf
        SET    wf.first_worked_date = fempwd.work_start_date
        FROM   #tmp_weekly_final_data wf
		JOIN #first_work_date_empwd fempwd ON fempwd.client_id=wf.Client_Id AND wf.Eor_Employee_Id=fempwd.Eor_Employee_Id
		AND wf.Work_State=fempwd.Work_State AND wf.city=fempwd.city


		IF OBJECT_ID('tempdb..#tmp_sick_time_accrual_caps_weekly_data') IS NOT NULL
		DROP TABLE #tmp_sick_time_accrual_caps_weekly_data

        SELECT t1.Client_Id ,
               t1.Eor_Employee_Id ,
               t1.Work_State ,
               sickRule.City ,
               t1.worked_hours ,
               t1.sick_time_applied_hours ,
               t1.work_end_date ,
               t1.Eor_Hire_Date ,
               CONVERT(DATE, NULL) AS rehire_date ,
               t1.pay_date ,
               t1.number_of_employees ,
               t1.numberOfWorkDays ,
			   t1.totalNumberOfWorkDays ,
               FORMAT(GETDATE(), 'yyyy-MM-dd') AS last_run_date ,
               0 AS is_processed ,
               t1.first_worked_date ,
               t1.Processed_Week_Number ,
               t1.total_worked_hours ,
               sickRule.Rule_Id
        INTO   #tmp_sick_time_accrual_caps_weekly_data
        FROM   #tmp_weekly_final_data t1
               INNER JOIN #tmp_sick_accrual_rule sickRule ON sickRule.State = t1.Work_State
                                                                     AND (   ISNULL(
                                                                                       sickRule.City ,
                                                                                       ''
                                                                                   ) = ISNULL(
                                                                                                 t1.city ,
                                                                                                 ''
                                                                                             )
                                                                             OR ISNULL(
                                                                                          sickRule.City ,
                                                                                          ''
                                                                                      ) = ''
                                                                         )
                                                                     AND sickRule.Is_Active = 1
                                                                     AND sickRule.Is_Deleted = 0;

		UPDATE sw SET sw.totalNumberOfWorkDays=empd.totalNumberOfWorkDays
		FROM #tmp_sick_time_accrual_caps_weekly_data sw
		JOIN #empdays empd ON sw.Client_Id=empd.Client_Id
		AND sw.Eor_Employee_Id=empd.Eor_Employee_Id AND sw.Work_State=empd.work_state AND sw.City=empd.city
		WHERE  empd.city='' AND sw.Work_State='CA'
		AND sw.totalNumberOfWorkDays!=empd.totalNumberOfWorkDays
		
		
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
                                                                   total_worked_hours,Total_Worked_Days
                                                               )
                    SELECT Client_Id ,
                           Eor_Employee_Id ,
                           Work_State ,
                           City ,
                           worked_hours ,
                           sick_time_applied_hours ,
                           work_end_date ,
                           Eor_Hire_Date ,
                           rehire_date ,
                           pay_date ,
                           number_of_employees ,
                           numberOfWorkDays ,
                           last_run_date ,
                           is_processed ,
                           first_worked_date ,
                           Processed_Week_Number ,
                           total_worked_hours,totalNumberOfWorkDays
                    FROM   #tmp_sick_time_accrual_caps_weekly_data;
    END;

<<<<<<< HEAD
GO
>>>>>>> 16b1677131... revert 3714
||||||| parent of f751487e55... 3714 updated changes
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
               CASE WHEN ( tcg.Work_Start_Date >= sickRule.Effective_Date ) THEN
                        tcg.Sick_Time_Hours
                    ELSE 0
               END AS worked_hours ,
               tcg.Sick_Time_Hours AS total_worked_hours ,
               COALESCE(tcg.Location_Id, tch.Location_Id) AS location_id ,
               COALESCE(map.City, '') AS city ,
               loc.Zip ,
               tcg.Work_State ,
               sheet.Pay_Date ,
               tch.Timecard_Type_Id ,
               1 AS is_worked_hours ,
               CASE WHEN ( tcg.Work_Start_Date >= sickRule.Effective_Date ) THEN
                        tcg.G_Hours
                    ELSE 0
               END AS woe_worked_hours ,
               tcg.G_Hours AS woe_total_worked_hours ,
               CASE WHEN (   hso.Description LIKE '%EXEMPT%'
                             AND hso.Description NOT LIKE '%NON EXEMPT%'
                         ) THEN 1
                    ELSE 0
               END AS is_exempt ,
               CASE WHEN pb.Batch_Type IN ( 'Adjustment', 'Reissue-Checks' ) THEN
                        1
                    ELSE 0
               END is_adjustment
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
               INNER JOIN CapsPay.Cl_Project_Location loc WITH ( NOLOCK ) ON loc.Project_Location_Id = COALESCE(tcg.Project_Location_Id, tch.Project_Location_Id)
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
               LEFT JOIN #tmp_sick_accrual_rule sickRule ON sickRule.State = tcg.Work_State
                                                                    AND sickRule.Is_Deleted = 0 AND sickrule.Is_Active=1
                                                                    AND sickRule.City = COALESCE(map.City, '')
               JOIN CapsPay.Cl_Client cl ON cl.Client_Id = cpl.Client_Id
                                            AND cl.Is_Deleted = 0
        WHERE  pt.Is_Sicktime_Accrual = 1
               AND cl.Is_Sick_Time_Accrual = 1
               AND tch.Timecard_Type_Id != 5
               AND YEAR(tcg.Work_Start_Date) = (   SELECT CASE WHEN iteration = 1
                                                                    AND prev_data = 1 THEN
                                                                   preyear
                                                               ELSE curyear
                                                          END
                                                   FROM   #tmpyear
                                               )
               AND loc.State IN (   SELECT DISTINCT State
                                    FROM   #tmp_sick_accrual_rule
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
                           CASE WHEN ( tcg.Work_Start_Date >= sickRule.Effective_Date ) THEN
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
                           1 AS is_worked_hours ,
                           CASE WHEN ( tcg.Work_Start_Date >= sickRule.Effective_Date ) THEN
                                    tcg.G_Hours
                                ELSE 0
                           END AS woe_worked_hours ,
                           tcg.G_Hours AS woe_total_worked_hours ,
                           CASE WHEN (   hso.Description LIKE '%EXEMPT%'
                                         AND hso.Description NOT LIKE '%NON EXEMPT%'
                                     ) THEN 1
                                ELSE 0
                           END AS is_exempt ,
                           CASE WHEN pb.Batch_Type IN ( 'Adjustment' ,
                                                        'Reissue-Checks'
                                                      ) THEN
                                    1
                                ELSE 0
                           END is_adjustment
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
                           INNER JOIN CapsPay.Cl_Project_Location loc WITH ( NOLOCK ) ON loc.Project_Location_Id = COALESCE(tcg.Project_Location_Id, tch.Project_Location_Id)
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
                           INNER JOIN #tmp_sick_accrual_rule sickRule ON sickRule.State = tcg.Work_State
                                                                                 AND sickRule.Is_Deleted = 0 AND sickrule.Is_Active=1
                                                                                 AND sickRule.City = COALESCE(map.City, '')
                           JOIN CapsPay.Cl_Client cl ON cl.Client_Id = cpl.Client_Id
                                                        AND cl.Is_Deleted = 0
                    WHERE  tch.Timecard_Type_Id = 5
                           AND pt.Is_Sicktime_Accrual = 1
                           AND cl.Is_Sick_Time_Accrual = 1
                           AND YEAR(tcg.Work_Start_Date) = (   SELECT CASE WHEN iteration = 1
                                                                                AND prev_data = 1 THEN
                                                                               preyear
                                                                           ELSE
                                                                               curyear
                                                                      END
                                                               FROM   #tmpyear
                                                           )
                           AND loc.State IN (   SELECT DISTINCT State
                                                FROM   #tmp_sick_accrual_rule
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
                           CASE WHEN tcg.Work_Start_Date >= sickRule.Effective_Date THEN tcg.Sick_Time_Hours
                                  ELSE 0
                             END AS worked_hours ,
                           tcg.Sick_Time_Hours AS total_worked_hours ,
                           COALESCE(tcg.Location_Id, tch.Location_Id) AS location_id ,
                           COALESCE(map.City, '') AS city ,
                           loc.Zip ,
                           tcg.Work_State ,
                           sheet.Pay_Date ,
                           tch.Timecard_Type_Id ,
                           0 AS is_worked_hours ,
                           CASE WHEN ( tcg.Work_Start_Date >= sickRule.Effective_Date ) THEN
                                    tcg.G_Hours
                                ELSE 0
                           END AS woe_worked_hours ,
                           tcg.G_Hours AS woe_total_worked_hours ,
                           CASE WHEN (   (   hso.Description LIKE '%EXEMPT%'
                                             AND hso.Description NOT LIKE '%NON EXEMPT%'
                                         )
                                         OR sheet.Eor_Id = 3
                                     ) THEN 1
                                ELSE 0
                           END is_exempt ,
                           CASE WHEN pb.Batch_Type IN ( 'Adjustment' ,
                                                        'Reissue-Checks'
                                                      ) THEN
                                    1
                                ELSE 0
                           END is_adjustment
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
                           INNER JOIN CapsPay.Cl_Project_Location loc WITH ( NOLOCK ) ON loc.Project_Location_Id = COALESCE(tcg.Project_Location_Id, tch.Project_Location_Id)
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
                           INNER JOIN #tmp_sick_accrual_rule sickRule ON sickRule.State = tcg.Work_State
                                                                                 AND sickRule.Is_Deleted = 0 AND sickrule.Is_Active=1
                                                                                 AND sickRule.City = COALESCE(map.City, '')
                           JOIN CapsPay.Cl_Client cl ON cl.Client_Id = cpl.Client_Id
                                                        AND cl.Is_Deleted = 0
                    WHERE  pt.Pay_Type IN ( 'SICK', '91', '432', '328', '004' )
                           AND cl.Is_Sick_Time_Accrual = 1
                           AND YEAR(tcg.Work_Start_Date) = (   SELECT CASE WHEN iteration = 1
                                                                                AND prev_data = 1 THEN
                                                                               preyear
                                                                           ELSE
                                                                               curyear
                                                                      END
                                                               FROM   #tmpyear
                                                           )
                           AND loc.State IN (   SELECT DISTINCT State
                                                FROM   #tmp_sick_accrual_rule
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
               JOIN #tmp_sick_accrual_rule sa ON t.Work_State = sa.State
                                                         AND sa.City = t.city AND sa.Is_Active=1
                                                         AND sa.Is_Deleted = 0;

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
               AND t.Is_Carry_On_Rehire = 1
               AND t.Rehired_Days > 0
               AND t.is_worked_hours = 1;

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
                 INNER JOIN #tmp_sick_accrual_rule t2 ON COALESCE(t2.City, '') = COALESCE(t1.city, '')
                                                                 AND t1.Work_State = t2.State
                                                                 AND t2.Is_Deleted = 0
                                                                 AND t2.Is_Active = 1
        WHERE    t1.is_delete = 0
        GROUP BY t1.Client_Id ,
                 t1.Eor_Employee_Id ,
                 t1.Work_State ,
                 t1.city;

        IF EXISTS (   SELECT 1
                      FROM   #tmp_final_data tcf
                             JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.Timecard_Header_Id = tcf.Timecard_Header_Id
                                                                                AND tcha.Is_Deleted = 0
                      WHERE  ISNULL(tcha.Is_Negative_Adjustment, 0) = 1
                  )
            BEGIN
                UPDATE zf
                SET    work_end_date = a.Work_End_Date
                FROM   #zz_hourly_cards_list_final zf
                       JOIN (   SELECT   tcf.Client_Id ,
                                         tcf.Eor_Employee_Id ,
                                         MAX(tcf.Work_End_Date) AS Work_End_Date ,
                                         tcf.Work_State ,
                                         tcf.city
                                FROM     #tmp_final_data tcf
                                         LEFT JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.Timecard_Header_Id = tcf.Timecard_Header_Id
                                                                                                 AND tcha.Is_Deleted = 0
                                         INNER JOIN #tmp_sick_accrual_rule t2 ON COALESCE(t2.City, '') = COALESCE(tcf.city, '')
                                                                                         AND tcf.Work_State = t2.State
                                                                                         AND t2.Is_Deleted = 0
                                                                                         AND t2.Is_Active = 1
                                WHERE    ISNULL(tcha.Is_Negative_Adjustment, 0) = 0
                                GROUP BY tcf.Client_Id ,
                                         tcf.Eor_Employee_Id ,
                                         tcf.Work_State ,
                                         tcf.city
                            ) AS a ON a.Client_Id = zf.Client_Id
                                      AND a.Eor_Employee_Id = zf.Eor_Employee_Id
                                      AND a.Work_State = zf.Work_State
                                      AND ISNULL(a.city, '') = ISNULL(
                                                                         zf.city ,
                                                                         ''
                                                                     );
            END;

        SET @V_Week_number = ( SELECT DATEPART(
                                                  wk ,
                                          (   SELECT MIN(pay_date)
                                              FROM   #zz_hourly_cards_list_final
                                          )
                                              )
                             );

        SELECT   MIN(wdata.first_worked_date) AS work_start_date ,
                 wdata.Eor_Employee_Id ,
                 wdata.Client_Id ,
                 wdata.Work_State ,
                 wdata.City
        INTO     #tmp_prev_work_start_date
        FROM     CapsPay.Sick_Time_Accrual_Caps_Weekly_Data wdata
                 JOIN #zz_hourly_cards_list_final fdata ON wdata.Eor_Employee_Id = fdata.Eor_Employee_Id
                                                           AND wdata.Client_Id = fdata.Client_Id
                                                           AND wdata.Work_State = fdata.Work_State
                                                           AND (   wdata.City = fdata.city
                                                                   OR wdata.City = ''
                                                               )
                                                           AND wdata.is_deleted = 0
        GROUP BY wdata.Eor_Employee_Id ,
                 wdata.Client_Id ,
                 wdata.Work_State ,
                 wdata.City;

		UPDATE pws SET pws.work_start_date=fempwd.Work_Start_Date
		FROM #first_work_date_empwd fempwd
		JOIN #tmp_prev_work_start_date pws ON fempwd.client_id=pws.Client_Id AND fempwd.eor_employee_id=pws.Eor_Employee_Id AND fempwd.work_state=pws.Work_State AND fempwd.city=pws.City
		WHERE pws.work_start_date!=fempwd.Work_Start_Date


		SELECT   client_id ,
				 eor_employee_id ,
				 work_state ,
				 city ,
				 SUM(a.numberOfWorkDays) AS numberOfWorkDays ,
				 SUM(totalNumberOfWorkDays) AS totalNumberOfWorkDays
		INTO     #empdays
		FROM     (   SELECT client_id ,
							eor_employee_id ,
							CASE WHEN YEAR(Work_Start_Date) = (   SELECT DISTINCT CASE WHEN iteration = 1
																							AND prev_data = 1 THEN
																						   preyear
																					   ELSE
																						   curyear
																				  END
																  FROM   #tmpyear
															  ) THEN numberOfWorkDays
								 ELSE 0
							END AS numberOfWorkDays ,
							totalNumberOfWorkDays AS totalNumberOfWorkDays ,
							work_state ,
							city
					 FROM   #employee_work_days_final
					 WHERE is_deleted=0
				 ) AS a
		GROUP BY client_id ,
				 eor_employee_id ,
				 work_state ,
				 city;
				 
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
			   COALESCE(t3.totalNumberOfWorkDays, 0) AS totalNumberOfWorkDays ,
               ISNULL(IIF(t1.work_start_date<prev.work_start_date,t1.work_start_date,prev.work_start_date), t1.work_start_date) AS first_worked_date ,
               @V_Week_number AS Processed_Week_Number ,
               t1.total_worked_hours,CONVERT(DATE,NULL) AS Rehired_Date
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
               LEFT JOIN #tmp_prev_work_start_date AS prev ON prev.Eor_Employee_Id = t1.Eor_Employee_Id
                                                              AND prev.Client_Id = t1.Client_Id
                                                              AND prev.Work_State = t1.Work_State
                                                              AND prev.City = t1.city
               LEFT JOIN #empdays t3 ON t3.Client_Id = t1.Client_Id
                                 AND t3.eor_employee_id = t1.Eor_Employee_Id
                                 AND t1.Work_State = t3.Work_State
                                 AND ISNULL(t1.city, '') = ISNULL(t3.city, '')
        WHERE  ee.Is_Deleted = 0;


        UPDATE rg
        SET    rg.first_start_date = zf.work_start_date ,
               rg.dg = ISNULL(DATEDIFF(DAY, rg.last_worked_date, zf.work_start_date),1)
        FROM   #tmp_for_rehiregapcheck rg
               JOIN #zz_hourly_cards_list_final zf ON zf.Client_Id = rg.client_id
                                                      AND zf.Eor_Employee_Id = rg.Eor_Employee_Id
               JOIN #tmp_sick_accrual_rule sr ON sr.State = zf.Work_State
                                                         AND sr.City = zf.city
                                                         AND sr.Rule_Id = rg.rule_id
														 AND sr.Is_Deleted=0 AND sr.Is_Active=1
        WHERE  YEAR(first_start_date) != (   SELECT CASE WHEN iteration = 1
                                                              AND prev_data = 1 THEN
||||||| parent of 5a82e4faf2... re #3714 Changes for Client Employee sick time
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
               CASE WHEN ( tcg.Work_Start_Date >= sickRule.Effective_Date ) THEN
                        tcg.Sick_Time_Hours
                    ELSE 0
               END AS worked_hours ,
               tcg.Sick_Time_Hours AS total_worked_hours ,
               COALESCE(tcg.Location_Id, tch.Location_Id) AS location_id ,
               COALESCE(map.City, '') AS city ,
               loc.Zip ,
               tcg.Work_State ,
               sheet.Pay_Date ,
               tch.Timecard_Type_Id ,
               1 AS is_worked_hours ,
               CASE WHEN ( tcg.Work_Start_Date >= sickRule.Effective_Date ) THEN
                        tcg.G_Hours
                    ELSE 0
               END AS woe_worked_hours ,
               tcg.G_Hours AS woe_total_worked_hours ,
               CASE WHEN (   hso.Description LIKE '%EXEMPT%'
                             AND hso.Description NOT LIKE '%NON EXEMPT%'
                         ) THEN 1
                    ELSE 0
               END AS is_exempt ,
               CASE WHEN pb.Batch_Type IN ( 'Adjustment', 'Reissue-Checks' ) THEN
                        1
                    ELSE 0
               END is_adjustment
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
               INNER JOIN CapsPay.Cl_Project_Location loc WITH ( NOLOCK ) ON loc.Project_Location_Id = COALESCE(tcg.Project_Location_Id, tch.Project_Location_Id)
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
               LEFT JOIN #tmp_sick_accrual_rule sickRule ON sickRule.State = tcg.Work_State
                                                                    AND sickRule.Is_Deleted = 0 AND sickrule.Is_Active=1
                                                                    AND sickRule.City = COALESCE(map.City, '')
               JOIN CapsPay.Cl_Client cl ON cl.Client_Id = cpl.Client_Id
                                            AND cl.Is_Deleted = 0
        WHERE  pt.Is_Sicktime_Accrual = 1
               AND cl.Is_Sick_Time_Accrual = 1
               AND tch.Timecard_Type_Id != 5
               AND YEAR(tcg.Work_Start_Date) = (   SELECT CASE WHEN iteration = 1
                                                                    AND prev_data = 1 THEN
                                                                   preyear
                                                               ELSE curyear
                                                          END
                                                   FROM   #tmpyear
                                               )
               AND loc.State IN (   SELECT DISTINCT State
                                    FROM   #tmp_sick_accrual_rule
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
                           CASE WHEN ( tcg.Work_Start_Date >= sickRule.Effective_Date ) THEN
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
                           1 AS is_worked_hours ,
                           CASE WHEN ( tcg.Work_Start_Date >= sickRule.Effective_Date ) THEN
                                    tcg.G_Hours
                                ELSE 0
                           END AS woe_worked_hours ,
                           tcg.G_Hours AS woe_total_worked_hours ,
                           CASE WHEN (   hso.Description LIKE '%EXEMPT%'
                                         AND hso.Description NOT LIKE '%NON EXEMPT%'
                                     ) THEN 1
                                ELSE 0
                           END AS is_exempt ,
                           CASE WHEN pb.Batch_Type IN ( 'Adjustment' ,
                                                        'Reissue-Checks'
                                                      ) THEN
                                    1
                                ELSE 0
                           END is_adjustment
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
                           INNER JOIN CapsPay.Cl_Project_Location loc WITH ( NOLOCK ) ON loc.Project_Location_Id = COALESCE(tcg.Project_Location_Id, tch.Project_Location_Id)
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
                           INNER JOIN #tmp_sick_accrual_rule sickRule ON sickRule.State = tcg.Work_State
                                                                                 AND sickRule.Is_Deleted = 0 AND sickrule.Is_Active=1
                                                                                 AND sickRule.City = COALESCE(map.City, '')
                           JOIN CapsPay.Cl_Client cl ON cl.Client_Id = cpl.Client_Id
                                                        AND cl.Is_Deleted = 0
                    WHERE  tch.Timecard_Type_Id = 5
                           AND pt.Is_Sicktime_Accrual = 1
                           AND cl.Is_Sick_Time_Accrual = 1
                           AND YEAR(tcg.Work_Start_Date) = (   SELECT CASE WHEN iteration = 1
                                                                                AND prev_data = 1 THEN
                                                                               preyear
                                                                           ELSE
                                                                               curyear
                                                                      END
                                                               FROM   #tmpyear
                                                           )
                           AND loc.State IN (   SELECT DISTINCT State
                                                FROM   #tmp_sick_accrual_rule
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
                           CASE WHEN tcg.Work_Start_Date >= sickRule.Effective_Date THEN tcg.Sick_Time_Hours
                                  ELSE 0
                             END AS worked_hours ,
                           tcg.Sick_Time_Hours AS total_worked_hours ,
                           COALESCE(tcg.Location_Id, tch.Location_Id) AS location_id ,
                           COALESCE(map.City, '') AS city ,
                           loc.Zip ,
                           tcg.Work_State ,
                           sheet.Pay_Date ,
                           tch.Timecard_Type_Id ,
                           0 AS is_worked_hours ,
                           CASE WHEN ( tcg.Work_Start_Date >= sickRule.Effective_Date ) THEN
                                    tcg.G_Hours
                                ELSE 0
                           END AS woe_worked_hours ,
                           tcg.G_Hours AS woe_total_worked_hours ,
                           CASE WHEN (   (   hso.Description LIKE '%EXEMPT%'
                                             AND hso.Description NOT LIKE '%NON EXEMPT%'
                                         )
                                         OR sheet.Eor_Id = 3
                                     ) THEN 1
                                ELSE 0
                           END is_exempt ,
                           CASE WHEN pb.Batch_Type IN ( 'Adjustment' ,
                                                        'Reissue-Checks'
                                                      ) THEN
                                    1
                                ELSE 0
                           END is_adjustment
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
                           INNER JOIN CapsPay.Cl_Project_Location loc WITH ( NOLOCK ) ON loc.Project_Location_Id = COALESCE(tcg.Project_Location_Id, tch.Project_Location_Id)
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
                           INNER JOIN #tmp_sick_accrual_rule sickRule ON sickRule.State = tcg.Work_State
                                                                                 AND sickRule.Is_Deleted = 0 AND sickrule.Is_Active=1
                                                                                 AND sickRule.City = COALESCE(map.City, '')
                           JOIN CapsPay.Cl_Client cl ON cl.Client_Id = cpl.Client_Id
                                                        AND cl.Is_Deleted = 0
                    WHERE  pt.Pay_Type IN ( 'SICK', '91', '432', '328', '004' )
                           AND cl.Is_Sick_Time_Accrual = 1
                           AND YEAR(tcg.Work_Start_Date) = (   SELECT CASE WHEN iteration = 1
                                                                                AND prev_data = 1 THEN
                                                                               preyear
                                                                           ELSE
                                                                               curyear
                                                                      END
                                                               FROM   #tmpyear
                                                           )
                           AND loc.State IN (   SELECT DISTINCT State
                                                FROM   #tmp_sick_accrual_rule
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
               JOIN #tmp_sick_accrual_rule sa ON t.Work_State = sa.State
                                                         AND sa.City = t.city AND sa.Is_Active=1
                                                         AND sa.Is_Deleted = 0;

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
               AND t.Is_Carry_On_Rehire = 1
               AND t.Rehired_Days > 0
               AND t.is_worked_hours = 1;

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
                 INNER JOIN #tmp_sick_accrual_rule t2 ON COALESCE(t2.City, '') = COALESCE(t1.city, '')
                                                                 AND t1.Work_State = t2.State
                                                                 AND t2.Is_Deleted = 0
                                                                 AND t2.Is_Active = 1
        WHERE    t1.is_delete = 0
        GROUP BY t1.Client_Id ,
                 t1.Eor_Employee_Id ,
                 t1.Work_State ,
                 t1.city;

        IF EXISTS (   SELECT 1
                      FROM   #tmp_final_data tcf
                             JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.Timecard_Header_Id = tcf.Timecard_Header_Id
                                                                                AND tcha.Is_Deleted = 0
                      WHERE  ISNULL(tcha.Is_Negative_Adjustment, 0) = 1
                  )
            BEGIN
                UPDATE zf
                SET    work_end_date = a.Work_End_Date
                FROM   #zz_hourly_cards_list_final zf
                       JOIN (   SELECT   tcf.Client_Id ,
                                         tcf.Eor_Employee_Id ,
                                         MAX(tcf.Work_End_Date) AS Work_End_Date ,
                                         tcf.Work_State ,
                                         tcf.city
                                FROM     #tmp_final_data tcf
                                         LEFT JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.Timecard_Header_Id = tcf.Timecard_Header_Id
                                                                                                 AND tcha.Is_Deleted = 0
                                         INNER JOIN #tmp_sick_accrual_rule t2 ON COALESCE(t2.City, '') = COALESCE(tcf.city, '')
                                                                                         AND tcf.Work_State = t2.State
                                                                                         AND t2.Is_Deleted = 0
                                                                                         AND t2.Is_Active = 1
                                WHERE    ISNULL(tcha.Is_Negative_Adjustment, 0) = 0
                                GROUP BY tcf.Client_Id ,
                                         tcf.Eor_Employee_Id ,
                                         tcf.Work_State ,
                                         tcf.city
                            ) AS a ON a.Client_Id = zf.Client_Id
                                      AND a.Eor_Employee_Id = zf.Eor_Employee_Id
                                      AND a.Work_State = zf.Work_State
                                      AND ISNULL(a.city, '') = ISNULL(
                                                                         zf.city ,
                                                                         ''
                                                                     );
            END;

        SET @V_Week_number = ( SELECT DATEPART(
                                                  wk ,
                                          (   SELECT MIN(pay_date)
                                              FROM   #zz_hourly_cards_list_final
                                          )
                                              )
                             );

        SELECT   MIN(wdata.first_worked_date) AS work_start_date ,
                 wdata.Eor_Employee_Id ,
                 wdata.Client_Id ,
                 wdata.Work_State ,
                 wdata.City
        INTO     #tmp_prev_work_start_date
        FROM     CapsPay.Sick_Time_Accrual_Caps_Weekly_Data wdata
                 JOIN #zz_hourly_cards_list_final fdata ON wdata.Eor_Employee_Id = fdata.Eor_Employee_Id
                                                           AND wdata.Client_Id = fdata.Client_Id
                                                           AND wdata.Work_State = fdata.Work_State
                                                           AND (   wdata.City = fdata.city
                                                                   OR wdata.City = ''
                                                               )
                                                           AND wdata.is_deleted = 0
        GROUP BY wdata.Eor_Employee_Id ,
                 wdata.Client_Id ,
                 wdata.Work_State ,
                 wdata.City;

		UPDATE pws SET pws.work_start_date=fempwd.Work_Start_Date
		FROM #first_work_date_empwd fempwd
		JOIN #tmp_prev_work_start_date pws ON fempwd.client_id=pws.Client_Id AND fempwd.eor_employee_id=pws.Eor_Employee_Id AND fempwd.work_state=pws.Work_State AND fempwd.city=pws.City
		WHERE pws.work_start_date!=fempwd.Work_Start_Date


		SELECT   client_id ,
				 eor_employee_id ,
				 work_state ,
				 city ,
				 SUM(a.numberOfWorkDays) AS numberOfWorkDays ,
				 SUM(totalNumberOfWorkDays) AS totalNumberOfWorkDays
		INTO     #empdays
		FROM     (   SELECT client_id ,
							eor_employee_id ,
							CASE WHEN YEAR(Work_Start_Date) = (   SELECT DISTINCT CASE WHEN iteration = 1
																							AND prev_data = 1 THEN
																						   preyear
																					   ELSE
																						   curyear
																				  END
																  FROM   #tmpyear
															  ) THEN numberOfWorkDays
								 ELSE 0
							END AS numberOfWorkDays ,
							totalNumberOfWorkDays AS totalNumberOfWorkDays ,
							work_state ,
							city
					 FROM   #employee_work_days_final
					 WHERE is_deleted=0
				 ) AS a
		GROUP BY client_id ,
				 eor_employee_id ,
				 work_state ,
				 city;
				 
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
			   COALESCE(t3.totalNumberOfWorkDays, 0) AS totalNumberOfWorkDays ,
               ISNULL(IIF(t1.work_start_date<prev.work_start_date,t1.work_start_date,prev.work_start_date), t1.work_start_date) AS first_worked_date ,
               @V_Week_number AS Processed_Week_Number ,
               t1.total_worked_hours,CONVERT(DATE,NULL) AS Rehired_Date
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
               LEFT JOIN #tmp_prev_work_start_date AS prev ON prev.Eor_Employee_Id = t1.Eor_Employee_Id
                                                              AND prev.Client_Id = t1.Client_Id
                                                              AND prev.Work_State = t1.Work_State
                                                              AND prev.City = t1.city
               LEFT JOIN #empdays t3 ON t3.Client_Id = t1.Client_Id
                                 AND t3.eor_employee_id = t1.Eor_Employee_Id
                                 AND t1.Work_State = t3.Work_State
                                 AND ISNULL(t1.city, '') = ISNULL(t3.city, '')
        WHERE  ee.Is_Deleted = 0;


        UPDATE rg
        SET    rg.first_start_date = zf.work_start_date ,
               rg.dg = ISNULL(DATEDIFF(DAY, rg.last_worked_date, zf.work_start_date),1)
        FROM   #tmp_for_rehiregapcheck rg
               JOIN #zz_hourly_cards_list_final zf ON zf.Client_Id = rg.client_id
                                                      AND zf.Eor_Employee_Id = rg.Eor_Employee_Id
               JOIN #tmp_sick_accrual_rule sr ON sr.State = zf.Work_State
                                                         AND sr.City = zf.city
                                                         AND sr.Rule_Id = rg.rule_id
														 AND sr.Is_Deleted=0 AND sr.Is_Active=1
        WHERE  YEAR(first_start_date) != (   SELECT CASE WHEN iteration = 1
                                                              AND prev_data = 1 THEN
=======
  BEGIN
      IF OBJECT_ID('tempdb..#tmp_processed_data') IS NOT NULL
        DROP TABLE #tmp_processed_data;

      IF OBJECT_ID('tempdb..#tmp_history_data') IS NOT NULL
        DROP TABLE #tmp_history_data;

      IF OBJECT_ID('tempdb..#tmp_old_data') IS NOT NULL
        DROP TABLE #tmp_old_data;

      IF OBJECT_ID('tempdb..#tmp_weekly_final_data') IS NOT NULL
        DROP TABLE #tmp_weekly_final_data;

      IF OBJECT_ID('tempdb..#tmp_final_rows') IS NOT NULL
        DROP TABLE #tmp_final_rows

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

      SELECT     tcg.timecard_header_id,
                 tch.batch_id,
                 cpl.client_id,
                 pb.project_id,
                 tcg.union_local_id,
                 sheet.eor_employee_id,
                 tcg.work_start_date,
                 tcg.work_end_date,
                 tcg.schedule_occupation_id,
                 tcg.pay_type_code,
                 tcg.actual_work_hours,
                 CASE
                   WHEN (tcg.work_start_date >= sickRule.effective_date) THEN
                     tcg.sick_time_hours
                   ELSE
                     0
                 END AS worked_hours,
                 tcg.sick_time_hours AS total_worked_hours,
                 COALESCE(tcg.location_id, tch.location_id) AS location_id,
                 COALESCE(map.city, '') AS city,
                 loc.zip,
                 tcg.work_state,
                 sheet.pay_date,
                 tch.timecard_type_id,
                 1 AS is_worked_hours,
                 CASE
                   WHEN (tcg.work_start_date >= sickRule.effective_date) THEN
                     tcg.g_hours
                   ELSE
                     0
                 END AS woe_worked_hours,
                 tcg.g_hours AS woe_total_worked_hours,
                 CASE
                   WHEN (hso.description LIKE '%EXEMPT%'
                         AND hso.description NOT LIKE '%NON EXEMPT%') THEN
                     1
                   ELSE
                     0
                 END AS is_exempt,
                 CASE
                   WHEN pb.batch_type IN ('Adjustment', 'Reissue-Checks') THEN
                     1
                   ELSE
                     0
                 END is_adjustment
      INTO       #zz_hourly_cards_list
      FROM       #tmp_paysheet sheet
      INNER JOIN CapsPay.Tc_Timecard_Header tch WITH ( NOLOCK ) ON sheet.pay_sheet_id = tch.pay_sheet_id
                                                                   AND tch.is_deleted = 0
                                                                   AND tch.is_sick_time_processed = 0
      INNER JOIN CapsPay.Tc_Timecard_Gross tcg WITH ( NOLOCK ) ON tcg.timecard_header_id = tch.timecard_header_id
                                                                  AND tcg.is_deleted = 0
      INNER JOIN CapsPay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                        AND pb.is_deleted = 0
      INNER JOIN CapsPay.Cl_Project cpl ON cpl.project_id = pb.project_id
                                           AND cpl.is_deleted = 0
      INNER JOIN CapsPay.Cl_Project_Location loc WITH ( NOLOCK ) ON loc.project_location_id = COALESCE(tcg.project_location_id, tch.project_location_id)
                                                                    AND loc.is_deleted = 0
      INNER JOIN CapsPay.Pr_Pay_Type pt WITH ( NOLOCK ) ON pt.pay_type_id = tcg.pay_type_id
                                                           AND pt.is_deleted = 0
      INNER JOIN CapsPay.Em_Occupation eo WITH ( NOLOCK ) ON eo.occupation_id = tch.occupation_id
                                                             AND eo.is_deleted = 0
      INNER JOIN CapsPay.Hg_Schedule_Occupation hso WITH ( NOLOCK ) ON hso.schedule_occupation_id = COALESCE(tcg.schedule_occupation_id, eo.schedule_occupation_id)
      LEFT JOIN  CapsPay.Sick_Time_City_Zip_Code_Mapping map WITH ( NOLOCK ) ON map.state = loc.state
                                                                                AND loc.zip BETWEEN map.zip_from AND map.zip_to
                                                                                AND (tcg.work_start_date >= map.effective_date)
      LEFT JOIN  #tmp_sick_accrual_rule sickRule ON sickRule.state = tcg.work_state
                                                    AND sickRule.is_deleted = 0
                                                    AND sickrule.is_active = 1
                                                    AND sickRule.city = COALESCE(map.city, '')
                                                    AND ((sheet.eor_employee_id = sickRule.eoremployeeid
                                                          AND sheet.client_id = sickRule.clientid
                                                          AND sickRule.client_employee_sick_time_accrual_id IS NOT NULL) -- Client emp sick rule
                                                          OR (sheet.client_id = sickRule.clientid
                                                              AND sickRule.client_sick_time_rule_id IS NOT NULL) -- Client sick rule
                                                          OR (sickRule.eoremployeeid IS NULL
                                                              AND sickRule.clientid IS NULL))-- Standard sick rule
      JOIN       CapsPay.Cl_Client cl ON cl.client_id = cpl.client_id
                                         AND cl.is_deleted = 0
      WHERE      pt.is_sicktime_accrual = 1
                 AND cl.is_sick_time_accrual = 1
                 AND tch.timecard_type_id != 5
                 AND YEAR(tcg.work_start_date) = (SELECT CASE
                                                           WHEN iteration = 1
                                                                AND prev_data = 1 THEN
>>>>>>> 5a82e4faf2... re #3714 Changes for Client Employee sick time
                                                             preyear
<<<<<<< HEAD
                                                         ELSE curyear
                                                    END
                                             FROM   #tmpyear
                                         );

		;WITH lwdcheck
		AS(SELECT   sw.Client_Id ,
                    sw.Eor_Employee_Id ,
                    sr.Rule_Id ,
                    MAX(sw.Last_Worked_Date) AS Last_Worked_Date
        FROM     CapsPay.Sick_Time_Accrual_Caps_Weekly_Data sw
                    JOIN #tmp_sick_accrual_rule sr ON sr.City = sw.City
                                                            AND sr.State = sw.Work_State
															AND sr.Is_Active=1 AND sr.Is_Deleted=0
                    JOIN #tmp_for_rehiregapcheck rg ON rg.Client_Id = sw.Client_Id
                                                    AND rg.Eor_Employee_Id = sw.Eor_Employee_Id
                                                    AND rg.Rule_Id = sr.Rule_Id
													GROUP BY sw.Client_Id ,
                    sw.Eor_Employee_Id ,
                    sr.Rule_Id )

        UPDATE org
        SET    org.last_worked_date = a.Last_Worked_Date ,
               org.dg = ISNULL(DATEDIFF(DAY, a.Last_Worked_Date, org.first_start_date),1)
        FROM   #tmp_for_rehiregapcheck org
               JOIN (   SELECT   sw.Client_Id ,
                                 sw.Eor_Employee_Id ,
                                 sw.Rule_Id ,
                                 sw.Last_Worked_Date AS Last_Worked_Date
                        FROM     lwdcheck sw
                                 JOIN #tmp_for_rehiregapcheck rg ON rg.Client_Id = sw.Client_Id
                                                                    AND rg.Eor_Employee_Id = sw.Eor_Employee_Id
                                                                    AND rg.Rule_Id = sw.Rule_Id
                        WHERE    sw.Last_Worked_Date != rg.Last_Worked_Date
                                 AND NOT EXISTS (   SELECT 1
                                                    FROM   #tmpyear
                                                    WHERE  iteration = 1
                                                           AND prev_data = 1
                                                )
                    ) AS a ON org.client_id = a.Client_Id
                              AND org.eor_employee_id = a.Eor_Employee_Id
                              AND org.rule_id = a.Rule_Id;


        UPDATE wf
        SET    wf.first_worked_date = fempwd.work_start_date
        FROM   #tmp_weekly_final_data wf
		JOIN #first_work_date_empwd fempwd ON fempwd.client_id=wf.Client_Id AND wf.Eor_Employee_Id=fempwd.Eor_Employee_Id
		AND wf.Work_State=fempwd.Work_State AND wf.city=fempwd.city


		IF OBJECT_ID('tempdb..#tmp_sick_time_accrual_caps_weekly_data') IS NOT NULL
		DROP TABLE #tmp_sick_time_accrual_caps_weekly_data

        SELECT t1.Client_Id ,
               t1.Eor_Employee_Id ,
               t1.Work_State ,
               sickRule.City ,
               t1.worked_hours ,
               t1.sick_time_applied_hours ,
               t1.work_end_date ,
               t1.Eor_Hire_Date ,
               CONVERT(DATE, NULL) AS rehire_date ,
               t1.pay_date ,
               t1.number_of_employees ,
               t1.numberOfWorkDays ,
			   t1.totalNumberOfWorkDays ,
               FORMAT(GETDATE(), 'yyyy-MM-dd') AS last_run_date ,
               0 AS is_processed ,
               t1.first_worked_date ,
               t1.Processed_Week_Number ,
               t1.total_worked_hours ,
               sickRule.Rule_Id
        INTO   #tmp_sick_time_accrual_caps_weekly_data
        FROM   #tmp_weekly_final_data t1
               INNER JOIN #tmp_sick_accrual_rule sickRule ON sickRule.State = t1.Work_State
                                                                     AND (   ISNULL(
                                                                                       sickRule.City ,
                                                                                       ''
                                                                                   ) = ISNULL(
                                                                                                 t1.city ,
                                                                                                 ''
                                                                                             )
                                                                             OR ISNULL(
                                                                                          sickRule.City ,
                                                                                          ''
                                                                                      ) = ''
                                                                         )
                                                                     AND sickRule.Is_Active = 1
                                                                     AND sickRule.Is_Deleted = 0;

		UPDATE sw SET sw.totalNumberOfWorkDays=empd.totalNumberOfWorkDays
		FROM #tmp_sick_time_accrual_caps_weekly_data sw
		JOIN #empdays empd ON sw.Client_Id=empd.Client_Id
		AND sw.Eor_Employee_Id=empd.Eor_Employee_Id AND sw.Work_State=empd.work_state AND sw.City=empd.city
		WHERE  empd.city='' AND sw.Work_State='CA'
		AND sw.totalNumberOfWorkDays!=empd.totalNumberOfWorkDays
		
		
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
                                                                   total_worked_hours,Total_Worked_Days
                                                               )
                    SELECT Client_Id ,
                           Eor_Employee_Id ,
                           Work_State ,
                           City ,
                           worked_hours ,
                           sick_time_applied_hours ,
                           work_end_date ,
                           Eor_Hire_Date ,
                           rehire_date ,
                           pay_date ,
                           number_of_employees ,
                           numberOfWorkDays ,
                           last_run_date ,
                           is_processed ,
                           first_worked_date ,
                           Processed_Week_Number ,
                           total_worked_hours,totalNumberOfWorkDays
                    FROM   #tmp_sick_time_accrual_caps_weekly_data;
    END;

GO
=======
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

      SELECT     tcg.timecard_header_id,
                 tch.batch_id,
                 cpl.client_id,
                 pb.project_id,
                 tcg.union_local_id,
                 sheet.eor_employee_id,
                 tcg.work_start_date,
                 tcg.work_end_date,
                 tcg.schedule_occupation_id,
                 tcg.pay_type_code,
                 tcg.actual_work_hours,
                 CASE
                   WHEN (tcg.work_start_date >= sickRule.effective_date) THEN
                     tcg.sick_time_hours
                   ELSE
                     0
                 END AS worked_hours,
                 tcg.sick_time_hours AS total_worked_hours,
                 COALESCE(tcg.location_id, tch.location_id) AS location_id,
                 COALESCE(map.city, '') AS city,
                 loc.zip,
                 tcg.work_state,
                 sheet.pay_date,
                 tch.timecard_type_id,
                 1 AS is_worked_hours,
                 CASE
                   WHEN (tcg.work_start_date >= sickRule.effective_date) THEN
                     tcg.g_hours
                   ELSE
                     0
                 END AS woe_worked_hours,
                 tcg.g_hours AS woe_total_worked_hours,
                 CASE
                   WHEN (hso.description LIKE '%EXEMPT%'
                         AND hso.description NOT LIKE '%NON EXEMPT%') THEN
                     1
                   ELSE
                     0
                 END AS is_exempt,
                 CASE
                   WHEN pb.batch_type IN ('Adjustment', 'Reissue-Checks') THEN
                     1
                   ELSE
                     0
                 END is_adjustment
      INTO       #zz_hourly_cards_list
      FROM       #tmp_paysheet sheet
      INNER JOIN CapsPay.Tc_Timecard_Header tch WITH ( NOLOCK ) ON sheet.pay_sheet_id = tch.pay_sheet_id
                                                                   AND tch.is_deleted = 0
                                                                   AND tch.is_sick_time_processed = 0
      INNER JOIN CapsPay.Tc_Timecard_Gross tcg WITH ( NOLOCK ) ON tcg.timecard_header_id = tch.timecard_header_id
                                                                  AND tcg.is_deleted = 0
      INNER JOIN CapsPay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                        AND pb.is_deleted = 0
      INNER JOIN CapsPay.Cl_Project cpl ON cpl.project_id = pb.project_id
                                           AND cpl.is_deleted = 0
      INNER JOIN CapsPay.Cl_Project_Location loc WITH ( NOLOCK ) ON loc.project_location_id = COALESCE(tcg.project_location_id, tch.project_location_id)
                                                                    AND loc.is_deleted = 0
      INNER JOIN CapsPay.Pr_Pay_Type pt WITH ( NOLOCK ) ON pt.pay_type_id = tcg.pay_type_id
                                                           AND pt.is_deleted = 0
      INNER JOIN CapsPay.Em_Occupation eo WITH ( NOLOCK ) ON eo.occupation_id = tch.occupation_id
                                                             AND eo.is_deleted = 0
      INNER JOIN CapsPay.Hg_Schedule_Occupation hso WITH ( NOLOCK ) ON hso.schedule_occupation_id = COALESCE(tcg.schedule_occupation_id, eo.schedule_occupation_id)
      LEFT JOIN  CapsPay.Sick_Time_City_Zip_Code_Mapping map WITH ( NOLOCK ) ON map.state = loc.state
                                                                                AND loc.zip BETWEEN map.zip_from AND map.zip_to
                                                                                AND (tcg.work_start_date >= map.effective_date)
      LEFT JOIN  #tmp_sick_accrual_rule sickRule ON sickRule.state = tcg.work_state
                                                    AND sickRule.is_deleted = 0
                                                    AND sickrule.is_active = 1
                                                    AND sickRule.city = COALESCE(map.city, '')
                                                    AND (cpl.client_id = sickRule.clientid
                                                          OR sickRule.clientid = 0)
                                                    AND (sheet.eor_employee_id = sickRule.eoremployeeid
                                                          OR sickRule.eoremployeeid = 0)
      JOIN       CapsPay.Cl_Client cl ON cl.client_id = cpl.client_id
                                         AND cl.is_deleted = 0
      WHERE      pt.is_sicktime_accrual = 1
                 AND cl.is_sick_time_accrual = 1
                 AND tch.timecard_type_id != 5
                 AND YEAR(tcg.work_start_date) = (SELECT CASE
                                                           WHEN iteration = 1
                                                                AND prev_data = 1 THEN
                                                             preyear
                                                           ELSE
                                                             curyear
                                                         END
                                                  FROM   #tmpyear)
                 AND loc.state IN (SELECT DISTINCT
                                          state
                                   FROM   #tmp_sick_accrual_rule
                                   WHERE  cl.is_active = 1
                                          AND cl.is_deleted = 0)
                 AND pt.pay_type NOT IN ('SICK', '91', '432', '328');

      INSERT INTO #zz_hourly_cards_list
      SELECT     tcg.timecard_header_id,
                 tch.batch_id,
                 cpl.client_id,
                 pb.project_id,
                 tcg.union_local_id,
                 sheet.eor_employee_id,
                 tcg.work_start_date,
                 tcg.work_end_date,
                 tcg.schedule_occupation_id,
                 tcg.pay_type_code,
                 tcg.actual_work_hours,
                 CASE
                   WHEN (tcg.work_start_date >= sickRule.effective_date) THEN
                     COALESCE(tcg.sick_time_hours, 0)
                   ELSE
                     0
                 END AS worked_hours,
                 COALESCE(tcg.sick_time_hours, 0) AS total_worked_hours,
                 COALESCE(tcg.location_id, tch.location_id) AS location_id,
                 COALESCE(map.city, '') AS city,
                 loc.zip,
                 tcg.work_state,
                 sheet.pay_date,
                 tch.timecard_type_id,
                 1 AS is_worked_hours,
                 CASE
                   WHEN (tcg.work_start_date >= sickRule.effective_date) THEN
                     tcg.g_hours
                   ELSE
                     0
                 END AS woe_worked_hours,
                 tcg.g_hours AS woe_total_worked_hours,
                 CASE
                   WHEN (hso.description LIKE '%EXEMPT%'
                         AND hso.description NOT LIKE '%NON EXEMPT%') THEN
                     1
                   ELSE
                     0
                 END AS is_exempt,
                 CASE
                   WHEN pb.batch_type IN ('Adjustment', 'Reissue-Checks') THEN
                     1
                   ELSE
                     0
                 END is_adjustment
      FROM       #tmp_paysheet sheet
      INNER JOIN CapsPay.Tc_Timecard_Header tch WITH ( NOLOCK ) ON sheet.pay_sheet_id = tch.pay_sheet_id
                                                                   AND tch.is_deleted = 0
                                                                   AND tch.is_sick_time_processed = 0
      INNER JOIN CapsPay.Tc_Timecard_Gross tcg WITH ( NOLOCK ) ON tcg.timecard_header_id = tch.timecard_header_id
                                                                  AND tcg.is_deleted = 0
                                                                  AND YEAR(tcg.work_start_date) = (SELECT CASE
                                                                                                            WHEN iteration = 1
                                                                                                                 AND prev_data = 1 THEN
                                                                                                              preyear
                                                                                                            ELSE
                                                                                                              curyear
                                                                                                          END
                                                                                                   FROM   #tmpyear)
      INNER JOIN CapsPay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                        AND pb.is_deleted = 0
      INNER JOIN CapsPay.Cl_Project cpl ON cpl.project_id = pb.project_id
                                           AND cpl.is_deleted = 0
      INNER JOIN CapsPay.Cl_Project_Location loc WITH ( NOLOCK ) ON loc.project_location_id = COALESCE(tcg.project_location_id, tch.project_location_id)
                                                                    AND loc.is_deleted = 0
      INNER JOIN CapsPay.Pr_Pay_Type pt WITH ( NOLOCK ) ON pt.pay_type_id = tcg.pay_type_id
                                                           AND pt.is_deleted = 0
      INNER JOIN CapsPay.Em_Occupation eo WITH ( NOLOCK ) ON eo.occupation_id = tch.occupation_id
                                                             AND eo.is_deleted = 0
      INNER JOIN CapsPay.Hg_Schedule_Occupation hso WITH ( NOLOCK ) ON hso.schedule_occupation_id = COALESCE(tcg.schedule_occupation_id, eo.schedule_occupation_id)
                                                                       AND hso.is_deleted = 0
      LEFT JOIN  CapsPay.Sick_Time_City_Zip_Code_Mapping map WITH ( NOLOCK ) ON map.state = loc.state
                                                                                AND loc.zip BETWEEN map.zip_from AND map.zip_to
                                                                                AND (tcg.work_start_date >= map.effective_date)
      INNER JOIN #tmp_sick_accrual_rule sickRule ON sickRule.state = tcg.work_state
                                                    AND sickRule.is_deleted = 0
                                                    AND sickrule.is_active = 1
                                                    AND sickRule.city = COALESCE(map.city, '')
                                                    AND (sheet.client_id = sickRule.clientid
                                                          OR sickRule.clientid = 0)
                                                    AND (sheet.eor_employee_id = sickRule.eoremployeeid
                                                          OR sickRule.eoremployeeid = 0)
      JOIN       CapsPay.Cl_Client cl ON cl.client_id = cpl.client_id
                                         AND cl.is_deleted = 0
      WHERE      tch.timecard_type_id = 5
                 AND pt.is_sicktime_accrual = 1
                 AND cl.is_sick_time_accrual = 1
                 AND YEAR(tcg.work_start_date) = (SELECT CASE
                                                           WHEN iteration = 1
                                                                AND prev_data = 1 THEN
                                                             preyear
                                                           ELSE
                                                             curyear
                                                         END
                                                  FROM   #tmpyear)
                 AND loc.state IN (SELECT DISTINCT
                                          state
                                   FROM   #tmp_sick_accrual_rule
                                   WHERE  cl.is_active = 1
                                          AND cl.is_deleted = 0)
                 AND pt.pay_type NOT IN ('SICK', '91', '432', '328');

      INSERT INTO #zz_hourly_cards_list
      SELECT     tcg.timecard_header_id,
                 tch.batch_id,
                 cpl.client_id,
                 pb.project_id,
                 tcg.union_local_id,
                 sheet.eor_employee_id,
                 tcg.work_start_date,
                 tcg.work_end_date,
                 tcg.schedule_occupation_id,
                 tcg.pay_type_code,
                 tcg.actual_work_hours,
                 CASE
                   WHEN tcg.work_start_date >= sickRule.effective_date THEN
                     tcg.sick_time_hours
                   ELSE
                     0
                 END AS worked_hours,
                 tcg.sick_time_hours AS total_worked_hours,
                 COALESCE(tcg.location_id, tch.location_id) AS location_id,
                 COALESCE(map.city, '') AS city,
                 loc.zip,
                 tcg.work_state,
                 sheet.pay_date,
                 tch.timecard_type_id,
                 0 AS is_worked_hours,
                 CASE
                   WHEN (tcg.work_start_date >= sickRule.effective_date) THEN
                     tcg.g_hours
                   ELSE
                     0
                 END AS woe_worked_hours,
                 tcg.g_hours AS woe_total_worked_hours,
                 CASE
                   WHEN ((hso.description LIKE '%EXEMPT%'
                          AND hso.description NOT LIKE '%NON EXEMPT%')
                          OR sheet.eor_id = 3) THEN
                     1
                   ELSE
                     0
                 END is_exempt,
                 CASE
                   WHEN pb.batch_type IN ('Adjustment', 'Reissue-Checks') THEN
                     1
                   ELSE
                     0
                 END is_adjustment
      FROM       #tmp_paysheet sheet
      INNER JOIN CapsPay.Tc_Timecard_Header tch WITH ( NOLOCK ) ON sheet.pay_sheet_id = tch.pay_sheet_id
                                                                   AND tch.is_deleted = 0
                                                                   AND tch.is_sick_time_processed = 0
      INNER JOIN CapsPay.Tc_Timecard_Gross tcg WITH ( NOLOCK ) ON tcg.timecard_header_id = tch.timecard_header_id
                                                                  AND tcg.is_deleted = 0
      INNER JOIN CapsPay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                        AND pb.is_deleted = 0
      INNER JOIN CapsPay.Cl_Project cpl ON cpl.project_id = pb.project_id
                                           AND cpl.is_deleted = 0
      INNER JOIN CapsPay.Cl_Project_Location loc WITH ( NOLOCK ) ON loc.project_location_id = COALESCE(tcg.project_location_id, tch.project_location_id)
                                                                    AND loc.is_deleted = 0
      INNER JOIN CapsPay.Pr_Pay_Type pt WITH ( NOLOCK ) ON pt.pay_type_id = tcg.pay_type_id
                                                           AND pt.is_deleted = 0
      INNER JOIN CapsPay.Em_Occupation eo WITH ( NOLOCK ) ON eo.occupation_id = tch.occupation_id
                                                             AND eo.is_deleted = 0
      INNER JOIN CapsPay.Hg_Schedule_Occupation hso WITH ( NOLOCK ) ON hso.schedule_occupation_id = COALESCE(tcg.schedule_occupation_id, eo.schedule_occupation_id)
                                                                       AND hso.is_deleted = 0
      LEFT JOIN  CapsPay.Sick_Time_City_Zip_Code_Mapping map WITH ( NOLOCK ) ON map.state = loc.state
                                                                                AND loc.zip BETWEEN map.zip_from AND map.zip_to
                                                                                AND (tcg.work_start_date >= map.effective_date)
      INNER JOIN #tmp_sick_accrual_rule sickRule ON sickRule.state = tcg.work_state
                                                    AND sickRule.is_deleted = 0
                                                    AND sickrule.is_active = 1
                                                    AND sickRule.city = COALESCE(map.city, '')
                                                    AND (sheet.client_id = sickRule.clientid
                                                          OR sickRule.clientid = 0)
                                                    AND (sheet.eor_employee_id = sickRule.eoremployeeid
                                                          OR sickRule.eoremployeeid = 0)
      JOIN       CapsPay.Cl_Client cl ON cl.client_id = cpl.client_id
                                         AND cl.is_deleted = 0
      WHERE      pt.pay_type IN ('SICK', '91', '432', '328', '004')
                 AND cl.is_sick_time_accrual = 1
                 AND YEAR(tcg.work_start_date) = (SELECT CASE
                                                           WHEN iteration = 1
                                                                AND prev_data = 1 THEN
                                                             preyear
                                                           ELSE
                                                             curyear
                                                         END
                                                  FROM   #tmpyear)
                 AND loc.state IN (SELECT DISTINCT
                                          state
                                   FROM   #tmp_sick_accrual_rule
                                   WHERE  cl.is_active = 1
                                          AND cl.is_deleted = 0);

      -- Hard code for warner brothers
      UPDATE #zz_hourly_cards_list
      SET    city = ''
      WHERE  work_state = 'CA'
             AND client_id = 10057;

      IF OBJECT_ID('tempdb..#tmp_final_data') IS NOT NULL
        DROP TABLE #tmp_final_data;

      SELECT t.timecard_header_id,
             t.batch_id,
             t.client_id,
             t.project_id,
             t.union_local_id,
             t.eor_employee_id,
             t.work_start_date,
             t.work_end_date,
             ISNULL(LAG(t.work_end_date)
                      OVER (
                        PARTITION BY t.eor_employee_id
                        ORDER BY t.work_end_date ), t.work_start_date) AS prev_work_end_date,
             DATEDIFF(DAY, ISNULL(LAG(t.work_end_date)
                                    OVER (
                                      PARTITION BY t.eor_employee_id
                                      ORDER BY t.work_end_date ), t.work_start_date), t.work_start_date) AS daysgap,
             ROW_NUMBER()
               OVER (
                 PARTITION BY t.eor_employee_id
                 ORDER BY t.work_end_date ) AS rownum,
             t.schedule_occupation_id,
             t.pay_type_code,
             t.actual_work_hours,
             t.worked_hours,
             t.total_worked_hours,
             t.location_id,
             t.city,
             t.zip,
             t.work_state,
             t.pay_date,
             t.timecard_type_id,
             t.is_worked_hours,
             sa.rehired_days,
             sa.is_carry_on_rehire,
             0 AS is_delete
      INTO   #tmp_final_data
      FROM   #zz_hourly_cards_list t
      JOIN   #tmp_sick_accrual_rule sa ON t.work_state = sa.state
                                          AND sa.city = t.city
                                          AND sa.is_active = 1
                                          AND sa.is_deleted = 0
                                          AND (t.client_id = sa.clientid
                                                OR sa.clientid = 0)
                                          AND (t.eor_employee_id = sa.eoremployeeid
                                                OR sa.eoremployeeid = 0);

      IF OBJECT_ID('tempdb..#empmaxrecord') IS NOT NULL
        DROP TABLE #empmaxrecord;

      SELECT mr.eor_employee_id,
             t.rownum
      INTO   #empmaxrecord
      FROM   #tmp_final_data t
      JOIN   (SELECT eor_employee_id,
                     MAX(rownum) AS maxrownum
              FROM   #tmp_final_data
              GROUP  BY
               eor_employee_id) AS mr ON mr.eor_employee_id = t.eor_employee_id
      WHERE  t.daysgap >= t.rehired_days
             AND t.is_carry_on_rehire = 1
             AND t.rehired_days > 0
             AND t.is_worked_hours = 1;

      UPDATE T
      SET    t.is_delete = 1
      FROM   #tmp_final_data t
             INNER JOIN #empmaxrecord e ON t.eor_employee_id = e.eor_employee_id
      WHERE  T.rownum < e.rownum;

      IF OBJECT_ID('tempdb..#zz_hourly_cards_list_final') IS NOT NULL
        DROP TABLE #zz_hourly_cards_list_final;

      SELECT     t1.client_id,
                 t1.eor_employee_id,
                 MIN(t1.work_start_date) AS work_start_date,
                 MAX(t1.work_end_date) AS work_end_date,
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
                 t1.work_state,
                 t1.city,
                 MAX(t1.pay_date) AS pay_date
      INTO       #zz_hourly_cards_list_final
      FROM       #tmp_final_data t1
      INNER JOIN #tmp_sick_accrual_rule t2 ON COALESCE(t2.city, '') = COALESCE(t1.city, '')
                                              AND t1.work_state = t2.state
                                              AND t2.is_deleted = 0
                                              AND t2.is_active = 1
                                              AND (t1.client_id = t2.clientid
                                                    OR t2.clientid = 0)
                                              AND (t1.eor_employee_id = t2.eoremployeeid
                                                    OR t2.eoremployeeid = 0)
      WHERE      t1.is_delete = 0
      GROUP      BY
        t1.client_id,
        t1.eor_employee_id,
        t1.work_state,
        t1.city;

      IF EXISTS (SELECT 1
                 FROM   #tmp_final_data tcf
                 JOIN   CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tcf.timecard_header_id
                                                                      AND tcha.is_deleted = 0
                 WHERE  ISNULL(tcha.is_negative_adjustment, 0) = 1)
        BEGIN
            UPDATE Zf
            SET    zf.work_end_date = a.work_end_date
            FROM   #zz_hourly_cards_list_final zf
                   JOIN (SELECT     tcf.client_id,
                                    tcf.eor_employee_id,
                                    MAX(tcf.work_end_date) AS Work_End_Date,
                                    tcf.work_state,
                                    tcf.city
                         FROM       #tmp_final_data tcf
                         LEFT JOIN  CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tcf.timecard_header_id
                                                                                  AND tcha.is_deleted = 0
                         INNER JOIN #tmp_sick_accrual_rule t2 ON COALESCE(t2.city, '') = COALESCE(tcf.city, '')
                                                                 AND tcf.work_state = t2.state
                                                                 AND t2.is_deleted = 0
                                                                 AND t2.is_active = 1
                                                                 AND (tcf.client_id = t2.clientid
                                                                       OR t2.clientid = 0)
                                                                 AND (tcf.eor_employee_id = t2.eoremployeeid
                                                                       OR t2.eoremployeeid = 0)
                         WHERE      ISNULL(tcha.is_negative_adjustment, 0) = 0
                         GROUP      BY
                          tcf.client_id,
                          tcf.eor_employee_id,
                          tcf.work_state,
                          tcf.city) AS a ON a.client_id = zf.client_id
                                            AND a.eor_employee_id = zf.eor_employee_id
                                            AND a.work_state = zf.work_state
                                            AND ISNULL(a.city, '') = ISNULL(zf.city, '');
        END;

      SET @V_Week_number = (SELECT DATEPART(wk, (SELECT MIN(pay_date)
                                                 FROM   #zz_hourly_cards_list_final)));

      SELECT MIN(wdata.first_worked_date) AS work_start_date,
             wdata.eor_employee_id,
             wdata.client_id,
             wdata.work_state,
             wdata.city
      INTO   #tmp_prev_work_start_date
      FROM   CapsPay.Sick_Time_Accrual_Caps_Weekly_Data wdata
      JOIN   #zz_hourly_cards_list_final fdata ON wdata.eor_employee_id = fdata.eor_employee_id
                                                  AND wdata.client_id = fdata.client_id
                                                  AND wdata.work_state = fdata.work_state
                                                  AND (wdata.city = fdata.city
                                                        OR wdata.city = '')
                                                  AND wdata.is_deleted = 0
      GROUP  BY
        wdata.eor_employee_id,
        wdata.client_id,
        wdata.work_state,
        wdata.city;

      UPDATE Pws
      SET    pws.work_start_date = fempwd.work_start_date
      FROM   #first_work_date_empwd fempwd
             JOIN #tmp_prev_work_start_date pws ON fempwd.client_id = pws.client_id
                                                   AND fempwd.eor_employee_id = pws.eor_employee_id
                                                   AND fempwd.work_state = pws.work_state
                                                   AND fempwd.city = pws.city
      WHERE  Pws.work_start_date != fempwd.work_start_date

      SELECT client_id,
             eor_employee_id,
             work_state,
             city,
             SUM(a.numberofworkdays) AS numberOfWorkDays,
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
                         numberofworkdays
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
                 t1.client_id,
                 t1.eor_employee_id,
                 t1.work_state,
                 t1.city,
                 t1.worked_hours,
                 t1.sick_time_applied_hours,
                 t1.work_end_date,
                 ee.eor_hire_date,
                 t1.pay_date,
                 t2.number_of_employees,
                 COALESCE(t3.numberofworkdays, 0) AS numberOfWorkDays,
                 COALESCE(t3.totalnumberofworkdays, 0) AS totalNumberOfWorkDays,
                 ISNULL(IIF(t1.work_start_date < prev.work_start_date, t1.work_start_date, prev.work_start_date), t1.work_start_date) AS first_worked_date,
                 @V_Week_number AS Processed_Week_Number,
                 t1.total_worked_hours,
                 CONVERT(DATE, NULL) AS Rehired_Date
      INTO       #tmp_weekly_final_data
      FROM       #zz_hourly_cards_list_final t1
      INNER JOIN CapsPay.Eo_Eor_Employee ee WITH ( NOLOCK ) ON ee.eor_employee_id = t1.eor_employee_id
      INNER JOIN (SELECT     ig.client_id AS client_id,
                             COUNT(DISTINCT sheet.eor_employee_id) number_of_employees
                  FROM       CapsPay.Ps_Pay_Sheet sheet
                  INNER JOIN CapsPay.Pr_Invoice_Group ig WITH ( NOLOCK ) ON ig.invoice_group_id = sheet.invoice_group_id
                  WHERE      sheet.is_deleted = 0
                             AND ig.is_deleted = 0
                             AND sheet.pay_date >= '2014-01-01'
                  GROUP      BY
                   ig.client_id) t2 ON t2.client_id = t1.client_id
      LEFT JOIN  #tmp_prev_work_start_date AS prev ON prev.eor_employee_id = t1.eor_employee_id
                                                      AND prev.client_id = t1.client_id
                                                      AND prev.work_state = t1.work_state
                                                      AND prev.city = t1.city
      LEFT JOIN  #empdays t3 ON t3.client_id = t1.client_id
                                AND t3.eor_employee_id = t1.eor_employee_id
                                AND t1.work_state = t3.work_state
                                AND ISNULL(t1.city, '') = ISNULL(t3.city, '')
      WHERE      ee.is_deleted = 0;

      UPDATE Rg
      SET    rg.first_start_date = zf.work_start_date,
             rg.dg = ISNULL(DATEDIFF(DAY, Rg.last_worked_date, zf.work_start_date), 1)
      FROM   #tmp_for_rehiregapcheck rg
             JOIN #zz_hourly_cards_list_final zf ON zf.client_id = rg.client_id
                                                    AND zf.eor_employee_id = rg.eor_employee_id
             JOIN #tmp_sick_accrual_rule sr ON sr.state = zf.work_state
                                               AND sr.city = zf.city
                                               AND sr.rule_id = rg.rule_id
                                               AND sr.is_deleted = 0
                                               AND sr.is_active = 1
                                               AND (zf.client_id = sr.clientid
                                                     OR sr.clientid = 0)
                                               AND (zf.eor_employee_id = sr.eoremployeeid
                                                     OR sr.eoremployeeid = 0)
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
           AS (SELECT sw.client_id,
                      sw.eor_employee_id,
                      sr.rule_id,
                      MAX(sw.last_worked_date) AS Last_Worked_Date
               FROM   CapsPay.Sick_Time_Accrual_Caps_Weekly_Data sw
               JOIN   #tmp_sick_accrual_rule sr ON sr.city = sw.city
                                                   AND sr.state = sw.work_state
                                                   AND sr.is_active = 1
                                                   AND sr.is_deleted = 0
                                                   AND (sw.client_id = sr.clientid
                                                         OR sr.clientid = 0)
                                                   AND (sw.eor_employee_id = sr.eoremployeeid
                                                         OR sr.eoremployeeid = 0)
               JOIN   #tmp_for_rehiregapcheck rg ON rg.client_id = sw.client_id
                                                    AND rg.eor_employee_id = sw.eor_employee_id
                                                    AND rg.rule_id = sr.rule_id
               GROUP  BY
                sw.client_id,
                sw.eor_employee_id,
                sr.rule_id)
      UPDATE Org
      SET    org.last_worked_date = a.last_worked_date,
             org.dg = ISNULL(DATEDIFF(DAY, a.last_worked_date, Org.first_start_date), 1)
      FROM   #tmp_for_rehiregapcheck org
             JOIN (SELECT sw.client_id,
                          sw.eor_employee_id,
                          sw.rule_id,
                          sw.last_worked_date AS Last_Worked_Date
                   FROM   lwdcheck sw
                   JOIN   #tmp_for_rehiregapcheck rg ON rg.client_id = sw.client_id
                                                        AND rg.eor_employee_id = sw.eor_employee_id
                                                        AND rg.rule_id = sw.rule_id
                   WHERE  sw.last_worked_date != rg.last_worked_date
                          AND NOT EXISTS (SELECT 1
                                          FROM   #tmpyear
                                          WHERE  iteration = 1
                                                 AND prev_data = 1)) AS a ON org.client_id = a.client_id
                                                                             AND org.eor_employee_id = a.eor_employee_id
                                                                             AND org.rule_id = a.rule_id;

      UPDATE Wf
      SET    wf.first_worked_date = fempwd.work_start_date
      FROM   #tmp_weekly_final_data wf
             JOIN #first_work_date_empwd fempwd ON fempwd.client_id = wf.client_id
                                                   AND wf.eor_employee_id = fempwd.eor_employee_id
                                                   AND wf.work_state = fempwd.work_state
                                                   AND wf.city = fempwd.city

      IF OBJECT_ID('tempdb..#tmp_sick_time_accrual_caps_weekly_data') IS NOT NULL
        DROP TABLE #tmp_sick_time_accrual_caps_weekly_data

<<<<<<< HEAD
      SELECT     t1.client_id,
                 t1.eor_employee_id,
                 t1.work_state,
                 sickRule.city,
                 t1.worked_hours,
                 t1.sick_time_applied_hours,
                 t1.work_end_date,
                 t1.eor_hire_date,
                 CONVERT(DATE, NULL) AS rehire_date,
                 t1.pay_date,
                 t1.number_of_employees,
                 t1.numberofworkdays,
                 t1.totalnumberofworkdays,
                 FORMAT(GETDATE(), 'yyyy-MM-dd') AS last_run_date,
                 0 AS is_processed,
                 t1.first_worked_date,
                 t1.processed_week_number,
                 t1.total_worked_hours,
                 sickRule.rule_id
      INTO       #tmp_sick_time_accrual_caps_weekly_data
      FROM       #tmp_weekly_final_data t1
      INNER JOIN #tmp_sick_accrual_rule sickRule ON sickRule.state = t1.work_state
                                                    AND (ISNULL(sickRule.city, '') = ISNULL(t1.city, '')
                                                          OR ISNULL(sickRule.city, '') = '')
                                                    AND sickRule.is_active = 1
                                                    AND sickRule.is_deleted = 0
                                                    AND (t1.client_id = sickRule.clientid
                                                          OR sickRule.clientid = 0)
                                                    AND (t1.eor_employee_id = sickRule.eoremployeeid
                                                          OR sickRule.eoremployeeid = 0);
||||||| parent of 92c9a47a30... re #3714 Fixed Issues
CREATE PROCEDURE [CapsPay].[usp_get_sick_time_data_for_weekly_processing] @P_Invoice_Group_Ids VARCHAR(MAX),
                                                                          @P_Rerun_Start_Date  VARCHAR(100),
                                                                          @P_Rerun_End_Date    VARCHAR(100)
AS
    SET NOCOUNT ON;
=======
CREATE PROCEDURE [CapsPay].[usp_get_sick_time_data_for_weekly_processing] @P_Invoice_Group_Ids VARCHAR(MAX),
                                                                         @P_Rerun_Start_Date  VARCHAR(100),
                                                                         @P_Rerun_End_Date    VARCHAR(100)
AS
    SET NOCOUNT ON;
>>>>>>> 92c9a47a30... re #3714 Fixed Issues

      UPDATE Sw
      SET    sw.totalnumberofworkdays = empd.totalnumberofworkdays
      FROM   #tmp_sick_time_accrual_caps_weekly_data sw
             JOIN #empdays empd ON sw.client_id = empd.client_id
                                   AND sw.eor_employee_id = empd.eor_employee_id
                                   AND sw.work_state = empd.work_state
                                   AND sw.city = empd.city
      WHERE  empd.city = ''
             AND Sw.work_state = 'CA'
             AND Sw.totalnumberofworkdays != empd.totalnumberofworkdays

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
>>>>>>> f751487e55... 3714 updated changes
||||||| parent of 5a82e4faf2... re #3714 Changes for Client Employee sick time
                                                         ELSE curyear
                                                    END
                                             FROM   #tmpyear
                                         );

		;WITH lwdcheck
		AS(SELECT   sw.Client_Id ,
                    sw.Eor_Employee_Id ,
                    sr.Rule_Id ,
                    MAX(sw.Last_Worked_Date) AS Last_Worked_Date
        FROM     CapsPay.Sick_Time_Accrual_Caps_Weekly_Data sw
                    JOIN #tmp_sick_accrual_rule sr ON sr.City = sw.City
                                                            AND sr.State = sw.Work_State
															AND sr.Is_Active=1 AND sr.Is_Deleted=0
                    JOIN #tmp_for_rehiregapcheck rg ON rg.Client_Id = sw.Client_Id
                                                    AND rg.Eor_Employee_Id = sw.Eor_Employee_Id
                                                    AND rg.Rule_Id = sr.Rule_Id
													GROUP BY sw.Client_Id ,
                    sw.Eor_Employee_Id ,
                    sr.Rule_Id )

        UPDATE org
        SET    org.last_worked_date = a.Last_Worked_Date ,
               org.dg = ISNULL(DATEDIFF(DAY, a.Last_Worked_Date, org.first_start_date),1)
        FROM   #tmp_for_rehiregapcheck org
               JOIN (   SELECT   sw.Client_Id ,
                                 sw.Eor_Employee_Id ,
                                 sw.Rule_Id ,
                                 sw.Last_Worked_Date AS Last_Worked_Date
                        FROM     lwdcheck sw
                                 JOIN #tmp_for_rehiregapcheck rg ON rg.Client_Id = sw.Client_Id
                                                                    AND rg.Eor_Employee_Id = sw.Eor_Employee_Id
                                                                    AND rg.Rule_Id = sw.Rule_Id
                        WHERE    sw.Last_Worked_Date != rg.Last_Worked_Date
                                 AND NOT EXISTS (   SELECT 1
                                                    FROM   #tmpyear
                                                    WHERE  iteration = 1
                                                           AND prev_data = 1
                                                )
                    ) AS a ON org.client_id = a.Client_Id
                              AND org.eor_employee_id = a.Eor_Employee_Id
                              AND org.rule_id = a.Rule_Id;


        UPDATE wf
        SET    wf.first_worked_date = fempwd.work_start_date
        FROM   #tmp_weekly_final_data wf
		JOIN #first_work_date_empwd fempwd ON fempwd.client_id=wf.Client_Id AND wf.Eor_Employee_Id=fempwd.Eor_Employee_Id
		AND wf.Work_State=fempwd.Work_State AND wf.city=fempwd.city


		IF OBJECT_ID('tempdb..#tmp_sick_time_accrual_caps_weekly_data') IS NOT NULL
		DROP TABLE #tmp_sick_time_accrual_caps_weekly_data

        SELECT t1.Client_Id ,
               t1.Eor_Employee_Id ,
               t1.Work_State ,
               sickRule.City ,
               t1.worked_hours ,
               t1.sick_time_applied_hours ,
               t1.work_end_date ,
               t1.Eor_Hire_Date ,
               CONVERT(DATE, NULL) AS rehire_date ,
               t1.pay_date ,
               t1.number_of_employees ,
               t1.numberOfWorkDays ,
			   t1.totalNumberOfWorkDays ,
               FORMAT(GETDATE(), 'yyyy-MM-dd') AS last_run_date ,
               0 AS is_processed ,
               t1.first_worked_date ,
               t1.Processed_Week_Number ,
               t1.total_worked_hours ,
               sickRule.Rule_Id
        INTO   #tmp_sick_time_accrual_caps_weekly_data
        FROM   #tmp_weekly_final_data t1
               INNER JOIN #tmp_sick_accrual_rule sickRule ON sickRule.State = t1.Work_State
                                                                     AND (   ISNULL(
                                                                                       sickRule.City ,
                                                                                       ''
                                                                                   ) = ISNULL(
                                                                                                 t1.city ,
                                                                                                 ''
                                                                                             )
                                                                             OR ISNULL(
                                                                                          sickRule.City ,
                                                                                          ''
                                                                                      ) = ''
                                                                         )
                                                                     AND sickRule.Is_Active = 1
                                                                     AND sickRule.Is_Deleted = 0;

		UPDATE sw SET sw.totalNumberOfWorkDays=empd.totalNumberOfWorkDays
		FROM #tmp_sick_time_accrual_caps_weekly_data sw
		JOIN #empdays empd ON sw.Client_Id=empd.Client_Id
		AND sw.Eor_Employee_Id=empd.Eor_Employee_Id AND sw.Work_State=empd.work_state AND sw.City=empd.city
		WHERE  empd.city='' AND sw.Work_State='CA'
		AND sw.totalNumberOfWorkDays!=empd.totalNumberOfWorkDays
		
		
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
                                                                   total_worked_hours,Total_Worked_Days
                                                               )
                    SELECT Client_Id ,
                           Eor_Employee_Id ,
                           Work_State ,
                           City ,
                           worked_hours ,
                           sick_time_applied_hours ,
                           work_end_date ,
                           Eor_Hire_Date ,
                           rehire_date ,
                           pay_date ,
                           number_of_employees ,
                           numberOfWorkDays ,
                           last_run_date ,
                           is_processed ,
                           first_worked_date ,
                           Processed_Week_Number ,
                           total_worked_hours,totalNumberOfWorkDays
                    FROM   #tmp_sick_time_accrual_caps_weekly_data;
    END;

<<<<<<< HEAD
=======
||||||| parent of dc2bf5409c... 3714 sick sp changes rule id mapping
      SELECT     tcg.timecard_header_id,
                 tch.batch_id,
                 cpl.client_id,
                 pb.project_id,
                 tcg.union_local_id,
                 sheet.eor_employee_id,
                 tcg.work_start_date,
                 tcg.work_end_date,
                 tcg.schedule_occupation_id,
                 tcg.pay_type_code,
                 tcg.actual_work_hours,
                 CASE
                   WHEN (tcg.work_start_date >= sickRule.effective_date) THEN
                     tcg.sick_time_hours
                   ELSE
                     0
                 END AS worked_hours,
                 tcg.sick_time_hours AS total_worked_hours,
                 COALESCE(tcg.location_id, tch.location_id) AS location_id,
                 COALESCE(map.city, '') AS city,
                 loc.zip,
                 tcg.work_state,
                 sheet.pay_date,
                 tch.timecard_type_id,
                 1 AS is_worked_hours,
                 CASE
                   WHEN (tcg.work_start_date >= sickRule.effective_date) THEN
                     tcg.g_hours
                   ELSE
                     0
                 END AS woe_worked_hours,
                 tcg.g_hours AS woe_total_worked_hours,
                 CASE
                   WHEN (hso.description LIKE '%EXEMPT%'
                         AND hso.description NOT LIKE '%NON EXEMPT%') THEN
                     1
                   ELSE
                     0
                 END AS is_exempt,
                 CASE
                   WHEN pb.batch_type IN ('Adjustment', 'Reissue-Checks') THEN
                     1
                   ELSE
                     0
                 END is_adjustment,
				 NULL AS Rule_Id,
				 NULL AS client_sick_time_rule_id,
				 NULL AS client_employee_sick_time_accrual_id
      INTO       #zz_hourly_cards_list
      FROM       #tmp_paysheet sheet
      INNER JOIN CapsPay.Tc_Timecard_Header tch WITH ( NOLOCK ) ON sheet.pay_sheet_id = tch.pay_sheet_id
                                                                   AND tch.is_deleted = 0
                                                                   AND tch.is_sick_time_processed = 0
      INNER JOIN CapsPay.Tc_Timecard_Gross tcg WITH ( NOLOCK ) ON tcg.timecard_header_id = tch.timecard_header_id
                                                                  AND tcg.is_deleted = 0
      INNER JOIN CapsPay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                        AND pb.is_deleted = 0
      INNER JOIN CapsPay.Cl_Project cpl ON cpl.project_id = pb.project_id
                                           AND cpl.is_deleted = 0
      INNER JOIN CapsPay.Cl_Project_Location loc WITH ( NOLOCK ) ON loc.project_location_id = COALESCE(tcg.project_location_id, tch.project_location_id)
                                                                    AND loc.is_deleted = 0
      INNER JOIN CapsPay.Pr_Pay_Type pt WITH ( NOLOCK ) ON pt.pay_type_id = tcg.pay_type_id
                                                           AND pt.is_deleted = 0
      INNER JOIN CapsPay.Em_Occupation eo WITH ( NOLOCK ) ON eo.occupation_id = tch.occupation_id
                                                             AND eo.is_deleted = 0
      INNER JOIN CapsPay.Hg_Schedule_Occupation hso WITH ( NOLOCK ) ON hso.schedule_occupation_id = COALESCE(tcg.schedule_occupation_id, eo.schedule_occupation_id)
      LEFT JOIN  CapsPay.Sick_Time_City_Zip_Code_Mapping map WITH ( NOLOCK ) ON map.state = loc.state
                                                                                AND loc.zip BETWEEN map.zip_from AND map.zip_to
                                                                                AND (tcg.work_start_date >= map.effective_date)
      LEFT JOIN  #tmp_sick_accrual_rule sickRule ON sickRule.state = tcg.work_state
                                                    AND sickRule.is_deleted = 0
                                                    AND sickrule.is_active = 1
                                                    AND sickRule.city = COALESCE(map.city, '')
                                                    AND ((sheet.eor_employee_id = sickRule.eoremployeeid
                                                          AND sheet.client_id = sickRule.clientid
                                                          AND sickRule.client_employee_sick_time_accrual_id IS NOT NULL) -- Client emp sick rule
                                                          OR (sheet.client_id = sickRule.clientid
                                                              AND sickRule.client_sick_time_rule_id IS NOT NULL) -- Client sick rule
                                                          OR (sickRule.eoremployeeid IS NULL
                                                              AND sickRule.clientid IS NULL))-- Standard sick rule
      JOIN       CapsPay.Cl_Client cl ON cl.client_id = cpl.client_id
                                         AND cl.is_deleted = 0
      WHERE      pt.is_sicktime_accrual = 1
                 AND cl.is_sick_time_accrual = 1
                 AND tch.timecard_type_id != 5
                 AND YEAR(tcg.work_start_date) = (SELECT CASE
                                                           WHEN iteration = 1
                                                                AND prev_data = 1 THEN
                                                             preyear
=======
      SELECT     tcg.timecard_header_id,
                 tch.batch_id,
                 cpl.client_id,
                 pb.project_id,
                 tcg.union_local_id,
                 sheet.eor_employee_id,
                 tcg.work_start_date,
                 tcg.work_end_date,
                 tcg.schedule_occupation_id,
                 tcg.pay_type_code,
                 tcg.actual_work_hours,
				 CASE WHEN EXISTS(SELECT 1
				 FROM #tmp_sick_accrual_rule sickRule 
				 WHERE sickRule.state = tcg.work_state
					AND sickRule.is_deleted = 0
					AND sickrule.is_active = 1
					AND sickRule.city = COALESCE(map.city, '')
					AND ((sheet.eor_employee_id = sickRule.eoremployeeid
							AND sheet.client_id = sickRule.clientid
							AND sickRule.client_employee_sick_time_accrual_id IS NOT NULL) -- Client emp sick rule
							OR (sheet.client_id = sickRule.clientid
								AND sickRule.client_sick_time_rule_id IS NOT NULL) -- Client sick rule
							OR (sickRule.eoremployeeid IS NULL
								AND sickRule.clientid IS NULL))
								AND tcg.work_start_date >= sickRule.effective_date) THEN tcg.Sick_Time_Hours ELSE 0 END AS worked_hours,
                 --CASE
                 --  WHEN (tcg.work_start_date >= sickRule.effective_date) THEN
                 --    tcg.sick_time_hours
                 --  ELSE
                 --    0
                 --END AS worked_hours,
                 tcg.sick_time_hours AS total_worked_hours,
                 COALESCE(tcg.location_id, tch.location_id) AS location_id,
                 COALESCE(map.city, '') AS city,
                 loc.zip,
                 tcg.work_state,
                 sheet.pay_date,
                 tch.timecard_type_id,
                 1 AS is_worked_hours,
                 0 AS woe_worked_hours,
                 0 AS woe_total_worked_hours,
                 CASE
                   WHEN (hso.description LIKE '%EXEMPT%'
                         AND hso.description NOT LIKE '%NON EXEMPT%') THEN
                     1
                   ELSE
                     0
                 END AS is_exempt,
                 CASE
                   WHEN pb.batch_type IN ('Adjustment', 'Reissue-Checks') THEN
                     1
                   ELSE
                     0
                 END is_adjustment,
				 NULL AS Rule_Id,
				 NULL AS client_sick_time_rule_id,
				 NULL AS client_employee_sick_time_accrual_id
      INTO       #zz_hourly_cards_list
      FROM       #tmp_paysheet sheet
      INNER JOIN CapsPay.Tc_Timecard_Header tch WITH ( NOLOCK ) ON sheet.pay_sheet_id = tch.pay_sheet_id
                                                                   AND tch.is_deleted = 0
                                                                   AND tch.is_sick_time_processed = 0
      INNER JOIN CapsPay.Tc_Timecard_Gross tcg WITH ( NOLOCK ) ON tcg.timecard_header_id = tch.timecard_header_id
                                                                  AND tcg.is_deleted = 0
      INNER JOIN CapsPay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                        AND pb.is_deleted = 0
      INNER JOIN CapsPay.Cl_Project cpl ON cpl.project_id = pb.project_id
                                           AND cpl.is_deleted = 0
      INNER JOIN CapsPay.Cl_Project_Location loc WITH ( NOLOCK ) ON loc.project_location_id = COALESCE(tcg.project_location_id, tch.project_location_id)
                                                                    AND loc.is_deleted = 0
      INNER JOIN CapsPay.Pr_Pay_Type pt WITH ( NOLOCK ) ON pt.pay_type_id = tcg.pay_type_id
                                                           AND pt.is_deleted = 0
      INNER JOIN CapsPay.Em_Occupation eo WITH ( NOLOCK ) ON eo.occupation_id = tch.occupation_id
                                                             AND eo.is_deleted = 0
      INNER JOIN CapsPay.Hg_Schedule_Occupation hso WITH ( NOLOCK ) ON hso.schedule_occupation_id = COALESCE(tcg.schedule_occupation_id, eo.schedule_occupation_id)
      LEFT JOIN  CapsPay.Sick_Time_City_Zip_Code_Mapping map WITH ( NOLOCK ) ON map.state = loc.state
                                                                                AND loc.zip BETWEEN map.zip_from AND map.zip_to
                                                                                AND (tcg.work_start_date >= map.effective_date)
      --LEFT JOIN  #tmp_sick_accrual_rule sickRule ON sickRule.state = tcg.work_state
      --                                              AND sickRule.is_deleted = 0
      --                                              AND sickrule.is_active = 1
      --                                              AND sickRule.city = COALESCE(map.city, '')
      --                                              AND ((sheet.eor_employee_id = sickRule.eoremployeeid
      --                                                    AND sheet.client_id = sickRule.clientid
      --                                                    AND sickRule.client_employee_sick_time_accrual_id IS NOT NULL) -- Client emp sick rule
      --                                                    OR (sheet.client_id = sickRule.clientid
      --                                                        AND sickRule.client_sick_time_rule_id IS NOT NULL) -- Client sick rule
      --                                                    OR (sickRule.eoremployeeid IS NULL
      --                                                        AND sickRule.clientid IS NULL))-- Standard sick rule
      JOIN       CapsPay.Cl_Client cl ON cl.client_id = cpl.client_id
                                         AND cl.is_deleted = 0
      WHERE      pt.is_sicktime_accrual = 1
                 AND cl.is_sick_time_accrual = 1
                 AND tch.timecard_type_id != 5
                 AND YEAR(tcg.work_start_date) = (SELECT CASE
                                                           WHEN iteration = 1
                                                                AND prev_data = 1 THEN
                                                             preyear
>>>>>>> dc2bf5409c... 3714 sick sp changes rule id mapping
                                                           ELSE
                                                             curyear
                                                         END
                                                  FROM   #tmpyear)
                 AND loc.state IN (SELECT DISTINCT
                                          state
                                   FROM   #tmp_sick_accrual_rule
                                   WHERE  is_active = 1
                                          AND is_deleted = 0)
                 AND pt.pay_type NOT IN ('SICK', '91', '432', '328');

      INSERT INTO #zz_hourly_cards_list
      SELECT     tcg.timecard_header_id,
                 tch.batch_id,
                 cpl.client_id,
                 pb.project_id,
                 tcg.union_local_id,
                 sheet.eor_employee_id,
                 tcg.work_start_date,
                 tcg.work_end_date,
                 tcg.schedule_occupation_id,
                 tcg.pay_type_code,
                 tcg.actual_work_hours,
				 CASE WHEN EXISTS(SELECT 1
				 FROM #tmp_sick_accrual_rule sickRule 
				 WHERE sickRule.state = tcg.work_state
					AND sickRule.is_deleted = 0
					AND sickrule.is_active = 1
					AND sickRule.city = COALESCE(map.city, '')
					AND ((sheet.eor_employee_id = sickRule.eoremployeeid
							AND sheet.client_id = sickRule.clientid
							AND sickRule.client_employee_sick_time_accrual_id IS NOT NULL) -- Client emp sick rule
							OR (sheet.client_id = sickRule.clientid
								AND sickRule.client_sick_time_rule_id IS NOT NULL) -- Client sick rule
							OR (sickRule.eoremployeeid IS NULL
								AND sickRule.clientid IS NULL))
								AND tcg.work_start_date >= sickRule.effective_date) THEN tcg.Sick_Time_Hours ELSE 0 END AS worked_hours,
                 --CASE
                 --  WHEN (tcg.work_start_date >= sickRule.effective_date) THEN
                 --    COALESCE(tcg.sick_time_hours, 0)
                 --  ELSE
                 --    0
                 --END AS worked_hours,
                 COALESCE(tcg.sick_time_hours, 0) AS total_worked_hours,
                 COALESCE(tcg.location_id, tch.location_id) AS location_id,
                 COALESCE(map.city, '') AS city,
                 loc.zip,
                 tcg.work_state,
                 sheet.pay_date,
                 tch.timecard_type_id,
                 1 AS is_worked_hours,
                 0 AS woe_worked_hours,
                 0 AS woe_total_worked_hours,
                 CASE
                   WHEN (hso.description LIKE '%EXEMPT%'
                         AND hso.description NOT LIKE '%NON EXEMPT%') THEN
                     1
                   ELSE
                     0
                 END AS is_exempt,
                 CASE
                   WHEN pb.batch_type IN ('Adjustment', 'Reissue-Checks') THEN
                     1
                   ELSE
                     0
                 END is_adjustment
      FROM       #tmp_paysheet sheet
      INNER JOIN CapsPay.Tc_Timecard_Header tch WITH ( NOLOCK ) ON sheet.pay_sheet_id = tch.pay_sheet_id
                                                                   AND tch.is_deleted = 0
                                                                   AND tch.is_sick_time_processed = 0
      INNER JOIN CapsPay.Tc_Timecard_Gross tcg WITH ( NOLOCK ) ON tcg.timecard_header_id = tch.timecard_header_id
                                                                  AND tcg.is_deleted = 0
                                                                  AND YEAR(tcg.work_start_date) = (SELECT CASE
                                                                                                            WHEN iteration = 1
                                                                                                                 AND prev_data = 1 THEN
                                                                                                              preyear
                                                                                                            ELSE
                                                                                                              curyear
                                                                                                          END
                                                                                                   FROM   #tmpyear)
      INNER JOIN CapsPay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                        AND pb.is_deleted = 0
      INNER JOIN CapsPay.Cl_Project cpl ON cpl.project_id = pb.project_id
                                           AND cpl.is_deleted = 0
      INNER JOIN CapsPay.Cl_Project_Location loc WITH ( NOLOCK ) ON loc.project_location_id = COALESCE(tcg.project_location_id, tch.project_location_id)
                                                                    AND loc.is_deleted = 0
      INNER JOIN CapsPay.Pr_Pay_Type pt WITH ( NOLOCK ) ON pt.pay_type_id = tcg.pay_type_id
                                                           AND pt.is_deleted = 0
      INNER JOIN CapsPay.Em_Occupation eo WITH ( NOLOCK ) ON eo.occupation_id = tch.occupation_id
                                                             AND eo.is_deleted = 0
      INNER JOIN CapsPay.Hg_Schedule_Occupation hso WITH ( NOLOCK ) ON hso.schedule_occupation_id = COALESCE(tcg.schedule_occupation_id, eo.schedule_occupation_id)
                                                                       AND hso.is_deleted = 0
      LEFT JOIN  CapsPay.Sick_Time_City_Zip_Code_Mapping map WITH ( NOLOCK ) ON map.state = loc.state
                                                                                AND loc.zip BETWEEN map.zip_from AND map.zip_to
                                                                                AND (tcg.work_start_date >= map.effective_date)
      --INNER JOIN #tmp_sick_accrual_rule sickRule ON sickRule.state = tcg.work_state
      --                                              AND sickRule.is_deleted = 0
      --                                              AND sickrule.is_active = 1
      --                                              AND sickRule.city = COALESCE(map.city, '')
      --                                              AND ((sheet.eor_employee_id = sickRule.eoremployeeid
      --                                                    AND sheet.client_id = sickRule.clientid
      --                                                    AND sickRule.client_employee_sick_time_accrual_id IS NOT NULL) -- Client emp sick rule
      --                                                    OR (sheet.client_id = sickRule.clientid
      --                                                        AND sickRule.client_sick_time_rule_id IS NOT NULL) -- Client sick rule
      --                                                    OR (sickRule.eoremployeeid IS NULL
      --                                                        AND sickRule.clientid IS NULL))-- Standard sick rule
      JOIN       CapsPay.Cl_Client cl ON cl.client_id = cpl.client_id
                                         AND cl.is_deleted = 0
      WHERE      tch.timecard_type_id = 5
                 AND pt.is_sicktime_accrual = 1
                 AND cl.is_sick_time_accrual = 1
                 AND YEAR(tcg.work_start_date) = (SELECT CASE
                                                           WHEN iteration = 1
                                                                AND prev_data = 1 THEN
                                                             preyear
                                                           ELSE
                                                             curyear
                                                         END
                                                  FROM   #tmpyear)
                 AND loc.state IN (SELECT DISTINCT
                                          state
                                   FROM   #tmp_sick_accrual_rule
                                   WHERE  is_active = 1
                                          AND is_deleted = 0)
                 AND pt.pay_type NOT IN ('SICK', '91', '432', '328');

      INSERT INTO #zz_hourly_cards_list
      SELECT     tcg.timecard_header_id,
                 tch.batch_id,
                 cpl.client_id,
                 pb.project_id,
                 tcg.union_local_id,
                 sheet.eor_employee_id,
                 tcg.work_start_date,
                 tcg.work_end_date,
                 tcg.schedule_occupation_id,
                 tcg.pay_type_code,
                 tcg.actual_work_hours,
				 CASE WHEN EXISTS(SELECT 1
				 FROM #tmp_sick_accrual_rule sickRule 
				 WHERE sickRule.state = tcg.work_state
					AND sickRule.is_deleted = 0
					AND sickrule.is_active = 1
					AND sickRule.city = COALESCE(map.city, '')
					AND ((sheet.eor_employee_id = sickRule.eoremployeeid
							AND sheet.client_id = sickRule.clientid
							AND sickRule.client_employee_sick_time_accrual_id IS NOT NULL) -- Client emp sick rule
							OR (sheet.client_id = sickRule.clientid
								AND sickRule.client_sick_time_rule_id IS NOT NULL) -- Client sick rule
							OR (sickRule.eoremployeeid IS NULL
								AND sickRule.clientid IS NULL))
								AND tcg.work_start_date >= sickRule.effective_date) THEN tcg.Sick_Time_Hours ELSE 0 END AS worked_hours,
                 --CASE
                 --  WHEN tcg.work_start_date >= sickRule.effective_date THEN
                 --    tcg.sick_time_hours
                 --  ELSE
                 --    0
                 --END AS worked_hours,
                 tcg.sick_time_hours AS total_worked_hours,
                 COALESCE(tcg.location_id, tch.location_id) AS location_id,
                 COALESCE(map.city, '') AS city,
                 loc.zip,
                 tcg.work_state,
                 sheet.pay_date,
                 tch.timecard_type_id,
                 0 AS is_worked_hours,
                 0 AS woe_worked_hours,
                 0 AS woe_total_worked_hours,
                 CASE
                   WHEN ((hso.description LIKE '%EXEMPT%'
                          AND hso.description NOT LIKE '%NON EXEMPT%')
                          OR sheet.eor_id = 3) THEN
                     1
                   ELSE
                     0
                 END is_exempt,
                 CASE
                   WHEN pb.batch_type IN ('Adjustment', 'Reissue-Checks') THEN
                     1
                   ELSE
                     0
                 END is_adjustment
      FROM       #tmp_paysheet sheet
      INNER JOIN CapsPay.Tc_Timecard_Header tch WITH ( NOLOCK ) ON sheet.pay_sheet_id = tch.pay_sheet_id
                                                                   AND tch.is_deleted = 0
                                                                   AND tch.is_sick_time_processed = 0
      INNER JOIN CapsPay.Tc_Timecard_Gross tcg WITH ( NOLOCK ) ON tcg.timecard_header_id = tch.timecard_header_id
                                                                  AND tcg.is_deleted = 0
      INNER JOIN CapsPay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                        AND pb.is_deleted = 0
      INNER JOIN CapsPay.Cl_Project cpl ON cpl.project_id = pb.project_id
                                           AND cpl.is_deleted = 0
      INNER JOIN CapsPay.Cl_Project_Location loc WITH ( NOLOCK ) ON loc.project_location_id = COALESCE(tcg.project_location_id, tch.project_location_id)
                                                                    AND loc.is_deleted = 0
      INNER JOIN CapsPay.Pr_Pay_Type pt WITH ( NOLOCK ) ON pt.pay_type_id = tcg.pay_type_id
                                                           AND pt.is_deleted = 0
      INNER JOIN CapsPay.Em_Occupation eo WITH ( NOLOCK ) ON eo.occupation_id = tch.occupation_id
                                                             AND eo.is_deleted = 0
      INNER JOIN CapsPay.Hg_Schedule_Occupation hso WITH ( NOLOCK ) ON hso.schedule_occupation_id = COALESCE(tcg.schedule_occupation_id, eo.schedule_occupation_id)
                                                                       AND hso.is_deleted = 0
      LEFT JOIN  CapsPay.Sick_Time_City_Zip_Code_Mapping map WITH ( NOLOCK ) ON map.state = loc.state
                                                                                AND loc.zip BETWEEN map.zip_from AND map.zip_to
                                                                                AND (tcg.work_start_date >= map.effective_date)
      --INNER JOIN #tmp_sick_accrual_rule sickRule ON sickRule.state = tcg.work_state
      --                                              AND sickRule.is_deleted = 0
      --                                              AND sickrule.is_active = 1
      --                                              AND sickRule.city = COALESCE(map.city, '')
      --                                              AND ((sheet.eor_employee_id = sickRule.eoremployeeid
      --                                                    AND sheet.client_id = sickRule.clientid
      --                                                    AND sickRule.client_employee_sick_time_accrual_id IS NOT NULL) -- Client emp sick rule
      --                                                    OR (sheet.client_id = sickRule.clientid
      --                                                        AND sickRule.client_sick_time_rule_id IS NOT NULL) -- Client sick rule
      --                                                    OR (sickRule.eoremployeeid IS NULL
      --                                                        AND sickRule.clientid IS NULL))-- Standard sick rule
      JOIN       CapsPay.Cl_Client cl ON cl.client_id = cpl.client_id
                                         AND cl.is_deleted = 0
      WHERE      pt.pay_type IN ('SICK', '91', '432', '328', '004')
                 AND cl.is_sick_time_accrual = 1
                 AND YEAR(tcg.work_start_date) = (SELECT CASE
                                                           WHEN iteration = 1
                                                                AND prev_data = 1 THEN
                                                             preyear
                                                           ELSE
                                                             curyear
                                                         END
                                                  FROM   #tmpyear)
                 AND loc.state IN (SELECT DISTINCT
                                          state
                                   FROM   #tmp_sick_accrual_rule
                                   WHERE  is_active = 1
                                          AND is_deleted = 0);

      -- Hard code for warner brothers
      UPDATE #zz_hourly_cards_list
      SET    city = ''
      WHERE  work_state = 'CA'
             AND client_id = 10057;

      IF OBJECT_ID('tempdb..#tmp_final_data') IS NOT NULL
        DROP TABLE #tmp_final_data;

      SELECT DISTINCT
             t.timecard_header_id,
             t.batch_id,
             t.client_id,
             t.project_id,
             t.union_local_id,
             t.eor_employee_id,
             t.work_start_date,
             t.work_end_date,
               ISNULL(
                         LAG(t.Work_End_Date) OVER ( PARTITION BY t.Eor_Employee_Id
                                                   ORDER BY t.Work_End_Date
                                                 ) ,
                         t.Work_Start_Date
                     ) AS prev_work_end_date ,
               DATEDIFF(
                           DAY ,
                           ISNULL(
                                     LAG(t.Work_End_Date) OVER ( PARTITION BY t.Eor_Employee_Id
                                                               ORDER BY t.Work_End_Date
                                                             ) ,
                                     t.Work_Start_Date
                                 ) ,
                           t.Work_Start_Date
                       ) AS daysgap ,
               ROW_NUMBER() OVER ( PARTITION BY t.Eor_Employee_Id
                                   ORDER BY t.Work_End_Date
                                 ) AS rownum ,
             t.schedule_occupation_id,
             t.pay_type_code,
             t.actual_work_hours,
             t.worked_hours,
             t.total_worked_hours,
             t.location_id,
             t.city,
             t.zip,
             t.work_state,
             t.pay_date,
             t.timecard_type_id,
             t.is_worked_hours,
				 ISNULL((SELECT TOP 1 sickRule.rehired_days
				 FROM #tmp_sick_accrual_rule sickRule 
				 WHERE sickRule.state = t.work_state
					AND sickRule.is_deleted = 0
					AND sickrule.is_active = 1
					AND sickRule.city = COALESCE(t.city, '')
					AND ((t.eor_employee_id = sickRule.eoremployeeid
							AND t.client_id = sickRule.clientid
							AND sickRule.client_employee_sick_time_accrual_id IS NOT NULL) -- Client emp sick rule
							OR (t.client_id = sickRule.clientid
								AND sickRule.client_sick_time_rule_id IS NOT NULL) -- Client sick rule
							OR (sickRule.eoremployeeid IS NULL
								AND sickRule.clientid IS NULL))
								AND t.work_start_date >= sickRule.effective_date),0) AS rehired_days,
				 ISNULL((SELECT TOP 1 sickRule.is_carry_on_rehire
				 FROM #tmp_sick_accrual_rule sickRule 
				 WHERE sickRule.state = t.work_state
					AND sickRule.is_deleted = 0
					AND sickrule.is_active = 1
					AND sickRule.city = COALESCE(t.city, '')
					AND ((t.eor_employee_id = sickRule.eoremployeeid
							AND t.client_id = sickRule.clientid
							AND sickRule.client_employee_sick_time_accrual_id IS NOT NULL) -- Client emp sick rule
							OR (t.client_id = sickRule.clientid
								AND sickRule.client_sick_time_rule_id IS NOT NULL) -- Client sick rule
							OR (sickRule.eoremployeeid IS NULL
								AND sickRule.clientid IS NULL))
								AND t.work_start_date >= sickRule.effective_date),0) AS is_carry_on_rehire,
             --sa.rehired_days,
             --sa.is_carry_on_rehire,
             0 AS is_delete,
<<<<<<< HEAD
             rule_id
      INTO   #tmp_final_rows
      FROM   #zz_hourly_cards_list t
      JOIN   #tmp_sick_accrual_rule sa ON t.work_state = sa.state
                                          AND sa.city = t.city
                                          AND sa.is_active = 1
                                          AND sa.is_deleted = 0
                                          AND ((t.eor_employee_id = sa.eoremployeeid
                                                AND t.client_id = sa.clientid
                                                AND sa.client_employee_sick_time_accrual_id IS NOT NULL) -- Client emp sick rule
                                                OR (t.client_id = sa.clientid
                                                    AND sa.client_sick_time_rule_id IS NOT NULL) -- Client sick rule
                                                OR (sa.eoremployeeid IS NULL
                                                    AND sa.clientid IS NULL))-- Standard sick rule;
      SELECT *,
             ISNULL(LAG(t.work_end_date)
                      OVER (
                        PARTITION BY t.eor_employee_id
                        ORDER BY t.work_end_date ), t.work_start_date) AS prev_work_end_date,
             DATEDIFF(DAY, ISNULL(LAG(t.work_end_date)
                                    OVER (
                                      PARTITION BY t.eor_employee_id
                                      ORDER BY t.work_end_date ), t.work_start_date), t.work_start_date) AS daysgap,
             ROW_NUMBER()
               OVER (
                 PARTITION BY t.eor_employee_id
                 ORDER BY t.work_end_date ) AS rownum
||||||| parent of dc2bf5409c... 3714 sick sp changes rule id mapping
			 t.Rule_Id,
			 t.client_sick_time_rule_id,
			 t.client_employee_sick_time_accrual_id
      INTO   #tmp_final_rows
      FROM   #zz_hourly_cards_list t
      JOIN   #tmp_sick_accrual_rule sa ON t.work_state = sa.state
                                          AND sa.city = t.city
                                          AND sa.is_active = 1
                                          AND sa.is_deleted = 0
                                          AND ((t.eor_employee_id = sa.eoremployeeid
                                                AND t.client_id = sa.clientid
                                                AND sa.client_employee_sick_time_accrual_id IS NOT NULL) -- Client emp sick rule
                                                OR (t.client_id = sa.clientid
                                                    AND sa.client_sick_time_rule_id IS NOT NULL) -- Client sick rule
                                                OR (sa.eoremployeeid IS NULL
                                                    AND sa.clientid IS NULL))-- Standard sick rule;


      SELECT *,
             ISNULL(LAG(t.work_end_date)
                      OVER (
                        PARTITION BY t.eor_employee_id
                        ORDER BY t.work_end_date ), t.work_start_date) AS prev_work_end_date,
             DATEDIFF(DAY, ISNULL(LAG(t.work_end_date)
                                    OVER (
                                      PARTITION BY t.eor_employee_id
                                      ORDER BY t.work_end_date ), t.work_start_date), t.work_start_date) AS daysgap,
             ROW_NUMBER()
               OVER (
                 PARTITION BY t.eor_employee_id
                 ORDER BY t.work_end_date ) AS rownum
=======
			 t.Rule_Id,
			 t.client_sick_time_rule_id,
			 t.client_employee_sick_time_accrual_id
>>>>>>> dc2bf5409c... 3714 sick sp changes rule id mapping
      INTO   #tmp_final_data
      FROM   #zz_hourly_cards_list t
      --JOIN   #tmp_sick_accrual_rule sa ON t.work_state = sa.state
      --                                    AND sa.city = t.city
      --                                    AND sa.is_active = 1
      --                                    AND sa.is_deleted = 0
      --                                    AND ((t.eor_employee_id = sa.eoremployeeid
      --                                          AND t.client_id = sa.clientid
      --                                          AND sa.client_employee_sick_time_accrual_id IS NOT NULL) -- Client emp sick rule
      --                                          OR (t.client_id = sa.clientid
      --                                              AND sa.client_sick_time_rule_id IS NOT NULL) -- Client sick rule
      --                                          OR (sa.eoremployeeid IS NULL
      --                                              AND sa.clientid IS NULL))-- Standard sick rule;


      --SELECT *,
      --       ISNULL(LAG(t.work_end_date)
      --                OVER (
      --                  PARTITION BY t.eor_employee_id
      --                  ORDER BY t.work_end_date ), t.work_start_date) AS prev_work_end_date,
      --       DATEDIFF(DAY, ISNULL(LAG(t.work_end_date)
      --                              OVER (
      --                                PARTITION BY t.eor_employee_id
      --                                ORDER BY t.work_end_date ), t.work_start_date), t.work_start_date) AS daysgap,
      --       ROW_NUMBER()
      --         OVER (
      --           PARTITION BY t.eor_employee_id
      --           ORDER BY t.work_end_date ) AS rownum
      --INTO   #tmp_final_data
      --FROM   #tmp_final_rows t;

      IF OBJECT_ID('tempdb..#empmaxrecord') IS NOT NULL
        DROP TABLE #empmaxrecord;

      SELECT mr.eor_employee_id,
             t.rownum
      INTO   #empmaxrecord
      FROM   #tmp_final_data t
      JOIN   (SELECT eor_employee_id,
                     MAX(rownum) AS maxrownum
              FROM   #tmp_final_data
              GROUP  BY
               eor_employee_id) AS mr ON mr.eor_employee_id = t.eor_employee_id
      WHERE  t.daysgap >= t.rehired_days
             AND t.is_carry_on_rehire = 1
             AND t.rehired_days > 0
             AND t.is_worked_hours = 1;

      UPDATE T
      SET    t.is_delete = 1
      FROM   #tmp_final_data t
             INNER JOIN #empmaxrecord e ON t.eor_employee_id = e.eor_employee_id
      WHERE  T.rownum < e.rownum;

      IF OBJECT_ID('tempdb..#zz_hourly_cards_list_final') IS NOT NULL
        DROP TABLE #zz_hourly_cards_list_final;
		
      SELECT     
                 t1.client_id,
                 t1.eor_employee_id,
                 t1.work_start_date AS work_start_date,
                 t1.work_end_date AS work_end_date,
                 CASE
                   WHEN t1.is_worked_hours = 1 THEN
                     t1.total_worked_hours
                   ELSE
                     0
                 END AS total_worked_hours,
                 CASE
                   WHEN t1.is_worked_hours = 1 THEN
                     t1.worked_hours
                   ELSE
                     0
                 END AS worked_hours,
                 CASE
                   WHEN t1.is_worked_hours = 0 THEN
                     t1.worked_hours
                   ELSE
                     0
                 END AS sick_time_applied_hours,
                 t1.work_state,
                 t1.city,
                 t1.pay_date AS pay_date,
                 t2.rule_id
      INTO       #zz_hrc_list_final
      FROM       #tmp_final_data t1
      INNER JOIN #tmp_sick_accrual_rule t2 ON COALESCE(t2.city, '') = COALESCE(t1.city, '')
                                              AND t1.work_state = t2.state
                                              AND t2.is_deleted = 0
                                              AND t2.is_active = 1
                                              AND ((t1.eor_employee_id = t2.eoremployeeid
                                                    AND t1.client_id = t2.clientid
                                                    AND t2.client_employee_sick_time_accrual_id IS NOT NULL) -- Client emp sick rule
                                                    OR (t1.client_id = t2.clientid
                                                        AND t2.client_sick_time_rule_id IS NOT NULL) -- Client sick rule
                                                    OR (t2.eoremployeeid IS NULL
                                                        AND t2.clientid IS NULL))-- Standard sick rule
      WHERE      t1.is_delete = 0

      SELECT t1.client_id,
             t1.eor_employee_id,
             MIN(t1.work_start_date) AS work_start_date,
             MAX(t1.work_end_date) AS work_end_date,
             SUM(total_worked_hours) AS total_worked_hours,
             SUM(worked_hours) AS worked_hours,
             SUM(sick_time_applied_hours) AS sick_time_applied_hours,
             t1.work_state,
             t1.city,
             MAX(t1.pay_date) AS pay_date
      INTO   #zz_hourly_cards_list_final
      FROM   #zz_hrc_list_final t1
      GROUP  BY
        t1.client_id,
        t1.eor_employee_id,
        t1.work_state,
<<<<<<< HEAD
        t1.city;

||||||| parent of dc2bf5409c... 3714 sick sp changes rule id mapping
        t1.city,t1.Rule_Id,t1.client_sick_time_rule_id,t1.client_employee_sick_time_accrual_id

=======
        t1.city,t1.Rule_Id,t1.client_sick_time_rule_id,t1.client_employee_sick_time_accrual_id
		
>>>>>>> dc2bf5409c... 3714 sick sp changes rule id mapping
      IF EXISTS (SELECT 1
                 FROM   #tmp_final_data tcf
                 JOIN   CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tcf.timecard_header_id
                                                                      AND tcha.is_deleted = 0
                 WHERE  ISNULL(tcha.is_negative_adjustment, 0) = 1)
        BEGIN
            UPDATE Zf
            SET    zf.work_end_date = a.work_end_date
            FROM   #zz_hourly_cards_list_final zf
                   JOIN (SELECT     tcf.client_id,
                                    tcf.eor_employee_id,
                                    MAX(tcf.work_end_date) AS Work_End_Date,
                                    tcf.work_state,
                                    tcf.city
                         FROM       #tmp_final_data tcf
                         LEFT JOIN  CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tcf.timecard_header_id
                                                                                  AND tcha.is_deleted = 0
                         INNER JOIN #tmp_sick_accrual_rule t2 ON COALESCE(t2.city, '') = COALESCE(tcf.city, '')
                                                                 AND tcf.work_state = t2.state
                                                                 AND t2.is_deleted = 0
                                                                 AND t2.is_active = 1
                                                                 AND ((tcf.eor_employee_id = t2.eoremployeeid
                                                                       AND tcf.client_id = t2.clientid
                                                                       AND t2.client_employee_sick_time_accrual_id IS NOT NULL) -- Client emp sick rule
                                                                       OR (tcf.client_id = t2.clientid
                                                                           AND t2.client_sick_time_rule_id IS NOT NULL) -- Client sick rule
                                                                       OR (t2.eoremployeeid IS NULL
                                                                           AND t2.clientid IS NULL))-- Standard sick rule
                         WHERE      ISNULL(tcha.is_negative_adjustment, 0) = 0
                         GROUP      BY
                          tcf.client_id,
                          tcf.eor_employee_id,
                          tcf.work_state,
                          tcf.city) AS a ON a.client_id = zf.client_id
                                            AND a.eor_employee_id = zf.eor_employee_id
                                            AND a.work_state = zf.work_state
                                            AND ISNULL(a.city, '') = ISNULL(zf.city, '');
        END;

      SET @V_Week_number = (SELECT DATEPART(wk, (SELECT MIN(pay_date)
                                                 FROM   #zz_hourly_cards_list_final)));

      SELECT MIN(wdata.first_worked_date) AS work_start_date,
             wdata.eor_employee_id,
             wdata.client_id,
             wdata.work_state,
             wdata.city
      INTO   #tmp_prev_work_start_date
      FROM   CapsPay.Sick_Time_Accrual_Caps_Weekly_Data wdata
      JOIN   #zz_hourly_cards_list_final fdata ON wdata.eor_employee_id = fdata.eor_employee_id
                                                  AND wdata.client_id = fdata.client_id
                                                  AND wdata.work_state = fdata.work_state
                                                  AND (wdata.city = fdata.city
                                                        OR wdata.city = '')
                                                  AND wdata.is_deleted = 0
      GROUP  BY
        wdata.eor_employee_id,
        wdata.client_id,
        wdata.work_state,
        wdata.city;

      UPDATE Pws
      SET    pws.work_start_date = fempwd.work_start_date
      FROM   #first_work_date_empwd fempwd
             JOIN #tmp_prev_work_start_date pws ON fempwd.client_id = pws.client_id
                                                   AND fempwd.eor_employee_id = pws.eor_employee_id
                                                   AND fempwd.work_state = pws.work_state
                                                   AND fempwd.city = pws.city
      WHERE  Pws.work_start_date != fempwd.work_start_date

      SELECT client_id,
             eor_employee_id,
             work_state,
             city,
             SUM(a.numberofworkdays) AS numberOfWorkDays,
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
                         numberofworkdays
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
                 t1.client_id,
                 t1.eor_employee_id,
                 t1.work_state,
                 t1.city,
                 t1.worked_hours,
                 t1.sick_time_applied_hours,
                 t1.work_end_date,
                 ee.eor_hire_date,
                 t1.pay_date,
                 t2.number_of_employees,
                 COALESCE(t3.numberofworkdays, 0) AS numberOfWorkDays,
                 COALESCE(t3.totalnumberofworkdays, 0) AS totalNumberOfWorkDays,
                 ISNULL(IIF(t1.work_start_date < prev.work_start_date, t1.work_start_date, prev.work_start_date), t1.work_start_date) AS first_worked_date,
                 @V_Week_number AS Processed_Week_Number,
                 t1.total_worked_hours,
                 CONVERT(DATE, NULL) AS Rehired_Date
      INTO       #tmp_weekly_final_data
      FROM       #zz_hourly_cards_list_final t1
      INNER JOIN CapsPay.Eo_Eor_Employee ee WITH ( NOLOCK ) ON ee.eor_employee_id = t1.eor_employee_id
      INNER JOIN (SELECT     ig.client_id AS client_id,
                             COUNT(DISTINCT sheet.eor_employee_id) number_of_employees
                  FROM       CapsPay.Ps_Pay_Sheet sheet
                  INNER JOIN CapsPay.Pr_Invoice_Group ig WITH ( NOLOCK ) ON ig.invoice_group_id = sheet.invoice_group_id
                  WHERE      sheet.is_deleted = 0
                             AND ig.is_deleted = 0
                             AND sheet.pay_date >= '2014-01-01'
                  GROUP      BY
                   ig.client_id) t2 ON t2.client_id = t1.client_id
      LEFT JOIN  #tmp_prev_work_start_date AS prev ON prev.eor_employee_id = t1.eor_employee_id
                                                      AND prev.client_id = t1.client_id
                                                      AND prev.work_state = t1.work_state
                                                      AND prev.city = t1.city
      LEFT JOIN  #empdays t3 ON t3.client_id = t1.client_id
                                AND t3.eor_employee_id = t1.eor_employee_id
                                AND t1.work_state = t3.work_state
                                AND ISNULL(t1.city, '') = ISNULL(t3.city, '')
      WHERE      ee.is_deleted = 0;
	  
      UPDATE Rg
      SET    rg.first_start_date = zf.work_start_date,
             rg.dg = ISNULL(DATEDIFF(DAY, Rg.last_worked_date, zf.work_start_date), 1)
      FROM   #tmp_for_rehiregapcheck rg
             JOIN #zz_hourly_cards_list_final zf ON zf.client_id = rg.client_id
                                                    AND zf.eor_employee_id = rg.eor_employee_id
             JOIN #tmp_sick_accrual_rule sr ON sr.state = zf.work_state
                                               AND sr.city = zf.city
                                               AND sr.rule_id = rg.rule_id
                                               AND sr.is_deleted = 0
                                               AND sr.is_active = 1
                                               AND ((zf.eor_employee_id = sr.eoremployeeid
                                                     AND zf.client_id = sr.clientid
                                                     AND sr.client_employee_sick_time_accrual_id IS NOT NULL) -- Client emp sick rule
                                                     OR (zf.client_id = sr.clientid
                                                         AND sr.client_sick_time_rule_id IS NOT NULL) -- Client sick rule
                                                     OR (sr.eoremployeeid IS NULL
                                                         AND sr.clientid IS NULL))-- Standard sick rule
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
           AS (SELECT sw.client_id,
                      sw.eor_employee_id,
                      sr.rule_id,
                      MAX(sw.last_worked_date) AS Last_Worked_Date
               FROM   CapsPay.Sick_Time_Accrual_Caps_Weekly_Data sw
               JOIN   #tmp_sick_accrual_rule sr ON sr.city = sw.city
                                                   AND sr.state = sw.work_state
                                                   AND sr.is_active = 1
                                                   AND sr.is_deleted = 0
                                                   AND ((sw.eor_employee_id = sr.eoremployeeid
                                                         AND sw.client_id = sr.clientid
                                                         AND sr.client_employee_sick_time_accrual_id IS NOT NULL) -- Client emp sick rule
                                                         OR (sw.client_id = sr.clientid
                                                             AND sr.client_sick_time_rule_id IS NOT NULL) -- Client sick rule
                                                         OR (sr.eoremployeeid IS NULL
                                                             AND sr.clientid IS NULL))-- Standard sick rule
               JOIN   #tmp_for_rehiregapcheck rg ON rg.client_id = sw.client_id
                                                    AND rg.eor_employee_id = sw.eor_employee_id
                                                    AND rg.rule_id = sr.rule_id
               GROUP  BY
                sw.client_id,
                sw.eor_employee_id,
                sr.rule_id)
      UPDATE Org
      SET    org.last_worked_date = a.last_worked_date,
             org.dg = ISNULL(DATEDIFF(DAY, a.last_worked_date, Org.first_start_date), 1)
      FROM   #tmp_for_rehiregapcheck org
             JOIN (SELECT sw.client_id,
                          sw.eor_employee_id,
                          sw.rule_id,
                          sw.last_worked_date AS Last_Worked_Date
                   FROM   lwdcheck sw
                   JOIN   #tmp_for_rehiregapcheck rg ON rg.client_id = sw.client_id
                                                        AND rg.eor_employee_id = sw.eor_employee_id
                                                        AND rg.rule_id = sw.rule_id
                   WHERE  sw.last_worked_date != rg.last_worked_date
                          AND NOT EXISTS (SELECT 1
                                          FROM   #tmpyear
                                          WHERE  iteration = 1
                                                 AND prev_data = 1)) AS a ON org.client_id = a.client_id
                                                                             AND org.eor_employee_id = a.eor_employee_id
                                                                             AND org.rule_id = a.rule_id;

      UPDATE Wf
      SET    wf.first_worked_date = fempwd.work_start_date
      FROM   #tmp_weekly_final_data wf
             JOIN #first_work_date_empwd fempwd ON fempwd.client_id = wf.client_id
                                                   AND wf.eor_employee_id = fempwd.eor_employee_id
                                                   AND wf.work_state = fempwd.work_state
                                                   AND wf.city = fempwd.city
												   
      IF OBJECT_ID('tempdb..#tmp_sick_time_accrual_caps_weekly_data') IS NOT NULL
        DROP TABLE #tmp_sick_time_accrual_caps_weekly_data

      SELECT     t1.client_id,
                 t1.eor_employee_id,
                 t1.work_state,
                 sickRule.city,
                 t1.worked_hours,
                 t1.sick_time_applied_hours,
                 t1.work_end_date,
                 t1.eor_hire_date,
                 CONVERT(DATE, NULL) AS rehire_date,
                 t1.pay_date,
                 t1.number_of_employees,
                 t1.numberofworkdays,
                 t1.totalnumberofworkdays,
                 FORMAT(GETDATE(), 'yyyy-MM-dd') AS last_run_date,
                 0 AS is_processed,
                 t1.first_worked_date,
                 t1.processed_week_number,
                 t1.total_worked_hours,
                 sickRule.rule_id
      INTO       #tmp_sick_time_weekly_data
      FROM       #tmp_weekly_final_data t1
      INNER JOIN #tmp_sick_accrual_rule sickRule ON sickRule.state = t1.work_state
                                                    AND (ISNULL(sickRule.city, '') = ISNULL(t1.city, '')
                                                          OR ISNULL(sickRule.city, '') = '')
                                                    AND sickRule.is_active = 1
                                                    AND sickRule.is_deleted = 0
                                                    AND ((t1.eor_employee_id = sickRule.eoremployeeid
                                                          AND t1.client_id = sickRule.clientid
                                                          AND sickRule.client_employee_sick_time_accrual_id IS NOT NULL) -- Client emp sick rule
                                                          OR (t1.client_id = sickRule.clientid
                                                              AND sickRule.client_sick_time_rule_id IS NOT NULL) -- Client sick rule
                                                          OR (sickRule.eoremployeeid IS NULL
                                                              AND sickRule.clientid IS NULL))-- Standard sick rule;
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
             totalnumberofworkdays,
             last_run_date,
             is_processed,
             first_worked_date,
             processed_week_number,
             total_worked_hours,
             rule_id
      INTO   #tmp_ca_without_city
      FROM   #tmp_sick_time_weekly_data
      WHERE  city IS NULL
              OR city = ''

      SELECT DISTINCT
             client_id,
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
             totalnumberofworkdays,
             last_run_date,
             is_processed,
             first_worked_date,
             processed_week_number,
             total_worked_hours,
             rule_id
      INTO   #tmp_ca_with_city
      FROM   #tmp_sick_time_weekly_data
      WHERE  city IS NOT NULL
             AND city != ''

      SELECT *
      INTO   #tmp_sick_time_accrual_caps_weekly_data
      FROM   (SELECT client_id,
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
                     totalnumberofworkdays,
                     last_run_date,
                     is_processed,
                     first_worked_date,
                     processed_week_number,
                     total_worked_hours,
                     rule_id
              FROM   #tmp_ca_without_city
              UNION ALL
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
                     totalnumberofworkdays,
                     last_run_date,
                     is_processed,
                     first_worked_date,
                     processed_week_number,
                     total_worked_hours,
                     rule_id
              FROM   #tmp_ca_with_city) AS a

      UPDATE Sw
      SET    sw.totalnumberofworkdays = empd.totalnumberofworkdays
      FROM   #tmp_sick_time_accrual_caps_weekly_data sw
             JOIN #empdays empd ON sw.client_id = empd.client_id
                                   AND sw.eor_employee_id = empd.eor_employee_id
                                   AND sw.work_state = empd.work_state
                                   AND sw.city = empd.city
      WHERE  empd.city = ''
             AND Sw.work_state = 'CA'
             AND Sw.totalnumberofworkdays != empd.totalnumberofworkdays
			 
			 UPDATE sw SET sw.Rule_Id=sr.rule_id
			 FROM #tmp_sick_time_accrual_caps_weekly_data sw
			 JOIN #tmp_sick_accrual_rule sr ON sw.Work_State=sr.state
			 WHERE ISNULL(sw.city,'')=''
			 AND sr.record_type='Standard'
			 
			 UPDATE sw SET sw.client_employee_sick_time_accrual_id= CASE WHEN sw.Rule_Id=csr.rule_id
			 AND sw.Client_Id=csr.clientid AND sw.Eor_Employee_Id=csr.eoremployeeid
			 THEN csr.Client_Employee_Sick_Time_Accrual_Id ELSE NULL END
			 FROM #tmp_sick_time_accrual_caps_weekly_data sw
			 JOIN CapsPay.#tmp_sick_accrual_rule csr ON csr.Client_Employee_Sick_Time_Accrual_Id = sw.client_employee_sick_time_accrual_id
			 WHERE csr.record_type='Client_Employee'
			 
			 UPDATE sw SET sw.client_sick_time_rule_id= CASE WHEN sw.Rule_Id=csr.rule_id 
			 AND sw.Client_Id=csr.clientid
			 THEN csr.client_sick_time_rule_id ELSE NULL END
			 FROM #tmp_sick_time_accrual_caps_weekly_data sw
			 JOIN CapsPay.#tmp_sick_accrual_rule csr ON csr.client_sick_time_rule_id = sw.client_sick_time_rule_id
			 WHERE csr.record_type='Client'			 
			 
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
<<<<<<< HEAD
             totalnumberofworkdays
||||||| parent of dc2bf5409c... 3714 sick sp changes rule id mapping
             totalnumberofworkdays,CASE WHEN work_state='CA' AND ISNULL(city,'')='' THEN 1 ELSE Rule_Id END,client_sick_time_rule_id,client_employee_sick_time_accrual_id
=======
             totalnumberofworkdays,Rule_Id,client_sick_time_rule_id,client_employee_sick_time_accrual_id
>>>>>>> dc2bf5409c... 3714 sick sp changes rule id mapping
      FROM   #tmp_sick_time_accrual_caps_weekly_data;
  END;

<<<<<<< HEAD
GO 
>>>>>>> 5a82e4faf2... re #3714 Changes for Client Employee sick time
||||||| parent of dc2bf5409c... 3714 sick sp changes rule id mapping
GO 
=======
>>>>>>> dc2bf5409c... 3714 sick sp changes rule id mapping
