SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [CapsPay].[usp_htg_tc_employee_fringe_to_tc_gross_insert] @P_Batch_Id           BIGINT,
                                                                           @P_Timecard_Header_Id BIGINT,
                                                                           @P_User_Id            INT
AS
  BEGIN
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

      BEGIN TRY
          IF @P_Batch_Id IS NULL
              OR @P_User_Id IS NULL
            RETURN;

          IF Object_id('tempdb..#tmp_gross_lines') IS NOT NULL
            DROP TABLE #tmp_gross_lines

          IF Object_id('tempdb..#tmp_batch_pcg_deletes') IS NOT NULL
            DROP TABLE #tmp_batch_pcg_deletes

          IF Object_id('tempdb..#tmp_batch_pcg_inserts') IS NOT NULL
            DROP TABLE #tmp_batch_pcg_inserts

          IF Object_id('tempdb..#tmp_timecard_gross_remap') IS NOT NULL
            DROP TABLE #tmp_timecard_gross_remap

          SELECT *
          INTO   #tmp_gross_lines
          FROM   (
                 --Gross
                 SELECT cl.client_id,
                        cl.am_customer_num,
                        proj.project_id,
                        proj.proj_name,
                        pb.batch_id,
                        tch.timecard_header_id,
                        tcd.timecard_day_id,
                        tcg.timecard_gross_id,
                        NULL AS Timecard_Expense_Id,
                        NULL AS Timecard_Other_Pay_Id,
                        Isnull(tcg.project_employee_id, tch.project_employee_id) AS Project_Employee_Id,
                        tch.eor_employee_id,
                        cont.contract_id,
                        un.union_local_id,
                        un.union_id,
                        tch.hire_location_id,
                        Isnull(tcg.voucher_number, tch.voucher_number) AS Voucher_Number,
                        loc.location_id,
                        proj_loc.project_location_id,
                        COALESCE(tcg.client_prod_job_num_id, tcd.client_prod_job_num_id, tch.client_prod_job_num_id) AS Client_Prod_Job_Num_Id,
                        occ.occupation_id,
                        sched_occ.schedule_occupation_id,
                        --tcg.work_status,
                        sched_occ.occ_code,
                        sched_occ.[description] AS occ_desc,
                        COALESCE(tcg.pay_rate, tcd.pay_rate, tch.pay_rate) AS pay_rate,
                        COALESCE(tcg.hourly_pay_rate, tcd.hourly_pay_rate, tch.hourly_pay_rate) AS Hourly_Pay_Rate,
                        COALESCE(tcg.hourly_ot_rate, tcd.hourly_ot_rate, tch.hourly_ot_rate) AS Hourly_Ot_Rate,
                        --tcd.g_guarantee_hours,
                        Isnull(tcg.work_start_date, tcd.g_date) AS Work_Start_Date,
                        Isnull(tcg.work_end_date, tcd.g_date) AS Work_End_Date,
                        --tcd.g_grid_index,
                        tch.rate_units,
                        --ISNULL(tcg.work_day_num, tcd.g_work_day_num) AS Work_Day_Num,
                        tcg.work_state,
                        COALESCE(tcg.tk1_val, tcd.tk1_val, tch_tk.tk1_val) AS tk1_val,
                        COALESCE(tcg.tk2_val, tcd.tk2_val, tch_tk.tk2_val) AS tk2_val,
                        COALESCE(tcg.tk3_val, tcd.tk3_val, tch_tk.tk3_val) AS tk3_val,
                        COALESCE(tcg.tk4_val, tcd.tk4_val, tch_tk.tk4_val) AS tk4_val,
                        COALESCE(tcg.tk5_val, tcd.tk5_val, tch_tk.tk5_val) AS tk5_val,
                        COALESCE(tcg.tk6_val, tcd.tk6_val, tch_tk.tk6_val) AS tk6_val,
                        COALESCE(tcg.tk7_val, tcd.tk7_val, tch_tk.tk7_val) AS tk7_val,
                        COALESCE(tcg.tk8_val, tcd.tk8_val, tch_tk.tk8_val) AS tk8_val,
                        COALESCE(tcg.tk9_val, tcd.tk9_val, tch_tk.tk9_val) AS tk9_val,
                        COALESCE(tcg.tk10_val, tcd.tk10_val, tch_tk.tk10_val) AS tk10_val,
                        tcg.pay_type_code AS Pay_Type_Code,
                        tcg.pay_type,
                        tcg.g_calc_pay_rate AS calc_rate,
                        tcg.g_mult AS multiplier,
                        tcg.g_hours AS pay_units,
                        tcg.g_gross AS pay_amount,
                        tcg.actual_work_hours,
                        tcg.g_pension_hours AS pension_hours,
                        tcg.hourly_scale_rate,
                        tcg.benefit_hourly_scale_rate,
                        tcg.sort_order,
                        tcg.pay_type_id,
                        tcg.is_multiple,
                        tcg.is_usage,
                        tcg.is_other_pay,
                        tcg.scale,
                        tcg.is_vacationable AS is_vacation,
                        tcg.is_holidayable AS is_holiday,
                        tcg.is_misc,
                        tcg.is_expense,
                        tcg.is_taxable,
                        tcg.is_compable,
                        tcg.is_pensionable AS is_fringeable,
                        tcg.is_commissionable,
                        tcg.is_feesable,
                        tcg.rev_mask,
                        tcg.exp_mask,
                        --tcg.work_zone,
                        --tcg.is_on_prod,
                        tcg.job_gl,
                        tcg.proj_gl,
                        tcg.work_div,
                        tcg.work_dept,
                        tcg.rev_mask_corp,
                        tcg.exp_mask_corp,
                        tcg.is_supplemental_pay,
                        tcg.geocode,
                        tcg.is_override_pay_amount,
                        tcg.is_deleted,
                        tcg.update_count,
                        tcg.updated_on,
                        tcg.updated_by,
                        tcg.is_hide_rate,
                        tcg.is_override_sick_time_hours,
                        tcg.sick_time_hours
                 FROM   Capspay.Tc_Timecard_Header tch (NOLOCK)
                        INNER JOIN Capspay.Tc_Timecard_Day tcd (NOLOCK) ON tcd.timecard_header_id = tch.timecard_header_id
                                                                           AND tcd.is_deleted = 0
                                                                           AND tch.Timecard_Header_Id = @P_Timecard_Header_Id
                        INNER JOIN CapsPay.Tc_timecard_gross tcg (NOLOCK) ON tcg.timecard_header_id = tch.timecard_header_id
                                                                             AND tcg.timecard_day_id = tcd.timecard_day_id
                                                                             AND tcg.is_deleted = 0
                        INNER JOIN Capspay.Pa_Batch pb (NOLOCK) ON pb.batch_id = tch.batch_id
                                                                   AND pb.is_deleted = 0
                        INNER JOIN Capspay.Cl_Project proj (NOLOCK) ON proj.project_id = pb.project_id
                                                                       AND proj.is_deleted = 0
                        INNER JOIN Capspay.Cl_Client cl (NOLOCK) ON cl.client_id = proj.client_id
                                                                    AND cl.is_deleted = 0
                        INNER JOIN Capspay.Em_Occupation occ (NOLOCK) ON occ.occupation_id = COALESCE(tcg.occupation_id, tcd.occupation_id, tch.occupation_id)
                                                                         AND occ.is_deleted = 0
                        INNER JOIN Capspay.Hg_Schedule_Occupation sched_occ (NOLOCK) ON sched_occ.schedule_occupation_id = occ.schedule_occupation_id
                                                                                        AND sched_occ.is_deleted = 0
                        INNER JOIN Capspay.Hg_Schedule sched (NOLOCK) ON sched.schedule_id = sched_occ.schedule_id
                                                                         AND sched.is_deleted = 0
                        INNER JOIN Capspay.Cl_Project_Location proj_loc (NOLOCK) ON proj_loc.project_location_id = COALESCE(tcg.project_location_id, tcd.project_location_id, tch.project_location_id)
                                                                                    AND proj_loc.is_deleted = 0
                        INNER JOIN Capspay.Su_Location loc (NOLOCK) ON loc.location_id = COALESCE(proj_loc.location_id, tcd.location_id)
                                                                       AND loc.is_deleted = 0
                        INNER JOIN Capspay.Hg_Contract cont (NOLOCK) ON cont.contract_id = Isnull(tcg.contract_id, tch.contract_id)
                                                                        AND cont.is_deleted = 0
                        INNER JOIN Capspay.Ax_Union_Local un (NOLOCK) ON un.union_local_id = Isnull(tcg.union_local_id, tch.union_local_id)
                                                                         AND un.is_deleted = 0
                        LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Tk tch_tk (NOLOCK) ON tch_tk.timecard_header_id = tch.timecard_header_id
                                                                                         AND tch_tk.is_deleted = 0
                 WHERE  tch.is_deleted = 0
                        AND ( @P_Timecard_Header_Id IS NULL
                               OR tch.timecard_header_id = @P_Timecard_Header_Id )
                        AND ( @P_Batch_Id IS NULL
                               OR pb.batch_id = @P_Batch_Id )
                 --Expenses
                 UNION ALL
                 SELECT cl.client_id,
                        cl.am_customer_num,
                        proj.project_id,
                        proj.proj_name,
                        pb.batch_id,
                        tch.timecard_header_id,
                        NULL AS timecard_day_id,
                        NULL AS timecard_gross_id,
                        tce.timecard_expense_id AS Timecard_Expense_Id,
                        NULL AS Timecard_Other_Pay_Id,
                        tch.project_employee_id AS Project_Employee_Id,
                        tch.eor_employee_id,
                        cont.contract_id,
                        un.union_local_id,
                        un.union_id,
                        tch.hire_location_id,
                        tch.voucher_number AS Voucher_Number,
                        loc.location_id,
                        proj_loc.project_location_id,
                        COALESCE(tce.client_prod_job_num_id, tch.client_prod_job_num_id) AS Client_Prod_Job_Num_Id,
                        occ.occupation_id,
                        sched_occ.schedule_occupation_id,
                        --NULL AS work_status,
                        sched_occ.occ_code,
                        sched_occ.[description] AS occ_desc,
                        tce.expense_rate AS pay_rate,
                        tch.hourly_pay_rate AS Hourly_Pay_Rate,
                        tch.hourly_ot_rate AS Hourly_Ot_Rate,
                        --0 AS g_guarantee_hours,
                        tce.expense_date AS Work_Start_Date,
                        tce.expense_date AS Work_End_Date,
                        --99 AS g_grid_index,
                        tch.rate_units,
                        --99 AS Work_Day_Num,
                        loc.loc_state AS work_state,
                        COALESCE(tce.tk1_val, tch_tk.tk1_val) AS tk1_val,
                        COALESCE(tce.tk2_val, tch_tk.tk2_val) AS tk2_val,
                        COALESCE(tce.tk3_val, tch_tk.tk3_val) AS tk3_val,
                        COALESCE(tce.tk4_val, tch_tk.tk4_val) AS tk4_val,
                        COALESCE(tce.tk5_val, tch_tk.tk5_val) AS tk5_val,
                        COALESCE(tce.tk6_val, tch_tk.tk6_val) AS tk6_val,
                        COALESCE(tce.tk7_val, tch_tk.tk7_val) AS tk7_val,
                        COALESCE(tce.tk8_val, tch_tk.tk8_val) AS tk8_val,
                        COALESCE(tce.tk9_val, tch_tk.tk9_val) AS tk9_val,
                        COALESCE(tce.tk10_val, tch_tk.tk10_val) AS tk10_val,
                        exp_def.expense_code AS Pay_Type_Code,
                        exp_def.am_pay_code AS Pay_type,
                        tce.expense_rate AS calc_rate,
                        100 AS multiplier,
                        tce.expense_quantity AS pay_units,
                        tce.expense_amount AS pay_amount,
                        0 AS actual_work_hours,
                        Iif(tce.is_fringeable = 1, Iif(tce.expense_quantity = 0, 1.0, tce.expense_quantity), 0) AS pension_hours,
                        0 AS hourly_scale_rate,
                        0 AS benefit_hourly_scale_rate,
                        tce.sort_order AS sort_order,
                        tce.pay_type_id,
                        tce.is_multiple AS is_multiple,
                        tce.is_usage AS is_usage,
                        0 AS is_other_pay,
                        scale AS scale,
                        tce.is_vacation AS is_vacation,
                        tce.is_holiday AS is_holiday,
                        tce.is_misc AS is_misc,
                        tce.is_expense AS is_expense,
                        tce.is_taxable,
                        tce.is_compable AS is_compable,
                        tce.is_fringeable AS is_fringeable,
                        tce.is_commissionable AS is_commissionable,
                        tce.is_feesable AS is_feesable,
                        tce.rev_mask AS rev_mask,
                        tce.exp_mask AS exp_mask,
                        --NULL AS work_zone,
                        --0 AS is_on_prod,
                        NULL AS job_gl,
                        NULL AS proj_gl,
                        NULL AS work_div,
                        NULL AS work_dept,
                        rev_mask_corp AS rev_mask_corp,
                        exp_mask_corp AS exp_mask_corp,
                        is_supplemental_pay AS is_supplemental_pay,
                        loc.geocode,
                        0 AS is_override_pay_amount,
                        tce.is_deleted,
                        tce.update_count,
                        tce.updated_on,
                        tce.updated_by,
                        0 AS is_hide_rate,
                        0 AS is_override_sick_time_hours,
                        0 AS sick_time_hours
                 FROM   Capspay.Tc_Timecard_Header tch (NOLOCK)
                        INNER JOIN CapsPay.vw_tc_expense tce (NOLOCK) ON tce.timecard_header_id = tch.timecard_header_id
                                                                      AND tce.is_deleted = 0
                                                                      AND tch.Timecard_Header_Id = @P_Timecard_Header_Id
                        INNER JOIN Capspay.Pa_Batch pb (NOLOCK) ON pb.batch_id = tch.batch_id
                                                                   AND pb.is_deleted = 0
                        INNER JOIN Capspay.Cl_Project proj (NOLOCK) ON proj.project_id = pb.project_id
                                                                       AND proj.is_deleted = 0
                        INNER JOIN Capspay.Cl_Client cl (NOLOCK) ON cl.client_id = proj.client_id
                                                                    AND cl.is_deleted = 0
                        INNER JOIN Capspay.Em_Occupation occ (NOLOCK) ON occ.occupation_id = tch.occupation_id
                        INNER JOIN Capspay.Hg_Schedule_Occupation sched_occ (NOLOCK) ON sched_occ.schedule_occupation_id = occ.schedule_occupation_id
                                                                                        AND sched_occ.is_deleted = 0
                        INNER JOIN Capspay.Hg_Schedule sched (NOLOCK) ON sched.schedule_id = sched_occ.schedule_id
                                                                         AND sched.is_deleted = 0
                        INNER JOIN Capspay.Cl_Project_Location proj_loc (NOLOCK) ON proj_loc.project_location_id = Isnull(tce.project_location_id, tch.project_location_id)
                                                                                    AND proj_loc.is_deleted = 0
                        INNER JOIN Capspay.Su_Location loc (NOLOCK) ON loc.location_id = COALESCE(tce.location_id, proj_loc.location_id, tch.location_id)
                                                                       AND loc.is_deleted = 0
                        INNER JOIN Capspay.Hg_Contract cont (NOLOCK) ON cont.contract_id = tch.contract_id
                                                                        AND cont.is_deleted = 0
                        INNER JOIN Capspay.Ax_Union_Local un (NOLOCK) ON un.union_local_id = tch.union_local_id
                                                                         AND un.is_deleted = 0
                        INNER JOIN Capspay.As_Expense_Definition exp_def (NOLOCK) ON exp_def.expense_definition_id = tce.expense_definition_id
                                                                                     AND exp_def.is_deleted = 0
                        LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Tk tch_tk (NOLOCK) ON tch_tk.timecard_header_id = tch.timecard_header_id
                                                                                         AND tch_tk.is_deleted = 0
                 WHERE  tch.is_deleted = 0
                        AND tch.timecard_type_id != 5
                        AND ( @P_Timecard_Header_Id IS NULL
                               OR tch.timecard_header_id = @P_Timecard_Header_Id )
                        AND ( @P_Batch_Id IS NULL
                               OR pb.batch_id = @P_Batch_Id )
                  --Other Pay
                  UNION ALL
                  SELECT cl.client_id,
                         cl.am_customer_num,
                         proj.project_id,
                         proj.proj_name,
                         pb.batch_id,
                         tch.timecard_header_id,
                         NULL AS timecard_day_id,
                         NULL AS timecard_gross_id,
                         NULL AS Timecard_Expense_Id,
                         tco.timecard_other_pay_id AS Timecard_Other_Pay_Id,
                         tch.project_employee_id AS Project_Employee_Id,
                         tch.eor_employee_id,
                         cont.contract_id,
                         un.union_local_id,
                         un.union_id,
                         tch.hire_location_id,
                         tch.voucher_number AS Voucher_Number,
                         loc.location_id,
                         proj_loc.project_location_id,
                         tch.client_prod_job_num_id AS Client_Prod_Job_Num_Id,
                         occ.occupation_id,
                         sched_occ.schedule_occupation_id,
                         --NULL AS work_status,
                         sched_occ.occ_code,
                         sched_occ.[description] AS occ_desc,
                         tco.other_pay_rate AS pay_rate,
                         tch.hourly_pay_rate AS Hourly_Pay_Rate,
                         tch.hourly_ot_rate AS Hourly_Ot_Rate,
                         --0 AS g_guarantee_hours,
                         tco.other_pay_date AS Work_Start_Date,
                         tco.other_pay_date AS Work_End_Date,
                         --NULL AS g_grid_index,
                         tch.rate_units,
                         --NULL AS Work_Day_Num,
                         loc.loc_state AS work_state,
                         COALESCE(tco.tk1_val, tch_tk.tk1_val) AS tk1_val,
                         COALESCE(tco.tk2_val, tch_tk.tk2_val) AS tk2_val,
                         COALESCE(tco.tk3_val, tch_tk.tk3_val) AS tk3_val,
                         COALESCE(tco.tk4_val, tch_tk.tk4_val) AS tk4_val,
                         COALESCE(tco.tk5_val, tch_tk.tk5_val) AS tk5_val,
                         COALESCE(tco.tk6_val, tch_tk.tk6_val) AS tk6_val,
                         COALESCE(tco.tk7_val, tch_tk.tk7_val) AS tk7_val,
                         COALESCE(tco.tk8_val, tch_tk.tk8_val) AS tk8_val,
                         COALESCE(tco.tk9_val, tch_tk.tk9_val) AS tk9_val,
                         COALESCE(tco.tk10_val, tch_tk.tk10_val) AS tk10_val,
                         other_pay_def.other_pay_code AS Pay_Type_Code,
                         other_pay_def.am_pay_code AS Pay_type,
                         tco.other_pay_rate AS calc_rate,
                         100 AS multiplier,
                         tco.other_pay_quantity AS pay_units,
                         tco.other_pay_total_gross AS pay_amount,
                         0 AS actual_work_hours,
                         Iif(tco.is_fringeable = 1, Iif(tco.other_pay_quantity = 0, 1.0, tco.other_pay_quantity), 0) AS pension_hours,
                         0 AS hourly_scale_rate,
                         0 AS benefit_hourly_scale_rate,
                         sort_order AS sort_order,
                         tco.pay_type_id,
                         is_multiple AS is_multiple,
                         is_usage AS is_usage,
                         1 AS is_other_pay,
                         scale AS scale,
                         is_vacation is_vacation,
                         is_holiday is_holiday,
                         is_misc AS is_misc,
                         is_expense AS is_expense,
                         is_taxable AS is_taxable,
                         is_compable AS is_compable,
                         is_fringeable is_fringeable,
                         is_commissionable AS is_commissionable,
                         is_feesable AS is_feesable,
                         rev_mask AS rev_mask,
                         exp_mask AS exp_mask,
                         --NULL AS work_zone,
                         --1 AS is_on_prod,
                         NULL AS job_gl,
                         NULL AS proj_gl,
                         NULL AS work_div,
                         NULL AS work_dept,
                         rev_mask_corp AS rev_mask_corp,
                         exp_mask_corp AS exp_mask_corp,
                         tco.is_supplemental_pay AS is_supplemental_pay,
                         loc.geocode,
                         0 AS is_override_pay_amount,
                         tco.is_deleted,
                         tco.update_count,
                         tco.updated_on,
                         tco.updated_by,
                         0 AS is_hide_rate,
                         0 AS is_override_sick_time_hours,
                         0 AS sick_time_hours
                  FROM   Capspay.Tc_Timecard_Header tch (NOLOCK)
                         INNER JOIN CapsPay.vw_Tc_Other_Pay tco (NOLOCK) ON tco.timecard_header_id = tch.timecard_header_id
                                                                         AND tco.is_deleted = 0
                                                                         AND tch.Timecard_Header_Id = @P_Timecard_Header_Id
                         INNER JOIN Capspay.Pa_Batch pb (NOLOCK) ON pb.batch_id = tch.batch_id
                                                                    AND pb.is_deleted = 0
                         INNER JOIN Capspay.Cl_Project proj (NOLOCK) ON proj.project_id = pb.project_id
                                                                        AND proj.is_deleted = 0
                         INNER JOIN Capspay.Cl_Client cl (NOLOCK) ON cl.client_id = proj.client_id
                                                                     AND cl.is_deleted = 0
                         INNER JOIN Capspay.Em_Occupation occ (NOLOCK) ON occ.occupation_id = tch.occupation_id
                         INNER JOIN Capspay.Hg_Schedule_Occupation sched_occ (NOLOCK) ON sched_occ.schedule_occupation_id = occ.schedule_occupation_id
                                                                                         AND sched_occ.is_deleted = 0
                         INNER JOIN Capspay.Hg_Schedule sched (NOLOCK) ON sched.schedule_id = sched_occ.schedule_id
                                                                          AND sched.is_deleted = 0
                         INNER JOIN Capspay.Cl_Project_Location proj_loc (NOLOCK) ON proj_loc.project_location_id = tch.project_location_id
                                                                                     AND proj_loc.is_deleted = 0
                         INNER JOIN Capspay.Su_Location loc (NOLOCK) ON loc.location_id = proj_loc.location_id
                                                                        AND loc.is_deleted = 0
                         INNER JOIN Capspay.Hg_Contract cont (NOLOCK) ON cont.contract_id = tch.contract_id
                                                                         AND cont.is_deleted = 0
                         INNER JOIN Capspay.Ax_Union_Local un (NOLOCK) ON un.union_local_id = tch.union_local_id
                                                                          AND un.is_deleted = 0
                         INNER JOIN Capspay.As_Other_Pay_Definition other_pay_def (NOLOCK) ON other_pay_def.other_pay_definition_id = tco.other_pay_definition_id
                                                                                              AND other_pay_def.is_deleted = 0
                         LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Tk tch_tk (NOLOCK) ON tch_tk.timecard_header_id = tch.timecard_header_id
                                                                                          AND tch_tk.is_deleted = 0
                  WHERE  tch.is_deleted = 0
                         AND tch.timecard_type_id != 5
                         AND ( @P_Timecard_Header_Id IS NULL
                                OR tch.timecard_header_id = @P_Timecard_Header_Id )
                         AND ( @P_Batch_Id IS NULL
                                OR pb.batch_id = @P_Batch_Id )) a

          CREATE INDEX Ix_#tmp_gross_lines_timecard_header_id
            ON #tmp_gross_lines(timecard_header_id)

          CREATE INDEX Ix_#tmp_gross_lines_timecard_day_id
            ON #tmp_gross_lines(timecard_day_id)

          CREATE INDEX Ix_#tmp_gross_lines_pay_type_code
            ON #tmp_gross_lines(pay_type_code)

          IF Object_id('tempdb..#tmp_batch_pcg_deletes') IS NOT NULL
            DROP TABLE #tmp_batch_pcg_deletes;

          SELECT tcg.timecard_gross_id,
                 Tch.timecard_header_id,
                 Tcg.pay_type_code
          INTO   #tmp_batch_pcg_deletes
          FROM   Capspay.Tc_Timecard_Header tch
                 INNER JOIN #tmp_gross_lines tcg ON Tch.timecard_header_id = Tcg.timecard_header_id
                                                    AND Substring(Tcg.pay_type_code, 1, 3) = 'FR-'
                                                    AND Tcg.is_deleted = 0
                 LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON Tcha.Timecard_Header_Id = Tch.timecard_header_id
                                                                               AND Tcha.is_deleted = 0
                                                                               AND Isnull(Tcha.is_negative_adjustment, 0) = 0
          WHERE  ( @P_Batch_Id IS NULL
                    OR Tch.batch_id = @P_Batch_Id )
                 AND ( @P_Timecard_Header_Id IS NULL
                        OR Tch.timecard_header_id = @P_Timecard_Header_Id )
                 AND ( @P_Timecard_Header_Id IS NOT NULL
                        OR Isnull(Tch.timecard_type_id, 0) != 5 ) --'HRC'
          IF Object_id('tempdb..#tmp_batch_pcg_inserts') IS NOT NULL
            DROP TABLE #tmp_batch_pcg_inserts;

          WITH Tc_gross(timecard_day_id, pay_type_code, multiplier, timecard_gross_id, pay_units, calc_rate, pay_amount, actual_work, occupation_id, schedule_occupation_id)
               AS (
                  SELECT DISTINCT
                      Tcg.timecard_day_id,
                      Tcg.pay_type_code,
                      Tcg.multiplier,
                      Tcg.timecard_gross_id,
                      Tcg.pay_units,
                      Tcg.calc_rate,
                      Tcg.pay_amount,
                      0 AS actual_work,
                      Tcg.occupation_id,
                      Tcg.schedule_occupation_id
                  FROM   Capspay.Tc_Timecard_Header Tch
                             INNER JOIN Capspay.Tc_Timecard_Day Tcd
                                        ON Tcd.timecard_header_id = Tch.timecard_header_id
                                            AND Tcd.is_deleted = 0
                             INNER JOIN #tmp_gross_lines Tcg
                                        ON Tch.timecard_header_id = Tcg.timecard_header_id
                                            AND Tcd.timecard_day_id    = Tcg.timecard_day_id
                                            AND SUBSTRING(Tcg.pay_type_code, 1, 3) = 'FR-'
                                            AND Tcg.is_deleted = 0
                  WHERE  Tch.is_deleted = 0
                    AND ( @P_Batch_Id IS NULL OR Tch.batch_id = @P_Batch_Id )
                    AND ( @P_Timecard_Header_Id IS NULL OR Tch.timecard_header_id = @P_Timecard_Header_Id )
              ),
               Tcg_tot(timecard_header_id, timecard_day_id, tot_taxable, work_start_date, work_end_date, scheduleoccupation_id)
               AS (SELECT tch.timecard_header_id,
                          Tcg.timecard_day_id AS Timecard_day_id,
                          Sum(tcg.pay_amount) AS Tot_taxable,
                          Tcg.work_start_date,
                          Tcg.work_end_date AS Work_end_date,
                          Tcg.schedule_occupation_id AS Scheduleoccupation_id
                   FROM   Capspay.Tc_Timecard_Header tch
                          INNER JOIN #tmp_gross_lines tcg ON Tch.timecard_header_id = Tcg.timecard_header_id
                                                             AND Tcg.is_deleted = 0
                   WHERE  ( @P_Batch_Id IS NULL
                             OR Tch.batch_id = @P_Batch_Id )
                          AND ( @P_Timecard_Header_Id IS NULL
                                 OR @P_Timecard_Header_Id = Tch.timecard_header_id )
                          AND LEFT(COALESCE(Tcg.pay_type_code, ''), 3) != 'FR-'
                          AND Tcg.is_deleted = 0
                          AND Tcg.is_fringeable = 1
                   GROUP  BY tch.timecard_header_id,
                             Tcg.timecard_day_id,
                             Tcg.work_start_date,
                             Tcg.work_end_date,
                             Tcg.schedule_occupation_id),
               Tcg_rate(batch_id, timecard_header_id, timecard_day_id, contract_id, occupation_id, work_start_date, work_end_date, schedule_occupation_id, union_id, union_local_id, tk1_val, tk2_val, tk3_val, tk4_val, tk5_val, tk6_val, tk7_val, tk8_val, tk9_val, tk10_val, client_prod_job_num_id, pay_amount, tot_taxable, hourly_pay_rate, [percent], pension_hours, client_id, rownum)
               AS (SELECT Pb.batch_id,
                          Tch.timecard_header_id,
                          Tcd.timecard_day_id,
                          Isnull(Tcg.contract_id, tch.contract_id) AS Contract_id,
                          Tcd.occupation_id AS Occupation_id,
                          Min(Isnull(Tcg.work_start_date, Tcd.g_date)) AS Work_start_date,
                          Max(Isnull(Tcg.work_end_date, Tcd.g_date)) AS Work_end_date,
                          Tcg.schedule_occupation_id,
                          Tcg.union_id AS Union_id,
                          Isnull(Tcg.union_local_id, tch.union_local_id) AS Union_local_id,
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
                          COALESCE(Tcg.client_prod_job_num_id, Pb.client_prod_job_num_id, Proj.client_prod_job_num_id, NULL) AS Client_prod_job_num_id,
                          Sum(Tcg.pay_amount) AS Pay_amount,
                          Sum(Tot.tot_taxable) AS Tot_taxable,
                          Tcg.hourly_pay_rate AS Hourly_pay_rate,
                          Round(Sum(Tcg.pay_amount) / NULLIF(Sum(Tot.tot_taxable), 0), 8) AS [percent],
                          Round(Sum(Tcg.pension_hours) * Sum(Tcg.pay_amount) / NULLIF(Sum(Tot.tot_taxable), 0), 2) AS Pension_hours,
                          Proj.client_id AS Client_id,
                          Row_number()
                            OVER (
                              ORDER BY Pb.batch_id, Tch.timecard_header_id) AS Rownum
                   FROM   Tcg_tot tot
                          INNER JOIN Capspay.Tc_Timecard_Header tch ON Tch.timecard_header_id = Tot.timecard_header_id
                                                                       AND Tch.is_deleted = 0
                          INNER JOIN Capspay.Tc_Timecard_Day tcd ON Tcd.timecard_day_id = Tot.timecard_day_id
                                                                    AND Tcd.is_deleted = 0
                                                                    AND Tch.timecard_header_id = Tcd.timecard_header_id
                          INNER JOIN #tmp_gross_lines tcg ON Tot.timecard_header_id = Tcg.timecard_header_id
                                                             AND Tot.timecard_day_id = Tcg.timecard_day_id
                                                             AND Tcg.is_deleted = 0
                          INNER JOIN Capspay.Pa_Batch pb ON Pb.batch_id = Tch.batch_id
                          INNER JOIN Capspay.Cl_Project proj ON Pb.project_id = Proj.project_id
                   WHERE  Tcg.is_fringeable = 1
                          AND LEFT(COALESCE(Tcg.pay_type_code, ''), 3) != 'FR-'
                          AND Tcg.is_deleted = 0
                   GROUP  BY Pb.batch_id,
                             Tch.timecard_header_id,
                             Tcd.timecard_day_id,
                             Isnull(Tcg.contract_id, tch.contract_id),
                             Tcd.occupation_id,
                             Tcg.schedule_occupation_id,
                             Tcg.union_id,
                             Isnull(Tcg.union_local_id, tch.union_local_id),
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
                             COALESCE(Tcg.client_prod_job_num_id, Pb.client_prod_job_num_id, Proj.client_prod_job_num_id, NULL),
                             Tcg.hourly_pay_rate,
                             Proj.client_id),
               Tch_g_work_dates(minmaxidtimecardheader, mindate, maxdate)
               AS (SELECT Tch.timecard_header_id AS Minmaxidtimecardheader,
                          Min(Tcd.g_date) AS Mindate,
                          Max(Tcd.g_date) AS Maxdate
                   FROM   Capspay.Tc_Timecard_Header tch
                          INNER JOIN Capspay.Tc_Timecard_Day tcd ON Tch.timecard_header_id = Tcd.timecard_header_id
                                                                    AND Tcd.is_deleted = 0
                          INNER JOIN Capspay.Tc_Timecard_Type tc_type ON Tch.timecard_type_id = Tc_type.timecard_type_id
                                                                         AND Tc_type.is_deleted = 0
                   WHERE  ( @P_Batch_Id IS NULL
                             OR Tch.batch_id = @P_Batch_Id )
                          AND Tch.is_deleted = 0
                          AND Tc_type.timecard_type = '7DSAG'
                          AND Tch.rate_units = 'W'
                          AND ( @P_Timecard_Header_Id IS NULL
                                 OR Tch.timecard_header_id = @P_Timecard_Header_Id )
                   GROUP  BY Tch.timecard_header_id,
                             Tch.start_of_week)
          SELECT --pb.Batch_id,
          Tch.timecard_header_id,
          Tcd.timecard_day_id,
          Tcg.timecard_gross_id,
          NULL AS Timecard_expense_id,
          NULL AS Timecard_other_pay_id,
          --Proj.client_id,
          --Proj.project_id,
          --Cl_emp.eor_employee_id,
          Tch.project_employee_id,
          Rate.contract_id,
          Rate.union_id,
          Rate.union_local_id,
          Tch.hire_location_id,
          Tch.voucher_number,
          Tcd.location_id,
          Tcd.project_location_id,
          COALESCE(Rate.occupation_id, Occ.occupation_id) AS Occupation_id,
          COALESCE(tcg.schedule_occupation_id, Rate.schedule_occupation_id, Sched_occ.schedule_occupation_id, Tcd.schedule_occupation_id, Occ.schedule_occupation_id) AS Scheduleoccupation_id,
          Tcd.work_status,
          Tcd.g_work_zone,
          Tcd.g_is_on_prod,
          Sched_occ.occ_code,
          Sched_occ.[description] AS X_occ_description,
          Rate.pay_amount AS Pay_rate,
          Rate.hourly_pay_rate,
          Tcd.hourly_ot_rate,
          Tcd.g_guarantee_hours,
          CASE
            WHEN Tc_type.timecard_type = '7DSAG'
                 AND Tch.rate_units = 'W'
                 AND Tcg.pay_type_code IN( 'WEEK', 'PWEEK', 'WOT' ) THEN COALESCE(Minmax.mindate, Tcd.g_date)
            ELSE Rate.work_start_date --tcd.g_date 
          END AS X_work_start_date,
          CASE
            WHEN Tc_type.timecard_type = '7DSAG'
                 AND Tch.rate_units = 'W'
                 AND Tcg.pay_type_code IN( 'WEEK', 'PWEEK', 'WOT' ) THEN COALESCE(Minmax.maxdate, Tcd.g_date)
            ELSE Rate.work_end_date --tcd.g_date 
          END AS X_work_end_date,
          Tcd.g_grid_index AS Ggridindex,
          COALESCE(Occ.rate_units, Occ.rate_units) AS Rate_units,
          Tcd.g_work_day_num,
          Loc.loc_state AS Work_state,
          Rate.client_prod_job_num_id,
          CASE
            WHEN Cl_type.client_type = 'COMMERCIAL' THEN
              CASE
                WHEN COALESCE(Rate.tk1_val, '') > '' THEN COALESCE(( CASE
                                                                       WHEN ( Len(Rtrim(Ltrim(Rate.tk1_val))) < 3
                                                                              AND Len(Rtrim(Ltrim(Rate.tk1_val))) > 0 ) THEN RIGHT(Concat('0', Rate.tk1_val), 3)
                                                                       ELSE Rate.tk1_val
                                                                     END ), '')
                ELSE
                  CASE
                    WHEN COALESCE(Tcd.tk1_val, '') > '' THEN COALESCE(( CASE
                                                                          WHEN ( Len(Rtrim(Ltrim(Tcd.tk1_val))) < 3
                                                                                 AND Len(Rtrim(Ltrim(Tcd.tk1_val))) > 0 ) THEN RIGHT(Concat('0', Tcd.tk1_val), 3)
                                                                          ELSE Tcd.tk1_val
                                                                        END ), '')
                    ELSE COALESCE(( CASE
                                      WHEN ( Len(Rtrim(Ltrim(tch_tk.tk1_val))) < 3
                                             AND Len(Rtrim(Ltrim(tch_tk.tk1_val))) > 0 ) THEN RIGHT(Concat('0', tch_tk.tk1_val), 3)
                                      ELSE tch_tk.tk1_val
                                    END ), '')
                  END
              END
            ELSE
              CASE
                WHEN COALESCE(Rate.tk1_val, '') > '' THEN COALESCE(Rate.tk1_val, '')
                ELSE
                  CASE
                    WHEN COALESCE(Tcd.tk1_val, '') > '' THEN COALESCE(Tcd.tk1_val, '')
                    ELSE COALESCE(tch_tk.tk1_val, '')
                  END
              END
          END AS Tk1_val,
          CASE
            WHEN COALESCE(Rate.tk2_val, '') > '' THEN COALESCE(Rate.tk2_val, '')
            ELSE
              CASE
                WHEN COALESCE(Tcd.tk2_val, '') > '' THEN COALESCE(Tcd.tk2_val, '')
                ELSE COALESCE(tch_tk.tk2_val, '')
              END
          END AS Tk2_val,
          CASE
            WHEN COALESCE(Rate.tk3_val, '') > '' THEN COALESCE(Rate.tk3_val, '')
            ELSE
              CASE
                WHEN COALESCE(Tcd.tk3_val, '') > '' THEN COALESCE(Tcd.tk3_val, '')
                ELSE COALESCE(tch_tk.tk3_val, '')
              END
          END AS Tk3_val,
          CASE
            WHEN COALESCE(Rate.tk4_val, '') > '' THEN COALESCE(Rate.tk4_val, '')
            ELSE
              CASE
                WHEN COALESCE(Tcd.tk4_val, '') > '' THEN COALESCE(Tcd.tk4_val, '')
                ELSE COALESCE(tch_tk.tk4_val, '')
              END
          END AS Tk4_val,
          CASE
            WHEN COALESCE(Rate.tk5_val, '') > '' THEN COALESCE(Rate.tk5_val, '')
            ELSE
              CASE
                WHEN COALESCE(Tcd.tk5_val, '') > '' THEN COALESCE(Tcd.tk5_val, '')
                ELSE COALESCE(tch_tk.tk5_val, '')
              END
          END AS Tk5_val,
          CASE
            WHEN COALESCE(Rate.tk6_val, '') > '' THEN COALESCE(Rate.tk6_val, '')
            ELSE
              CASE
                WHEN COALESCE(Tcd.tk6_val, '') > '' THEN COALESCE(Tcd.tk6_val, '')
                ELSE COALESCE(tch_tk.tk6_val, '')
              END
          END AS Tk6_val,
          CASE
            WHEN COALESCE(Rate.tk7_val, '') > '' THEN COALESCE(Rate.tk7_val, '')
            ELSE
              CASE
                WHEN COALESCE(Tcd.tk7_val, '') > '' THEN COALESCE(Tcd.tk7_val, '')
                ELSE COALESCE(tch_tk.tk7_val, '')
              END
          END AS Tk7_val,
          CASE
            WHEN COALESCE(Rate.tk8_val, '') > '' THEN COALESCE(Rate.tk8_val, '')
            ELSE
              CASE
                WHEN COALESCE(Tcd.tk8_val, '') > '' THEN COALESCE(Tcd.tk8_val, '')
                ELSE COALESCE(tch_tk.tk8_val, '')
              END
          END AS Tk8_val,
          CASE
            WHEN COALESCE(Rate.tk9_val, '') > '' THEN COALESCE(Rate.tk9_val, '')
            ELSE
              CASE
                WHEN COALESCE(Tcd.tk9_val, '') > '' THEN COALESCE(Tcd.tk9_val, '')
                ELSE COALESCE(tch_tk.tk9_val, '')
              END
          END AS Tk9_val,
          CASE
            WHEN COALESCE(Rate.tk10_val, '') > '' THEN COALESCE(Rate.tk10_val, '')
            ELSE
              CASE
                WHEN COALESCE(Tcd.tk10_val, '') > '' THEN COALESCE(Tcd.tk10_val, '')
                ELSE COALESCE(tch_tk.tk10_val, '')
              END
          END AS Tk10_val,
          Tcg.pay_type_code,
          CASE
            WHEN Pt_mapping.pay_type_code IS NULL THEN '---'
            ELSE Pt_mapping.pay_type_code
          END AS Am_pay_code,
          Round(CASE
                  WHEN Tcg.pay_units != 0
                       AND Tcg.pay_type_code NOT LIKE 'FR-%' THEN Tcg.calc_rate
                  ELSE COALESCE(Tcg.pay_amount, 0.00)
                END * COALESCE(Rate.[percent], 0), 2) AS X_calc_pay_rate,
          Tcg.multiplier,
          Sum(CASE
                WHEN Tcg.pay_units != 0
                     AND Tcg.pay_type_code NOT LIKE 'FR-%' THEN Tcg.pay_units
                WHEN COALESCE(Tcg.timecard_gross_id, 0) = 0 THEN 0
                ELSE 1
              END) AS Pay_units,
          ROUND(SUM(ISNULL(Tcg.pay_amount, 0) * COALESCE(Rate.[percent], 0)), 2) AS pay_amount,
          Sum(CASE
                WHEN Tcg.actual_work = 1 THEN Isnull(Tcg.pay_units, 0)
                ELSE 0
              END) AS Actual_work_hours,
          1.00 AS Pension_hours,
          COALESCE(Pt_mapping.sort_order, 10) AS Sortorder,
          Pt.pay_type_id,
          CASE
            WHEN Tcg.multiplier BETWEEN 100 AND 8000 THEN Round(Tcg.multiplier / 100, 4)
            ELSE Pt.scale
          END AS Scale,
          CASE
            WHEN Tcd.g_work_zone = 'Distant' THEN
              CASE
                WHEN COALESCE(Scale_rate.distant_hourly_scale_rate, 0) > 0 THEN Scale_rate.distant_hourly_scale_rate
                WHEN Cl_type.client_type = 'COMMERCIAL' THEN COALESCE(Scale_rate.hourly_scale_rate, 0)
                ELSE 0.00
              END
            ELSE COALESCE(Scale_rate.hourly_scale_rate, 0)
          END AS Hourly_scale_rate,
          CASE
            WHEN COALESCE(Scale_rate.benefit_hourly_scale_rate, 0) > 0 THEN COALESCE(Scale_rate.benefit_hourly_scale_rate, 0)
            ELSE
              CASE
                WHEN Tcd.g_work_zone = 'Distant' THEN
                  CASE
                    WHEN COALESCE(Scale_rate.distant_hourly_scale_rate, 0) > 0 THEN Scale_rate.distant_hourly_scale_rate
                    WHEN Cl_type.client_type = 'COMMERCIAL' THEN COALESCE(Scale_rate.hourly_scale_rate, 0)
                    ELSE 0.00
                  END
                ELSE COALESCE(Scale_rate.hourly_scale_rate, 0)
              END
          END AS Benefit_hourly_scale_rate,
          0 AS Is_exp_sep_check,
          COALESCE(Proj_loc.geocode, Loc.geocode) AS Geocode,
          0 AS Is_deleted,
          0 AS Update_count,
          Getdate() AS Created_On,
          Getdate() AS Updated_On,
          @P_User_Id AS updated_by
          INTO   #tmp_batch_pcg_inserts
          FROM   Capspay.Tc_Timecard_Header tch
                 INNER JOIN Capspay.Pa_Batch pb ON Tch.batch_id = pb.batch_id
                                                   AND pb.is_deleted = 0
                                                   AND ( @P_Batch_Id IS NULL
                                                          OR Tch.batch_id = @P_Batch_Id )
                                                   AND ( @P_Timecard_Header_Id IS NULL
                                                          OR Tch.timecard_header_id = @P_Timecard_Header_Id )
                 LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON Tcha.Timecard_Header_Id = Tch.timecard_header_id
                                                                               AND Isnull(Tcha.is_negative_adjustment, 0) = 0
                                                                               AND ( @P_Timecard_Header_Id IS NOT NULL
                                                                                      OR Isnull(Tch.timecard_type_id, 0) != 5 )
                 INNER JOIN Capspay.Tc_Timecard_Day tcd ON Tch.timecard_header_id = Tcd.timecard_header_id
                                                           AND Tcd.is_deleted = 0
                 INNER JOIN Capspay.Em_Occupation occ ON Occ.occupation_id = Isnull(tcd.occupation_id, Tch.occupation_id)
                                                         AND occ.is_deleted = 0
                 INNER JOIN Tc_gross tcg ON Tcd.timecard_day_id = Tcg.timecard_day_id
                 INNER JOIN Capspay.Cl_Project proj ON Proj.project_id = pb.project_id
                                                       AND Proj.is_deleted = 0
                 LEFT JOIN Capspay.Su_Tracking_Key_Set tks ON Proj.tracking_key_set_id = Tks.tracking_key_set_id
                                                              AND Tks.is_deleted = 0
                 INNER JOIN Capspay.Cl_Client cl ON Cl.client_id = Proj.client_id
                                                    AND Cl.is_deleted = 0
                 INNER JOIN Capspay.Em_Project_Employee proj_emp ON Tch.project_employee_id = Proj_emp.project_employee_id
                                                                    AND Proj_emp.is_deleted = 0
                 --INNER JOIN      Capspay.Em_Employee cl_emp ON Cl_emp.employee_id = Proj_emp.employee_id
                 --                                              AND Cl_emp.is_deleted = 0
                 INNER JOIN Capspay.Hg_Schedule sched ON Proj_emp.schedule_id = Sched.schedule_id
                                                         AND 0 = Sched.is_deleted
                 LEFT JOIN Capspay.Su_Location loc ON Isnull(Tcd.location_id, tch.Location_Id) = Loc.location_id
                                                      AND 0 = Loc.is_deleted
                 LEFT JOIN Capspay.Cl_Project_Location proj_loc ON Isnull(Tcd.location_id, tch.Location_Id) = Proj_loc.location_id
                                                                   AND Proj.project_id = Proj_loc.project_id
                                                                   AND 0 = Proj_loc.is_deleted
                                                                   AND ( COALESCE(Tcd.project_location_id, Tch.project_location_id, '') = ''
                                                                          OR Proj_loc.project_location_id = COALESCE(Tcd.project_location_id, Tch.project_location_id) )
                 INNER JOIN Tcg_rate rate
                            ON Tcd.timecard_header_id = rate.timecard_header_id
                                AND Tcd.timecard_day_id    = rate.timecard_day_id
                                AND rate.occupation_id     = tcg.occupation_id
                                -- optional (safer if rate has multiple sched occs for same occupation)
                                AND (
                                   rate.schedule_occupation_id = tcg.schedule_occupation_id
                                       OR (rate.schedule_occupation_id IS NULL AND tcg.schedule_occupation_id IS NULL)
                                   )
                 LEFT JOIN Capspay.Hg_Schedule_Occupation sched_occ ON Sched_occ.schedule_occupation_id = COALESCE(Rate.schedule_occupation_id, Tcd.schedule_occupation_id, Occ.schedule_occupation_id)
                 INNER JOIN Capspay.Hg_Union_Contract un_cont ON Sched.union_contract_id = Un_cont.union_contract_id
                                                                 AND 0 = Un_cont.is_deleted
                 INNER JOIN Capspay.Hg_Contract cont ON Cont.contract_id = Un_cont.contract_id
                                                        AND 0 = Cont.is_deleted
                 INNER JOIN Capspay.Ax_Union_Local un ON un.union_local_id = un_cont.union_local_id
                                                         AND un.is_deleted = 0
                 LEFT OUTER JOIN Capspay.Eo_Eor_Employee emp ON tch.eor_employee_id = Emp.eor_employee_id
                                                                AND Emp.is_deleted = 0
                 LEFT OUTER JOIN Capspay.Aa_Employee_Type emp_type ON Emp_type.employee_type_id = Emp.employee_type_id
                 LEFT OUTER JOIN Capspay.Su_Paytype_Mapping pt_mapping ON Pt_mapping.gross_mapping_id = (SELECT TOP 1 gross_mapping_id
                                                                                                         FROM   Capspay.Su_Paytype_Mapping gm
                                                                                                         WHERE  Gm.g_mult = Tcg.multiplier
                                                                                                                AND Gm.is_deleted = 0
                                                                                                                AND ( Gm.htg_pay_code = '*'
                                                                                                                       OR Gm.htg_pay_code = Tcg.pay_type_code )
                                                                                                                AND ( Gm.day_number IS NULL
                                                                                                                       OR ( Gm.day_number = '5'
                                                                                                                            AND Tcd.g_work_day_num < 6 )
                                                                                                                       OR ( Gm.day_number = '6'
                                                                                                                            AND Tcd.g_work_day_num = 6 )
                                                                                                                       OR ( Gm.day_number = '7'
                                                                                                                            AND Tcd.g_work_day_num = 7 ) )
                                                                                                                AND ( Gm.work_status_desc IS NULL
                                                                                                                       OR Gm.work_status_desc = Tcd.work_status )
                                                                                                                AND ( Gm.contract_id IS NULL
                                                                                                                       OR Gm.contract_id = Cont.contract_id )
                                                                                                                AND ( Gm.union_contract_id IS NULL
                                                                                                                       OR Gm.union_contract_id = Un_cont.union_contract_id )
                                                                                                                AND ( Gm.schedule_id IS NULL
                                                                                                                       OR Gm.schedule_id = Sched.schedule_id )
                                                                                                                AND ( Gm.schedule_occupation_id IS NULL
                                                                                                                       OR Gm.schedule_occupation_id = Sched_occ.schedule_occupation_id )
                                                                                                                AND ( Gm.incl_gold_hrs_in_weekly_gty IS NULL
                                                                                                                       OR Gm.incl_gold_hrs_in_weekly_gty <= ' '
                                                                                                                       OR ( Gm.incl_gold_hrs_in_weekly_gty = 'Y'
                                                                                                                            AND Cl.incl_gold_hrs_in_weekly_gty = 1 )
                                                                                                                       OR ( Gm.incl_gold_hrs_in_weekly_gty = 'N'
                                                                                                                            AND Cl.incl_gold_hrs_in_weekly_gty = 0 ) )
                                                                                                         ORDER  BY CASE
                                                                                                                     WHEN Gm.htg_pay_code != '*' THEN not_null_count + 2000000
                                                                                                                     ELSE not_null_count
                                                                                                                   END DESC,
                                                                                                                   sort_order DESC)
                 LEFT OUTER JOIN Tch_g_work_dates minmax ON Minmax.minmaxidtimecardheader = Tch.timecard_header_id
                                                            AND ( Tcd.g_date = Minmax.mindate
                                                                   OR Tcd.g_date = Minmax.maxdate )
                 LEFT JOIN Capspay.Pr_Pay_Type pt ON Pt.pay_type = Iif(Pt_mapping.pay_type_code IS NULL, '---', Pt_mapping.pay_type_code)
                                                     AND Pt.is_deleted = 0
                 LEFT OUTER JOIN Capspay.Hg_Scale_Rate scale_rate ON Scale_rate.is_deleted = 0
                                                                     AND Scale_rate.schedule_occupation_id = Sched_occ.schedule_occupation_id
                                                                     AND ( Scale_rate.scale_rate_id = (SELECT TOP 1 scale_rate_id
                                                                                                       FROM   Capspay.Hg_Scale_Rate dr
                                                                                                              LEFT OUTER JOIN Capspay.Hg_Contract_Type icont_type ON Dr.contract_type_id = Icont_type.contract_type_id
                                                                                                       WHERE  Dr.schedule_occupation_id = Scale_rate.schedule_occupation_id
                                                                                                              AND ( Dr.contract_type_id = Proj.contract_type_id
                                                                                                                     OR COALESCE(Dr.contract_type_id, '') = '' )
                                                                                                              AND Tcd.g_date >= Dr.effective_date
                                                                                                       ORDER  BY Icont_type.contract_type DESC,
                                                                                                                 Dr.effective_date DESC) )
                 LEFT OUTER JOIN Capspay.Tc_Timecard_Type tc_type ON Tc_type.timecard_type_id = Tch.timecard_type_id
                                                                     AND Tc_type.is_deleted = 0
                 LEFT OUTER JOIN Capspay.Cl_Client_Type cl_type ON Cl_type.client_type_id = Cl.client_type_id
                                                                   AND Cl_type.is_deleted = 0
                 LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Tk tch_tk ON tch_tk.timecard_header_id = tch.timecard_header_id
                                                                         AND tch_tk.is_deleted = 0
          WHERE  ( @P_Batch_Id IS NULL
                    OR Tch.batch_id = @P_Batch_Id )
                 AND Tch.is_deleted = 0
                 AND ( @P_Timecard_Header_Id IS NULL
                        OR Tch.timecard_header_id = @P_Timecard_Header_Id )
          GROUP  BY
          --pb.Batch_id,
          Tch.timecard_header_id,
          Tcd.timecard_day_id,
          Tcg.timecard_gross_id,
          --Proj.client_id,
          --Proj.project_id,
          --Cl_emp.eor_employee_id,
          Tch.project_employee_id,
          Rate.contract_id,
          Rate.union_id,
          Rate.union_local_id,
          Tch.hire_location_id,
          Tch.voucher_number,
          Tcd.location_id,
          Tcd.project_location_id,
          COALESCE(Rate.occupation_id, Occ.occupation_id),
          COALESCE(tcg.schedule_occupation_id, Rate.schedule_occupation_id, Sched_occ.schedule_occupation_id, Tcd.schedule_occupation_id, Occ.schedule_occupation_id),
          Tcd.work_status,
          Tcd.g_work_zone,
          Tcd.g_is_on_prod,
          Sched_occ.occ_code,
          Sched_occ.[description],
          Rate.pay_amount,
          Rate.hourly_pay_rate,
          Tcd.hourly_ot_rate,
          Tcd.g_guarantee_hours,
          CASE
            WHEN Tc_type.timecard_type = '7DSAG'
                 AND Tch.rate_units = 'W'
                 AND Tcg.pay_type_code IN( 'WEEK', 'PWEEK', 'WOT' ) THEN COALESCE(Minmax.mindate, Tcd.g_date)
            ELSE Rate.work_start_date --tcd.g_date 
          END,
          CASE
            WHEN Tc_type.timecard_type = '7DSAG'
                 AND Tch.rate_units = 'W'
                 AND Tcg.pay_type_code IN( 'WEEK', 'PWEEK', 'WOT' ) THEN COALESCE(Minmax.maxdate, Tcd.g_date)
            ELSE Rate.work_end_date --tcd.g_date 
          END,
          Tcd.g_grid_index,
          COALESCE(Occ.rate_units, Occ.rate_units),
          Tcd.g_work_day_num,
          Loc.loc_state,
          Rate.client_prod_job_num_id,
          CASE
            WHEN Cl_type.client_type = 'COMMERCIAL' THEN
              CASE
                WHEN COALESCE(Rate.tk1_val, '') > '' THEN COALESCE(( CASE
                                                                       WHEN ( Len(Rtrim(Ltrim(Rate.tk1_val))) < 3
                                                                              AND Len(Rtrim(Ltrim(Rate.tk1_val))) > 0 ) THEN RIGHT(Concat('0', Rate.tk1_val), 3)
                                                                       ELSE Rate.tk1_val
                                                                     END ), '')
                ELSE
                  CASE
                    WHEN COALESCE(Tcd.tk1_val, '') > '' THEN COALESCE(( CASE
                                                                          WHEN ( Len(Rtrim(Ltrim(Tcd.tk1_val))) < 3
                                                                                 AND Len(Rtrim(Ltrim(Tcd.tk1_val))) > 0 ) THEN RIGHT(Concat('0', Tcd.tk1_val), 3)
                                                                          ELSE Tcd.tk1_val
                                                                        END ), '')
                    ELSE COALESCE(( CASE
                                      WHEN ( Len(Rtrim(Ltrim(tch_tk.tk1_val))) < 3
                                             AND Len(Rtrim(Ltrim(tch_tk.tk1_val))) > 0 ) THEN RIGHT(Concat('0', tch_tk.tk1_val), 3)
                                      ELSE tch_tk.tk1_val
                                    END ), '')
                  END
              END
            ELSE
              CASE
                WHEN COALESCE(Rate.tk1_val, '') > '' THEN COALESCE(Rate.tk1_val, '')
                ELSE
                  CASE
                    WHEN COALESCE(Tcd.tk1_val, '') > '' THEN COALESCE(Tcd.tk1_val, '')
                    ELSE COALESCE(tch_tk.tk1_val, '')
                  END
              END
          END,
          CASE
            WHEN COALESCE(Rate.tk2_val, '') > '' THEN COALESCE(Rate.tk2_val, '')
            ELSE
              CASE
                WHEN COALESCE(Tcd.tk2_val, '') > '' THEN COALESCE(Tcd.tk2_val, '')
                ELSE COALESCE(tch_tk.tk2_val, '')
              END
          END,
          CASE
            WHEN COALESCE(Rate.tk3_val, '') > '' THEN COALESCE(Rate.tk3_val, '')
            ELSE
              CASE
                WHEN COALESCE(Tcd.tk3_val, '') > '' THEN COALESCE(Tcd.tk3_val, '')
                ELSE COALESCE(tch_tk.tk3_val, '')
              END
          END,
          CASE
            WHEN COALESCE(Rate.tk4_val, '') > '' THEN COALESCE(Rate.tk4_val, '')
            ELSE
              CASE
                WHEN COALESCE(Tcd.tk4_val, '') > '' THEN COALESCE(Tcd.tk4_val, '')
                ELSE COALESCE(tch_tk.tk4_val, '')
              END
          END,
          CASE
            WHEN COALESCE(Rate.tk5_val, '') > '' THEN COALESCE(Rate.tk5_val, '')
            ELSE
              CASE
                WHEN COALESCE(Tcd.tk5_val, '') > '' THEN COALESCE(Tcd.tk5_val, '')
                ELSE COALESCE(tch_tk.tk5_val, '')
              END
          END,
          CASE
            WHEN COALESCE(Rate.tk6_val, '') > '' THEN COALESCE(Rate.tk6_val, '')
            ELSE
              CASE
                WHEN COALESCE(Tcd.tk6_val, '') > '' THEN COALESCE(Tcd.tk6_val, '')
                ELSE COALESCE(tch_tk.tk6_val, '')
              END
          END,
          CASE
            WHEN COALESCE(Rate.tk7_val, '') > '' THEN COALESCE(Rate.tk7_val, '')
            ELSE
              CASE
                WHEN COALESCE(Tcd.tk7_val, '') > '' THEN COALESCE(Tcd.tk7_val, '')
                ELSE COALESCE(tch_tk.tk7_val, '')
              END
          END,
          CASE
            WHEN COALESCE(Rate.tk8_val, '') > '' THEN COALESCE(Rate.tk8_val, '')
            ELSE
              CASE
                WHEN COALESCE(Tcd.tk8_val, '') > '' THEN COALESCE(Tcd.tk8_val, '')
                ELSE COALESCE(tch_tk.tk8_val, '')
              END
          END,
          CASE
            WHEN COALESCE(Rate.tk9_val, '') > '' THEN COALESCE(Rate.tk9_val, '')
            ELSE
              CASE
                WHEN COALESCE(Tcd.tk9_val, '') > '' THEN COALESCE(Tcd.tk9_val, '')
                ELSE COALESCE(tch_tk.tk9_val, '')
              END
          END,
          CASE
            WHEN COALESCE(Rate.tk10_val, '') > '' THEN COALESCE(Rate.tk10_val, '')
            ELSE
              CASE
                WHEN COALESCE(Tcd.tk10_val, '') > '' THEN COALESCE(Tcd.tk10_val, '')
                ELSE COALESCE(tch_tk.tk10_val, '')
              END
          END,
          Tcg.pay_type_code,
          CASE
            WHEN Pt_mapping.pay_type_code IS NULL THEN '---'
            ELSE Pt_mapping.pay_type_code
          END,
          Round(CASE
                  WHEN Tcg.pay_units != 0
                       AND Tcg.pay_type_code NOT LIKE 'FR-%' THEN Tcg.calc_rate
                  ELSE COALESCE(Tcg.pay_amount, 0.00)
                END * COALESCE(Rate.[percent], 0), 2),
          Tcg.multiplier,
          COALESCE(Pt_mapping.sort_order, 10),
          Pt.pay_type_id,
          CASE
            WHEN Tcg.multiplier BETWEEN 100 AND 8000 THEN Round(Tcg.multiplier / 100, 4)
            ELSE Pt.scale
          END,
          CASE
            WHEN Tcd.g_work_zone = 'Distant' THEN
              CASE
                WHEN COALESCE(Scale_rate.distant_hourly_scale_rate, 0) > 0 THEN Scale_rate.distant_hourly_scale_rate
                WHEN Cl_type.client_type = 'COMMERCIAL' THEN COALESCE(Scale_rate.hourly_scale_rate, 0)
                ELSE 0.00
              END
            ELSE COALESCE(Scale_rate.hourly_scale_rate, 0)
          END,
          CASE
            WHEN COALESCE(Scale_rate.benefit_hourly_scale_rate, 0) > 0 THEN COALESCE(Scale_rate.benefit_hourly_scale_rate, 0)
            ELSE
              CASE
                WHEN Tcd.g_work_zone = 'Distant' THEN
                  CASE
                    WHEN COALESCE(Scale_rate.distant_hourly_scale_rate, 0) > 0 THEN Scale_rate.distant_hourly_scale_rate
                    WHEN Cl_type.client_type = 'COMMERCIAL' THEN COALESCE(Scale_rate.hourly_scale_rate, 0)
                    ELSE 0.00
                  END
                ELSE COALESCE(Scale_rate.hourly_scale_rate, 0)
              END
          END,
          COALESCE(Proj_loc.geocode, Loc.geocode)

          --
          -- Now remap the tracking keys according to the client fringe mapping rules
          --
          IF Object_id('tempdb..#tmp_timecard_gross_remap') IS NOT NULL
            DROP TABLE #tmp_timecard_gross_remap

          SELECT Tcg.timecard_gross_id,
                 COALESCE(Tcg.tk1_val, '') AS Tk1_val_orig,
                 CASE
                   WHEN COALESCE(Tcg.tk1_val, '') = '' THEN COALESCE(Tcg.tk1_val, '')
                   WHEN Frm.map_type = 'Set' THEN Frm.tk1_val
                   WHEN Frm.map_type = 'Mask' THEN Capspay.Fn_mask_tk(COALESCE(Tcg.tk1_val, ''), Frm.tk1_val)
                   ELSE COALESCE(Tcg.tk1_val, '')
                 END AS Tk1_val,
                 CASE
                   WHEN COALESCE(Tcg.tk2_val, '') = '' THEN COALESCE(Tcg.tk2_val, '')
                   WHEN Frm.map_type = 'Set' THEN Frm.tk2_val
                   WHEN Frm.map_type = 'Mask' THEN Capspay.Fn_mask_tk(COALESCE(Tcg.tk2_val, ''), Frm.tk2_val)
                   ELSE COALESCE(Tcg.tk2_val, '')
                 END AS Tk2_val,
                 CASE
                   WHEN COALESCE(Tcg.tk3_val, '') = '' THEN COALESCE(Tcg.tk3_val, '')
                   WHEN Frm.map_type = 'Set' THEN Frm.tk3_val
                   WHEN Frm.map_type = 'Mask' THEN Capspay.Fn_mask_tk(COALESCE(Tcg.tk3_val, ''), Frm.tk3_val)
                   ELSE COALESCE(Tcg.tk3_val, '')
                 END AS Tk3_val,
                 CASE
                   WHEN COALESCE(Tcg.tk4_val, '') = '' THEN COALESCE(Tcg.tk4_val, '')
                   WHEN Frm.map_type = 'Set' THEN Frm.tk4_val
                   WHEN Frm.map_type = 'Mask' THEN Capspay.Fn_mask_tk(COALESCE(Tcg.tk4_val, ''), Frm.tk4_val)
                   ELSE COALESCE(Tcg.tk4_val, '')
                 END AS Tk4_val,
                 CASE
                   WHEN COALESCE(Tcg.tk5_val, '') = '' THEN COALESCE(Tcg.tk5_val, '')
                   WHEN Frm.map_type = 'Set' THEN Frm.tk5_val
                   WHEN Frm.map_type = 'Mask' THEN Capspay.Fn_mask_tk(COALESCE(Tcg.tk5_val, ''), Frm.tk5_val)
                   ELSE COALESCE(Tcg.tk5_val, '')
                 END AS Tk5_val,
                 CASE
                   WHEN COALESCE(Tcg.tk6_val, '') = '' THEN COALESCE(Tcg.tk6_val, '')
                   WHEN Frm.map_type = 'Set' THEN Frm.tk6_val
                   WHEN Frm.map_type = 'Mask' THEN Capspay.Fn_mask_tk(COALESCE(Tcg.tk6_val, ''), Frm.tk6_val)
                   ELSE COALESCE(Tcg.tk6_val, '')
                 END AS Tk6_val,
                 CASE
                   WHEN COALESCE(Tcg.tk7_val, '') = '' THEN COALESCE(Tcg.tk7_val, '')
                   WHEN Frm.map_type = 'Set' THEN Frm.tk7_val
                   WHEN Frm.map_type = 'Mask' THEN Capspay.Fn_mask_tk(COALESCE(Tcg.tk7_val, ''), Frm.tk7_val)
                   ELSE COALESCE(Tcg.tk7_val, '')
                 END AS Tk7_val,
                 CASE
                   WHEN COALESCE(Tcg.tk8_val, '') = '' THEN COALESCE(Tcg.tk8_val, '')
                   WHEN Frm.map_type = 'Set' THEN Frm.tk8_val
                   WHEN Frm.map_type = 'Mask' THEN Capspay.Fn_mask_tk(COALESCE(Tcg.tk8_val, ''), Frm.tk8_val)
                   ELSE COALESCE(Tcg.tk8_val, '')
                 END AS Tk8_val,
                 CASE
                   WHEN COALESCE(Tcg.tk9_val, '') = '' THEN COALESCE(Tcg.tk9_val, '')
                   WHEN Frm.map_type = 'Set' THEN Frm.tk9_val
                   WHEN Frm.map_type = 'Mask' THEN Capspay.Fn_mask_tk(COALESCE(Tcg.tk9_val, ''), Frm.tk9_val)
                   ELSE COALESCE(Tcg.tk9_val, '')
                 END AS Tk9_val,
                 CASE
                   WHEN COALESCE(Tcg.tk10_val, '') = '' THEN COALESCE(Tcg.tk10_val, '')
                   WHEN Frm.map_type = 'Set' THEN Frm.tk10_val
                   WHEN Frm.map_type = 'Mask' THEN Capspay.Fn_mask_tk(COALESCE(Tcg.tk10_val, ''), Frm.tk10_val)
                   ELSE COALESCE(Tcg.tk10_val, '')
                 END AS Tk10_val
          INTO   #tmp_timecard_gross_remap
          FROM   #tmp_batch_pcg_inserts tcg
                 INNER JOIN Capspay.Tc_Timecard_Header tch ON Tch.timecard_header_id = Tcg.timecard_header_id
                                                              AND Tcg.is_deleted = 0
                                                              AND Tch.is_deleted = 0
                 INNER JOIN Capspay.Pa_Batch pb ON Tch.batch_id = Pb.batch_id
                                                   AND Pb.is_deleted = 0
                 INNER JOIN Capspay.Cl_Project proj ON Pb.project_id = Proj.project_id
                                                       AND Proj.is_deleted = 0
                 INNER JOIN Capspay.Tc_Fringe tcf ON Tcf.timecard_day_id = Tcg.timecard_day_id
                                                     AND Tcf.is_deleted = 0
                 INNER JOIN Capspay.Fr_Fringe_Line frl ON Frl.fr_fringe_line_id = Tcf.fr_fringe_line_id
                                                          AND Frl.is_pay_to_employee = 1
                                                          AND Frl.pay_type_code = Tcg.pay_type_code
                                                          AND Frl.is_deleted = 0
                 INNER JOIN Capspay.Fr_Fringe_Mapping frm ON Frm.fr_fringe_type_id = Frl.fr_fringe_type_id
                                                             AND Frm.fr_fringe_rule_id = Frl.fr_fringe_rule_id
                                                             AND Frm.client_id = Proj.client_id
                                                             AND Frm.is_deleted = 0
          WHERE  ( Frm.day_keys = 'all'
                    OR ( Tcg.tk1_val BETWEEN Frm.tk1_from AND Frm.tk1_to
                         AND ( Frm.tk2_to <= ''
                                OR Tcg.tk2_val BETWEEN Frm.tk2_from AND Frm.tk2_to )
                         AND ( Frm.tk3_to <= ''
                                OR Tcg.tk3_val BETWEEN Frm.tk3_from AND Frm.tk3_to )
                         AND ( Frm.tk4_to <= ''
                                OR Tcg.tk4_val BETWEEN Frm.tk4_from AND Frm.tk4_to )
                         AND ( Frm.tk5_to <= ''
                                OR Tcg.tk5_val BETWEEN Frm.tk5_from AND Frm.tk5_to )
                         AND ( COALESCE(Frm.tk6_to, '') <= ''
                                OR COALESCE(Tcg.tk6_val, '') BETWEEN COALESCE(Frm.tk6_from, '') AND COALESCE(Frm.tk6_to, '') )
                         AND ( COALESCE(Frm.tk7_to, '') <= ''
                                OR COALESCE(Tcg.tk7_val, '') BETWEEN COALESCE(Frm.tk7_from, '') AND COALESCE(Frm.tk7_to, '') )
                         AND ( COALESCE(Frm.tk8_to, '') <= ''
                                OR COALESCE(Tcg.tk8_val, '') BETWEEN COALESCE(Frm.tk8_from, '') AND COALESCE(Frm.tk8_to, '') )
                         AND ( COALESCE(Frm.tk9_to, '') <= ''
                                OR COALESCE(Tcg.tk9_val, '') BETWEEN COALESCE(Frm.tk9_from, '') AND COALESCE(Frm.tk9_to, '') )
                         AND ( COALESCE(Frm.tk10_to, '') <= ''
                                OR COALESCE(Tcg.tk10_val, '') BETWEEN COALESCE(Frm.tk10_from, '') AND COALESCE(Frm.tk10_to, '') ) ) )

          UPDATE #tmp_batch_pcg_inserts
          SET    tk1_val = Zz.tk1_val,
                 tk2_val = Zz.tk2_val,
                 tk3_val = Zz.tk3_val,
                 tk4_val = Zz.tk4_val,
                 tk5_val = Zz.tk5_val,
                 tk6_val = Zz.tk6_val,
                 tk7_val = Zz.tk7_val,
                 tk8_val = Zz.tk8_val,
                 tk9_val = Zz.tk9_val,
                 tk10_val = Zz.tk10_val
          FROM   #tmp_batch_pcg_inserts tcg
                 INNER JOIN #tmp_timecard_gross_remap zz ON Tcg.timecard_gross_id = Zz.timecard_gross_id
                                                            AND Tcg.tk1_val = Zz.tk1_val_orig

          IF Object_id('tempdb..#tmp_timecard_gross_remap') IS NOT NULL
            DROP TABLE #tmp_timecard_gross_remap

          UPDATE Capspay.Tc_Timecard_Gross
          SET    tk1_val = t1.tk1_val,
                 tk2_val = t1.tk2_val,
                 tk3_val = t1.tk3_val,
                 tk4_val = t1.tk4_val,
                 tk5_val = t1.tk5_val,
                 tk6_val = t1.tk6_val,
                 tk7_val = t1.tk7_val,
                 tk8_val = t1.tk8_val,
                 tk9_val = t1.tk9_val,
                 tk10_val = t1.tk10_val,
                 pay_type_code = t1.pay_type_code,
                 pay_type = T2.pay_type,
                 g_calc_pay_rate = x_calc_pay_rate,
                 g_mult = t1.multiplier,
                 g_hours = t1.pay_units,
                 g_gross = t1.pay_amount,
                 actual_work_hours = t1.actual_work_hours,
                 g_pension_hours = t1.pension_hours,
                 is_compable = T2.is_compable,
                 is_holidayable = t2.is_holiday,
                 is_vacationable = t2.is_vacation,
                 is_taxable = T2.is_taxable,
                 --pension_hours = t1.pension_hours,
                 schedule_occupation_id = t1.scheduleoccupation_id,
                 update_count = t1.update_count + 1,
                 updated_on = Getdate(),
                 updated_by = @P_User_Id,
                 hourly_scale_rate = t1.hourly_scale_rate,
                 benefit_hourly_scale_rate = t1.benefit_hourly_scale_rate,
                 pay_type_id = T2.pay_type_id,
                 scale = t1.scale,
                 work_state = t1.work_state,
                 --actual_work_hours = t1.actual_work_hours,
                 sort_order = t1.sortorder,
                 --is_multiple = t1.is_multiple,
                 --is_usage = t1.is_usage,
                 exp_mask = T2.exp_mask,
                 --exp_mask_corp = t1.exp_mask_corp,
                 --is_commissionable = t1.is_commissionable,
                 --is_expense = t1.is_expense,
                 --is_feesable = t1.is_feesable,
                 --is_misc = t1.is_misc,
                 --is_other_pay = t1.is_other_pay,
                 --is_supplemental_pay = t1.is_supplemental_pay,
                 rev_mask = T2.rev_mask,
                 client_prod_job_num_id = t1.client_prod_job_num_id,
                 voucher_number = t1.voucher_number,
                 work_zone = t1.g_work_zone,
                 work_status = t1.work_status,
                 work_day_num = t1.g_work_day_num,
                 is_on_prod = t1.g_is_on_prod,
                 work_start_date = t1.x_work_start_date,
                 work_end_date = t1.x_work_end_date,
                 pay_rate = t1.pay_rate,
                 hourly_pay_rate = t1.hourly_pay_rate,
                 hourly_ot_rate = t1.hourly_ot_rate,
                 geocode = t1.geocode,
                 project_employee_id = t1.project_employee_id,
                 contract_id = t1.contract_id,
                 union_local_id = t1.union_local_id,
                 union_id = t1.union_id,
                 project_location_id = t1.project_location_id
          FROM   #tmp_batch_pcg_inserts t1
                 JOIN CapsPay.tc_timecard_gross tcg ON t1.timecard_gross_id = tcg.timecard_gross_id
                                                       AND tcg.is_deleted = 0
                 LEFT JOIN Capspay.Pr_Pay_Type t2 ON T1.pay_type_id = T2.pay_type_id
                                                     AND T2.is_deleted = 0
          WHERE  Substring(Tcg.pay_type_code, 1, 3) != 'FR-'

          UPDATE Capspay.Tc_Timecard_Gross
          SET    tk1_val = t1.tk1_val,
                 tk2_val = t1.tk2_val,
                 tk3_val = t1.tk3_val,
                 tk4_val = t1.tk4_val,
                 tk5_val = t1.tk5_val,
                 tk6_val = t1.tk6_val,
                 tk7_val = t1.tk7_val,
                 tk8_val = t1.tk8_val,
                 tk9_val = t1.tk9_val,
                 tk10_val = t1.tk10_val,
                 pay_type_code = t1.pay_type_code,
                 pay_type = T2.pay_type,
                 --g_calc_pay_rate = x_calc_pay_rate,
                 --g_mult = t1.multiplier,
                 --g_hours = t1.pay_units,
                 --g_gross = t1.pay_amount,
                 --actual_work_hours = t1.actual_work_hours,
                 --g_pension_hours = t1.pension_hours,
                 is_compable = T2.is_compable,
                 is_holidayable = t2.is_holiday,
                 is_vacationable = t2.is_vacation,
                 is_taxable = T2.is_taxable,
                 --pension_hours = t1.pension_hours,
                 schedule_occupation_id = t1.scheduleoccupation_id,
                 update_count = t1.update_count + 1,
                 updated_on = GETDATE(),
                 updated_by = @P_User_Id,
                 --hourly_scale_rate = t1.hourly_scale_rate,
                 --benefit_hourly_scale_rate = t1.benefit_hourly_scale_rate,
                 pay_type_id = T2.pay_type_id,
                 --scale = t1.scale,
                 work_state = t1.work_state,
                 --actual_work_hours = t1.actual_work_hours,
                 sort_order = t1.sortorder,
                 --is_multiple = t1.is_multiple,
                 --is_usage = t1.is_usage,
                 exp_mask = T2.exp_mask,
                 --exp_mask_corp = t1.exp_mask_corp,
                 --is_commissionable = t1.is_commissionable,
                 --is_expense = t1.is_expense,
                 --is_feesable = t1.is_feesable,
                 --is_misc = t1.is_misc,
                 --is_other_pay = t1.is_other_pay,
                 --is_supplemental_pay = t1.is_supplemental_pay,
                 rev_mask = T2.rev_mask,
                 client_prod_job_num_id = t1.client_prod_job_num_id,
                 voucher_number = t1.voucher_number,
                 work_zone = t1.g_work_zone,
                 work_status = t1.work_status,
                 work_day_num = t1.g_work_day_num,
                 is_on_prod = t1.g_is_on_prod,
                 work_start_date = t1.x_work_start_date,
                 work_end_date = t1.x_work_end_date,
                 --pay_rate = t1.pay_rate,
                 --hourly_pay_rate = t1.hourly_pay_rate,
                 --hourly_ot_rate = t1.hourly_ot_rate,
                 geocode = t1.geocode,
                 project_employee_id = t1.project_employee_id,
                 contract_id = t1.contract_id,
                 union_local_id = t1.union_local_id,
                 union_id = t1.union_id,
                 project_location_id = t1.project_location_id
          FROM   #tmp_batch_pcg_inserts t1
                 JOIN CapsPay.tc_timecard_gross tcg ON t1.timecard_gross_id = tcg.timecard_gross_id
                                                       AND tcg.is_deleted = 0
                 LEFT JOIN Capspay.Pr_Pay_Type t2 ON T1.pay_type_id = T2.pay_type_id
                                                     AND T2.is_deleted = 0
          WHERE  SUBSTRING(Tcg.pay_type_code, 1, 3) = 'FR-'

          EXEC Capspay.[Usp_htg_update_gross_line_pay_type_flags]
            @P_Timecard_Header_Id,
            @P_Batch_Id
      END TRY

      BEGIN CATCH
          THROW;
      END CATCH

      ----------------------------------------------------------------------------------------------------
      -- Drop Temp tables
      IF OBJECT_ID('tempdb..#tmp_gross_lines') IS NOT NULL
        DROP TABLE #tmp_gross_lines

      IF OBJECT_ID('tempdb..#tmp_batch_pcg_deletes') IS NOT NULL
        DROP TABLE #tmp_batch_pcg_deletes

      IF OBJECT_ID('tempdb..#tmp_batch_pcg_inserts') IS NOT NULL
        DROP TABLE #tmp_batch_pcg_inserts

      IF OBJECT_ID('tempdb..#tmp_timecard_gross_remap') IS NOT NULL
        DROP TABLE #tmp_timecard_gross_remap
  ----------------------------------------------------------------------------------------------------
  END


GO


