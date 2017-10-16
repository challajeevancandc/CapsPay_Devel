SET ANSI_NULLS ON;

GO

SET QUOTED_IDENTIFIER ON;

GO

-- =============================================
-- Author:		Patil
-- Create date: 06/07/2015
-- Description:	Fetches sick time accrual weekly data for all clients.
-- =============================================
CREATE PROCEDURE [CapsPay].[usp_get_sick_time_data_for_weekly_processing] @P_Invoice_Group_Ids VARCHAR(MAX)
AS
    SET NOCOUNT ON

  BEGIN

      IF ISNULL(@P_Invoice_Group_Ids, '') = ''
        SET @P_Invoice_Group_Ids = NULL

	   DECLARE @Sql NVARCHAR(Max);
	    CREATE TABLE #tmp_invg_id
        (
           invoice_group_id BIGINT
        )

      SET @Sql='INSERT INTO #tmp_invg_id Select '
               + REPLACE(@P_Invoice_Group_Ids, ',', ' UNION ALL Select ')

      EXEC sp_executesql
        @Sql

      DECLARE @paysheet TABLE
        (
           pay_sheet_id     BIGINT,
           eor_employee_id  BIGINT,
           pay_date         DATE,
           invoice_group_id BIGINT,
           eor_id           TINYINT
        );

      INSERT INTO @paysheet
      SELECT     ps.pay_sheet_id,
                 ps.eor_employee_id,
                 ps.pay_date,
                 ps.invoice_group_id,
                 invg.eor_id
      FROM       CapsPay.Ps_Pay_Sheet ps
      INNER JOIN CapsPay.Pr_Invoice_Group invg ON invg.invoice_group_id = ps.invoice_group_id
                                                  AND invg.is_deleted = 0
      WHERE      (@P_Invoice_Group_Ids IS NULL
                  AND ps.pay_date BETWEEN FORMAT(GETDATE() - 7, 'yyyy-MM-dd') AND FORMAT(GETDATE(), 'yyyy-MM-dd'))
                 AND ps.is_deleted = 0
                 AND invg.is_sent_to_accounting = 1
      UNION ALL
      SELECT     ps.pay_sheet_id,
                 ps.eor_employee_id,
                 ps.pay_date,
                 ps.invoice_group_id,
                 invg.eor_id
      FROM       CapsPay.Ps_Pay_Sheet ps
      INNER JOIN CapsPay.Pr_Invoice_Group invg ON invg.invoice_group_id = ps.invoice_group_id
                                                  AND invg.is_deleted = 0
      WHERE      ps.invoice_group_id IN (SELECT * FROM #tmp_invg_id) 
                 AND ps.is_deleted = 0
                 AND invg.is_sent_to_accounting = 1;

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
                   WHEN tch.rate_units = 'H'
                         OR hso.description NOT LIKE '%EXEMPT%' THEN
                     tcg.g_hours
                   WHEN (tch.rate_units = 'D'
                          OR tch.rate_units = 'W')
                        AND (tcg.g_hours = 1
                              OR tcg.g_hours = -1)
                        AND hso.description LIKE '%EXEMPT%' THEN
                     tcg.g_hours * 8
                   ELSE
                     tcg.g_hours
                 END AS worked_hours,
                 COALESCE(tcg.location_id, tch.location_id) AS location_id,
                 COALESCE(map.city, '') AS city,
                 loc.zip,
                 tcg.work_state,
                 sheet.pay_date,
                 tch.timecard_type_id,
                 1 AS is_worked_hours -- , pcg.* 
      INTO       #zz_hourly_cards_list
      FROM       @paysheet sheet
      INNER JOIN Capspay.Tc_Timecard_Header tch WITH ( NOLOCK ) ON sheet.pay_sheet_id = tch.pay_sheet_id
                                                                   AND tch.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Gross tcg WITH ( NOLOCK ) ON tcg.timecard_header_id = tch.timecard_header_id
                                                                  AND tcg.is_deleted = 0
      INNER JOIN Capspay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                        AND pb.is_deleted = 0
      INNER JOIN Capspay.Cl_Project cpl ON cpl.project_id = pb.project_id
                                           AND cpl.is_deleted = 0
      INNER JOIN Capspay.Em_Project_Employee epe ON epe.project_employee_id = tch.project_employee_id
                                                    AND epe.is_deleted = 0
      INNER JOIN Capspay.Cl_Project_Location loc WITH ( NOLOCK ) ON loc.project_id = epe.project_id
                                                                    AND loc.project_location_id = COALESCE(tcg.project_location_id, tch.project_location_id)
                                                                    AND loc.is_deleted = 0
      INNER JOIN Capspay.Pr_Pay_Type pt WITH ( NOLOCK ) ON pt.pay_type_id = tcg.pay_type_id
                                                           AND pt.is_deleted = 0
      INNER JOIN Capspay.Em_Occupation eo WITH ( NOLOCK ) ON eo.occupation_id = tch.occupation_id
                                                             AND eo.is_deleted = 0
      INNER JOIN Capspay.Hg_Schedule_Occupation hso WITH ( NOLOCK ) ON hso.schedule_occupation_id = COALESCE(tcg.schedule_occupation_id, eo.schedule_occupation_id)
      LEFT JOIN  Capspay.Sick_Time_City_Zip_Code_Mapping map WITH ( NOLOCK ) ON map.state = loc.state
                                                                                AND loc.zip BETWEEN map.zip_from AND map.zip_to
                                                                                AND tcg.work_start_date >= map.effective_date
      INNER JOIN CapsPay.Sick_Time_Accrual_Rule sickRule ON sickRule.state = tcg.work_state
                                                            AND sickRule.is_deleted = 0
                                                            AND tcg.work_start_date >= sickRule.effective_date
                                                            AND sickRule.city = COALESCE(map.city, '')
      WHERE      pt.is_sicktime_accrual = 1
                 AND cpl.is_sick_time_accrual = 1
                 AND tch.timecard_type_id != 5
                 AND YEAR(tcg.work_start_date) = 2017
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
                 COALESCE(tcg.sick_time_hours, 0) worked_hours,
                 COALESCE(tcg.location_id, tch.location_id) AS location_id,
                 COALESCE(map.city, '') AS city,
                 loc.zip,
                 tcg.work_state,
                 sheet.pay_date,
                 tch.timecard_type_id,
                 1 AS is_worked_hours
      FROM       @paysheet sheet
      INNER JOIN Capspay.Tc_Timecard_Header tch WITH ( NOLOCK ) ON sheet.pay_sheet_id = tch.pay_sheet_id
                                                                   AND tch.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Gross tcg WITH ( NOLOCK ) ON tcg.timecard_header_id = tch.timecard_header_id
                                                                  AND tcg.is_deleted = 0
                                                                  AND YEAR(tcg.work_start_date) = 2017
      INNER JOIN Capspay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                        AND pb.is_deleted = 0
      INNER JOIN Capspay.Cl_Project cpl ON cpl.project_id = pb.project_id
                                           AND cpl.is_deleted = 0
      INNER JOIN Capspay.Em_Project_Employee epe ON epe.project_employee_id = tch.project_employee_id
                                                    AND epe.is_deleted = 0
      INNER JOIN Capspay.Cl_Project_Location loc WITH ( NOLOCK ) ON loc.project_id = epe.project_id
                                                                    AND loc.project_location_id = COALESCE(tcg.project_location_id, tch.project_location_id)
                                                                    AND loc.is_deleted = 0
      INNER JOIN Capspay.Pr_Pay_Type pt WITH ( NOLOCK ) ON pt.pay_type_id = tcg.pay_type_id
                                                           AND pt.is_deleted = 0
      INNER JOIN Capspay.Em_Occupation eo WITH ( NOLOCK ) ON eo.occupation_id = tch.occupation_id
                                                             AND eo.is_deleted = 0
      INNER JOIN Capspay.Hg_Schedule_Occupation hso WITH ( NOLOCK ) ON hso.schedule_occupation_id = COALESCE(tcg.schedule_occupation_id, eo.schedule_occupation_id)
                                                                       AND hso.is_deleted = 0
      LEFT JOIN  Capspay.Sick_Time_City_Zip_Code_Mapping map WITH ( NOLOCK ) ON map.state = loc.state
                                                                                AND loc.zip BETWEEN map.zip_from AND map.zip_to
                                                                                AND tcg.work_start_date >= map.effective_date
      INNER JOIN CapsPay.Sick_Time_Accrual_Rule sickRule ON sickRule.state = tcg.work_state
                                                            AND sickRule.is_deleted = 0
                                                            AND tcg.work_start_date >= sickRule.effective_date
                                                            AND sickRule.city = COALESCE(map.city, '')
      WHERE      tch.timecard_type_id = 5
                 AND pt.is_sicktime_accrual = 1
                 AND cpl.is_sick_time_accrual = 1
                 AND YEAR(tcg.work_start_date) = 2017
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
                   WHEN hso.description NOT LIKE '%EXEMPT%'
                        AND sheet.eor_id = 1 THEN
                     tcg.g_hours
                   WHEN ((tcg.g_hours = 1
                           OR tcg.g_hours = -1
                           OR tcg.g_hours = 0.50
                           OR tcg.g_hours = -0.50)
                         AND (sheet.eor_id = 3
                               OR hso.description LIKE '%EXEMPT%')) THEN
                     tcg.g_hours * 8 * (DATEDIFF(DAY, tcg.work_start_date, tcg.work_end_date)
                                        + 1)
                   WHEN hso.description LIKE '%EXEMPT%' THEN
                     tcg.g_hours * 8
                   ELSE
                     tcg.g_hours
                 END AS worked_hours,
                 COALESCE(tcg.location_id, tch.location_id) AS location_id,
                 COALESCE(map.city, '') AS city,
                 loc.zip,
                 tcg.work_state,
                 sheet.pay_date,
                 tch.timecard_type_id,
                 0 AS is_worked_hours
      FROM       @paysheet sheet
      INNER JOIN Capspay.Tc_Timecard_Header tch WITH ( NOLOCK ) ON sheet.pay_sheet_id = tch.pay_sheet_id
                                                                   AND tch.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Gross tcg WITH ( NOLOCK ) ON tcg.timecard_header_id = tch.timecard_header_id
                                                                  AND tcg.is_deleted = 0
      INNER JOIN Capspay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                        AND pb.is_deleted = 0
      INNER JOIN Capspay.Cl_Project cpl ON cpl.project_id = pb.project_id
                                           AND cpl.is_deleted = 0
      INNER JOIN Capspay.Em_Project_Employee epe ON epe.project_employee_id = tch.project_employee_id
                                                    AND epe.is_deleted = 0
      INNER JOIN Capspay.Cl_Project_Location loc WITH ( NOLOCK ) ON loc.project_id = epe.project_id
                                                                    AND loc.project_location_id = COALESCE(tcg.project_location_id, tch.project_location_id)
                                                                    AND loc.is_deleted = 0
      INNER JOIN Capspay.Pr_Pay_Type pt WITH ( NOLOCK ) ON pt.pay_type_id = tcg.pay_type_id
                                                           AND pt.is_deleted = 0
      INNER JOIN Capspay.Em_Occupation eo WITH ( NOLOCK ) ON eo.occupation_id = tch.occupation_id
                                                             AND eo.is_deleted = 0
      INNER JOIN Capspay.Hg_Schedule_Occupation hso WITH ( NOLOCK ) ON hso.schedule_occupation_id = COALESCE(tcg.schedule_occupation_id, eo.schedule_occupation_id)
                                                                       AND hso.is_deleted = 0
      LEFT JOIN  Capspay.Sick_Time_City_Zip_Code_Mapping map WITH ( NOLOCK ) ON map.state = loc.state
                                                                                AND loc.zip BETWEEN map.zip_from AND map.zip_to
                                                                                AND tcg.work_start_date >= map.effective_date
      INNER JOIN CapsPay.Sick_Time_Accrual_Rule sickRule ON sickRule.state = tcg.work_state
                                                            AND sickRule.is_deleted = 0
                                                            AND tcg.work_start_date >= sickRule.effective_date
                                                            AND sickRule.city = COALESCE(map.city, '')
      WHERE      pt.pay_type IN ('SICK', '91', '432', '328', '004')
                 AND cpl.is_sick_time_accrual = 1
                 AND YEAR(tcg.work_start_date) = 2017
                 AND loc.state IN (SELECT DISTINCT
                                          state
                                   FROM   CapsPay.Sick_Time_Accrual_Rule
                                   WHERE  is_active = 1
                                          AND is_deleted = 0);

      -- Hard code for warner brothers
      UPDATE #zz_hourly_cards_list
      SET    city = ''
      WHERE  work_state = 'CA'
             AND client_id = 10057;

      IF OBJECT_ID('tempdb..#zz_hourly_cards_list_final') IS NOT NULL
        DROP TABLE #zz_hourly_cards_list_final;

      SELECT     client_id,
                 eor_employee_id,
                 MIN(work_start_date) AS work_start_date,
                 MAX(work_end_date) AS work_end_date,
                 SUM(CASE
                       WHEN is_worked_hours = 1 THEN
                         worked_hours
                       ELSE
                         0
                     END) AS worked_hours,
                 SUM(CASE
                       WHEN is_worked_hours = 0 THEN
                         worked_hours
                       ELSE
                         0
                     END) AS sick_time_applied_hours,
                 work_state,
                 t1.city,
                 MAX(pay_date) AS pay_date
      INTO       #zz_hourly_cards_list_final
      FROM       #zz_hourly_cards_list t1
      INNER JOIN CapsPay.Sick_Time_Accrual_Rule t2 ON COALESCE(t2.city, '') = COALESCE(t1.city, '')
                                                      AND t1.work_state = t2.state
                                                      AND t2.is_deleted = 0
                                                      AND t2.is_active = 1
      WHERE      t1.work_start_date >= t2.effective_date
      GROUP      BY
        client_id,
        eor_employee_id,
        work_state,
        t1.city;

      IF OBJECT_ID('tempdb..#employee_work_days') IS NOT NULL
        DROP TABLE #employee_work_days;

      SELECT     ig.client_id AS client_id,
                 sheet.eor_employee_id AS eor_employee_id,
                 tch.batch_id,
                 tch.timecard_header_id,
                 tcg.work_state,
                 tcg.work_start_date,
                 tcg.work_end_date,
                 DATEDIFF(DAY, tcg.work_start_date, tcg.work_end_date)
                 + 1 AS numberOfWorkDays,
                 zip.city AS city
      INTO       #employee_work_days
      FROM       Capspay.Ps_Pay_Sheet sheet WITH ( NOLOCK )
      INNER JOIN #zz_hourly_cards_list_final t1 ON t1.eor_employee_id = sheet.eor_employee_id
      INNER JOIN Capspay.Pr_Invoice_Group ig WITH ( NOLOCK ) ON ig.invoice_group_id = sheet.invoice_group_id
      INNER JOIN (SELECT DISTINCT
                         client_id,
                         work_state
                  FROM   #zz_hourly_cards_list_final) tf1 ON tf1.client_id = ig.client_id
      INNER JOIN Capspay.Tc_Timecard_Header tch WITH ( NOLOCK ) ON tch.pay_sheet_id = sheet.pay_sheet_id
      INNER JOIN Capspay.Tc_Timecard_Gross tcg WITH ( NOLOCK ) ON tcg.timecard_header_id = tch.timecard_header_id
      INNER JOIN Capspay.Cl_Project_Location loc WITH ( NOLOCK ) ON loc.project_location_id = COALESCE(tcg.project_location_id, tch.project_location_id)
                                                                    AND loc.is_deleted = 0
      LEFT JOIN  CapsPay.Sick_Time_City_Zip_Code_Mapping zip ON zip.state = loc.state
                                                                AND loc.zip BETWEEN zip.zip_from AND zip.zip_to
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

      INSERT INTO Capspay.Sick_Time_Accrual_Caps_Weekly_Data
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
                   first_worked_date)
      SELECT     DISTINCT
                 t1.client_id,
                 t1.eor_employee_id,
                 t1.work_state,
                 t1.city,
                 t1.worked_hours,
                 t1.sick_time_applied_hours,
                 t1.work_end_date,
                 ee.eor_hire_date,
                 NULL rehire_date,
                 t1.pay_date,
                 t2.number_of_employees,
                 COALESCE(t3.numberofworkdays, 0) AS numberOfWorkDays,
                 FORMAT(GETDATE(), 'yyyy-MM-dd'),
                 0 AS is_processed,
                 t1.work_start_date
      FROM       #zz_hourly_cards_list_final t1
      INNER JOIN Capspay.Eo_Eor_Employee ee WITH ( NOLOCK ) ON ee.eor_employee_id = t1.eor_employee_id
      INNER JOIN (SELECT     ig.client_id AS client_id,
                             COUNT(DISTINCT sheet.eor_employee_id) number_of_employees
                  FROM       Capspay.Ps_Pay_Sheet sheet
                  INNER JOIN Capspay.Pr_Invoice_Group ig WITH ( NOLOCK ) ON ig.invoice_group_id = sheet.invoice_group_id
                  WHERE      sheet.is_deleted = 0
                             AND ig.is_deleted = 0
                             AND sheet.pay_date >= '2014-01-01'
                  GROUP      BY
                   ig.client_id) t2 ON t2.client_id = t1.client_id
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
                               AND t1.city = t3.city
      WHERE      ee.is_deleted = 0;
  END;

GO 
