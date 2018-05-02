SET QUOTED_IDENTIFIER ON
SET ANSI_NULLS ON

GO

CREATE PROCEDURE [CapsPay].[usp_get_sick_time_data_for_weekly_processing_data_repair] @P_Invoice_Group_Ids VARCHAR(MAX),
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

      SELECT tcg.timecard_header_id,
             tcg.timecard_gross_id,
             tcg.union_local_id,
             tcg.work_start_date,
             tcg.work_end_date,
             tcg.schedule_occupation_id,
             tcg.pay_type_code,
             tcg.actual_work_hours,
             tcg.g_hours,
             tcg.work_state,
             tcg.project_location_id,
             tcg.pay_type_id,
             tcg.location_id,
             tcg.sick_time_hours,
             tcg.is_deleted
      INTO   #tcgross
      FROM   CapsPay.Tc_Timecard_Gross tcg
      JOIN   #tmp_tch_id tch ON tcg.timecard_header_id = tch.timecard_header_id
      JOIN   CapsPay.Tc_Timecard_Header tcho ON tcho.timecard_header_id = tcg.timecard_header_id
                                                AND tcho.is_deleted = 0
      WHERE  tcg.is_deleted = 0
             AND tcho.is_sick_time_processed = 0;

      /*2014 and 2015 data has inconsistency in project location id(nulls), impacting the sick time calculation. Below code to map project location id*/
      UPDATE Tcg
      SET    tcg.project_location_id = projloc.project_location_id
      FROM   CapsPay.Tc_Timecard_Header tch
             JOIN #tcgross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                  AND tcg.is_deleted = 0
             JOIN CapsPay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                         AND pb.is_deleted = 0
             JOIN CapsPay.Cl_Project proj ON proj.project_id = pb.project_id
                                             AND proj.is_deleted = 0
             JOIN CapsPay.Su_Location loc ON loc.location_id = ISNULL(tcg.location_id, tch.location_id)
             JOIN CapsPay.Cl_Project_Location projloc ON projloc.location_id = loc.location_id
                                                         AND projloc.project_id = proj.project_id
      WHERE  Tcg.project_location_id IS NULL
             AND ISNULL(loc.state, projloc.state) = Tcg.work_state
             AND tch.is_deleted = 0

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
                        AND ((hso.description LIKE '%EXEMPT%'
                              AND hso.description NOT LIKE '%NON EXEMPT%')
                              OR sheet.eor_id = 3) THEN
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
                        AND ((hso.description LIKE '%EXEMPT%'
                              AND hso.description NOT LIKE '%NON EXEMPT%')
                              OR sheet.eor_id = 3) THEN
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
                 0 AS woe_worked_hours,
                 0 AS woe_total_worked_hours,
                 CASE
                   WHEN (hso.description LIKE '%EXEMPT%'
                         AND hso.description NOT LIKE '%NON EXEMPT%') THEN
                     0
                   ELSE
                     1
                 END AS is_exempt
      INTO       #zz_hourly_cards_list
      FROM       #tmp_paysheet sheet
      INNER JOIN CapsPay.Tc_Timecard_Header tch WITH ( NOLOCK ) ON sheet.pay_sheet_id = tch.pay_sheet_id
                                                                   AND tch.is_deleted = 0
                                                                   AND tch.is_sick_time_processed = 0
      INNER JOIN #tcgross tcg WITH ( NOLOCK ) ON tcg.timecard_header_id = tch.timecard_header_id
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
      JOIN CapsPay.Cl_Client cl ON cl.Client_Id = cpl.Client_Id AND cl.Is_Deleted=0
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
                 0 AS woe_worked_hours,
                 0 AS woe_total_worked_hours,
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
      INNER JOIN #tcgross tcg WITH ( NOLOCK ) ON tcg.timecard_header_id = tch.timecard_header_id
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
      JOIN CapsPay.Cl_Client cl ON cl.Client_Id = cpl.Client_Id AND cl.Is_Deleted=0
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
                 END is_exempt
      FROM       #tmp_paysheet sheet
      INNER JOIN CapsPay.Tc_Timecard_Header tch WITH ( NOLOCK ) ON sheet.pay_sheet_id = tch.pay_sheet_id
                                                                   AND tch.is_deleted = 0
                                                                   AND tch.is_sick_time_processed = 0
      INNER JOIN #tcgross tcg WITH ( NOLOCK ) ON tcg.timecard_header_id = tch.timecard_header_id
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
      JOIN CapsPay.Cl_Client cl ON cl.Client_Id = cpl.Client_Id AND cl.Is_Deleted=0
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
                                   FROM   CapsPay.Sick_Time_Accrual_Rule
                                   WHERE  is_active = 1
                                          AND is_deleted = 0);

      /*Below Update statement is to fix for exempt employees if pay units more than one on the same day*/
      UPDATE T
      SET    t.worked_hours = T.woe_worked_hours,
             t.total_worked_hours = T.woe_total_worked_hours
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
             AND T.woe_worked_hours != T.worked_hours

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
        wdata.city;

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

GO 
