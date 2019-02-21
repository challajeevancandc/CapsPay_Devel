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
                 cpl.client_id,cl.Client_Sick_Time_Pool_Id,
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
					AND ((sheet.client_id=sickrule.clientid AND sickrule.Pool_Sick_Time_Accrual_Rule_Id IS NOT NULL) OR
					(sheet.eor_employee_id = sickRule.eoremployeeid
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
				 NULL AS client_employee_sick_time_accrual_id,
				 NULL AS Pool_Sick_Time_Accrual_Rule_Id,
				 NULL AS rehired_days,NULL AS is_carry_on_rehire,
				 ISNULL(tcha.Is_Negative_Adjustment,0) AS is_void,tch.Timecard_Header_Adjusted_From_Id,
				 tcg.Timecard_Gross_Id
				 INTO #zz_hourly_cards_list
      FROM       #tmp_paysheet sheet
      INNER JOIN CapsPay.Tc_Timecard_Header tch WITH ( NOLOCK ) ON sheet.pay_sheet_id = tch.pay_sheet_id
                                                                   AND tch.is_deleted = 0
                                                                   AND tch.is_sick_time_processed = 0
	  LEFT JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id AND tcha.Is_Deleted=0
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
                 cpl.client_id,cl.Client_Sick_Time_Pool_Id,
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
					AND ((sheet.client_id=sickrule.clientid AND sickrule.Pool_Sick_Time_Accrual_Rule_Id IS NOT NULL) OR
					(sheet.eor_employee_id = sickRule.eoremployeeid
							AND sheet.client_id = sickRule.clientid
							AND sickRule.client_employee_sick_time_accrual_id IS NOT NULL) -- Client emp sick rule
							OR (sheet.client_id = sickRule.clientid
								AND sickRule.client_sick_time_rule_id IS NOT NULL) -- Client sick rule
							OR (sickRule.eoremployeeid IS NULL
								AND sickRule.clientid IS NULL))
								AND tcg.work_start_date >= sickRule.effective_date) THEN tcg.Sick_Time_Hours ELSE 0 END AS worked_hours,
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
				 NULL AS client_employee_sick_time_accrual_id,
				 NULL AS Pool_Sick_Time_Accrual_Rule_Id,
				 NULL AS rehired_days,NULL AS is_carry_on_rehire,
				 ISNULL(tcha.Is_Negative_Adjustment,0) AS is_void,tch.Timecard_Header_Adjusted_From_Id,
				 tcg.Timecard_Gross_Id
      FROM       #tmp_paysheet sheet
      INNER JOIN CapsPay.Tc_Timecard_Header tch WITH ( NOLOCK ) ON sheet.pay_sheet_id = tch.pay_sheet_id
                                                                   AND tch.is_deleted = 0
                                                                   AND tch.is_sick_time_processed = 0
	  LEFT JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id AND tcha.Is_Deleted=0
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
                 cpl.client_id,cl.Client_Sick_Time_Pool_Id,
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
					AND ((sheet.client_id=sickrule.clientid AND sickrule.Pool_Sick_Time_Accrual_Rule_Id IS NOT NULL) OR
					(sheet.eor_employee_id = sickRule.eoremployeeid
							AND sheet.client_id = sickRule.clientid
							AND sickRule.client_employee_sick_time_accrual_id IS NOT NULL) -- Client emp sick rule
							OR (sheet.client_id = sickRule.clientid
								AND sickRule.client_sick_time_rule_id IS NOT NULL) -- Client sick rule
							OR (sickRule.eoremployeeid IS NULL
								AND sickRule.clientid IS NULL))
								AND tcg.work_start_date >= sickRule.effective_date) THEN tcg.Sick_Time_Hours ELSE 0 END AS worked_hours,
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
				 NULL AS client_employee_sick_time_accrual_id,
				 NULL AS Pool_Sick_Time_Accrual_Rule_Id,
				 NULL AS rehired_days,NULL AS is_carry_on_rehire,
				 ISNULL(tcha.Is_Negative_Adjustment,0) AS is_void,tch.Timecard_Header_Adjusted_From_Id,
				 tcg.Timecard_Gross_Id
      FROM       #tmp_paysheet sheet
      INNER JOIN CapsPay.Tc_Timecard_Header tch WITH ( NOLOCK ) ON sheet.pay_sheet_id = tch.pay_sheet_id
                                                                   AND tch.is_deleted = 0
                                                                   AND tch.is_sick_time_processed = 0
	  LEFT JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id AND tcha.Is_Deleted=0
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

			INSERT INTO #zz_hourly_cards_list
            SELECT Timecard_Header_Id ,
                   Batch_Id ,
                   Client_Id ,Client_Sick_Time_Pool_Id,
                   Project_Id ,
                   Union_Local_Id ,
                   Eor_Employee_Id ,
                   Work_Start_Date ,
                   Work_End_Date ,
                   Schedule_Occupation_Id ,
                   Pay_Type_Code ,
                   Actual_Work_Hours ,
                   worked_hours ,
                   total_worked_hours ,
                   location_id ,
                   '' AS city ,
                   Zip ,
                   Work_State ,
                   Pay_Date ,
                   Timecard_Type_Id ,
                   is_worked_hours ,
                   woe_worked_hours ,
                   woe_total_worked_hours ,
                   is_exempt ,
                   is_adjustment ,
                   Rule_Id ,
                   client_sick_time_rule_id ,
                   client_employee_sick_time_accrual_id,Pool_Sick_Time_Accrual_Rule_Id,rehired_days,is_carry_on_rehire,is_void,Timecard_Header_Adjusted_From_Id,
				   Timecard_Gross_Id
            FROM   #zz_hourly_cards_list
            WHERE  Work_State = 'CA'
                   AND ISNULL(city, '') != ''
                   AND ISNULL(Client_Id, 0) != 10057;
				   
       -- Hard code for warner brothers
      UPDATE #zz_hourly_cards_list
      SET    city = ''
      WHERE  work_state = 'CA'
             AND client_id = 10057;
			 
	  SELECT tcg.Client_Id,tcg.Eor_Employee_Id,tcg.Work_State,tcg.Work_Start_Date,tcg.Work_End_Date,tcg.city,MAX(sickrule.effective_date) AS effective_date
	  INTO #tmp_sick_rule_effective_date
	  FROM #zz_hourly_cards_list tcg
	  INNER JOIN #tmp_sick_accrual_rule sickRule ON sickRule.state = tcg.Work_State
                                                    AND sickRule.is_deleted = 0
                                                    AND sickrule.is_active = 1
                                                    AND sickRule.city = COALESCE(tcg.city, '')
                                                    AND ((tcg.Client_Sick_Time_Pool_Id=sickrule.Client_Sick_Time_Pool_Id AND sickrule.Pool_Sick_Time_Accrual_Rule_Id IS NOT NULL) OR
													(tcg.Eor_Employee_Id = sickRule.eoremployeeid
                                                          AND tcg.Client_Id = sickRule.clientid
                                                          AND sickRule.client_employee_sick_time_accrual_id IS NOT NULL) -- Client emp sick rule
                                                          OR (tcg.Client_Id = sickRule.clientid
                                                              AND sickRule.client_sick_time_rule_id IS NOT NULL) -- Client sick rule
                                                          OR (sickRule.eoremployeeid IS NULL
                                                              AND sickRule.clientid IS NULL))-- Standard sick rule
	  WHERE tcg.Work_Start_Date>=sickrule.effective_date
	  GROUP BY tcg.Client_Id,tcg.Eor_Employee_Id,tcg.Work_State,tcg.city,tcg.Work_Start_Date,tcg.Work_End_Date
	  
	  UPDATE tcg SET tcg.Rule_Id=sickrule.rule_id,tcg.client_sick_time_rule_id=sickrule.client_sick_time_rule_id,tcg.client_employee_sick_time_accrual_id=sickrule.client_employee_sick_time_accrual_id,
	  tcg.Pool_Sick_Time_Accrual_Rule_Id=sickrule.Pool_Sick_Time_Accrual_Rule_Id,tcg.rehired_days=sickrule.rehired_days,
	  tcg.is_carry_on_rehire=sickrule.is_carry_on_rehire
	  FROM #zz_hourly_cards_list tcg
	  INNER JOIN #tmp_sick_accrual_rule sickRule ON sickRule.state = tcg.Work_State
                                                    AND sickRule.is_deleted = 0
                                                    AND sickrule.is_active = 1
                                                    AND sickRule.city = COALESCE(tcg.city, '')
													AND ISNULL(tcg.city,'')!=''
                                                    AND ((tcg.Client_Sick_Time_Pool_Id=sickrule.Client_Sick_Time_Pool_Id
													AND sickrule.Pool_Sick_Time_Accrual_Rule_Id IS NOT NULL) OR
													(tcg.Eor_Employee_Id = sickRule.eoremployeeid
                                                          AND tcg.Client_Id = sickRule.clientid
                                                          AND sickRule.client_employee_sick_time_accrual_id IS NOT NULL) -- Client emp sick rule
                                                          OR (tcg.Client_Id = sickRule.clientid
                                                              AND sickRule.client_sick_time_rule_id IS NOT NULL) -- Client sick rule
                                                          OR (sickRule.eoremployeeid IS NULL
                                                              AND sickRule.clientid IS NULL))-- Standard sick rule
	  INNER JOIN #tmp_sick_rule_effective_date sreff ON sreff.Client_Id = tcg.Client_Id AND sreff.Eor_Employee_Id = tcg.Eor_Employee_Id AND sreff.Work_State = tcg.Work_State AND sreff.city = tcg.city
	  AND sreff.effective_date=sickrule.effective_date AND sreff.Work_Start_Date = tcg.Work_Start_Date AND sreff.Work_End_Date = tcg.Work_End_Date
	  
	  UPDATE tcg SET tcg.Rule_Id=sickrule.rule_id,tcg.client_sick_time_rule_id=sickrule.client_sick_time_rule_id,tcg.client_employee_sick_time_accrual_id=sickrule.client_employee_sick_time_accrual_id,
	  tcg.Pool_Sick_Time_Accrual_Rule_Id=sickrule.Pool_Sick_Time_Accrual_Rule_Id,tcg.rehired_days=sickrule.rehired_days,
	  tcg.is_carry_on_rehire=sickrule.is_carry_on_rehire
	  FROM #zz_hourly_cards_list tcg
	  INNER JOIN #tmp_sick_accrual_rule sickRule ON sickRule.state = tcg.Work_State
                                                    AND sickRule.is_deleted = 0
                                                    AND sickrule.is_active = 1
                                                    AND sickRule.city = COALESCE(tcg.city, '')
													AND ISNULL(tcg.city,'')=''
                                                    AND ((tcg.Client_Sick_Time_Pool_Id=sickrule.Client_Sick_Time_Pool_Id
													AND sickrule.Pool_Sick_Time_Accrual_Rule_Id IS NOT NULL) OR
													(tcg.Eor_Employee_Id = sickRule.eoremployeeid
                                                          AND tcg.Client_Id = sickRule.clientid
                                                          AND sickRule.client_employee_sick_time_accrual_id IS NOT NULL) -- Client emp sick rule
                                                          OR (tcg.Client_Id = sickRule.clientid
                                                              AND sickRule.client_sick_time_rule_id IS NOT NULL) -- Client sick rule
                                                          OR (sickRule.eoremployeeid IS NULL
                                                              AND sickRule.clientid IS NULL))-- Standard sick rule
	  INNER JOIN #tmp_sick_rule_effective_date sreff ON sreff.Client_Id = tcg.Client_Id AND sreff.Eor_Employee_Id = tcg.Eor_Employee_Id AND sreff.Work_State = tcg.Work_State AND sreff.city = tcg.city
	  AND sreff.effective_date=sickrule.effective_date AND sreff.Work_Start_Date = tcg.Work_Start_Date AND sreff.Work_End_Date = tcg.Work_End_Date

	  UPDATE tcg SET tcg.is_void=1
	  FROM #zz_hourly_cards_list tcg
	  JOIN #zz_hourly_cards_list voidtcg ON tcg.Timecard_Header_Id=voidtcg.Timecard_Header_Adjusted_From_Id
	  WHERE voidtcg.is_void=1
	  
	  UPDATE tcg SET tcg.is_void=1
	  FROM #zz_hourly_cards_list tcg
	  JOIN #zz_hourly_cards_list voidtcg ON tcg.Timecard_Header_Id=voidtcg.Timecard_Header_Adjusted_From_Id
	  WHERE voidtcg.is_void=1
	  
      IF OBJECT_ID('tempdb..#tmp_final_data') IS NOT NULL
        DROP TABLE #tmp_final_data;

      SELECT DISTINCT
             t.timecard_header_id,
             t.batch_id,
             t.client_id,t.Client_Sick_Time_Pool_Id,
             t.project_id,
             t.union_local_id,
             t.eor_employee_id,t.Work_State,t.city,
             t.work_start_date,
             t.work_end_date,
               CASE WHEN t.is_void=0 THEN ISNULL(
                         LAG(t.Work_End_Date) OVER ( PARTITION BY IIF(Client_Sick_Time_Pool_Id IS NOT NULL, 1, t.Client_Id),t.Eor_Employee_Id,t.Work_State,t.city
                                                   ORDER BY t.Work_End_Date
                                                 )  ,
                         t.Work_Start_Date
                     ) ELSE NULL END AS prev_work_end_date ,
               CASE WHEN t.is_void=0 THEN DATEDIFF(
                           DAY ,
                            ISNULL(
                                     LAG(t.Work_End_Date) OVER ( PARTITION BY IIF(Client_Sick_Time_Pool_Id IS NOT NULL, 1, t.Client_Id),t.Eor_Employee_Id,t.Work_State,t.city
                                                               ORDER BY t.Work_End_Date
                                                             ) ,
                                     t.Work_Start_Date
                                 ) ,
                           t.Work_Start_Date
                       ) ELSE NULL END  AS daysgap ,
               ROW_NUMBER() OVER ( PARTITION BY IIF(Client_Sick_Time_Pool_Id IS NOT NULL, 1, t.Client_Id),t.Eor_Employee_Id,t.Work_State,t.city
                                   ORDER BY t.Work_End_Date
                                 ) AS rownum ,
			 t.Rule_Id,
			 t.client_sick_time_rule_id,
			 t.client_employee_sick_time_accrual_id,
			 t.Pool_Sick_Time_Accrual_Rule_Id,t.is_void,t.Timecard_Gross_Id
      INTO   #tmp_final_prev_daysgap
      FROM   #zz_hourly_cards_list t
	  WHERE t.is_void=0
	  
	  
      SELECT DISTINCT
             t.timecard_header_id,
             t.batch_id,
             t.client_id,t.Client_Sick_Time_Pool_Id,
             t.project_id,
             t.union_local_id,
             t.eor_employee_id,
             t.work_start_date,
             t.work_end_date,
               dg.prev_work_end_date AS prev_work_end_date ,
               dg.daysgap  AS daysgap ,
               dg.rownum AS rownum ,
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
			 t.rehired_days AS rehired_days,
			 t.is_carry_on_rehire AS is_carry_on_rehire,
             0 AS is_delete,
			 t.Rule_Id,
			 t.client_sick_time_rule_id,
			 t.client_employee_sick_time_accrual_id,
			 t.Pool_Sick_Time_Accrual_Rule_Id,t.is_void
      INTO   #tmp_final_data
      FROM   #zz_hourly_cards_list t
	  LEFT JOIN #tmp_final_prev_daysgap dg ON dg.Timecard_Gross_Id = t.Timecard_Gross_Id
	  AND dg.Eor_Employee_Id = t.Eor_Employee_Id AND dg.Client_Id = t.Client_Id AND t.Work_State=dg.Work_State AND dg.city = t.city
	  
      IF OBJECT_ID('tempdb..#empmaxrecord') IS NOT NULL
        DROP TABLE #empmaxrecord;

      SELECT mr.eor_employee_id,mr.Client_Sick_Time_Pool_Id,mr.Client_Id,mr.Work_State,mr.city,
             t.rownum
      INTO   #empmaxrecord
      FROM   #tmp_final_data t
      JOIN   (SELECT eor_employee_id,ISNULL(Client_Sick_Time_Pool_Id,0) AS Client_Sick_Time_Pool_Id,IIF(Client_Sick_Time_Pool_Id IS NOT NULL, 0, Client_Id) AS Client_Id,Work_State,city,
                     MAX(rownum) AS maxrownum
              FROM   #tmp_final_data
              GROUP  BY ISNULL(Client_Sick_Time_Pool_Id,0),
               eor_employee_id,IIF(Client_Sick_Time_Pool_Id IS NOT NULL, 0, Client_Id),Work_State,city) AS mr ON mr.eor_employee_id = t.eor_employee_id
			   AND ISNULL(mr.Client_Id,0) = IIF(t.Client_Sick_Time_Pool_Id IS NOT NULL, 0, t.Client_Id) AND ISNULL(mr.Client_Sick_Time_Pool_Id,0) = ISNULL(t.Client_Sick_Time_Pool_Id,0) AND mr.Work_State = t.Work_State AND t.city=mr.city
      WHERE  t.daysgap >= t.rehired_days
             AND t.is_carry_on_rehire = 1
             AND t.rehired_days > 0
             AND t.is_worked_hours = 1;
			 	 
      UPDATE T
      SET    t.is_delete = 1
      FROM   #tmp_final_data t
             INNER JOIN #empmaxrecord e ON t.eor_employee_id = e.eor_employee_id
			 AND e.Client_Id = IIF(t.Client_Sick_Time_Pool_Id IS NOT NULL,0,t.Client_Id) AND e.Work_State = t.Work_State AND e.city = t.city AND ISNULL(e.Client_Sick_Time_Pool_Id,0) = ISNULL(t.Client_Sick_Time_Pool_Id,0)
      WHERE  T.rownum < e.rownum;
	  
      IF OBJECT_ID('tempdb..#zz_hourly_cards_list_final') IS NOT NULL
        DROP TABLE #zz_hourly_cards_list_final;
		
      SELECT     
                 t1.client_id,t1.Client_Sick_Time_Pool_Id,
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
                 t1.rule_id,t1.client_sick_time_rule_id,t1.client_employee_sick_time_accrual_id,t1.Pool_Sick_Time_Accrual_Rule_Id
      INTO       #zz_hrc_list_final
      FROM       #tmp_final_data t1
      WHERE      t1.is_delete = 0
	  
      SELECT t1.client_id,t1.Client_Sick_Time_Pool_Id,
             t1.eor_employee_id,
             MIN(t1.work_start_date) AS work_start_date,
             MAX(t1.work_end_date) AS work_end_date,
             SUM(total_worked_hours) AS total_worked_hours,
             SUM(worked_hours) AS worked_hours,
             SUM(sick_time_applied_hours) AS sick_time_applied_hours,
             t1.work_state,
             ISNULL(t1.city,'') AS city,
             MAX(t1.pay_date) AS pay_date,
			 t1.Rule_Id,t1.client_sick_time_rule_id,t1.client_employee_sick_time_accrual_id,t1.Pool_Sick_Time_Accrual_Rule_Id			 
      INTO   #zz_hourly_cards_list_final
      FROM   #zz_hrc_list_final t1
      GROUP  BY
        t1.client_id,t1.Client_Sick_Time_Pool_Id,
        t1.eor_employee_id,
        t1.work_state,
        ISNULL(t1.city,''),t1.Rule_Id,t1.client_sick_time_rule_id,t1.client_employee_sick_time_accrual_id,t1.Pool_Sick_Time_Accrual_Rule_Id
		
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
                                    tcf.eor_employee_id,tcf.Rule_Id,
                                    MAX(tcf.work_end_date) AS Work_End_Date
                         FROM       #tmp_final_data tcf
                         LEFT JOIN  CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tcf.timecard_header_id
                                                                                  AND tcha.is_deleted = 0
                         WHERE      ISNULL(tcha.is_negative_adjustment, 0) = 0
                         GROUP      BY
                          tcf.client_id,
                          tcf.eor_employee_id,
                          tcf.Rule_Id) AS a ON a.client_id = zf.client_id
                                            AND a.eor_employee_id = zf.eor_employee_id
											AND a.Rule_Id = zf.Rule_Id;
        END;

      SET @V_Week_number = (SELECT DATEPART(wk, (SELECT MIN(pay_date)
                                                 FROM   #zz_hourly_cards_list_final)));

      SELECT MIN(wdata.first_worked_date) AS work_start_date,
             wdata.eor_employee_id,
             wdata.client_id,fdata.Client_Sick_Time_Pool_Id,
             wdata.Rule_Id,wdata.Work_State,fdata.city
      INTO   #tmp_prev_work_start_date
      FROM   CapsPay.Sick_Time_Accrual_Caps_Weekly_Data wdata
      JOIN   #zz_hourly_cards_list_final fdata ON wdata.eor_employee_id = fdata.eor_employee_id
                                                  AND wdata.client_id = fdata.client_id
												  AND fdata.Work_State = wdata.Work_State AND fdata.city = wdata.City
                                                  AND wdata.is_deleted = 0
      GROUP  BY
        wdata.eor_employee_id,
        wdata.client_id,fdata.Client_Sick_Time_Pool_Id,
        wdata.Rule_Id,wdata.Work_State,fdata.city

      SELECT MIN(wdata.first_worked_date) AS work_start_date,
             wdata.eor_employee_id,
             fdata.Client_Sick_Time_Pool_Id,
             wdata.Rule_Id,fdata.Work_State,fdata.city
      INTO   #tmp_prev_work_start_date_pool
      FROM   CapsPay.Sick_Time_Accrual_Caps_Weekly_Data wdata
	  INNER JOIN CapsPay.Cl_Client cl ON cl.Client_Id = wdata.Client_Id AND cl.Is_Deleted=0
      JOIN   #zz_hourly_cards_list_final fdata ON wdata.eor_employee_id = fdata.eor_employee_id
                                                  AND cl.Client_Sick_Time_Pool_Id = fdata.Client_Sick_Time_Pool_Id
												  AND fdata.Work_State = wdata.Work_State AND fdata.city = wdata.City
                                                  AND wdata.is_deleted = 0
      GROUP  BY
        wdata.eor_employee_id,
        fdata.Client_Sick_Time_Pool_Id,
        wdata.Rule_Id,fdata.Work_State,fdata.city
		
		
      UPDATE Pws
      SET    pws.work_start_date = fempwd.work_start_date
      FROM   (SELECT client_id,eor_employee_id,work_state,city,MIN(work_start_date) AS work_start_date,MAX(work_end_date) AS work_end_date
			 FROM #first_work_date_empwd
			 GROUP BY client_id,eor_employee_id,work_state,city) fempwd
             JOIN #tmp_prev_work_start_date pws ON fempwd.client_id = pws.client_id
                                                   AND fempwd.eor_employee_id = pws.eor_employee_id
												   AND fempwd.work_state=pws.Work_State
												   AND ISNULL(fempwd.city,'')=ISNULL(pws.city,'')
      WHERE  Pws.work_start_date != fempwd.work_start_date

      SELECT client_id,Client_Sick_Time_Pool_Id,
             eor_employee_id,Pool_Sick_Time_Accrual_Rule_Id,client_employee_sick_time_accrual_id,client_sick_time_rule_id,rule_id,
             work_state,
             ISNULL(city,'') AS city,
             SUM(a.numberofworkdays) AS numberOfWorkDays,
             SUM(totalnumberofworkdays) AS totalNumberOfWorkDays,SUM(Sick_Time_Hours) AS total_worked_hours
      INTO   #empdays
      FROM   (SELECT client_id,Client_Sick_Time_Pool_Id,
                     eor_employee_id,Pool_Sick_Time_Accrual_Rule_Id,client_employee_sick_time_accrual_id,client_sick_time_rule_id,rule_id,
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
                     totalnumberofworkdays AS totalNumberOfWorkDays,Sick_Time_Hours,
                     work_state,
                     city
              FROM   #employee_work_days_final
              WHERE  is_deleted = 0) AS a
      GROUP  BY
        client_id,Client_Sick_Time_Pool_Id,
        eor_employee_id,
        work_state,
        city,Pool_Sick_Time_Accrual_Rule_Id,client_employee_sick_time_accrual_id,client_sick_time_rule_id,rule_id
		
		UPDATE empd SET empd.totalNumberOfWorkDays=a.totalNumberOfWorkDays,empd.total_worked_hours=a.total_worked_hours
		FROM #empdays empd
		JOIN (SELECT client_id,eor_employee_id,rule_id,work_state,city,SUM(totalNumberOfWorkDays) AS totalNumberOfWorkDays,SUM(total_worked_hours) AS total_worked_hours
		FROM #empdays
		GROUP BY client_id,eor_employee_id,rule_id,work_state,city) a ON empd.eor_employee_id=a.eor_employee_id AND empd.client_id=a.client_id
		/*
		/*this condition is failing when work dates prior to effective date, so switching to work_state and city join*/
		AND empd.rule_id=a.rule_id*/
		AND empd.work_state=a.work_state
		AND empd.city=a.city
		
      SELECT     DISTINCT
                 t1.client_id,t1.Client_Sick_Time_Pool_Id,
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
                 COALESCE(t3.total_worked_hours,0) AS total_worked_hours,
                 CONVERT(DATE, NULL) AS Rehired_Date,
				 t1.rule_id,t1.client_sick_time_rule_id,t1.client_employee_sick_time_accrual_id,t1.Pool_Sick_Time_Accrual_Rule_Id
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
                                                      AND prev.Rule_Id = t1.Rule_Id
      LEFT JOIN  #empdays t3 ON t3.client_id = t1.client_id
                                AND t3.eor_employee_id = t1.eor_employee_id	
                                AND t1.work_state = t3.work_state
                                AND ISNULL(t1.city, '') = ISNULL(t3.city, '')
								AND ISNULL(t1.Pool_Sick_Time_Accrual_Rule_Id,0)=ISNULL(t3.Pool_Sick_Time_Accrual_Rule_Id,0)
								AND ISNULL(t1.client_employee_sick_time_accrual_id,0)=ISNULL(t3.client_employee_sick_time_accrual_id,0)
								AND ISNULL(t1.client_sick_time_rule_id,0)=ISNULL(t3.client_sick_time_rule_id,0)
								AND t1.Rule_Id=t3.Rule_Id
      WHERE      ee.is_deleted = 0;
	  

	  UPDATE twfd SET twfd.first_worked_date=COALESCE(prevpool.work_start_date,fwdpool.Work_Start_Date, twfd.first_worked_date)
	  FROM #tmp_weekly_final_data twfd
	  LEFT JOIN #tmp_prev_work_start_date prevpool ON prevpool.Eor_Employee_Id = twfd.Eor_Employee_Id and prevpool.Client_Id=twfd.Client_Id	  
	  AND prevpool.Work_State = twfd.Work_State AND prevpool.city = twfd.city
	  LEFT JOIN (SELECT client_id,eor_employee_id,work_state,city,MIN(work_start_date) AS work_start_date,MAX(work_end_date) AS work_end_date
			 FROM #first_work_date_empwd
			 GROUP BY client_id,eor_employee_id,work_state,city) fwdpool ON fwdpool.eor_employee_id=twfd.Eor_Employee_Id AND fwdpool.Client_Id=twfd.Client_Id
	  AND fwdpool.Work_State = twfd.Work_State AND fwdpool.city = twfd.city

	  UPDATE twfd SET twfd.first_worked_date=COALESCE(prevpool.work_start_date,fwdpool.Work_Start_Date,twfd.first_worked_date)
	  FROM #tmp_weekly_final_data twfd
	  LEFT JOIN #tmp_prev_work_start_date_pool prevpool ON prevpool.Eor_Employee_Id = twfd.Eor_Employee_Id and prevpool.Client_Sick_Time_Pool_Id=twfd.Client_Sick_Time_Pool_Id	  
	  AND prevpool.Work_State = twfd.Work_State AND prevpool.city = twfd.city
	  LEFT JOIN #first_work_date_empwd_pool fwdpool ON fwdpool.eor_employee_id=twfd.Eor_Employee_Id AND fwdpool.Client_Sick_Time_Pool_Id=twfd.Client_Sick_Time_Pool_Id
	  AND fwdpool.Work_State = twfd.Work_State AND fwdpool.city = twfd.city
	  
      UPDATE Rg
      SET    rg.first_start_date = zf.work_start_date,
             rg.dg = ISNULL(DATEDIFF(DAY, Rg.last_worked_date, zf.work_start_date), 1)
      FROM   #tmp_for_rehiregapcheck rg
             JOIN #zz_hourly_cards_list_final zf ON zf.client_id = rg.client_id
                                                    AND zf.eor_employee_id = rg.eor_employee_id
													AND rg.rule_id=zf.Rule_Id
      WHERE  YEAR(first_start_date) != (SELECT CASE
                                                 WHEN iteration = 1
                                                      AND prev_data = 1 THEN
                                                   preyear
                                                 ELSE
                                                   curyear
                                               END
                                        FROM   #tmpyear);

      UPDATE Rg
      SET    rg.first_start_date = zf.work_start_date,
             rg.dg = ISNULL(DATEDIFF(DAY, Rg.last_worked_date, zf.work_start_date), 1)
      FROM   #tmp_for_rehiregapcheck_pool rg
             JOIN (SELECT Client_Sick_Time_Pool_Id,Eor_Employee_Id,Rule_Id,MIN(work_start_date) AS work_start_date
			 FROM #zz_hourly_cards_list_final
			 GROUP BY Client_Sick_Time_Pool_Id,Eor_Employee_Id,Rule_Id) zf ON zf.Client_Sick_Time_Pool_Id=rg.Client_Sick_Time_Pool_Id
                                                    AND zf.eor_employee_id = rg.eor_employee_id
													AND rg.rule_id=zf.Rule_Id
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
                      sw.rule_id,
                      MAX(sw.last_worked_date) AS Last_Worked_Date
               FROM   CapsPay.Sick_Time_Accrual_Caps_Weekly_Data sw
               JOIN   #tmp_for_rehiregapcheck rg ON rg.client_id = sw.client_id
                                                    AND rg.eor_employee_id = sw.eor_employee_id
                                                    AND rg.rule_id = sw.rule_id
               GROUP  BY
                sw.client_id,
                sw.eor_employee_id,
                sw.rule_id)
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
				   /*below logic not working when employee worked in multiple years and processed all batches same time. 
					 PYC coming up incorrect, because of incorrect last worked date, rehire is being applied.
                            AND NOT EXISTS (SELECT 1
                                          FROM   #tmpyear
                                          WHERE  iteration = 1
                                                 AND prev_data = 1)*/) AS a ON org.client_id = a.client_id
                                                                             AND org.eor_employee_id = a.eor_employee_id
                                                                             AND org.rule_id = a.rule_id;
; WITH lwdpoolcheck_pool
           AS (SELECT cl.Client_Sick_Time_Pool_Id,
                      sw.eor_employee_id,
                      sw.rule_id,
                      MAX(sw.last_worked_date) AS Last_Worked_Date
               FROM   CapsPay.Sick_Time_Accrual_Caps_Weekly_Data sw
			   JOIN CapsPay.Cl_Client cl ON cl.Client_Id = sw.Client_Id AND cl.Is_Deleted=0
               JOIN   #tmp_for_rehiregapcheck_pool rg ON rg.Client_Sick_Time_Pool_Id = cl.Client_Sick_Time_Pool_Id
                                                    AND rg.eor_employee_id = sw.eor_employee_id
                                                    AND rg.rule_id = sw.rule_id
               GROUP  BY
                cl.Client_Sick_Time_Pool_Id,
                sw.eor_employee_id,
                sw.rule_id)
      UPDATE Org
      SET    org.last_worked_date = a.last_worked_date,
             org.dg = ISNULL(DATEDIFF(DAY, a.last_worked_date, Org.first_start_date), 1)
      FROM   #tmp_for_rehiregapcheck_pool org
             JOIN (SELECT sw.Client_Sick_Time_Pool_Id,
                          sw.eor_employee_id,
                          sw.rule_id,
                          sw.last_worked_date AS Last_Worked_Date
                   FROM   lwdpoolcheck_pool sw
                   JOIN   #tmp_for_rehiregapcheck_pool rg ON rg.Client_Sick_Time_Pool_Id = sw.Client_Sick_Time_Pool_Id
                                                        AND rg.eor_employee_id = sw.eor_employee_id
                                                        AND rg.rule_id = sw.rule_id
                   WHERE  sw.last_worked_date != rg.last_worked_date
				   /*below logic not working when employee worked in multiple years and processed all batches same time. 
					 PYC coming up incorrect, because of incorrect last worked date, rehire is being applied.
                            AND NOT EXISTS (SELECT 1
                                          FROM   #tmpyear
                                          WHERE  iteration = 1
                                                 AND prev_data = 1)*/) AS a ON org.Client_Sick_Time_Pool_Id = a.Client_Sick_Time_Pool_Id
                                                                             AND org.eor_employee_id = a.eor_employee_id
                                                                             AND org.rule_id = a.rule_id;

      UPDATE Wf
      SET    wf.first_worked_date = fempwd.work_start_date
      FROM   #tmp_weekly_final_data wf
             JOIN (SELECT client_id,eor_employee_id,work_state,city,MIN(work_start_date) AS work_start_date,MAX(work_end_date) AS work_end_date
			 FROM #first_work_date_empwd
			 GROUP BY client_id,eor_employee_id,work_state,city) AS fempwd ON fempwd.client_id = wf.client_id
                                                   AND wf.eor_employee_id = fempwd.eor_employee_id
                                                   AND fempwd.Work_State = wf.Work_State AND fempwd.city = wf.city AND wf.Client_Sick_Time_Pool_Id IS NULL
												   WHERE EXISTS (SELECT 1
												   FROM #employee_work_days_final empdf
												   WHERE empdf.eor_employee_id=fempwd.eor_employee_id
												   AND wf.Work_State=empdf.work_state AND ISNULL(wf.city,'')=ISNULL(empdf.city,'')
												   AND empdf.client_id=wf.client_id
												   AND empdf.timecard_header_adjusted_from_id IS NOT NULL)
												   
      IF OBJECT_ID('tempdb..#tmp_sick_time_accrual_caps_weekly_data') IS NOT NULL
        DROP TABLE #tmp_sick_time_accrual_caps_weekly_data
	SELECT *
	INTO       #tmp_sick_time_accrual_caps_weekly_data
	FROM (
      SELECT     t1.client_id,
                 t1.eor_employee_id,
                 t1.work_state,
                 t1.city as city,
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
                 t1.rule_id,t1.client_sick_time_rule_id,t1.client_employee_sick_time_accrual_id,t1.Pool_Sick_Time_Accrual_Rule_Id,Client_Sick_Time_Pool_Id
      FROM       #tmp_weekly_final_data t1) AS a
			 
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
                   total_worked_days,Rule_Id,Client_Sick_Time_Rule_Id,Client_Employee_Sick_Time_Accrual_Id,Pool_Sick_Time_Accrual_Rule_Id,Client_Sick_Time_Pool_Id)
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
             totalnumberofworkdays,Rule_Id,client_sick_time_rule_id,client_employee_sick_time_accrual_id,Pool_Sick_Time_Accrual_Rule_Id,Client_Sick_Time_Pool_Id
      FROM   #tmp_sick_time_accrual_caps_weekly_data;
  END;

