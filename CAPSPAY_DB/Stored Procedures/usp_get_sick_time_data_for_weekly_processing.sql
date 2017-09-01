SET Ansi_nulls ON

Go

SET Quoted_identifier ON

Go

-- =============================================
-- Author:		Patil
-- Create date: 06/07/2015
-- Description:	Fetches sick time accrual weekly data for all clients.
-- =============================================
CREATE PROCEDURE [CapsPay].[usp_get_sick_time_data_for_weekly_processing]
AS
  BEGIN
      -- SET NOCOUNT ON added to prevent extra result sets from
      -- interfering with SELECT statements.
      IF OBJECT_ID('tempdb..#zz_hourly_cards_list') IS NOT NULL
        DROP TABLE #zz_hourly_cards_list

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
                   WHEN (tch.rate_units = 'D' OR tch.rate_units = 'W') AND (tcg.g_hours = 1 OR tcg.g_hours = -1)
                        AND hso.description LIKE '%EXEMPT%' THEN
                     tcg.g_hours * 8
				   ELSE tcg.g_hours
                 END AS worked_hours,
                 COALESCE(tcg.location_id, tch.location_id) AS location_id,
                 COALESCE(map.city, '') AS city,
                 loc.zip,
                 tcg.work_state,
                 sheet.pay_date,
                 tch.timecard_type_id,
                 1 AS is_worked_hours -- , pcg.* 
      INTO       #zz_hourly_cards_list
      FROM       Capspay.Tc_Timecard_Gross tcg WITH (Nolock)
      INNER JOIN Capspay.Tc_Timecard_Header tch WITH (Nolock) ON tch.timecard_header_id = tcg.timecard_header_id
      INNER JOIN Capspay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                        AND pb.is_deleted = 0
      INNER JOIN Capspay.Cl_Project cpl ON cpl.project_id = pb.project_id
                                           AND cpl.is_deleted = 0
      -- INNER JOIN CapsPay.Cl_Client cl ON cl.Client_Id = cpl.Client_Id AND cl.Is_Deleted = 0
      INNER JOIN Capspay.Ps_Pay_Sheet sheet WITH (Nolock) ON sheet.pay_sheet_id = tch.pay_sheet_id
      INNER JOIN Capspay.Pr_Invoice_Group ig WITH (Nolock) ON ig.invoice_group_id = sheet.invoice_group_id
      -- INNER JOIN CapsPay.Cl_Project_Location loc  WITH (NOLOCK) ON loc.Project_Location_Id = tcg.Project_Location_Id
      INNER JOIN Capspay.Em_Project_Employee epe ON epe.project_employee_id = tch.project_employee_id
                                                    AND epe.is_deleted = 0
      INNER JOIN Capspay.Cl_Project_Location loc WITH (Nolock) ON loc.project_id = epe.project_id
                                                                  AND loc.Project_Location_Id = COALESCE(tcg.Project_Location_Id, tch.Project_Location_Id)	
      INNER JOIN Capspay.Pr_Pay_Type pt WITH (Nolock) ON pt.pay_type_id = tcg.pay_type_id
      INNER JOIN Capspay.Em_Occupation eo WITH (Nolock) ON eo.occupation_id = tch.occupation_id
      INNER JOIN Capspay.Hg_Schedule_Occupation hso WITH (Nolock) ON hso.schedule_occupation_id = COALESCE(tcg.schedule_occupation_id, eo.schedule_occupation_id)
      LEFT JOIN  Capspay.sick_time_city_zip_code_mapping map WITH (Nolock) ON map.state = loc.state
                                                                              AND loc.zip BETWEEN map.zip_from AND map.zip_to
																			  AND tcg.Work_Start_Date >= map.effective_date
      WHERE      tcg.is_deleted = 0
                 AND tch.is_deleted = 0
                 AND sheet.is_deleted = 0
                 AND ig.is_deleted = 0
                 AND loc.is_deleted = 0
                 AND pt.is_deleted = 0
                 AND ig.is_sent_to_accounting = 1
                 AND pt.is_sicktime_accrual = 1
                 AND cpl.is_sick_time_accrual = 1
                 -- AND tch.Is_Sick_Time_Accrual = 1
                 -- AND ig.EorId = 3
                 --AND sheet.Eor_Employee_Id = 1412534
                 -- AND pcg.idclient = 8161
                 -- AND ig.idInvoice_group = 142266
                 AND tch.timecard_type_id != 5
                 AND sheet.pay_date BETWEEN Format(Getdate() - 7, 'yyyy-MM-dd') AND  Format(Getdate(), 'yyyy-MM-dd')
                 AND YEAR(tcg.work_start_date) = 2017
                 AND loc.state IN (SELECT DISTINCT State FROM CapsPay.Sick_Time_Accrual_Rule WHERE Is_Active = 1 AND is_deleted = 0)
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
      FROM       Capspay.Tc_Timecard_Gross tcg WITH (Nolock)
      INNER JOIN Capspay.Tc_Timecard_Header tch WITH (Nolock) ON tch.timecard_header_id = tcg.timecard_header_id
      INNER JOIN Capspay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                        AND pb.is_deleted = 0
      INNER JOIN Capspay.Cl_Project cpl ON cpl.project_id = pb.project_id
                                           AND cpl.is_deleted = 0
      -- INNER JOIN CapsPay.Cl_Client cl ON cl.Client_Id = cpl.Client_Id AND cl.Is_Deleted = 0		   
      INNER JOIN Capspay.Ps_Pay_Sheet sheet WITH (Nolock) ON sheet.pay_sheet_id = tch.pay_sheet_id
      INNER JOIN Capspay.Pr_Invoice_Group ig WITH (Nolock) ON ig.invoice_group_id = sheet.invoice_group_id
      INNER JOIN Capspay.Em_Project_Employee epe ON epe.project_employee_id = tch.project_employee_id
                                                    AND epe.is_deleted = 0
      INNER JOIN Capspay.Cl_Project_Location loc WITH (Nolock) ON loc.project_id = epe.project_id
                                                                  AND loc.Project_Location_Id = COALESCE(tcg.Project_Location_Id, tch.Project_Location_Id)	
      -- INNER JOIN CapsPay.Cl_Project_Location loc  WITH (NOLOCK) ON loc.Project_Location_Id = tcg.Project_Location_Id
      INNER JOIN Capspay.Pr_Pay_Type pt WITH (Nolock) ON pt.pay_type_id = tcg.pay_type_id
      INNER JOIN Capspay.Em_Occupation eo WITH (Nolock) ON eo.occupation_id = tch.occupation_id
      INNER JOIN Capspay.Hg_Schedule_Occupation hso WITH (Nolock) ON hso.schedule_occupation_id = COALESCE(tcg.schedule_occupation_id, eo.schedule_occupation_id)
      LEFT JOIN  Capspay.sick_time_city_zip_code_mapping map WITH (Nolock) ON map.state = loc.state
                                                                              AND loc.zip BETWEEN map.zip_from AND map.zip_to
																			  AND tcg.Work_Start_Date >= map.effective_date
      WHERE      tcg.is_deleted = 0
                 AND tch.is_deleted = 0
                 AND sheet.is_deleted = 0
                 AND ig.is_deleted = 0
                 AND loc.is_deleted = 0
                 AND pt.is_deleted = 0
                 AND ig.is_sent_to_accounting = 1
				 AND tch.timecard_type_id = 5
                 -- AND ig.EorId = 3
                 AND pt.is_sicktime_accrual = 1
                 AND cpl.is_sick_time_accrual = 1				 
                 -- AND tch.Is_Sick_Time_Accrual = 1
                 -- AND sheet.Eor_Employee_Id = 1412534
                 -- AND pcg.idclient = 8161
                 -- AND ig.idInvoice_group = 142266                 
                 AND sheet.pay_date BETWEEN Format(Getdate() - 7, 'yyyy-MM-dd') AND  Format(Getdate(), 'yyyy-MM-dd')
                 AND YEAR(tcg.work_start_date) = 2017
                 AND loc.state IN (SELECT DISTINCT State FROM CapsPay.Sick_Time_Accrual_Rule WHERE Is_Active = 1 AND is_deleted = 0)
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
                   WHEN hso.description NOT LIKE '%EXEMPT%' AND ig.Eor_Id = 1 THEN
                     tcg.g_hours
                   WHEN ((tcg.g_hours = 1 OR tcg.g_hours = -1 
							OR tcg.g_hours = 0.50 OR tcg.g_hours = -0.50)
							AND (ig.Eor_Id = 3 OR hso.description LIKE '%EXEMPT%')) THEN
						tcg.g_hours * 8 * (DATEDIFF(DAY, tcg.Work_Start_Date, tcg.Work_End_Date) + 1)
				   WHEN hso.description LIKE '%EXEMPT%'  THEN
						tcg.g_hours * 8
				   ELSE tcg.g_hours					   		    
				 END AS worked_hours,
                 COALESCE(tcg.location_id, tch.location_id) AS location_id,
                 COALESCE(map.city, '') AS city,
                 loc.zip,
                 tcg.work_state,
                 sheet.pay_date,
                 tch.timecard_type_id,
                 0 AS is_worked_hours
      FROM       Capspay.Tc_Timecard_Gross tcg WITH (Nolock)
      INNER JOIN Capspay.Tc_Timecard_Header tch WITH (Nolock) ON tch.timecard_header_id = tcg.timecard_header_id
      INNER JOIN Capspay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                        AND pb.is_deleted = 0
      INNER JOIN Capspay.Cl_Project cpl ON cpl.project_id = pb.project_id
                                           AND cpl.is_deleted = 0
      -- INNER JOIN CapsPay.Cl_Client cl ON cl.Client_Id = cpl.Client_Id AND cl.Is_Deleted = 0
      INNER JOIN Capspay.Ps_Pay_Sheet sheet WITH (Nolock) ON sheet.pay_sheet_id = tch.pay_sheet_id
      INNER JOIN Capspay.Pr_Invoice_Group ig WITH (Nolock) ON ig.invoice_group_id = sheet.invoice_group_id
      -- INNER JOIN CapsPay.Cl_Project_Location loc  WITH (NOLOCK) ON loc.Project_Location_Id = tcg.Project_Location_Id
      INNER JOIN Capspay.Em_Project_Employee epe ON epe.project_employee_id = tch.project_employee_id
                                                    AND epe.is_deleted = 0
      INNER JOIN Capspay.Cl_Project_Location loc WITH (Nolock) ON loc.project_id = epe.project_id
                                                                  AND loc.Project_Location_Id = COALESCE(tcg.Project_Location_Id, tch.Project_Location_Id)	
      INNER JOIN Capspay.Pr_Pay_Type pt WITH (Nolock) ON pt.pay_type_id = tcg.pay_type_id
      INNER JOIN Capspay.Em_Occupation eo WITH (Nolock) ON eo.occupation_id = tch.occupation_id
      INNER JOIN Capspay.Hg_Schedule_Occupation hso WITH (Nolock) ON hso.schedule_occupation_id = COALESCE(tcg.schedule_occupation_id, eo.schedule_occupation_id)
      LEFT JOIN  Capspay.sick_time_city_zip_code_mapping map WITH (Nolock) ON map.state = loc.state
                                                                              AND loc.zip BETWEEN map.zip_from AND map.zip_to
																			  AND tcg.Work_Start_Date >= map.effective_date
      WHERE      tcg.is_deleted = 0
                 AND tch.is_deleted = 0
                 AND sheet.is_deleted = 0
                 AND ig.is_deleted = 0
                 AND loc.is_deleted = 0
                 AND pt.is_deleted = 0
                 AND ig.is_sent_to_accounting = 1
                 AND cpl.is_sick_time_accrual = 1
                 -- AND ig.EorId = 3
                 -- AND pt.Is_Sicktime_Accrual = 1
                 -- AND tch.Is_Sick_Time_Accrual = 1
                 -- AND sheet.Eor_Employee_Id = 1412534
                 -- AND pcg.idclient = 8161
                 -- AND ig.idInvoice_group = 142266                 
                 AND pt.pay_type IN ('SICK', '91', '432', '328', '004')
                 AND sheet.pay_date BETWEEN Format(Getdate() - 7, 'yyyy-MM-dd') AND  Format(Getdate(), 'yyyy-MM-dd')
                 AND YEAR(tcg.work_start_date) = 2017
                 AND loc.state IN (SELECT DISTINCT State FROM CapsPay.Sick_Time_Accrual_Rule WHERE Is_Active = 1 AND is_deleted = 0);
				 

	  -- Hard code for warner brothers
	  UPDATE #zz_hourly_cards_list
	  set city = ''
	  where Work_State = 'CA' and  Client_Id  = 10057;				 

      --- SELECT SUM(worked_hours) FROM #zz_hourly_cards_list
      IF OBJECT_ID('tempdb..#zz_hourly_cards_list_final') IS NOT NULL
        DROP TABLE #zz_hourly_cards_list_final

	  SELECT client_id,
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
      INTO   #zz_hourly_cards_list_final
      FROM   #zz_hourly_cards_list t1
	  INNER JOIN CapsPay.Sick_Time_Accrual_Rule t2 
			ON COALESCE(t2.City, '') = COALESCE(t1.city, '') AND t1.Work_State = t2.State
										AND t2.Is_Deleted  = 0 AND t2.Is_Active  = 1
      WHERE t1.Work_Start_Date >= t2.Effective_Date
      GROUP  BY
        client_id,
        eor_employee_id,
        work_state,
        t1.city;

      IF OBJECT_ID('tempdb..#employee_work_days') IS NOT NULL
        DROP TABLE #employee_work_days

      SELECT     ig.client_id AS client_id,
                 sheet.eor_employee_id AS eor_employee_id,
                 tch.batch_id,
                 tch.timecard_header_id,
                 tcg.work_state,
                 tcg.work_start_date,
                 tcg.work_end_date,
                 DATEDIFF(Day, tcg.work_start_date, tcg.work_end_date)
                 + 1 AS numberOfWorkDays
      INTO       #employee_work_days
      FROM       Capspay.Ps_Pay_Sheet sheet WITH (Nolock)
      INNER JOIN #zz_hourly_cards_list_final t1 ON t1.eor_employee_id = sheet.eor_employee_id
      INNER JOIN Capspay.Pr_Invoice_Group ig WITH (Nolock) ON ig.invoice_group_id = sheet.invoice_group_id
      INNER JOIN (SELECT DISTINCT
                         client_id,
                         work_state
                  FROM   #zz_hourly_cards_list_final) tf1 ON tf1.client_id = ig.client_id
      INNER JOIN Capspay.Tc_Timecard_Header tch WITH (Nolock) ON tch.pay_sheet_id = sheet.pay_sheet_id
      INNER JOIN Capspay.Tc_Timecard_Gross tcg WITH (Nolock) ON tcg.timecard_header_id = tch.timecard_header_id
      WHERE      sheet.is_deleted = 0
                 AND ig.is_deleted = 0
                 AND tch.is_deleted = 0
                 AND tcg.is_deleted = 0
                 AND ig.is_sent_to_accounting = 1
                 -- AND ig.idClient = 8161
                 AND sheet.pay_date >= '2014-01-01'
                 AND tcg.work_start_date >= '2014-01-01'
      -- AND sheet.ideor_employee = 573561
      GROUP      BY
        ig.client_id,
        sheet.eor_employee_id,
        tch.batch_id,
        tch.timecard_header_id,
        tcg.work_start_date,
        tcg.work_end_date,
        tcg.work_state;

      -- WHERE Eor_Employee_Id = 1165286
      INSERT INTO Capspay.sick_time_accrual_caps_weekly_data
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
                   is_processed)
      SELECT     t1.client_id,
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
                 format(GETDATE(), 'yyyy-MM-dd'),
                 0 AS is_processed
      FROM       #zz_hourly_cards_list_final t1
      INNER JOIN Capspay.Eo_Eor_Employee ee WITH (Nolock) ON ee.eor_employee_id = t1.eor_employee_id
      INNER JOIN (SELECT     ig.client_id AS client_id,
                             COUNT(DISTINCT sheet.eor_employee_id) number_of_employees
                  FROM       Capspay.Ps_Pay_Sheet sheet
                  INNER JOIN Capspay.Pr_Invoice_Group ig WITH (Nolock) ON ig.invoice_group_id = sheet.invoice_group_id
                  WHERE      sheet.is_deleted = 0
                             AND ig.is_deleted = 0
                             --  AND ig.idClient = 8161
                             AND sheet.pay_date >= '2014-01-01'
                  GROUP      BY
                   ig.client_id) t2 ON t2.client_id = t1.client_id
     LEFT JOIN  (SELECT client_id,
                         eor_employee_id,                         
                         SUM(numberofworkdays) AS numberOfWorkDays,
						 Work_State
                  FROM   #employee_work_days
				  WHERE YEAR(work_start_date) = '2017'
                  GROUP  BY
                   client_id,
                   eor_employee_id,
				  Work_State) t3 ON t3.client_id = t1.client_id
                                     AND t3.eor_employee_id = t1.eor_employee_id                                     
									 AND t1.Work_State = t3.Work_State
									 
      WHERE      ee.is_deleted = 0;

      SELECT    DISTINCT
                t1.client_id clientId,
                t1.eor_employee_id AS eorEmployeeId,
                t1.work_state AS workState,
                t1.city AS city,
                t1.worked_hours AS workedHours,
                t1.sick_time_applied_hours AS sickTimeAppliedHours,
                t1.last_worked_date AS lastWorkedDate,
                t1.last_paid_date AS lastPaidDate,
                t1.hire_date AS hireDate,
                t1.rehire_date AS rehireDate,
                t1.last_worked_date AS lastWorkedDate,
                t1.client_employee_count AS clientEmployeeCount,
                t1.employee_work_days AS employeeWorkDays,
                t2.employee_accrual_id employeeAccrualId,
                t2.last_worked_date AS previousWorkedDate,
                COALESCE(t2.total_worked_hours, 0) AS totalWorkedHours,
                COALESCE(t2.total_sick_time_availble, 0) AS totalSickTimeAvailable,
                COALESCE(t2.total_sick_time_taken, 0) AS totalSickTimeTaken,
                COALESCE(t2.prev_year_sick_time_available, 0) AS prevYearSickTimeAvailable,
                COALESCE(t2.partial_hours, 0) AS partialHours,
			    CASE WHEN COALESCE(t4.Max_Accrual_Per_Year, 0) > 0 
					THEN t4.Max_Accrual_Per_Year
				ELSE 
					COALESCE(t3.Max_Accrual_Per_Year, 0) 
				END AS clientMaxAccrualPerYear
      FROM      Capspay.sick_time_accrual_caps_weekly_data t1
	  LEFT JOIN CapsPay.Client_Sick_Time_Accrual_Rule t3 ON t3.Client_Id = t1.Client_Id AND t3.Is_Deleted = 0
	  LEFT JOIN CapsPay.Client_Employee_Sick_Time_Accrual t4 ON t4.Client_Id = t1.Client_Id AND t4.Eor_Employee_Id = t1.Eor_Employee_Id 
      LEFT JOIN Capspay.sick_time_accrual_processed_data t2 ON t1.client_id = t2.client_id
                                                               AND t1.eor_employee_id = t2.eor_employee_id
                                                               AND t1.work_state = t2.work_state
                                                               AND COALESCE(t1.city, '') = COALESCE(t2.city, '')
                                                               AND t2.last_run_date = (SELECT MAX(t4.last_run_date)
                                                                                       FROM   Capspay.sick_time_accrual_processed_data t4
                                                                                       WHERE  t4.client_id = t2.client_id
                                                                                              AND t4.eor_employee_id = t2.eor_employee_id
                                                                                              AND t4.work_state = t2.work_state
                                                                                              AND COALESCE(t4.city, '') = COALESCE(t2.city, ''))
      WHERE     t1.is_processed = 0
      ORDER     BY
        t1.eor_employee_id;
  END 
