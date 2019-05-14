SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON

GO

CREATE PROCEDURE [CapsPay].[usp_htg_get_fringe_rule_list] @P_Timecard_Header_Id BIGINT,
                                                          @P_Pass               INT,--1 - Is_Pay_to_Employee, 2 - Is_Bill_to_client
                                                          @P_Accrual            INT
AS
  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      BEGIN TRY
          IF @P_Timecard_Header_Id IS NULL
              OR @P_Pass = 0
            RETURN;

          DECLARE @V_Client_Id INT = (SELECT DISTINCT
                    client_id
             FROM   Capspay.Vw_Tch_To_Client_Keys
             WHERE  timecard_header_id = @P_Timecard_Header_Id)

          IF OBJECT_ID('tempdb..#tmp_gross_lines') IS NOT NULL
            DROP TABLE #tmp_gross_lines

          IF OBJECT_ID('tempdb..#tmp_fr_fringe_rules') IS NOT NULL
            DROP TABLE #tmp_fr_fringe_rules

          IF OBJECT_ID('tempdb..#tmp_fringe_results') IS NOT NULL
            DROP TABLE #tmp_fringe_results

          IF OBJECT_ID('tempdb..#tmp_client_fringe_mapping') IS NOT NULL
            DROP TABLE #tmp_client_fringe_mapping

          SELECT *
          INTO   #tmp_gross_lines
          FROM   (
                 --Gross
                 SELECT          cl.client_id,
                                 cl.am_customer_num,
                                 proj.project_id,
                                 proj.proj_name,
                                 pb.batch_id,
                                 tch.timecard_header_id,
                                 tcd.timecard_day_id,
                                 tcg.timecard_gross_id,
                                 NULL AS Timecard_Expense_Id,
                                 NULL AS Timecard_Other_Pay_Id,
                                 isnull(tcg.project_employee_id, tch.project_employee_id) AS Project_Employee_Id,
                                 tch.eor_employee_id,
                                 cont.contract_id,
                                 un.union_local_id,
                                 un.union_id,
                                 tch.hire_location_id,
                                 isnull(tcg.voucher_number, tch.voucher_number) AS Voucher_Number,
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
                                 isnull(tcg.work_start_date, tcd.g_date) AS Work_Start_Date,
                                 isnull(tcg.work_end_date, tcd.g_date) AS Work_End_Date,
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
                                 tcg.sick_time_hours,
                                 tcd.g_pension_gross,
                                 tcd.g_pension_units
                 FROM            Capspay.Tc_Timecard_Header tch (NOLOCK)
                 INNER JOIN      Capspay.Tc_Timecard_Day tcd (NOLOCK) ON tcd.timecard_header_id = tch.timecard_header_id
                                                                         AND tcd.is_deleted = 0
                                                                         AND tch.timecard_header_id = @P_Timecard_Header_Id
                 INNER JOIN      Capspay.Tc_Timecard_Gross tcg (NOLOCK) ON tcg.timecard_header_id = tch.timecard_header_id
                                                                           AND tcg.timecard_day_id = tcd.timecard_day_id
                                                                           AND tcg.is_deleted = 0
                 INNER JOIN      Capspay.Pa_Batch pb (NOLOCK) ON pb.batch_id = tch.batch_id
                                                                 AND pb.is_deleted = 0
                 INNER JOIN      Capspay.Cl_Project proj (NOLOCK) ON proj.project_id = pb.project_id
                                                                     AND proj.is_deleted = 0
                 INNER JOIN      Capspay.Cl_Client cl (NOLOCK) ON cl.client_id = proj.client_id
                                                                  AND cl.is_deleted = 0
                 INNER JOIN      Capspay.Em_Occupation occ (NOLOCK) ON occ.occupation_id = COALESCE(tcg.occupation_id, tcd.occupation_id, tch.occupation_id)
                                                                       AND occ.is_deleted = 0
                 INNER JOIN      Capspay.Hg_Schedule_Occupation sched_occ (NOLOCK) ON sched_occ.schedule_occupation_id = occ.schedule_occupation_id
                                                                                      AND sched_occ.is_deleted = 0
                 INNER JOIN      Capspay.Hg_Schedule sched (NOLOCK) ON sched.schedule_id = sched_occ.schedule_id
                                                                       AND sched.is_deleted = 0
                 INNER JOIN      Capspay.Cl_Project_Location proj_loc (NOLOCK) ON proj_loc.project_location_id = COALESCE(tcg.project_location_id, tcd.project_location_id, tch.project_location_id)
                                                                                  AND proj_loc.is_deleted = 0
                 INNER JOIN      Capspay.Su_Location loc (NOLOCK) ON loc.location_id = COALESCE(proj_loc.location_id, tcd.location_id)
                                                                     AND loc.is_deleted = 0
                 INNER JOIN      Capspay.Hg_Contract cont (NOLOCK) ON cont.contract_id = isnull(tcg.contract_id, tch.contract_id)
                                                                      AND cont.is_deleted = 0
                 INNER JOIN      Capspay.Ax_Union_Local un (NOLOCK) ON un.union_local_id = isnull(tcg.union_local_id, tch.union_local_id)
                                                                       AND un.is_deleted = 0
                 LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Tk tch_tk (NOLOCK) ON tch_tk.timecard_header_id = tch.timecard_header_id
                                                                                  AND tch_tk.is_deleted = 0
                 WHERE           tch.is_deleted = 0
                 UNION ALL
                 SELECT          cl.client_id,
                                 cl.am_customer_num,
                                 proj.project_id,
                                 proj.proj_name,
                                 pb.batch_id,
                                 tch.timecard_header_id,
                                 tcd.timecard_day_id,
                                 tcg.timecard_gross_id,
                                 NULL AS Timecard_Expense_Id,
                                 NULL AS Timecard_Other_Pay_Id,
                                 isnull(tcg.project_employee_id, tch.project_employee_id) AS Project_Employee_Id,
                                 tch.eor_employee_id,
                                 cont.contract_id,
                                 un.union_local_id,
                                 un.union_id,
                                 tch.hire_location_id,
                                 isnull(tcg.voucher_number, tch.voucher_number) AS Voucher_Number,
                                 loc.location_id,
                                 proj_loc.project_location_id,
                                 COALESCE(tcg.client_prod_job_num_id, tcd.client_prod_job_num_id, tch.client_prod_job_num_id) AS Client_Prod_Job_Num_Id,
                                 occ.occupation_id,
                                 sched_occ.schedule_occupation_id,
                                 --tcg.work_status,
                                 sched_occ.occ_code,
                                 sched_occ.[description] AS occ_desc,
                                 tch.pay_rate AS pay_rate,
                                 COALESCE(tcg.hourly_pay_rate, tcd.hourly_pay_rate, tch.hourly_pay_rate) AS Hourly_Pay_Rate,
                                 COALESCE(tcg.hourly_ot_rate, tcd.hourly_ot_rate, tch.hourly_ot_rate) AS Hourly_Ot_Rate,
                                 --tcd.g_guarantee_hours,
                                 isnull(tcg.work_start_date, tcd.g_date) AS Work_Start_Date,
                                 isnull(tcg.work_end_date, tcd.g_date) AS Work_End_Date,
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
                                 tcg.sick_time_hours,
                                 tcd.g_pension_gross,
                                 tcd.g_pension_units
                 FROM            Capspay.Tc_Timecard_Header tch (NOLOCK)
                 INNER JOIN      Capspay.Tc_Timecard_Day tcd (NOLOCK) ON tcd.timecard_header_id = tch.timecard_header_id
                                                                         AND tcd.is_deleted = 0
                                                                         AND tch.timecard_header_id = @P_Timecard_Header_Id
                 LEFT JOIN       Capspay.Tc_Timecard_Gross tcg (NOLOCK) ON tcg.timecard_header_id = tch.timecard_header_id
                                                                           AND tcg.timecard_day_id = tcd.timecard_day_id
                                                                           AND tcg.is_deleted = 0
                 INNER JOIN      Capspay.Pa_Batch pb (NOLOCK) ON pb.batch_id = tch.batch_id
                                                                 AND pb.is_deleted = 0
                 INNER JOIN      Capspay.Cl_Project proj (NOLOCK) ON proj.project_id = pb.project_id
                                                                     AND proj.is_deleted = 0
                 INNER JOIN      Capspay.Cl_Client cl (NOLOCK) ON cl.client_id = proj.client_id
                                                                  AND cl.is_deleted = 0
                 INNER JOIN      Capspay.Em_Occupation occ (NOLOCK) ON occ.occupation_id = COALESCE(tcd.occupation_id, tch.occupation_id)
                                                                       AND occ.is_deleted = 0
                 INNER JOIN      Capspay.Hg_Schedule_Occupation sched_occ (NOLOCK) ON sched_occ.schedule_occupation_id = occ.schedule_occupation_id
                                                                                      AND sched_occ.is_deleted = 0
                 INNER JOIN      Capspay.Hg_Schedule sched (NOLOCK) ON sched.schedule_id = sched_occ.schedule_id
                                                                       AND sched.is_deleted = 0
                 INNER JOIN      Capspay.Cl_Project_Location proj_loc (NOLOCK) ON proj_loc.project_location_id = COALESCE(tcd.project_location_id, tch.project_location_id)
                                                                                  AND proj_loc.is_deleted = 0
                 INNER JOIN      Capspay.Su_Location loc (NOLOCK) ON loc.location_id = COALESCE(proj_loc.location_id, tcd.location_id)
                                                                     AND loc.is_deleted = 0
                 INNER JOIN      Capspay.Hg_Contract cont (NOLOCK) ON cont.contract_id = tch.contract_id
                                                                      AND cont.is_deleted = 0
                 INNER JOIN      Capspay.Ax_Union_Local un (NOLOCK) ON un.union_local_id = tch.union_local_id
                                                                       AND un.is_deleted = 0
                 LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Tk tch_tk (NOLOCK) ON tch_tk.timecard_header_id = tch.timecard_header_id
                                                                                  AND tch_tk.is_deleted = 0
                 WHERE           tch.is_deleted = 0
                                 AND tcg.timecard_gross_id IS NULL
                 --Expenses
                 UNION ALL
                 SELECT          cl.client_id,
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
                                 iif(tce.is_fringeable = 1, iif(tce.expense_quantity = 0, 1.0, tce.expense_quantity), 0) AS pension_hours,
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
                                 0 AS sick_time_hours,
                                 0.00 AS G_Pension_Gross,
                                 0.00 AS G_Pension_Units
                 FROM            Capspay.Tc_Timecard_Header tch (NOLOCK)
                 INNER JOIN      Capspay.Tc_Expense tce (NOLOCK) ON tce.timecard_header_id = tch.timecard_header_id
                                                                    AND tce.is_deleted = 0
                                                                    AND tch.timecard_header_id = @P_Timecard_Header_Id
                 INNER JOIN      Capspay.Pa_Batch pb (NOLOCK) ON pb.batch_id = tch.batch_id
                                                                 AND pb.is_deleted = 0
                 INNER JOIN      Capspay.Cl_Project proj (NOLOCK) ON proj.project_id = pb.project_id
                                                                     AND proj.is_deleted = 0
                 INNER JOIN      Capspay.Cl_Client cl (NOLOCK) ON cl.client_id = proj.client_id
                                                                  AND cl.is_deleted = 0
                 INNER JOIN      Capspay.Em_Occupation occ (NOLOCK) ON occ.occupation_id = tch.occupation_id
                 INNER JOIN      Capspay.Hg_Schedule_Occupation sched_occ (NOLOCK) ON sched_occ.schedule_occupation_id = occ.schedule_occupation_id
                                                                                      AND sched_occ.is_deleted = 0
                 INNER JOIN      Capspay.Hg_Schedule sched (NOLOCK) ON sched.schedule_id = sched_occ.schedule_id
                                                                       AND sched.is_deleted = 0
                 INNER JOIN      Capspay.Cl_Project_Location proj_loc (NOLOCK) ON proj_loc.project_location_id = isnull(tce.project_location_id, tch.project_location_id)
                                                                                  AND proj_loc.is_deleted = 0
                 INNER JOIN      Capspay.Su_Location loc (NOLOCK) ON loc.location_id = COALESCE(tce.location_id, proj_loc.location_id, tch.location_id)
                                                                     AND loc.is_deleted = 0
                 INNER JOIN      Capspay.Hg_Contract cont (NOLOCK) ON cont.contract_id = tch.contract_id
                                                                      AND cont.is_deleted = 0
                 INNER JOIN      Capspay.Ax_Union_Local un (NOLOCK) ON un.union_local_id = tch.union_local_id
                                                                       AND un.is_deleted = 0
                 INNER JOIN      Capspay.As_Expense_Definition exp_def (NOLOCK) ON exp_def.expense_definition_id = tce.expense_definition_id
                                                                                   AND exp_def.is_deleted = 0
                 LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Tk tch_tk (NOLOCK) ON tch_tk.timecard_header_id = tch.timecard_header_id
                                                                                  AND tch_tk.is_deleted = 0
                 WHERE           tch.is_deleted = 0
                                 AND tch.timecard_type_id != 5
                  --Other Pay
                  UNION ALL
                  SELECT          cl.client_id,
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
                                  iif(tco.is_fringeable = 1, iif(tco.other_pay_quantity = 0, 1.0, tco.other_pay_quantity), 0) AS pension_hours,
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
                                  0 AS sick_time_hours,
                                  0.00 AS G_Pension_Gross,
                                  0.00 AS G_Pension_Units
                  FROM            Capspay.Tc_Timecard_Header tch (NOLOCK)
                  INNER JOIN      Capspay.Tc_Other_Pay tco (NOLOCK) ON tco.timecard_header_id = tch.timecard_header_id
                                                                       AND tco.is_deleted = 0
                                                                       AND tch.timecard_header_id = @P_Timecard_Header_Id
                  INNER JOIN      Capspay.Pa_Batch pb (NOLOCK) ON pb.batch_id = tch.batch_id
                                                                  AND pb.is_deleted = 0
                  INNER JOIN      Capspay.Cl_Project proj (NOLOCK) ON proj.project_id = pb.project_id
                                                                      AND proj.is_deleted = 0
                  INNER JOIN      Capspay.Cl_Client cl (NOLOCK) ON cl.client_id = proj.client_id
                                                                   AND cl.is_deleted = 0
                  INNER JOIN      Capspay.Em_Occupation occ (NOLOCK) ON occ.occupation_id = tch.occupation_id
                  INNER JOIN      Capspay.Hg_Schedule_Occupation sched_occ (NOLOCK) ON sched_occ.schedule_occupation_id = occ.schedule_occupation_id
                                                                                       AND sched_occ.is_deleted = 0
                  INNER JOIN      Capspay.Hg_Schedule sched (NOLOCK) ON sched.schedule_id = sched_occ.schedule_id
                                                                        AND sched.is_deleted = 0
                  INNER JOIN      Capspay.Cl_Project_Location proj_loc (NOLOCK) ON proj_loc.project_location_id = tch.project_location_id
                                                                                   AND proj_loc.is_deleted = 0
                  INNER JOIN      Capspay.Su_Location loc (NOLOCK) ON loc.location_id = proj_loc.location_id
                                                                      AND loc.is_deleted = 0
                  INNER JOIN      Capspay.Hg_Contract cont (NOLOCK) ON cont.contract_id = tch.contract_id
                                                                       AND cont.is_deleted = 0
                  INNER JOIN      Capspay.Ax_Union_Local un (NOLOCK) ON un.union_local_id = tch.union_local_id
                                                                        AND un.is_deleted = 0
                  INNER JOIN      Capspay.As_Other_Pay_Definition other_pay_def (NOLOCK) ON other_pay_def.other_pay_definition_id = tco.other_pay_definition_id
                                                                                            AND other_pay_def.is_deleted = 0
                  LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Tk tch_tk (NOLOCK) ON tch_tk.timecard_header_id = tch.timecard_header_id
                                                                                   AND tch_tk.is_deleted = 0
                  WHERE           tch.is_deleted = 0
                                  AND tch.timecard_type_id != 5) a

          UPDATE #tmp_gross_lines
          SET    timecard_gross_id = (SELECT MAX(timecard_gross_id)
                                      FROM   #tmp_gross_lines)
          WHERE  timecard_gross_id IS NULL
                 AND (timecard_expense_id IS NOT NULL
                       OR timecard_other_pay_id IS NOT NULL)

          UPDATE #tmp_gross_lines
          SET    timecard_day_id = (SELECT MAX(timecard_day_id)
                                    FROM   #tmp_gross_lines)
          WHERE  timecard_day_id IS NULL

          -- Ticket 2062 - Update Scale Rates if any change since TCG row created
          IF OBJECT_ID('tempdb..#tmp_tcg_scale_cards') IS NOT NULL
            DROP TABLE #tmp_tcg_scale_cards

		 CREATE TABLE #tmp_tcg_scale_cards 
		 (
		 timecard_gross_id BIGINT NULL,
		 benefit_hourly_scale_rate DECIMAL (16, 6) NULL,
		 hourly_scale_rate DECIMAL (16, 6) NULL,
		 timecard_day_id BIGINT NULL
		 )
		 INSERT INTO #tmp_tcg_scale_cards
		         ( timecard_gross_id,
		           benefit_hourly_scale_rate,
		           hourly_scale_rate,
		           timecard_day_id
		         )
          SELECT     Tcg.timecard_gross_id,
                     Scale_rate.benefit_hourly_scale_rate,
                     Scale_rate.hourly_scale_rate,
                     tcd.timecard_day_id
          FROM       Capspay.Tc_Timecard_Gross tcg
          INNER JOIN Capspay.Tc_Timecard_Day tcd ON Tcd.timecard_header_id = Tcg.timecard_header_id
                                                    AND Tcd.is_deleted = 0
          INNER JOIN Capspay.Hg_Schedule_Occupation sched_occ ON Tcg.schedule_occupation_id = Sched_occ.schedule_occupation_id
                                                                 AND Sched_occ.is_deleted = 0
          INNER JOIN Capspay.Hg_Scale_Rate scale_rate ON Sched_occ.schedule_occupation_id = Scale_rate.schedule_occupation_id
                                                         AND Scale_rate.is_deleted = 0
          WHERE      Tcg.timecard_header_id = @P_Timecard_Header_Id
                     AND Tcg.is_deleted = 0
                     AND Scale_rate.scale_rate_id = (SELECT TOP(1) T2.scale_rate_id
                                                     FROM   Capspay.Hg_Scale_Rate t2
                                                     WHERE  T2.schedule_occupation_id = Scale_rate.schedule_occupation_id
                                                            AND T2.is_deleted = 0
                                                            AND T2.effective_date <= isnull(Tcg.work_start_date, Tcd.g_date)
                                                     ORDER  BY
                                                      T2.effective_date DESC,
                                                      T2.updated_on DESC,
                                                      T2.scale_rate_id DESC)
                     AND (Tcg.hourly_scale_rate != Scale_rate.hourly_scale_rate
                           OR Tcg.benefit_hourly_scale_rate != Scale_rate.benefit_hourly_scale_rate)

		 INSERT INTO #tmp_tcg_scale_cards
		         ( timecard_gross_id,
		           benefit_hourly_scale_rate,
		           hourly_scale_rate,
		           timecard_day_id
		         )
          SELECT     NULL,
                     Scale_rate.benefit_hourly_scale_rate,
                     Scale_rate.hourly_scale_rate,
                     tcd.timecard_day_id
          FROM       Capspay.Tc_Timecard_Day tcd
          INNER JOIN Capspay.Hg_Schedule_Occupation sched_occ ON tcd.schedule_occupation_id = Sched_occ.schedule_occupation_id
                                                                 AND Sched_occ.is_deleted = 0
          INNER JOIN Capspay.Hg_Scale_Rate scale_rate ON Sched_occ.schedule_occupation_id = Scale_rate.schedule_occupation_id
                                                         AND Scale_rate.is_deleted = 0
          WHERE      Tcd.timecard_header_id = @P_Timecard_Header_Id
                     AND Tcd.is_deleted = 0
                     AND Scale_rate.scale_rate_id = (SELECT TOP(1) T2.scale_rate_id
                                                     FROM   Capspay.Hg_Scale_Rate t2
                                                     WHERE  T2.schedule_occupation_id = Scale_rate.schedule_occupation_id
                                                            AND T2.is_deleted = 0
                                                            AND T2.effective_date <= Tcd.g_date
                                                     ORDER  BY
                                                      T2.effective_date DESC,
                                                      T2.updated_on DESC,
                                                      T2.scale_rate_id DESC)
                     AND isnull(Tcd.hourly_pay_rate, 0.00) != isnull(Scale_rate.hourly_scale_rate, 0.00)

          CREATE INDEX Tmp_tcg_scale_cards
            ON #tmp_tcg_scale_cards (timecard_gross_id)

          --
          UPDATE Capspay.Tc_Timecard_Gross
          SET    benefit_hourly_scale_rate = isnull(Tcgsc.benefit_hourly_scale_rate, 0),
                 hourly_scale_rate = isnull(Tcgsc.hourly_scale_rate, 0)
          FROM   Capspay.Tc_Timecard_Gross tcg,
                 #tmp_tcg_scale_cards tcgsc
          WHERE  Tcg.timecard_gross_id = Tcgsc.timecard_gross_id

          UPDATE #tmp_gross_lines
          SET    benefit_hourly_scale_rate = isnull(Tcgsc.benefit_hourly_scale_rate, 0),
                 hourly_scale_rate = isnull(Tcgsc.hourly_scale_rate, 0)
          FROM   #tmp_gross_lines tcg,
                 #tmp_tcg_scale_cards tcgsc
          WHERE  Tcg.timecard_gross_id = Tcgsc.timecard_gross_id

          IF OBJECT_ID('tempdb..#tmp_tcg_np') IS NOT NULL
            DROP TABLE #tmp_tcg_np

          SELECT Tcg.timecard_header_id,
                 Tcg.timecard_day_id,
                 SUM(Tcg.pay_amount) AS Np_amount
          INTO   #tmp_tcg_np
          FROM   #tmp_gross_lines tcg
          WHERE  Tcg.timecard_header_id = @P_Timecard_Header_Id
                 AND Tcg.pay_type_code = 'NP'
                 AND Tcg.is_deleted = 0
          GROUP  BY
            Tcg.timecard_header_id,
            Tcg.timecard_day_id

          CREATE INDEX Tmp_tcg_np
            ON #tmp_tcg_np (timecard_header_id)

          CREATE INDEX Tmp_tcg_np2
            ON #tmp_tcg_np (timecard_day_id)

          IF OBJECT_ID('tempdb..#tmp_tcg_cards') IS NOT NULL
            DROP TABLE #tmp_tcg_cards

          SELECT          Tcg.timecard_gross_id,
                          isnull(Tcg.contract_id, Tch.contract_id) AS Contract_id,
                          Un_cont.union_contract_id,
                          Sched_occ.schedule_id,
                          Proj_cat.project_category_id,
                          Proj_cat.project_category,
                          Proj_spr.project_special_rule_id,
                          Proj_spr.project_special_rule,
                          Proj_budget_type.budget_type_id,
                          Proj_budget_type.budget_type,
                          CONVERT(VARCHAR, NULL) AS G_work_zone,
                          NULL AS G_is_on_prod,
                          CONVERT(VARCHAR, NULL) AS Work_status,
                          CONVERT(VARCHAR, NULL) AS Work_status_desc,
                          COALESCE(Tch.guarantee_days, 0) AS Guaranteedays,
                          99 AS G_work_day_num,
                          Tcg.work_start_date,
                          Cl.client_id,
                          Cl_type.client_type,
                          Pb.batch_id,
                          Cl_emp.employee_id,
                          Cl_emp.ssn,
                          isnull(Tcg.project_employee_id, Tch.project_employee_id) AS Project_employee_id,
                          Tch.timecard_header_id,
                          Tc_type.timecard_type,
                          COALESCE(Tch.is_allow_partial_work_week, 0) AS Is_allow_partial_work_week,
                          Tch.start_of_week,
                          Tch.is_calc_error AS Is_calc_error,
                          COALESCE(Prev_tc_type.timecard_type, Tc_type.timecard_type) AS Prev_timecard_type,
                          Tch.update_count AS Tchupdatecount,
                          Tcg.timecard_day_id,
                          Tcg.work_start_date AS Dateworkstartdate,
                          CONVERT(VARCHAR, Tcg.work_start_date, 100) AS Shortworkstartdate,
                          Tcg.schedule_occupation_id,
                          Tcg.pay_type_code,
                          Tcg.multiplier,
                          Tch.rate_units AS Rateunits,
                          Tcg.pay_rate AS Pay_rate,
                          Tcg.hourly_pay_rate AS Hourly_pay_rate,
                          Tcg.hourly_ot_rate AS Hourly_ot_rate,
                          CASE
                            WHEN COALESCE(Tcg.benefit_hourly_scale_rate, 0.00) > 0 THEN
                              COALESCE(Tcg.benefit_hourly_scale_rate, 0.00)
                            ELSE
                              Tcg.hourly_scale_rate
                          END AS Hourlyscalerate,
                          CASE
                            WHEN Tcg.pay_type_code = 'NP' THEN
                              0
                            ELSE
                              Tcg.pay_units
                          END AS Payunits,
                          CASE
                            WHEN Tcg.pay_type_code = 'NP' THEN
                              0
                            ELSE
                              Tcg.pension_hours
                          END AS Pensionhours,
                          0 AS Guaranteehours,
                          isnull(Tc_gross.actual_work_hours, 0) AS Actualworkhours,
                          CASE
                            WHEN Tcg.is_fringeable = 1 THEN
                              Tcg.pay_amount
                            ELSE
                              0.00
                          END AS Fringeableamount,
                          CASE
                            WHEN Tcg.is_fringeable = 0 THEN
                              Tcg.pay_amount
                            ELSE
                              0.00
                          END AS Nonfringeableamount,
                          COALESCE(Np.np_amount, 0) AS Npamount,
                          Tcg.work_end_date,
                          Pt.[description],
                          Tcg.is_holiday,
                          Tcg.is_vacation,
                          Sched_occ.[description] AS Jobtitle,
                          Pt.scale Scalemultiplier,
                          Tcg.work_state AS Workstate,
                          Un.union_local_id AS Unionlocalid,
                          Un.union_id AS Unionid,
                          Tcg.project_location_id AS Projectlocationid,
                          Tcg.location_id AS Locationid,
                          Tcg.geocode AS Geocode,
                          Tcg.occupation_id AS Occupationid,
                          Tcg.tk1_val AS Tk1value,
                          Tcg.tk2_val AS Tk2value,
                          Tcg.tk3_val AS Tk3value,
                          Tcg.tk4_val AS Tk4value,
                          Tcg.tk5_val AS Tk5value,
                          Tcg.tk6_val AS Tk6value,
                          Tcg.tk7_val AS Tk7value,
                          Tcg.tk8_val AS Tk8value,
                          Tcg.tk9_val AS Tk9value,
                          Tcg.tk10_val AS Tk10value,
                          tcg.g_pension_gross AS g_pension_gross,
                          tcg.g_pension_units AS g_pension_units
          INTO            #tmp_tcg_cards
          FROM            #tmp_gross_lines tcg
          INNER JOIN      Capspay.Tc_Timecard_Header tch ON Tch.timecard_header_id = Tcg.timecard_header_id
                                                            AND Tch.is_deleted = 0
          INNER JOIN      Capspay.Pr_Pay_Type pt ON Tcg.pay_type_id = Pt.pay_type_id
                                                    AND Pt.is_deleted = 0
          INNER JOIN      Capspay.Pa_Batch pb ON Tch.batch_id = Pb.batch_id
                                                 AND Pb.is_deleted = 0
          INNER JOIN      Capspay.Cl_Project proj ON Pb.project_id = Proj.project_id
                                                     AND Proj.is_deleted = 0
          INNER JOIN      Capspay.Cl_Client cl ON Proj.client_id = Cl.client_id
                                                  AND Cl.is_deleted = 0
          INNER JOIN      Capspay.Em_Project_Employee proj_emp ON Tch.project_employee_id = Proj_emp.project_employee_id
                                                                  AND Proj_emp.is_deleted = 0
          INNER JOIN      Capspay.Em_Employee cl_emp ON Proj_emp.employee_id = Cl_emp.employee_id
                                                        AND Cl_emp.is_deleted = 0
          INNER JOIN      Capspay.Hg_Schedule_Occupation sched_occ ON Tcg.schedule_occupation_id = Sched_occ.schedule_occupation_id
                                                                      AND Sched_occ.is_deleted = 0
          INNER JOIN      Capspay.Hg_Contract cont ON isnull(Tcg.contract_id, Tch.contract_id) = Cont.contract_id
                                                      AND Cont.is_deleted = 0
          INNER JOIN      Capspay.Ax_Union_Local un ON isnull(Tcg.union_local_id, Tch.union_local_id) = Un.union_local_id
          INNER JOIN      Capspay.Hg_Union_Contract un_cont ON isnull(Tcg.contract_id, Tch.contract_id) = Un_cont.contract_id
                                                               AND isnull(Tcg.union_local_id, Tch.union_local_id) = Un_cont.union_local_id
                                                               AND un_cont.is_deleted = 0
          LEFT OUTER JOIN #tmp_tcg_np np ON Np.timecard_day_id = Tcg.timecard_day_id
          LEFT OUTER JOIN Capspay.Cl_Project_Category proj_cat ON Proj_cat.project_category_id = Proj.project_category_id
                                                                  AND Proj_cat.is_deleted = 0
          LEFT OUTER JOIN Capspay.Cl_Project_Special_Rule proj_spr ON Proj_spr.project_special_rule_id = Proj.project_special_rule_id
                                                                      AND Proj_spr.is_deleted = 0
          LEFT OUTER JOIN Capspay.Cl_Budget_Type proj_budget_type ON Proj_budget_type.budget_type_id = Proj.budget_type_id
                                                                     AND Proj_budget_type.is_deleted = 0
          INNER JOIN      Capspay.Cl_Client_Type cl_type ON Cl_type.client_type_id = Cl.client_type_id
                                                            AND Cl_type.is_deleted = 0
          INNER JOIN      Capspay.Tc_Timecard_Type tc_type ON Tc_type.timecard_type_id = Tch.timecard_type_id
                                                              AND Tc_type.is_deleted = 0
          LEFT OUTER JOIN Capspay.Tc_Timecard_Type prev_tc_type ON Prev_tc_type.timecard_type_id = Tch.prev_timecard_type_id
                                                                   AND Prev_tc_type.is_deleted = 0
          INNER JOIN      Capspay.Tc_Timecard_Gross tc_gross ON Tc_gross.timecard_gross_id = Tcg.timecard_gross_id
                                                                AND Tc_gross.is_deleted = 0
          WHERE           Tcg.timecard_header_id = @P_Timecard_Header_Id
                          AND Tcg.is_deleted = 0
          ORDER           BY
            Tcg.work_start_date,
            COALESCE(Tcg.timecard_day_id, 999999999)

          INSERT INTO #tmp_tcg_cards
          SELECT          Tcg.timecard_gross_id,
                          isnull(Tcg.contract_id, Tch.contract_id) AS Contract_id,
                          Un_cont.union_contract_id,
                          Sched_occ.schedule_id,
                          Proj_cat.project_category_id,
                          Proj_cat.project_category,
                          Proj_spr.project_special_rule_id,
                          Proj_spr.project_special_rule,
                          Proj_budget_type.budget_type_id,
                          Proj_budget_type.budget_type,
                          CONVERT(VARCHAR, NULL) AS G_work_zone,
                          NULL AS G_is_on_prod,
                          CONVERT(VARCHAR, NULL) AS Work_status,
                          CONVERT(VARCHAR, NULL) AS Work_status_desc,
                          COALESCE(Tch.guarantee_days, 0) AS Guaranteedays,
                          99 AS G_work_day_num,
                          Tcg.work_start_date,
                          Cl.client_id,
                          Cl_type.client_type,
                          Pb.batch_id,
                          Cl_emp.employee_id,
                          Cl_emp.ssn,
                          isnull(Tcg.project_employee_id, Tch.project_employee_id) AS Project_employee_id,
                          Tch.timecard_header_id,
                          Tc_type.timecard_type,
                          COALESCE(Tch.is_allow_partial_work_week, 0) AS Is_allow_partial_work_week,
                          Tch.start_of_week,
                          Tch.is_calc_error AS Is_calc_error,
                          COALESCE(Prev_tc_type.timecard_type, Tc_type.timecard_type) AS Prev_timecard_type,
                          Tch.update_count AS Tchupdatecount,
                          Tcg.timecard_day_id,
                          Tcg.work_start_date AS Dateworkstartdate,
                          CONVERT(VARCHAR, Tcg.work_start_date, 100) AS Shortworkstartdate,
                          Tcg.schedule_occupation_id,
                          Tcg.pay_type_code,
                          Tcg.multiplier,
                          Tch.rate_units AS Rateunits,
                          Tcg.pay_rate AS Pay_rate,
                          Tcg.hourly_pay_rate AS Hourly_pay_rate,
                          Tcg.hourly_ot_rate AS Hourly_ot_rate,
                          CASE
                            WHEN COALESCE(Tcg.benefit_hourly_scale_rate, 0.00) > 0 THEN
                              COALESCE(Tcg.benefit_hourly_scale_rate, 0.00)
                            ELSE
                              Tcg.hourly_scale_rate
                          END AS Hourlyscalerate,
                          CASE
                            WHEN Tcg.pay_type_code = 'NP' THEN
                              0
                            ELSE
                              Tcg.pay_units
                          END AS Payunits,
                          CASE
                            WHEN Tcg.pay_type_code = 'NP' THEN
                              0
                            ELSE
                              Tcg.pension_hours
                          END AS Pensionhours,
                          0 AS Guaranteehours,
                          0 AS Actualworkhours,
                          CASE
                            WHEN Tcg.is_fringeable = 1 THEN
                              Tcg.pay_amount
                            ELSE
                              0.00
                          END AS Fringeableamount,
                          CASE
                            WHEN Tcg.is_fringeable = 0 THEN
                              Tcg.pay_amount
                            ELSE
                              0.00
                          END AS Nonfringeableamount,
                          COALESCE(Np.np_amount, 0) AS Npamount,
                          Tcg.work_end_date,
                          NULL AS description,
                          Tcg.is_holiday,
                          Tcg.is_vacation,
                          Sched_occ.[description] AS Jobtitle,
                          NULL AS Scalemultiplier,
                          Tcg.work_state AS Workstate,
                          Un.union_local_id AS Unionlocalid,
                          Un.union_id AS Unionid,
                          Tcg.project_location_id AS Projectlocationid,
                          Tcg.location_id AS Locationid,
                          Tcg.geocode AS Geocode,
                          Tcg.occupation_id AS Occupationid,
                          Tcg.tk1_val AS Tk1value,
                          Tcg.tk2_val AS Tk2value,
                          Tcg.tk3_val AS Tk3value,
                          Tcg.tk4_val AS Tk4value,
                          Tcg.tk5_val AS Tk5value,
                          Tcg.tk6_val AS Tk6value,
                          Tcg.tk7_val AS Tk7value,
                          Tcg.tk8_val AS Tk8value,
                          Tcg.tk9_val AS Tk9value,
                          Tcg.tk10_val AS Tk10value,
                          tcg.g_pension_gross AS g_pension_gross,
                          tcg.g_pension_units AS g_pension_units
          FROM            #tmp_gross_lines tcg
          INNER JOIN      Capspay.Tc_Timecard_Header tch ON Tch.timecard_header_id = Tcg.timecard_header_id
                                                            AND Tch.is_deleted = 0
          --INNER JOIN Capspay.Pr_Pay_Type pt ON Tcg.pay_type_id = Pt.pay_type_id
          --                                     AND Pt.is_deleted = 0
          INNER JOIN      Capspay.Pa_Batch pb ON Tch.batch_id = Pb.batch_id
                                                 AND Pb.is_deleted = 0
          INNER JOIN      Capspay.Cl_Project proj ON Pb.project_id = Proj.project_id
                                                     AND Proj.is_deleted = 0
          INNER JOIN      Capspay.Cl_Client cl ON Proj.client_id = Cl.client_id
                                                  AND Cl.is_deleted = 0
          INNER JOIN      Capspay.Em_Project_Employee proj_emp ON Tch.project_employee_id = Proj_emp.project_employee_id
                                                                  AND Proj_emp.is_deleted = 0
          INNER JOIN      Capspay.Em_Employee cl_emp ON Proj_emp.employee_id = Cl_emp.employee_id
                                                        AND Cl_emp.is_deleted = 0
          INNER JOIN      Capspay.Hg_Schedule_Occupation sched_occ ON Tcg.schedule_occupation_id = Sched_occ.schedule_occupation_id
                                                                      AND Sched_occ.is_deleted = 0
          INNER JOIN      Capspay.Hg_Contract cont ON isnull(Tcg.contract_id, Tch.contract_id) = Cont.contract_id
                                                      AND Cont.is_deleted = 0
          INNER JOIN      Capspay.Ax_Union_Local un ON isnull(Tcg.union_local_id, Tch.union_local_id) = Un.union_local_id
          INNER JOIN      Capspay.Hg_Union_Contract un_cont ON isnull(Tcg.contract_id, Tch.contract_id) = Un_cont.contract_id
                                                               AND isnull(Tcg.union_local_id, Tch.union_local_id) = Un_cont.union_local_id
                                                               AND un_cont.is_deleted = 0
          LEFT OUTER JOIN #tmp_tcg_np np ON Np.timecard_day_id = Tcg.timecard_day_id
          LEFT OUTER JOIN Capspay.Cl_Project_Category proj_cat ON Proj_cat.project_category_id = Proj.project_category_id
                                                                  AND Proj_cat.is_deleted = 0
          LEFT OUTER JOIN Capspay.Cl_Project_Special_Rule proj_spr ON Proj_spr.project_special_rule_id = Proj.project_special_rule_id
                                                                      AND Proj_spr.is_deleted = 0
          LEFT OUTER JOIN Capspay.Cl_Budget_Type proj_budget_type ON Proj_budget_type.budget_type_id = Proj.budget_type_id
                                                                     AND Proj_budget_type.is_deleted = 0
          INNER JOIN      Capspay.Cl_Client_Type cl_type ON Cl_type.client_type_id = Cl.client_type_id
                                                            AND Cl_type.is_deleted = 0
          INNER JOIN      Capspay.Tc_Timecard_Type tc_type ON Tc_type.timecard_type_id = Tch.timecard_type_id
                                                              AND Tc_type.is_deleted = 0
          LEFT OUTER JOIN Capspay.Tc_Timecard_Type prev_tc_type ON Prev_tc_type.timecard_type_id = Tch.prev_timecard_type_id
                                                                   AND Prev_tc_type.is_deleted = 0
          WHERE           Tcg.timecard_header_id = @P_Timecard_Header_Id
          ORDER           BY
            Tcg.work_start_date,
            COALESCE(Tcg.timecard_day_id, 999999999)

          CREATE INDEX Tmp_tcg_cards
            ON #tmp_tcg_cards (contract_id)

          CREATE INDEX Tmp_tcg_cards2
            ON #tmp_tcg_cards (union_contract_id)

          CREATE INDEX Tmp_tcg_cards3
            ON #tmp_tcg_cards (schedule_id)

          CREATE INDEX Tmp_tcg_cards4
            ON #tmp_tcg_cards (timecard_header_id)

          CREATE INDEX Tmp_tcg_cards5
            ON #tmp_tcg_cards (timecard_day_id)

          IF OBJECT_ID('tempdb..#tmp_tcg_max_day') IS NOT NULL
            DROP TABLE #tmp_tcg_max_day

          SELECT timecard_header_id,
                 MAX(COALESCE(timecard_day_id, -1)) AS Timecard_day_id
          INTO   #tmp_tcg_max_day
          FROM   #tmp_tcg_cards
          GROUP  BY
            timecard_header_id

          CREATE INDEX Tmp_tcg_max_day
            ON #tmp_tcg_max_day (timecard_header_id)

          UPDATE #tmp_tcg_cards
          SET    timecard_day_id = Tcd.timecard_day_id,
                 g_work_zone = Tcd.g_work_zone,
                 g_is_on_prod = Tcd.g_is_on_prod,
                 work_status = Tcd.work_status,
                 work_status_desc = Tcd.work_status,
                 g_work_day_num = isnull(Tcd.g_work_day_num, T1.g_work_day_num),
                 guaranteehours = Tcd.g_guarantee_hours
          FROM   #tmp_tcg_cards t1
                 INNER JOIN Capspay.Tc_Timecard_Day tcd ON Tcd.timecard_day_id = T1.timecard_day_id

          UPDATE #tmp_tcg_cards
          SET    g_work_zone = Tcg.work_zone,
                 work_status = Tcg.work_status,
                 work_status_desc = Tcg.work_status,
                 g_work_day_num = isnull(Tcg.work_day_num, T1.g_work_day_num)
          FROM   #tmp_tcg_cards t1
                 INNER JOIN Capspay.Tc_Timecard_Gross tcg ON Tcg.timecard_gross_id = T1.timecard_gross_id
          WHERE  T1.timecard_day_id IS NULL

          --Deriving fr_fringe_rule_assignment_id when fringe_rule_id has more than one assignment
          SELECT     DISTINCT
                     tcg.timecard_gross_id,
                     Fra.fr_fringe_rule_id,
                     tcg.timecard_day_id
          INTO       #tmp_fr_fringe_rules
          FROM       #tmp_tcg_cards Tcg
          INNER JOIN Capspay.Fr_Fringe_Rule_Assignment Fra ON Tcg.contract_id = Fra.contract_id
                                                              AND Fra.union_contract_id = Tcg.union_contract_id
                                                              AND (Fra.schedule_id = Tcg.schedule_id
                                                                    OR Fra.schedule_id IS NULL)
                                                              AND (Fra.schedule_occupation_id = Tcg.schedule_occupation_id
                                                                    OR Fra.schedule_occupation_id IS NULL)
                                                              AND (Fra.project_category_id = Tcg.project_category_id
                                                                    OR Fra.project_category_id IS NULL)
                                                              AND (Fra.project_special_rule_id = Tcg.project_special_rule_id
                                                                    OR Fra.project_special_rule_id IS NULL)
                                                              AND (Fra.budget_type_id = Tcg.budget_type_id
                                                                    OR Fra.budget_type_id IS NULL)
                                                              AND Fra.work_zone IN(Tcg.g_work_zone, '')
                                                              AND Fra.is_prod IN(Tcg.g_is_on_prod, '')
                                                              AND COALESCE(Fra.day_type, '') IN(Tcg.work_status, '')
                                                              AND COALESCE(Fra.work_status_desc, '') IN(Tcg.work_status, '')
                                                              AND Fra.day_number IN(Tcg.g_work_day_num, '')
                                                              AND Fra.day_of_week IN(DATEPART(Day, Tcg.work_start_date), '')
                                                              AND Fra.is_deleted = 0

          DECLARE @V_Fringe_Rule_Count INT = (SELECT COUNT(fr_fringe_rule_id)
             FROM   #tmp_fr_fringe_rules)

          -- If not set up at union level. load default setup
          IF @V_Fringe_Rule_Count = NULL
              OR @V_Fringe_Rule_Count = 0
            BEGIN
                INSERT INTO #tmp_fr_fringe_rules
                SELECT     DISTINCT
                           tcg.timecard_gross_id,
                           Fra.fr_fringe_rule_id,
                           tcg.timecard_day_id
                FROM       #tmp_tcg_cards Tcg
                INNER JOIN Capspay.Fr_Fringe_Rule_Assignment fra ON Tcg.contract_id = Fra.contract_id
                WHERE      fra.union_contract_id IS NULL
                           AND fra.is_deleted = 0
            END

          -- Gross with fringe
          SELECT     Tcg.contract_id AS contractId,
                     Tcg.union_contract_id AS unionContractId,
                     Tcg.schedule_id AS scheduleId,
                     Tcg.project_category AS projectCategory,
                     Tcg.project_special_rule AS projectSpecialRule,
                     Tcg.budget_type AS budgetType,
                     Tcg.g_work_zone AS workZone,
                     Tcg.workstate AS workState,
                     Tcg.g_is_on_prod AS isOnProd,
                     Tcg.work_status AS workStatus,
                     Tcg.work_status_desc AS workStatusDescription,
                     Tcg.guaranteedays AS guaranteeDays,
                     Tcg.g_work_day_num AS workDayNumber,
                     Tcg.work_start_date AS workStartDate,
                     Tcg.client_id AS clientId,
                     Tcg.client_type AS clientType,
                     Tcg.batch_id AS batchId,
                     Tcg.employee_id AS employeeId,
                     Tcg.ssn AS ssn,
                     Tcg.project_employee_id AS projectEmployeeId,
                     Tcg.timecard_header_id AS timecardHeaderId,
                     Tcg.timecard_type AS timecardType,
                     Tcg.is_allow_partial_work_week AS isAllowPartialWorkWeek,
                     Tcg.start_of_week AS startOfWeek,
                     Tcg.is_calc_error AS calculationError,
                     Tcg.prev_timecard_type AS previousTimecardType,
                     Tcg.tchupdatecount AS timecardHeaderUpdateCount,
                     Tcg.timecard_day_id AS timecardDayId,
                     Tcg.timecard_gross_id AS timecardGrossId,
                     Tcg.dateworkstartdate AS dateWorkStartDate,
                     Tcg.shortworkstartdate AS shortWorkStartDate,
                     Tcg.schedule_occupation_id AS scheduleOccupationId,
                     Tcg.pay_type_code AS payTypeCode,
                     COALESCE((SELECT     TOP 1 frd.amount
                               FROM       #tmp_tcg_cards itcg
                               INNER JOIN #tmp_fr_fringe_rules fra ON fra.timecard_gross_id = itcg.timecard_gross_id
                               INNER JOIN Capspay.Fr_Fringe_Rule fr ON fr.fr_fringe_rule_id = fra.fr_fringe_rule_id
                                                                       AND fr.is_deleted = 0
                               INNER JOIN Capspay.Fr_Fringe_Line fl ON fr.fr_fringe_rule_id = fl.fr_fringe_rule_id
                                                                       AND fl.is_deleted = 0
                               INNER JOIN Capspay.Fr_Fringe_Line_Detail frd ON fl.fr_fringe_line_id = frd.fr_fringe_line_id
                                                                               AND frd.is_deleted = 0
                                                                               AND (frd.[expiry_date] IS NULL
                                                                                     OR frd.[expiry_date] <= GETDATE())
                               WHERE      fl.pay_type_code = itcg.pay_type_code
                                          AND tcg.timecard_gross_id = itcg.timecard_gross_id
                               ORDER      BY
                                frd.[expiry_date] DESC), 0) AS payTypeFringeAmount,
                     Tcg.multiplier AS multiplier,
                     Tcg.rateunits AS rateUnits,
                     Tcg.pay_rate AS payRate,
                     Tcg.hourly_pay_rate AS hourlyPayRate,
                     Tcg.hourly_ot_rate AS hourlyOtRate,
                     Tcg.hourlyscalerate AS hourlyScaleRate,
                     iif(fl.is_include_pension_units = 1, Tcg.payunits + tcg.g_pension_units, Tcg.payunits) AS payUnits,
                     Tcg.pensionhours AS pensionHours,
                     Tcg.guaranteehours AS guaranteeHours,
                     Tcg.actualworkhours AS actualWorkHours,
                     iif(fl.is_include_pension_gross = 1, Tcg.fringeableamount + TCG.g_pension_gross, iif(fl.is_include_pension_units = 1, (isnull(Tcg.payunits, 0)  + tcg.g_pension_units),
                                                                                                      Tcg.fringeableamount))
                     AS fringeableAmount,
                     Tcg.nonfringeableamount AS nonFringeableAmount,
                     COALESCE(Fl.is_include_np, 0) AS includeNp,
                     CASE
                       WHEN COALESCE(Fl.is_include_np, 0) = 1 THEN
                         COALESCE(Tcg.npamount, 0)
                       ELSE
                         0.00
                     END AS npAmount,
                     Tcg.work_end_date AS workEndDate,
                     Tcg.[description] AS description,
                     Tcg.is_holiday AS isHoliday,
                     Tcg.is_vacation AS isVacation,
                     Fl.fr_fringe_line_id AS fringeLineId,
                     Fr.fringe_code AS fringeCode,
                     CASE
                       WHEN Ft.fringe_sub_type > ' ' THEN
                         Ft.fringe_type + '-' + Ft.fringe_sub_type
                       ELSE
                         Ft.fringe_type
                     END AS Fringetype,
                     CASE
                       WHEN Ft.fringe_sub_type > ' ' THEN
                         CASE
                           WHEN Fl.is_pay_to_employee = 1 THEN
                             CONVERT(VARCHAR, Tcg.work_start_date, 100)
                             + ' ' + Fr.fringe_code + ' - ' + Ft.fringe_type
                             + ' - ' + Ft.fringe_sub_type + ' (Employee) - '
                             + Frd.multiplier_code
                           ELSE
                             CONVERT(VARCHAR, Tcg.work_start_date, 100)
                             + ' ' + Fr.fringe_code + ' - ' + Ft.fringe_type
                             + ' - ' + Ft.fringe_sub_type + ' (Employer) - '
                             + Frd.multiplier_code
                         END
                       ELSE
                         CASE
                           WHEN Fl.is_pay_to_employee = 1 THEN
                             CONVERT(VARCHAR, Tcg.work_start_date, 100)
                             + ' ' + Fr.fringe_code + ' - ' + Ft.fringe_type
                             + ' (Employee) - ' + Frd.multiplier_code
                           ELSE
                             CONVERT(VARCHAR, Tcg.work_start_date, 100)
                             + ' ' + Fr.fringe_code + ' - ' + Ft.fringe_type
                             + ' (Employer) - ' + Frd.multiplier_code
                         END
                     END AS fringeDayDescription,
                     Fl.pay_type_code AS fringePayTypeCode,
                     Frd.multiplier_code AS multiplierCode,
                     Frd.effective_date AS fringeEffectiveDate,
                     Frd.amount AS multiplierAmount,
                     Fl.is_pay_to_employee AS payToEmployee,
                     Fl.is_bill_to_client AS billToClient,
                     Frd.rounding_code AS roundingCode,
                     Frd.min_units AS minimumUnits,
                     Frd.max_units AS maximumUnits,
                     Frd.max_units_daily AS maximumUnitsDaily,
                     Frd.cap_daily AS capDaily,
                     Frd.cap_episode AS capEpisode,
                     Frd.cap_project AS capProject,
                     Frd.cap_annual AS capAnnual,
                     COALESCE(Frd.cap_annual_per_client, 0.00) AS capAnnualPerClient,
                     CASE
                       WHEN Tcg.work_end_date > COALESCE(Frd.expiry_date, '2099-12-31') THEN
                         1
                       ELSE
                         0
                     END AS Isexpired,
                     CASE
                       WHEN (Frd.multiplier_code IN('DAY', 'WEEK'))
                            AND Tcg.work_end_date != Tcg.work_start_date THEN
                         1
                       ELSE
                         0
                     END AS isMultiDayError,
                     Tcg.jobtitle,
                     Tcg.scalemultiplier,
                     Tcg.unionlocalid,
                     Tcg.unionid,
                     Tcg.projectlocationid,
                     Tcg.geocode,
                     Tcg.locationid,
                     Tcg.occupationid,
                     Tcg.tk1value,
                     Tcg.tk2value,
                     Tcg.tk3value,
                     Tcg.tk4value,
                     Tcg.tk5value,
                     Tcg.tk6value,
                     Tcg.tk7value,
                     Tcg.tk8value,
                     Tcg.tk9value,
                     Tcg.tk10value,
                     row_number()
                       OVER(
                         ORDER BY Tcg.client_id, Tcg.employee_id, Tcg.ssn, Tcg.batch_id, Tcg.start_of_week, Tcg.timecard_header_id, Tcg.work_start_date, Tcg.work_end_date,
                       COALESCE(Tcg.timecard_day_id,
                       999999999),
                       Fr.fr_fringe_rule_id, Ft.calc_order, Fl.fr_fringe_line_id, Fl.pay_type_code, Tcg.schedule_occupation_id, Tcg.pay_type_code, Tcg.multiplier) AS rowNum
          INTO       #tmp_fringe_results
          FROM       #tmp_tcg_cards tcg
          INNER JOIN #tmp_fr_fringe_rules derived_fra ON derived_fra.timecard_gross_id = tcg.timecard_gross_id
          INNER JOIN Capspay.Fr_Fringe_Rule fr ON Fr.fr_fringe_rule_id = derived_fra.fr_fringe_rule_id
                                                  AND Fr.is_deleted = 0
          INNER JOIN Capspay.Fr_Fringe_Line fl ON Fr.fr_fringe_rule_id = Fl.fr_fringe_rule_id
                                                  AND Fl.is_deleted = 0
          INNER JOIN Capspay.Fr_Fringe_Line_Detail frd ON Fl.fr_fringe_line_id = Frd.fr_fringe_line_id
                                                          AND (((Frd.multiplier_code != 'STNGHWG')
                                                                AND (Frd.multiplier_code != 'STSCHWG'))
                                                                OR ((Tcg.multiplier = 100)
                                                                    AND (Tcg.pay_type_code != 'DAY6')
                                                                    AND (Tcg.pay_type_code != 'DAY7')
                                                                    AND (Tcg.pay_type_code != 'NP')
                                                                    AND (Tcg.[description] != 'MEAL PENALTY')))
                                                          AND Frd.is_deleted = 0
          INNER JOIN Capspay.Fr_Fringe_Type ft ON Fl.fr_fringe_type_id = Ft.fr_fringe_type_id
                                                  AND (((@P_Pass = 1)
                                                        AND (COALESCE(Fl.is_pay_to_employee, 0) = 1))
                                                        OR (((@P_Pass = 2)
                                                             AND (COALESCE(Fl.is_pay_to_employee, 0) = 0))
                                                            AND ((COALESCE(Fl.is_bill_to_client, 0) = 1)
                                                                  OR ((COALESCE(Fl.is_bill_to_client, 0) = 0)
                                                                      AND (@P_Accrual = 1)))))
                                                  AND Ft.is_deleted = 0
          WHERE      ((@P_Pass = 1)
                       OR ((Tcg.is_holiday = 1)
                           AND (Fl.is_incl_holiday = 1))
                       OR ((Tcg.is_vacation = 1)
                           AND (Fl.is_incl_vacation = 1))
                       OR ((Tcg.is_holiday = 0)
                           AND (Tcg.is_vacation = 0)
                           AND (Fl.is_incl_gross = 1)))
                     AND Frd.amount != 0
                     AND Frd.fr_fringe_line_detail_id = (SELECT TOP(1) Uc.fr_fringe_line_detail_id
                                                         FROM   Capspay.Fr_Fringe_Line_Detail uc
                                                         WHERE  Uc.fr_fringe_line_id = Fl.fr_fringe_line_id
                                                                AND Uc.is_deleted = 0
                                                                AND Uc.effective_date <= Tcg.work_start_date
                                                         ORDER  BY
                                                          Uc.effective_date DESC)

          INSERT INTO #tmp_fringe_results
          SELECT     Tcg.contract_id AS contractId,
                     Tcg.union_contract_id AS unionContractId,
                     Tcg.schedule_id AS scheduleId,
                     Tcg.project_category AS projectCategory,
                     Tcg.project_special_rule AS projectSpecialRule,
                     Tcg.budget_type AS budgetType,
                     Tcg.g_work_zone AS workZone,
                     Tcg.workstate AS workState,
                     Tcg.g_is_on_prod AS isOnProd,
                     Tcg.work_status AS workStatus,
                     Tcg.work_status_desc AS workStatusDescription,
                     Tcg.guaranteedays AS guaranteeDays,
                     Tcg.g_work_day_num AS workDayNumber,
                     Tcg.work_start_date AS workStartDate,
                     Tcg.client_id AS clientId,
                     Tcg.client_type AS clientType,
                     Tcg.batch_id AS batchId,
                     Tcg.employee_id AS employeeId,
                     Tcg.ssn AS ssn,
                     Tcg.project_employee_id AS projectEmployeeId,
                     Tcg.timecard_header_id AS timecardHeaderId,
                     Tcg.timecard_type AS timecardType,
                     Tcg.is_allow_partial_work_week AS isAllowPartialWorkWeek,
                     Tcg.start_of_week AS startOfWeek,
                     Tcg.is_calc_error AS calculationError,
                     Tcg.prev_timecard_type AS previousTimecardType,
                     Tcg.tchupdatecount AS timecardHeaderUpdateCount,
                     Tcg.timecard_day_id AS timecardDayId,
                     Tcg.timecard_gross_id AS timecardGrossId,
                     Tcg.dateworkstartdate AS dateWorkStartDate,
                     Tcg.shortworkstartdate AS shortWorkStartDate,
                     Tcg.schedule_occupation_id AS scheduleOccupationId,
                     Tcg.pay_type_code AS payTypeCode,
                     COALESCE((SELECT     TOP 1 frd.amount
                               FROM       #tmp_tcg_cards itcg
                               INNER JOIN #tmp_fr_fringe_rules fra ON fra.timecard_gross_id = itcg.timecard_gross_id
                               INNER JOIN Capspay.Fr_Fringe_Rule fr ON fr.fr_fringe_rule_id = fra.fr_fringe_rule_id
                                                                       AND fr.is_deleted = 0
                               INNER JOIN Capspay.Fr_Fringe_Line fl ON fr.fr_fringe_rule_id = fl.fr_fringe_rule_id
                                                                       AND fl.is_deleted = 0
                               INNER JOIN Capspay.Fr_Fringe_Line_Detail frd ON fl.fr_fringe_line_id = frd.fr_fringe_line_id
                                                                               AND frd.is_deleted = 0
                                                                               AND (frd.[expiry_date] IS NULL
                                                                                     OR frd.[expiry_date] <= GETDATE())
                               WHERE      fl.pay_type_code = itcg.pay_type_code
                                          AND tcg.timecard_gross_id = itcg.timecard_gross_id
                               ORDER      BY
                                frd.[expiry_date] DESC), 0) AS payTypeFringeAmount,
                     Tcg.multiplier AS multiplier,
                     Tcg.rateunits AS rateUnits,
                     Tcg.pay_rate AS payRate,
                     Tcg.hourly_pay_rate AS hourlyPayRate,
                     Tcg.hourly_ot_rate AS hourlyOtRate,
                     Tcg.hourlyscalerate AS hourlyScaleRate,
                     iif(fl.is_include_pension_units = 1, Tcg.payunits + tcg.g_pension_units, Tcg.payunits) AS payUnits,
                     Tcg.pensionhours AS pensionHours,
                     Tcg.guaranteehours AS guaranteeHours,
                     Tcg.actualworkhours AS actualWorkHours,
                     iif(fl.is_include_pension_gross = 1, Tcg.fringeableamount + TCG.g_pension_gross, iif(fl.is_include_pension_units = 1, (ISNULL(Tcg.payunits, 0) + tcg.g_pension_units),
                                                                                                      Tcg.fringeableamount))
                     AS fringeableAmount,
                     Tcg.nonfringeableamount AS nonFringeableAmount,
                     COALESCE(Fl.is_include_np, 0) AS includeNp,
                     CASE
                       WHEN COALESCE(Fl.is_include_np, 0) = 1 THEN
                         COALESCE(Tcg.npamount, 0)
                       ELSE
                         0.00
                     END AS npAmount,
                     Tcg.work_end_date AS workEndDate,
                     Tcg.[description] AS description,
                     Tcg.is_holiday AS isHoliday,
                     Tcg.is_vacation AS isVacation,
                     Fl.fr_fringe_line_id AS fringeLineId,
                     Fr.fringe_code AS fringeCode,
                     CASE
                       WHEN Ft.fringe_sub_type > ' ' THEN
                         Ft.fringe_type + '-' + Ft.fringe_sub_type
                       ELSE
                         Ft.fringe_type
                     END AS Fringetype,
                     CASE
                       WHEN Ft.fringe_sub_type > ' ' THEN
                         CASE
                           WHEN Fl.is_pay_to_employee = 1 THEN
                             CONVERT(VARCHAR, Tcg.work_start_date, 100)
                             + ' ' + Fr.fringe_code + ' - ' + Ft.fringe_type
                             + ' - ' + Ft.fringe_sub_type + ' (Employee) - '
                             + Frd.multiplier_code
                           ELSE
                             CONVERT(VARCHAR, Tcg.work_start_date, 100)
                             + ' ' + Fr.fringe_code + ' - ' + Ft.fringe_type
                             + ' - ' + Ft.fringe_sub_type + ' (Employer) - '
                             + Frd.multiplier_code
                         END
                       ELSE
                         CASE
                           WHEN Fl.is_pay_to_employee = 1 THEN
                             CONVERT(VARCHAR, Tcg.work_start_date, 100)
                             + ' ' + Fr.fringe_code + ' - ' + Ft.fringe_type
                             + ' (Employee) - ' + Frd.multiplier_code
                           ELSE
                             CONVERT(VARCHAR, Tcg.work_start_date, 100)
                             + ' ' + Fr.fringe_code + ' - ' + Ft.fringe_type
                             + ' (Employer) - ' + Frd.multiplier_code
                         END
                     END AS fringeDayDescription,
                     Fl.pay_type_code AS fringePayTypeCode,
                     Frd.multiplier_code AS multiplierCode,
                     Frd.effective_date AS fringeEffectiveDate,
                     Frd.amount AS multiplierAmount,
                     Fl.is_pay_to_employee AS payToEmployee,
                     Fl.is_bill_to_client AS billToClient,
                     Frd.rounding_code AS roundingCode,
                     Frd.min_units AS minimumUnits,
                     Frd.max_units AS maximumUnits,
                     Frd.max_units_daily AS maximumUnitsDaily,
                     Frd.cap_daily AS capDaily,
                     Frd.cap_episode AS capEpisode,
                     Frd.cap_project AS capProject,
                     Frd.cap_annual AS capAnnual,
                     COALESCE(Frd.cap_annual_per_client, 0.00) AS capAnnualPerClient,
                     CASE
                       WHEN Tcg.work_end_date > COALESCE(Frd.expiry_date, '2099-12-31') THEN
                         1
                       ELSE
                         0
                     END AS Isexpired,
                     CASE
                       WHEN (Frd.multiplier_code IN('DAY', 'WEEK'))
                            AND Tcg.work_end_date != Tcg.work_start_date THEN
                         1
                       ELSE
                         0
                     END AS isMultiDayError,
                     Tcg.jobtitle,
                     Tcg.scalemultiplier,
                     Tcg.unionlocalid,
                     Tcg.unionid,
                     Tcg.projectlocationid,
                     Tcg.geocode,
                     Tcg.locationid,
                     Tcg.occupationid,
                     Tcg.tk1value,
                     Tcg.tk2value,
                     Tcg.tk3value,
                     Tcg.tk4value,
                     Tcg.tk5value,
                     Tcg.tk6value,
                     Tcg.tk7value,
                     Tcg.tk8value,
                     Tcg.tk9value,
                     Tcg.tk10value,
                     row_number()
                       OVER(
                         ORDER BY Tcg.client_id, Tcg.employee_id, Tcg.ssn, Tcg.batch_id, Tcg.start_of_week, Tcg.timecard_header_id, Tcg.work_start_date, Tcg.work_end_date,
                       COALESCE(Tcg.timecard_day_id,
                       999999999),
                       Fr.fr_fringe_rule_id, Ft.calc_order, Fl.fr_fringe_line_id, Fl.pay_type_code, Tcg.schedule_occupation_id, Tcg.pay_type_code, Tcg.multiplier) AS rowNum
          FROM       #tmp_tcg_cards tcg
          INNER JOIN #tmp_fr_fringe_rules derived_fra ON derived_fra.timecard_day_id = tcg.timecard_day_id
          INNER JOIN Capspay.Fr_Fringe_Rule fr ON Fr.fr_fringe_rule_id = derived_fra.fr_fringe_rule_id
                                                  AND Fr.is_deleted = 0
          INNER JOIN Capspay.Fr_Fringe_Line fl ON Fr.fr_fringe_rule_id = Fl.fr_fringe_rule_id
                                                  AND Fl.is_deleted = 0
          INNER JOIN Capspay.Fr_Fringe_Line_Detail frd ON Fl.fr_fringe_line_id = Frd.fr_fringe_line_id
                                                          AND (((Frd.multiplier_code != 'STNGHWG')
                                                                AND (Frd.multiplier_code != 'STSCHWG'))
                                                                OR ((Tcg.multiplier = 100)
                                                                    AND (Tcg.pay_type_code != 'DAY6')
                                                                    AND (Tcg.pay_type_code != 'DAY7')
                                                                    AND (Tcg.pay_type_code != 'NP')
                                                                    AND (Tcg.[description] != 'MEAL PENALTY')))
                                                          AND Frd.is_deleted = 0
          INNER JOIN Capspay.Fr_Fringe_Type ft ON Fl.fr_fringe_type_id = Ft.fr_fringe_type_id
                                                  AND (((@P_Pass = 1)
                                                        AND (COALESCE(Fl.is_pay_to_employee, 0) = 1))
                                                        OR (((@P_Pass = 2)
                                                             AND (COALESCE(Fl.is_pay_to_employee, 0) = 0))
                                                            AND ((COALESCE(Fl.is_bill_to_client, 0) = 1)
                                                                  OR ((COALESCE(Fl.is_bill_to_client, 0) = 0)
                                                                      AND (@P_Accrual = 1)))))
                                                  AND Ft.is_deleted = 0
          WHERE      tcg.timecard_gross_id IS NULL
                     AND Frd.amount != 0
                     AND Frd.fr_fringe_line_detail_id = (SELECT TOP(1) Uc.fr_fringe_line_detail_id
                                                         FROM   Capspay.Fr_Fringe_Line_Detail uc
                                                         WHERE  Uc.fr_fringe_line_id = Fl.fr_fringe_line_id
                                                                AND Uc.is_deleted = 0
                                                                AND Uc.effective_date <= Tcg.work_start_date
                                                         ORDER  BY
                                                          Uc.effective_date DESC)

          --Client Fringe Mapping for pay type codes FR-HOL FR-VAC
          SELECT     DISTINCT
                     fr.fringe_code,
                     Frm.tk1_val,
                     Frm.tk2_val,
                     Frm.tk3_val,
                     Frm.tk4_val,
                     Frm.tk5_val,
                     Frm.tk6_val,
                     Frm.tk7_val,
                     Frm.tk8_val,
                     Frm.tk9_val,
                     Frm.tk10_val,
                     REPLACE(Frm.tk1_from, '-', '') AS Tk1_from,
                     REPLACE(Frm.tk1_to, '-', '') AS Tk1_to,
                     Frl.pay_type_code
          INTO       #tmp_client_fringe_mapping
          FROM       Capspay.Fr_Fringe_Line Frl
          INNER JOIN CapsPay.Fr_Fringe_Rule fr ON fr.fr_fringe_rule_id = Frl.fr_fringe_rule_id
                                                  AND fr.is_deleted = 0
          JOIN       Capspay.Fr_Fringe_Mapping Frm ON Frm.fr_fringe_rule_id = Frl.fr_fringe_rule_id
                                                      AND Frm.fr_fringe_type_id = Frl.fr_fringe_type_id
                                                      AND Frm.is_deleted = 0
          WHERE      Frm.client_id = @V_Client_Id

          UPDATE #tmp_fringe_results
          SET    tk1value = Frm.tk1_val
          FROM   #tmp_fringe_results t
                 INNER JOIN #tmp_client_fringe_mapping frm ON Frm.pay_type_code = T.fringepaytypecode
                                                              AND t.fringecode = frm.fringe_code
          WHERE  REPLACE(T.tk1value, '-', '') BETWEEN Frm.tk1_from AND Frm.tk1_to

          SELECT *
          FROM   #tmp_fringe_results
      END TRY

      BEGIN CATCH
          THROW;
      END CATCH
  END

GO 
