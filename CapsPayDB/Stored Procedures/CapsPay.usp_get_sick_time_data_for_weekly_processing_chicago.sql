SET QUOTED_IDENTIFIER ON;

GO

SET ANSI_NULLS ON;
GO

CREATE PROCEDURE [CapsPay].[usp_get_sick_time_data_for_weekly_processing_chicago] @P_Invoice_Group_Ids VARCHAR(MAX),
																				  @P_User_Id  INT,
                                          @P_Is_Reversal BIT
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

      IF OBJECT_ID('tempdb..#zz_hourly_cards_list') IS NOT NULL
        DROP TABLE #zz_hourly_cards_list;

      SELECT     tcg.timecard_header_id,
                 tch.batch_id,
                 cpl.client_id,
                 cl.client_sick_time_pool_id,
                 pb.project_id,
                 tcg.union_local_id,
                 sheet.eor_employee_id,
                 tcg.work_start_date,
                 tcg.work_end_date,
                 tcg.schedule_occupation_id,
                 tcg.pay_type_code,
                 tcg.actual_work_hours * CASE WHEN @P_Is_Reversal = 1 THEN -1 ELSE 1 END AS actual_work_hours ,
                 CASE
                   WHEN EXISTS(SELECT 1
                               FROM   #tmp_sick_accrual_rule sickRule
							   --LEFT JOIN #Sick_Time_City_Zip_Code_Mapping sickzip ON sickzip.sick_rule_id=sickRule.rule_id AND sickzip.is_deleted=0
                               WHERE  sickRule.state = tcg.work_state
                                      AND sickRule.is_deleted = 0
                                      AND sickrule.is_active = 1
                                      --AND (sickzip.state IS NULL OR sickRule.city = COALESCE(map.city, ''))
                                      AND ((sheet.client_id = sickrule.clientid
                                            AND sickrule.pool_sick_time_accrual_rule_id IS NOT NULL)
                                            OR (sheet.eor_employee_id = sickRule.eoremployeeid
                                                AND sheet.client_id = sickRule.clientid
                                                AND sickRule.client_employee_sick_time_accrual_id IS NOT NULL) -- Client emp sick rule
                                            OR (sheet.client_id = sickRule.clientid
                                                AND sickRule.client_sick_time_rule_id IS NOT NULL) -- Client sick rule
                                            OR (sickRule.eoremployeeid IS NULL
                                                AND sickRule.clientid IS NULL))
                                      AND tcg.work_start_date >= sickRule.effective_date) THEN
                     tcg.sick_time_hours
                   ELSE
                     0
                 END * CASE WHEN @P_Is_Reversal = 1 THEN -1 ELSE 1 END  AS worked_hours,
                 --CASE
                 --  WHEN (tcg.work_start_date >= sickRule.effective_date) THEN
                 --    tcg.sick_time_hours
                 --  ELSE
                 --    0
                 --END AS worked_hours,
                 tcg.sick_time_hours AS total_worked_hours,
                 COALESCE(tcg.location_id, tch.location_id) AS location_id,
                 'Chicago' AS city,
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
                 NULL AS rehired_days,
                 NULL AS is_carry_on_rehire,
                 isnull(tcha.is_negative_adjustment, 0) AS is_void,
                 tch.timecard_header_adjusted_from_id,
                 tcg.timecard_gross_id,
				 CONVERT(VARCHAR(10),NULL) AS pay_type,
				 CONVERT(VARCHAR(100), 'IL CHICAGO PAID LEAVE') AS rule_name
      INTO       #zz_hourly_cards_list
      FROM       #tmp_paysheet sheet
      INNER JOIN CapsPay.Tc_Timecard_Header tch WITH ( NOLOCK ) ON sheet.pay_sheet_id = tch.pay_sheet_id
                                                                   AND tch.is_deleted = 0
                                                                   AND tch.is_sick_time_processed = 0
      LEFT JOIN  CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                               AND tcha.is_deleted = 0
      INNER JOIN CapsPay.tc_timecard_gross tcg WITH ( NOLOCK ) ON tcg.timecard_header_id = tch.timecard_header_id
                                                                  AND tcg.is_deleted = 0 --AND tcg.Work_State='CA'
      INNER JOIN CapsPay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                        AND pb.is_deleted = 0
      INNER JOIN CapsPay.Cl_Project cpl ON cpl.project_id = pb.project_id
                                           AND cpl.is_deleted = 0
      INNER JOIN CapsPay.Cl_Project_Location loc WITH ( NOLOCK ) ON loc.project_location_id = COALESCE(tcg.project_location_id, tch.project_location_id)
                                                                    AND loc.is_deleted = 0
	INNER JOIN CapsPay.Su_Location suloc ON suloc.Location_Id = loc.Location_Id AND suloc.Is_Deleted=0
	--AND suloc.Loc_Code='CA-WEHO'
      INNER JOIN CapsPay.Pr_Pay_Type pt WITH ( NOLOCK ) ON pt.pay_type_id = tcg.pay_type_id
                                                           AND pt.is_deleted = 0
      INNER JOIN CapsPay.Em_Occupation eo WITH ( NOLOCK ) ON eo.occupation_id = tch.occupation_id
                                                             AND eo.is_deleted = 0
      INNER JOIN CapsPay.Hg_Schedule_Occupation hso WITH ( NOLOCK ) ON hso.schedule_occupation_id = COALESCE(tcg.schedule_occupation_id, eo.schedule_occupation_id)
	  --AND loc.Zip IN (/*'90038',*/'90046','90048','90069')
      INNER JOIN  #Sick_Time_City_Zip_Code_Mapping map WITH ( NOLOCK ) ON map.state = loc.state
                                                                                AND loc.zip BETWEEN map.zip_from AND map.zip_to
                                                                                AND (tcg.work_start_date >= map.effective_date)
																				AND map.is_deleted=0
      INNER JOIN #tmp_main_sick_accrual_rule sr ON map.sick_rule_id=sr.Rule_Id AND sr.Rule_Name='IL CHICAGO PAID LEAVE'	                                                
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
                                          AND is_deleted = 0);

      INSERT INTO #zz_hourly_cards_list
      SELECT     tcg.timecard_header_id,
                 tch.batch_id,
                 cpl.client_id,
                 cl.client_sick_time_pool_id,
                 pb.project_id,
                 tcg.union_local_id,
                 sheet.eor_employee_id,
                 tcg.work_start_date,
                 tcg.work_end_date,
                 tcg.schedule_occupation_id,
                 tcg.pay_type_code,
                 tcg.actual_work_hours * CASE WHEN @P_Is_Reversal = 1 THEN -1 ELSE 1 END AS actual_work_hours ,
                 CASE
                   WHEN EXISTS(SELECT 1
                               FROM   #tmp_sick_accrual_rule sickRule
							   --LEFT JOIN #Sick_Time_City_Zip_Code_Mapping sickzip ON sickzip.sick_rule_id=sickRule.rule_id AND sickzip.is_deleted=0
                               WHERE  sickRule.state = tcg.work_state
                                      AND sickRule.is_deleted = 0
                                      AND sickrule.is_active = 1
                                      --AND (sickzip.state IS NULL OR sickRule.city = COALESCE(map.city, ''))
                                      AND ((sheet.client_id = sickrule.clientid
                                            AND sickrule.pool_sick_time_accrual_rule_id IS NOT NULL)
                                            OR (sheet.eor_employee_id = sickRule.eoremployeeid
                                                AND sheet.client_id = sickRule.clientid
                                                AND sickRule.client_employee_sick_time_accrual_id IS NOT NULL) -- Client emp sick rule
                                            OR (sheet.client_id = sickRule.clientid
                                                AND sickRule.client_sick_time_rule_id IS NOT NULL) -- Client sick rule
                                            OR (sickRule.eoremployeeid IS NULL
                                                AND sickRule.clientid IS NULL))
                                      AND tcg.work_start_date >= sickRule.effective_date) THEN
                     tcg.sick_time_hours
                   ELSE
                     0
                 END * CASE WHEN @P_Is_Reversal = 1 THEN -1 ELSE 1 END AS worked_hours,
                 COALESCE(tcg.sick_time_hours, 0) AS total_worked_hours,
                 COALESCE(tcg.location_id, tch.location_id) AS location_id,
                 'Chicago' AS city,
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
                 NULL AS rehired_days,
                 NULL AS is_carry_on_rehire,
                 isnull(tcha.is_negative_adjustment, 0) AS is_void,
                 tch.timecard_header_adjusted_from_id,
                 tcg.timecard_gross_id,
				 CONVERT(VARCHAR(10),NULL) AS pay_type,
				 CONVERT(VARCHAR(100), 'IL CHICAGO PAID LEAVE') AS rule_name
      FROM       #tmp_paysheet sheet
      INNER JOIN CapsPay.Tc_Timecard_Header tch WITH ( NOLOCK ) ON sheet.pay_sheet_id = tch.pay_sheet_id
                                                                   AND tch.is_deleted = 0
                                                                   AND tch.is_sick_time_processed = 0
      LEFT JOIN  CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                               AND tcha.is_deleted = 0
      INNER JOIN CapsPay.tc_timecard_gross tcg WITH ( NOLOCK ) ON tcg.timecard_header_id = tch.timecard_header_id
                                                                  AND tcg.is_deleted = 0 --AND tcg.Work_State='CA'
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
	INNER JOIN CapsPay.Su_Location suloc ON suloc.Location_Id = loc.Location_Id AND suloc.Is_Deleted=0
	--AND suloc.Loc_Code='CA-WEHO'
      INNER JOIN CapsPay.Pr_Pay_Type pt WITH ( NOLOCK ) ON pt.pay_type_id = tcg.pay_type_id
                                                           AND pt.is_deleted = 0
      INNER JOIN CapsPay.Em_Occupation eo WITH ( NOLOCK ) ON eo.occupation_id = tch.occupation_id
                                                             AND eo.is_deleted = 0
      INNER JOIN CapsPay.Hg_Schedule_Occupation hso WITH ( NOLOCK ) ON hso.schedule_occupation_id = COALESCE(tcg.schedule_occupation_id, eo.schedule_occupation_id)
                                                                       AND hso.is_deleted = 0
																	   --AND loc.Zip IN (/*'90038'*/'90046','90048','90069')
      INNER JOIN  #Sick_Time_City_Zip_Code_Mapping map WITH ( NOLOCK ) ON map.state = loc.state
                                                                                AND loc.zip BETWEEN map.zip_from AND map.zip_to
                                                                                AND (tcg.work_start_date >= map.effective_date)
																				AND map.is_deleted=0
      INNER JOIN #tmp_main_sick_accrual_rule sr ON map.sick_rule_id=sr.Rule_Id AND sr.Rule_Name='IL CHICAGO PAID LEAVE'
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
                                          AND is_deleted = 0);

      INSERT INTO #zz_hourly_cards_list
      SELECT     tcg.timecard_header_id,
                 tch.batch_id,
                 cpl.client_id,
                 cl.client_sick_time_pool_id,
                 pb.project_id,
                 tcg.union_local_id,
                 sheet.eor_employee_id,
                 tcg.work_start_date,
                 tcg.work_end_date,
                 tcg.schedule_occupation_id,
                 tcg.pay_type_code,
                 tcg.actual_work_hours * CASE WHEN @P_Is_Reversal = 1 THEN -1 ELSE 1 END AS actual_work_hours ,
                 CASE
                   WHEN EXISTS(SELECT 1
                               FROM   #tmp_sick_accrual_rule sickRule
							   --LEFT JOIN #Sick_Time_City_Zip_Code_Mapping sickzip ON sickzip.sick_rule_id=sickRule.rule_id AND sickzip.is_deleted=0
                               WHERE  sickRule.state = tcg.work_state
                                      AND sickRule.is_deleted = 0
                                      AND sickrule.is_active = 1
                                      --AND (sickzip.state IS NULL OR sickRule.city = COALESCE(map.city, ''))
                                      AND ((sheet.client_id = sickrule.clientid
                                            AND sickrule.pool_sick_time_accrual_rule_id IS NOT NULL)
                                            OR (sheet.eor_employee_id = sickRule.eoremployeeid
                                                AND sheet.client_id = sickRule.clientid
                                                AND sickRule.client_employee_sick_time_accrual_id IS NOT NULL) -- Client emp sick rule
                                            OR (sheet.client_id = sickRule.clientid
                                                AND sickRule.client_sick_time_rule_id IS NOT NULL) -- Client sick rule
                                            OR (sickRule.eoremployeeid IS NULL
                                                AND sickRule.clientid IS NULL))
                                      AND tcg.work_start_date >= sickRule.effective_date) THEN
                     tcg.sick_time_hours
                   ELSE
                     0
                 END,
                 CASE WHEN @P_Is_Reversal = 1 THEN -1 ELSE 1 END AS worked_hours,
                 tcg.sick_time_hours AS total_worked_hours,
                 COALESCE(tcg.location_id, tch.location_id) AS location_id,
                 'Chicago' AS city,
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
                 NULL AS rehired_days,
                 NULL AS is_carry_on_rehire,
                 isnull(tcha.is_negative_adjustment, 0) AS is_void,
                 tch.timecard_header_adjusted_from_id,
                 tcg.timecard_gross_id,
				 pt.pay_type,
				CONVERT(VARCHAR(100), 'IL CHICAGO PAID LEAVE') AS rule_name
      FROM       #tmp_paysheet sheet
      INNER JOIN CapsPay.Tc_Timecard_Header tch WITH ( NOLOCK ) ON sheet.pay_sheet_id = tch.pay_sheet_id
                                                                   AND tch.is_deleted = 0
                                                                   AND tch.is_sick_time_processed = 0
      LEFT JOIN  CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                               AND tcha.is_deleted = 0
      INNER JOIN CapsPay.tc_timecard_gross tcg WITH ( NOLOCK ) ON tcg.timecard_header_id = tch.timecard_header_id
                                                                  AND tcg.is_deleted = 0 --AND tcg.Work_State='CA'
      INNER JOIN CapsPay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                        AND pb.is_deleted = 0
      INNER JOIN CapsPay.Cl_Project cpl ON cpl.project_id = pb.project_id
                                           AND cpl.is_deleted = 0
      INNER JOIN CapsPay.Cl_Project_Location loc WITH ( NOLOCK ) ON loc.project_location_id = COALESCE(tcg.project_location_id, tch.project_location_id)
                                                                    AND loc.is_deleted = 0
	INNER JOIN CapsPay.Su_Location suloc ON suloc.Location_Id = loc.Location_Id AND suloc.Is_Deleted=0
	--AND suloc.Loc_Code='CA-WEHO'
      INNER JOIN CapsPay.Pr_Pay_Type pt WITH ( NOLOCK ) ON pt.pay_type_id = tcg.pay_type_id
                                                           AND pt.is_deleted = 0
      INNER JOIN CapsPay.Em_Occupation eo WITH ( NOLOCK ) ON eo.occupation_id = tch.occupation_id
                                                             AND eo.is_deleted = 0
      INNER JOIN CapsPay.Hg_Schedule_Occupation hso WITH ( NOLOCK ) ON hso.schedule_occupation_id = COALESCE(tcg.schedule_occupation_id, eo.schedule_occupation_id)
                                                                       AND hso.is_deleted = 0
																	--   AND loc.Zip IN (/*'90038',*/'90046','90048','90069')
      INNER JOIN  #Sick_Time_City_Zip_Code_Mapping map WITH ( NOLOCK ) ON map.state = loc.state
                                                                                AND loc.zip BETWEEN map.zip_from AND map.zip_to
                                                                                AND (tcg.work_start_date >= map.effective_date)
																				AND map.is_deleted=0
      INNER JOIN #tmp_main_sick_accrual_rule sr ON map.sick_rule_id=sr.Rule_Id AND sr.Rule_Name='IL CHICAGO PAID LEAVE'
      JOIN       CapsPay.Cl_Client cl ON cl.client_id = cpl.client_id
                                         AND cl.is_deleted = 0
      WHERE       pt.Is_Sick_Pay=1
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
      SELECT     tcg.timecard_header_id,
                 tch.batch_id,
                 cpl.client_id,
                 cl.client_sick_time_pool_id,
                 pb.project_id,
                 tcg.union_local_id,
                 sheet.eor_employee_id,
                 tcg.work_start_date,
                 tcg.work_end_date,
                 tcg.schedule_occupation_id,
                 tcg.pay_type_code,
                 tcg.actual_work_hours * CASE WHEN @P_Is_Reversal = 1 THEN -1 ELSE 1 END AS actual_work_hours ,
                 CASE
                   WHEN EXISTS(SELECT 1
                               FROM   #tmp_sick_accrual_rule sickRule
							   --LEFT JOIN #Sick_Time_City_Zip_Code_Mapping sickzip ON sickzip.sick_rule_id=sickRule.rule_id AND sickzip.is_deleted=0
                               WHERE  sickRule.state = tcg.work_state
                                      AND sickRule.is_deleted = 0
                                      AND sickrule.is_active = 1
                                      --AND (sickzip.state IS NULL OR sickRule.city = COALESCE(map.city, ''))
                                      AND ((sheet.client_id = sickrule.clientid
                                            AND sickrule.pool_sick_time_accrual_rule_id IS NOT NULL)
                                            OR (sheet.eor_employee_id = sickRule.eoremployeeid
                                                AND sheet.client_id = sickRule.clientid
                                                AND sickRule.client_employee_sick_time_accrual_id IS NOT NULL) -- Client emp sick rule
                                            OR (sheet.client_id = sickRule.clientid
                                                AND sickRule.client_sick_time_rule_id IS NOT NULL) -- Client sick rule
                                            OR (sickRule.eoremployeeid IS NULL
                                                AND sickRule.clientid IS NULL))
                                      AND tcg.work_start_date >= sickRule.effective_date) THEN
                     tcg.sick_time_hours
                   ELSE
                     0
                 END * CASE WHEN @P_Is_Reversal = 1 THEN -1 ELSE 1 END AS worked_hours,
                 --CASE
                 --  WHEN (tcg.work_start_date >= sickRule.effective_date) THEN
                 --    tcg.sick_time_hours
                 --  ELSE
                 --    0
                 --END AS worked_hours,
                 tcg.sick_time_hours AS total_worked_hours,
                 COALESCE(tcg.location_id, tch.location_id) AS location_id,
                 'Chicago' AS city,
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
                 NULL AS rehired_days,
                 NULL AS is_carry_on_rehire,
                 isnull(tcha.is_negative_adjustment, 0) AS is_void,
                 tch.timecard_header_adjusted_from_id,
                 tcg.timecard_gross_id,
				 CONVERT(VARCHAR(10),NULL) AS pay_type,
				 'IL CHICAGO PAID SICK LEAVE' AS rule_name
      FROM       #tmp_paysheet sheet
      INNER JOIN CapsPay.Tc_Timecard_Header tch WITH ( NOLOCK ) ON sheet.pay_sheet_id = tch.pay_sheet_id
                                                                   AND tch.is_deleted = 0
                                                                   AND tch.is_sick_time_processed = 0
      LEFT JOIN  CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                               AND tcha.is_deleted = 0
      INNER JOIN CapsPay.tc_timecard_gross tcg WITH ( NOLOCK ) ON tcg.timecard_header_id = tch.timecard_header_id
                                                                  AND tcg.is_deleted = 0 --AND tcg.Work_State='CA'
      INNER JOIN CapsPay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                        AND pb.is_deleted = 0
      INNER JOIN CapsPay.Cl_Project cpl ON cpl.project_id = pb.project_id
                                           AND cpl.is_deleted = 0
      INNER JOIN CapsPay.Cl_Project_Location loc WITH ( NOLOCK ) ON loc.project_location_id = COALESCE(tcg.project_location_id, tch.project_location_id)
                                                                    AND loc.is_deleted = 0
	INNER JOIN CapsPay.Su_Location suloc ON suloc.Location_Id = loc.Location_Id AND suloc.Is_Deleted=0
	--AND suloc.Loc_Code='CA-WEHO'
      INNER JOIN CapsPay.Pr_Pay_Type pt WITH ( NOLOCK ) ON pt.pay_type_id = tcg.pay_type_id
                                                           AND pt.is_deleted = 0
      INNER JOIN CapsPay.Em_Occupation eo WITH ( NOLOCK ) ON eo.occupation_id = tch.occupation_id
                                                             AND eo.is_deleted = 0
      INNER JOIN CapsPay.Hg_Schedule_Occupation hso WITH ( NOLOCK ) ON hso.schedule_occupation_id = COALESCE(tcg.schedule_occupation_id, eo.schedule_occupation_id)
	  --AND loc.Zip IN (/*'90038',*/'90046','90048','90069')
      INNER JOIN  #Sick_Time_City_Zip_Code_Mapping map WITH ( NOLOCK ) ON map.state = loc.state
                                                                                AND loc.zip BETWEEN map.zip_from AND map.zip_to
                                                                                AND (tcg.work_start_date >= map.effective_date)
																				AND map.is_deleted=0
      INNER JOIN #tmp_main_sick_accrual_rule sr ON map.sick_rule_id=sr.Rule_Id AND sr.Rule_Name='IL CHICAGO PAID SICK LEAVE'	                                                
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
                                          AND is_deleted = 0);

      INSERT INTO #zz_hourly_cards_list
      SELECT     tcg.timecard_header_id,
                 tch.batch_id,
                 cpl.client_id,
                 cl.client_sick_time_pool_id,
                 pb.project_id,
                 tcg.union_local_id,
                 sheet.eor_employee_id,
                 tcg.work_start_date,
                 tcg.work_end_date,
                 tcg.schedule_occupation_id,
                 tcg.pay_type_code,
                 tcg.actual_work_hours * CASE WHEN @P_Is_Reversal = 1 THEN -1 ELSE 1 END AS actual_work_hours ,
                 CASE
                   WHEN EXISTS(SELECT 1
                               FROM   #tmp_sick_accrual_rule sickRule
							   --LEFT JOIN #Sick_Time_City_Zip_Code_Mapping sickzip ON sickzip.sick_rule_id=sickRule.rule_id AND sickzip.is_deleted=0
                               WHERE  sickRule.state = tcg.work_state
                                      AND sickRule.is_deleted = 0
                                      AND sickrule.is_active = 1
                                      --AND (sickzip.state IS NULL OR sickRule.city = COALESCE(map.city, ''))
                                      AND ((sheet.client_id = sickrule.clientid
                                            AND sickrule.pool_sick_time_accrual_rule_id IS NOT NULL)
                                            OR (sheet.eor_employee_id = sickRule.eoremployeeid
                                                AND sheet.client_id = sickRule.clientid
                                                AND sickRule.client_employee_sick_time_accrual_id IS NOT NULL) -- Client emp sick rule
                                            OR (sheet.client_id = sickRule.clientid
                                                AND sickRule.client_sick_time_rule_id IS NOT NULL) -- Client sick rule
                                            OR (sickRule.eoremployeeid IS NULL
                                                AND sickRule.clientid IS NULL))
                                      AND tcg.work_start_date >= sickRule.effective_date) THEN
                     tcg.sick_time_hours
                   ELSE
                     0
                 END * CASE WHEN @P_Is_Reversal = 1 THEN -1 ELSE 1 END AS worked_hours,
                 COALESCE(tcg.sick_time_hours, 0) AS total_worked_hours,
                 COALESCE(tcg.location_id, tch.location_id) AS location_id,
                 'Chicago' AS city,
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
                 NULL AS rehired_days,
                 NULL AS is_carry_on_rehire,
                 isnull(tcha.is_negative_adjustment, 0) AS is_void,
                 tch.timecard_header_adjusted_from_id,
                 tcg.timecard_gross_id,
				 CONVERT(VARCHAR(10),NULL) AS pay_type,
				 'IL CHICAGO PAID SICK LEAVE' AS rule_name				
      FROM       #tmp_paysheet sheet
      INNER JOIN CapsPay.Tc_Timecard_Header tch WITH ( NOLOCK ) ON sheet.pay_sheet_id = tch.pay_sheet_id
                                                                   AND tch.is_deleted = 0
                                                                   AND tch.is_sick_time_processed = 0
      LEFT JOIN  CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                               AND tcha.is_deleted = 0
      INNER JOIN CapsPay.tc_timecard_gross tcg WITH ( NOLOCK ) ON tcg.timecard_header_id = tch.timecard_header_id
                                                                  AND tcg.is_deleted = 0 --AND tcg.Work_State='CA'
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
	INNER JOIN CapsPay.Su_Location suloc ON suloc.Location_Id = loc.Location_Id AND suloc.Is_Deleted=0
	--AND suloc.Loc_Code='CA-WEHO'
      INNER JOIN CapsPay.Pr_Pay_Type pt WITH ( NOLOCK ) ON pt.pay_type_id = tcg.pay_type_id
                                                           AND pt.is_deleted = 0
      INNER JOIN CapsPay.Em_Occupation eo WITH ( NOLOCK ) ON eo.occupation_id = tch.occupation_id
                                                             AND eo.is_deleted = 0
      INNER JOIN CapsPay.Hg_Schedule_Occupation hso WITH ( NOLOCK ) ON hso.schedule_occupation_id = COALESCE(tcg.schedule_occupation_id, eo.schedule_occupation_id)
                                                                       AND hso.is_deleted = 0
																	   --AND loc.Zip IN (/*'90038'*/'90046','90048','90069')
      INNER JOIN  #Sick_Time_City_Zip_Code_Mapping map WITH ( NOLOCK ) ON map.state = loc.state
                                                                                AND loc.zip BETWEEN map.zip_from AND map.zip_to
                                                                                AND (tcg.work_start_date >= map.effective_date)
																				AND map.is_deleted=0
      INNER JOIN #tmp_main_sick_accrual_rule sr ON map.sick_rule_id=sr.Rule_Id AND sr.Rule_Name='IL CHICAGO PAID SICK LEAVE'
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
                                          AND is_deleted = 0);

      INSERT INTO #zz_hourly_cards_list
      SELECT     tcg.timecard_header_id,
                 tch.batch_id,
                 cpl.client_id,
                 cl.client_sick_time_pool_id,
                 pb.project_id,
                 tcg.union_local_id,
                 sheet.eor_employee_id,
                 tcg.work_start_date,
                 tcg.work_end_date,
                 tcg.schedule_occupation_id,
                 tcg.pay_type_code,
                 tcg.actual_work_hours * CASE WHEN @P_Is_Reversal = 1 THEN -1 ELSE 1 END AS actual_work_hours ,
                 CASE
                   WHEN EXISTS(SELECT 1
                               FROM   #tmp_sick_accrual_rule sickRule
							   --LEFT JOIN #Sick_Time_City_Zip_Code_Mapping sickzip ON sickzip.sick_rule_id=sickRule.rule_id AND sickzip.is_deleted=0
                               WHERE  sickRule.state = tcg.work_state
                                      AND sickRule.is_deleted = 0
                                      AND sickrule.is_active = 1
                                      --AND (sickzip.state IS NULL OR sickRule.city = COALESCE(map.city, ''))
                                      AND ((sheet.client_id = sickrule.clientid
                                            AND sickrule.pool_sick_time_accrual_rule_id IS NOT NULL)
                                            OR (sheet.eor_employee_id = sickRule.eoremployeeid
                                                AND sheet.client_id = sickRule.clientid
                                                AND sickRule.client_employee_sick_time_accrual_id IS NOT NULL) -- Client emp sick rule
                                            OR (sheet.client_id = sickRule.clientid
                                                AND sickRule.client_sick_time_rule_id IS NOT NULL) -- Client sick rule
                                            OR (sickRule.eoremployeeid IS NULL
                                                AND sickRule.clientid IS NULL))
                                      AND tcg.work_start_date >= sickRule.effective_date) THEN
                     tcg.sick_time_hours
                   ELSE
                     0
                 END * CASE WHEN @P_Is_Reversal = 1 THEN -1 ELSE 1 END AS worked_hours,
                 tcg.sick_time_hours AS total_worked_hours,
                 COALESCE(tcg.location_id, tch.location_id) AS location_id,
                 'Chicago' AS city,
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
                 NULL AS rehired_days,
                 NULL AS is_carry_on_rehire,
                 isnull(tcha.is_negative_adjustment, 0) AS is_void,
                 tch.timecard_header_adjusted_from_id,
                 tcg.timecard_gross_id,
				 pt.pay_type,
				 'IL CHICAGO PAID SICK LEAVE' AS rule_name
      FROM       #tmp_paysheet sheet
      INNER JOIN CapsPay.Tc_Timecard_Header tch WITH ( NOLOCK ) ON sheet.pay_sheet_id = tch.pay_sheet_id
                                                                   AND tch.is_deleted = 0
                                                                   AND tch.is_sick_time_processed = 0
      LEFT JOIN  CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                               AND tcha.is_deleted = 0
      INNER JOIN CapsPay.tc_timecard_gross tcg WITH ( NOLOCK ) ON tcg.timecard_header_id = tch.timecard_header_id
                                                                  AND tcg.is_deleted = 0 --AND tcg.Work_State='CA'
      INNER JOIN CapsPay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                        AND pb.is_deleted = 0
      INNER JOIN CapsPay.Cl_Project cpl ON cpl.project_id = pb.project_id
                                           AND cpl.is_deleted = 0
      INNER JOIN CapsPay.Cl_Project_Location loc WITH ( NOLOCK ) ON loc.project_location_id = COALESCE(tcg.project_location_id, tch.project_location_id)
                                                                    AND loc.is_deleted = 0
	INNER JOIN CapsPay.Su_Location suloc ON suloc.Location_Id = loc.Location_Id AND suloc.Is_Deleted=0
	--AND suloc.Loc_Code='CA-WEHO'
      INNER JOIN CapsPay.Pr_Pay_Type pt WITH ( NOLOCK ) ON pt.pay_type_id = tcg.pay_type_id
                                                           AND pt.is_deleted = 0
      INNER JOIN CapsPay.Em_Occupation eo WITH ( NOLOCK ) ON eo.occupation_id = tch.occupation_id
                                                             AND eo.is_deleted = 0
      INNER JOIN CapsPay.Hg_Schedule_Occupation hso WITH ( NOLOCK ) ON hso.schedule_occupation_id = COALESCE(tcg.schedule_occupation_id, eo.schedule_occupation_id)
                                                                       AND hso.is_deleted = 0
																	--   AND loc.Zip IN (/*'90038',*/'90046','90048','90069')
      INNER JOIN  #Sick_Time_City_Zip_Code_Mapping map WITH ( NOLOCK ) ON map.state = loc.state
                                                                                AND loc.zip BETWEEN map.zip_from AND map.zip_to
                                                                                AND (tcg.work_start_date >= map.effective_date)
																				AND map.is_deleted=0
      INNER JOIN #tmp_main_sick_accrual_rule sr ON map.sick_rule_id=sr.Rule_Id AND sr.Rule_Name='IL CHICAGO PAID SICK LEAVE'
      JOIN       CapsPay.Cl_Client cl ON cl.client_id = cpl.client_id
                                         AND cl.is_deleted = 0
      WHERE       pt.Is_Sick_Pay=1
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
										  /*
			Not need for Chicago sickt ime it state is IL 

      INSERT INTO #zz_hourly_cards_list
      SELECT timecard_header_id,
             batch_id,
             client_id,
             client_sick_time_pool_id,
             project_id,
             union_local_id,
             eor_employee_id,
             work_start_date,
             work_end_date,
             schedule_occupation_id,
             pay_type_code,
             actual_work_hours,
             worked_hours,
             total_worked_hours,
             location_id,
             '' AS city,
             zip,
             work_state,
             pay_date,
             timecard_type_id,
             is_worked_hours,
             woe_worked_hours,
             woe_total_worked_hours,
             is_exempt,
             is_adjustment,
             rule_id,
             client_sick_time_rule_id,
             client_employee_sick_time_accrual_id,
             pool_sick_time_accrual_rule_id,
             rehired_days,
             is_carry_on_rehire,
             is_void,
             timecard_header_adjusted_from_id,
             timecard_gross_id,
			 pay_type
      FROM   #zz_hourly_cards_list
      WHERE  work_state ='IL'
             AND isnull(city, '') != ''
             AND isnull(client_id, 0) != 10057;

      -- Hard code for warner brothers
      UPDATE #zz_hourly_cards_list
      SET    city = ''
      WHERE  work_state = 'IL'
             AND client_id = 10057;
			 */
			     
DROP TABLE IF EXISTS #tmp_sick_rule_effective_date
      SELECT     tcg.client_id,
	             tcg.client_sick_time_pool_id,
                 tcg.eor_employee_id,
                 tcg.work_state,
                 tcg.work_start_date,
                 tcg.work_end_date,
                 tcg.city,
                 MAX(COALESCE(sickpool.effective_date,client.effective_date,sickrule.effective_date)) AS effective_date,
				 CONVERT(VARCHAR(100), 'IL CHICAGO PAID LEAVE') AS rule_name
      INTO       #tmp_sick_rule_effective_date
      FROM       #zz_hourly_cards_list tcg
      INNER JOIN #tmp_sick_accrual_rule sickRule ON sickRule.state = tcg.work_state
                                                    AND sickRule.is_deleted = 0
                                                    AND sickrule.is_active = 1
                                                    AND sickRule.city = COALESCE(tcg.city, '')
													AND sickRule.effective_date<=tcg.Work_Start_Date
													AND sickRule.Record_type='standard'
		LEFT JOIN #tmp_sick_accrual_rule sickpool ON  (tcg.client_sick_time_pool_id = sickpool.client_sick_time_pool_id AND sickpool.State=tcg.work_state
															AND sickpool.city = COALESCE(tcg.city, '')
                                                            AND sickpool.pool_sick_time_accrual_rule_id IS NOT NULL
															AND sickpool.Record_type='Client_Sick_Pool'
															AND sickpool.effective_date<=tcg.Work_Start_Date)
		LEFT JOIN #tmp_sick_accrual_rule clientemployee ON  (tcg.client_id = clientemployee.clientid AND clientemployee.State=tcg.work_state
															AND clientemployee.city = COALESCE(tcg.city, '')
				                                            AND tcg.eor_employee_id=clientemployee.eoremployeeid
                                                            AND clientemployee.Client_Employee_Sick_Time_Accrual_Id IS NOT NULL
															AND clientemployee.Record_type='Client_Employee')
		LEFT JOIN #tmp_sick_accrual_rule client ON  (tcg.client_id = client.clientid AND client.State=tcg.work_state
															AND client.city = COALESCE(tcg.city, '')
                                                            AND client.client_sick_time_rule_id IS NOT NULL
															AND client.Record_type='Client'
															AND client.effective_date<=tcg.Work_Start_Date)
																	WHERE tcg.rule_name='IL CHICAGO PAID LEAVE'
      GROUP      BY
        tcg.client_id,
		tcg.client_sick_time_pool_id,
        tcg.eor_employee_id,
        tcg.work_state,
        tcg.city,
        tcg.work_start_date,
        tcg.work_end_date;
		INSERT     INTO       #tmp_sick_rule_effective_date
		  SELECT     tcg.client_id,
	             tcg.client_sick_time_pool_id,
                 tcg.eor_employee_id,
                 tcg.work_state,
                 tcg.work_start_date,
                 tcg.work_end_date,
                 tcg.city,
                 MAX(COALESCE(sickpool.effective_date,client.effective_date,sickrule.effective_date)) AS effective_date,
                 'IL CHICAGO PAID SICK LEAVE' AS rule_name
	  --SELECT 1,sickRule.*
      FROM       #zz_hourly_cards_list tcg
      INNER JOIN #tmp_sick_accrual_rule sickRule ON sickRule.state = tcg.work_state
                                                    AND sickRule.is_deleted = 0
                                                    AND sickrule.is_active = 1
                                                    AND sickRule.city = COALESCE(tcg.city, '')
													AND sickRule.effective_date<=tcg.Work_Start_Date
													AND sickRule.Record_type='standard'
		LEFT JOIN #tmp_sick_accrual_rule sickpool ON  (tcg.client_sick_time_pool_id = sickpool.client_sick_time_pool_id AND sickpool.State=tcg.work_state
															AND sickpool.city = COALESCE(tcg.city, '')
                                                            AND sickpool.pool_sick_time_accrual_rule_id IS NOT NULL
															AND sickpool.Record_type='Client_Sick_Pool'
															AND sickpool.effective_date<=tcg.Work_Start_Date)
		LEFT JOIN #tmp_sick_accrual_rule clientemployee ON  (tcg.client_id = clientemployee.clientid AND clientemployee.State=tcg.work_state
															AND clientemployee.city = COALESCE(tcg.city, '')
				                                            AND tcg.eor_employee_id=clientemployee.eoremployeeid
                                                            AND clientemployee.Client_Employee_Sick_Time_Accrual_Id IS NOT NULL
															AND clientemployee.Record_type='Client_Employee')
		LEFT JOIN #tmp_sick_accrual_rule client ON  (tcg.client_id = client.clientid AND client.State=tcg.work_state
															AND client.city = COALESCE(tcg.city, '')
                                                            AND client.client_sick_time_rule_id IS NOT NULL
															AND client.Record_type='Client'
															AND client.effective_date<=tcg.Work_Start_Date)
															WHERE tcg.rule_name='IL CHICAGO PAID SICK LEAVE'


      GROUP      BY
        tcg.client_id,
		tcg.client_sick_time_pool_id,
        tcg.eor_employee_id,
        tcg.work_state,
        tcg.city,
        tcg.work_start_date,
        tcg.work_end_date;

 UPDATE Tcg
          SET    tcg.rule_id = sickrule.rule_id,
                 tcg.client_sick_time_rule_id = COALESCE(tcg.client_sick_time_rule_id,client.client_sick_time_rule_id),
                 tcg.client_employee_sick_time_accrual_id = COALESCE(tcg.client_employee_sick_time_accrual_id,clientemployee.client_employee_sick_time_accrual_id),
                 tcg.pool_sick_time_accrual_rule_id = COALESCE(tcg.pool_sick_time_accrual_rule_id,sickpool.pool_sick_time_accrual_rule_id),
                 tcg.rehired_days = COALESCE(tcg.rehired_days,sickpool.Rehired_Days,clientemployee.Rehired_Days,client.Rehired_Days,sickrule.rehired_days),
                 tcg.is_carry_on_rehire = COALESCE(tcg.is_carry_on_rehire,sickpool.Is_Carry_On_Rehire,clientemployee.Is_Carry_On_Rehire,client.Is_Carry_On_Rehire,sickrule.is_carry_on_rehire)
	  FROM   #zz_hourly_cards_list tcg
                 INNER JOIN #tmp_sick_accrual_rule sickRule ON sickRule.state = tcg.work_state
                                                               AND sickRule.is_deleted = 0
                                                               AND sickrule.is_active = 1
                                                               AND sickRule.city = COALESCE(tcg.city, '')
                                                               AND isnull(tcg.city, '') != ''
															   AND sickRule.effective_date<=tcg.Work_Start_Date
															   AND sickRule.record_type='Standard'
				 LEFT JOIN #tmp_sick_accrual_rule sickpool ON  (tcg.client_sick_time_pool_id = sickpool.client_sick_time_pool_id AND sickpool.State=tcg.work_state
																	 AND sickpool.city = COALESCE(tcg.city, '')
                                                                     AND sickpool.pool_sick_time_accrual_rule_id IS NOT NULL
																	 AND sickpool.Record_type='Client_Sick_Pool'
																	 AND sickpool.effective_date<=tcg.Work_Start_Date)
				 LEFT JOIN #tmp_sick_accrual_rule clientemployee ON  (tcg.client_id = clientemployee.clientid AND clientemployee.State=tcg.work_state
																	 AND clientemployee.city = COALESCE(tcg.city, '')
				                                                     AND tcg.eor_employee_id=clientemployee.eoremployeeid
                                                                     AND clientemployee.Client_Employee_Sick_Time_Accrual_Id IS NOT NULL
																	 AND clientemployee.Record_type='Client_Employee')
				 LEFT JOIN #tmp_sick_accrual_rule client ON  (tcg.client_id = client.clientid AND client.State=tcg.work_state
																	 AND client.city = COALESCE(tcg.city, '')
                                                                     AND client.client_sick_time_rule_id IS NOT NULL
																	 AND client.Record_type='Client'
																	 AND client.effective_date<=tcg.Work_Start_Date)
                 INNER JOIN #tmp_sick_rule_effective_date sreff ON sreff.client_id = tcg.client_id
                                                                            AND sreff.eor_employee_id = tcg.eor_employee_id
                                                                            AND sreff.work_state = tcg.work_state
                                                                            AND sreff.city = tcg.city
                                                                            AND sreff.effective_date = COALESCE(sickpool.effective_date,client.effective_date,sickrule.effective_date)
                                                                            AND sreff.work_start_date = tcg.work_start_date
                                                                            AND sreff.work_end_date = tcg.work_end_date
																WHERE tcg.rule_name='IL CHICAGO PAID LEAVE' AND sreff.rule_name='IL CHICAGO PAID LEAVE'
                                                                        AND EXISTS (SELECT 1
																		FROM  #tmp_main_sick_accrual_rule sr
																		WHERE sickRule.rule_id=sr.rule_id AND sr.rule_name='IL CHICAGO PAID LEAVE')
 UPDATE Tcg
          SET    tcg.rule_id = sickrule.rule_id,
                 tcg.client_sick_time_rule_id = COALESCE(tcg.client_sick_time_rule_id,client.client_sick_time_rule_id),
                 tcg.client_employee_sick_time_accrual_id = COALESCE(tcg.client_employee_sick_time_accrual_id,clientemployee.client_employee_sick_time_accrual_id),
                 tcg.pool_sick_time_accrual_rule_id = COALESCE(tcg.pool_sick_time_accrual_rule_id,sickpool.pool_sick_time_accrual_rule_id),
                 tcg.rehired_days = COALESCE(tcg.rehired_days,sickpool.Rehired_Days,clientemployee.Rehired_Days,client.Rehired_Days,sickrule.rehired_days),
                 tcg.is_carry_on_rehire = COALESCE(tcg.is_carry_on_rehire,sickpool.Is_Carry_On_Rehire,clientemployee.Is_Carry_On_Rehire,client.Is_Carry_On_Rehire,sickrule.is_carry_on_rehire)
	  FROM   #zz_hourly_cards_list tcg
                 INNER JOIN #tmp_sick_accrual_rule sickRule ON sickRule.state = tcg.work_state
                                                               AND sickRule.is_deleted = 0
                                                               AND sickrule.is_active = 1
                                                               AND sickRule.city = COALESCE(tcg.city, '')
                                                               AND isnull(tcg.city, '') != ''
															   AND sickRule.effective_date<=tcg.Work_Start_Date
															   AND sickRule.record_type='Standard'
				 LEFT JOIN #tmp_sick_accrual_rule sickpool ON  (tcg.client_sick_time_pool_id = sickpool.client_sick_time_pool_id AND sickpool.State=tcg.work_state
																	 AND sickpool.city = COALESCE(tcg.city, '')
                                                                     AND sickpool.pool_sick_time_accrual_rule_id IS NOT NULL
																	 AND sickpool.Record_type='Client_Sick_Pool'
																	 AND sickpool.effective_date<=tcg.Work_Start_Date)
				 LEFT JOIN #tmp_sick_accrual_rule clientemployee ON  (tcg.client_id = clientemployee.clientid AND clientemployee.State=tcg.work_state
																	 AND clientemployee.city = COALESCE(tcg.city, '')
				                                                     AND tcg.eor_employee_id=clientemployee.eoremployeeid
                                                                     AND clientemployee.Client_Employee_Sick_Time_Accrual_Id IS NOT NULL
																	 AND clientemployee.Record_type='Client_Employee')
				 LEFT JOIN #tmp_sick_accrual_rule client ON  (tcg.client_id = client.clientid AND client.State=tcg.work_state
																	 AND client.city = COALESCE(tcg.city, '')
                                                                     AND client.client_sick_time_rule_id IS NOT NULL
																	 AND client.Record_type='Client'
																	 AND client.effective_date<=tcg.Work_Start_Date)
                 INNER JOIN #tmp_sick_rule_effective_date sreff ON sreff.client_id = tcg.client_id
                                                                            AND sreff.eor_employee_id = tcg.eor_employee_id
                                                                            AND sreff.work_state = tcg.work_state
                                                                            AND sreff.city = tcg.city
                                                                            AND sreff.effective_date = COALESCE(sickpool.effective_date,client.effective_date,sickrule.effective_date)
                                                                            AND sreff.work_start_date = tcg.work_start_date
                                                                            AND sreff.work_end_date = tcg.work_end_date
																		WHERE tcg.rule_name='IL CHICAGO PAID SICK LEAVE' AND sreff.rule_name='IL CHICAGO PAID SICK LEAVE'
																		AND EXISTS (SELECT 1
																		FROM  #tmp_main_sick_accrual_rule sr
																		WHERE sickRule.rule_id=sr.rule_id AND sr.rule_name='IL CHICAGO PAID SICK LEAVE')
												
          UPDATE Tcg
          SET    tcg.rule_id = sickrule.rule_id,
                 tcg.client_sick_time_rule_id = COALESCE(tcg.client_sick_time_rule_id,client.client_sick_time_rule_id),
                 tcg.client_employee_sick_time_accrual_id = COALESCE(tcg.client_employee_sick_time_accrual_id,clientemployee.client_employee_sick_time_accrual_id),
                 tcg.pool_sick_time_accrual_rule_id = COALESCE(tcg.pool_sick_time_accrual_rule_id,sickpool.pool_sick_time_accrual_rule_id),
                 tcg.rehired_days = COALESCE(tcg.rehired_days,sickpool.Rehired_Days,clientemployee.Rehired_Days,client.Rehired_Days,sickrule.rehired_days),
                 tcg.is_carry_on_rehire = COALESCE(tcg.is_carry_on_rehire,sickpool.Is_Carry_On_Rehire,clientemployee.Is_Carry_On_Rehire,client.Is_Carry_On_Rehire,sickrule.is_carry_on_rehire)
      FROM   #zz_hourly_cards_list tcg
                 INNER JOIN #tmp_sick_accrual_rule sickRule ON sickRule.state = tcg.work_state
                                                               AND sickRule.is_deleted = 0
                                                               AND sickrule.is_active = 1
                                                               AND sickRule.city = COALESCE(tcg.city, '')
                                                               AND isnull(tcg.city, '') = ''
															   AND sickRule.effective_date<=tcg.Work_Start_Date
															   AND sickRule.record_type='Standard'
				 LEFT JOIN #tmp_sick_accrual_rule sickpool ON  (tcg.client_sick_time_pool_id = sickpool.client_sick_time_pool_id AND sickpool.State=tcg.work_state
																	 AND sickpool.city = COALESCE(tcg.city, '')
                                                                     AND sickpool.pool_sick_time_accrual_rule_id IS NOT NULL
																	 AND sickpool.Record_type='Client_Sick_Pool'
																	 AND sickpool.effective_date<=tcg.Work_Start_Date)
				 LEFT JOIN #tmp_sick_accrual_rule clientemployee ON  (tcg.client_id = clientemployee.clientid AND clientemployee.State=tcg.work_state
																	 AND clientemployee.city = COALESCE(tcg.city, '')
				                                                     AND tcg.eor_employee_id=clientemployee.eoremployeeid
                                                                     AND clientemployee.Client_Employee_Sick_Time_Accrual_Id IS NOT NULL
																	 AND clientemployee.Record_type='Client_Employee')
				 LEFT JOIN #tmp_sick_accrual_rule client ON  (tcg.client_id = client.clientid AND client.State=tcg.work_state
																	 AND client.city = COALESCE(tcg.city, '')
                                                                     AND client.client_sick_time_rule_id IS NOT NULL
																	 AND client.Record_type='Client'
																	 AND client.effective_date<=tcg.Work_Start_Date)
             INNER JOIN #tmp_sick_rule_effective_date sreff ON sreff.client_id = tcg.client_id
                                                               AND sreff.eor_employee_id = tcg.eor_employee_id
                                                               AND sreff.work_state = tcg.work_state
                                                               AND sreff.city = tcg.city
                                                               AND sreff.effective_date = COALESCE(sickpool.effective_date,client.effective_date,sickrule.effective_date)
                                                               AND sreff.work_start_date = tcg.work_start_date
                                                               AND sreff.work_end_date = tcg.work_end_date
															   WHERE tcg.rule_name='IL CHICAGO PAID LEAVE' AND sreff.rule_name='IL CHICAGO PAID LEAVE'
															   AND EXISTS (SELECT 1
																		FROM  #tmp_main_sick_accrual_rule sr
																		WHERE sickRule.rule_id=sr.rule_id AND sr.rule_name='IL CHICAGO PAID LEAVE')
       UPDATE Tcg
          SET    tcg.rule_id = sickrule.rule_id,
                 tcg.client_sick_time_rule_id = COALESCE(tcg.client_sick_time_rule_id,client.client_sick_time_rule_id),
                 tcg.client_employee_sick_time_accrual_id = COALESCE(tcg.client_employee_sick_time_accrual_id,clientemployee.client_employee_sick_time_accrual_id),
                 tcg.pool_sick_time_accrual_rule_id = COALESCE(tcg.pool_sick_time_accrual_rule_id,sickpool.pool_sick_time_accrual_rule_id),
                 tcg.rehired_days = COALESCE(tcg.rehired_days,sickpool.Rehired_Days,clientemployee.Rehired_Days,client.Rehired_Days,sickrule.rehired_days),
                 tcg.is_carry_on_rehire = COALESCE(tcg.is_carry_on_rehire,sickpool.Is_Carry_On_Rehire,clientemployee.Is_Carry_On_Rehire,client.Is_Carry_On_Rehire,sickrule.is_carry_on_rehire)
      FROM   #zz_hourly_cards_list tcg
                 INNER JOIN #tmp_sick_accrual_rule sickRule ON sickRule.state = tcg.work_state
                                                               AND sickRule.is_deleted = 0
                                                               AND sickrule.is_active = 1
                                                               AND sickRule.city = COALESCE(tcg.city, '')
                                                               AND isnull(tcg.city, '') = ''
															   AND sickRule.effective_date<=tcg.Work_Start_Date
															   AND sickRule.record_type='Standard'
				 LEFT JOIN #tmp_sick_accrual_rule sickpool ON  (tcg.client_sick_time_pool_id = sickpool.client_sick_time_pool_id AND sickpool.State=tcg.work_state
																	 AND sickpool.city = COALESCE(tcg.city, '')
                                                                     AND sickpool.pool_sick_time_accrual_rule_id IS NOT NULL
																	 AND sickpool.Record_type='Client_Sick_Pool'
																	 AND sickpool.effective_date<=tcg.Work_Start_Date)
				 LEFT JOIN #tmp_sick_accrual_rule clientemployee ON  (tcg.client_id = clientemployee.clientid AND clientemployee.State=tcg.work_state
																	 AND clientemployee.city = COALESCE(tcg.city, '')
				                                                     AND tcg.eor_employee_id=clientemployee.eoremployeeid
                                                                     AND clientemployee.Client_Employee_Sick_Time_Accrual_Id IS NOT NULL
																	 AND clientemployee.Record_type='Client_Employee')
				 LEFT JOIN #tmp_sick_accrual_rule client ON  (tcg.client_id = client.clientid AND client.State=tcg.work_state
																	 AND client.city = COALESCE(tcg.city, '')
                                                                     AND client.client_sick_time_rule_id IS NOT NULL
																	 AND client.Record_type='Client'
																	 AND client.effective_date<=tcg.Work_Start_Date)
             INNER JOIN #tmp_sick_rule_effective_date sreff ON sreff.client_id = tcg.client_id
                                                               AND sreff.eor_employee_id = tcg.eor_employee_id
                                                               AND sreff.work_state = tcg.work_state
                                                               AND sreff.city = tcg.city
                                                               AND sreff.effective_date = COALESCE(sickpool.effective_date,client.effective_date,sickrule.effective_date)
                                                               AND sreff.work_start_date = tcg.work_start_date
                                                               AND sreff.work_end_date = tcg.work_end_date
															   WHERE tcg.rule_name='IL CHICAGO PAID SICK LEAVE' AND sreff.rule_name='IL CHICAGO PAID SICK LEAVE'
                                                               AND EXISTS (SELECT 1
																		FROM  #tmp_main_sick_accrual_rule sr
																		WHERE sickRule.rule_id=sr.rule_id AND sr.rule_name='IL CHICAGO PAID SICK LEAVE')

	 UPDATE Tcg
      SET    tcg.is_void = 1
      FROM   #zz_hourly_cards_list tcg
             JOIN #zz_hourly_cards_list voidtcg ON tcg.timecard_header_id = voidtcg.timecard_header_adjusted_from_id
      WHERE  voidtcg.is_void = 1

      UPDATE Tcg
      SET    tcg.is_void = 1
      FROM   #zz_hourly_cards_list tcg
             JOIN #zz_hourly_cards_list voidtcg ON tcg.timecard_header_id = voidtcg.timecard_header_adjusted_from_id
      WHERE  voidtcg.is_void = 1
	   
	 -- INSERT INTO #zz_hourly_cards_list
	 --     (
	 --         [Timecard_Header_Id] ,
		--	  [Batch_Id] ,
		--	  [Client_Id] ,
		--	  [Client_Sick_Time_Pool_Id] ,
		--	  [Project_Id] ,
		--	  [Union_Local_Id] ,
		--	  [Eor_Employee_Id] ,
		--	  [Work_Start_Date] ,
		--	  [Work_End_Date] ,
		--	  [Schedule_Occupation_Id] ,
		--	  [Pay_Type_Code] ,
		--	  [Actual_Work_Hours] ,
		--	  [worked_hours],
		--	  [total_worked_hours] ,
		--	  [location_id],
		--	  [city],
		--	  [Zip] ,
		--	  [Work_State] ,
		--	  [Pay_Date] ,
		--	  [Timecard_Type_Id] ,
		--	  [is_worked_hours],
		--	  [woe_worked_hours],
		--	  [woe_total_worked_hours],
		--	  [is_exempt],
		--	  [is_adjustment],
		--	  [Rule_Id],
		--	  [client_sick_time_rule_id],
		--	  [client_employee_sick_time_accrual_id],
		--	  [Pool_Sick_Time_Accrual_Rule_Id],
		--	  [rehired_days],
		--	  [is_carry_on_rehire],
		--	  [is_void],
		--	  [Timecard_Header_Adjusted_From_Id] ,
		--	  [Timecard_Gross_Id]  ,
		--	  [pay_type]
	 --     )
	 --SELECT DISTINCT [Timecard_Header_Id] ,
		--	t1.[Batch_Id] ,
		--	t1.[Client_Id] ,
		--	t1.[Client_Sick_Time_Pool_Id] ,
		--	t1.[Project_Id] ,
		--	t1.[Union_Local_Id] ,
		--	t1.[Eor_Employee_Id] ,
		--	t1.[Work_Start_Date] ,
		--	t1.[Work_End_Date] ,
		--	t1.[Schedule_Occupation_Id] ,
		--	t1.[Pay_Type_Code] ,
		--	t1.[Actual_Work_Hours] ,
		--	t1.[worked_hours],
		--	t1.[total_worked_hours] ,
		--	t1.[location_id],
		--	t1.[city],
		--	t1.[Zip] ,
		--	t1.[Work_State] ,
		--	t1.[Pay_Date] ,
		--	t1.[Timecard_Type_Id] ,
		--	t1.[is_worked_hours],
		--	t1.[woe_worked_hours],
		--	t1.[woe_total_worked_hours],
		--	t1.[is_exempt],
		--	t1.[is_adjustment],
		--	sr.[Rule_Id],
		--	t1.[client_sick_time_rule_id],
		--	t1.[client_employee_sick_time_accrual_id],
		--	t1.[Pool_Sick_Time_Accrual_Rule_Id],
		--	t1.[rehired_days],
		--	t1.[is_carry_on_rehire],
		--	t1.[is_void],
		--	t1.[Timecard_Header_Adjusted_From_Id],
		--	t1.[Timecard_Gross_Id]  ,
		--	t1.[pay_type]
	 --FROM #zz_hourly_cards_list t1
	 --JOIN #tmp_main_sick_accrual_rule sr ON t1.Rule_Id!=sr.rule_id
	 --AND sr.state=t1.Work_State AND ISNULL(sr.city,'')!=''
	 --WHERE ISNULL(t1.city,'')!='';

	  
      IF OBJECT_ID('tempdb..#tmp_final_data') IS NOT NULL
        DROP TABLE #tmp_final_data;
		 
		 DROP TABLE IF EXISTS #tmp_final_prev_daysgap
      SELECT DISTINCT
             t.timecard_header_id,
             t.batch_id,
             t.client_id,
             t.client_sick_time_pool_id,
             t.project_id,
             t.union_local_id,
             t.eor_employee_id,
             t.work_state,
             t.city,
             t.work_start_date,
             t.work_end_date,
             CASE
               WHEN t.is_void = 0 THEN
                 isnull(lag(t.work_end_date)
                          OVER (
                            PARTITION BY iif(client_sick_time_pool_id IS NOT NULL, 1, t.client_id), t.eor_employee_id, t.work_state, t.city
                            ORDER BY t.work_end_date ), t.work_start_date)
               ELSE
                 NULL
             END AS prev_work_end_date,
             CASE
               WHEN t.is_void = 0 THEN
                 DATEDIFF(DAY, isnull(lag(t.work_end_date)
                                        OVER (
                                          PARTITION BY iif(client_sick_time_pool_id IS NOT NULL, 1, t.client_id), t.eor_employee_id, t.work_state, t.city
                                          ORDER BY t.work_end_date ), t.work_start_date), t.work_start_date)
               ELSE
                 NULL
             END AS daysgap,
             row_number()
               OVER (
                 PARTITION BY iif(client_sick_time_pool_id IS NOT NULL, 1, t.client_id), t.eor_employee_id, t.work_state, t.city
                 ORDER BY t.work_end_date ) AS rownum,
             t.rule_id,
             t.client_sick_time_rule_id,
             t.client_employee_sick_time_accrual_id,
             t.pool_sick_time_accrual_rule_id,
             t.is_void,
             t.timecard_gross_id
      INTO   #tmp_final_prev_daysgap
      FROM   #zz_hourly_cards_list t
      WHERE  t.is_void = 0

      SELECT    DISTINCT
                t.timecard_header_id,
                t.batch_id,
                t.client_id,
                t.client_sick_time_pool_id,
                t.project_id,
                t.union_local_id,
                t.eor_employee_id,
                t.work_start_date,
                t.work_end_date,
                dg.prev_work_end_date AS prev_work_end_date,
                dg.daysgap AS daysgap,
                dg.rownum AS rownum,
                t.schedule_occupation_id,
                t.pay_type_code,
                t.actual_work_hours,
                t.worked_hours,
                t.total_worked_hours,
                t.location_id,
                isnull(t.city, '') AS city,
                t.zip,
                t.work_state,
                t.pay_date,
                t.timecard_type_id,
                t.is_worked_hours,
                t.rehired_days AS rehired_days,
                t.is_carry_on_rehire AS is_carry_on_rehire,
                0 AS is_delete,
                t.rule_id,
                t.client_sick_time_rule_id,
                t.client_employee_sick_time_accrual_id,
                t.pool_sick_time_accrual_rule_id,
                t.is_void,
				t.pay_type
      INTO      #tmp_final_data
      FROM      #zz_hourly_cards_list t
      LEFT JOIN #tmp_final_prev_daysgap dg ON dg.timecard_gross_id = t.timecard_gross_id
                                              AND dg.eor_employee_id = t.eor_employee_id
                                              AND dg.client_id = t.client_id
                                              AND t.work_state = dg.work_state
                                              AND dg.city = t.city
											  AND dg.Rule_Id = t.Rule_Id

      IF OBJECT_ID('tempdb..#empmaxrecord') IS NOT NULL
        DROP TABLE #empmaxrecord;

		DROP TABLE IF EXISTS #empmaxrecord
      SELECT mr.eor_employee_id,
             mr.client_sick_time_pool_id,
             mr.client_id,
             mr.work_state,
             mr.city,
             t.rownum
      INTO   #empmaxrecord
      FROM   #tmp_final_data t
      JOIN   (SELECT eor_employee_id,
                     isnull(client_sick_time_pool_id, 0) AS Client_Sick_Time_Pool_Id,
                     iif(client_sick_time_pool_id IS NOT NULL, 0, client_id) AS Client_Id,
                     work_state,
                     city,
                     MAX(rownum) AS maxrownum
              FROM   #tmp_final_data
              GROUP  BY
               isnull(client_sick_time_pool_id, 0),
               eor_employee_id,
               iif(client_sick_time_pool_id IS NOT NULL, 0, client_id),
               work_state,
               city) AS mr ON mr.eor_employee_id = t.eor_employee_id
                              AND isnull(mr.client_id, 0) = iif(t.client_sick_time_pool_id IS NOT NULL, 0, t.client_id)
                              AND isnull(mr.client_sick_time_pool_id, 0) = isnull(t.client_sick_time_pool_id, 0)
                              AND mr.work_state = t.work_state
                              AND t.city = mr.city
      WHERE  t.daysgap >= t.rehired_days
             AND t.is_carry_on_rehire = 1
             AND t.rehired_days > 0
             AND t.is_worked_hours = 1;

      UPDATE T
      SET    t.is_delete = 1
      FROM   #tmp_final_data t
             INNER JOIN #empmaxrecord e ON t.eor_employee_id = e.eor_employee_id
                                           AND e.client_id = iif(t.client_sick_time_pool_id IS NOT NULL, 0, t.client_id)
                                           AND e.work_state = t.work_state
                                           AND e.city = t.city
                                           AND isnull(e.client_sick_time_pool_id, 0) = isnull(t.client_sick_time_pool_id, 0)
      WHERE  T.rownum < e.rownum;

      IF OBJECT_ID('tempdb..#zz_hourly_cards_list_final') IS NOT NULL
        DROP TABLE #zz_hourly_cards_list_final;
		DROP TABLE IF EXISTS #zz_hrc_list_final
      SELECT t1.client_id,
             t1.client_sick_time_pool_id,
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
             t1.rule_id,
             t1.client_sick_time_rule_id,
             t1.client_employee_sick_time_accrual_id,
             t1.pool_sick_time_accrual_rule_id
      INTO   #zz_hrc_list_final
      FROM   #tmp_final_data t1
	  JOIN #tmp_main_sick_accrual_rule sr ON t1.Rule_Id=sr.rule_id
      WHERE  t1.is_delete = 0

      SELECT t1.client_id,
             t1.client_sick_time_pool_id,
             t1.eor_employee_id,
             MIN(t1.work_start_date) AS work_start_date,
             MAX(t1.work_end_date) AS work_end_date,
             SUM(total_worked_hours) AS total_worked_hours,
             SUM(worked_hours) AS worked_hours,
             SUM(sick_time_applied_hours) AS sick_time_applied_hours,
             t1.work_state,
             isnull(t1.city, '') AS city,
             MAX(t1.pay_date) AS pay_date,
             t1.rule_id,
             t1.client_sick_time_rule_id,
             t1.client_employee_sick_time_accrual_id,
             t1.pool_sick_time_accrual_rule_id
      INTO   #zz_hourly_cards_list_final
      FROM   #zz_hrc_list_final t1
      GROUP  BY
        t1.client_id,
        t1.client_sick_time_pool_id,
        t1.eor_employee_id,
        t1.work_state,
        isnull(t1.city, ''),
        t1.rule_id,
        t1.client_sick_time_rule_id,
        t1.client_employee_sick_time_accrual_id,
        t1.pool_sick_time_accrual_rule_id

      IF EXISTS (SELECT 1
                 FROM   #tmp_final_data tcf
                 JOIN   CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tcf.timecard_header_id
                                                                      AND tcha.is_deleted = 0
                 WHERE  isnull(tcha.is_negative_adjustment, 0) = 1)
        BEGIN
            UPDATE Zf
            SET    zf.work_end_date = a.work_end_date
            FROM   #zz_hourly_cards_list_final zf
                   JOIN (SELECT    tcf.client_id,
                                   tcf.eor_employee_id,
                                   tcf.rule_id,
                                   MAX(tcf.work_end_date) AS Work_End_Date
                         FROM      #tmp_final_data tcf
                         LEFT JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tcf.timecard_header_id
                                                                                 AND tcha.is_deleted = 0
                         WHERE     isnull(tcha.is_negative_adjustment, 0) = 0
                         GROUP     BY
                          tcf.client_id,
                          tcf.eor_employee_id,
                          tcf.rule_id) AS a ON a.client_id = zf.client_id
                                               AND a.eor_employee_id = zf.eor_employee_id
                                               AND a.rule_id = zf.rule_id;
        END;

      SET @V_Week_number = (SELECT DATEPART(wk, (SELECT MIN(pay_date)
                                                 FROM   #zz_hourly_cards_list_final)));
		DROP TABLE IF EXISTS #tmp_prev_work_start_date

      SELECT MIN(wdata.first_worked_date) AS work_start_date,
             wdata.eor_employee_id,
             wdata.client_id,
             fdata.client_sick_time_pool_id,
             wdata.rule_id,
             wdata.work_state,
             fdata.city
      INTO   #tmp_prev_work_start_date
      FROM   CapsPay.Sick_Time_Accrual_Caps_Weekly_Data wdata
      JOIN   #zz_hourly_cards_list_final fdata ON wdata.eor_employee_id = fdata.eor_employee_id
                                                  AND wdata.client_id = fdata.client_id
                                                  AND fdata.work_state = wdata.work_state
                                                  AND fdata.city = wdata.city
                                                  AND wdata.is_deleted = 0
      GROUP  BY
        wdata.eor_employee_id,
        wdata.client_id,
        fdata.client_sick_time_pool_id,
        wdata.rule_id,
        wdata.work_state,
        fdata.city
		DROP TABLE IF EXISTS #tmp_prev_work_start_date_pool
      SELECT     MIN(wdata.first_worked_date) AS work_start_date,
                 wdata.eor_employee_id,
                 fdata.client_sick_time_pool_id,
                 wdata.rule_id,
                 fdata.work_state,
                 fdata.city
      INTO       #tmp_prev_work_start_date_pool
      FROM       CapsPay.Sick_Time_Accrual_Caps_Weekly_Data wdata
      INNER JOIN CapsPay.Cl_Client cl ON cl.client_id = wdata.client_id
                                         AND cl.is_deleted = 0
      JOIN       #zz_hourly_cards_list_final fdata ON wdata.eor_employee_id = fdata.eor_employee_id
                                                      AND cl.client_sick_time_pool_id = fdata.client_sick_time_pool_id
                                                      AND fdata.work_state = wdata.work_state
                                                      AND fdata.city = wdata.city
                                                      AND wdata.is_deleted = 0
      GROUP      BY
        wdata.eor_employee_id,
        fdata.client_sick_time_pool_id,
        wdata.rule_id,
        fdata.work_state,
        fdata.city

      UPDATE Pws
      SET    pws.work_start_date = fempwd.work_start_date
      FROM   (SELECT client_id,
                     eor_employee_id,
                     work_state,
                     city,
                     MIN(work_start_date) AS work_start_date,
                     MAX(work_end_date) AS work_end_date
              FROM   #first_work_date_empwd
              GROUP  BY
               client_id,
               eor_employee_id,
               work_state,
               city) fempwd
             JOIN #tmp_prev_work_start_date pws ON fempwd.client_id = pws.client_id
                                                   AND fempwd.eor_employee_id = pws.eor_employee_id
                                                   AND fempwd.work_state = pws.work_state
                                                   AND ISNULL(fempwd.city, '') = ISNULL(pws.city, '')
      WHERE  Pws.work_start_date != fempwd.work_start_date

	  DROP TABLE IF EXISTS #empdays
      SELECT client_id,
             client_sick_time_pool_id,
             eor_employee_id,
             pool_sick_time_accrual_rule_id,
             client_employee_sick_time_accrual_id,
             client_sick_time_rule_id,
             rule_id,
             work_state,
             ISNULL(city, '') AS city,
             SUM(a.numberofworkdays) AS numberOfWorkDays,
             SUM(totalnumberofworkdays) AS totalNumberOfWorkDays,
             SUM(sick_time_hours) AS total_worked_hours
      INTO   #empdays
      FROM   (SELECT client_id,
                     client_sick_time_pool_id,
                     eor_employee_id,
                     pool_sick_time_accrual_rule_id,
                     client_employee_sick_time_accrual_id,
                     client_sick_time_rule_id,
                     rule_id,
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
                     sick_time_hours,
                     work_state,
                     city
              FROM   #employee_work_days_final
              WHERE  is_deleted = 0) AS a
      GROUP  BY
        client_id,
        client_sick_time_pool_id,
        eor_employee_id,
        work_state,
        city,
        pool_sick_time_accrual_rule_id,
        client_employee_sick_time_accrual_id,
        client_sick_time_rule_id,
        rule_id

      UPDATE Empd
             SET empd.total_worked_hours = a.total_worked_hours
      FROM   #empdays empd
             JOIN (SELECT client_id,
                          eor_employee_id,
                          rule_id,
                          work_state,
                          city,
                          SUM(total_worked_hours) AS total_worked_hours
                   FROM   #empdays
                   GROUP  BY
                    client_id,
                    eor_employee_id,
                    rule_id,
                    work_state,
                    city) a ON empd.eor_employee_id = a.eor_employee_id
                               AND empd.client_id = a.client_id
                               /*
                               /*this condition is failing when work dates prior to effective date, so switching to work_state and city join*/
                               AND empd.rule_id=a.rule_id*/
                               AND empd.work_state = a.work_state
                               AND empd.city = a.city
							   AND a.rule_id=empd.rule_id

      UPDATE Empd
             SET empd.numberOfWorkDays = a.numberOfWorkDays,
			 empd.totalNumberOfWorkDays = a.totalNumberOfWorkDays
      FROM   #empdays empd
             JOIN (SELECT client_id,
                          eor_employee_id,
                          --rule_id,
                          work_state,
                          city,
						  SUM(numberOfWorkDays) AS numberOfWorkDays,
                          SUM(totalNumberOfWorkDays) AS totalNumberOfWorkDays
                   FROM   #work_days
                   GROUP  BY
                    client_id,
                    eor_employee_id,
                    rule_id,
                    work_state,
                    city) a ON empd.eor_employee_id = a.eor_employee_id
                               AND empd.client_id = a.client_id
                               /*
                               /*this condition is failing when work dates prior to effective date, so switching to work_state and city join*/
                               AND empd.rule_id=a.rule_id*/
                               AND empd.work_state = a.work_state
                               AND empd.city = a.city;

      UPDATE Empd
             SET empd.numberOfWorkDays = a.numberOfWorkDays,
			 empd.totalNumberOfWorkDays = a.totalNumberOfWorkDays
      FROM   #empdays empd
             JOIN (SELECT client_sick_time_pool_id,
                          eor_employee_id,
                          --rule_id,
                          work_state,
                          city,
						  SUM(numberOfWorkDays) AS numberOfWorkDays,
                          SUM(totalNumberOfWorkDays) AS totalNumberOfWorkDays
                   FROM   #pool_work_days
                   GROUP  BY
                    client_sick_time_pool_id,
                    eor_employee_id,
                    --rule_id,
                    work_state,
                    city) a ON empd.eor_employee_id = a.eor_employee_id
                               AND empd.client_sick_time_pool_id = a.client_sick_time_pool_id
                               /*
                               /*this condition is failing when work dates prior to effective date, so switching to work_state and city join*/
                               AND empd.rule_id=a.rule_id*/
                               AND empd.work_state = a.work_state
                               AND empd.city = a.city
  
  DROP TABLE IF EXISTS #tmp_weekly_final_data
      SELECT     DISTINCT
                 t1.client_id,
                 t1.client_sick_time_pool_id,
                 t1.eor_employee_id,
                 t1.work_state,
                 isnull(t1.city, '') AS city,
                 t1.worked_hours,
                 t1.sick_time_applied_hours,
                 t1.work_end_date,
                 ee.eor_hire_date,
                 t1.pay_date,
                 t2.number_of_employees,
                 COALESCE(t3.numberofworkdays, 0) AS numberOfWorkDays,
                 COALESCE(t3.totalnumberofworkdays, 0) AS totalNumberOfWorkDays,
                 isnull(iif(t1.work_start_date < prev.work_start_date, t1.work_start_date, prev.work_start_date), t1.work_start_date) AS first_worked_date,
                 @V_Week_number AS Processed_Week_Number,
                 COALESCE(t3.total_worked_hours, 0) AS total_worked_hours,
                 CONVERT(DATE, NULL) AS Rehired_Date,
                 t1.rule_id,
                 t1.client_sick_time_rule_id,
                 t1.client_employee_sick_time_accrual_id,
                 t1.pool_sick_time_accrual_rule_id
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
                                                      AND prev.rule_id = t1.rule_id
      LEFT JOIN  #empdays t3 ON t3.client_id = t1.client_id
                                AND t3.eor_employee_id = t1.eor_employee_id
                                AND t1.work_state = t3.work_state
                                AND isnull(t1.city, '') = isnull(t3.city, '')
                                AND isnull(t1.pool_sick_time_accrual_rule_id, 0) = isnull(t3.pool_sick_time_accrual_rule_id, 0)
                                AND isnull(t1.client_employee_sick_time_accrual_id, 0) = isnull(t3.client_employee_sick_time_accrual_id, 0)
                                AND isnull(t1.client_sick_time_rule_id, 0) = isnull(t3.client_sick_time_rule_id, 0)
                                AND t1.rule_id = t3.rule_id
      WHERE      ee.is_deleted = 0;

      UPDATE Twfd
      SET    twfd.first_worked_date = COALESCE(prevpool.work_start_date, fwdpool.work_start_date, Twfd.first_worked_date)
      FROM   #tmp_weekly_final_data twfd
             LEFT JOIN #tmp_prev_work_start_date prevpool ON prevpool.eor_employee_id = twfd.eor_employee_id
                                                             AND prevpool.client_id = twfd.client_id
                                                             AND prevpool.work_state = twfd.work_state
                                                             AND prevpool.city = twfd.city
             LEFT JOIN (SELECT client_id,
                               eor_employee_id,
                               work_state,
                               city,
                               MIN(work_start_date) AS work_start_date,
                               MAX(work_end_date) AS work_end_date
                        FROM   #first_work_date_empwd
                        GROUP  BY
                         client_id,
                         eor_employee_id,
                         work_state,
                         city) fwdpool ON fwdpool.eor_employee_id = twfd.eor_employee_id
                                          AND fwdpool.client_id = twfd.client_id
                                          AND fwdpool.work_state = twfd.work_state
                                          AND fwdpool.city = twfd.city

      UPDATE Twfd
      SET    twfd.first_worked_date = COALESCE(prevpool.work_start_date, fwdpool.work_start_date, Twfd.first_worked_date)
      FROM   #tmp_weekly_final_data twfd
             LEFT JOIN #tmp_prev_work_start_date_pool prevpool ON prevpool.eor_employee_id = twfd.eor_employee_id
                                                                  AND prevpool.client_sick_time_pool_id = twfd.client_sick_time_pool_id
                                                                  AND prevpool.work_state = twfd.work_state
                                                                  AND prevpool.city = twfd.city
             LEFT JOIN #first_work_date_empwd_pool fwdpool ON fwdpool.eor_employee_id = twfd.eor_employee_id
                                                              AND fwdpool.client_sick_time_pool_id = twfd.client_sick_time_pool_id
                                                              AND fwdpool.work_state = twfd.work_state
                                                              AND fwdpool.city = twfd.city

      UPDATE Rg
      SET    rg.first_start_date = zf.work_start_date,
             rg.dg = isnull(DATEDIFF(DAY, Rg.last_worked_date, zf.work_start_date), 1)
      FROM   #tmp_for_rehiregapcheck rg
             JOIN #zz_hourly_cards_list_final zf ON zf.client_id = rg.client_id
                                                    AND zf.eor_employee_id = rg.eor_employee_id
                                                    AND rg.rule_id = zf.rule_id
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
             rg.dg = isnull(DATEDIFF(DAY, Rg.last_worked_date, zf.work_start_date), 1)
      FROM   #tmp_for_rehiregapcheck_pool rg
             JOIN (SELECT client_sick_time_pool_id,
                          eor_employee_id,
                          rule_id,
                          MIN(work_start_date) AS work_start_date
                   FROM   #zz_hourly_cards_list_final
                   GROUP  BY
                    client_sick_time_pool_id,
                    eor_employee_id,
                    rule_id) zf ON zf.client_sick_time_pool_id = rg.client_sick_time_pool_id
                                   AND zf.eor_employee_id = rg.eor_employee_id
                                   AND rg.rule_id = zf.rule_id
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
             org.dg = isnull(DATEDIFF(DAY, a.last_worked_date, Org.first_start_date), 1)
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

  ;
      WITH lwdpoolcheck_pool
           AS (SELECT cl.client_sick_time_pool_id,
                      sw.eor_employee_id,
                      sw.rule_id,
                      MAX(sw.last_worked_date) AS Last_Worked_Date
               FROM   CapsPay.Sick_Time_Accrual_Caps_Weekly_Data sw
               JOIN   CapsPay.Cl_Client cl ON cl.client_id = sw.client_id
                                              AND cl.is_deleted = 0
               JOIN   #tmp_for_rehiregapcheck_pool rg ON rg.client_sick_time_pool_id = cl.client_sick_time_pool_id
                                                         AND rg.eor_employee_id = sw.eor_employee_id
                                                         AND rg.rule_id = sw.rule_id
               GROUP  BY
                cl.client_sick_time_pool_id,
                sw.eor_employee_id,
                sw.rule_id)
      UPDATE Org
      SET    org.last_worked_date = a.last_worked_date,
             org.dg = isnull(DATEDIFF(DAY, a.last_worked_date, Org.first_start_date), 1)
      FROM   #tmp_for_rehiregapcheck_pool org
             JOIN (SELECT sw.client_sick_time_pool_id,
                          sw.eor_employee_id,
                          sw.rule_id,
                          sw.last_worked_date AS Last_Worked_Date
                   FROM   lwdpoolcheck_pool sw
                   JOIN   #tmp_for_rehiregapcheck_pool rg ON rg.client_sick_time_pool_id = sw.client_sick_time_pool_id
                                                             AND rg.eor_employee_id = sw.eor_employee_id
                                                             AND rg.rule_id = sw.rule_id
                   WHERE  sw.last_worked_date != rg.last_worked_date
                  /*below logic not working when employee worked in multiple years and processed all batches same time. 
                  PYC coming up incorrect, because of incorrect last worked date, rehire is being applied.
                                       AND NOT EXISTS (SELECT 1
                                                     FROM   #tmpyear
                                                     WHERE  iteration = 1
                                                            AND prev_data = 1)*/) AS a ON org.client_sick_time_pool_id = a.client_sick_time_pool_id
                                                                                                       AND org.eor_employee_id = a.eor_employee_id
                                                                                                       AND org.rule_id = a.rule_id;

      UPDATE Wf
      SET    wf.first_worked_date = fempwd.work_start_date
      FROM   #tmp_weekly_final_data wf
             JOIN (SELECT client_id,
                          eor_employee_id,
                          work_state,
                          city,
                          MIN(work_start_date) AS work_start_date,
                          MAX(work_end_date) AS work_end_date
                   FROM   #first_work_date_empwd
				   WHERE ISNULL(city,'')!=''
                   GROUP  BY
                    client_id,
                    eor_employee_id,
                    work_state,
                    city
					UNION ALL
					SELECT client_id,
                          eor_employee_id,
                          work_state,
                          '' AS city,
                          MIN(work_start_date) AS work_start_date,
                          MAX(work_end_date) AS work_end_date
                   FROM   #first_work_date_empwd
                   GROUP  BY
                    client_id,
                    eor_employee_id,
                    work_state) AS fempwd ON fempwd.client_id = wf.client_id
                                       AND wf.eor_employee_id = fempwd.eor_employee_id
                                       AND fempwd.work_state = wf.work_state
                                       AND fempwd.city = wf.city
                                       AND wf.client_sick_time_pool_id IS NULL
      WHERE  EXISTS (SELECT 1
                     FROM   #employee_work_days_final empdf
                     WHERE  empdf.eor_employee_id = fempwd.eor_employee_id
                            AND Wf.work_state = empdf.work_state
                            AND isnull(Wf.city, '') = isnull(empdf.city, '')
                            AND empdf.client_id = Wf.client_id
                            /*below condition not working when for scenarios mentioned in #6076 by Alexi on 201-03-05 scenarios 5.3 and 7.3*/
							/*AND empdf.timecard_header_adjusted_from_id IS NOT NULL*/)

      IF OBJECT_ID('tempdb..#tmp_sick_time_accrual_caps_weekly_data') IS NOT NULL
        DROP TABLE #tmp_sick_time_accrual_caps_weekly_data

      SELECT *
      INTO   #tmp_sick_time_accrual_caps_weekly_data
      FROM   (SELECT t1.client_id,
                     t1.eor_employee_id,
                     t1.work_state,
                     t1.city AS city,
                     t1.worked_hours,
                     t1.sick_time_applied_hours,
                     t1.work_end_date,
                     t1.eor_hire_date,
                     CONVERT(DATE, NULL) AS rehire_date,
                     t1.pay_date,
                     t1.number_of_employees,
                     t1.numberofworkdays,
                     t1.totalnumberofworkdays,
                     format(GETDATE(), 'yyyy-MM-dd') AS last_run_date,
                     0 AS is_processed,
                     t1.first_worked_date,
                     t1.processed_week_number,
                     t1.total_worked_hours,
                     t1.rule_id,
                     t1.client_sick_time_rule_id,
                     t1.client_employee_sick_time_accrual_id,
                     t1.pool_sick_time_accrual_rule_id,
                     client_sick_time_pool_id
              FROM   #tmp_weekly_final_data t1) AS a


	  

    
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
                   total_worked_days,
                   rule_id,
                   client_sick_time_rule_id,
                   client_employee_sick_time_accrual_id,
                   pool_sick_time_accrual_rule_id,
                   client_sick_time_pool_id,
                   Updated_On,
		               Updated_By)
      SELECT client_id,
             eor_employee_id,
             work_state,
             ISNULL(city, ''),
             worked_hours AS worked_hours,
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
             totalnumberofworkdays,
             rule_id,
             client_sick_time_rule_id,
             client_employee_sick_time_accrual_id,
             pool_sick_time_accrual_rule_id,
             client_sick_time_pool_id,
             GETDATE(),
	           @P_User_Id
      FROM   #tmp_sick_time_accrual_caps_weekly_data;
  END; 
