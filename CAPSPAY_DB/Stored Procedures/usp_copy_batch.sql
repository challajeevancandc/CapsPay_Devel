SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO



CREATE PROCEDURE [CapsPay].[usp_copy_batch]
    @P_Old_Batch_Id BIGINT,
    @P_New_Batch_Id BIGINT,
    @P_User_Id INT
AS
    BEGIN
        SET NOCOUNT ON;
	    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

        DECLARE @V_Batches_Work_Start_Date_Diff INT;
        DECLARE @V_Batch_Status VARCHAR(15);
        DECLARE @V_Project_Id INT;
        DECLARE @V_New_Project_Id INT;
        DECLARE @V_Client_Id INT;
        DECLARE @V_New_Client_Id INT;
        DECLARE @V_Copy_To_Diff_Project BIT;
        DECLARE @V_Copy_To_Diff_Client BIT;
        DECLARE @V_Is_Allow_Employee_Punches BIT;
        DECLARE @V_Default_Contract_Id INT;

        BEGIN TRY
            IF @P_New_Batch_Id IS NULL
                OR @P_Old_Batch_Id IS NULL
                OR @P_New_Batch_Id = @P_Old_Batch_Id
                RETURN;

            BEGIN TRANSACTION;

            SET @V_Batches_Work_Start_Date_Diff = ( SELECT  DATEDIFF(DAY,
                                                              Pb_old.work_start_date,
                                                              Pb_new.work_start_date)
                                                    FROM    Capspay.Pa_Batch pb_old
                                                            INNER JOIN Capspay.Pa_Batch pb_new ON Pb_old.batch_id = @P_Old_Batch_Id
                                                              AND Pb_new.batch_id = @P_New_Batch_Id
                                                    WHERE   Pb_old.is_deleted = 0
                                                            AND Pb_new.is_deleted = 0
                                                  );

            SELECT     --DISTINCT
                    @V_Project_Id = Pb_old.project_id,
                    @V_New_Project_Id = Pb_new.project_id,
                    @V_Client_Id = Proj.client_id,
                    @V_New_Client_Id = Proj_new.client_id,
                    @V_Copy_To_Diff_Project = IIF(Pb_old.project_id != Pb_new.project_id, 1, 0),
                    @V_Copy_To_Diff_Client = IIF(Proj.client_id != Proj_new.client_id, 1, 0),
                    @V_Batch_Status = Pb_new.batch_status
            FROM    Capspay.Pa_Batch pb_old
                    INNER JOIN Capspay.Pa_Batch pb_new ON Pb_old.batch_id = @P_Old_Batch_Id
                                                          AND Pb_new.batch_id = @P_New_Batch_Id
                    INNER JOIN Capspay.Cl_Project proj ON Proj.project_id = Pb_old.project_id
                    INNER JOIN Capspay.Cl_Project proj_new ON Proj_new.project_id = Pb_new.project_id
            WHERE   Pb_old.is_deleted = 0
                    AND Pb_new.is_deleted = 0
            ORDER BY Pb_old.project_id
                    OFFSET 0 ROWS FETCH NEXT 1 ROWS ONLY;

            IF @V_Batch_Status IS NULL
                OR @V_Batch_Status != 'Open'
                RETURN;

            SET @V_Is_Allow_Employee_Punches = ( SELECT     DISTINCT
                                                        Cl.is_allow_employee_punches
                                                 FROM   Capspay.Pa_Batch pb
                                                        INNER JOIN Capspay.Cl_Project proj ON Pb.project_id = Proj.project_id
                                                              AND Proj.is_deleted = 0
                                                        INNER JOIN Capspay.Cl_Client cl ON Cl.client_id = Proj.client_id
                                                              AND Cl.is_deleted = 0
                                                 WHERE  Pb.batch_id = @P_Old_Batch_Id
                                                        AND Pb.is_deleted = 0
                                               );

            IF @V_Is_Allow_Employee_Punches = 1
                SET @V_Batches_Work_Start_Date_Diff = 0;

            IF OBJECT_ID('tempdb..#tmp_copy_batch') IS NOT NULL
                DROP TABLE #tmp_copy_batch;

            CREATE TABLE #tmp_copy_batch
                (
                  timecard_header_id BIGINT,
                  timecard_header_id_new BIGINT,
                  employee_id BIGINT,
                  employee_id_new BIGINT,
                  project_employee_id BIGINT,
                  project_employee_id_new BIGINT,
                  project_id BIGINT,
                  project_id_new BIGINT,
                  client_id BIGINT,
                  client_id_new BIGINT,
                  contract_id INT
                );

            CREATE INDEX #tmp_copy_batch
            ON #tmp_copy_batch(timecard_header_id);

            CREATE INDEX #tmp_copy_batch1
            ON #tmp_copy_batch(timecard_header_id_new);

            CREATE INDEX #tmp_copy_batch2
            ON #tmp_copy_batch(project_employee_id);

          --    
            INSERT  INTO #tmp_copy_batch
                    ( timecard_header_id,
                      employee_id,
                      project_employee_id,
                      timecard_header_id_new,
                      employee_id_new,
                      project_employee_id_new,
                      project_id,
                      project_id_new,
                      client_id,
                      client_id_new,
                      contract_id
                    )
                    SELECT  timecard_header_id,
                            employee_id,
                            Tch.project_employee_id,
                            NULL,
                            NULL,
                            NULL,
                            @V_Project_Id,
                            @V_New_Project_Id,
                            @V_Client_Id,
                            @V_New_Client_Id,
                            tch.Contract_Id
                    FROM    Capspay.Tc_Timecard_Header tch
                            INNER JOIN Capspay.Em_Project_Employee proj_emp ON Tch.project_employee_id = Proj_emp.project_employee_id
                    WHERE   Tch.batch_id = @P_Old_Batch_Id
                            AND Tch.is_deleted = 0;

          -- When different project, copy project-locations that don't already exist
          --locations on timecard-header
            INSERT  INTO Capspay.Cl_Project_Location
                    ( location_id,
                      project_id,
                      addr_line_1,
                      city,
                      state,
                      zip,
                      country,
                      geocode,
                      municipality_code,
                      school_district_code,
                      transit_district_code,
                      is_deleted,
                      update_count,
                      updated_on,
                      updated_by
                    )
                    SELECT          DISTINCT
                            Proj_loc.location_id,
                            Zz.project_id_new,
                            Proj_loc.addr_line_1,
                            Proj_loc.city,
                            Proj_loc.[state],
                            Proj_loc.zip,
                            Proj_loc.country,
                            Proj_loc.geocode,
                            Proj_loc.municipality_code,
                            Proj_loc.school_district_code,
                            Proj_loc.transit_district_code,
                            0 AS Deleted,
                            0 AS Update_count,
                            GETDATE() AS Updated_on,
                            @P_User_Id AS Updated_by
                    FROM    #tmp_copy_batch zz
                            INNER JOIN Capspay.Tc_Timecard_Header tch ON Tch.timecard_header_id = Zz.timecard_header_id
                                                              AND Tch.is_deleted = 0
                            INNER JOIN Capspay.Cl_Project_Location proj_loc ON Proj_loc.project_id = Zz.project_id
                                                              AND Proj_loc.project_location_id = Tch.project_location_id
                                                              AND Proj_loc.is_deleted = 0
                            LEFT OUTER JOIN Capspay.Cl_Project_Location proj_loc_new ON Proj_loc_new.project_id = Zz.project_id_new
                                                              AND Proj_loc.location_id = Proj_loc_new.location_id
                                                              AND Proj_loc.zip = Proj_loc_new.zip
                                                              AND Proj_loc_new.is_deleted = 0
                    WHERE   @V_Copy_To_Diff_Project = 1
                            AND Proj_loc_new.project_location_id IS NULL;

          --locations on timecard-day
            INSERT  INTO Capspay.Cl_Project_Location
                    ( location_id,
                      project_id,
                      addr_line_1,
                      city,
                      state,
                      zip,
                      country,
                      geocode,
                      municipality_code,
                      school_district_code,
                      transit_district_code,
                      is_deleted,
                      update_count,
                      updated_on,
                      updated_by
                    )
                    SELECT          DISTINCT
                            Proj_loc.location_id,
                            Zz.project_id_new,
                            Proj_loc.addr_line_1,
                            Proj_loc.city,
                            Proj_loc.[state],
                            Proj_loc.zip,
                            Proj_loc.country,
                            Proj_loc.geocode,
                            Proj_loc.municipality_code,
                            Proj_loc.school_district_code,
                            Proj_loc.transit_district_code,
                            0 AS Deleted,
                            0 AS Update_count,
                            GETDATE() AS Updated_on,
                            @P_User_Id AS Updated_by
                    FROM    #tmp_copy_batch zz
                            INNER JOIN Capspay.Tc_Timecard_Day tch ON Tch.timecard_header_id = Zz.timecard_header_id
                                                              AND Tch.is_deleted = 0
                            INNER JOIN Capspay.Cl_Project_Location proj_loc ON Proj_loc.project_id = Zz.project_id
                                                              AND Proj_loc.project_location_id = Tch.project_location_id
                                                              AND Proj_loc.is_deleted = 0
                            LEFT OUTER JOIN Capspay.Cl_Project_Location proj_loc_new ON Proj_loc_new.project_id = Zz.project_id_new
                                                              AND Proj_loc.location_id = Proj_loc_new.location_id
                                                              AND Proj_loc.zip = Proj_loc_new.zip
                                                              AND Proj_loc_new.is_deleted = 0
                    WHERE   @V_Copy_To_Diff_Project = 1
                            AND Proj_loc_new.project_location_id IS NULL;

          -- When different project, create project-contracts for any that don't already exist at client or project
		  CREATE TABLE #tmp_client_project_contract
            (
                contract_id INT
            );

		  INSERT INTO #tmp_client_project_contract
		  (
			 contract_id
		  )
		  SELECT DISTINCT ISNULL(cl_cont.Contract_Id, ISNULL(proj_cont.Contract_Id, 0))
            FROM    #tmp_copy_batch zz
            LEFT OUTER JOIN Capspay.Cl_Client_Contract cl_cont ON cl_cont.client_id = Zz.client_id_new
                                                              AND cl_cont.is_deleted = 0
            LEFT OUTER JOIN Capspay.Cl_Project_Contract proj_cont ON proj_cont.project_id = Zz.project_id_new
                                                              AND proj_cont.is_deleted = 0;

          -- When same client, use the same client-employees - set new ids = old ids
            UPDATE  #tmp_copy_batch
            SET     employee_id_new = employee_id
            WHERE   @V_Copy_To_Diff_Client = 0;

          -- When same project, use the same project-employees - set new ids = old ids
            UPDATE  #tmp_copy_batch
            SET     project_employee_id_new = project_employee_id
            WHERE   @V_Copy_To_Diff_Project = 0;

          -- When different client, try to match to existing client-employees by SSN and last name
            UPDATE  #tmp_copy_batch
            SET     employee_id_new = Cl_emp_new.employee_id
            FROM    #tmp_copy_batch zz
                    INNER JOIN Capspay.Em_Employee cl_emp ON Zz.employee_id = Cl_emp.employee_id
                    LEFT OUTER JOIN Capspay.Em_Employee cl_emp_new ON Cl_emp_new.client_id = Zz.client_id_new
                                                              AND Cl_emp_new.ssn = Cl_emp.ssn
                                                              AND Cl_emp_new.am_employee_num = Cl_emp.am_employee_num
                                                              AND Cl_emp_new.last_name = Cl_emp.last_name
                                                              AND Cl_emp_new.is_deleted = 0
            WHERE   @V_Copy_To_Diff_Client = 1
                    AND Cl_emp_new.employee_id IS NOT NULL;

          --When different client, insert new client-employees by SSN and last name
            INSERT  INTO Capspay.Em_Employee
                    ( client_id,
                      last_name,
                      first_name,
                      ssn,
                      wcomp_type_code,
                      am_employee_num,
                      email,
                      suta_state,
                      is_corp_ind,
                      is_deleted,
                      update_count,
                      updated_on,
                      updated_by,
                      eor_employee_id
                    )
                    SELECT  Zz.client_id_new,
                            last_name,
                            first_name,
                            ssn,
                            wcomp_type_code,
                            am_employee_num,
                            email,
                            suta_state,
                            is_corp_ind,
                            Cl_emp.is_deleted,
                            0 AS Update_count,
                            GETDATE() AS Updated_on,
                            @P_User_Id AS Updated_by,
                            Cl_emp.eor_employee_id
                    FROM    #tmp_copy_batch zz
                            INNER JOIN Capspay.Em_Employee cl_emp ON Zz.employee_id = Cl_emp.employee_id
                    WHERE   @V_Copy_To_Diff_Client = 1
                            AND Zz.employee_id_new IS NULL;

          --Now match the new client-employees by SSN and last name
            UPDATE  #tmp_copy_batch
            SET     employee_id_new = Cl_emp_new.employee_id
            FROM    #tmp_copy_batch zz
                    INNER JOIN Capspay.Em_Employee cl_emp ON Cl_emp.employee_id = Zz.employee_id
                    INNER JOIN Capspay.Em_Employee cl_emp_new ON Cl_emp_new.client_id = Zz.client_id_new
                                                              AND Cl_emp_new.ssn = Cl_emp.ssn
                                                              AND Cl_emp_new.am_employee_num = Cl_emp.am_employee_num
                                                              AND Cl_emp_new.last_name = Cl_emp.last_name
                                                              AND Cl_emp_new.is_deleted = 0
            WHERE   @V_Copy_To_Diff_Client = 1
                    AND Zz.employee_id_new IS NULL;

          -- When different project, try to match to existing project-employees by contract, union, and schedule
            UPDATE  #tmp_copy_batch
            SET     project_employee_id_new = Proj_emp_new.project_employee_id
            FROM    #tmp_copy_batch zz
                    LEFT OUTER JOIN #tmp_client_project_contract con ON zz.contract_id = con.contract_id
                    INNER JOIN Capspay.Em_Project_Employee proj_emp ON Zz.project_employee_id = Proj_emp.project_employee_id
                    LEFT OUTER JOIN Capspay.Em_Project_Employee proj_emp_new ON Proj_emp_new.employee_id = Zz.employee_id_new
                                                              AND Proj_emp_new.project_id = Zz.project_id_new
                                                              AND (
																	(con.contract_id is null
	                                                              	AND Exists(select * from #tmp_client_project_contract where contract_id = proj_emp_new.contract_id)
                                                              		)
																	OR
																	(Proj_emp_new.contract_id = Proj_emp.contract_id
																	AND Proj_emp_new.union_contract_id = Proj_emp.contract_id
																	AND Proj_emp_new.schedule_id = Proj_emp.schedule_id
																	AND Proj_emp_new.is_deleted = 0)
																)
            WHERE   @V_Copy_To_Diff_Project = 1
                    AND Zz.employee_id_new IS NOT NULL
                    AND Zz.project_employee_id_new IS NULL
                    AND Proj_emp_new.project_employee_id IS NOT NULL;

			-- Lowest Contract in the list.
		  SELECT  
		  @V_Default_Contract_Id = MIN(contract_id)
		  FROM #tmp_client_project_contract;

          -- When different project, insert new project-employees where they don't already exist
            INSERT  INTO Capspay.Em_Project_Employee
                    ( project_id,
                      employee_id,
                      contract_id,
                      union_contract_id,
                      schedule_id,
                      hire_location_id,
                      wcomp_type_code,
                      is_on_producer_week,
                      is_overtime_exempt,
                      is_restrict_to_8_per_day,
                      is_allow_pay_below_scale,
                      accrual_paid_unworked_hol,
                      card_number,
                      is_active,
                      is_pay_expense_sep_check,
                      is_deleted,
                      update_count,
                      updated_on,
                      updated_by,
                      department_id
                    )
                    SELECT          DISTINCT
                            Zz.project_id_new,
                            Zz.employee_id_new,
                            case when con.contract_id = Proj_emp.contract_id then Proj_emp.contract_id else @V_Default_Contract_Id end,
                            case when con.contract_id = Proj_emp.contract_id then Proj_emp.union_contract_id else null end,
                            case when con.contract_id = Proj_emp.contract_id then Proj_emp.schedule_id else null end,
                            Proj_emp.hire_location_id,
                            Proj_emp.wcomp_type_code,
                            Proj_emp.is_on_producer_week,
                            Proj_emp.is_overtime_exempt,
                            Proj_emp.is_restrict_to_8_per_day,
                            Proj_emp.is_allow_pay_below_scale,
                            Proj_emp.accrual_paid_unworked_hol,
                            Proj_emp.card_number,
                            Proj_emp.is_active,
                            Proj_emp.is_pay_expense_sep_check,
                            0 AS Deleted,
                            0 AS Update_count,
                            GETDATE() AS Updated_on,
                            @P_User_Id AS Updated_by,
                            Proj_emp.department_id
                    FROM    #tmp_copy_batch zz
                            LEFT OUTER JOIN #tmp_client_project_contract con ON zz.contract_id = con.contract_id
                            INNER JOIN Capspay.Em_Project_Employee proj_emp ON Zz.project_employee_id = Proj_emp.project_employee_id
                            LEFT OUTER JOIN Capspay.Em_Project_Employee proj_emp_new ON Proj_emp_new.project_id = Zz.project_id_new
                                                              AND Proj_emp_new.employee_id = Zz.employee_id_new
                                                              AND Proj_emp.schedule_id = Proj_emp_new.schedule_id
                                                              AND Proj_emp_new.is_deleted = 0
                    WHERE   @V_Copy_To_Diff_Project = 1
                            AND Zz.employee_id_new IS NOT NULL
                            AND Zz.project_employee_id_new IS NULL
                            AND Proj_emp_new.project_employee_id IS NULL;

          -- When different project, match any new project-employees by contract, union, and schedule
            UPDATE  #tmp_copy_batch
            SET     project_employee_id_new = Proj_emp_new.project_employee_id
            FROM    #tmp_copy_batch zz
                    LEFT OUTER JOIN #tmp_client_project_contract con ON zz.contract_id = con.contract_id
                    INNER JOIN Capspay.Em_Project_Employee proj_emp ON Zz.project_employee_id = Proj_emp.project_employee_id
                    INNER JOIN Capspay.Em_Project_Employee proj_emp_new ON Proj_emp_new.employee_id = Zz.employee_id_new
                                                              AND Proj_emp_new.project_id = Zz.project_id_new
																AND (
																	(
																		con.contract_id is null
																		AND EXISTS(select * from #tmp_client_project_contract where contract_id = proj_emp_new.contract_id)
																	) 
																	OR (
																		Proj_emp_new.contract_id = Proj_emp.contract_id
																		AND Proj_emp_new.union_contract_id = Proj_emp.union_contract_id
																		AND Proj_emp_new.schedule_id = Proj_emp.schedule_id
																		AND Proj_emp_new.is_deleted = 0
																	)
																)
            WHERE   @V_Copy_To_Diff_Project = 1
                    AND Zz.employee_id_new IS NOT NULL
                    AND Zz.project_employee_id_new IS NULL;

          -- When different project, copy project-employee occupations that don't already exist.
            INSERT  INTO Capspay.Em_Occupation
                    ( project_employee_id,
                      schedule_occupation_id,
                      effective_date,
                      pay_rate,
                      distant_pay_rate,
                      rate_units,
                      hourly_pay_rate,
                      distant_hourly_pay_rate,
                      is_pay_premium_ot,
                      ot_premium_based_on,
                      distant_ot_premium_based_on,
                      hourly_ot_rate,
                      distant_hourly_ot_rate,
                      min_call_hrs,
                      guarantee_hours,
                      distant_guarantee_hours,
                      guarantee_days,
                      distant_guarantee_days,
                      prod_fee,
                      distant_prod_fee,
                      prod_fee_cap,
                      distant_prod_fee_cap,
                      prod_fee_units,
                      tk1_default,
                      tk2_default,
                      tk3_default,
                      tk4_default,
                      tk5_default,
                      tk6_default,
                      tk7_default,
                      tk8_default,
                      tk9_default,
                      tk10_default,
                      distant_tk1_default,
                      distant_tk2_default,
                      distant_tk3_default,
                      distant_tk4_default,
                      distant_tk5_default,
                      distant_tk6_default,
                      distant_tk7_default,
                      distant_tk8_default,
                      distant_tk9_default,
                      distant_tk10_default,
                      is_deleted,
                      update_count,
                      updated_on,
                      updated_by
                    )
                    SELECT          DISTINCT
                            Zz.project_employee_id_new,
                            Occ.schedule_occupation_id,
                            Occ.effective_date,
                            Occ.pay_rate,
                            Occ.distant_pay_rate,
                            Occ.rate_units,
                            Occ.hourly_pay_rate,
                            Occ.distant_hourly_pay_rate,
                            Occ.is_pay_premium_ot,
                            Occ.ot_premium_based_on,
                            Occ.distant_ot_premium_based_on,
                            Occ.hourly_ot_rate,
                            Occ.distant_hourly_ot_rate,
                            Occ.min_call_hrs,
                            Occ.guarantee_hours,
                            Occ.distant_guarantee_hours,
                            Occ.guarantee_days,
                            Occ.distant_guarantee_days,
                            Occ.prod_fee,
                            Occ.distant_prod_fee,
                            Occ.prod_fee_cap,
                            Occ.distant_prod_fee_cap,
                            Occ.prod_fee_units,
                            Occ.tk1_default,
                            Occ.tk2_default,
                            Occ.tk3_default,
                            Occ.tk4_default,
                            Occ.tk5_default,
                            Occ.tk6_default,
                            Occ.tk7_default,
                            Occ.tk8_default,
                            Occ.tk9_default,
                            Occ.tk10_default,
                            Occ.distant_tk1_default,
                            Occ.distant_tk2_default,
                            Occ.distant_tk3_default,
                            Occ.distant_tk4_default,
                            Occ.distant_tk5_default,
                            Occ.distant_tk6_default,
                            Occ.distant_tk7_default,
                            Occ.distant_tk8_default,
                            Occ.distant_tk9_default,
                            Occ.distant_tk10_default,
                            Occ.is_deleted,
                            0 AS Update_count,
                            GETDATE() AS Updated_on,
                            @P_User_Id AS Updated_by
                    FROM    #tmp_copy_batch zz
                            INNER JOIN Capspay.Em_Occupation occ ON Zz.project_employee_id = Occ.project_employee_id
                                                              AND Occ.is_deleted = 0
                            INNER JOIN Capspay.Em_Project_Employee proj_emp ON Zz.project_employee_id = Proj_emp.project_employee_id
                            INNER JOIN #tmp_client_project_contract con ON proj_emp.Contract_Id = con.contract_id
                            INNER JOIN Capspay.Hg_Schedule_Occupation so ON Occ.schedule_occupation_id = So.schedule_occupation_id
                                                              AND Proj_emp.schedule_id = So.schedule_id
                                                              AND So.is_deleted = 0
                            LEFT OUTER JOIN Capspay.Em_Occupation occ_new ON Zz.project_employee_id_new = Occ_new.project_employee_id
                                                              AND Occ_new.schedule_occupation_id = So.schedule_occupation_id
                                                              AND Occ_new.is_deleted = 0
                    WHERE   @V_Copy_To_Diff_Project = 1
                            AND Zz.project_employee_id_new IS NOT NULL
                            AND Occ_new.occupation_id IS NULL; -- check for existing occupations

          -- Now insert the new timecard-headers, marking idTemp as the original idtimecard_header
            INSERT  INTO Capspay.Tc_Timecard_Header
                    ( location_id,
                      project_location_id,
                      client_prod_job_num_id,
                       --Calc_Error ,
                      created_by,
                      start_of_week,
                      contract_id,
                      is_no_pension,
                      occupation_id,
                      pay_rate,
                      rate_units,
                      hourly_pay_rate,
                      is_pay_premium_ot,
                      ot_premium_based_on,
                      hourly_ot_rate,
                      prior_period_work_days,
                      is_override_consec_days,
                      guarantee_hours,
                      guarantee_days,
                      min_call_hrs,
                      is_payout_holiday,
                      is_payout_vacation,
                      is_payout_ot_only,
                      is_payout_st_only,
                      total_gross,
                      total_expenses,
                      total_otherpay,
                      estimated_gross,
                      pay_freq,
                      voucher_number,
                      is_new_commercial,
                      hire_location_id,
                      is_allow_partial_work_week,
                      pay_sheet_id,
                      is_deductions_calced,
                      is_fringes_calced,
                      temp_id,
                      is_deleted,
                      update_count,
                      updated_on,
                      updated_by,
                      batch_id,
                      project_employee_id,
                      timecard_header_adjusted_from_id,
                      is_reduce_fwt_to_avoid_recoup,
                      is_reduce_swt_to_avoid_recoup,
                      resident_geocode,
                      work_period_d,
                      work_period_w,
                      work_period_bw,
                      work_period_sm,
                      work_period_m,
                      work_period_q,
                      work_period_sa,
                      work_period_a,
                      check_memo,
                      is_flagged,
                      is_cfwt_exempt,
                      is_sick_time_accrual,
                      timecard_type_id,
                      union_local_id,
                      is_calc_error,
                      eor_employee_id
                    )
                    SELECT          DISTINCT
                            Tch.location_id,
                            Proj_loc_new.project_location_id,
                            CASE WHEN tch.client_prod_job_num_id = 0 THEN NULL
                                 ELSE tch.client_prod_job_num_id
                            END,
                          --tch.calc_error,
                            Tch.created_by,
                            DATEADD(DAY, @V_Batches_Work_Start_Date_Diff,
                                    Tch.start_of_week) AS Startofweek,
                            case when con.contract_id = tch.Contract_Id then tch.Contract_Id else @V_Default_Contract_Id end,
                            Tch.is_no_pension,
                            case when con.contract_id = tch.Contract_Id then Occ_new.occupation_id else null end,
                            case when con.contract_id = tch.Contract_Id then Tch.pay_rate else null end,
                            case when con.contract_id = tch.Contract_Id then Tch.rate_units else null end,
                            case when con.contract_id = tch.Contract_Id then Tch.hourly_pay_rate else 0 end,
                            Tch.is_pay_premium_ot,
                            Tch.ot_premium_based_on,
                            case when con.contract_id = tch.Contract_Id then Tch.hourly_ot_rate else 0 end,
                            Tch.prior_period_work_days,
                            Tch.is_override_consec_days,
                            case when con.contract_id = tch.Contract_Id then Tch.guarantee_hours else 0 end,
                            case when con.contract_id = tch.Contract_Id then Tch.guarantee_days else 0 end,
                            case when con.contract_id = tch.Contract_Id then Tch.min_call_hrs else 0 end,
                            Tch.is_payout_holiday,
                            Tch.is_payout_vacation,
                            Tch.is_payout_ot_only,
                            Tch.is_payout_st_only,
                            CASE WHEN Tch.timecard_type_id = 5 and con.contract_id = tch.Contract_Id
                                 -- AND COALESCE(Tch.prev_timecard_type_id, '') = '' THEN
                                      THEN Tch.total_gross
                                 ELSE 0.00
                            END AS Total_gross,
                            0 AS Total_expenses,
                            0 AS Total_otherpay,
                            case when con.contract_id = tch.Contract_Id then Tch.estimated_gross else 0 end,
                            Tch.pay_freq,
                            Tch.voucher_number,
                          --tch.wcomp_type_code,
                          --tch.union_id,
                            Tch.is_new_commercial,
                            Tch.hire_location_id,
                            Tch.is_allow_partial_work_week,
                            NULL AS Idpay_sheet,
                            0 AS Is_deductions_calced,
                            0 AS Is_fringes_calced,
                            Zz.timecard_header_id AS Idtemp,
                            0 AS Deleted,
                            0 AS Update_count,
                            GETDATE() AS Updated_on,
                            @P_User_Id AS Updated_by,
                            @P_New_Batch_Id AS Batch_id,
                            Zz.project_employee_id_new,
                            NULL AS Timecard_Header_Id,
                            0 AS Is_reduce_fwt_to_avoid_recoup,
                            0 AS Is_reduce_swt_to_avoid_recoup,
                            Tch.resident_geocode AS Resident_geocode,
                            DATEPART(Yyyy,
                                     DATEADD(DAY,
                                             @V_Batches_Work_Start_Date_Diff,
                                             Tch.start_of_week)) * 1000
                            + DATEPART(Dd,
                                       DATEADD(DAY,
                                               @V_Batches_Work_Start_Date_Diff,
                                               Tch.start_of_week)) AS Work_period_d,
                            DATEPART(Yyyy,
                                     DATEADD(DAY,
                                             @V_Batches_Work_Start_Date_Diff,
                                             Tch.start_of_week)) * 100
                            + DATEPART(Wk,
                                       DATEADD(DAY,
                                               @V_Batches_Work_Start_Date_Diff,
                                               Tch.start_of_week)) AS Work_period_w,
                            DATEPART(Yyyy,
                                     DATEADD(DAY,
                                             @V_Batches_Work_Start_Date_Diff,
                                             Tch.start_of_week)) * 100
                            + FLOOR(DATEPART(Wk,
                                             DATEADD(DAY,
                                                     @V_Batches_Work_Start_Date_Diff,
                                                     Tch.start_of_week)) / 2)
                            + DATEPART(Wk,
                                       DATEADD(DAY,
                                               @V_Batches_Work_Start_Date_Diff,
                                               Tch.start_of_week)) % 2 AS Work_period_bw,
                            DATEPART(Yyyy,
                                     DATEADD(DAY,
                                             @V_Batches_Work_Start_Date_Diff,
                                             Tch.start_of_week)) * 100
                            + CASE WHEN DATEPART(Dd,
                                                 DATEADD(DAY,
                                                         @V_Batches_Work_Start_Date_Diff,
                                                         Tch.start_of_week)) <= 15
                                   THEN ( ( DATEPART(Mm,
                                                     DATEADD(DAY,
                                                             @V_Batches_Work_Start_Date_Diff,
                                                             Tch.start_of_week))
                                            * 2 ) - 1 )
                                   ELSE ( DATEPART(Mm,
                                                   DATEADD(DAY,
                                                           @V_Batches_Work_Start_Date_Diff,
                                                           Tch.start_of_week))
                                          * 2 )
                              END AS Work_period_sm,
                            CONCAT(DATEPART(Yyyy,
                                            DATEADD(DAY,
                                                    @V_Batches_Work_Start_Date_Diff,
                                                    Tch.start_of_week)),
                                   DATEPART(MONTH,
                                            DATEADD(DAY,
                                                    @V_Batches_Work_Start_Date_Diff,
                                                    Tch.start_of_week))) AS Work_period_m,
                            DATEPART(Yyyy,
                                     DATEADD(DAY,
                                             @V_Batches_Work_Start_Date_Diff,
                                             Tch.start_of_week)) * 100
                            + DATEPART(Qq,
                                       DATEADD(DAY,
                                               @V_Batches_Work_Start_Date_Diff,
                                               Tch.start_of_week)) AS Work_period_q,
                            DATEPART(Yyyy,
                                     DATEADD(DAY,
                                             @V_Batches_Work_Start_Date_Diff,
                                             Tch.start_of_week)) * 100
                            + CASE WHEN DATEPART(Mm,
                                                 DATEADD(DAY,
                                                         @V_Batches_Work_Start_Date_Diff,
                                                         Tch.start_of_week)) < 7
                                   THEN 1
                                   ELSE 2
                              END AS Work_period_sa,
                            DATEPART(Yyyy,
                                     DATEADD(DAY,
                                             @V_Batches_Work_Start_Date_Diff,
                                             Tch.start_of_week)) AS Work_period_a,
                            NULL AS Check_memo,
                            Tch.is_flagged,
                            NULL AS Is_cfwt_exempt,
                            NULL AS Is_sick_time_accrual,
                            Tch.timecard_type_id Timecard_type_id,
                            case when con.contract_id = tch.Contract_Id then Tch.union_local_id else null end,
                            Tch.is_calc_error Is_calc_error,
                            Cl_emp.eor_employee_id
                    FROM    Capspay.Tc_Timecard_Header tch
                            INNER JOIN #tmp_copy_batch zz ON Tch.timecard_header_id = Zz.timecard_header_id
                            LEFT OUTER JOIN #tmp_client_project_contract con ON zz.contract_id = con.contract_id
                            INNER JOIN Capspay.Em_Occupation occ ON Occ.occupation_id = Tch.occupation_id
                            LEFT OUTER JOIN Capspay.Em_Occupation occ_new ON Zz.project_employee_id_new = Occ_new.project_employee_id
                                                              AND Occ_new.is_deleted = 0
                                                              AND ( ( @V_Copy_To_Diff_Project = 1
                                                              AND Occ.schedule_occupation_id = Occ_new.schedule_occupation_id
                                                              )
                                                              OR ( @V_Copy_To_Diff_Project = 0
                                                              AND Occ.occupation_id = Occ_new.occupation_id
                                                              )
                                                              )
                            LEFT OUTER JOIN Capspay.Tc_Timecard_Header tch_new ON Tch_new.batch_id = @P_New_Batch_Id
                                                              AND Tch_new.project_employee_id = Zz.project_employee_id_new
                                                              AND Tch_new.is_deleted = 0
                            INNER JOIN Capspay.Cl_Project_Location proj_loc ON Proj_loc.project_id = Zz.project_id
                                                              AND ( ( COALESCE(Tch.project_location_id,
                                                              0) > 0
                                                              AND Tch.project_location_id = Proj_loc.project_location_id
                                                              )
                                                              OR ( COALESCE(Tch.project_location_id,
                                                              0) = 0
                                                              AND Tch.location_id = Proj_loc.location_id
                                                              )
                                                              )
                            LEFT OUTER JOIN Capspay.Cl_Project_Location proj_loc_new ON Proj_loc_new.project_id = Zz.project_id_new
                                                              AND Proj_loc.location_id = Proj_loc_new.location_id
                                                              AND Proj_loc.zip = Proj_loc_new.zip
                                                              AND Proj_loc_new.is_deleted = 0
                            LEFT OUTER JOIN Capspay.Em_Employee cl_emp ON Cl_emp.employee_id = Zz.employee_id_new
                    WHERE   Tch.is_deleted = 0
                            AND @V_Is_Allow_Employee_Punches = 0
                            AND Tch_new.timecard_header_id IS NULL;

		-- Now insert the new timecard-headers, marking @V_Is_Allow_Employee_Punches as 1
            INSERT  INTO Capspay.Tc_Timecard_Header
                    ( location_id,
                      project_location_id,
                      client_prod_job_num_id,
                       --Calc_Error ,
                      created_by,
                      start_of_week,
                      contract_id,
                      is_no_pension,
                      occupation_id,
                      pay_rate,
                      rate_units,
                      hourly_pay_rate,
                      is_pay_premium_ot,
                      ot_premium_based_on,
                      hourly_ot_rate,
                      prior_period_work_days,
                      is_override_consec_days,
                      guarantee_hours,
                      guarantee_days,
                      min_call_hrs,
                      is_payout_holiday,
                      is_payout_vacation,
                      is_payout_ot_only,
                      is_payout_st_only,
                      pay_freq,
                      voucher_number,
                      is_new_commercial,
                      hire_location_id,
                      is_allow_partial_work_week,
                      pay_sheet_id,
                      is_deductions_calced,
                      is_fringes_calced,
                      temp_id,
                      is_deleted,
                      update_count,
                      updated_on,
                      updated_by,
                      batch_id,
                      project_employee_id,
                      timecard_header_adjusted_from_id,
                      is_reduce_fwt_to_avoid_recoup,
                      is_reduce_swt_to_avoid_recoup,
                      resident_geocode,
                      work_period_d,
                      work_period_w,
                      work_period_bw,
                      work_period_sm,
                      work_period_m,
                      work_period_q,
                      work_period_sa,
                      work_period_a,
                      check_memo,
                      is_flagged,
                      is_cfwt_exempt,
                      is_sick_time_accrual,
                      timecard_type_id,
                      union_local_id,
                      is_calc_error,
                      eor_employee_id
                    )
                    SELECT          DISTINCT
                            Tch.location_id,
                            Proj_loc_new.project_location_id,
                            CASE WHEN tch.client_prod_job_num_id = 0 THEN NULL
                                 ELSE tch.client_prod_job_num_id
                            END,
                          --tch.calc_error,
                            Tch.created_by,
                            DATEADD(DAY, @V_Batches_Work_Start_Date_Diff,
                                    Tch.start_of_week) AS Startofweek,
                            case when con.contract_id = tch.Contract_Id then tch.Contract_Id else @V_Default_Contract_Id end,
                            Tch.is_no_pension,
                            case when con.contract_id = tch.Contract_Id then Occ_new.occupation_id else null end,
                            case when con.contract_id = tch.Contract_Id then Tch.pay_rate else null end,
                            case when con.contract_id = tch.Contract_Id then Tch.rate_units else null end,
                            case when con.contract_id = tch.Contract_Id then Tch.hourly_pay_rate else 0 end,
                            Tch.is_pay_premium_ot,
                            Tch.ot_premium_based_on,
                            case when con.contract_id = tch.Contract_Id then Tch.hourly_ot_rate else 0 end,
                            Tch.prior_period_work_days,
                            Tch.is_override_consec_days,
                            case when con.contract_id = tch.Contract_Id then Tch.guarantee_hours else 0 end,
                            case when con.contract_id = tch.Contract_Id then Tch.guarantee_days else 0 end,
                            case when con.contract_id = tch.Contract_Id then Tch.min_call_hrs else 0 end,
                            Tch.is_payout_holiday,
                            Tch.is_payout_vacation,
                            Tch.is_payout_ot_only,
                            Tch.is_payout_st_only,
                            Tch.pay_freq,
                            Tch.voucher_number,
                          --tch.wcomp_type_code,
                          --tch.union_id,
                            Tch.is_new_commercial,
                            Tch.hire_location_id,
                            Tch.is_allow_partial_work_week,
                            NULL AS Idpay_sheet,
                            0 AS Is_deductions_calced,
                            0 AS Is_fringes_calced,
                            Zz.timecard_header_id AS Idtemp,
                            0 AS Deleted,
                            0 AS Update_count,
                            GETDATE() AS Updated_on,
                            @P_User_Id AS Updated_by,
                            @P_New_Batch_Id AS Batch_id,
                            Zz.project_employee_id_new,
                            NULL AS Timecard_Header_Id,
                            0 AS Is_reduce_fwt_to_avoid_recoup,
                            0 AS Is_reduce_swt_to_avoid_recoup,
                            Tch.resident_geocode AS Resident_geocode,
                            DATEPART(Yyyy,
                                     DATEADD(DAY,
                                             @V_Batches_Work_Start_Date_Diff,
                                             Tch.start_of_week)) * 1000
                            + DATEPART(Dd,
                                       DATEADD(DAY,
                                               @V_Batches_Work_Start_Date_Diff,
                                               Tch.start_of_week)) AS Work_period_d,
                            DATEPART(Yyyy,
                                     DATEADD(DAY,
                                             @V_Batches_Work_Start_Date_Diff,
                                             Tch.start_of_week)) * 100
                            + DATEPART(Wk,
                                       DATEADD(DAY,
                                               @V_Batches_Work_Start_Date_Diff,
                                               Tch.start_of_week)) AS Work_period_w,
                            DATEPART(Yyyy,
                                     DATEADD(DAY,
                                             @V_Batches_Work_Start_Date_Diff,
                                             Tch.start_of_week)) * 100
                            + FLOOR(DATEPART(Wk,
                                             DATEADD(DAY,
                                                     @V_Batches_Work_Start_Date_Diff,
                                                     Tch.start_of_week)) / 2)
                            + DATEPART(Wk,
                                       DATEADD(DAY,
                                               @V_Batches_Work_Start_Date_Diff,
                                               Tch.start_of_week)) % 2 AS Work_period_bw,
                            DATEPART(Yyyy,
                                     DATEADD(DAY,
                                             @V_Batches_Work_Start_Date_Diff,
                                             Tch.start_of_week)) * 100
                            + CASE WHEN DATEPART(Dd,
                                                 DATEADD(DAY,
                                                         @V_Batches_Work_Start_Date_Diff,
                                                         Tch.start_of_week)) <= 15
                                   THEN ( ( DATEPART(Mm,
                                                     DATEADD(DAY,
                                                             @V_Batches_Work_Start_Date_Diff,
                                                             Tch.start_of_week))
                                            * 2 ) - 1 )
                                   ELSE ( DATEPART(Mm,
                                                   DATEADD(DAY,
                                                           @V_Batches_Work_Start_Date_Diff,
                                                           Tch.start_of_week))
                                          * 2 )
                              END AS Work_period_sm,
                            CONCAT(DATEPART(Yyyy,
                                            DATEADD(DAY,
                                                    @V_Batches_Work_Start_Date_Diff,
                                                    Tch.start_of_week)),
                                   DATEPART(MONTH,
                                            DATEADD(DAY,
                                                    @V_Batches_Work_Start_Date_Diff,
                                                    Tch.start_of_week))) AS Work_period_m,
                            DATEPART(Yyyy,
                                     DATEADD(DAY,
                                             @V_Batches_Work_Start_Date_Diff,
                                             Tch.start_of_week)) * 100
                            + DATEPART(Qq,
                                       DATEADD(DAY,
                                               @V_Batches_Work_Start_Date_Diff,
                                               Tch.start_of_week)) AS Work_period_q,
                            DATEPART(Yyyy,
                                     DATEADD(DAY,
                                             @V_Batches_Work_Start_Date_Diff,
                                             Tch.start_of_week)) * 100
                            + CASE WHEN DATEPART(Mm,
                                                 DATEADD(DAY,
                                                         @V_Batches_Work_Start_Date_Diff,
                                                         Tch.start_of_week)) < 7
                                   THEN 1
                                   ELSE 2
                              END AS Work_period_sa,
                            DATEPART(Yyyy,
                                     DATEADD(DAY,
                                             @V_Batches_Work_Start_Date_Diff,
                                             Tch.start_of_week)) AS Work_period_a,
                            NULL AS Check_memo,
                            Tch.is_flagged,
                            NULL AS Is_cfwt_exempt,
                            NULL AS Is_sick_time_accrual,
                            Tch.timecard_type_id Timecard_type_id,
                            case when con.contract_id = tch.Contract_Id then Tch.union_local_id else null end,
                            Tch.is_calc_error Is_calc_error,
                            Cl_emp.eor_employee_id
                    FROM    Capspay.Tc_Timecard_Header tch
                            INNER JOIN #tmp_copy_batch zz ON Tch.timecard_header_id = Zz.timecard_header_id
                            LEFT OUTER JOIN #tmp_client_project_contract con ON zz.contract_id = con.contract_id
                            INNER JOIN Capspay.Em_Occupation occ ON Occ.occupation_id = Tch.occupation_id
                            LEFT OUTER JOIN Capspay.Em_Occupation occ_new ON Zz.project_employee_id_new = Occ_new.project_employee_id
                                                              AND Occ_new.is_deleted = 0
                                                              AND ( ( @V_Copy_To_Diff_Project = 1
                                                              AND Occ.schedule_occupation_id = Occ_new.schedule_occupation_id
                                                              )
                                                              OR ( @V_Copy_To_Diff_Project = 0
                                                              AND Occ.occupation_id = Occ_new.occupation_id
                                                              )
                                                              )
                            LEFT OUTER JOIN Capspay.Tc_Timecard_Header tch_new ON Tch_new.batch_id = @P_New_Batch_Id
                                                              AND Tch_new.project_employee_id = Zz.project_employee_id_new
                                                              AND Tch_new.is_deleted = 0
                            INNER JOIN Capspay.Cl_Project_Location proj_loc ON Proj_loc.project_id = Zz.project_id
                                                              AND ( ( COALESCE(Tch.project_location_id,
                                                              0) > 0
                                                              AND Tch.project_location_id = Proj_loc.project_location_id
                                                              )
                                                              OR ( COALESCE(Tch.project_location_id,
                                                              0) = 0
                                                              AND Tch.location_id = Proj_loc.location_id
                                                              )
                                                              )
                            LEFT OUTER JOIN Capspay.Cl_Project_Location proj_loc_new ON Proj_loc_new.project_id = Zz.project_id_new
                                                              AND Proj_loc.location_id = Proj_loc_new.location_id
                                                              AND Proj_loc.zip = Proj_loc_new.zip
                                                              AND Proj_loc_new.is_deleted = 0
                            LEFT OUTER JOIN Capspay.Em_Employee cl_emp ON Cl_emp.employee_id = Zz.employee_id_new
                    WHERE   Tch.is_deleted = 0
                            AND @V_Is_Allow_Employee_Punches = 1
                            AND Tch_new.timecard_header_id IS NULL;

          -- pick up the new idtimecard_header, using idtemp = original idtimecard_header
            UPDATE  #tmp_copy_batch
            SET     timecard_header_id_new = Tch.timecard_header_id
            FROM    #tmp_copy_batch zz
                    JOIN Capspay.Tc_Timecard_Header tch ON Zz.timecard_header_id = Tch.temp_id AND tch.Is_Deleted=0
            WHERE   @V_Is_Allow_Employee_Punches = 0;

            INSERT  INTO Capspay.Tc_Timecard_Header_Tk
                    ( tk1_val,
                      tk2_val,
                      tk3_val,
                      tk4_val,
                      tk5_val,
                      tk6_val,
                      tk7_val,
                      tk8_val,
                      tk9_val,
                      tk10_val,
                      timecard_header_id,
                      is_deleted,
                      update_count,
                      updated_on,
                      updated_by
                    )
                    SELECT     DISTINCT
                            Tch_tk.tk1_val,
                            Tch_tk.tk2_val,
                            Tch_tk.tk3_val,
                            Tch_tk.tk4_val,
                            Tch_tk.tk5_val,
                            Tch_tk.tk6_val,
                            Tch_tk.tk7_val,
                            Tch_tk.tk8_val,
                            Tch_tk.tk9_val,
                            Tch_tk.tk10_val,
                            Zz.timecard_header_id_new,
                            0 AS Is_deleted,
                            0 AS Update_count,
                            GETDATE() AS Updated_on,
                            @P_User_Id AS Updated_by
                    FROM    Capspay.Tc_Timecard_Header_Tk tch_tk
                            INNER JOIN #tmp_copy_batch zz ON Tch_tk.Timecard_Header_Id = Zz.timecard_header_id
                    WHERE   Tch_tk.is_deleted = 0
                            AND @V_Is_Allow_Employee_Punches = 0;

            INSERT  INTO Capspay.Tc_Timecard_Day
                    ( timecard_header_id,
                      g_grid_index,/*Drop_idPremiumPay ,Drop_oldIdTracking_key ,*/
                      tk1_val,
                      tk2_val,
                      tk3_val,
                      tk4_val,
                      tk5_val,
                      tk6_val,
                      tk7_val,
                      tk8_val,
                      tk9_val,
                      tk10_val,
                      location_id,
                      project_location_id,
                      client_prod_job_num_id,
                      occupation_id,
                      schedule_occupation_id,
                      g_date,/*Drop_startofweek ,*/
                      g_day_of_week,
                      g_work_day_num,
                      work_status,/*Drop_Drop_Calc_Error ,Drop_occ_code ,Drop_occ_description ,*/
                      pay_rate,
                      hourly_pay_rate,
                      ot_premium_based_on,
                      hourly_ot_rate,
                      g_guarantee_hours,
                      g_is_waive_mp1,
                      g_is_waive_mp2,
                      g_is_apply_grace_period_1,
                      g_is_apply_grace_period_2,
                      g_is_apply_wrap_period,
                      g_is_work,
                      g_is_on_prod,
                      g_is_idle,
                      g_is_holiday,
                      g_is_travel,
                      g_work_zone,
                      travel_to_leave,
                      travel_to_arrive,
                      g_unpaid_travel_hours_to,
                      sag_makeup_ward_to_in,
                      sag_makeup_ward_to_out,
                      g_time_in,
                      g_is_ndb,
                      g_is_half_day,
                      g_time_ndb_in,
                      g_time_ndb_out,
                      g_time_m1_out,
                      g_time_m1_in,
                      g_is_walking_m1,
                      g_time_m2_out,
                      g_time_m2_in,
                      g_is_walking_m2,/*Drop_g_waive_150 ,Drop_g_waive_NP ,*/
                      g_time_set_dismissal,
                      g_time_out,
                      g_travel_hours,
                      g_unpaid_travel_hours_from,
                      sag_makeup_ward_from_in,
                      sag_makeup_ward_from_out,
                      travel_from_leave,
                      travel_from_arrive,
                      sag_wardrobe,
                      sag_stunt_adj,
                      sag_smoke_pay,
                      sag_wet_pay,
                      sag_nude_pay,
                      ot_rule_name,
                      mp_rule_name,
                      cd_rule_name,
                      rv_rule_name,
                      cod_rule_name,
                      rv_hours,
                      rv_hours_override,
                      np_rule_name,
                      g_is_wet,
                      g_is_smoke,
                      g_is_dust,
                      g_is_snow,
                      g_is_wig,
                      g_is_makeup,
                      g_is_additional_spot,
                      g_is_photodouble,
                      g_is_integration,
                      g_is_foreign_use,
                      g_bump,
                      g_allowance,
                      g_other_adjustment,
                      g_stunt_adjustment,
                      is_day_ended_in_gold,
                      g_pension_hours,
                      actual_unpaid_travel_hours,
                      g_is_calc_prod_fee,
                      unworked_paid_hrs,
                      is_wk_tot_include_travel,
                      venue_high_hours,
                      venue_high_maint,
                      venue_construct_hours,
                      venue_construct_maint,
                      venue_rigging_hours,
                      venue_rigging_maint,
                      venue_loading_100,
                      venue_loading_150,
                      venue_loading_200,
                      is_truck_loading_bump,
                      job_100,
                      job_150,
                      job_200,
                      g_punch_time_in,
                      g_punch_time_m1_out,
                      g_punch_time_m1_in,
                      g_punch_time_out,
                      is_venue_meal_paid,
                      venue_base_maint_100,
                      venue_base_maint_150,
                      venue_base_maint_200,
                      worked_1x_hours,
                      worked_all_hours,
                      paid_1x_hours,
                      paid_all_hours,/*Drop_total_work_hours ,Drop_total_paid_hours ,*/
                      is_hourcard_day,
                      is_deleted,
                      update_count,
                      updated_on,
                      updated_by,
                      temp_id,
                      sick_or_vacation,
                      sick_or_vacation_hrs,
                      ot_rule_id,
                      meal_penalty_id,
                      hg_consec_day_rule_id,
                      hg_change_of_day_rule_id,
                      hg_rest_violation_rule_id,
                      night_premium_id
                    )
                    SELECT  Zz.timecard_header_id_new,
                            Tcd.g_grid_index,
                          --tcd.idpremiumpay,
                          --tcd.oldidtracking_key,
                            Tcd.tk1_val,
                            Tcd.tk2_val,
                            Tcd.tk3_val,
                            Tcd.tk4_val,
                            Tcd.tk5_val,
                            Tcd.tk6_val,
                            Tcd.tk7_val,
                            Tcd.tk8_val,
                            Tcd.tk9_val,
                            Tcd.tk10_val,
                            Tcd.location_id,
                            Proj_loc_new.project_location_id,
                            CASE WHEN Tcd.client_prod_job_num_id = 0 THEN NULL
                                 ELSE Tcd.client_prod_job_num_id
                            END,
                            Occ_new.occupation_id,
                            Occ_new.schedule_occupation_id,
                            DATEADD(DAY, @V_Batches_Work_Start_Date_Diff,
                                    Tcd.g_date) AS G_date,
                          --DATEADD(DAY, @v_batches_work_start_date_diff, tcd.startofweek) AS startOfWeek,
                            Tcd.g_day_of_week,
                            Tcd.g_work_day_num,
                            Tcd.work_status,
                          --tcd.calc_error,--tcd.occ_code,
                          --tcd.occ_description,
                            case when con.contract_id = tch.Contract_Id then Tcd.pay_rate else 0 end,
                            case when con.contract_id = tch.Contract_Id then Tcd.hourly_pay_rate else 0 end,
                            Tcd.ot_premium_based_on,
                            case when con.contract_id = tch.Contract_Id then Tcd.hourly_ot_rate else 0 end,
                            case when con.contract_id = tch.Contract_Id then Tcd.g_guarantee_hours else 0 end,
                            Tcd.g_is_waive_mp1,
                            Tcd.g_is_waive_mp2,
                            Tcd.g_is_apply_grace_period_1,
                            Tcd.g_is_apply_grace_period_2,
                            Tcd.g_is_apply_wrap_period,
                            Tcd.g_is_work,
                            Tcd.g_is_on_prod,
                            Tcd.g_is_idle,
                            Tcd.g_is_holiday,
                            Tcd.g_is_travel,
                            Tcd.g_work_zone,
                            Tcd.travel_to_leave,
                            Tcd.travel_to_arrive,
                            Tcd.g_unpaid_travel_hours_to,
                            Tcd.sag_makeup_ward_to_in,
                            Tcd.sag_makeup_ward_to_out,
                            Tcd.g_time_in,
                            Tcd.g_is_ndb,
                            Tcd.g_is_half_day,
                            Tcd.g_time_ndb_in,
                            Tcd.g_time_ndb_out,
                            Tcd.g_time_m1_out,
                            Tcd.g_time_m1_in,
                            Tcd.g_is_walking_m1,
                            Tcd.g_time_m2_out,
                            Tcd.g_time_m2_in,
                            Tcd.g_is_walking_m2,
                          --tcd.g_waive_150,
                          --tcd.g_waive_np,
                            Tcd.g_time_set_dismissal,
                            Tcd.g_time_out,
                            Tcd.g_travel_hours,
                            Tcd.g_unpaid_travel_hours_from,
                            Tcd.sag_makeup_ward_from_in,
                            Tcd.sag_makeup_ward_from_out,
                            Tcd.travel_from_leave,
                            Tcd.travel_from_arrive,
                            Tcd.sag_wardrobe,
                            Tcd.sag_stunt_adj,
                            Tcd.sag_smoke_pay,
                            Tcd.sag_wet_pay,
                            Tcd.sag_nude_pay,
                            Tcd.ot_rule_name,
                            Tcd.mp_rule_name,
                            Tcd.cd_rule_name,
                            Tcd.rv_rule_name,
                            Tcd.cod_rule_name,
                            Tcd.rv_hours,
                            Tcd.rv_hours_override,
                            Tcd.np_rule_name,
                            Tcd.g_is_wet,
                            Tcd.g_is_smoke,
                            Tcd.g_is_dust,
                            Tcd.g_is_snow,
                            Tcd.g_is_wig,
                            Tcd.g_is_makeup,
                            Tcd.g_is_additional_spot,
                            Tcd.g_is_photodouble,
                            Tcd.g_is_integration,
                            Tcd.g_is_foreign_use,
                            Tcd.g_bump,
                            Tcd.g_allowance,
                            Tcd.g_other_adjustment,
                            Tcd.g_stunt_adjustment,
                            Tcd.is_day_ended_in_gold,
                            Tcd.g_pension_hours,
                            Tcd.actual_unpaid_travel_hours,
                            Tcd.g_is_calc_prod_fee,
                            Tcd.unworked_paid_hrs,
                            Tcd.is_wk_tot_include_travel,
                            Tcd.venue_high_hours,
                            Tcd.venue_high_maint,
                            Tcd.venue_construct_hours,
                            Tcd.venue_construct_maint,
                            Tcd.venue_rigging_hours,
                            Tcd.venue_rigging_maint,
                            Tcd.venue_loading_100,
                            Tcd.venue_loading_150,
                            Tcd.venue_loading_200,
                            Tcd.is_truck_loading_bump,
                            Tcd.job_100,
                            Tcd.job_150,
                            Tcd.job_200,
                            Tcd.g_punch_time_in,
                            Tcd.g_punch_time_m1_out,
                            Tcd.g_punch_time_m1_in,
                            Tcd.g_punch_time_out,
                            Tcd.is_venue_meal_paid,
                            Tcd.venue_base_maint_100,
                            Tcd.venue_base_maint_150,
                            Tcd.venue_base_maint_200,
                            Tcd.worked_1x_hours,
                            Tcd.worked_all_hours,
                            Tcd.paid_1x_hours,
                            Tcd.paid_all_hours,
                          --tcd.total_work_hours,
                          --tcd.total_paid_hours,
                            Tcd.is_hourcard_day,
                            0 AS Deleted,
                            0 AS Update_count,
                            GETDATE() AS Updated_on,
                            @P_User_Id AS Updated_by,
                            Tcd.timecard_day_id AS Idtemp,
                            Tcd.sick_or_vacation,
                            Tcd.sick_or_vacation_hrs,
                            Tcd.ot_rule_id,
                            Tcd.meal_penalty_id,
                            Tcd.hg_consec_day_rule_id,
                            Tcd.hg_change_of_day_rule_id,
                            Tcd.hg_rest_violation_rule_id,
                            Tcd.night_premium_id
                    FROM    Capspay.Tc_Timecard_Day tcd
                            INNER JOIN Capspay.Tc_Timecard_Header tch ON Tch.timecard_header_id = Tcd.timecard_header_id
                                                              AND Tch.is_deleted = 0
                            INNER JOIN #tmp_copy_batch zz ON Tcd.timecard_header_id = Zz.timecard_header_id
                            LEFT OUTER JOIN #tmp_client_project_contract con on zz.contract_id = con.contract_id
                            INNER JOIN Capspay.Em_Occupation occ ON Occ.occupation_id = ISNULL(Tcd.occupation_id,
                                                              Tch.occupation_id)
                            LEFT OUTER JOIN Capspay.Em_Occupation occ_new ON Zz.project_employee_id_new = Occ_new.project_employee_id
                                                              AND Occ_new.is_deleted = 0
                                                              AND ( ( @V_Copy_To_Diff_Project = 1
                                                              AND Occ.schedule_occupation_id = Occ_new.schedule_occupation_id
                                                              )
                                                              OR ( @V_Copy_To_Diff_Project = 0
                                                              AND Occ.occupation_id = Occ_new.occupation_id
                                                              )
                                                              )
                            LEFT OUTER JOIN Capspay.Cl_Project_Location proj_loc ON Proj_loc.project_id = Zz.project_id
                                                              AND Tcd.project_location_id = Proj_loc.project_location_id
                                                              AND Proj_loc.is_deleted = 0
                            LEFT OUTER JOIN Capspay.Cl_Project_Location proj_loc_new ON Proj_loc_new.project_id = Zz.project_id_new
                                                              AND Proj_loc.location_id = Proj_loc_new.location_id
                                                              AND Proj_loc.zip = Proj_loc_new.zip
                                                              AND Proj_loc_new.is_deleted = 0
                            LEFT OUTER JOIN Capspay.Tc_Timecard_Day tcd_new ON Tcd_new.timecard_header_id = Zz.timecard_header_id_new
                                                              AND Tcd_new.g_grid_index = Tcd.g_grid_index
                                                              AND Tcd_new.is_deleted = 0
                    WHERE   Tcd.is_deleted = 0
                            AND @V_Is_Allow_Employee_Punches = 0
                            AND Tcd_new.timecard_day_id IS NULL
                    ORDER BY Zz.timecard_header_id,
                            Tcd.g_date;

          -- Insert project-employee expenses when copying into the same project
            INSERT  INTO Capspay.Tc_Expense
                    ( expense_definition_id,
                      timecard_header_id,
                      tk1_val,
                      tk2_val,
                      tk3_val,
                      tk4_val,
                      tk5_val,
                      tk6_val,
                      tk7_val,
                      tk8_val,
                      tk9_val,
                      tk10_val,
                      expense_date,
                      expense_rate,
                      location_id,
                      expense_quantity,
                      expense_amount,
                      is_deleted,
                      update_count,
                      updated_on,
                      updated_by,
                      project_location_id
                    )
                    SELECT  Proj_emp_exp_new.expense_definition_id,
                            Zz.timecard_header_id_new AS Idtimecard_header,
                            Proj_emp_exp_new.tk1_val,
                            Proj_emp_exp_new.tk2_val,
                            Proj_emp_exp_new.tk3_val,
                            Proj_emp_exp_new.tk4_val,
                            Proj_emp_exp_new.tk5_val,
                            Proj_emp_exp_new.tk6_val,
                            Proj_emp_exp_new.tk7_val,
                            Proj_emp_exp_new.tk8_val,
                            Proj_emp_exp_new.tk9_val,
                            Proj_emp_exp_new.tk10_val,
                            Tch.start_of_week AS Expense_date,
                            Proj_emp_exp_new.expense_rate,
                            Tch.location_id AS Idlocation,
                            Proj_emp_exp_new.expense_quantity,
                            Proj_emp_exp_new.expense_taxable AS Expense_amount,
                            0 AS Deleted,
                            0 AS Update_count,
                            GETDATE() AS Updated_on,
                            @P_User_Id AS Updated_by,
                            Tch.project_location_id AS Project_location_id
                    FROM    Capspay.Em_Project_Employee_Expense proj_emp_exp_new
                            INNER JOIN Capspay.Tc_Timecard_Header tch ON Tch.timecard_header_id = Tch.timecard_header_id
                                                              AND Tch.project_employee_id = Proj_emp_exp_new.project_employee_id
                                                              AND Tch.is_deleted = 0
                            INNER JOIN #tmp_copy_batch zz ON Tch.timecard_header_id = Zz.timecard_header_id_new
                    WHERE   Proj_emp_exp_new.is_deleted = 0
                            AND @V_Is_Allow_Employee_Punches = 0
                            AND @V_Copy_To_Diff_Project = 0;

          -- Copy timecard expenses when copying to a different project
            INSERT  INTO Capspay.Tc_Expense
                    ( expense_definition_id,
                      timecard_header_id,
                      tk1_val,
                      tk2_val,
                      tk3_val,
                      tk4_val,
                      tk5_val,
                      tk6_val,
                      tk7_val,
                      tk8_val,
                      tk9_val,
                      tk10_val,
                      expense_date,
                      expense_rate,
                      location_id,
                      expense_quantity,
                      expense_amount,
                      is_deleted,
                      update_count,
                      updated_on,
                      updated_by,
                      project_location_id
                    )
                    SELECT  Tce.expense_definition_id,
                            Zz.timecard_header_id_new AS Idtimecard_header,
                            Tce.tk1_val,
                            Tce.tk2_val,
                            Tce.tk3_val,
                            Tce.tk4_val,
                            Tce.tk5_val,
                            Tce.tk6_val,
                            Tce.tk7_val,
                            Tce.tk8_val,
                            Tce.tk9_val,
                            Tce.tk10_val,
                            Tce.expense_date,
                            Tce.expense_rate,
                            Tce.location_id,
                            Tce.expense_quantity,
                            Tce.expense_amount,
                            0 AS Deleted,
                            0 AS Update_count,
                            GETDATE() AS Updated_on,
                            @P_User_Id AS Updated_by,
                            Tce.project_location_id AS Project_location_id
                    FROM    Capspay.Tc_Expense tce
                            INNER JOIN #tmp_copy_batch zz ON Zz.timecard_header_id = Tce.timecard_header_id
                    WHERE   Tce.is_deleted = 0
                            AND @V_Is_Allow_Employee_Punches = 0
                            AND @V_Copy_To_Diff_Project = 1;

          -- pay-card-gross just for hour-cards
            INSERT  INTO Capspay.Tc_Timecard_Gross
                    ( timecard_header_id,
                      timecard_day_id,
                      tk1_val,
                      tk2_val,
                      tk3_val,
                      tk4_val,
                      tk5_val,
                      tk6_val,
                      tk7_val,
                      tk8_val,
                      tk9_val,
                      tk10_val,
                      pay_type_code,
                      pay_type,
                      g_mp1units,
                      g_mp2units,
                      g_is_force,
                      g_calc_pay_rate,
                      g_mult,
                      g_hours,
                      g_gross,
                      is_actual_work,
                      is_pensionable,
                      is_compable,
                      is_billable,
                      is_holidayable,
                      is_vacationable,
                      is_taxable,
                      g_pension_hours,
                      is_from_calc,
                      schedule_occupation_id,
                      tc_fringe_payout_id,
                      tc_timecard_day_hnw_payout_id,
                      is_deleted,
                      update_count,
                      updated_on,
                      updated_by,
                      temp_id,
                      hourly_scale_rate,
                      benefit_hourly_scale_rate,
                      pay_type_id,
                      scale,
                      job_gl,
                      proj_gl,
                      work_div,
                      work_dept,
                      is_hide_rate,
                      is_override_sick_time_hours,
                      sick_time_hours,
                      is_override_pay_amount,
                      work_state,
                      actual_work_hours,
                      sort_order,
                      is_multiple,
                      is_usage,
                      exp_mask,
                      exp_mask_corp,
                      is_commissionable,
                      is_expense,
                      is_feesable,
                      is_misc,
                      is_other_pay,
                      is_supplemental_pay,
                      rev_mask,
                      rev_mask_corp,
                      client_prod_job_num_id,
                      voucher_number,
                      work_zone,
                      work_status,
                      work_day_num,
                      is_on_prod,
                      work_start_date,
                      work_end_date,
                      pay_rate,
                      hourly_pay_rate,
                      hourly_ot_rate,
                      geocode,
                      project_employee_id,
                      contract_id,
                      union_local_id,
                      union_id,
                      project_location_id,
                      expense_location,
                      occupation_id,
                      location_id
                    )
                    SELECT  Zz.timecard_header_id_new AS Idtimecard_header,
                            Tcdnew.timecard_day_id AS Idtimecard_day,
                            Tcg.tk1_val,
                            Tcg.tk2_val,
                            Tcg.tk3_val,
                            Tcg.tk4_val,
                            Tcg.tk5_val,
                            Tcg.tk6_val,
                            Tcg.tk7_val,
                            Tcg.tk8_val,
                            Tcg.tk9_val,
                            Tcg.tk10_val,
                            Tcg.pay_type_code,
                            Tcg.pay_type,
                            Tcg.g_mp1units,
                            Tcg.g_mp2units,
                            g_is_force,
                            g_calc_pay_rate,
                            g_mult,
                            g_hours,
                            ROUND(g_gross, 2) AS g_gross,
                            is_actual_work,
                            is_pensionable,
                            is_compable,
                            is_billable,
                            is_holidayable,
                            is_vacationable,
                            is_taxable,
                            Tcg.g_pension_hours,
                            is_from_calc,
                            Tcg.schedule_occupation_id,
                            tc_fringe_payout_id,
                            tc_timecard_day_hnw_payout_id,
                            Tcg.is_deleted,
                            0 AS Update_count,
                            GETDATE() AS Updated_on,
                            @P_User_Id AS Updated_by,
                            Tcg.temp_id,
                            hourly_scale_rate,
                            benefit_hourly_scale_rate,
                            pay_type_id,
                            scale,
                            job_gl,
                            proj_gl,
                            work_div,
                            work_dept,
                            is_hide_rate,
                            is_override_sick_time_hours,
                            sick_time_hours,
                            is_override_pay_amount,
                            work_state,
                            actual_work_hours,
                            sort_order,
                            is_multiple,
                            is_usage,
                            exp_mask,
                            exp_mask_corp,
                            is_commissionable,
                            is_expense,
                            is_feesable,
                            is_misc,
                            is_other_pay,
                            is_supplemental_pay,
                            rev_mask,
                            rev_mask_corp,
                            CASE WHEN Tcg.client_prod_job_num_id = 0 THEN NULL
                                 ELSE Tcg.client_prod_job_num_id
                            END,
                            Tcg.voucher_number,
                            Tcg.work_zone,
                            Tcg.work_status,
                            Tcg.work_day_num,
                            Tcg.is_on_prod,
                            DATEADD(DAY, @V_Batches_Work_Start_Date_Diff,
                                    Tcg.work_start_date),
                            DATEADD(DAY, @V_Batches_Work_Start_Date_Diff,
                                    Tcg.work_end_date),
                            Tcg.pay_rate,
                            Tcg.hourly_pay_rate,
                            Tcg.hourly_ot_rate,
                            Tcg.geocode,
                            Zz.project_employee_id_new,
                            Tcg.contract_id,
                            Tcg.union_local_id,
                            Tcg.union_id,
                            Proj_loc_new.Project_Location_Id,
                            Tcg.expense_location,
                            Tcg.occupation_id,
                            Tcg.location_id
                    FROM    Capspay.Tc_Timecard_Header Tchnew
                            INNER JOIN #tmp_copy_batch Zz ON Tchnew.timecard_header_id = Zz.timecard_header_id_new
                                                             AND ISNULL(Tchnew.timecard_type_id, 0) = 5
                                                             AND Tchnew.Contract_Id = zz.contract_id
                            INNER JOIN Capspay.Tc_Timecard_Day Tcdnew ON Tcdnew.timecard_header_id = Zz.timecard_header_id_new
                            INNER JOIN Capspay.Tc_Timecard_Gross Tcg ON Tcg.timecard_header_id = Zz.timecard_header_id
                                                              AND Tcg.timecard_day_id = Tcdnew.temp_id
                            INNER JOIN Capspay.Em_Occupation Occ ON Occ.occupation_id = tcg.occupation_id
                            INNER JOIN Capspay.Em_Occupation Occ_new ON Occ_new.project_employee_id = Zz.project_employee_id_new
                                                              AND Occ_new.is_deleted = 0
                                                              AND ( ( @V_Copy_To_Diff_Project = 1
                                                              AND Occ.schedule_occupation_id = Occ_new.schedule_occupation_id
                                                              )
                                                              OR ( @V_Copy_To_Diff_Project = 0
                                                              AND Occ.occupation_id = Occ_new.occupation_id
                                                              )
                                                              )
                            LEFT OUTER JOIN Capspay.Cl_Project_Location Proj_loc ON Proj_loc.project_id = Zz.project_id
                                                              AND tcg.project_location_id = Proj_loc.project_location_id
                                                              AND Proj_loc.is_deleted = 0
                            LEFT OUTER JOIN Capspay.Cl_Project_Location Proj_loc_new ON Proj_loc_new.project_id = Zz.project_id_new
                                                              AND Proj_loc.location_id = Proj_loc_new.location_id
                                                              AND Proj_loc.zip = Proj_loc_new.zip
                                                              AND Proj_loc_new.is_deleted = 0
                    WHERE   Tcg.is_deleted = 0
                            AND @V_Is_Allow_Employee_Punches = 0
                    ORDER BY Zz.timecard_header_id,
                            Tcg.work_start_date,
                            Tcg.pay_type;

          --Clean up            
            UPDATE  Capspay.Tc_Timecard_Header
            SET     temp_id = NULL
            FROM    Capspay.Tc_Timecard_Header tch
                    INNER JOIN #tmp_copy_batch zz ON Tch.timecard_header_id = Zz.timecard_header_id_new

            UPDATE  Capspay.Tc_Timecard_Header
            SET     temp_id = NULL
            FROM    Capspay.Tc_Timecard_Header tch
                    INNER JOIN #tmp_copy_batch zz ON Tch.temp_id = Zz.timecard_header_id

            UPDATE  Capspay.Tc_Timecard_Day
            SET     temp_id = NULL
            FROM    Capspay.Tc_Timecard_Day tch
                    INNER JOIN #tmp_copy_batch zz ON Tch.timecard_header_id = Zz.timecard_header_id_new


            IF OBJECT_ID('tempdb..#tmp_copy_batch') IS NOT NULL
                DROP TABLE #tmp_copy_batch;

            COMMIT TRANSACTION;
        END TRY

        BEGIN CATCH
            ROLLBACK TRANSACTION;

            THROW;
        END CATCH;
    END;

GO
