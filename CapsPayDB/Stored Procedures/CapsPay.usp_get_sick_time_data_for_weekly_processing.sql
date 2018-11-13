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

	  SELECT tcg.Client_Id,tcg.Eor_Employee_Id,tcg.Work_State,tcg.Work_Start_Date,tcg.Work_End_Date,'' AS city,MAX(sickrule.effective_date) AS effective_date
	  INTO #tmp_sick_rule_no_city_effective_date
	  FROM #zz_hourly_cards_list tcg
	  INNER JOIN #tmp_sick_accrual_rule sickRule ON sickRule.state = tcg.Work_State
                                                    AND sickRule.is_deleted = 0
                                                    AND sickrule.is_active = 1
                                                    AND sickRule.city = ''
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
             ISNULL(t.city,'') AS city,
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
			 t.Rule_Id,
			 t.client_sick_time_rule_id,
			 t.client_employee_sick_time_accrual_id
      INTO   #tmp_final_data
      FROM   #zz_hourly_cards_list t
	  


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
                 t1.rule_id,t1.client_sick_time_rule_id,t1.client_employee_sick_time_accrual_id
      INTO       #zz_hrc_list_final
      FROM       #tmp_final_data t1
      WHERE      t1.is_delete = 0
	  
      SELECT t1.client_id,
             t1.eor_employee_id,
             MIN(t1.work_start_date) AS work_start_date,
             MAX(t1.work_end_date) AS work_end_date,
             SUM(total_worked_hours) AS total_worked_hours,
             SUM(worked_hours) AS worked_hours,
             SUM(sick_time_applied_hours) AS sick_time_applied_hours,
             t1.work_state,
             ISNULL(t1.city,'') AS city,
             MAX(t1.pay_date) AS pay_date,
			 t1.Rule_Id,t1.client_sick_time_rule_id,t1.client_employee_sick_time_accrual_id
      INTO   #zz_hourly_cards_list_final
      FROM   #zz_hrc_list_final t1
      GROUP  BY
        t1.client_id,
        t1.eor_employee_id,
        t1.work_state,
        ISNULL(t1.city,''),t1.Rule_Id,t1.client_sick_time_rule_id,t1.client_employee_sick_time_accrual_id
		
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
             ISNULL(wdata.city,'') AS city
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
             ISNULL(city,'') AS city,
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
                 ISNULL(t1.city,'') AS city,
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
	SELECT *
	INTO       #tmp_sick_time_weekly_data
	FROM (
      SELECT     t1.client_id,
                 t1.eor_employee_id,
                 t1.work_state,
                 '' as city,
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
      FROM       #tmp_weekly_final_data t1
	  WHERE t1.Work_State='CA' AND ISNULL(t1.city,'')!=''
	  UNION ALL
	        SELECT     t1.client_id,
                 t1.eor_employee_id,
                 t1.work_state,
                 ISNULL(t1.city,''),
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
      WHERE  ISNULL(city,'')=''

	  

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
      WHERE  ISNULL(city,'')!= ''
			 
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
			 
	  UPDATE tcg SET tcg.Rule_Id=sickrule.rule_id,tcg.client_sick_time_rule_id=sickrule.client_sick_time_rule_id,tcg.client_employee_sick_time_accrual_id=sickrule.client_employee_sick_time_accrual_id
	  FROM #tmp_sick_time_accrual_caps_weekly_data tcg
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
	  INNER JOIN #tmp_sick_rule_no_city_effective_date sreff ON sreff.Client_Id = tcg.Client_Id AND sreff.Eor_Employee_Id = tcg.Eor_Employee_Id AND sreff.Work_State = tcg.Work_State AND sreff.city = tcg.city
	  AND sreff.effective_date=sickrule.effective_date /*AND sreff.Work_Start_Date = tcg.Work_Start_Date*/ AND sreff.Work_End_Date = tcg.Work_End_Date



			 UPDATE sw SET sw.Rule_Id=sr.rule_id
			 FROM #tmp_sick_time_accrual_caps_weekly_data sw
			 JOIN #tmp_sick_accrual_rule sr ON sw.Work_State=sr.state
			 WHERE ISNULL(sw.city,'')=''
			 AND sr.record_type='Standard'
			 
			 UPDATE sw SET sw.client_employee_sick_time_accrual_id= csr.Client_Employee_Sick_Time_Accrual_Id
			 FROM #tmp_sick_time_accrual_caps_weekly_data sw
			 JOIN CapsPay.#tmp_sick_accrual_rule csr ON csr.Client_Employee_Sick_Time_Accrual_Id = sw.client_employee_sick_time_accrual_id AND sw.Rule_Id=csr.rule_id AND sw.Client_Id=csr.clientid AND sw.Eor_Employee_Id=csr.eoremployeeid
			 WHERE csr.record_type='Client_Employee'
			 
			 UPDATE sw SET sw.client_sick_time_rule_id= csr.client_sick_time_rule_id
			 FROM #tmp_sick_time_accrual_caps_weekly_data sw
			 JOIN CapsPay.#tmp_sick_accrual_rule csr ON csr.client_sick_time_rule_id = sw.client_sick_time_rule_id AND sw.Rule_Id=csr.rule_id AND sw.Client_Id=csr.clientid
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
             totalnumberofworkdays,Rule_Id,client_sick_time_rule_id,client_employee_sick_time_accrual_id
      FROM   #tmp_sick_time_accrual_caps_weekly_data;
  END;

