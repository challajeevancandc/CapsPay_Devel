SET QUOTED_IDENTIFIER ON;

GO

SET ANSI_NULLS ON;

GO

CREATE PROCEDURE [CapsPay].[usp_approve_batch] (@P_Batch_Id BIGINT)
AS
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

  BEGIN
      DECLARE @V_Cpjn_Id INT;
      DECLARE @V_Eor_Id INT;
      DECLARE @V_Error_Msg TABLE
        (
           id            INT IDENTITY,
           error_message VARCHAR(MAX),
           iswarning     BIT DEFAULT 0
        );
	 DECLARE @V_Pay_Date DATE=CONVERT(DATE,GETDATE());

	 DROP TABLE IF EXISTS #corpEmployees;

	 CREATE TABLE #corpEmployees
	 ( last4SSN VARCHAR(4),eor_employee_id INT,eor_loan_out_corp_id int,isActiveCorp BIT DEFAULT((0)));

		IF OBJECT_ID('tempdb..#emp_fed_id') IS NOT NULL
		DROP TABLE #emp_fed_id

		CREATE TABLE #emp_fed_id
		(Eor_Employee_W4_Fed_Id BIGINT,Eor_Employee_Id BIGINT, Effective_Date DATE);

		INSERT INTO #emp_fed_id(Eor_Employee_W4_Fed_Id,Eor_Employee_Id, Effective_Date)
		EXEC CapsPay.usp_eor_employee_w4_fed_details NULL,@P_Batch_Id,NULL,@V_Pay_Date;

      -- Automatic match of timecards if possible
      IF OBJECT_ID('tempdb..#zz_tch_employees') IS NOT NULL
        DROP TABLE #zz_tch_employees;

      IF OBJECT_ID('tempdb..#zz_tch') IS NOT NULL
        DROP TABLE #zz_tch;

      IF OBJECT_ID('tempdb..#zz_eor_employees') IS NOT NULL
        DROP TABLE #zz_eor_employees;

      IF OBJECT_ID('tempdb..#tmp_employee_id') IS NOT NULL
        DROP TABLE #tmp_employee_id;

      IF OBJECT_ID('tempdb..#tmp_sick_data') IS NOT NULL
        DROP TABLE #tmp_sick_data;

      IF OBJECT_ID('tempdb..#tmp_gross_lines') IS NOT NULL
        DROP TABLE #tmp_gross_lines

      -- To check Batch is in Open or not
      INSERT INTO @V_Error_Msg
      SELECT error_msg,
             0
      FROM   (SELECT 'isApproved - Batch is already Approved' AS Error_msg
              FROM   Capspay.Pa_Batch
              WHERE  batch_id = @P_Batch_Id
                     AND is_deleted = 0
                     AND batch_status NOT IN ('Open', 'Submitted', 'InReview','Completed-ING')) AS a;

      IF EXISTS (SELECT 1
                 FROM   @V_Error_Msg
                 WHERE  iswarning = 0)
        BEGIN
            SELECT error_message
            FROM   @V_Error_Msg;

            RETURN;
        END;

      -- Ticket# 1373  Updating tcg with batch's CPJN# if tcg has no CPJN#
      UPDATE tcg
      SET    Client_Prod_Job_Num_Id = pb.client_prod_job_num_id
      FROM   CapsPay.tc_timecard_gross tcg
             INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = tcg.timecard_header_id
                                                          AND tch.is_deleted = 0
             INNER JOIN Capspay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                               AND pb.is_deleted = 0
      WHERE  tch.batch_id = @P_Batch_Id
             AND tcg.client_prod_job_num_id IS NULL
             AND pb.client_prod_job_num_id IS NOT NULL;

      -- To update pay type sick time accrual
      UPDATE tcg
      SET    tcg.Is_Pay_Type_Sick_Time_Accrual = pt.is_sicktime_accrual
      FROM   CapsPay.tc_timecard_gross tcg
             INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.timecard_header_id = tcg.timecard_header_id
                                                          AND tch.is_deleted = 0
             INNER JOIN CapsPay.Pr_Pay_Type pt ON pt.pay_type_id = isNull(tcg.pay_type_Id,0)
                                                  AND pt.is_deleted = 0
             JOIN CapsPay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                         AND pb.is_deleted = 0
      WHERE  pb.batch_type IN ('Adjustment', 'Reissue-Checks', 'Accr-Payout')
             AND tcg.is_pay_type_sick_time_accrual = 0
             AND pb.batch_id = @P_Batch_Id
             AND tcg.is_deleted = 0;

      SELECT     @V_Eor_Id = cl.eor_id
      FROM       Capspay.Cl_Client cl WITH ( NOLOCK )
      INNER JOIN Capspay.Cl_Project cp WITH ( NOLOCK ) ON cp.client_id = cl.client_id
      INNER JOIN Capspay.Pa_Batch pb WITH ( NOLOCK ) ON pb.project_id = cp.project_id
      WHERE      cl.is_deleted = 0
                 AND cp.is_deleted = 0
                 AND pb.is_deleted = 0
                 AND pb.batch_id = @P_Batch_Id;

      SELECT     tch.timecard_header_id,
                 em.employee_id,
                 em.last_name,
                 em.first_name,
                 em.ssn
      INTO       #zz_tch
      FROM       Capspay.Tc_Timecard_Header tch
      INNER JOIN Capspay.Em_Project_Employee epe ON epe.project_employee_id = tch.project_employee_id
      INNER JOIN Capspay.Em_Employee em ON em.employee_id = epe.employee_id
      WHERE      tch.is_deleted = 0
                 AND epe.is_deleted = 0
                 AND em.is_deleted = 0
                 AND tch.batch_id = @P_Batch_Id
                 AND tch.eor_employee_id IS NULL;

      SELECT DISTINCT
             last_name,
             first_name,
             ssn
      INTO   #zz_tch_employees
      FROM   #zz_tch;

      SELECT     eo.eor_employee_master_id,
                 em.first_name,
                 em.last_name,
                 em.ssn,
                 MAX(eo.eor_employee_id) AS eor_employee_id
      INTO       #zz_eor_employees
      FROM       Capspay.Eo_Eor_Employee eo
      INNER JOIN Capspay.Eo_Eor_Employee_Master em ON em.eor_employee_master_id = eo.eor_employee_master_id
      INNER JOIN #zz_tch_employees t1 ON t1.first_name = em.first_name
                                         AND t1.last_name = em.last_name
                                         AND t1.ssn = em.ssn
      WHERE      eo.is_deleted = 0
                 AND em.is_deleted = 0
                 AND eo.eor_id = @V_Eor_Id
      GROUP      BY
        eo.eor_employee_master_id,
        em.first_name,
        em.last_name,
        em.ssn
      HAVING
        COUNT(eo.eor_employee_id) = 1;

      UPDATE Capspay.Tc_Timecard_Header
      SET    eor_employee_id = t2.eor_employee_id,
             updated_on = GETDATE()
      FROM   Capspay.Tc_Timecard_Header tch
             INNER JOIN #zz_tch t1 ON t1.timecard_header_id = tch.timecard_header_id
             INNER JOIN #zz_eor_employees t2 ON t2.first_name = t1.first_name
                                                AND t1.last_name = t2.last_name
                                                AND t1.ssn = t2.ssn
      WHERE  tch.is_deleted = 0;

      UPDATE Capspay.Em_Employee
      SET    eor_employee_id = t2.eor_employee_id,
             updated_on = GETDATE(),
             source = 'APPROVE_BATCH'
      FROM   Capspay.Em_Employee em
             INNER JOIN #zz_tch t1 ON em.employee_id = t1.employee_id
             INNER JOIN #zz_eor_employees t2 ON t2.first_name = t1.first_name
                                                AND t1.last_name = t2.last_name
                                                AND t1.ssn = t2.ssn
      WHERE  em.is_deleted = 0;

      -- 
      --Gross lines table for further process
      SELECT *
      INTO   #tmp_gross_lines
      FROM   (
             --Gross
             SELECT          tch.timecard_header_id,
                             COALESCE(tcg.client_prod_job_num_id, tcd.client_prod_job_num_id, tch.client_prod_job_num_id) AS Client_Prod_Job_Num_Id,
                             occ.occupation_id,
                             sched_occ.schedule_occupation_id,
                             sched_occ.occ_code,
                             ISNULL(tcg.work_start_date, tcd.g_date) AS Work_Start_Date,
                             tcg.pay_type,
                             tcg.pay_type_id,
                             tch.eor_employee_id,
                             cont.contract_id,
                             un.union_local_id,
                             proj_loc.project_location_id,
                             ISNULL(tcg.work_end_date, tcd.g_date) AS Work_End_Date,
                             tcg.work_state,
                             tcg.g_gross AS pay_amount,
                             tcg.is_pensionable AS is_fringeable,
                             pb.project_id,
                             tch.timecard_header_adjusted_from_id,
                             tcg.timecard_gross_id,
                             NULL AS timecard_expense_id,
                             NULL AS Timecard_Other_Pay_Id,
                             tcg.work_status,
                             tcg.work_zone,
                             tcg.is_on_prod,
                             tcg.work_day_num,
							 sched_occ.Schedule_Id,
                             CASE WHEN (tcg.Work_Start_Date IS NULL OR tcg.Work_End_Date IS NULL OR tcd.G_Date IS NULL)
                             THEN 1 ELSE 0 END AS isEmptyWorkDate,
                             clemp.First_Name,
                             clemp.Last_Name,
                             clemp.Ssn
             FROM            Capspay.Tc_Timecard_Header tch
             INNER JOIN      Capspay.Tc_Timecard_Day tcd ON tcd.timecard_header_id = tch.timecard_header_id
                                                            AND tcd.is_deleted = 0
             INNER JOIN      CapsPay.vw_tc_timecard_gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                              AND tcg.timecard_day_id = tcd.timecard_day_id
                                                              AND tcg.is_deleted = 0
             INNER JOIN      Capspay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                                    AND pb.is_deleted = 0
             INNER JOIN      Capspay.Em_Occupation occ ON occ.occupation_id = ISNULL(tcg.occupation_id, tch.occupation_id)
                                                          AND occ.is_deleted = 0
             INNER JOIN      Capspay.Hg_Schedule_Occupation sched_occ ON sched_occ.schedule_occupation_id = occ.schedule_occupation_id
                                                                         AND sched_occ.is_deleted = 0
             INNER JOIN      Capspay.Cl_Project_Location proj_loc ON proj_loc.project_location_id = COALESCE(tcg.project_location_id, tcd.project_location_id)
                                                                     AND proj_loc.is_deleted = 0
             INNER JOIN      Capspay.Su_Location loc ON loc.location_id = COALESCE(proj_loc.location_id, tcd.location_id)
                                                        AND loc.is_deleted = 0
             INNER JOIN      Capspay.Hg_Contract cont ON cont.contract_id = ISNULL(tcg.contract_id, tch.contract_id)
                                                         AND cont.is_deleted = 0
             INNER JOIN      Capspay.Ax_Union_Local un ON un.union_local_id = ISNULL(tcg.union_local_id, tch.union_local_id)
                                                          AND un.is_deleted = 0
             LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Tk tch_tk ON tch_tk.timecard_header_id = tch.timecard_header_id
                                                                     AND tch_tk.is_deleted = 0
             INNER JOIN CapsPay.Em_Project_Employee projemp ON projemp.Project_Employee_Id = tch.Project_Employee_Id AND projemp.Is_Deleted=0
             INNER JOIN CapsPay.Em_Employee clemp ON clemp.Employee_Id = projemp.Employee_Id AND clemp.Is_Deleted=0
                             AND tch.batch_id = @P_Batch_Id
             UNION ALL
             --Hour card expenses with no timecard day
             SELECT          tch.timecard_header_id,
                             COALESCE(tcg.client_prod_job_num_id, tch.client_prod_job_num_id) AS Client_Prod_Job_Num_Id,
                             occ.occupation_id,
                             sched_occ.schedule_occupation_id,
                             sched_occ.occ_code,
                             tcg.work_start_date AS Work_Start_Date,
                             tcg.pay_type,
                             tcg.pay_type_id,
                             tch.eor_employee_id,
                             cont.contract_id,
                             un.union_local_id,
                             proj_loc.project_location_id,
                             tcg.work_end_date AS Work_End_Date,
                             tcg.work_state,
                             tcg.g_gross AS pay_amount,
                             tcg.is_pensionable AS is_fringeable,
                             pb.project_id,
                             tch.timecard_header_adjusted_from_id,
                             tcg.timecard_gross_id,
                             NULL AS timecard_expense_id,
                             NULL AS Timecard_Other_Pay_Id,
                             tcg.work_status,
                             tcg.work_zone,
                             tcg.is_on_prod,
                             tcg.work_day_num,
							 sched_occ.Schedule_Id,
                             CASE WHEN (tcg.Work_Start_Date IS NULL OR tcg.Work_End_Date IS NULL )
                             THEN 1 ELSE 0 END AS isEmptyWorkDate,
                             clemp.First_Name,
                             clemp.Last_Name,
                             clemp.Ssn
             FROM            Capspay.Tc_Timecard_Header tch
             INNER JOIN      CapsPay.vw_tc_timecard_gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                              AND tcg.is_deleted = 0
             INNER JOIN      Capspay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                                    AND pb.is_deleted = 0
             INNER JOIN      Capspay.Em_Occupation occ ON occ.occupation_id = ISNULL(tcg.occupation_id, tch.occupation_id)
                                                          AND occ.is_deleted = 0
             INNER JOIN      Capspay.Hg_Schedule_Occupation sched_occ ON sched_occ.schedule_occupation_id = occ.schedule_occupation_id
                                                                         AND sched_occ.is_deleted = 0
             INNER JOIN      Capspay.Cl_Project_Location proj_loc ON proj_loc.project_location_id = tcg.project_location_id
                                                                     AND proj_loc.is_deleted = 0
             INNER JOIN      Capspay.Su_Location loc ON loc.location_id = proj_loc.location_id
                                                        AND loc.is_deleted = 0
             INNER JOIN      Capspay.Hg_Contract cont ON cont.contract_id = ISNULL(tcg.contract_id, tch.contract_id)
                                                         AND cont.is_deleted = 0
             INNER JOIN      Capspay.Ax_Union_Local un ON un.union_local_id = ISNULL(tcg.union_local_id, tch.union_local_id)
                                                          AND un.is_deleted = 0
             LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Tk tch_tk ON tch_tk.timecard_header_id = tch.timecard_header_id
                                                                     AND tch_tk.is_deleted = 0
             INNER JOIN CapsPay.Em_Project_Employee projemp ON projemp.Project_Employee_Id = tch.Project_Employee_Id AND projemp.Is_Deleted=0
             INNER JOIN CapsPay.Em_Employee clemp ON clemp.Employee_Id = projemp.Employee_Id AND clemp.Is_Deleted=0             
             WHERE           tch.is_deleted = 0
                             AND tcg.timecard_day_id IS NULL
                             AND tch.batch_id = @P_Batch_Id
             --Expenses
             UNION ALL
             SELECT          tch.timecard_header_id,
                             COALESCE(tce.client_prod_job_num_id, tch.client_prod_job_num_id) AS Client_Prod_Job_Num_Id,
                             occ.occupation_id,
                             sched_occ.schedule_occupation_id,
                             sched_occ.occ_code,
                             tce.expense_date AS Work_Start_Date,
                             exp_def.am_pay_code AS Pay_type,
                             tce.pay_type_id,
                             tch.eor_employee_id,
                             cont.contract_id,
                             un.union_local_id,
                             proj_loc.project_location_id,
                             tce.expense_date AS Work_End_Date,
                             loc.loc_state AS work_state,
                             tce.expense_amount AS pay_amount,
                             tce.is_fringeable AS is_fringeable,
                             pb.project_id,
                             tch.timecard_header_adjusted_from_id,
                             NULL AS Timecard_Gross_Id,
                             tce.timecard_expense_id,
                             NULL AS Timecard_Other_Pay_Id,
                             NULL AS work_status,
                             NULL AS work_zone,
                             NULL AS is_on_prod,
                             NULL AS work_day_num,
							 sched_occ.Schedule_Id,
                             CASE WHEN tce.Expense_Date IS NULL
                             THEN 1 ELSE 0 END AS isEmptyWorkDate,
                             clemp.First_Name,
                             clemp.Last_Name,
                             clemp.Ssn
             FROM            Capspay.Tc_Timecard_Header tch
             INNER JOIN      CapsPay.vw_tc_expense tce ON tce.timecard_header_id = tch.timecard_header_id
                                                       AND tce.is_deleted = 0
             INNER JOIN      Capspay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                                    AND pb.is_deleted = 0
             INNER JOIN      Capspay.Em_Occupation occ ON occ.occupation_id = tch.occupation_id
             INNER JOIN      Capspay.Hg_Schedule_Occupation sched_occ ON sched_occ.schedule_occupation_id = occ.schedule_occupation_id
                                                                         AND sched_occ.is_deleted = 0
             INNER JOIN      Capspay.Cl_Project_Location proj_loc ON proj_loc.project_location_id = ISNULL(tce.project_location_id, tch.project_location_id)
                                                                     AND proj_loc.is_deleted = 0
             INNER JOIN      Capspay.Su_Location loc ON loc.location_id = COALESCE(tce.location_id, proj_loc.location_id, tch.location_id)
                                                        AND loc.is_deleted = 0
             INNER JOIN      Capspay.Hg_Contract cont ON cont.contract_id = tch.contract_id
                                                         AND cont.is_deleted = 0
             INNER JOIN      Capspay.Ax_Union_Local un ON un.union_local_id = tch.union_local_id
                                                          AND un.is_deleted = 0
             INNER JOIN      Capspay.As_Expense_Definition exp_def ON exp_def.expense_definition_id = tce.expense_definition_id
                                                                      AND exp_def.is_deleted = 0
             LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Tk tch_tk ON tch_tk.timecard_header_id = tch.timecard_header_id
                                                                     AND tch_tk.is_deleted = 0
             INNER JOIN CapsPay.Em_Project_Employee projemp ON projemp.Project_Employee_Id = tch.Project_Employee_Id AND projemp.Is_Deleted=0
             INNER JOIN CapsPay.Em_Employee clemp ON clemp.Employee_Id = projemp.Employee_Id AND clemp.Is_Deleted=0 
             WHERE           tch.is_deleted = 0
                             AND ISNULL(tch.timecard_type_id, 0) != 5
                             AND tch.batch_id = @P_Batch_Id
              --Other Pay
              UNION ALL
              SELECT          tch.timecard_header_id,
                              tch.client_prod_job_num_id AS Client_Prod_Job_Num_Id,
                              occ.occupation_id,
                              sched_occ.schedule_occupation_id,
                              sched_occ.occ_code,
                              tco.other_pay_date AS Work_Start_Date,
                              other_pay_def.am_pay_code AS Pay_type,
                              tco.pay_type_id,
                              tch.eor_employee_id,
                              cont.contract_id,
                              un.union_local_id,
                              proj_loc.project_location_id,
                              tco.other_pay_date AS Work_End_Date,
                              loc.loc_state AS work_state,
                              tco.other_pay_total_gross AS pay_amount,
                              tco.is_fringeable,
                              pb.project_id,
                              tch.timecard_header_adjusted_from_id,
                              NULL AS Timecard_Gross_Id,
                              NULL AS Timecard_Expense_Id,
                              tco.timecard_other_pay_id,
                              NULL AS work_status,
                              NULL AS work_zone,
                              NULL AS is_on_prod,
                              NULL AS work_day_num,
							 sched_occ.Schedule_Id,
                             CASE WHEN tco.Other_Pay_Date IS NULL
                             THEN 1 ELSE 0 END AS isEmptyWorkDate,
                             clemp.First_Name,
                             clemp.Last_Name,
                             clemp.Ssn
              FROM            Capspay.Tc_Timecard_Header tch
              INNER JOIN      CapsPay.vw_Tc_Other_Pay tco ON tco.timecard_header_id = tch.timecard_header_id
                                                          AND tco.is_deleted = 0
              INNER JOIN      Capspay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                                     AND pb.is_deleted = 0
              INNER JOIN      Capspay.Em_Occupation occ ON occ.occupation_id = tch.occupation_id
              INNER JOIN      Capspay.Hg_Schedule_Occupation sched_occ ON sched_occ.schedule_occupation_id = occ.schedule_occupation_id
                                                                          AND sched_occ.is_deleted = 0
              INNER JOIN      Capspay.Cl_Project_Location proj_loc ON proj_loc.project_location_id = tch.project_location_id
                                                                      AND proj_loc.is_deleted = 0
              INNER JOIN      Capspay.Su_Location loc ON loc.location_id = proj_loc.location_id
                                                         AND loc.is_deleted = 0
              INNER JOIN      Capspay.Hg_Contract cont ON cont.contract_id = tch.contract_id
                                                          AND cont.is_deleted = 0
              INNER JOIN      Capspay.Ax_Union_Local un ON un.union_local_id = tch.union_local_id
                                                           AND un.is_deleted = 0
              INNER JOIN      Capspay.As_Other_Pay_Definition other_pay_def ON other_pay_def.other_pay_definition_id = tco.other_pay_definition_id
                                                                               AND other_pay_def.is_deleted = 0
              LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Tk tch_tk ON tch_tk.timecard_header_id = tch.timecard_header_id
                                                                      AND tch_tk.is_deleted = 0
             INNER JOIN CapsPay.Em_Project_Employee projemp ON projemp.Project_Employee_Id = tch.Project_Employee_Id AND projemp.Is_Deleted=0
             INNER JOIN CapsPay.Em_Employee clemp ON clemp.Employee_Id = projemp.Employee_Id AND clemp.Is_Deleted=0 
              WHERE           tch.is_deleted = 0
                              AND ISNULL(tch.timecard_type_id, 0) != 5
                              AND tch.batch_id = @P_Batch_Id) AS a;

		DROP TABLE IF EXISTS #tmp_sick_accrual_rule 
		SELECT Rule_Id, Rule_Name, state, City
		INTO   #tmp_sick_accrual_rule
		FROM   CapsPay.Sick_Time_Accrual_Rule
		WHERE  is_deleted = 0 AND is_active = 1 

		CREATE INDEX IX_#tmp_sick_accrual_rule_work_state
		ON #tmp_sick_accrual_rule(state)
		INCLUDE(City)

		---Add city level rules
		SELECT  SUM(tcg.g_hours) AS sickhours,
				cc.Client_Id,
				tch.eor_employee_id,
				sickRule.rule_id,					
				tcg.timecard_header_id,
				tcg.work_state
		INTO   #tmp_sick_data
		FROM   CapsPay.vw_tc_timecard_gross tcg
		JOIN   CapsPay.Tc_Timecard_Header tch ON tch.timecard_header_id = tcg.timecard_header_id
												AND tch.is_deleted = 0
		JOIN   CapsPay.Pa_Batch pb ON pb.batch_id = tch.batch_id
									AND pb.is_deleted = 0
		JOIN   CapsPay.Cl_Project cp ON cp.project_id = pb.project_id
										AND cp.is_deleted = 0
		JOIN   CapsPay.Cl_Client cc ON cc.client_id = cp.client_id
										AND cc.is_deleted = 0
		JOIN   CapsPay.Pr_Pay_Type pt ON pt.pay_type_id = tcg.pay_type_id
										AND pt.is_deleted = 0
		INNER JOIN CapsPay.Cl_Project cpl ON cpl.project_id = pb.project_id
											AND cpl.is_deleted = 0
		INNER JOIN CapsPay.Cl_Project_Location loc WITH ( NOLOCK ) ON loc.project_id = cpl.project_id
																	AND loc.project_location_id = COALESCE(tcg.project_location_id, tch.project_location_id)
																	AND loc.is_deleted = 0
		INNER JOIN  CapsPay.Sick_Time_City_Zip_Code_Mapping map WITH ( NOLOCK ) ON map.state = loc.state
																				AND loc.zip BETWEEN map.zip_from AND map.zip_to
																				AND (tcg.work_start_date >= map.effective_date)
																				AND map.is_deleted = 0
																				
		INNER JOIN #tmp_sick_accrual_rule sickRule ON sickRule.state = tcg.work_state
													AND (isnull(sickRule.city, '') = isnull(map.city, ''))
														
		WHERE  tch.batch_id = @P_Batch_Id
			AND pt.pay_type NOT IN ('680','681','682','675')
			AND pt.Is_Sick_Pay=1
			AND tcg.is_deleted = 0
			AND cc.is_negative_sick_time_warning = 1
		GROUP  BY
		tcg.timecard_header_id,
		tch.eor_employee_id,
		cc.Client_Id,
		sickRule.rule_id,
		tcg.work_state;
	   
	   ---Add state level rules
	   INSERT INTO #tmp_sick_data		 
       SELECT   SUM(tcg.g_hours) AS sickhours,
				cc.Client_Id,
				tch.eor_employee_id,
				sickRule.rule_id,					
				tcg.timecard_header_id,
				tcg.work_state
		FROM   CapsPay.vw_tc_timecard_gross tcg
		JOIN   CapsPay.Tc_Timecard_Header tch ON tch.timecard_header_id = tcg.timecard_header_id
												AND tch.is_deleted = 0
		JOIN   CapsPay.Pa_Batch pb ON pb.batch_id = tch.batch_id
									AND pb.is_deleted = 0
		JOIN   CapsPay.Cl_Project cp ON cp.project_id = pb.project_id
										AND cp.is_deleted = 0
		JOIN   CapsPay.Cl_Client cc ON cc.client_id = cp.client_id
										AND cc.is_deleted = 0
		JOIN   CapsPay.Pr_Pay_Type pt ON pt.pay_type_id = tcg.pay_type_id
										AND pt.is_deleted = 0
		INNER JOIN  #tmp_sick_accrual_rule sickRule ON sickRule.state = tcg.work_state
													AND isnull(sickRule.city, '') = ''
														
		WHERE  tch.batch_id = @P_Batch_Id
			AND pt.pay_type NOT IN ('680','681','682','675')
			AND pt.Is_Sick_Pay=1
			AND tcg.is_deleted = 0
			AND cc.is_negative_sick_time_warning = 1
		GROUP  BY
		tcg.timecard_header_id,
		tch.eor_employee_id,
		cc.Client_Id,
		sickRule.rule_id,
		tcg.work_state;

	  ---Add general sick time rule if setup exists at either client or client employee level
	  INSERT INTO #tmp_sick_data		 
      SELECT SUM(tcg.g_hours) AS sickhours,
             cc.Client_Id,
             tch.eor_employee_id,
			 sickData.rule_id,
             tcg.timecard_header_id,
			 ''
      FROM   CapsPay.vw_tc_timecard_gross tcg
      JOIN   CapsPay.Tc_Timecard_Header tch ON tch.timecard_header_id = tcg.timecard_header_id
                                               AND tch.is_deleted = 0
      JOIN   CapsPay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                    AND pb.is_deleted = 0
      JOIN   CapsPay.Cl_Project cp ON cp.project_id = pb.project_id
                                      AND cp.is_deleted = 0
      JOIN   CapsPay.Cl_Client cc ON cc.client_id = cp.client_id
                                     AND cc.is_deleted = 0
      JOIN   CapsPay.Pr_Pay_Type pt ON pt.pay_type_id = tcg.pay_type_id
                                       AND pt.is_deleted = 0
	  JOIN  CapsPay.Sick_Time_Accrual_Processed_Data sickData ON sickData.eor_employee_id = tch.eor_employee_id                                                     
                                                     AND cc.Client_Id = sickData.client_id
													 AND sickData.rule_id = 47
													 AND sickData.is_deleted = 0
											 
      WHERE  tch.batch_id = @P_Batch_Id
             AND pt.pay_type NOT IN ('680','681','682','675')
			 AND pt.Is_Sick_Pay=1
             AND tcg.is_deleted = 0
             AND cc.is_negative_sick_time_warning = 1	
			 AND  (EXISTS (SELECT 1 FROM CapsPay.Client_Sick_Time_Accrual_Rule csr
			       WHERE cc.client_id = csr.Client_Id 
			       AND csr.Is_Active = 1 AND csr.Is_Deleted = 0 AND csr.Sick_Time_Rule_Id = 47
				   AND (csr.Front_Load_All_Employees > 0 or csr.Accrual_Rate > 0))
				   OR EXISTS (SELECT 1 FROM CapsPay.Client_Employee_Sick_Time_Accrual cesr 
				   WHERE cesr.Is_Apply_Sick_Time = 1
				   AND cc.client_id = cesr.Client_Id
				   AND cesr.Front_Load_Hours > 0
				   AND cesr.Is_Deleted = 0 AND cesr.Sick_Time_Rule_Id = 47	
				   AND cesr.Eor_Employee_Id = tch.Eor_Employee_Id))
      GROUP  BY
			tcg.timecard_header_id,
			tch.eor_employee_id,
			cc.Client_Id,
			sickData.rule_id;

      INSERT INTO @V_Error_Msg
      SELECT DISTINCT CONCAT('Negative Sick Time Balances For Employee(s) - ', sick.ssn) AS error_message,
             1
      FROM   (SELECT STUFF((SELECT DISTINCT   CONCAT('| ',mstr.Last_Name + ' ' + RIGHT(mstr.SSN, 4) + ' - ' + sr.Rule_Name)
                            FROM      #tmp_sick_data tmp
                            LEFT JOIN CapsPay.Sick_Time_Accrual_Processed_Data sickData ON sickData.eor_employee_id = tmp.eor_employee_id
                                                                                           AND sickData.rule_id = tmp.Rule_Id
                                                                                           AND tmp.Client_Id = sickData.client_id
																						   AND sickData.is_deleted = 0
                            JOIN CapsPay.Sick_Time_Accrual_Rule sr ON sr.Rule_Id = sickData.rule_id
																	  AND sr.Is_Deleted=0
                            JOIN      CapsPay.Eo_Eor_Employee emp ON emp.eor_employee_id = tmp.eor_employee_id
                                                                     AND emp.is_deleted = 0
                            JOIN      CapsPay.Eo_Eor_Employee_Master mstr ON mstr.eor_employee_master_id = emp.eor_employee_master_id
                                                                             AND mstr.is_deleted = 0
                            WHERE  (ISNULL(sickData.total_sick_time_availble, 0)
                                       + ISNULL(sickData.prev_year_sick_time_available, 0)) - (ISNULL(sickData.total_sick_time_taken, 0)
                                                                                               + tmp.sickhours) < 0
                            ORDER     BY
                             CONCAT('| ',mstr.Last_Name + ' ' + RIGHT(mstr.SSN, 4) + ' - ' + sr.Rule_Name)
                            FOR XML PATH('')), 1, 1, '') AS ssn
							) AS sick
      WHERE  sick.ssn IS NOT NULL;
	  
	  INSERT INTO @V_Error_Msg
      
	  SELECT
        DISTINCT 
		 concat('xxx-xx-',RIGHT(empm.ssn,4), ' - ', empm.first_name, ' ', empm.last_name, ' Employee not added to vacation accrual policy') AS Error_msg,
		1
FROM
        CapsPay.Tc_Timecard_Header tch
    JOIN
        CapsPay.Pa_Batch           pb
            ON pb.Batch_Id          = tch.Batch_Id
               AND  pb.Is_Deleted   = 0
    JOIN
        CapsPay.Cl_Project         proj
            ON proj.Project_Id      = pb.Project_Id
               AND  proj.Is_Deleted = 0
   JOIN CapsPay.Eo_Eor_Employee emp
   ON emp.Eor_Employee_Id = tch.Eor_Employee_Id
   AND emp.Is_Deleted=0
   JOIN CapsPay.Eo_Eor_Employee_Master empm
   ON empm.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id
   AND empm.Is_Deleted=0
WHERE pb.Batch_Id=@P_Batch_Id
AND tch.Is_Deleted=0
AND 
        NOT EXISTS
    (
        SELECT
            1
        FROM
            CapsPay.Vacation_Accrual_Employee vacemp
        WHERE
            vacemp.Eor_Employee_Id = tch.Eor_Employee_Id
            AND vacemp.Client_Id   = proj.Client_Id
            AND vacemp.Is_Deleted  = 0
    )
        AND EXISTS
    (
        SELECT
            1
        FROM
            CapsPay.Vacation_Accrual vacacc
        WHERE
            proj.Client_Id        = vacacc.Client_Id
            AND vacacc.Is_Deleted = 0
            AND vacacc.Is_Active  = 1
    ); 
	
	IF EXISTS (SELECT 1
                 FROM   @V_Error_Msg
                 WHERE  iswarning = 0
				 )
        BEGIN
            SELECT error_message
            FROM   @V_Error_Msg;

            RETURN;
        END;

	  INSERT INTO @V_Error_Msg      
	  SELECT
        DISTINCT 
		 concat('xxx-xx-',RIGHT(Ssn,4), ' - ', First_Name, ' ', Last_Name,' Timecard Header Id ',Timecard_Header_Id, ' Empty work dates are not allowed') AS Error_msg,
		0
    FROM #tmp_gross_lines
    WHERE isEmptyWorkDate=1

      IF EXISTS (SELECT 1
                 FROM   @V_Error_Msg
                 WHERE  iswarning = 0)
        BEGIN
            SELECT error_message
            FROM   @V_Error_Msg;

            RETURN;
        END;

	  INSERT INTO @V_Error_Msg
      SELECT DISTINCT
             error_msg,
             1
      FROM   (SELECT 'This batch contains timecards that have verification discrepancy, please take a look.' AS Error_msg
              FROM   Capspay.Tc_Timecard_Header tc 
              WHERE  tc.batch_id = @P_Batch_Id
                     AND tc.is_deleted = 0
                     AND tc.is_calc_error = 1
					 AND tc.Is_Rework_Required=1) AS a;

      IF EXISTS (SELECT 1
                 FROM   @V_Error_Msg
                 WHERE  iswarning = 0)
        BEGIN
            SELECT error_message
            FROM   @V_Error_Msg;

            RETURN;
        END;
      INSERT INTO @V_Error_Msg
      SELECT DISTINCT
             error_msg,
             0
      FROM   (SELECT 'Cannot approve batch - there are cards with errors' AS Error_msg
              FROM   Capspay.Tc_Timecard_Header tc JOIN CapsPay.Pa_Batch pb ON
			  pb.Batch_Id = tc.Batch_Id AND pb.Is_Deleted=0
              WHERE  tc.batch_id = @P_Batch_Id
                     AND tc.is_deleted = 0
                     AND tc.is_calc_error = 1
					 AND pb.Batch_Status !='Completed-ING') AS a;

      IF EXISTS (SELECT 1
                 FROM   @V_Error_Msg
                 WHERE  iswarning = 0)
        BEGIN
            SELECT error_message
            FROM   @V_Error_Msg;

            RETURN;
        END;

      INSERT INTO @V_Error_Msg
      SELECT     DISTINCT
                 'Cannot approve batch - there are cards with zero gross',
                 0
      FROM       Capspay.Tc_Timecard_Header tch
      INNER JOIN Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = tch.eor_employee_id
                                                AND emp.is_deleted = 0
      WHERE      tch.batch_id = @P_Batch_Id
                 AND tch.is_deleted = 0
                 AND COALESCE(tch.total_gross, 0) = 0;

      IF EXISTS (SELECT 1
                 FROM   @V_Error_Msg
                 WHERE  iswarning = 0)
        BEGIN
            SELECT error_message
            FROM   @V_Error_Msg;

            RETURN;
        END;	 


      INSERT INTO @V_Error_Msg
      SELECT DISTINCT
             'Cannot approve batch - there are cards with null Eor Employee. Please Match and try again',
             0
      FROM   Capspay.Tc_Timecard_Header
      WHERE  batch_id = @P_Batch_Id
             AND (eor_employee_id IS NULL
                   OR eor_employee_id = 0)
             AND is_deleted = 0;

      IF EXISTS (SELECT 1
                 FROM   @V_Error_Msg
                 WHERE  iswarning = 0)
        BEGIN
            SELECT error_message
            FROM   @V_Error_Msg;

            RETURN;
        END;
		INSERT INTO @V_Error_Msg

      SELECT DISTINCT CONCAT('SSN # xxx-xx-',RIGHT(empm.ssn, 4), ' ', empm.First_Name + ' ' + empm.Last_Name  ,' ','-',' ', 'Employee does not have a Valid Status') ,
             0
      FROM  CapsPay.Tc_Timecard_Header  tch JOIN
	  CapsPay.Eo_Eor_Employee  emp ON emp.Eor_Employee_Id = tch.Eor_Employee_Id
	  JOIN CapsPay.Eo_Eor_Employee_Master  empm ON empm.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id
	 
      WHERE tch.batch_id =@P_Batch_Id
             AND emp.status in ('P','E','X','M')
			 AND tch.Is_Deleted=0;
                  
      IF EXISTS (SELECT 1
                 FROM   @V_Error_Msg
                 WHERE  iswarning = 0)
        BEGIN
            SELECT error_message
            FROM   @V_Error_Msg;

            RETURN;
        END;
		INSERT INTO @V_Error_Msg

      SELECT DISTINCT CONCAT('SSN # xxx-xx-', RIGHT(empm.ssn, 4) ,'-','Employee’s LOI form has Expired') ,
             1
      FROM  CapsPay.Tc_Timecard_Header  tch JOIN
	  CapsPay.Eo_Eor_Employee  emp ON emp.Eor_Employee_Id = tch.Eor_Employee_Id 
       JOIN CapsPay.Eo_Eor_Employee_Master  empm ON empm.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id
	 
      WHERE       tch.batch_id =@P_Batch_Id  
	              AND emp.Employee_Type_Id=2
	              AND emp.Is_LOI_Received = 1 
				  AND emp.LOI_Expiry_Date < GETDATE()
                  
      IF EXISTS (SELECT 1
                 FROM   @V_Error_Msg
                 WHERE  iswarning = 0)
        BEGIN
            SELECT error_message
            FROM   @V_Error_Msg;

            RETURN;
        END

      -- Ticket #1481
      INSERT INTO @V_Error_Msg
      SELECT DISTINCT
             error_msg,
             0
      FROM   (SELECT 'Cannot approve - Batch has invalid timecards/gross amount' AS Error_msg
              FROM   (SELECT     COUNT(tch.timecard_header_id) AS tcCount --, SUM(tch.Total_Gross) tgross
                      FROM       Capspay.Tc_Timecard_Header tch
                      INNER JOIN Capspay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                                        AND pb.is_deleted = 0
                      WHERE      tch.batch_id = @P_Batch_Id
                                 AND tch.is_deleted = 0
                                 AND pb.batch_type = 'Reissue-Checks') a
              WHERE  -- tgross <> 0 OR 
               (tccount IS NOT NULL
                AND a.tccount % 2 > 0)) AS b;

      --SELECT @V_Cpjn_Id = MAX(client_prod_job_num_id)
      --FROM   #tmp_gross_lines
      --WHERE  isnull(client_prod_job_num_id, 0) != 0
      --INSERT INTO @V_Error_Msg
      --SELECT DISTINCT
      --       'Cannot approve batch - timecard header # '
      --       + CONVERT(VARCHAR, timecard_header_id)
      --       + ' has no CPJN #.'
      --FROM   #tmp_gross_lines
      --WHERE  isnull(client_prod_job_num_id, 0) = 0
      --       AND @V_Cpjn_Id IS NOT NULL
      --IF EXISTS(SELECT 1
      --          FROM   @V_Error_Msg)
      --  BEGIN
      --      SELECT error_message
      --      FROM   @V_Error_Msg
      --      RETURN;
      --  END;
      INSERT INTO @V_Error_Msg
      SELECT     DISTINCT
                 'SSN # ' + emp_m.ssn 
                 + ' - employee''s NRA status has been expired.' AS Compute_Msg,
                 0
      FROM       Capspay.Tc_Timecard_Header tch
      INNER JOIN Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = tch.eor_employee_id
                                                AND emp.is_deleted = 0
      INNER JOIN Capspay.Eo_Eor_Employee_Master emp_m ON emp_m.eor_employee_master_id = emp.eor_employee_master_id
                                                         AND emp_m.is_deleted = 0
      INNER JOIN Capspay.Aa_Employee_Type emp_type ON emp_type.employee_type_id = emp.employee_type_id
                                                      AND emp_type.is_deleted = 0
      INNER JOIN #tmp_gross_lines tcg ON tcg.timecard_header_id = tch.timecard_header_id
      WHERE      tch.batch_id = @P_Batch_Id
                 AND tch.is_deleted = 0
                 AND emp_type.employee_type LIKE 'NRA%'
                 AND ((emp.nra_expiry_date IS NULL)
                       OR (emp.nra_expiry_date < tcg.work_start_date));

      -- Check for bad status
      IF EXISTS (SELECT 1
                 FROM   @V_Error_Msg
                 WHERE  iswarning = 0)
        BEGIN
            SELECT error_message
            FROM   @V_Error_Msg;

            RETURN;
        END;

      INSERT INTO @V_Error_Msg
      SELECT          DISTINCT
					  CASE WHEN emp.status = 'D'
						   THEN 'SSN # ' + emp_m.ssn
							    + ' - employee does not have a valid status'
						   ELSE 'SSN # ' + emp_m.ssn
							    + ' - employee is deleted or does not have a valid status'
					  END AS Compute_Msg,
					  0
      FROM			  Capspay.Tc_Timecard_Header tch
      INNER JOIN      Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = tch.eor_employee_id
      LEFT OUTER JOIN Capspay.Eo_Eor_Loan_Out_Corp corp ON emp.eor_loan_out_corp_id = corp.eor_loan_out_corp_id
      INNER JOIN      Capspay.Eo_Eor_Employee_Master emp_m ON emp_m.eor_employee_master_id = emp.eor_employee_master_id
      WHERE           tch.is_deleted = 0
                      AND tch.batch_id = @P_Batch_Id
                      AND ((emp.is_deleted = 1)
                            OR (emp.status NOT IN ('A', 'T'))
                            OR (COALESCE(corp.is_deleted, 0) = 1)
                            OR (COALESCE(corp.is_active, 1) != 1));

      -- Check for timecards with bad work periods(or no work periods)
      IF EXISTS (SELECT 1
                 FROM   @V_Error_Msg
                 WHERE  iswarning = 0)
        BEGIN
            SELECT error_message
            FROM   @V_Error_Msg;

            RETURN;
        END;

      INSERT INTO @V_Error_Msg
      SELECT DISTINCT
             ' Timecard # '
             + CONVERT(VARCHAR, tch.timecard_header_id)
             + ' needs to be computed (do a batch compute)' AS Compute_Msg,
             0
      FROM   Capspay.Tc_Timecard_Header tch
      WHERE  tch.is_deleted = 0
             AND tch.batch_id = @P_Batch_Id
             AND tch.timecard_header_adjusted_from_id IS NULL
             AND LEN(COALESCE(tch.work_period_w, '')) < 6
             AND ISNULL(tch.timecard_type_id, 0) != 5;

      -- Check for deleted occupations
      IF EXISTS (SELECT 1
                 FROM   @V_Error_Msg
                 WHERE  iswarning = 0)
        BEGIN
            SELECT error_message
            FROM   @V_Error_Msg;

            RETURN;
        END;

      INSERT INTO @V_Error_Msg
      SELECT          DISTINCT
                      CONCAT(CASE
                               WHEN COALESCE(eo.is_deleted, 0) != 0 THEN
                                 'Timecard Header # '
                                 + CONVERT(VARCHAR, tcg.timecard_header_id)
                                 + ' - the employee-occ: '
                               ELSE
                                 CONCAT('Timecard Header # ', CONVERT(VARCHAR, tcg.timecard_header_id), ' - the schedule-occ ', COALESCE(sched.schedule_code, ''), ' ')
                             END, tcg.occ_code
                                  + ' has been deleted or is not active') AS Compute_Msg,
                      0
      FROM            #tmp_gross_lines tcg
      INNER JOIN      Capspay.Eo_Eor_Employee emp ON tcg.eor_employee_id = emp.eor_employee_id
      LEFT OUTER JOIN Capspay.Hg_Schedule_Occupation so ON tcg.schedule_occupation_id = so.schedule_occupation_id
      LEFT OUTER JOIN Capspay.Hg_Schedule sched ON so.schedule_id = sched.schedule_id
      LEFT OUTER JOIN Capspay.Em_Occupation eo ON tcg.occupation_id = eo.occupation_id
      WHERE           ((COALESCE(so.is_deleted, 0) != 0)
                        OR (COALESCE(so.is_active, 0) != 1)
                        OR (COALESCE(eo.is_deleted, 0) != 0));

      -- Check for bad Corporation Info
      IF EXISTS (SELECT 1
                 FROM   @V_Error_Msg
                 WHERE  iswarning = 0)
        BEGIN
            SELECT error_message
            FROM   @V_Error_Msg;

            RETURN;
        END;

      INSERT INTO @V_Error_Msg
      SELECT          DISTINCT
                      'SSN # ' + emp_m.ssn
                      + ' does not have valid Corporation info' AS Compute_Msg,
                      0
      FROM            #tmp_gross_lines tcg
      INNER JOIN      Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = tcg.eor_employee_id
                                                     AND emp.employee_type_id = 2
                                                     AND emp.status IN ('A', 'T')
                                                     AND emp.is_deleted = 0
      LEFT OUTER JOIN Capspay.Eo_Eor_Loan_Out_Corp corp ON emp.eor_loan_out_corp_id = corp.eor_loan_out_corp_id
      INNER JOIN      Capspay.Eo_Eor_Employee_Master emp_m ON emp_m.eor_employee_master_id = emp.eor_employee_master_id
                                                              AND emp_m.is_deleted = 0
      WHERE           corp.corp_name IS NULL;

      -- Check for unmapped pay-types 
      IF EXISTS (SELECT 1
                 FROM   @V_Error_Msg
                 WHERE  iswarning = 0)
        BEGIN
            SELECT error_message
            FROM   @V_Error_Msg;

            RETURN;
        END;

      INSERT INTO @V_Error_Msg
      SELECT          DISTINCT
                      CONCAT('Timecard header # ', CONVERT(VARCHAR, tcg.timecard_header_id), ' has a row of pay with an unmapped pay-type on ', tcg.work_start_date) AS Compute_Msg,
                      0
      FROM            #tmp_gross_lines tcg
      INNER JOIN      CapsPay.vw_tc_timecard_gross tcg1 ON tcg1.timecard_header_id = tcg.timecard_header_id
                                                        AND tcg1.is_deleted = 0
      LEFT OUTER JOIN Capspay.Pr_Pay_Type pt ON pt.pay_type_id = tcg.pay_type_id
                                                AND pt.is_deleted = 0
      WHERE           tcg1.g_gross > 0
                      AND (COALESCE(tcg.pay_type, '') = ''
                            OR COALESCE(pt.pay_type_id, 0) = 0
                            OR COALESCE(pt.pay_type, '') = '---');

      -- Check for Employees with more than 1 Deduction with the Net Zero option
      IF EXISTS (SELECT 1
                 FROM   @V_Error_Msg
                 WHERE  iswarning = 0)
        BEGIN
            SELECT error_message
            FROM   @V_Error_Msg;

            RETURN;
        END;

      INSERT INTO @V_Error_Msg
      SELECT     DISTINCT
                 'Timecard header # '
                 + CONVERT(VARCHAR, tch.timecard_header_id)
                 + ' has more than 1 Deduction with the Net Zero option, please remove all but 1' AS Compute_Msg,
                 0
      FROM       Capspay.Tc_Timecard_Header tch
      INNER JOIN Capspay.Tc_Timecard_Deduction tc_ded ON tch.timecard_header_id = tc_ded.timecard_header_id
                                                         AND tc_ded.is_zero_net = 1
                                                         AND tc_ded.is_deleted = 0
      WHERE      tch.is_deleted = 0
                 AND tch.timecard_header_adjusted_from_id IS NULL
                 AND tch.batch_id = @P_Batch_Id
      GROUP      BY
        tc_ded.eor_employee_deduction_id,
        tch.eor_employee_id,
        tch.timecard_header_id
      HAVING
        COUNT(DISTINCT tc_ded.timecard_deduction_id) > 1;

      -- Check Occupations and Corporations
      IF EXISTS (SELECT 1
                 FROM   @V_Error_Msg
                 WHERE  iswarning = 0)
        BEGIN
            SELECT error_message
            FROM   @V_Error_Msg;

            RETURN;
        END;

      INSERT INTO @V_Error_Msg
      SELECT CONCAT('Cannot approve batch. Timecard(s) - ', a.tcs, ' has invalid contracts.') AS error_message,
             0
      FROM   (SELECT STUFF((SELECT DISTINCT
                                   CONCAT(',', tcg.timecard_header_id)
                            FROM   CapsPay.tc_timecard_gross tcg
                            JOIN   Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = tcg.timecard_header_id
                                                                     AND tch.is_deleted = 0
                                                                     AND tch.timecard_type_id = 5
                            WHERE  tch.batch_id = @P_Batch_Id
                                   AND tcg.is_deleted = 0
                                   AND tcg.contract_id NOT IN (SELECT cp.contract_id
                                                               FROM   Capspay.Cl_Project_Contract cp WITH ( NOLOCK )
                                                               JOIN   Capspay.Cl_Project proj WITH ( NOLOCK ) ON proj.project_id = cp.project_id
                                                                                                                 AND proj.is_deleted = 0
                                                               JOIN   Capspay.Pa_Batch pb WITH ( NOLOCK ) ON pb.project_id = proj.project_id
                                                                                                             AND pb.is_deleted = 0
                                                               WHERE  pb.batch_id = @P_Batch_Id
                                                                      AND cp.is_deleted = 0
                                                               UNION ALL
                                                               SELECT clCon.contract_id
                                                               FROM   Capspay.Cl_Client_Contract clCon WITH ( NOLOCK )
                                                               JOIN   Capspay.Cl_Client cc WITH ( NOLOCK ) ON cc.client_id = clCon.client_id
                                                                                                              AND cc.is_deleted = 0
                                                               JOIN   Capspay.Cl_Project cp WITH ( NOLOCK ) ON cp.client_id = cc.client_id
                                                                                                               AND cp.is_deleted = 0
                                                               JOIN   Capspay.Pa_Batch pb WITH ( NOLOCK ) ON pb.project_id = cp.project_id
                                                                                                             AND pb.is_deleted = 0
                                                               WHERE  pb.batch_id = @P_Batch_Id
                                                                      AND clCon.is_deleted = 0)
                            ORDER  BY
                             CONCAT(',', tcg.timecard_header_id)
                            FOR XML PATH('')), 1, 1, '') AS tcs) AS a
      WHERE  a.tcs IS NOT NULL;

      IF EXISTS (SELECT 1
                 FROM   @V_Error_Msg
                 WHERE  iswarning = 0)
        BEGIN
            SELECT error_message
            FROM   @V_Error_Msg;

            RETURN;
        END;

		DROP TABLE IF EXISTS #tmp_Is_Allowed_For_Corp
		 SELECT     DISTINCT
                 CONCAT('SSN # ', emp_m.ssn, ' being paid as a Corp with an incompatible occupation ', occ.occ_code) AS Compute_Msg,
            ISNULL(clnoall.Is_Allowed_For_Corp,0) AS Is_Allowed_For_Corp
      INTO #tmp_Is_Allowed_For_Corp
      FROM       #tmp_gross_lines tcg
	  INNER JOIN CapsPay.Hg_Union_Contract hguc ON hguc.Contract_Id = tcg.Contract_Id
	  AND hguc.Union_Local_Id = tcg.Union_Local_Id AND hguc.is_deleted=0 	  
	  INNER JOIN CapsPay.Cl_Client_Not_Allowed_Title clnoall 
	  ON  clnoall.Union_Contract_Id = hguc.Union_Contract_Id
	  AND clnoall.Schedule_Occupation_Id = tcg.Schedule_Occupation_Id 
	  AND clnoall.Is_Deleted=0 --AND clnoall.Is_Allowed_For_Corp=0
	  INNER JOIN CapsPay.Cl_Project proj ON proj.Project_Id = tcg.Project_Id
	  AND proj.Client_Id = clnoall.Client_Id AND proj.Is_Deleted=0 
      INNER JOIN Capspay.Hg_Schedule_Occupation occ ON tcg.schedule_occupation_id = occ.schedule_occupation_id
                                                       AND occ.is_deleted = 0
      INNER JOIN Capspay.Eo_Eor_Employee emp ON tcg.eor_employee_id = emp.eor_employee_id
                                                AND emp.is_deleted = 0
      INNER JOIN Capspay.Aa_Employee_Type etype ON emp.employee_type_id = etype.employee_type_id
                                                   AND etype.employee_type = 'CORP'
                                                   --AND occ.is_allowed_for_corp = 0
                                                   AND etype.is_deleted = 0
      INNER JOIN Capspay.Eo_Eor_Employee_Master emp_m ON emp_m.eor_employee_master_id = emp.eor_employee_master_id
                                                         AND emp_m.is_deleted = 0;
 
       INSERT INTO @V_Error_Msg
      SELECT     DISTINCT
                 Compute_Msg,
                 0
      FROM  #tmp_Is_Allowed_For_Corp
	  WHERE Is_Allowed_For_Corp=0
			 
      INSERT INTO @V_Error_Msg
      SELECT     DISTINCT
                 CONCAT('SSN # ', emp_m.ssn, ' being paid as a Corp with an incompatible occupation ', occ.occ_code) AS Compute_Msg,
                 0
      FROM       #tmp_gross_lines tcg
      INNER JOIN Capspay.Hg_Schedule_Occupation occ ON tcg.schedule_occupation_id = occ.schedule_occupation_id
                                                       AND occ.is_deleted = 0
      INNER JOIN Capspay.Eo_Eor_Employee emp ON tcg.eor_employee_id = emp.eor_employee_id
                                                AND emp.is_deleted = 0
      INNER JOIN Capspay.Aa_Employee_Type etype ON emp.employee_type_id = etype.employee_type_id
                                                   AND etype.employee_type = 'CORP'
                                                   AND occ.is_allowed_for_corp = 0
                                                   AND etype.is_deleted = 0
      INNER JOIN Capspay.Eo_Eor_Employee_Master emp_m ON emp_m.eor_employee_master_id = emp.eor_employee_master_id
                                                         AND emp_m.is_deleted = 0
     WHERE NOT EXISTS 
	 				( SELECT 1 
      FROM  CapsPay.Hg_Union_Contract hguc   
	  INNER JOIN CapsPay.Cl_Client_Not_Allowed_Title clnoall 
	  ON  clnoall.Union_Contract_Id = hguc.Union_Contract_Id
	  AND clnoall.Schedule_Occupation_Id = tcg.Schedule_Occupation_Id 
	  AND clnoall.Is_Deleted=0 --AND clnoall.Is_Allowed_For_Corp=0
	  AND  hguc.Contract_Id = tcg.Contract_Id
	  AND hguc.Union_Local_Id = tcg.Union_Local_Id AND hguc.is_deleted=0 	
	  INNER JOIN CapsPay.Cl_Project proj ON proj.Project_Id = tcg.Project_Id
	  AND proj.Client_Id = clnoall.Client_Id AND proj.Is_Deleted=0 )

	  IF EXISTS  (SELECT 1
		FROM #tmp_Is_Allowed_For_Corp 
	  WHERE Is_Allowed_For_Corp=0

		)
		      
    IF EXISTS (SELECT 1
                 FROM   @V_Error_Msg
                 WHERE  iswarning = 0)
        BEGIN
            SELECT error_message
            FROM   @V_Error_Msg;

            RETURN;
        END;
		   
      INSERT INTO @V_Error_Msg
      SELECT CONCAT('Cannot approve batch. Timecard(s) - ', a.tcs, ' has inactive contracts') AS error_message,
             0
      FROM   (SELECT STUFF((SELECT     DISTINCT
                                       CONCAT(',', tcg.timecard_header_id)
                            FROM       Capspay.Tc_Timecard_Header tch
                            INNER JOIN CapsPay.tc_timecard_gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                                        AND tcg.is_deleted = 0
                            INNER JOIN Capspay.Hg_Contract con ON con.contract_id = tcg.contract_id
                                                                  AND con.is_deleted = 0
                            WHERE      tch.batch_id = @P_Batch_Id
                                       AND con.is_active = 0
                                       AND tch.is_deleted = 0
                            ORDER      BY
                             CONCAT(',', tcg.timecard_header_id)
                            FOR XML PATH('')), 1, 1, '') AS tcs) AS a
      WHERE  a.tcs IS NOT NULL;

      IF EXISTS (SELECT 1
                 FROM   @V_Error_Msg
                 WHERE  iswarning = 0)
        BEGIN
            SELECT error_message
            FROM   @V_Error_Msg;

            RETURN;
        END;

      -- Foreigner with no SUI state specified
      SELECT     DISTINCT
                 empm.ssn
      INTO       #tmp_employee_id
      FROM       Capspay.Tc_Timecard_Header tch
      INNER JOIN Capspay.Eo_Eor_Employee_Address emp_addr ON emp_addr.eor_employee_id = tch.eor_employee_id
                                                             AND emp_addr.is_deleted = 0
                                                             AND emp_addr.is_latest = 1
                                                             AND ISNULL(emp_addr.country, '') != 'US'
      INNER JOIN Capspay.Eo_Eor_Employee_W4_Fed emp_fed ON emp_fed.eor_employee_id = tch.eor_employee_id
                                                           AND emp_fed.is_deleted = 0
	  INNER JOIN #emp_fed_id fedid ON fedid.Eor_Employee_W4_Fed_Id = emp_fed.Eor_Employee_W4_Fed_Id
      INNER JOIN Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = emp_addr.eor_employee_id
                                                AND emp.is_deleted = 0
      INNER JOIN Capspay.Eo_Eor_Employee_Master empm ON empm.eor_employee_master_id = emp.eor_employee_master_id
                                                        AND empm.is_deleted = 0
      WHERE      tch.batch_id = @P_Batch_Id
                 AND tch.is_deleted = 0
                 AND ISNULL(emp_fed.sui_state, '') = ''
                 AND emp.eor_id = 3;

      INSERT INTO @V_Error_Msg
      SELECT DISTINCT
             CONCAT('Cannot approve batch - SSN# ', (SELECT STUFF((SELECT DISTINCT
                                                                          CONCAT(', ', ssn)
                                                                   FROM   #tmp_employee_id
                                                                   ORDER  BY
                                                                    CONCAT(', ', ssn)
                                                                   FOR XML PATH('')), 1, 1, '') AS ssn), ' has foreign address and SUI state is not specified.') AS error_message,
             0
      FROM   #tmp_employee_id emp;

      IF EXISTS (SELECT 1
                 FROM   @V_Error_Msg
                 WHERE  iswarning = 0)
        BEGIN
            SELECT error_message
            FROM   @V_Error_Msg;

            RETURN;
        END;

      -- Check for Pay Below Scale Rates 
      INSERT INTO @V_Error_Msg
      SELECT CONCAT('Cannot approve batch. Timecard(s) - ', a.tcs, ' has HOURLY NEGOTIATED RATE LESS THAN SCALE RATE') AS error_message,
             0
      FROM   (SELECT STUFF((SELECT     DISTINCT
                                       CONCAT(',', tch.timecard_header_id)
                            FROM       Capspay.Tc_Timecard_Header tch
                            INNER JOIN Capspay.Tc_Timecard_Day tcd ON tcd.timecard_header_id = tch.timecard_header_id
                                                                      AND tcd.is_deleted = 0
                            INNER JOIN CapsPay.tc_timecard_gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                                        AND tcd.timecard_day_id = tcg.timecard_day_id
                                                                        AND tcg.is_deleted = 0
                            INNER JOIN Capspay.Em_Occupation occ ON occ.occupation_id = COALESCE(tcg.occupation_id, tcd.occupation_id, tch.occupation_id)
                                                                    AND occ.is_deleted = 0
                            INNER JOIN Capspay.Em_Project_Employee pe ON pe.project_employee_id = ISNULL(occ.project_employee_id, tcg.project_employee_id)
                                                                         AND pe.is_deleted = 0
                            INNER JOIN Capspay.Hg_Scale_Rate sc ON sc.schedule_occupation_id = ISNULL(occ.schedule_occupation_id, tcg.schedule_occupation_id)
                                                                   AND sc.is_deleted = 0
                            INNER JOIN Capspay.Cl_Project proj ON proj.project_id = pe.project_id
                                                                  AND proj.is_deleted = 0
                            WHERE      tch.batch_id = @P_Batch_Id
                                       AND tch.timecard_type_id != 5
                                       AND sc.effective_date = (SELECT MAX(scalert.effective_date)
                                                                FROM   Capspay.Hg_Scale_Rate scalert
                                                                JOIN   Capspay.Em_Occupation occ1 ON occ1.schedule_occupation_id = scalert.schedule_occupation_id
                                                                                                     AND occ.occupation_id = occ1.occupation_id
                                                                                                     AND tcd.g_date >= scalert.effective_date)
                                       AND ((ISNULL(tcd.g_work_zone, '') != 'Distant'
                                             AND ISNULL(sc.hourly_scale_rate, 0) > (CASE
                                                                                      WHEN tch.timecard_type_id = 1 THEN
                                                                                        COALESCE(IIF(tcd.hourly_pay_rate = 0, NULL, tcd.hourly_pay_rate),
                                                                                        IIF(tcg.hourly_pay_rate = 0, tcg.g_calc_pay_rate, tcg.hourly_pay_rate),
                                                                                        IIF(
                                                                                        tch.hourly_pay_rate = 0, NULL, tch.hourly_pay_rate),
                                                                                        0
                                                                                        )
                                                                                      ELSE
                                                                                        COALESCE(IIF(tcd.hourly_pay_rate = 0, NULL, tcd.hourly_pay_rate),
                                                                                        IIF(tcg.hourly_pay_rate = 0, NULL, tcg.hourly_pay_rate),
                                                                                        IIF(tch.hourly_pay_rate = 0, NULL, tch.hourly_pay_rate), 0)
                                                                                    END))
                                             OR (ISNULL(tcd.g_work_zone, '') = 'Distant'
                                                 AND ISNULL(sc.distant_hourly_scale_rate, 0) > COALESCE(IIF(tcd.hourly_pay_rate = 0, NULL, tcd.hourly_pay_rate),
                                                                                               IIF(tcg.hourly_pay_rate = 0, tcg.hourly_scale_rate, tcg.hourly_pay_rate),
                                                                                               IIF(tch.hourly_pay_rate = 0, NULL, tch.hourly_pay_rate), 0)))
                                       AND (ISNULL(proj.is_allow_pay_below_scale, 0) = 0
                                             OR ISNULL(pe.is_allow_pay_below_scale, 0) = 0)
                                       AND ISNULL(tch.total_gross, 0) >= 0
                                       AND tcg.pay_type_code IN ('REG', 'OREG')
                            ORDER      BY
                             CONCAT(',', tch.timecard_header_id)
                            FOR XML PATH('')), 1, 1, '') AS tcs) AS a
      WHERE  a.tcs IS NOT NULL;

      -- Check for Pay Below Scale OT Rates 
      INSERT INTO @V_Error_Msg
      SELECT CONCAT('Cannot approve batch. Timecard(s) - ', a.tcs, ' has NEGOTIATED SCALE OT RATE LESS THAN SCALE OT RATE') AS error_message,
             0
      FROM   (SELECT STUFF((SELECT     DISTINCT
                                       CONCAT(',', tch.timecard_header_id)
                            FROM       Capspay.Tc_Timecard_Header tch
                            INNER JOIN Capspay.Tc_Timecard_Day tcd ON tcd.timecard_header_id = tch.timecard_header_id
                                                                      AND tcd.is_deleted = 0
                            INNER JOIN CapsPay.tc_timecard_gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                                        AND tcg.timecard_day_id = tcd.timecard_day_id
                                                                        AND tcg.is_deleted = 0
                            INNER JOIN Capspay.Em_Occupation occ ON occ.occupation_id = COALESCE(tcg.occupation_id, tcd.occupation_id, tch.occupation_id)
                                                                    AND occ.is_deleted = 0
                            INNER JOIN Capspay.Em_Project_Employee pe ON pe.project_employee_id = ISNULL(occ.project_employee_id, tcg.project_employee_id)
                                                                         AND pe.is_deleted = 0
                            INNER JOIN Capspay.Cl_Project proj ON proj.project_id = pe.project_id
                                                                  AND proj.is_deleted = 0
                            INNER JOIN Capspay.Hg_Scale_Rate sc ON sc.schedule_occupation_id = ISNULL(occ.schedule_occupation_id, tcg.schedule_occupation_id)
                                                                   AND sc.is_deleted = 0
                            INNER JOIN Capspay.Hg_Schedule sched ON sched.schedule_id = pe.schedule_id
                                                                    AND sched.is_deleted = 0
                            WHERE      tch.batch_id = @P_Batch_Id
                                       AND tch.timecard_type_id != 5
                                       AND sc.effective_date = (SELECT MAX(scalert.effective_date)
                                                                FROM   Capspay.Hg_Scale_Rate scalert
                                                                JOIN   Capspay.Em_Occupation occ1 ON occ1.schedule_occupation_id = scalert.schedule_occupation_id
                                                                                                     AND occ.occupation_id = occ1.occupation_id
                                                                                                     AND tcd.g_date >= scalert.effective_date)
                                       AND ((ISNULL(tcd.g_work_zone, '') != 'Distant'
                                             AND ISNULL(sc.hourly_scale_ot_rate, 0) > COALESCE(IIF(tcd.hourly_ot_rate = 0, NULL, tcd.hourly_ot_rate),
                                                                                      IIF(tcg.hourly_ot_rate = 0, NULL, tcg.hourly_ot_rate),
                                                                                      IIF(tch.hourly_ot_rate = 0, NULL, tch.hourly_ot_rate), 0))
                                             OR (ISNULL(tcd.g_work_zone, '') = 'Distant'
                                                 AND ISNULL(sc.distant_hourly_scale_ot_rate, 0) > COALESCE(tcd.hourly_ot_rate, tcg.hourly_ot_rate, tch.hourly_ot_rate, 0)))
                                       AND (ISNULL(proj.is_allow_pay_below_scale, 0) = 0
                                             OR ISNULL(pe.is_allow_pay_below_scale, 0) = 0)
                                       AND ISNULL(tch.total_gross, 0) >= 0
                                       AND tcg.pay_type_code IN ('REG', 'OREG')
                            ORDER      BY
                             CONCAT(',', tch.timecard_header_id)
                            FOR XML PATH('')), 1, 1, '') AS tcs) AS a
      WHERE  a.tcs IS NOT NULL;

      IF EXISTS (SELECT 1
                 FROM   @V_Error_Msg
                 WHERE  iswarning = 0)
        BEGIN
            SELECT error_message
            FROM   @V_Error_Msg;

            RETURN;
        END;

      INSERT INTO @V_Error_Msg
      SELECT CONCAT('Cannot approve batch. Timecard(s) - ', a.tcs, ' has Auto scale rate less than Expense Rate') AS error_message,
             0
      FROM   (SELECT STUFF((SELECT    DISTINCT
                                      CONCAT(',', tch.timecard_header_id)
                            FROM      CapsPay.Tc_Timecard_Header tch
                            JOIN      CapsPay.tc_expense tce ON tce.timecard_header_id = tch.timecard_header_id
                                                                AND tce.is_deleted = 0
                            JOIN      CapsPay.As_Expense_Definition def ON def.expense_definition_id = tce.expense_definition_id
                                                                           AND def.is_deleted = 0
                            LEFT JOIN CapsPay.As_Expense_Scale_Rate sclr ON sclr.contract_id = tch.contract_id
                                                                            AND sclr.expense_definition_id = tce.expense_definition_id
                                                                            AND sclr.is_deleted = 0
                            WHERE     tch.is_deleted = 0
                                      AND tch.batch_id = @P_Batch_Id
                                      AND tch.timecard_type_id = 1
                                      AND ISNULL(sclr.scale_rate, def.scale_rate) > tce.expense_amount
                                      AND tch.is_auto = 1
                                      AND def.expense_code = 'CAR'
                            ORDER     BY
                             CONCAT(',', tch.timecard_header_id)
                            FOR XML PATH('')), 1, 1, '') AS tcs) AS a
      WHERE  a.tcs IS NOT NULL;

      IF EXISTS (SELECT 1
                 FROM   @V_Error_Msg
                 WHERE  iswarning = 0)
        BEGIN
            SELECT error_message
            FROM   @V_Error_Msg;

            RETURN;
        END;

      INSERT INTO @V_Error_Msg
      SELECT 'Cannot approve batch. Batch cannot be empty for Submitted Date and Time OR Arrival Date and Time fields' AS error_message,
             0
      FROM   CapsPay.Pa_Batch pa
      WHERE  pa.is_deleted = 0
             AND pa.batch_id = @P_Batch_Id
             AND (pa.submitted_date_time IS NULL
                  AND pa.arrival_date_time IS NULL);

      IF EXISTS (SELECT 1
                 FROM   @V_Error_Msg
                 WHERE  iswarning = 0)
        BEGIN
            SELECT error_message
            FROM   @V_Error_Msg;

            RETURN;
        END;

      INSERT INTO @V_Error_Msg
      SELECT 'Cannot approve batch. Batch cannot be empty for Payroll Source field' AS error_message,
             0
      FROM   CapsPay.Pa_Batch pa
      WHERE  pa.is_deleted = 0
             AND pa.batch_id = @P_Batch_Id
             AND (pa.payroll_soruce_id IS NULL);

      IF EXISTS (SELECT 1
                 FROM   @V_Error_Msg
                 WHERE  iswarning = 0)
        BEGIN
            SELECT error_message
            FROM   @V_Error_Msg;

            RETURN;
        END;

		-- Multiple pay-frequencies
		INSERT INTO @V_Error_Msg
				SELECT CONCAT(
                 'Can not approve the batch. SSN - ',
                 empm.SSN + ' ' + empm.First_Name + ' ' + empm.Last_Name + ' has invalid pay-frequency - ' + COALESCE(IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq), proj.Pay_Frequency, emp.Pay_Frequency)
             ) AS error_message,
       0
		FROM     CapsPay.Pa_Batch pb
					INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.Batch_Id = pb.Batch_Id
																AND tch.Is_Deleted = 0
					INNER JOIN CapsPay.Cl_Project proj ON proj.Project_Id = pb.Project_Id
														AND proj.Is_Deleted = 0
					INNER JOIN CapsPay.Eo_Eor_Employee emp ON emp.Eor_Employee_Id = tch.Eor_Employee_Id
															AND emp.Is_Deleted = 0
					INNER JOIN CapsPay.Eo_Eor_Employee_Master empm ON empm.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id AND empm.Is_Deleted=0
					LEFT JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id AND tcha.Is_Deleted=0
		WHERE    pb.Batch_Id=@P_Batch_Id
		AND pb.Is_Deleted=0 AND ISNULL(tcha.Is_Negative_Adjustment,0)=0
		--AND ISNULL(pb.Batch_Type,'') IN ('Adjustment','Reissue-Checks')
		GROUP BY empm.SSN ,
					empm.First_Name ,
					empm.Last_Name ,
					emp.Eor_Employee_Id,
					COALESCE(IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq), proj.Pay_Frequency, emp.Pay_Frequency)
		HAVING   COUNT(DISTINCT
							COALESCE(IIF(ISNULL(tch.Pay_Freq, '') = '' ,
										NULL ,
										tch.Pay_Freq), proj.Pay_Frequency, emp.Pay_Frequency)
						) > 1;

      IF EXISTS (SELECT 1
                 FROM   @V_Error_Msg
                 WHERE  iswarning = 0)
        BEGIN
            SELECT error_message
            FROM   @V_Error_Msg;

            RETURN;
        END;
		
		
	-- Invalid pay-frequencies
		INSERT INTO @V_Error_Msg
		SELECT CONCAT(
                 'Can not approve the batch. SSN - ',
                 empm.SSN + ' ' + empm.First_Name + ' ' + empm.Last_Name + ' has invalid pay-frequency - ' + ISNULL(tch.Pay_Freq, '')
             ) AS error_message,
       0
		    FROM CapsPay.Tc_Timecard_Header tch
		    INNER JOIN CapsPay.Eo_Eor_Employee emp
		        ON emp.Eor_Employee_Id = tch.Eor_Employee_Id
		           AND emp.Is_Deleted = 0
		    INNER JOIN CapsPay.Eo_Eor_Employee_Master empm
		        ON empm.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id
		           AND empm.Is_Deleted = 0
		WHERE tch.Batch_Id = @P_Batch_Id
			  AND tch.Is_Deleted = 0
		      AND ISNULL(tch.Pay_Freq, '') != ''
		      AND ISNULL(tch.Pay_Freq, '') NOT IN ( 'BW', 'SM', 'SA', 'M', 'D', 'Q', 'A', 'W' );
		
		IF EXISTS (SELECT 1 FROM @V_Error_Msg WHERE iswarning = 0)
		BEGIN
		    SELECT error_message
		    FROM @V_Error_Msg;
		
		    RETURN;
		END;
		
		-- Inactive expense error 
			INSERT INTO @V_Error_Msg
			  SELECT 'Expenses ' + exd.Expense_Name + ' is inactive.' AS error_message,
					 0
			  FROM  CapsPay.Pa_Batch pb
							INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.Batch_Id = pb.Batch_Id
																		AND tch.Is_Deleted = 0
							INNER JOIN CapsPay.tc_expense tce ON tce.Timecard_Header_Id = tch.Timecard_Header_Id
																	   AND tce.Is_Deleted=0
							JOIN CapsPay.As_Expense_Definition exd ON exd.Expense_Definition_Id = tce.Expense_Definition_Id
																					AND exd.Is_Deleted = 0
																					AND exd.Is_Active = 0
																					AND NOT EXISTS(
																					SELECT 1
																					FROM   CapsPay.Pa_Batch ba
																					WHERE  ba.is_deleted = 0
																						   AND ISNULL(ba.batch_type, '') IN ('Adjustment', 'Reissue-Checks')
																						   AND ba.batch_id = @P_Batch_Id )
					 WHERE  pb.is_deleted = 0
					 AND pb.batch_id = @P_Batch_Id

			  IF EXISTS (SELECT 1
						 FROM   @V_Error_Msg
						 WHERE  iswarning = 0)
				BEGIN
					SELECT error_message
					FROM   @V_Error_Msg;

					RETURN;
				END;
		
	  INSERT INTO @V_Error_Msg
      SELECT     DISTINCT
                 'SSN # ' + CONCAT('XXX-XX-', RIGHT(emp_m.ssn,4)) + ', Timecard #' + CONVERT(VARCHAR, tch.Timecard_Header_Id)
                 + ' - Contract Expired Please Contact System Support.' AS Compute_Msg,
                 0
      FROM       Capspay.Tc_Timecard_Header tch
      INNER JOIN Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = tch.eor_employee_id
                                                AND emp.is_deleted = 0
      INNER JOIN Capspay.Eo_Eor_Employee_Master emp_m ON emp_m.eor_employee_master_id = emp.eor_employee_master_id
                                                         AND emp_m.is_deleted = 0
      INNER JOIN #tmp_gross_lines tcg ON tcg.timecard_header_id = tch.timecard_header_id
	  INNER JOIN CapsPay.Hg_Contract cont ON cont.Contract_Id = tcg.Contract_Id
      WHERE      tch.batch_id = @P_Batch_Id
                 AND tch.is_deleted = 0
                 AND ((cont.Contract_Expiration_Date IS NOT NULL)
                       AND (cont.Contract_Expiration_Date < tcg.Work_End_Date));
					   
					   

      -- Check for bad status
      IF EXISTS (SELECT 1
                 FROM   @V_Error_Msg
                 WHERE  iswarning = 0)
        BEGIN
            SELECT error_message
            FROM   @V_Error_Msg;

            RETURN;
        END;
		
		-- Arrival date time validation
		INSERT INTO @V_Error_Msg
		SELECT 'Cannot approve batch without an arrival date and time' AS error_message,
			   0
		FROM   CapsPay.Pa_Batch pb
		WHERE  pb.is_deleted = 0
			   AND pb.batch_id = @P_Batch_Id
			   AND ( Isnull(pb.Arrival_Time, '') = ''
					  OR Isnull(pb.Arrival_Date_Time, '') = '' )

		IF EXISTS (SELECT 1
				   FROM   @V_Error_Msg
				   WHERE  iswarning = 0)
		  BEGIN
			  SELECT error_message
			  FROM   @V_Error_Msg;

			  RETURN;
		  END; 

		  ---- occupation unioun
		  INSERT INTO @V_Error_Msg
            SELECT  DISTINCT
                    CONCAT('Union/Occupation/PayType are missing for the timecard', '  #', tch.Timecard_Header_Id) AS error_message,
                    0
            FROM
                    CapsPay.Tc_Timecard_Header tch
                JOIN
                    CapsPay.Tc_Timecard_Gross  tcg
                        ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
                           AND tcg.Is_Deleted = 0
            WHERE
                    tch.Is_Deleted = 0
                    AND tch.Batch_Id = @P_Batch_Id
                    AND
                        (
                            ISNULL(tcg.Schedule_Occupation_Id, 0) = 0
                            OR ISNULL(tcg.Union_Id, '') = ''
                            OR ISNULL(tcg.Pay_Type_Code, '') = ''
                        );

		IF EXISTS (SELECT 1
				   FROM   @V_Error_Msg
				   WHERE  iswarning = 0)
		  BEGIN
			  SELECT error_message
			  FROM   @V_Error_Msg;

			  RETURN;
		  END;

		  ---- union local id
        INSERT INTO @V_Error_Msg
        SELECT  DISTINCT
            CONCAT('unionLocalId in gross line is missing for the timecard', '  #', tch.Timecard_Header_Id, ' and pay type code ', tcg.Pay_Type_Code, ' and work start date ', tcg.Work_Start_Date ) AS error_message,
            0
        FROM
            CapsPay.Tc_Timecard_Header tch
                JOIN
            CapsPay.Tc_Timecard_Gross  tcg
            ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
                AND tcg.Is_Deleted = 0
        WHERE
            tch.Is_Deleted = 0
          AND tch.Batch_Id = @P_Batch_Id
          AND isNUll(tcg.union_local_id,'')='';

        IF EXISTS (SELECT 1
                           FROM   @V_Error_Msg
                           WHERE  iswarning = 0)
        BEGIN
        SELECT error_message
        FROM   @V_Error_Msg;

        RETURN;
        END;

    INSERT INTO #corpEmployees
	     (
	         last4SSN,eor_employee_id,eor_loan_out_corp_id,isActiveCorp
	     )
	 SELECT DISTINCT RIGHT(empm.SSN,4),tch.Eor_Employee_Id,emp.Eor_Loan_Out_Corp_Id,0 AS isActiveCorp
	 FROM CapsPay.Tc_Timecard_Header tch
	 JOIN CapsPay.Eo_Eor_Employee emp ON emp.Eor_Employee_Id = tch.Eor_Employee_Id AND emp.Is_Deleted=0
	 JOIN CapsPay.Eo_Eor_Employee_Master empm ON empm.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id AND empm.Is_Deleted=0
	 WHERE tch.Is_Deleted=0 AND tch.Batch_Id=@P_Batch_Id AND emp.Employee_Type_Id=2;

	 ;WITH activeCorpEmployees
	 AS
	 (SELECT DISTINCT corp.eor_employee_id
	 FROM #corpEmployees corp
	 JOIN CapsPay.Eo_Eor_Loan_Out_Corp_State st ON st.Eor_Loan_Out_Corp_Id = corp.eor_loan_out_corp_id AND st.Is_Deleted=0
	 WHERE st.Status='ACT')
	 
	 UPDATE corp SET corp.isActiveCorp=1
	 FROM #corpEmployees corp
	 JOIN activeCorpEmployees ace ON ace.eor_employee_id = corp.eor_employee_id

		-- Arrival date time validation
		INSERT INTO @V_Error_Msg
		SELECT 'Employee XXX-XX-'+corp.last4SSN+' has no active Corporation' AS error_message,
			   0
		FROM   #corpEmployees corp
		WHERE  corp.isActiveCorp=0

    
 INSERT INTO @V_Error_Msg
      SELECT     DISTINCT
                 'The selected agent is inactive. Please update the agent information before Processing.',
                 0
      FROM       Capspay.Tc_Timecard_Header tch
      INNER JOIN Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = tch.eor_employee_id
                                                AND emp.is_deleted = 0
      INNER JOIN CapsPay.Ax_Agent ax
	  ON ax.Agent_Id = emp.Agent_Id
	  AND ax.Is_Deleted=0
      WHERE      tch.batch_id = @P_Batch_Id
                 AND tch.is_deleted = 0
				 AND ISNULL(ax.Is_Active,0)=0

      IF EXISTS (SELECT 1
                 FROM   @V_Error_Msg
                 WHERE  iswarning = 0)
        BEGIN
            SELECT error_message
            FROM   @V_Error_Msg;

            RETURN;
        END;

UPDATE tch
SET tch.Is_Sick_Time_Processed = 1
FROM CapsPay.Pa_Batch pb
    JOIN CapsPay.Tc_Timecard_Header tch
        ON tch.Batch_Id = pb.Batch_Id
           AND tch.Is_Deleted = 0
WHERE pb.Batch_Id = @P_Batch_Id
      AND pb.Batch_Type = 'PensionOnly'
      AND pb.Is_Deleted = 0;


----------------------------------------------------------------------------------------------------------------------------
-----------------------Warnings printing should always be last. Any new errors to be added and printed before this----------
----------------------------------------------------------------------------------------------------------------------------
	
        
            SELECT *
            FROM   @V_Error_Msg;
      
----------------------------------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------------------------------

      EXEC CapsPay.usp_update_sick_time_hours
        @P_Batch_Id;
      
      EXEC CapsPay.usp_update_exempt_hours
        @P_Batch_Id;

END

GO