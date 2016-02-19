DROP PROCEDURE [CapsPay].[usp_copy_batch]

Go

CREATE PROCEDURE [CapsPay].[usp_copy_batch] @P_Old_Batch_Id BIGINT,
                                            @P_New_Batch_Id BIGINT,
                                            @P_User_Id      INT
AS
  BEGIN
      SET Nocount ON;

      DECLARE @V_Batches_Work_Start_Date_Diff INT
      DECLARE @V_Batch_Status VARCHAR(15)
      DECLARE @V_Project_Id INT
      DECLARE @V_New_Project_Id INT
      DECLARE @V_Client_Id INT
      DECLARE @V_New_Client_Id INT
      DECLARE @V_Copy_To_Diff_Project BIT
      DECLARE @V_Copy_To_Diff_Client BIT
      DECLARE @V_Is_Allow_Employee_Punches BIT

      BEGIN Try
          IF @P_New_Batch_Id IS NULL
              OR @P_Old_Batch_Id IS NULL
              OR @P_New_Batch_Id = @P_Old_Batch_Id
            RETURN;

          BEGIN TRANSACTION

          SET @V_Batches_Work_Start_Date_Diff = (SELECT     DATEDIFF(Day, Pb_old.Work_start_date, Pb_new.Work_start_date)
                                                 FROM       Capspay.Pa_batch pb_old
                                                 INNER JOIN Capspay.Pa_batch pb_new ON Pb_old.Batch_id = @P_Old_Batch_Id
                                                                                       AND Pb_new.Batch_id = @P_New_Batch_Id
                                                 WHERE      Pb_old.Is_deleted = 0
                                                            AND Pb_new.Is_deleted = 0)

          SELECT     --DISTINCT
                     @V_Project_Id = Pb_old.Project_id,
                     @V_New_Project_Id = Pb_new.Project_id,
                     @V_Client_Id = Proj.Client_id,
                     @V_New_Client_Id = Proj_new.Client_id,
                     @V_Copy_To_Diff_Project = iif(Pb_old.Project_id != Pb_new.Project_id, 1, 0),
                     @V_Copy_To_Diff_Client = iif(Proj.Client_id != Proj_new.Client_id, 1, 0),
                     @V_Batch_Status = Pb_new.Batch_status
          FROM       Capspay.Pa_batch pb_old
          INNER JOIN Capspay.Pa_batch pb_new ON Pb_old.Batch_id = @P_Old_Batch_Id
                                                AND Pb_new.Batch_id = @P_New_Batch_Id
          INNER JOIN Capspay.Cl_project proj ON Proj.Project_id = Pb_old.Project_id
          INNER JOIN Capspay.Cl_project proj_new ON Proj_new.Project_id = Pb_new.Project_id
          WHERE      Pb_old.Is_deleted = 0
                     AND Pb_new.Is_deleted = 0
          ORDER      BY
            Pb_old.Project_id

          Offset 0 Rows
          FETCH Next 1 Rows Only
          IF @V_Batch_Status IS NULL
              OR @V_Batch_Status != 'Open'
            RETURN;

          SET @V_Is_Allow_Employee_Punches = (SELECT     DISTINCT
                                                         Cl.Is_allow_employee_punches
                                              FROM       Capspay.Pa_batch pb
                                              INNER JOIN Capspay.Cl_project proj ON Pb.Project_id = Proj.Project_id
                                                                                    AND Proj.Is_deleted = 0
                                              INNER JOIN Capspay.Cl_client cl ON Cl.Client_id = Proj.Client_id
                                                                                 AND Cl.Is_deleted = 0
                                              WHERE      Pb.Batch_id = @P_Old_Batch_Id
                                                         AND Pb.Is_deleted = 0)

          IF @V_Is_Allow_Employee_Punches = 1
            SET @V_Batches_Work_Start_Date_Diff = 0

          IF OBJECT_ID('tempdb..#tmp_copy_batch') IS NOT NULL
            DROP TABLE #tmp_copy_batch

          CREATE TABLE #tmp_copy_batch
            (
               Timecard_header_id      BIGINT,
               Timecard_header_id_new  BIGINT,
               Employee_id             BIGINT,
               Employee_id_new         BIGINT,
               Project_employee_id     BIGINT,
               Project_employee_id_new BIGINT,
               Project_id              BIGINT,
               Project_id_new          BIGINT,
               Client_id               BIGINT,
               Client_id_new           BIGINT
            )

          CREATE INDEX #tmp_copy_batch
            ON #tmp_copy_batch(Timecard_header_id)

          CREATE INDEX #tmp_copy_batch1
            ON #tmp_copy_batch(Timecard_header_id_new)

          CREATE INDEX #tmp_copy_batch2
            ON #tmp_copy_batch(Project_employee_id)

          --    
          INSERT INTO #tmp_copy_batch
                      (Timecard_header_id,
                       Employee_id,
                       Project_employee_id,
                       Timecard_header_id_new,
                       Employee_id_new,
                       Project_employee_id_new,
                       Project_id,
                       Project_id_new,
                       Client_id,
                       Client_id_new)
          SELECT     Timecard_header_id,
                     Employee_id,
                     Tch.Project_employee_id,
                     NULL,
                     NULL,
                     NULL,
                     @V_Project_Id,
                     @V_New_Project_Id,
                     @V_Client_Id,
                     @V_New_Client_Id
          FROM       Capspay.Tc_timecard_header tch
          INNER JOIN Capspay.Em_project_employee proj_emp ON Tch.Project_employee_id = Proj_emp.Project_employee_id
          WHERE      Tch.Batch_id = @P_Old_Batch_Id
                     AND Tch.Is_deleted = 0

          -- When different project, copy project-locations that don't already exist
          --locations on timecard-header
          INSERT INTO Capspay.Cl_project_location
                      (Location_id,
                       Project_id,
                       Addr_line_1,
                       City,
                       State,
                       Zip,
                       Country,
                       Geocode,
                       Municipality_code,
                       School_district_code,
                       Transit_district_code,
                       Is_deleted,
                       Update_count,
                       Updated_on,
                       Updated_by)
          SELECT          DISTINCT
                          Proj_loc.Location_id,
                          Zz.Project_id_new,
                          Proj_loc.Addr_line_1,
                          Proj_loc.City,
                          Proj_loc.[state],
                          Proj_loc.Zip,
                          Proj_loc.Country,
                          Proj_loc.Geocode,
                          Proj_loc.Municipality_code,
                          Proj_loc.School_district_code,
                          Proj_loc.Transit_district_code,
                          0 AS Deleted,
                          0 AS Update_count,
                          GETDATE() AS Updated_on,
                          @P_User_Id AS Updated_by
          FROM            #tmp_copy_batch zz
          INNER JOIN      Capspay.Tc_timecard_header tch ON Tch.Timecard_header_id = Zz.Timecard_header_id
                                                            AND Tch.Is_deleted = 0
          INNER JOIN      Capspay.Cl_project_location proj_loc ON Proj_loc.Project_id = Zz.Project_id
                                                                  AND Proj_loc.Project_location_id = Tch.Project_location_id
                                                                  AND Proj_loc.Is_deleted = 0
          LEFT OUTER JOIN Capspay.Cl_project_location proj_loc_new ON Proj_loc_new.Project_id = Zz.Project_id_new
                                                                      AND Proj_loc.Location_id = Proj_loc_new.Location_id
                                                                      AND Proj_loc.Zip = Proj_loc_new.Zip
                                                                      AND Proj_loc_new.Is_deleted = 0
          WHERE           @V_Copy_To_Diff_Project = 1
                          AND Proj_loc_new.Project_location_id IS NULL

          --locations on timecard-day
          INSERT INTO Capspay.Cl_project_location
                      (Location_id,
                       Project_id,
                       Addr_line_1,
                       City,
                       State,
                       Zip,
                       Country,
                       Geocode,
                       Municipality_code,
                       School_district_code,
                       Transit_district_code,
                       Is_deleted,
                       Update_count,
                       Updated_on,
                       Updated_by)
          SELECT          DISTINCT
                          Proj_loc.Location_id,
                          Zz.Project_id_new,
                          Proj_loc.Addr_line_1,
                          Proj_loc.City,
                          Proj_loc.[state],
                          Proj_loc.Zip,
                          Proj_loc.Country,
                          Proj_loc.Geocode,
                          Proj_loc.Municipality_code,
                          Proj_loc.School_district_code,
                          Proj_loc.Transit_district_code,
                          0 AS Deleted,
                          0 AS Update_count,
                          GETDATE() AS Updated_on,
                          @P_User_Id AS Updated_by
          FROM            #tmp_copy_batch zz
          INNER JOIN      Capspay.Tc_timecard_day tch ON Tch.Timecard_header_id = Zz.Timecard_header_id
                                                         AND Tch.Is_deleted = 0
          INNER JOIN      Capspay.Cl_project_location proj_loc ON Proj_loc.Project_id = Zz.Project_id
                                                                  AND Proj_loc.Project_location_id = Tch.Project_location_id
                                                                  AND Proj_loc.Is_deleted = 0
          LEFT OUTER JOIN Capspay.Cl_project_location proj_loc_new ON Proj_loc_new.Project_id = Zz.Project_id_new
                                                                      AND Proj_loc.Location_id = Proj_loc_new.Location_id
                                                                      AND Proj_loc.Zip = Proj_loc_new.Zip
                                                                      AND Proj_loc_new.Is_deleted = 0
          WHERE           @V_Copy_To_Diff_Project = 1
                          AND Proj_loc_new.Project_location_id IS NULL

          -- When different project, create project-contracts for any that don't already exist at client or project
          INSERT INTO Capspay.Cl_project_contract
                      (Project_id,
                       Contract_id,
                       Is_deleted,
                       Update_count,
                       Updated_on,
                       Updated_by)
          SELECT          DISTINCT
                          Zz.Project_id_new,
                          Tch.Contract_id,
                          0 AS Deleted,
                          0 AS Update_count,
                          GETDATE() AS Updated_on,
                          @P_User_Id AS Updated_by
          FROM            #tmp_copy_batch zz
          INNER JOIN      Capspay.Tc_timecard_header tch ON Zz.Timecard_header_id = Tch.Timecard_header_id
                                                            AND Tch.Is_deleted = 0
          LEFT OUTER JOIN Capspay.Cl_client_contract cl_cont_new ON Cl_cont_new.Client_id = Zz.Client_id_new
                                                                    AND Cl_cont_new.Contract_id = Tch.Contract_id
                                                                    AND Cl_cont_new.Is_deleted = 0
          LEFT OUTER JOIN Capspay.Cl_project_contract proj_cont_new ON Proj_cont_new.Project_id = Zz.Project_id_new
                                                                       AND Proj_cont_new.Contract_id = Tch.Contract_id
                                                                       AND Proj_cont_new.Is_deleted = 0
          WHERE           @V_Copy_To_Diff_Project = 1
                          AND Cl_cont_new.Client_contract_id IS NULL
                          AND Proj_cont_new.Project_contract_id IS NULL

          -- When same client, use the same client-employees - set new ids = old ids
          UPDATE #tmp_copy_batch
          SET    Employee_id_new = Employee_id
          WHERE  @V_Copy_To_Diff_Client = 0

          -- When same project, use the same project-employees - set new ids = old ids
          UPDATE #tmp_copy_batch
          SET    Project_employee_id_new = Project_employee_id
          WHERE  @V_Copy_To_Diff_Project = 0

          -- When different client, try to match to existing client-employees by SSN and last name
          UPDATE #tmp_copy_batch
          SET    Employee_id_new = Cl_emp_new.Employee_id
          FROM   #tmp_copy_batch zz
                 INNER JOIN Capspay.Em_employee cl_emp ON Zz.Employee_id = Cl_emp.Employee_id
                 LEFT OUTER JOIN Capspay.Em_employee cl_emp_new ON Cl_emp_new.Client_id = Zz.Client_id_new
                                                                   AND Cl_emp_new.Ssn = Cl_emp.Ssn
                                                                   AND Cl_emp_new.Am_employee_num = Cl_emp.Am_employee_num
                                                                   AND Cl_emp_new.Last_name = Cl_emp.Last_name
                                                                   AND Cl_emp_new.Is_deleted = 0
          WHERE  @V_Copy_To_Diff_Client = 1
                 AND Cl_emp_new.Employee_id IS NOT NULL

          --When different client, insert new client-employees by SSN and last name
          INSERT INTO Capspay.Em_employee
                      (Client_id,
                       Last_name,
                       First_name,
                       Ssn,
                       Wcomp_type_code,
                       Am_employee_num,
                       Email,
                       Suta_state,
                       Is_corp_ind,
                       Is_deleted,
                       Update_count,
                       Updated_on,
                       Updated_by,
                       Eor_employee_id)
          SELECT     Zz.Client_id_new,
                     Last_name,
                     First_name,
                     Ssn,
                     Wcomp_type_code,
                     Am_employee_num,
                     Email,
                     Suta_state,
                     Is_corp_ind,
                     Cl_emp.Is_deleted,
                     0 AS Update_count,
                     GETDATE() AS Updated_on,
                     @P_User_Id AS Updated_by,
                     Cl_emp.Eor_employee_id
          FROM       #tmp_copy_batch zz
          INNER JOIN Capspay.Em_employee cl_emp ON Zz.Employee_id = Cl_emp.Employee_id
          WHERE      @V_Copy_To_Diff_Client = 1
                     AND Zz.Employee_id_new IS NULL

          --Now match the new client-employees by SSN and last name
          UPDATE #tmp_copy_batch
          SET    Employee_id_new = Cl_emp_new.Employee_id
          FROM   #tmp_copy_batch zz
                 INNER JOIN Capspay.Em_employee cl_emp ON Cl_emp.Employee_id = Zz.Employee_id
                 INNER JOIN Capspay.Em_employee cl_emp_new ON Cl_emp_new.Client_id = Zz.Client_id_new
                                                              AND Cl_emp_new.Ssn = Cl_emp.Ssn
                                                              AND Cl_emp_new.Am_employee_num = Cl_emp.Am_employee_num
                                                              AND Cl_emp_new.Last_name = Cl_emp.Last_name
                                                              AND Cl_emp_new.Is_deleted = 0
          WHERE  @V_Copy_To_Diff_Client = 1
                 AND Zz.Employee_id_new IS NULL

          -- When different project, try to match to existing project-employees by contract, union, and schedule
          UPDATE #tmp_copy_batch
          SET    Project_employee_id_new = Proj_emp_new.Project_Employee_Id
          FROM   #tmp_copy_batch zz
                 INNER JOIN Capspay.Em_project_employee proj_emp ON Zz.Project_employee_id = Proj_emp.Project_employee_id
                 LEFT OUTER JOIN Capspay.Em_project_employee proj_emp_new ON Proj_emp_new.Employee_id = Zz.Employee_id_new
                                                                             AND Proj_emp_new.Project_id = Zz.Project_id_new
                                                                             AND Proj_emp_new.Contract_Id = Proj_emp.Contract_id
                                                                             AND Proj_emp_new.Union_contract_id = Proj_emp.Contract_id
                                                                             AND Proj_emp_new.Schedule_id = Proj_emp.Schedule_id
                                                                             AND Proj_emp_new.Is_deleted = 0
          WHERE  @V_Copy_To_Diff_Project = 1
                 AND Zz.Employee_id_new IS NOT NULL
                 AND Zz.Project_employee_id_new IS NULL
                 AND Proj_emp_new.Project_employee_id IS NOT NULL

          -- When different project, insert new project-employees where they don't already exist
          INSERT INTO Capspay.Em_project_employee
                      (Project_id,
                       Employee_id,
                       Contract_id,
                       Union_contract_id,
                       Schedule_id,
                       Hire_location_id,
                       Wcomp_type_code,
                       Is_on_producer_week,
                       Is_overtime_exempt,
                       Is_restrict_to_8_per_day,
                       Is_allow_pay_below_scale,
                       Accrual_paid_unworked_hol,
                       Card_number,
                       Is_active,
                       Is_pay_expense_sep_check,
                       Is_deleted,
                       Update_count,
                       Updated_on,
                       Updated_by,
                       Department_id)
          SELECT          DISTINCT
                          Zz.Project_id_new,
                          Zz.Employee_id_new,
                          Proj_emp.Contract_id,
                          Proj_emp.Union_contract_id,
                          Proj_emp.Schedule_id,
                          Proj_emp.Hire_location_id,
                          Proj_emp.Wcomp_type_code,
                          Proj_emp.Is_on_producer_week,
                          Proj_emp.Is_overtime_exempt,
                          Proj_emp.Is_restrict_to_8_per_day,
                          Proj_emp.Is_allow_pay_below_scale,
                          Proj_emp.Accrual_paid_unworked_hol,
                          Proj_emp.Card_number,
                          Proj_emp.Is_active,
                          Proj_emp.Is_pay_expense_sep_check,
                          0 AS Deleted,
                          0 AS Update_count,
                          GETDATE() AS Updated_on,
                          @P_User_Id AS Updated_by,
					 Proj_emp.Department_id
          FROM            #tmp_copy_batch zz
          INNER JOIN      Capspay.Em_project_employee proj_emp ON Zz.Project_employee_id = Proj_emp.Project_employee_id
          LEFT OUTER JOIN Capspay.Em_project_employee proj_emp_new ON Proj_emp_new.Project_id = Zz.Project_id_new
                                                                      AND Proj_emp_new.Employee_id = Zz.Employee_id_new
                                                                      AND Proj_emp.Schedule_id = Proj_emp_new.Schedule_id
                                                                      AND Proj_emp_new.Is_deleted = 0
          WHERE           @V_Copy_To_Diff_Project = 1
                          AND Zz.Employee_id_new IS NOT NULL
                          AND Zz.Project_employee_id_new IS NULL
                          AND Proj_emp_new.Project_employee_id IS NULL

          -- When different project, match any new project-employees by contract, union, and schedule
          UPDATE #tmp_copy_batch
          SET    Project_employee_id_new = Proj_emp_new.Project_employee_id
          FROM   #tmp_copy_batch zz
                 INNER JOIN Capspay.Em_project_employee proj_emp ON Zz.Project_employee_id = Proj_emp.Project_employee_id
                 INNER JOIN Capspay.Em_project_employee proj_emp_new ON Proj_emp_new.Employee_Id = Zz.Employee_id_new
                                                                        AND Proj_emp_new.Project_id = Zz.Project_id_new
                                                                        AND Proj_emp_new.Contract_id = Proj_emp.Contract_id
                                                                        AND Proj_emp_new.Union_contract_id = Proj_emp.Union_contract_id
                                                                        AND Proj_emp_new.Schedule_id = Proj_emp.Schedule_id
                                                                        AND Proj_emp_new.Is_deleted = 0
          WHERE  @V_Copy_To_Diff_Project = 1
                 AND Zz.Employee_id_new IS NOT NULL
                 AND Zz.Project_employee_id_new IS NULL

          -- When different project, copy project-employee occupations that don't already exist.
          INSERT INTO Capspay.Em_occupation
                      (Project_employee_id,
                       Schedule_occupation_id,
                       Effective_date,
                       Pay_rate,
                       Distant_pay_rate,
                       Rate_units,
                       Hourly_pay_rate,
                       Distant_hourly_pay_rate,
                       Is_pay_premium_ot,
                       Ot_premium_based_on,
                       Distant_ot_premium_based_on,
                       Hourly_ot_rate,
                       Distant_hourly_ot_rate,
                       Min_call_hrs,
                       Guarantee_hours,
                       Distant_guarantee_hours,
                       Guarantee_days,
                       Distant_guarantee_days,
                       Prod_fee,
                       Distant_prod_fee,
                       Prod_fee_cap,
                       Distant_prod_fee_cap,
                       Prod_fee_units,
                       Tk1_default,
                       Tk2_default,
                       Tk3_default,
                       Tk4_default,
                       Tk5_default,
                       Tk6_default,
                       Tk7_default,
                       Tk8_default,
                       Tk9_default,
                       Tk10_default,
                       Distant_tk1_default,
                       Distant_tk2_default,
                       Distant_tk3_default,
                       Distant_tk4_default,
                       Distant_tk5_default,
                       Distant_tk6_default,
                       Distant_tk7_default,
                       Distant_tk8_default,
                       Distant_tk9_default,
                       Distant_tk10_default,
                       Is_deleted,
                       Update_count,
                       Updated_on,
                       Updated_by)
          SELECT          DISTINCT
                          Zz.Project_employee_id_new,
                          Occ.Schedule_occupation_id,
                          Occ.Effective_date,
                          Occ.Pay_rate,
                          Occ.Distant_pay_rate,
                          Occ.Rate_units,
                          Occ.Hourly_pay_rate,
                          Occ.Distant_hourly_pay_rate,
                          Occ.Is_Pay_premium_ot,
                          Occ.Ot_premium_based_on,
                          Occ.Distant_ot_premium_based_on,
                          Occ.Hourly_ot_rate,
                          Occ.Distant_hourly_ot_rate,
                          Occ.Min_call_hrs,
                          Occ.Guarantee_hours,
                          Occ.Distant_guarantee_hours,
                          Occ.Guarantee_days,
                          Occ.Distant_guarantee_days,
                          Occ.Prod_fee,
                          Occ.Distant_prod_fee,
                          Occ.Prod_fee_cap,
                          Occ.Distant_prod_fee_cap,
                          Occ.Prod_fee_units,
                          Occ.Tk1_default,
                          Occ.Tk2_default,
                          Occ.Tk3_default,
                          Occ.Tk4_default,
                          Occ.Tk5_default,
                          Occ.Tk6_default,
                          Occ.Tk7_default,
                          Occ.Tk8_default,
                          Occ.Tk9_default,
                          Occ.Tk10_default,
                          Occ.Distant_tk1_default,
                          Occ.Distant_tk2_default,
                          Occ.Distant_tk3_default,
                          Occ.Distant_tk4_default,
                          Occ.Distant_tk5_default,
                          Occ.Distant_tk6_default,
                          Occ.Distant_tk7_default,
                          Occ.Distant_tk8_default,
                          Occ.Distant_tk9_default,
                          Occ.Distant_tk10_default,
                          Occ.Is_Deleted,
                          0 AS Update_count,
                          GETDATE() AS Updated_on,
                          @P_User_Id AS Updated_by
          FROM            #tmp_copy_batch zz
          INNER JOIN      Capspay.Em_occupation occ ON Zz.Project_employee_id = Occ.Project_employee_id
                                                       AND Occ.Is_deleted = 0
          INNER JOIN      Capspay.Em_project_employee proj_emp ON Zz.Project_employee_id = Proj_emp.Project_employee_id
          INNER JOIN      Capspay.Hg_schedule_occupation so ON Occ.Schedule_occupation_id = So.Schedule_occupation_id
                                                               AND Proj_emp.Schedule_id = So.Schedule_id
                                                               AND So.Is_deleted = 0
          LEFT OUTER JOIN Capspay.Em_occupation occ_new ON Zz.Project_employee_id_new = Occ_new.Project_employee_id
                                                           AND Occ_new.Schedule_occupation_id = So.Schedule_occupation_id
                                                           AND Occ_new.Is_deleted = 0
          WHERE           @V_Copy_To_Diff_Project = 1
                          AND Zz.Project_employee_id_new IS NOT NULL
                          AND Occ_new.Occupation_id IS NULL -- check for existing occupations
          -- Now insert the new timecard-headers, marking idTemp as the original idtimecard_header
          INSERT INTO Capspay.Tc_timecard_header
                      (Location_id,
                       Project_location_id,
                       Client_prod_job_num_id,
                       --Calc_Error ,
                       Created_by,
                       Start_of_week,
                       Contract_id,
                       Is_no_pension,
                       Occupation_id,
                       Pay_rate,
                       Rate_units,
                       Hourly_pay_rate,
                       Is_pay_premium_ot,
                       Ot_premium_based_on,
                       Hourly_ot_rate,
                       Prior_period_work_days,
                       Is_override_consec_days,
                       Guarantee_hours,
                       Guarantee_days,
                       Min_call_hrs,
                       Is_payout_holiday,
                       Is_payout_vacation,
                       Is_payout_ot_only,
                       Is_payout_st_only,
                       Total_gross,
                       Total_expenses,
                       Total_otherpay,
                       Estimated_gross,
                       Pay_freq,
                       Voucher_number,
                       Is_new_commercial,
                       Hire_location_id,
                       Is_allow_partial_work_week,
                       Pay_sheet_id,
                       Is_deductions_calced,
                       Is_fringes_calced,
                       temp_Id,
                       Is_deleted,
                       Update_count,
                       Updated_on,
                       Updated_by,
                       Batch_id,
                       Project_employee_id,
                       Timecard_Header_Adjusted_From_Id,
                       Is_reduce_fwt_to_avoid_recoup,
                       Is_reduce_swt_to_avoid_recoup,
                       Resident_geocode,
                       Work_period_d,
                       Work_period_w,
                       Work_period_bw,
                       Work_period_sm,
                       Work_period_m,
                       Work_period_q,
                       Work_period_sa,
                       Work_period_a,
                       Check_memo,
                       Is_flagged,
                       Is_cfwt_exempt,
                       Is_sick_time_accrual,
                       Timecard_type_id,
                       Union_local_id,
                       Prev_timecard_type_id,
                       Is_calc_error)
          SELECT          DISTINCT
                          Tch.Location_Id,
                          Proj_loc_new.Project_Location_Id,
                          Tch.client_prod_job_num_Id,
                          --tch.calc_error,
                          Tch.Created_By, 
                          DATEADD(Day, @V_Batches_Work_Start_Date_Diff, Tch.Start_of_week) AS Startofweek,
                          Tch.Contract_Id,
                          Tch.Is_no_pension,
                          Occ_new.Occupation_id,
                          Tch.Pay_rate,
                          Tch.Rate_units,
                          Tch.Hourly_pay_rate,
                          Tch.Is_pay_premium_ot,
                          Tch.Ot_premium_based_on,
                          Tch.Hourly_ot_rate,
                          Tch.Prior_period_work_days,
                          Tch.Is_override_consec_days,
                          Tch.Guarantee_hours,
                          Tch.Guarantee_days,
                          Tch.Min_call_hrs,
                          Tch.Is_payout_holiday,
                          Tch.Is_payout_vacation,
                          Tch.Is_payout_ot_only,
                          Tch.Is_payout_st_only,
                          CASE
                            WHEN Tch.Timecard_type_id = 5
                                 AND COALESCE(Tch.Prev_Timecard_Type_Id, '') = '' THEN
                              Tch.Total_gross
                            ELSE
                              0.00
                          END AS Total_gross,
                          0 AS Total_expenses,
                          0 AS Total_otherpay,
                          Tch.Estimated_gross,
                          Tch.Pay_freq,
                          Tch.Voucher_number,
                          --tch.wcomp_type_code,
                          --tch.union_id,
                          Tch.Is_new_commercial,
                          Tch.Hire_location_id,
                          Tch.Is_allow_partial_work_week,
                          NULL AS Idpay_sheet,
                          0 AS Is_deductions_calced,
                          0 AS Is_fringes_calced,
                          Zz.Timecard_header_id AS Idtemp,
                          0 AS Deleted,
                          0 AS Update_count,
                          GETDATE() AS Updated_on,
                          @P_User_Id AS Updated_by,
                          @P_New_Batch_Id AS Batch_id,
                          Zz.Project_employee_id_new,
                          NULL AS Timecard_header_adjustment_id,
                          NULL AS Is_reduce_fwt_to_avoid_recoup,
                          NULL AS Is_reduce_swt_to_avoid_recoup,
                          NULL AS Resident_geocode,
                          NULL AS Work_period_d,
                          NULL AS Work_period_w,
                          NULL AS Work_period_bw,
                          NULL AS Work_period_sm,
                          NULL AS Work_period_m,
                          NULL AS Work_period_q,
                          NULL AS Work_period_sa,
                          NULL AS Work_period_a,
                          NULL AS Check_memo,
                          Tch.Is_flagged,
                          NULL AS Is_cfwt_exempt,
                          NULL AS Is_sick_time_accrual,
                          Tch.Timecard_type_id Timecard_type_id,
                          Tch.Union_local_id,
                          Tch.Prev_timecard_type_id AS Prev_timecard_type_id,
                          Tch.Is_Calc_error Is_calc_error
          FROM            Capspay.Tc_timecard_header tch
          INNER JOIN      #tmp_copy_batch zz ON Tch.Timecard_header_id = Zz.Timecard_header_id
          INNER JOIN      Capspay.Em_occupation occ ON Occ.Occupation_id = Tch.Occupation_id
          INNER JOIN      Capspay.Em_occupation occ_new ON Occ_new.Project_employee_id = Zz.Project_employee_id_new
                                                           AND Occ_new.Is_deleted = 0
                                                           AND ((@V_Copy_To_Diff_Project = 1
                                                                 AND Occ.Schedule_occupation_id = Occ_new.Schedule_occupation_id)
                                                                 OR (@V_Copy_To_Diff_Project = 0
                                                                     AND Occ.Occupation_id = Occ_new.Occupation_id))
          LEFT OUTER JOIN Capspay.Tc_timecard_header tch_new ON Tch_new.Batch_id = @P_New_Batch_Id
                                                                AND Tch_new.Project_employee_id = Zz.Project_employee_id_new
                                                                AND Tch_new.Is_deleted = 0
          INNER JOIN      Capspay.Cl_project_location proj_loc ON Proj_loc.Project_id = Zz.Project_id
                                                                  AND ((COALESCE(Tch.Project_location_id, 0) > 0
                                                                        AND Tch.Project_location_id = Proj_loc.Project_location_id)
                                                                        OR (COALESCE(Tch.Project_location_id, 0) = 0
                                                                            AND Tch.Location_id = Proj_loc.Location_id))
          LEFT OUTER JOIN Capspay.Cl_project_location proj_loc_new ON Proj_loc_new.Project_id = Zz.Project_id_new
                                                                      AND Proj_loc.Location_id = Proj_loc_new.Location_id
                                                                      AND Proj_loc.Zip = Proj_loc_new.Zip
                                                                      AND Proj_loc_new.Is_deleted = 0
          WHERE           Tch.Is_deleted = 0
                          AND @V_Is_Allow_Employee_Punches = 0
                          AND Tch_new.Timecard_header_id IS NULL

          -- pick up the new idtimecard_header, using idtemp = original idtimecard_header
          UPDATE #tmp_copy_batch
          SET    Timecard_header_id_new = Tch.Timecard_header_id
          FROM   #tmp_copy_batch zz
                 JOIN Capspay.Tc_timecard_header tch ON Zz.Timecard_header_id = Tch.Temp_id
          WHERE  @V_Is_Allow_Employee_Punches = 0

          INSERT INTO Capspay.Tc_timecard_header_tk
                      (Tk1_val,
                       Tk2_val,
                       Tk3_val,
                       Tk4_val,
                       Tk5_val,
                       Tk6_val,
                       Tk7_val,
                       Tk8_val,
                       Tk9_val,
                       Tk10_val,
                       Timecard_header_id,
                       Is_deleted,
                       Update_count,
                       Updated_on,
                       Updated_by)
          SELECT     DISTINCT
                     Tch_tk.Tk1_val,
                     Tch_tk.Tk2_val,
                     Tch_tk.Tk3_val,
                     Tch_tk.Tk4_val,
                     Tch_tk.Tk5_val,
                     Tch_tk.Tk6_val,
                     Tch_tk.Tk7_val,
                     Tch_tk.Tk8_val,
                     Tch_tk.Tk9_val,
                     Tch_tk.Tk10_val,
                     Zz.Timecard_header_id_new,
                     0 AS Is_deleted,
                     0 AS Update_count,
                     GETDATE() AS Updated_on,
                     @P_User_Id AS Updated_by
          FROM       Capspay.Tc_timecard_header_tk tch_tk
          INNER JOIN #tmp_copy_batch zz ON Tch_tk.Timecard_Header_Tk_Id = Zz.Timecard_header_id
          WHERE      Tch_tk.Is_deleted = 0
                     AND @V_Is_Allow_Employee_Punches = 0

          -- Now insert the pay_cards, including the idtimecard_header 
          -- but if the client allows time-punches, there is no associated timecard, just a pay-card
          --INSERT INTO pc_pay_card
          --            (idbatch,
          --             idproject_employee,
          --             idoccupation,
          --             idtimecard_header,
          --             flagged,
          --             deleted,
          --             update_count,
          --             updated_on,
          --             updated_by)
          --SELECT          @p_new_batch_id AS idBatch,
          --                zz.idproject_employeenew,
          --                occ_new.idoccupation,
          --                CASE
          --                  WHEN @v_is_allow_employee_punches = 0 THEN
          --                    zz.idtimecard_headernew
          --                  ELSE
          --                    NULL
          --                END AS idTimecard_header,
          --                0 AS flagged,
          --                0 AS Deleted,
          --                0 AS update_count,
          --                GETDATE() AS updated_on,
          --                @p_user_id AS updated_by
          --FROM            pc_pay_card pc
          --INNER JOIN      #tmp_copy_batch zz ON tch.idpay_card = zz.idpay_card
          --INNER JOIN      em_occupation eo ON occ.idoccupation = tch.idoccupation
          --INNER JOIN      em_occupation eoNew ON occ_new.idproject_employee = zz.idproject_employeenew
          --                                       AND occ_new.deleted = 0
          --                                       AND ((@v_copy_to_diff_project = 1
          --                                             AND occ.idscheduleoccupation = occ_new.idscheduleoccupation)
          --                                             OR (@v_copy_to_diff_project = 0
          --                                                 AND occ.idoccupation = occ_new.idoccupation))
          --LEFT OUTER JOIN pc_pay_card pcx ON proj_cont_new.idbatch = @p_new_batch_id
          --                                   AND proj_cont_new.idproject_employee = zz.idproject_employeenew
          --                                   AND proj_cont_new.deleted = 0
          --LEFT OUTER JOIN tc_timecard_header tchx ON tch_new.idtimecard_header = proj_cont_new.idtimecard_header
          --                                           AND tch_new.deleted = 0
          --WHERE           tch.idbatch = @p_old_batch_id
          --                AND tch.deleted = 0
          --                AND tch_new.idtimecard_header IS NULL
          -- pick up the new idpay_card, and now the temp table has all the old & new keys we need.
          UPDATE #tmp_copy_batch
          SET    Timecard_header_id_new = Tch.Timecard_header_id
          FROM   #tmp_copy_batch zz
                 JOIN Capspay.Tc_timecard_header tch ON Tch.Timecard_header_id = Zz.Timecard_header_id
                                                        AND Tch.Is_deleted = 0
          WHERE  @V_Is_Allow_Employee_Punches = 0

          INSERT INTO Capspay.Tc_timecard_day
                      (Timecard_header_id,
                       G_grid_index,/*Drop_idPremiumPay ,Drop_oldIdTracking_key ,*/
                       Tk1_val,
                       Tk2_val,
                       Tk3_val,
                       Tk4_val,
                       Tk5_val,
                       Tk6_val,
                       Tk7_val,
                       Tk8_val,
                       Tk9_val,
                       Tk10_val,
                       Location_id,
                       Project_location_id,
                       Client_prod_job_num_id,
                       Occupation_id,
                       Schedule_occupation_id,
                       G_date,/*Drop_startofweek ,*/
                       G_day_of_week,
                       G_work_day_num,
                       Work_status,/*Drop_Drop_Calc_Error ,Drop_occ_code ,Drop_occ_description ,*/
                       Pay_rate,
                       Hourly_pay_rate,
                       Ot_premium_based_on,
                       Hourly_ot_rate,
                       G_guarantee_hours,
                       g_Is_waive_mp1,
                       g_Is_waive_mp2,
                       g_Is_apply_grace_period_1,
                       g_Is_apply_grace_period_2,
                       g_Is_apply_wrap_period,
                       g_Is_work,
                       G_is_on_prod,
                       g_Is_idle,
                       g_Is_holiday,
                       g_Is_travel,
                       G_work_zone,
                       Travel_to_leave,
                       Travel_to_arrive,
                       G_unpaid_travel_hours_to,
                       Sag_makeup_ward_to_in,
                       Sag_makeup_ward_to_out,
                       G_time_in,
                       g_Is_ndb,
                       g_Is_half_day,
                       G_time_ndb_in,
                       G_time_ndb_out,
                       G_time_m1_out,
                       G_time_m1_in,
                       g_Is_walking_m1,
                       G_time_m2_out,
                       G_time_m2_in,
                       g_Is_walking_m2,/*Drop_g_waive_150 ,Drop_g_waive_NP ,*/
                       G_time_set_dismissal,
                       G_time_out,
                       G_travel_hours,
                       G_unpaid_travel_hours_from,
                       Sag_makeup_ward_from_in,
                       Sag_makeup_ward_from_out,
                       Travel_from_leave,
                       Travel_from_arrive,
                       Sag_wardrobe,
                       Sag_stunt_adj,
                       Sag_smoke_pay,
                       Sag_wet_pay,
                       Sag_nude_pay,/*Drop_DROP_Ot_Rule_Name ,Drop_DROP_Mp_Rule_Name ,Drop_DROP_Cd_Rule_Name ,Drop_DROP_Rv_Rule_Name ,
                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                 Drop_DROP_Cod_Rule_Name ,*/
                       Rv_hours,
                       Rv_hours_override,/*Drop_DROP_Np_Rule_Name ,*/
                       g_Is_wet,
                       g_Is_smoke,
                       g_Is_dust,
                       g_Is_snow,
                       g_Is_wig,
                       g_Is_makeup,
                       G_is_additional_spot,
                       g_Is_photodouble,
                       G_Is_integration,
                       G_Is_foreign_use,
                       G_bump,
                       G_allowance,
                       G_other_adjustment,
                       G_stunt_adjustment,
                       Is_day_ended_in_gold,
                       G_pension_hours,
                       Actual_unpaid_travel_hours,
                       g_Is_calc_prod_fee,
                       Unworked_paid_hrs,
                       Is_wk_tot_include_travel,
                       Venue_high_hours,
                       Venue_high_maint,
                       Venue_construct_hours,
                       Venue_construct_maint,
                       Venue_rigging_hours,
                       Venue_rigging_maint,
                       Venue_loading_100,
                       Venue_loading_150,
                       Venue_loading_200,
                       Is_truck_loading_bump,
                       Job_100,
                       Job_150,
                       Job_200,
                       G_punch_time_in,
                       G_punch_time_m1_out,
                       G_punch_time_m1_in,
                       G_punch_time_out,
                       Is_venue_meal_paid,
                       Venue_base_maint_100,
                       Venue_base_maint_150,
                       Venue_base_maint_200,
                       Worked_1x_hours,
                       Worked_all_hours,
                       Paid_1x_hours,
                       Paid_all_hours,/*Drop_total_work_hours ,Drop_total_paid_hours ,*/
                       Is_hourcard_day,
                       Is_deleted,
                       Update_count,
                       Updated_on,
                       Updated_by,
                       Temp_id,
                       Sick_or_vacation,
                       Sick_or_vacation_hrs,
                       ot_rule_id,
                       Meal_penalty_id,
                       Hg_consec_day_rule_id,
                       Hg_change_of_day_rule_id,
                       Hg_rest_violation_rule_id,
                       Night_premium_id,
                       Contract_id,
                       Union_local_id,
                       Union_id,
                       Work_start_date,
                       Work_end_date)
          SELECT          Zz.Timecard_header_id_new,
                          Tcd.G_grid_index,
                          --tcd.idpremiumpay,
                          --tcd.oldidtracking_key,
                          Tcd.Tk1_val,
                          Tcd.Tk2_val,
                          Tcd.Tk3_val,
                          Tcd.Tk4_val,
                          Tcd.Tk5_val,
                          Tcd.Tk6_val,
                          Tcd.Tk7_val,
                          Tcd.Tk8_val,
                          Tcd.Tk9_val,
                          Tcd.Tk10_val,
                          Tcd.Location_id,
                          Proj_loc_new.Project_location_id,
                          Tcd.Client_prod_job_num_id,
                          Occ_new.Occupation_id,
                          Occ_new.Schedule_occupation_id,
                          DATEADD(Day, @V_Batches_Work_Start_Date_Diff, Tcd.G_date) AS G_date,
                          --DATEADD(DAY, @v_batches_work_start_date_diff, tcd.startofweek) AS startOfWeek,
                          Tcd.G_day_of_week,
                          Tcd.G_work_day_num,
                          Tcd.Work_status,
                          --tcd.calc_error,--tcd.occ_code,
                          --tcd.occ_description,
                          Tcd.Pay_rate,
                          Tcd.Hourly_pay_rate,
                          Tcd.Ot_premium_based_on,
                          Tcd.Hourly_ot_rate,
                          Tcd.G_guarantee_hours,
                          Tcd.g_is_waive_mp1,
                          Tcd.g_Is_waive_mp2,
                          Tcd.g_Is_apply_grace_period_1,
                          Tcd.g_Is_apply_grace_period_2,
                          Tcd.g_Is_apply_wrap_period,
                          Tcd.g_Is_work,
                          Tcd.G_is_on_prod,
                          Tcd.g_Is_idle,
                          Tcd.g_Is_holiday,
                          Tcd.g_Is_travel,
                          Tcd.G_work_zone,
                          Tcd.Travel_to_leave,
                          Tcd.Travel_to_arrive,
                          Tcd.G_unpaid_travel_hours_to,
                          Tcd.Sag_makeup_ward_to_in,
                          Tcd.Sag_makeup_ward_to_out,
                          Tcd.G_time_in,
                          Tcd.g_Is_ndb,
                          Tcd.g_Is_half_day,
                          Tcd.G_time_ndb_in,
                          Tcd.G_time_ndb_out,
                          Tcd.G_time_m1_out,
                          Tcd.G_time_m1_in,
                          Tcd.g_Is_walking_m1,
                          Tcd.G_time_m2_out,
                          Tcd.G_time_m2_in,
                          Tcd.g_Is_walking_m2,
                          --tcd.g_waive_150,
                          --tcd.g_waive_np,
                          Tcd.G_time_set_dismissal,
                          Tcd.G_time_out,
                          Tcd.G_travel_hours,
                          Tcd.G_unpaid_travel_hours_from,
                          Tcd.Sag_makeup_ward_from_in,
                          Tcd.Sag_makeup_ward_from_out,
                          Tcd.Travel_from_leave,
                          Tcd.Travel_from_arrive,
                          Tcd.Sag_wardrobe,
                          Tcd.Sag_stunt_adj,
                          Tcd.Sag_smoke_pay,
                          Tcd.Sag_wet_pay,
                          Tcd.Sag_nude_pay,
                          Tcd.Rv_hours,
                          Tcd.Rv_hours_override,
                          --tcd.np_rule_name,
                          Tcd.g_Is_wet,
                          Tcd.g_Is_smoke,
                          Tcd.g_Is_dust,
                          Tcd.g_Is_snow,
                          Tcd.g_Is_wig,
                          Tcd.g_Is_makeup,
                          Tcd.G_Is_additional_spot,
                          Tcd.g_Is_photodouble,
                          Tcd.G_Is_integration,
                          Tcd.G_Is_foreign_use,
                          Tcd.G_bump,
                          Tcd.G_allowance,
                          Tcd.G_other_adjustment,
                          Tcd.G_stunt_adjustment,
                          Tcd.Is_day_ended_in_gold,
                          Tcd.G_pension_hours,
                          Tcd.Actual_unpaid_travel_hours,
                          Tcd.g_Is_calc_prod_fee,
                          Tcd.Unworked_paid_hrs,
                          Tcd.Is_wk_tot_include_travel,
                          Tcd.Venue_high_hours,
                          Tcd.Venue_high_maint,
                          Tcd.Venue_construct_hours,
                          Tcd.Venue_construct_maint,
                          Tcd.Venue_rigging_hours,
                          Tcd.Venue_rigging_maint,
                          Tcd.Venue_loading_100,
                          Tcd.Venue_loading_150,
                          Tcd.Venue_loading_200,
                          Tcd.Is_truck_loading_bump,
                          Tcd.Job_100,
                          Tcd.Job_150,
                          Tcd.Job_200,
                          Tcd.G_punch_time_in,
                          Tcd.G_punch_time_m1_out,
                          Tcd.G_punch_time_m1_in,
                          Tcd.G_punch_time_out,
                          Tcd.Is_venue_meal_paid,
                          Tcd.Venue_base_maint_100,
                          Tcd.Venue_base_maint_150,
                          Tcd.Venue_base_maint_200,
                          Tcd.Worked_1x_hours,
                          Tcd.Worked_all_hours,
                          Tcd.Paid_1x_hours,
                          Tcd.Paid_all_hours,
                          --tcd.total_work_hours,
                          --tcd.total_paid_hours,
                          Tcd.Is_hourcard_day,
                          0 AS Deleted,
                          0 AS Update_count,
                          GETDATE() AS Updated_on,
                          @P_User_Id AS Updated_by,
                          Tcd.Timecard_day_id AS Idtemp,
                          Tcd.Sick_or_vacation,
                          Tcd.Sick_or_vacation_hrs,
                          Tcd.Ot_rule_id,
                          Tcd.Meal_penalty_id,
                          Tcd.Hg_consec_day_rule_id,
                          Tcd.Hg_change_of_day_rule_id,
                          Tcd.Hg_rest_violation_rule_id,
                          Tcd.Night_premium_id,
                          Tcd.Contract_id,
                          Tcd.Union_local_id,
                          Tcd.Union_id,
                          --tcd.work_start_date,
					 DATEADD(Day, @V_Batches_Work_Start_Date_Diff, Tcd.Work_start_date) AS Work_start_date,
                          --tcd.work_end_date
                          DATEADD(Day, @V_Batches_Work_Start_Date_Diff, Tcd.Work_end_date) AS Work_end_date
          FROM            Capspay.Tc_timecard_day tcd
          INNER JOIN      #tmp_copy_batch zz ON Tcd.Timecard_header_id = Zz.Timecard_header_id
          INNER JOIN      Capspay.Em_occupation occ ON Occ.Occupation_id = Tcd.Occupation_id
          INNER JOIN      Capspay.Em_occupation occ_new ON Occ_new.Project_employee_id = Zz.Project_employee_id_new
                                                           AND Occ_new.Is_deleted = 0
                                                           AND ((@V_Copy_To_Diff_Project = 1
                                                                 AND Occ.Schedule_occupation_id = Occ_new.Schedule_occupation_id)
                                                                 OR (@V_Copy_To_Diff_Project = 0
                                                                     AND Occ.Occupation_id = Occ_new.Occupation_id))
          LEFT OUTER JOIN Capspay.Cl_project_location proj_loc ON Proj_loc.Project_id = Zz.Project_id
                                                                  AND Tcd.Project_location_id = Proj_loc.Project_location_id
                                                                  AND Proj_loc.Is_deleted = 0
          LEFT OUTER JOIN Capspay.Cl_project_location proj_loc_new ON Proj_loc_new.Project_id = Zz.Project_id_new
                                                                      AND Proj_loc.Location_id = Proj_loc_new.Location_id
                                                                      AND Proj_loc.Zip = Proj_loc_new.Zip
                                                                      AND Proj_loc_new.Is_deleted = 0
          LEFT OUTER JOIN Capspay.Tc_timecard_day tcd_new ON Tcd_new.Timecard_header_id = Zz.Timecard_header_id_new
                                                             AND Tcd_new.G_grid_index = Tcd.G_grid_index
                                                             AND Tcd_new.Is_deleted = 0
          WHERE           Tcd.Is_deleted = 0
                          AND @V_Is_Allow_Employee_Punches = 0
                          AND Tcd_new.Timecard_day_id IS NULL
          ORDER           BY
            Zz.Timecard_header_id,
            Tcd.G_date

          -- Insert project-employee expenses when copying into the same project
          INSERT INTO Capspay.Tc_expense
                      (Expense_definition_id,
                       Timecard_header_id,
                       Tk1_val,
                       Tk2_val,
                       Tk3_val,
                       Tk4_val,
                       Tk5_val,
                       Tk6_val,
                       Tk7_val,
                       Tk8_val,
                       Tk9_val,
                       Tk10_val,
                       Expense_date,
                       Expense_rate,
                       Location_id,
                       Expense_quantity,
                       Expense_amount,
                       Is_deleted,
                       Update_count,
                       Updated_on,
                       Updated_by,
                       Project_location_id)
          SELECT     Proj_emp_exp_new.Expense_definition_id,
                     Zz.Timecard_header_id_new AS Idtimecard_header,
                     Proj_emp_exp_new.Tk1_val,
                     Proj_emp_exp_new.Tk2_val,
                     Proj_emp_exp_new.Tk3_val,
                     Proj_emp_exp_new.Tk4_val,
                     Proj_emp_exp_new.Tk5_val,
                     Proj_emp_exp_new.Tk6_val,
                     Proj_emp_exp_new.Tk7_val,
                     Proj_emp_exp_new.Tk8_val,
                     Proj_emp_exp_new.Tk9_val,
                     Proj_emp_exp_new.Tk10_val,
                     Tch.Start_of_week AS Expense_date,
                     Proj_emp_exp_new.Expense_rate,
                     Tch.Location_id AS Idlocation,
                     Proj_emp_exp_new.Expense_quantity,
                     Proj_emp_exp_new.Expense_taxable AS Expense_amount,
                     0 AS Deleted,
                     0 AS Update_count,
                     GETDATE() AS Updated_on,
                     @P_User_Id AS Updated_by,
                     Tch.Project_location_id AS Project_location_id
          FROM       Capspay.Em_project_employee_expense proj_emp_exp_new
          INNER JOIN Capspay.Tc_timecard_header tch ON Tch.Timecard_header_id = Tch.Timecard_header_id
                                                       AND Tch.Project_employee_id = Proj_emp_exp_new.Project_employee_id
                                                       AND Tch.Is_deleted = 0
          INNER JOIN #tmp_copy_batch zz ON Tch.Timecard_header_id = Zz.Timecard_header_id_new
          WHERE      Proj_emp_exp_new.Is_deleted = 0
                     AND @V_Is_Allow_Employee_Punches = 0
                     AND @V_Copy_To_Diff_Project = 0

          -- Copy timecard expenses when copying to a different project
          INSERT INTO Capspay.Tc_expense
                      (Expense_definition_id,
                       Timecard_header_id,
                       Tk1_val,
                       Tk2_val,
                       Tk3_val,
                       Tk4_val,
                       Tk5_val,
                       Tk6_val,
                       Tk7_val,
                       Tk8_val,
                       Tk9_val,
                       Tk10_val,
                       Expense_date,
                       Expense_rate,
                       Location_id,
                       Expense_quantity,
                       Expense_amount,
                       Is_deleted,
                       Update_count,
                       Updated_on,
                       Updated_by,
                       Project_location_id)
          SELECT     Tce.Expense_Definition_Id,
                     Zz.Timecard_header_id_new AS Idtimecard_header,
                     Tce.Tk1_val,
                     Tce.Tk2_val,
                     Tce.Tk3_val,
                     Tce.Tk4_val,
                     Tce.Tk5_val,
                     Tce.Tk6_val,
                     Tce.Tk7_val,
                     Tce.Tk8_val,
                     Tce.Tk9_val,
                     Tce.Tk10_val,
                     Tce.Expense_date,
                     Tce.Expense_rate,
                     Tce.Location_Id,
                     Tce.Expense_quantity,
                     Tce.Expense_amount,
                     0 AS Deleted,
                     0 AS Update_count,
                     GETDATE() AS Updated_on,
                     @P_User_Id AS Updated_by,
                     Tce.Project_location_id AS Project_location_id
          FROM       Capspay.Tc_expense tce
          INNER JOIN #tmp_copy_batch zz ON Zz.Timecard_header_id = Tce.Timecard_header_id
          WHERE      Tce.Is_deleted = 0
                     AND @V_Is_Allow_Employee_Punches = 0
                     AND @V_Copy_To_Diff_Project = 1

          -- pay-card-gross just for hour-cards
          INSERT INTO Capspay.Tc_timecard_gross
                  ( Timecard_header_id ,                    Timecard_day_id ,                    Tk1_val ,                    Tk2_val ,                    Tk3_val ,                    Tk4_val ,                    Tk5_val ,
                    Tk6_val ,                    Tk7_val ,                    Tk8_val ,                    Tk9_val ,                    Tk10_val ,                    Pay_type_code ,                    Pay_type ,
                    G_mp1units ,                    G_mp2units ,                    g_Is_force ,                    G_calc_pay_rate ,                    G_mult ,                    G_hours ,                    G_gross ,
                    Is_actual_work ,                    Is_pensionable ,                    Is_compable ,                    Is_billable ,                    Is_holidayable ,                    Is_vacationable ,
                    Is_taxable ,                    G_pension_hours ,                    Is_from_calc ,                    Schedule_occupation_id ,                    Tc_fringe_payout_id ,                    Tc_timecard_day_hnw_payout_id ,
                    Is_deleted ,                    Update_count ,                    Updated_on ,                    Updated_by ,                    Temp_id ,                    Hourly_scale_rate ,                    Benefit_hourly_scale_rate ,
                    Pay_type_id ,                    Scale ,                    Job_gl ,                    Proj_gl ,                    Work_div ,                    Work_dept ,                    Is_hide_rate ,
                    Is_override_sick_time_hours ,                    Sick_time_hours ,                    Is_override_pay_amount ,                    Work_state ,                    Actual_work_hours ,
                    Sort_order ,                    Is_multiple ,                    Is_usage,Exp_mask ,
          Exp_mask_corp ,
          Is_commissionable ,
          Is_expense ,
          Is_feesable ,
          Is_misc ,
          Is_other_pay ,
          Is_supplemental_pay ,
          Rev_mask ,
          Rev_mask_corp                  )
          SELECT
                          Zz.Timecard_header_id_new AS Idtimecard_header,                          Tcdnew.Timecard_day_id AS Idtimecard_day,                          Tcg.Tk1_val,
                          Tcg.Tk2_val,                          Tcg.Tk3_val,                          Tcg.Tk4_val,                          Tcg.Tk5_val,                          Tcg.Tk6_val,                          Tcg.Tk7_val,
                          Tcg.Tk8_val,                          Tcg.Tk9_val,                          Tcg.Tk10_val,					 Tcg.Pay_type_code,					 Tcg.Pay_type,
					 Tcg.G_mp1units,Tcg.G_mp2units,g_Is_force,G_calc_pay_rate,G_mult,G_hours,G_gross,Is_actual_work,Is_pensionable,Is_compable,Is_billable,Is_holidayable,Is_vacationable,Is_taxable,
					 tcg.G_pension_hours,Is_from_calc,tcg.Schedule_occupation_id,Tc_fringe_payout_id,Tc_timecard_day_hnw_payout_id,Tcg.Is_deleted,0 AS Update_count,GETDATE() AS Updated_on,@P_User_Id AS Updated_by,tcg.Temp_id,Hourly_scale_rate,Benefit_hourly_scale_rate,
					 Pay_type_id,Scale,Job_gl,Proj_gl,Work_div,Work_dept,Is_hide_rate,Is_override_sick_time_hours,Sick_time_hours,Is_override_pay_amount,Work_state,Actual_work_hours,Sort_order,Is_multiple,
					 Is_usage,Exp_mask ,
          Exp_mask_corp ,
          Is_commissionable ,
          Is_expense ,
          Is_feesable ,
          Is_misc ,
          Is_other_pay ,
          Is_supplemental_pay ,
          Rev_mask ,
          Rev_mask_corp
          FROM            Capspay.Tc_timecard_header tchnew
          INNER JOIN      #tmp_copy_batch zz ON  Tchnew.Timecard_header_id = Zz.Timecard_header_id_new
                                                AND Tchnew.Timecard_type_id = 5
                                                AND COALESCE(Tchnew.Prev_timecard_type_id, '') = ''
          INNER JOIN      Capspay.Tc_timecard_day tcdnew ON Tcdnew.Timecard_header_id = Zz.Timecard_header_id_new
          INNER JOIN      Capspay.Tc_timecard_gross tcg ON Tcg.Timecard_header_id = Zz.Timecard_header_id
                                                   AND Tcg.Timecard_day_id = Tcdnew.Temp_id
          INNER JOIN      Capspay.Em_occupation occ ON Occ.Occupation_id = Tcdnew.Occupation_id
          INNER JOIN      Capspay.Em_occupation occ_new ON Occ_new.Project_employee_id = Zz.Project_employee_id_new
                                                 AND Occ_new.Is_deleted = 0
                                                 AND ((@V_Copy_To_Diff_Project = 1
                                                       AND Occ.Schedule_occupation_id = Occ_new.Schedule_occupation_id)
                                                       OR (@V_Copy_To_Diff_Project = 0
                                                           AND Occ.Occupation_id = Occ_new.Occupation_id))
          LEFT OUTER JOIN Capspay.Cl_project_location proj_loc ON Proj_loc.Project_id = Zz.Project_id
                                                    AND Tcdnew.Project_location_id = Proj_loc.Project_location_id
                                                    AND Proj_loc.Is_deleted = 0
          LEFT OUTER JOIN Capspay.Cl_project_location proj_loc_new ON Proj_loc_new.Project_id = Zz.Project_id_new
                                                     AND Proj_loc.Location_id = Proj_loc_new.Location_id
                                                     AND Proj_loc.Zip = Proj_loc_new.Zip
                                                     AND Proj_loc_new.Is_deleted = 0
          WHERE           Tcg.Is_deleted = 0
                          AND @V_Is_Allow_Employee_Punches = 0
          ORDER           BY
            Zz.Timecard_header_id,
            tcdnew.Work_start_date,
            Tcg.Pay_type

           --Clean up            
          UPDATE Capspay.Tc_timecard_header
          SET    Temp_Id = NULL
          FROM   Capspay.Tc_timecard_header tch
                 INNER JOIN #tmp_copy_batch zz ON Tch.Timecard_header_id = Zz.Timecard_header_id_new
          WHERE  @V_Is_Allow_Employee_Punches = 0

          UPDATE Capspay.Tc_timecard_header
          SET    Temp_Id = NULL
          FROM   Capspay.Tc_timecard_header tch
                 INNER JOIN #tmp_copy_batch zz ON Tch.Temp_Id = Zz.Timecard_header_id
          WHERE  @V_Is_Allow_Employee_Punches = 0

          UPDATE Capspay.Tc_timecard_day
          SET    Temp_Id = NULL
          FROM   Capspay.Tc_timecard_day tch
                 INNER JOIN #tmp_copy_batch zz ON Tch.Timecard_header_id = Zz.Timecard_header_id_new
          WHERE  @V_Is_Allow_Employee_Punches = 0

          IF OBJECT_ID('tempdb..#tmp_copy_batch') IS NOT NULL
            DROP TABLE #tmp_copy_batch

          COMMIT TRANSACTION;
      END Try

      BEGIN Catch
          ROLLBACK TRANSACTION;
		THROW;
      END Catch
  END
Go 
