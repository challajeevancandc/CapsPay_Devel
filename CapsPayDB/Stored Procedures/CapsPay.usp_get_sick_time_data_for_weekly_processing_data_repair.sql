SET QUOTED_IDENTIFIER ON;
SET ANSI_NULLS ON;

GO

CREATE PROCEDURE [CapsPay].[usp_get_sick_time_data_for_weekly_processing_data_repair]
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

        SELECT tcg.Timecard_Header_Id ,
               tcg.Timecard_Gross_Id ,
               tcg.Union_Local_Id ,
               tcg.Work_Start_Date ,
               tcg.Work_End_Date ,
               tcg.Schedule_Occupation_Id ,
               tcg.Pay_Type_Code ,
               tcg.Actual_Work_Hours ,
               tcg.G_Hours ,
               tcg.Work_State ,
               tcg.Project_Location_Id ,
               tcg.Pay_Type_Id ,
               tcg.Location_Id ,
               tcg.Sick_Time_Hours ,
               tcg.Is_Deleted
        INTO   #tcgross
        FROM   CapsPay.Tc_Timecard_Gross tcg
               JOIN #tmp_tch_id tch ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
               JOIN CapsPay.Tc_Timecard_Header tcho ON tcho.Timecard_Header_Id = tcg.Timecard_Header_Id
                                                       AND tcho.Is_Deleted = 0
        WHERE  tcg.Is_Deleted = 0
               AND tcho.Is_Sick_Time_Processed = 0;

        /*2014 and 2015 data has inconsistency in project location id(nulls), impacting the sick time calculation. Below code to map project location id*/
        UPDATE tcg
        SET    tcg.Project_Location_Id = projloc.Project_Location_Id
        FROM   CapsPay.Tc_Timecard_Header tch
               JOIN #tcgross tcg ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
                                    AND tcg.Is_Deleted = 0
               JOIN CapsPay.Pa_Batch pb ON pb.Batch_Id = tch.Batch_Id
                                           AND pb.Is_Deleted = 0
               JOIN CapsPay.Cl_Project proj ON proj.Project_Id = pb.Project_Id
                                               AND proj.Is_Deleted = 0
               JOIN CapsPay.Su_Location loc ON loc.Location_Id = ISNULL(
                                                                           tcg.Location_Id ,
                                                                           tch.Location_Id
                                                                       )
               JOIN CapsPay.Cl_Project_Location projloc ON projloc.Location_Id = loc.Location_Id
                                                           AND projloc.Project_Id = proj.Project_Id
        WHERE  tcg.Project_Location_Id IS NULL
               AND ISNULL(loc.State, projloc.State) = tcg.Work_State
               AND tch.Is_Deleted = 0;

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
               CASE WHEN ( tcg.Work_Start_Date >= sickRule.Effective_Date )
                          THEN ISNULL(tcg.Sick_Time_Hours,0)
                    ELSE 0
               END AS worked_hours ,
               ISNULL(tcg.Sick_Time_Hours,0) AS total_worked_hours ,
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
               END AS is_exempt,
			   CASE WHEN pb.Batch_Type IN ('Adjustment','Reissue-Checks') THEN 1 ELSE 0 END is_adjustment
        INTO   #zz_hourly_cards_list
        FROM   #tmp_paysheet sheet
               INNER JOIN CapsPay.Tc_Timecard_Header tch WITH ( NOLOCK ) ON sheet.Pay_Sheet_Id = tch.Pay_Sheet_Id
                                                                            AND tch.Is_Deleted = 0
                                                                            AND tch.Is_Sick_Time_Processed = 0
               INNER JOIN #tcgross tcg WITH ( NOLOCK ) ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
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
               LEFT JOIN CapsPay.Sick_Time_Accrual_Rule sickRule ON sickRule.State = tcg.Work_State
                                                                    AND sickRule.Is_Deleted = 0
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
                           END AS is_exempt,
						   CASE WHEN pb.Batch_Type IN ('Adjustment','Reissue-Checks') THEN 1 ELSE 0 END is_adjustment
                    FROM   #tmp_paysheet sheet
                           INNER JOIN CapsPay.Tc_Timecard_Header tch WITH ( NOLOCK ) ON sheet.Pay_Sheet_Id = tch.Pay_Sheet_Id
                                                                                        AND tch.Is_Deleted = 0
                                                                                        AND tch.Is_Sick_Time_Processed = 0
                           INNER JOIN #tcgross tcg WITH ( NOLOCK ) ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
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
                           INNER JOIN CapsPay.Sick_Time_Accrual_Rule sickRule ON sickRule.State = tcg.Work_State
                                                                                 AND sickRule.Is_Deleted = 0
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
                                         OR sheet.Eor_Id = 3
                                     )
                                     AND ( tcg.Work_Start_Date >= sickRule.Effective_Date ) THEN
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
                                WHEN ( tcg.Work_Start_Date >= sickRule.Effective_Date ) THEN
                                    tcg.G_Hours
                                ELSE 0
                           END AS worked_hours ,
                           CASE WHEN (   (   hso.Description LIKE '%EXEMPT%'
                                             AND hso.Description NOT LIKE '%NON EXEMPT%'
                                         )
                                         OR sheet.Eor_Id = 3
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
                           END is_exempt,
						   CASE WHEN pb.Batch_Type IN ('Adjustment','Reissue-Checks') THEN 1 ELSE 0 END is_adjustment
                    FROM   #tmp_paysheet sheet
                           INNER JOIN CapsPay.Tc_Timecard_Header tch WITH ( NOLOCK ) ON sheet.Pay_Sheet_Id = tch.Pay_Sheet_Id
                                                                                        AND tch.Is_Deleted = 0
                                                                                        AND tch.Is_Sick_Time_Processed = 0
                           INNER JOIN #tcgross tcg WITH ( NOLOCK ) ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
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
                           INNER JOIN CapsPay.Sick_Time_Accrual_Rule sickRule ON sickRule.State = tcg.Work_State
                                                                                 AND sickRule.Is_Deleted = 0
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
                                                FROM   CapsPay.Sick_Time_Accrual_Rule
                                                WHERE  Is_Active = 1
                                                       AND Is_Deleted = 0
                                            );




        --/*Below Update statement is to fix for exempt employees if pay units more than one on the same day*/
        --UPDATE t
        --SET    t.worked_hours = t.woe_worked_hours ,
        --       t.total_worked_hours = t.woe_total_worked_hours
        --FROM   #zz_hourly_cards_list t
        --       JOIN (   SELECT   Eor_Employee_Id ,
        --                         Work_Start_Date,is_adjustment
        --                FROM     #zz_hourly_cards_list
        --                WHERE    is_exempt = 1
        --                GROUP BY Eor_Employee_Id ,
        --                         Work_Start_Date,is_adjustment
        --                HAVING   COUNT(*) > 1
        --            ) AS a ON a.Eor_Employee_Id = t.Eor_Employee_Id
        --                      AND a.Work_Start_Date = t.Work_Start_Date
							 -- AND a.is_adjustment = t.is_adjustment
        --WHERE  t.is_exempt = 1
        --       AND t.woe_worked_hours != t.worked_hours;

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
                                                         AND sa.City = t.city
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

        IF EXISTS (   SELECT 1
                      FROM   #tmp_final_data
                      WHERE  is_delete = 1
                  )
            BEGIN
                UPDATE rg
                SET    rg.first_start_date = a.first_worked_date ,
                       rg.last_worked_date = a.last_worked_date
                FROM   #tmp_for_rehiregapcheck rg
                       JOIN (   SELECT DISTINCT fld.Client_Id ,
                                       fld.Eor_Employee_Id ,
                                       sr.Rule_Id ,
                                       (   SELECT MIN(ifld.prev_work_end_date)
                                           FROM   #tmp_final_data ifld
                                           WHERE  sr.State = ifld.Work_State
                                                  AND sr.City = ifld.city
                                                  AND ifld.Eor_Employee_Id = fld.Eor_Employee_Id
                                                  AND ifld.Client_Id = fld.Client_Id
                                                  AND ifld.is_delete = 1
                                       ) AS last_worked_date ,
                                       (   SELECT MIN(ifld.Work_Start_Date)
                                           FROM   #tmp_final_data ifld
                                           WHERE  sr.State = ifld.Work_State
                                                  AND sr.City = ifld.city
                                                  AND ifld.Eor_Employee_Id = fld.Eor_Employee_Id
                                                  AND ifld.Client_Id = fld.Client_Id
                                                  AND ifld.is_delete = 0
                                       ) AS first_worked_date
                                FROM   #tmp_final_data fld
                                       JOIN CapsPay.Sick_Time_Accrual_Rule sr ON sr.State = fld.Work_State
                                                                                 AND sr.City = fld.city
                            ) AS a ON a.Client_Id = rg.Client_Id
                                      AND a.Eor_Employee_Id = rg.Eor_Employee_Id
                                      AND a.Rule_Id = rg.Rule_Id
                WHERE  (   a.first_worked_date != ISNULL(
                                                            rg.first_start_date ,
                                                            ''
                                                        )
                           OR a.last_worked_date != ISNULL(
                                                              rg.last_worked_date ,
                                                              ''
                                                          )
                       );
            END;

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
                 INNER JOIN CapsPay.Sick_Time_Accrual_Rule t2 ON COALESCE(t2.City, '') = COALESCE(t1.city, '')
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
                                         INNER JOIN CapsPay.Sick_Time_Accrual_Rule t2 ON COALESCE(t2.City, '') = COALESCE(tcf.city, '')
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

        IF OBJECT_ID('tempdb..#employee_work_days') IS NOT NULL
            DROP TABLE #employee_work_days;

        SELECT   ig.Client_Id AS client_id ,
                 sheet.Eor_Employee_Id AS eor_employee_id ,
                 tch.Batch_Id ,
                 tch.Timecard_Header_Id ,
                 tcg.Work_State ,
                 tcg.Work_Start_Date ,
                 tcg.Work_End_Date ,
                 CASE WHEN ISNULL(MAX(tcha.Timecard_Header_Adjustment_Id), 0) != 0 THEN
                 ( DATEDIFF(DAY, tcg.Work_Start_Date, tcg.Work_End_Date) + 1 )
                 * -1
                      ELSE
                          DATEDIFF(DAY, tcg.Work_Start_Date, tcg.Work_End_Date)
                          + 1
                 END AS numberOfWorkDays ,
                 zip.City AS city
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
                                                                                               zip.City ,
                                                                                               ''
                                                                                           ) = ''
                                                                              )
        WHERE    sheet.Is_Deleted = 0
                 AND ig.Is_Deleted = 0
                 AND tch.Is_Deleted = 0
                 AND tcg.Is_Deleted = 0
                 AND ig.Is_Sent_To_Accounting = 1
                 AND sheet.Pay_Date >= '2014-01-01'
                 AND tcg.Work_Start_Date >= '2014-01-01'
                 AND YEAR(tcg.Work_Start_Date) = (   SELECT CASE WHEN iteration = 1
                                                                      AND prev_data = 1 THEN
                                                                     preyear
                                                                 ELSE curyear
                                                            END
                                                     FROM   #tmpyear
                                                 )
        GROUP BY ig.Client_Id ,
                 sheet.Eor_Employee_Id ,
                 tch.Batch_Id ,
                 tch.Timecard_Header_Id ,
                 tcg.Work_Start_Date ,
                 tcg.Work_End_Date ,
                 tcg.Work_State ,
                 zip.City;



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
               LEFT JOIN #tmp_prev_work_start_date AS prev ON prev.Eor_Employee_Id = t1.Eor_Employee_Id
                                                              AND prev.Client_Id = t1.Client_Id
                                                              AND prev.Work_State = t1.Work_State
                                                              AND prev.City = t1.city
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

	  UPDATE rg SET rg.first_start_date=zf.work_start_date,rg.dg=DATEDIFF(DAY,rg.last_worked_date,zf.work_start_date)
	  FROM #tmp_for_rehiregapcheck rg
	  JOIN #zz_hourly_cards_list_final zf ON zf.Client_Id=rg.client_id
	  AND zf.Eor_Employee_Id=rg.Eor_Employee_Id
	  JOIN CapsPay.Sick_Time_Accrual_Rule sr ON sr.State=zf.Work_State AND sr.City=zf.city
	  AND sr.Rule_Id=rg.rule_id
	  WHERE YEAR(first_start_date)!=(SELECT CASE
                                                           WHEN iteration = 1
                                                                AND prev_data = 1 THEN
                                                             preyear
                                                           ELSE
                                                             curyear
                                                         END
                                                  FROM   #tmpyear)

        UPDATE org
        SET    org.last_worked_date = a.Last_Worked_Date ,
               org.dg = DATEDIFF(DAY, a.Last_Worked_Date, org.first_start_date)
        FROM   #tmp_for_rehiregapcheck org
               JOIN (   SELECT   sw.Client_Id ,
                                 sw.Eor_Employee_Id ,
                                 sr.Rule_Id ,
                                 MAX(sw.Last_Worked_Date) AS Last_Worked_Date
                        FROM     CapsPay.Sick_Time_Accrual_Caps_Weekly_Data sw
                                 JOIN CapsPay.Sick_Time_Accrual_Rule sr ON sr.City = sw.City
                                                                           AND sr.State = sw.Work_State
                                 JOIN #tmp_for_rehiregapcheck rg ON rg.Client_Id = sw.Client_Id
                                                                    AND rg.Eor_Employee_Id = sw.Eor_Employee_Id
                                                                    AND rg.Rule_Id = sr.Rule_Id
                        WHERE    sw.Last_Worked_Date != rg.Last_Worked_Date
                                 AND NOT EXISTS (   SELECT 1
                                                    FROM   #tmpyear
                                                    WHERE  iteration = 1
                                                           AND prev_data = 1
                                                )
                        GROUP BY sw.Client_Id ,
                                 sw.Eor_Employee_Id ,
                                 sr.Rule_Id
                    ) AS a ON org.client_id = a.Client_Id
                              AND org.eor_employee_id = a.Eor_Employee_Id
                              AND org.rule_id = a.Rule_Id;

        UPDATE wf
        SET    wf.first_worked_date = rg.first_start_date
        FROM   #tmp_weekly_final_data wf
               JOIN CapsPay.Sick_Time_Accrual_Rule sr ON wf.Work_State = sr.State
                                                         AND ISNULL(wf.city, '') = sr.City
               JOIN #tmp_for_rehiregapcheck rg ON wf.Client_Id = rg.Client_Id
                                                  AND wf.Eor_Employee_Id = rg.Eor_Employee_Id
                                                  AND sr.Rule_Id = rg.rule_id
                                                  AND sr.Is_Deleted = 0
        WHERE  sr.Is_Carry_On_Rehire = 1
               AND rg.dg > sr.Rehired_Days;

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
               FORMAT(GETDATE(), 'yyyy-MM-dd') AS last_run_date ,
               0 AS is_processed ,
               t1.first_worked_date ,
               t1.Processed_Week_Number ,
               t1.total_worked_hours
        INTO   #tmp_sick_time_accrual_caps_weekly_data
        FROM   #tmp_weekly_final_data t1
               INNER JOIN CapsPay.Sick_Time_Accrual_Rule sickRule ON sickRule.State = t1.Work_State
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

        UPDATE sw
        SET    sw.first_worked_date = prev.work_start_date
        FROM   #tmp_sick_time_accrual_caps_weekly_data sw
               JOIN #tmp_prev_work_start_date prev ON prev.Client_Id = sw.Client_Id
                                                      AND prev.Eor_Employee_Id = sw.Eor_Employee_Id
                                                      AND prev.Work_State = sw.Work_State
                                                      AND prev.City = sw.City
        WHERE  sw.Work_State = 'CA'
               AND sw.first_worked_date != prev.work_start_date
               AND sw.City = '';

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
                           total_worked_hours
                    FROM   #tmp_sick_time_accrual_caps_weekly_data;
    END;

GO
