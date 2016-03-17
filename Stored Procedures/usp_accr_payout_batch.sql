DROP PROCEDURE [CapsPay].[usp_accr_payout_batch]

Go

CREATE PROCEDURE [CapsPay].[usp_accr_payout_batch] @P_Batch_Id_New   BIGINT,
                                                   @P_User_Id        INT,
                                                   @P_Project_Id     INT,
                                                   @P_From_Date      DATE,
                                                   @P_To_Date        DATE,
                                                   @P_Fringe_Type_Id SMALLINT
AS
  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      BEGIN Try

          IF @P_Batch_Id_New IS NULL
              OR @P_Project_Id IS NULL
            RETURN

          BEGIN TRANSACTION

          SELECT          @P_Batch_Id_New AS Batch_Id,
                          tch.project_employee_id,
                          tch.occupation_id,
                          MAX(tch.timecard_header_id) AS timecard_header_id
          INTO            #tmp_payout_tc_details
          FROM            Capspay.Tc_Fringe tcf
          INNER JOIN      Capspay.Tc_Timecard_Day tcd ON tcd.timecard_day_id = tcf.timecard_day_id
                                                         AND tcd.is_deleted = 0
                                                         AND tcf.is_deleted = 0
          INNER JOIN      Capspay.Tc_Timecard_Header tch ON tcd.timecard_header_id = tch.timecard_header_id
                                                            AND tch.is_deleted = 0
          INNER JOIN      Capspay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                                 AND pb.is_deleted = 0
                                                 AND pb.batch_status != 'Open'
          INNER JOIN      Capspay.Em_Project_Employee proj_emp ON proj_emp.project_employee_id = tch.project_employee_id
                                                                  AND proj_emp.is_deleted = 0
          INNER JOIN      Capspay.Em_Employee cl_emp ON cl_emp.employee_id = proj_emp.employee_id
                                                        AND cl_emp.is_deleted = 0
          INNER JOIN      Capspay.Fr_Fringe_Line frl ON tcf.fr_fringe_line_id = frl.fr_fringe_line_id
          INNER JOIN      Capspay.Fr_Fringe_Type frt ON frt.fr_fringe_type_id = frl.fr_fringe_type_id
          LEFT OUTER JOIN(SELECT     pb.project_id,
                                     tcg.tc_fringe_payout_id
                          FROM       Capspay.Pa_Batch pb
                          INNER JOIN Capspay.Tc_Timecard_Header tch ON pb.batch_id = tch.batch_id
                                                                       AND tch.is_deleted = 0
                          INNER JOIN Capspay.Tc_Timecard_Gross tcg ON tch.timecard_header_id = tcg.timecard_header_id
                                                                      AND tcg.is_deleted = 0
                          WHERE      pb.project_id = @P_Project_Id
                                     AND pb.batch_type = 'Accr-Payout'
                                     AND tcg.tc_fringe_payout_id IS NOT NULL
                                     AND pb.is_deleted = 0) paid_out ON tcf.tc_fringe_id = paid_out.tc_fringe_payout_id
          LEFT OUTER JOIN(SELECT          tch.project_employee_id,
                                          SUM(tcg.g_gross) AS paid_hnw
                          FROM            Capspay.Pa_Batch pb
                          INNER JOIN      Capspay.Tc_Timecard_Header tch ON pb.batch_id = tch.batch_id
                                                                            AND tch.is_deleted = 0
                          INNER JOIN      Capspay.Tc_Timecard_Day tcd ON tch.timecard_header_id = tcd.timecard_header_id
                                                                         AND tcd.is_deleted = 0
                          INNER JOIN      Capspay.Tc_Timecard_Gross tcg ON tcd.timecard_day_id = tcg.timecard_day_id
                                                                           AND tcg.is_deleted = 0
                          LEFT OUTER JOIN(SELECT     tcg.tc_timecard_day_hnw_payout_id
                                          FROM       Capspay.Tc_Timecard_Gross tcg
                                          INNER JOIN Capspay.Tc_Timecard_Day tcd ON tcd.timecard_day_id = tcg.timecard_day_id
                                                                                    AND tcg.is_deleted = 0
                                                                                    AND tcd.is_deleted = 0
                                          INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = tcd.timecard_header_id
                                                                                       AND tch.is_deleted = 0) usedhnw ON usedhnw.tc_timecard_day_hnw_payout_id = tcd.timecard_day_id
                          WHERE           pb.project_id = @P_Project_Id
                                          AND pb.batch_type != 'Accr-Payout'
                                          AND pb.batch_status != 'Open'
                                          AND tcg.tc_fringe_payout_id IS NULL
                                          AND usedhnw.tc_timecard_day_hnw_payout_id IS NULL
                                          AND pb.is_deleted = 0
                                          AND tcd.g_time_out = 0
                                          AND tcg.pay_type_code = 'HOL'
                                          AND tcd.work_status NOT IN('Work', 'Travel', 'Idle', 'Paid Idle', 'Hold')
                                          AND tcd.g_is_holiday = 1
                                          AND tch.start_of_week BETWEEN isnull(@P_From_Date, tch.start_of_week) AND isnull(@P_To_Date, tch.start_of_week)
                          GROUP           BY
                           tch.project_employee_id) hnw ON tch.project_employee_id = hnw.project_employee_id
          WHERE           proj_emp.project_id = @P_Project_Id
                          AND pb.batch_status != 'Open'
                          AND paid_out.tc_fringe_payout_id IS NULL
                          AND frl.is_pay_to_employee = 0
                          AND frl.is_bill_to_client = 0
                          AND tcf.fringe_amount > 0
                          AND tch.is_deleted = 0
                          AND tch.start_of_week BETWEEN isnull(@P_From_Date, tch.start_of_week) AND isnull(@P_To_Date, tch.start_of_week)
                          AND frt.fr_fringe_type_id = isnull(@P_Fringe_Type_Id, frt.fr_fringe_type_id)
                          AND proj_emp.project_id = isnull(@P_Project_Id, proj_emp.project_id)
          GROUP           BY
            tch.project_employee_id,
            tch.occupation_id
          HAVING
            SUM(tcf.fringe_amount) > MAX(COALESCE(hnw.paid_hnw, 0))
          ORDER           BY
            tch.project_employee_id,
            tch.occupation_id

          INSERT INTO Capspay.Tc_Timecard_Header
                      (location_id,
                       project_location_id,
                       client_prod_job_num_id,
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
                       update_count,
                       updated_on,
                       updated_by,
                       batch_id,
                       project_employee_id,
                       timecard_header_adjusted_from_id,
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
                       prev_timecard_type_id,
                       is_calc_error,
                       is_reduce_fwt_to_avoid_recoup,
                       is_reduce_swt_to_avoid_recoup,
                       union_local_id,
                       is_deleted)
          SELECT     tch.location_id,
                     tch.project_location_id,
                     tch.client_prod_job_num_id,
                     created_by,
                     pb.work_start_date AS Start_Of_Week,
                     contract_id,
                     is_no_pension,
                     payout_tch.occupation_id AS occupation_id,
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
                     0 AS Total_Gross,
                     0 AS Total_Expenses,
                     0 AS Total_Otherpay,
                     0 AS Estimated_Gross,
                     'W' AS Pay_Freq,
                     NULL AS Voucher_Number,
                     is_new_commercial,
                     NULL AS Hire_Location_Id,
                     is_allow_partial_work_week,
                     NULL AS Pay_Sheet_Id,
                     is_deductions_calced,
                     is_fringes_calced,
                     tch.timecard_header_id Temp_Id,
                     0 AS Update_Count,
                     GETDATE() AS Updated_On,
                     @P_User_Id AS Updated_By,
                     @P_Batch_Id_New AS Batch_Id,
                     payout_tch.project_employee_id AS project_employee_id,
                     timecard_header_adjusted_from_id,
                     resident_geocode,
                     work_period_d,
                     work_period_w,
                     work_period_bw,
                     work_period_sm,
                     work_period_m,
                     work_period_q,
                     work_period_sa,
                     work_period_a,
                     tch.check_memo,
                     is_flagged,
                     tch.is_cfwt_exempt,
                     is_sick_time_accrual,
                     5 AS Timecard_Type_Id,
                     NULL AS Prev_Timecard_Type_Id,
                     0 AS Is_Calc_Error,
                     is_reduce_fwt_to_avoid_recoup,
                     is_reduce_swt_to_avoid_recoup,
                     union_local_id,
                     0 AS Is_Deleted
          FROM       Capspay.Tc_Timecard_Header tch
          INNER JOIN Capspay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                            AND pb.is_deleted = 0
          INNER JOIN #tmp_payout_tc_details payout_tch ON payout_tch.timecard_header_id = tch.timecard_header_id

          INSERT INTO Capspay.Tc_Timecard_Header_Tk
                      (tk1_val,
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
                       updated_by)
          SELECT tk1_val,
                 tk2_val,
                 tk3_val,
                 tk4_val,
                 tk5_val,
                 tk6_val,
                 tk7_val,
                 tk8_val,
                 tk9_val,
                 tk10_val,
                 tch.timecard_header_id AS Timecard_Header_Id,
                 0,
                 0 AS Update_Count,
                 GETDATE() AS Updated_On,
                 @P_User_Id AS Updated_By
          FROM   Capspay.Tc_Timecard_Header_Tk tch_tk
          JOIN   Capspay.Tc_Timecard_Header tch ON tch.temp_id = tch_tk.timecard_header_id
          WHERE  tch.batch_id = @P_Batch_Id_New

          INSERT INTO Capspay.Tc_Timecard_Day
                      (timecard_header_id,
                       g_grid_index,
                       tk1_val,
                       tk2_val,
                       tk3_val,
                       tk4_val,
                       tk5_val,
                       location_id,
                       project_location_id,
                       client_prod_job_num_id,
                       occupation_id,
                       schedule_occupation_id,
                       g_date,
                       g_day_of_week,
                       g_work_day_num,
                       work_status,
                       pay_rate,
                       hourly_pay_rate,
                       ot_premium_based_on,
                       hourly_ot_rate,
                       g_guarantee_hours,
                       --g_is_waive_mp1,
                       --g_is_waive_mp2,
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
                       g_is_walking_m2,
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
                       rv_hours,
                       rv_hours_override,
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
                       paid_all_hours,
                       is_hourcard_day,
                       is_deleted,
                       update_count,
                       updated_on,
                       updated_by,
                       temp_id,
                       sick_or_vacation,
                       sick_or_vacation_hrs,
                       contract_id,
                       union_local_id,
                       union_id,
                       --work_start_date,
                       --work_end_date,
                       ot_rule_id,
                       meal_penalty_id,
                       hg_consec_day_rule_id,
                       hg_change_of_day_rule_id,
                       hg_rest_violation_rule_id,
                       night_premium_id)
          SELECT          tch.timecard_header_id,
                          1 AS g_grid_index,
                          tch_tk.tk1_val,
                          tch_tk.tk2_val,
                          tch_tk.tk3_val,
                          tch_tk.tk4_val,
                          tch_tk.tk5_val,
                          tcd.location_id location_id,
                          tcd.project_location_id,
                          tcd.client_prod_job_num_id,
                          tcd.occupation_id occupation_id,
                          occ.schedule_occupation_id,
                          tch.start_of_week AS g_date,
                          DATEPART(Dw, tch.start_of_week) AS g_day_of_week,
                          1 AS g_work_day_num,
                          NULL AS work_status,
                          tch.pay_rate AS pay_rate,
                          tch.hourly_pay_rate AS hourly_pay_rate,
                          0 AS ot_premium_based_on,
                          0 AS hourly_ot_rate,
                          0 AS g_guarantee_hours,
                          --0 AS g_is_waive_mp1,
                          --0 AS g_is_waive_mp2,
                          0 AS g_is_apply_grace_period_1,
                          0 AS g_is_apply_grace_period_2,
                          0 AS g_is_apply_wrap_period,
                          0 AS g_is_work,
                          0 AS g_is_on_prod,
                          0 AS g_is_idle,
                          0 AS g_is_holiday,
                          0 AS g_is_travel,
                          NULL AS g_work_zone,
                          0 AS travel_to_leave,
                          0 AS travel_to_arrive,
                          0 AS g_unpaid_travel_hours_to,
                          0 AS sag_makeup_ward_to_in,
                          0 AS sag_makeup_ward_to_out,
                          0 AS g_time_in,
                          0 AS g_is_ndb,
                          0 AS g_is_half_day,
                          0 AS g_time_ndb_in,
                          0 AS g_time_ndb_out,
                          0 AS g_time_m1_out,
                          0 AS g_time_m1_in,
                          0 AS g_is_walking_m1,
                          0 AS g_time_m2_out,
                          0 AS g_time_m2_in,
                          0 AS g_is_walking_m2,
                          0 AS g_time_set_dismissal,
                          0 AS g_time_out,
                          0 AS g_travel_hours,
                          0 AS g_unpaid_travel_hours_from,
                          0 AS sag_makeup_ward_from_in,
                          0 AS sag_makeup_ward_from_out,
                          0 AS travel_from_leave,
                          0 AS travel_from_arrive,
                          0 AS sag_wardrobe,
                          0 AS sag_stunt_adj,
                          0 AS sag_smoke_pay,
                          0 AS sag_wet_pay,
                          0 AS sag_nude_pay,
                          0 AS rv_hours,
                          0 AS rv_hours_override,
                          0 AS g_is_wet,
                          0 AS g_is_smoke,
                          0 AS g_is_dust,
                          0 AS g_is_snow,
                          0 AS g_is_wig,
                          0 AS g_is_makeup,
                          0 AS g_is_additional_spot,
                          0 AS g_is_photodouble,
                          0 AS g_is_integration,
                          0 AS g_is_foreign_use,
                          0 AS g_bump,
                          0 AS g_allowance,
                          0 AS g_other_adjustment,
                          0 AS g_stunt_adjustment,
                          0 AS is_day_ended_in_gold,
                          0 AS g_pension_hours,
                          0 AS actual_unpaid_travel_hours,
                          0 AS g_is_calc_prod_fee,
                          0 AS unworked_paid_hrs,
                          0 AS is_wk_tot_include_travel,
                          0 AS venue_high_hours,
                          0 AS venue_high_maint,
                          0 AS venue_construct_hours,
                          0 AS venue_construct_maint,
                          0 AS venue_rigging_hours,
                          0 AS venue_rigging_maint,
                          0 AS venue_loading_100,
                          0 AS venue_loading_150,
                          0 AS venue_loading_200,
                          0 AS is_truck_loading_bump,
                          0 AS job_100,
                          0 AS job_150,
                          0 AS job_200,
                          0 AS g_punch_time_in,
                          0 AS g_punch_time_m1_out,
                          0 AS g_punch_time_m1_in,
                          0 AS g_punch_time_out,
                          0 AS is_venue_meal_paid,
                          0 AS venue_base_maint_100,
                          0 AS venue_base_maint_150,
                          0 AS venue_base_maint_200,
                          0 AS worked_1x_hours,
                          0 AS worked_all_hours,
                          0 AS paid_1x_hours,
                          0 AS paid_all_hours,
                          0 AS is_hourcard_day,
                          0 AS is_deleted,
                          0 AS update_count,
                          GETDATE() AS updated_on,
                          @P_User_Id AS updated_by,
                          NULL AS temp_id,
                          0 AS sick_or_vacation,
                          0 AS sick_or_vacation_hrs,
                          tcd.contract_id,
                          tcd.union_local_id,
                          tcd.union_id,
                          --tcg.work_start_date,
                          --tcg.work_end_date,
                          tcd.ot_rule_id,
                          tcd.meal_penalty_id,
                          tcd.hg_consec_day_rule_id,
                          tcd.hg_change_of_day_rule_id,
                          tcd.hg_rest_violation_rule_id,
                          tcd.night_premium_id
          FROM            Capspay.Tc_Timecard_Header tch
          INNER JOIN      Capspay.Pa_Batch pb ON tch.batch_id = pb.batch_id
          INNER JOIN      Capspay.Em_Occupation occ ON occ.occupation_id = tch.occupation_id
          INNER JOIN      Capspay.Hg_Schedule_Occupation sched_occ ON occ.schedule_occupation_id = sched_occ.schedule_occupation_id
          INNER JOIN      Capspay.Tc_Timecard_Day tcd ON tcd.timecard_header_id = tch.Temp_Id
                                                         AND tcd.is_deleted = 0
          LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Tk tch_tk ON tch_tk.timecard_header_id = tch.timecard_header_id
                                                                  AND tch_tk.is_deleted = 0
          WHERE           pb.batch_id = @P_Batch_Id_New

          --insert each fringe line into timecard gross
          INSERT INTO Capspay.Tc_Timecard_Gross
                      (timecard_header_id,
                       timecard_day_id,
                       tk1_val,
                       tk2_val,
                       tk3_val,
                       tk4_val,
                       tk5_val,
                       pay_type_code,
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
                       is_deleted,
                       update_count,
                       updated_on,
                       updated_by)
          SELECT          tchn.timecard_header_id,
                          tcdn.timecard_day_id,
                          tchn_tk.tk1_val,
                          tchn_tk.tk2_val,
                          tchn_tk.tk3_val,
                          tchn_tk.tk4_val,
                          tchn_tk.tk5_val,
                          iif(frt.is_holiday = 1, 'PO-HOL', iif(frt.is_vacation = 1, 'PO-VAC', 'PO-ACC')) AS pay_type_code,
                          0 g_MP1Units,
                          0 g_MP2Units,
                          0 g_Force,
                          1.0 g_Calc_pay_rate,
                          100 g_mult,
                          1 g_Hours,
                          tcf.fringe_amount AS g_gross,
                          0 actual_work,
                          0 pensionable,
                          0 compable,
                          0 billable,
                          0 holidayable,
                          0 vacationable,
                          0 taxable,
                          0 g_pension_hours,
                          0 from_calc,
                          tcdn.schedule_occupation_id,
                          tcf.tc_fringe_id AS idtc_fringe_payout,
                          0 deleted,
                          0 update_count,
                          GETDATE() update_datetime,
                          @P_User_Id AS update_user
          FROM            Capspay.Tc_Fringe tcf
          INNER JOIN      Capspay.Tc_Timecard_Day tcd ON tcd.timecard_day_id = tcf.timecard_day_id
                                                         AND tcd.is_deleted = 0
                                                         AND tcf.is_deleted = 0
          INNER JOIN      Capspay.Tc_Timecard_Header tch ON tcd.timecard_header_id = tch.timecard_header_id
                                                            AND tch.is_deleted = 0
          INNER JOIN      Capspay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                                 AND pb.is_deleted = 0
                                                 AND pb.batch_status != 'Open'
          INNER JOIN      Capspay.Em_Project_Employee proj_emp ON proj_emp.project_employee_id = tch.project_employee_id
                                                                  AND proj_emp.is_deleted = 0
          INNER JOIN      Capspay.Em_Employee cl_emp ON cl_emp.employee_id = proj_emp.employee_id
                                                        AND cl_emp.is_deleted = 0
          INNER JOIN      Capspay.Fr_Fringe_Line frl ON tcf.fr_fringe_line_id = frl.fr_fringe_line_id
          INNER JOIN      Capspay.Fr_Fringe_Type frt ON frt.fr_fringe_type_id = frl.fr_fringe_type_id
          INNER JOIN      Capspay.Tc_Timecard_Header tchn ON tch.project_employee_id = tchn.project_employee_id
                                                             AND tchn.is_deleted = 0
          INNER JOIN      Capspay.Tc_Timecard_Day tcdn ON tcdn.timecard_header_id = tchn.timecard_header_id
                                                          AND tcdn.is_deleted = 0
          LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Tk tchn_tk ON tchn_tk.timecard_header_id = tchn.timecard_header_id
                                                                   AND tchn_tk.is_deleted = 0
          LEFT OUTER JOIN(SELECT     pb.project_id,
                                     tcg.tc_fringe_payout_id
                          FROM       Capspay.Pa_Batch pb
                          INNER JOIN Capspay.Tc_Timecard_Header tch ON pb.batch_id = tch.batch_id
                                                                       AND tch.is_deleted = 0
                          INNER JOIN Capspay.Tc_Timecard_Gross tcg ON tch.timecard_header_id = tcg.timecard_header_id
                                                                      AND tcg.is_deleted = 0
                          WHERE      pb.project_id = @P_Project_Id
                                     AND pb.batch_type = 'Accr-Payout'
                                     AND tcg.tc_fringe_payout_id IS NOT NULL
                                     AND pb.is_deleted = 0) paid_out ON tcf.tc_fringe_id = paid_out.tc_fringe_payout_id
          WHERE           proj_emp.project_id = @P_Project_Id
                          AND paid_out.tc_fringe_payout_id IS NULL
                          AND tchn.batch_id = @P_Batch_Id_New
                          AND frl.is_pay_to_employee = 0
                          AND frl.is_bill_to_client = 0
                          AND tcf.fringe_amount > 0
                          AND tch.is_deleted = 0
                          AND tch.start_of_week BETWEEN isnull(@P_From_Date, tch.start_of_week) AND isnull(@P_To_Date, tch.start_of_week)
                          AND frt.fr_fringe_type_id = isnull(@P_Fringe_Type_Id, frt.fr_fringe_type_id)
                          AND proj_emp.project_id = isnull(@P_Project_Id, proj_emp.project_id)
          ORDER           BY
            tch.timecard_header_id,
            tch.start_of_week

          --insert paid HNW into timecard gross as negative
          INSERT INTO Capspay.Tc_Timecard_Gross
                      (timecard_header_id,
                       timecard_day_id,
                       tk1_val,
                       tk2_val,
                       tk3_val,
                       tk4_val,
                       tk5_val,
                       pay_type_code,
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
                       --backup_before_split,
                       schedule_occupation_id,
                       tc_timecard_day_hnw_payout_id,
                       is_deleted,
                       update_count,
                       updated_on,
                       updated_by)
          SELECT          tchn.timecard_header_id,
                          tcdn.timecard_day_id,
                          tchn_tk.tk1_val,
                          tchn_tk.tk2_val,
                          tchn_tk.tk3_val,
                          tchn_tk.tk4_val,
                          tchn_tk.tk5_val,
                          'PO-HOL' AS pay_type_code,
                          0 g_MP1Units,
                          0 g_MP2Units,
                          0 g_Force,
                          1.0 g_Calc_pay_rate,
                          100 g_mult,
                          1 g_Hours,
                          -1 * SUM(tcg.g_gross) AS g_gross,
                          0 actual_work,
                          0 pensionable,
                          0 compable,
                          0 billable,
                          0 holidayable,
                          0 vacationable,
                          0 taxable,
                          0 g_pension_hours,
                          0 from_calc,
                          tcdn.schedule_occupation_id,
                          tcd.timecard_day_id AS idtc_timecard_day_hnw_payout,
                          0 deleted,
                          0 update_count,
                          GETDATE() update_datetime,
                          @P_User_Id AS update_user
          FROM            Capspay.Pa_Batch pb
          INNER JOIN      Capspay.Tc_Timecard_Header tch ON tch.batch_id = pb.batch_id
                                                            AND tch.is_deleted = 0
                                                            AND pb.is_deleted = 0
                                                            AND pb.batch_status != 'Open'
          INNER JOIN      Capspay.Tc_Timecard_Day tcd ON tch.timecard_header_id = tcd.timecard_header_id
                                                         AND tcd.is_deleted = 0
          INNER JOIN      Capspay.Tc_Timecard_Gross tcg ON tcd.timecard_day_id = tcg.timecard_day_id
                                                           AND tcg.is_deleted = 0
          JOIN            Capspay.Tc_Timecard_Header tchn ON tch.project_employee_id = tchn.project_employee_id
                                                             AND tchn.is_deleted = 0
          JOIN            Capspay.Tc_Timecard_Day tcdn ON tcdn.timecard_header_id = tchn.timecard_header_id
                                                          AND tcdn.is_deleted = 0
          LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Tk tchn_tk ON tchn_tk.timecard_header_id = tchn.timecard_header_id
                                                                   AND tchn_tk.is_deleted = 0
          LEFT OUTER JOIN(SELECT     tcg.tc_timecard_day_hnw_payout_id
                          FROM       Capspay.Tc_Timecard_Gross tcg
                          INNER JOIN Capspay.Tc_Timecard_Day tcd ON tcd.timecard_day_id = tcg.timecard_day_id
                                                                    AND tcg.is_deleted = 0
                                                                    AND tcd.is_deleted = 0
                          INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = tcd.timecard_header_id
                                                                       AND tch.is_deleted = 0) usedhnw ON usedhnw.tc_timecard_day_hnw_payout_id = tcd.timecard_day_id
          WHERE           pb.project_id = @P_Project_Id
                          AND pb.batch_type != 'Accr-Payout'
                          AND pb.batch_status != 'Open'
                          AND tcg.tc_fringe_payout_id IS NULL
                          AND usedhnw.tc_timecard_day_hnw_payout_id IS NULL
                          AND pb.is_deleted = 0
                          AND tcd.g_time_out = 0
                          AND tcg.pay_type_code = 'HOL'
                          AND tcd.work_status NOT IN('Work', 'Travel', 'Idle', 'Paid Idle', 'Hold')
                          AND tcd.g_is_holiday = 1
                          AND tch.start_of_week BETWEEN isnull(@P_From_Date, tch.start_of_week) AND isnull(@P_To_Date, tch.start_of_week)
                          AND tchn.batch_id = @P_Batch_Id_New
          GROUP           BY
            tch.project_employee_id,
            tcd.timecard_day_id,
            tchn.timecard_header_id,
            tcdn.timecard_day_id,
            tchn_tk.tk1_val,
            tchn_tk.tk2_val,
            tchn_tk.tk3_val,
            tchn_tk.tk4_val,
            tchn_tk.tk5_val,
            tcdn.schedule_occupation_id; 

          --Update tc records with gross amount

		WITH tc_gross(timecard_header_id,gross_amount)
		AS
		(SELECT     tcg.timecard_header_id,
                             SUM(tcg.g_gross) AS g_gross
                  FROM       Capspay.Tc_Timecard_Header tch
                  INNER JOIN Capspay.Tc_Timecard_Day tcd ON tcd.timecard_header_id = tch.timecard_header_id
                                                            AND tcd.is_deleted = 0
                  INNER JOIN Capspay.Tc_Timecard_Gross tcg ON tcg.timecard_day_id = tcd.timecard_day_id
                                                              AND tcg.is_deleted = 0
                  WHERE      tch.batch_id = @P_Batch_Id_New
                             AND tch.is_deleted = 0
                  GROUP      BY
                   tcg.timecard_header_id)
          
		UPDATE Capspay.Tc_Timecard_Header
          SET    total_gross = gross_amount
          FROM   Capspay.Tc_Timecard_Header tch
		JOIN tc_gross ON tc_gross.timecard_header_id = tch.timecard_header_id

          --
          -- Now remap the tracking keys according to the client fringe mapping rules
          --
          IF OBJECT_ID('tempdb..#tmp_timecard_gross_remap') IS NOT NULL
            DROP TABLE #tmp_timecard_gross_remap

          SELECT     tcg.timecard_gross_id,
                     CASE
                       WHEN COALESCE(tcg.tk1_val, '') = '' THEN
                         COALESCE(tcg.tk1_val, '')
                       WHEN frm.map_type = 'Set' THEN
                         frm.tk1_val
                       WHEN frm.map_type = 'Mask' THEN
                         CapsPay.fn_mask_tk(COALESCE(tcg.tk1_val, ''), frm.tk1_val)
                       ELSE
                         COALESCE(tcg.tk1_val, '')
                     END AS tk1_val,
                     CASE
                       WHEN COALESCE(tcg.tk2_val, '') = '' THEN
                         COALESCE(tcg.tk2_val, '')
                       WHEN frm.map_type = 'Set' THEN
                         frm.tk2_val
                       WHEN frm.map_type = 'Mask' THEN
                         CapsPay.fn_mask_tk(COALESCE(tcg.tk2_val, ''), frm.tk2_val)
                       ELSE
                         COALESCE(tcg.tk2_val, '')
                     END AS tk2_val,
                     CASE
                       WHEN COALESCE(tcg.tk3_val, '') = '' THEN
                         COALESCE(tcg.tk3_val, '')
                       WHEN frm.map_type = 'Set' THEN
                         frm.tk3_val
                       WHEN frm.map_type = 'Mask' THEN
                         CapsPay.fn_mask_tk(COALESCE(tcg.tk3_val, ''), frm.tk3_val)
                       ELSE
                         COALESCE(tcg.tk3_val, '')
                     END AS tk3_val,
                     CASE
                       WHEN COALESCE(tcg.tk4_val, '') = '' THEN
                         COALESCE(tcg.tk4_val, '')
                       WHEN frm.map_type = 'Set' THEN
                         frm.tk4_val
                       WHEN frm.map_type = 'Mask' THEN
                         CapsPay.fn_mask_tk(COALESCE(tcg.tk4_val, ''), frm.tk4_val)
                       ELSE
                         COALESCE(tcg.tk4_val, '')
                     END AS tk4_val,
                     CASE
                       WHEN COALESCE(tcg.tk5_val, '') = '' THEN
                         COALESCE(tcg.tk5_val, '')
                       WHEN frm.map_type = 'Set' THEN
                         frm.tk5_val
                       WHEN frm.map_type = 'Mask' THEN
                         CapsPay.fn_mask_tk(COALESCE(tcg.tk5_val, ''), frm.tk5_val)
                       ELSE
                         COALESCE(tcg.tk5_val, '')
                     END AS tk5_val,
                     CASE
                       WHEN COALESCE(tcg.tk6_val, '') = '' THEN
                         COALESCE(tcg.tk6_val, '')
                       WHEN frm.map_type = 'Set' THEN
                         frm.tk6_val
                       WHEN frm.map_type = 'Mask' THEN
                         CapsPay.fn_mask_tk(COALESCE(tcg.tk6_val, ''), frm.tk6_val)
                       ELSE
                         COALESCE(tcg.tk6_val, '')
                     END AS tk6_val,
                     CASE
                       WHEN COALESCE(tcg.tk7_val, '') = '' THEN
                         COALESCE(tcg.tk7_val, '')
                       WHEN frm.map_type = 'Set' THEN
                         frm.tk7_val
                       WHEN frm.map_type = 'Mask' THEN
                         CapsPay.fn_mask_tk(COALESCE(tcg.tk7_val, ''), frm.tk7_val)
                       ELSE
                         COALESCE(tcg.tk7_val, '')
                     END AS tk7_val,
                     CASE
                       WHEN COALESCE(tcg.tk8_val, '') = '' THEN
                         COALESCE(tcg.tk8_val, '')
                       WHEN frm.map_type = 'Set' THEN
                         frm.tk8_val
                       WHEN frm.map_type = 'Mask' THEN
                         CapsPay.fn_mask_tk(COALESCE(tcg.tk8_val, ''), frm.tk8_val)
                       ELSE
                         COALESCE(tcg.tk8_val, '')
                     END AS tk8_val,
                     CASE
                       WHEN COALESCE(tcg.tk9_val, '') = '' THEN
                         COALESCE(tcg.tk9_val, '')
                       WHEN frm.map_type = 'Set' THEN
                         frm.tk9_val
                       WHEN frm.map_type = 'Mask' THEN
                         CapsPay.fn_mask_tk(COALESCE(tcg.tk9_val, ''), frm.tk9_val)
                       ELSE
                         COALESCE(tcg.tk9_val, '')
                     END AS tk9_val,
                     CASE
                       WHEN COALESCE(tcg.tk10_val, '') = '' THEN
                         COALESCE(tcg.tk10_val, '')
                       WHEN frm.map_type = 'Set' THEN
                         frm.tk10_val
                       WHEN frm.map_type = 'Mask' THEN
                         CapsPay.fn_mask_tk(COALESCE(tcg.tk10_val, ''), frm.tk10_val)
                       ELSE
                         COALESCE(tcg.tk10_val, '')
                     END AS tk10_val
          INTO       #tmp_timecard_gross_remap
          FROM       Capspay.Tc_Timecard_Gross tcg
          INNER JOIN Capspay.Tc_Timecard_Day tcd ON tcd.timecard_day_id = tcg.timecard_day_id
                                                    AND tcd.is_deleted = 0
                                                    AND tcg.is_deleted = 0
          INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = tcd.timecard_header_id
                                                       AND tch.is_deleted = 0
          INNER JOIN Capspay.Pa_Batch pb ON tch.batch_id = pb.batch_id
                                            AND pb.is_deleted = 0
          INNER JOIN Capspay.Cl_Project proj ON pb.project_id = proj.project_id
                                                AND proj.is_deleted = 0
          INNER JOIN Capspay.Tc_Fringe tcf ON tcf.tc_fringe_id = tcg.tc_fringe_payout_id
                                              AND tcf.is_deleted = 0
          INNER JOIN Capspay.Fr_Fringe_Line frl ON frl.fr_fringe_line_id = tcf.fr_fringe_line_id
                                                   AND frl.is_deleted = 0
          INNER JOIN Capspay.Fr_Fringe_Mapping frm ON frm.fr_fringe_type_id = frl.fr_fringe_type_id
                                                      AND frm.fr_fringe_rule_id = frl.fr_fringe_rule_id
                                                      AND frm.client_id = proj.client_id
                                                      AND frm.is_deleted = 0
          WHERE      pb.batch_id = @P_Batch_Id_New
                     AND (frm.day_keys = 'all'
                           OR (tcg.tk1_val BETWEEN frm.tk1_from AND frm.tk1_to
                               AND (frm.tk2_to <= ''
                                     OR tcg.tk2_val BETWEEN frm.tk2_from AND frm.tk2_to)
                               AND (frm.tk3_to <= ''
                                     OR tcg.tk3_val BETWEEN frm.tk3_from AND frm.tk3_to)
                               AND (frm.tk4_to <= ''
                                     OR tcg.tk4_val BETWEEN frm.tk4_from AND frm.tk4_to)
                               AND (frm.tk5_to <= ''
                                     OR tcg.tk5_val BETWEEN frm.tk5_from AND frm.tk5_to)
                               AND (COALESCE(frm.tk6_to, '') <= ''
                                     OR COALESCE(tcg.tk6_val, '') BETWEEN COALESCE(frm.tk6_from, '') AND COALESCE(frm.tk6_to, ''))
                               AND (COALESCE(frm.tk7_to, '') <= ''
                                     OR COALESCE(tcg.tk7_val, '') BETWEEN COALESCE(frm.tk7_from, '') AND COALESCE(frm.tk7_to, ''))
                               AND (COALESCE(frm.tk8_to, '') <= ''
                                     OR COALESCE(tcg.tk8_val, '') BETWEEN COALESCE(frm.tk8_from, '') AND COALESCE(frm.tk8_to, ''))
                               AND (COALESCE(frm.tk9_to, '') <= ''
                                     OR COALESCE(tcg.tk9_val, '') BETWEEN COALESCE(frm.tk9_from, '') AND COALESCE(frm.tk9_to, ''))
                               AND (COALESCE(frm.tk10_to, '') <= ''
                                     OR COALESCE(tcg.tk10_val, '') BETWEEN COALESCE(frm.tk10_from, '') AND COALESCE(frm.tk10_to, ''))))

          UPDATE Capspay.Tc_Timecard_Gross
          SET    tk1_val = zz.tk1_val,
                 tk2_val = zz.tk2_val,
                 tk3_val = zz.tk3_val,
                 tk4_val = zz.tk4_val,
                 tk5_val = zz.tk5_val,
                 tk6_val = zz.tk6_val,
                 tk7_val = zz.tk7_val,
                 tk8_val = zz.tk8_val,
                 tk9_val = zz.tk9_val,
                 tk10_val = zz.tk10_val
          FROM   Capspay.Tc_Timecard_Gross tcg,
                 #tmp_timecard_gross_remap zz
          WHERE  tcg.timecard_gross_id = zz.timecard_gross_id

          IF OBJECT_ID('tempdb..#tmp_timecard_gross_remap') IS NOT NULL
            DROP TABLE #tmp_timecard_gross_remap

          --
          -- Now insert pay_card_gross rows
          --
          IF OBJECT_ID('tempdb..#tmp_batch_pcg_inserts') IS NOT NULL
            DROP TABLE #tmp_batch_pcg_inserts

          SELECT *
          INTO   #tmp_batch_pcg_inserts
          FROM   (SELECT          pb.batch_id,
                                  tch.timecard_header_id,
                                  tcd.timecard_day_id,
                                  tcg.timecard_gross_id,
                                  NULL AS idTimecard_expense,
                                  NULL AS idTimecard_other_pay,
                                  proj.client_id,
                                  proj.project_id,
                                  cl_emp.eor_employee_id,
                                  tch.project_employee_id,
                                  tch.contract_id,
                                  un.union_id,
                                  un_cont.union_local_id,
                                  tch.hire_location_id,
                                  tch.voucher_number,
                                  tcd.location_id,
                                  COALESCE(eo.occupation_id, tcheo.occupation_id) AS idOccupation,
                                  COALESCE(sched_occ.schedule_occupation_id, tcd.schedule_occupation_id, tcheo.schedule_occupation_id) AS idScheduleOccupation,
                                  tcd.work_status,
                                  tcd.g_work_zone,
                                  tcd.g_is_on_prod,
                                  occ_code,
                                  sched_occ.[description] AS x_occ_description,
                                  tcd.pay_rate,
                                  CASE
                                    WHEN tch.rate_units = 'W'
                                         AND tcg.pay_type_code NOT LIKE 'FR-%' -- AND sched.on_call_ind = 1 
                                         AND tch.guarantee_hours > 0
                                         AND tch.guarantee_days > 0 THEN
                                      tcg.g_calc_pay_rate / (tch.guarantee_hours / tch.guarantee_days)
                                    WHEN tcg.pay_type_code NOT LIKE 'FR-%' THEN
                                      tcg.g_calc_pay_rate
                                    ELSE
                                      COALESCE(tcg.g_gross, 0.00)
                                  END AS hourly_pay_rate,--g_Calc_pay_rate,
                                  --    tcg.g_Calc_pay_rate,    
                                  tcd.hourly_ot_rate,
                                  tcd.g_guarantee_hours,
                                  CASE
                                    WHEN tch.timecard_type_id = 2
                                         AND tch.rate_units = 'W'
                                         AND tcg.pay_type_code IN('WEEK', 'PWEEK', 'WOT') THEN
                                      COALESCE(minmax.mindate, tcd.g_date)
                                    ELSE
                                      tcd.g_date
                                  END AS x_work_start_date,
                                  CASE
                                    WHEN tch.timecard_type_id = 2
                                         AND tch.rate_units = 'W'
                                         AND tcg.pay_type_code IN('WEEK', 'PWEEK', 'WOT') THEN
                                      COALESCE(minmax.maxdate, tcd.g_date)
                                    ELSE
                                      tcd.g_date
                                  END AS x_work_end_date,
                                  tcd.g_grid_index AS gGridIndex,
                                  COALESCE(eo.rate_units, tcheo.rate_units) AS rate_units,
                                  tcd.g_work_day_num,
                                  loc.loc_state AS work_state,
                                  CASE
                                    WHEN cl_type.client_type = 'COMMERCIAL' THEN
                                      CASE
                                        WHEN COALESCE(tcg.tk1_val, '') > '' THEN
                                          COALESCE((CASE
                                                      WHEN (LEN(RTRIM(LTRIM(tcg.tk1_val))) < 3
                                                            AND LEN(RTRIM(LTRIM(tcg.tk1_val))) > 0) THEN
                                                        RIGHT(REPLICATE('0', 3) + LEFT(tcg.tk1_val, 3), 3)
                                                      ELSE
                                                        tcg.tk1_val
                                                    END), '')
                                        ELSE
                                          CASE
                                            WHEN COALESCE(tcd.tk1_val, '') > '' THEN
                                              COALESCE((CASE
                                                          WHEN (LEN(RTRIM(LTRIM(tcd.tk1_val))) < 3
                                                                AND LEN(RTRIM(LTRIM(tcd.tk1_val))) > 0) THEN
                                                            RIGHT(REPLICATE('0', 3) + LEFT(tcd.tk1_val, 3), 3)
                                                          ELSE
                                                            tcd.tk1_val
                                                        END), '')
                                            ELSE
                                              COALESCE((CASE
                                                          WHEN (LEN(RTRIM(LTRIM(tch_tk.tk1_val))) < 3
                                                                AND LEN(RTRIM(LTRIM(tch_tk.tk1_val))) > 0) THEN
                                                            RIGHT(REPLICATE('0', 3) + LEFT(tch_tk.tk1_val, 3), 3)
                                                          ELSE
                                                            tch_tk.tk1_val
                                                        END), '')
                                          END
                                      END
                                    ELSE
                                      CASE
                                        WHEN COALESCE(tcg.tk1_val, '') > '' THEN
                                          COALESCE(tcg.tk1_val, '')
                                        ELSE
                                          CASE
                                            WHEN COALESCE(tcd.tk1_val, '') > '' THEN
                                              COALESCE(tcd.tk1_val, '')
                                            ELSE
                                              COALESCE(tch_tk.tk1_val, '')
                                          END
                                      END
                                  END AS tk1_val,
                                  CASE
                                    WHEN COALESCE(tcg.tk2_val, '') > '' THEN
                                      COALESCE(tcg.tk2_val, '')
                                    ELSE
                                      CASE
                                        WHEN COALESCE(tcd.tk2_val, '') > '' THEN
                                          COALESCE(tcd.tk2_val, '')
                                        ELSE
                                          COALESCE(tch_tk.tk2_val, '')
                                      END
                                  END AS tk2_val,
                                  CASE
                                    WHEN COALESCE(tcg.tk3_val, '') > '' THEN
                                      COALESCE(tcg.tk3_val, '')
                                    ELSE
                                      CASE
                                        WHEN COALESCE(tcd.tk3_val, '') > '' THEN
                                          COALESCE(tcd.tk3_val, '')
                                        ELSE
                                          COALESCE(tch_tk.tk3_val, '')
                                      END
                                  END AS tk3_val,
                                  CASE
                                    WHEN COALESCE(tcg.tk4_val, '') > '' THEN
                                      COALESCE(tcg.tk4_val, '')
                                    ELSE
                                      CASE
                                        WHEN COALESCE(tcd.tk4_val, '') > '' THEN
                                          COALESCE(tcd.tk4_val, '')
                                        ELSE
                                          COALESCE(tch_tk.tk4_val, '')
                                      END
                                  END AS tk4_val,
                                  CASE
                                    WHEN COALESCE(tcg.tk5_val, '') > '' THEN
                                      COALESCE(tcg.tk5_val, '')
                                    ELSE
                                      CASE
                                        WHEN COALESCE(tcd.tk5_val, '') > '' THEN
                                          COALESCE(tcd.tk5_val, '')
                                        ELSE
                                          COALESCE(tch_tk.tk5_val, '')
                                      END
                                  END AS tk5_val,
                                  CASE
                                    WHEN COALESCE(tcg.tk6_val, '') > '' THEN
                                      COALESCE(tcg.tk6_val, '')
                                    ELSE
                                      CASE
                                        WHEN COALESCE(tcd.tk6_val, '') > '' THEN
                                          COALESCE(tcd.tk6_val, '')
                                        ELSE
                                          COALESCE(tch_tk.tk6_val, '')
                                      END
                                  END AS tk6_val,
                                  CASE
                                    WHEN COALESCE(tcg.tk7_val, '') > '' THEN
                                      COALESCE(tcg.tk7_val, '')
                                    ELSE
                                      CASE
                                        WHEN COALESCE(tcd.tk7_val, '') > '' THEN
                                          COALESCE(tcd.tk7_val, '')
                                        ELSE
                                          COALESCE(tch_tk.tk7_val, '')
                                      END
                                  END AS tk7_val,
                                  CASE
                                    WHEN COALESCE(tcg.tk8_val, '') > '' THEN
                                      COALESCE(tcg.tk8_val, '')
                                    ELSE
                                      CASE
                                        WHEN COALESCE(tcd.tk8_val, '') > '' THEN
                                          COALESCE(tcd.tk8_val, '')
                                        ELSE
                                          COALESCE(tch_tk.tk8_val, '')
                                      END
                                  END AS tk8_val,
                                  CASE
                                    WHEN COALESCE(tcg.tk9_val, '') > '' THEN
                                      COALESCE(tcg.tk9_val, '')
                                    ELSE
                                      CASE
                                        WHEN COALESCE(tcd.tk9_val, '') > '' THEN
                                          COALESCE(tcd.tk9_val, '')
                                        ELSE
                                          COALESCE(tch_tk.tk9_val, '')
                                      END
                                  END AS tk9_val,
                                  CASE
                                    WHEN COALESCE(tcg.tk10_val, '') > '' THEN
                                      COALESCE(tcg.tk10_val, '')
                                    ELSE
                                      CASE
                                        WHEN COALESCE(tcd.tk10_val, '') > '' THEN
                                          COALESCE(tcd.tk10_val, '')
                                        ELSE
                                          COALESCE(tch_tk.tk10_val, '')
                                      END
                                  END AS tk10_val,
                                  tcg.pay_type_code,
                                  CASE
                                    WHEN sugm.pay_type_code IS NULL THEN
                                      '---'
                                    ELSE
                                      sugm.pay_type_code
                                  END AS am_pay_code,
                                  CASE
                                    WHEN tcg.g_hours != 0
                                         AND tcg.pay_type_code NOT LIKE 'FR-%' THEN
                                      tcg.g_calc_pay_rate
                                    ELSE
                                      COALESCE(tcg.g_gross, 0.00)
                                  END AS x_calc_pay_rate,
                                  tcg.g_mult,
                                  SUM(CASE
                                        WHEN tcg.g_hours != 0
                                             AND tcg.pay_type_code NOT LIKE 'FR-%' THEN
                                          tcg.g_hours
                                        WHEN isnull(CONVERT(VARCHAR, tcg.pay_type_code), '') = 'MP' THEN
                                          isnull(g_mp1units, 0) + isnull(g_mp2units, 0)
                                        WHEN COALESCE(tcg.timecard_gross_id, 0) = 0 THEN
                                          0
                                        ELSE
                                          1
                                      END) AS pay_units,
                                  SUM(isnull(tcg.g_gross, 0)) AS g_gross,
                                  SUM(CASE
                                        WHEN tcg.is_actual_work = 1 THEN
                                          isnull(tcg.g_hours, 0)
                                        ELSE
                                          0
                                      END) AS actual_work_hours,
                                  isnull(SUM(CASE
                                               WHEN pt.is_fringeable = 0 THEN
                                                 0.00
                                               WHEN tcd.g_pension_hours > 0
                                                    AND COALESCE(tcg.timecard_gross_id, 0) > 0 THEN
                                                 tcg.g_pension_hours
                                               WHEN tcd.g_pension_hours = 0
                                                    AND COALESCE(tcg.timecard_gross_id, 0) > 0 THEN
                                                 tcg.g_hours
                                               ELSE
                                                 0
                                             END), 0) AS pension_hours,
                                  COALESCE(sugm.sort_order, 10) AS sortOrder,
                                  pt.pay_type_id,
                                  pt.is_multiple,
                                  pt.is_usage,
                                  pt.is_other_pay,
                                  CASE
                                    WHEN tcg.g_mult BETWEEN 100 AND 8000 THEN
                                      ROUND(CONVERT(DECIMAL, tcg.g_mult) / 100, 4)
                                    ELSE
                                      pt.scale
                                  END AS scale,
                                  pt.is_vacation,
                                  pt.is_holiday,
                                  pt.is_misc,
                                  pt.is_expense,
                                  pt.is_taxable,
                                  pt.is_compable,
                                  pt.is_fringeable,
                                  pt.is_commissionable,
                                  pt.is_feesable,
                                  CASE
                                    WHEN emptype.employee_type_id != 2 THEN
                                      pt.rev_mask
                                    ELSE
                                      pt.rev_mask_corp
                                  END AS rev_mask,
                                  CASE
                                    WHEN emptype.employee_type_id != 2 THEN
                                      pt.exp_mask
                                    ELSE
                                      pt.exp_mask_corp
                                  END AS exp_mask,
                                  CASE
                                    WHEN tcd.g_work_zone = 'Distant' THEN
                                      CASE
                                        WHEN COALESCE(hsr.distant_hourly_scale_rate, 0) > 0 THEN
                                          hsr.distant_hourly_scale_rate
                                        WHEN cl_type.client_type = 'COMMERCIAL' THEN
                                          COALESCE(hsr.hourly_scale_rate, 0)
                                        ELSE
                                          0.00
                                      END
                                    ELSE
                                      COALESCE(hsr.hourly_scale_rate, 0)
                                  END AS hourly_scale_rate,
                                  CASE
                                    WHEN COALESCE(hsr.benefit_hourly_scale_rate, 0) > 0 THEN
                                      COALESCE(hsr.benefit_hourly_scale_rate, 0)
                                    ELSE
                                      CASE
                                        WHEN tcd.g_work_zone = 'Distant' THEN
                                          CASE
                                            WHEN COALESCE(hsr.distant_hourly_scale_rate, 0) > 0 THEN
                                              hsr.distant_hourly_scale_rate
                                            WHEN cl_type.client_type = 'COMMERCIAL' THEN
                                              COALESCE(hsr.hourly_scale_rate, 0)
                                            ELSE
                                              0.00
                                          END
                                        ELSE
                                          COALESCE(hsr.hourly_scale_rate, 0)
                                      END
                                  END AS benefit_hourly_scale_rate,
                                  COALESCE(pt.is_supplemental_pay, 0) AS is_supplemental_pay,
                                  0 AS is_exp_sep_check,
                                  COALESCE(proj_loc.geocode, loc.geocode) AS geocode,
                                  0 AS deleted,
                                  0 AS update_count,
                                  GETDATE() AS create_datetime,
                                  GETDATE() AS update_datetime,
                                  @P_User_Id AS update_user
                  FROM            Capspay.Tc_Timecard_Header tch
                  INNER JOIN      Capspay.Pa_Batch pb ON tch.batch_id = pb.batch_id
                                                         AND 0 = pb.is_deleted
                                                         AND 0 = tch.is_deleted
                  INNER JOIN      Capspay.Em_Occupation tcheo ON tcheo.occupation_id = tch.occupation_id
                  INNER JOIN      Capspay.Tc_Timecard_Day tcd ON tch.timecard_header_id = tcd.timecard_header_id
                                                                 AND 0 = tcd.is_deleted
                  LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_adjustment_id = tch.timecard_header_id
                                                                                AND tcha.is_deleted = 0
                  INNER JOIN      Capspay.Cl_Project proj ON proj.project_id = pb.project_id
                                                             AND proj.is_deleted = 0
                  LEFT JOIN       Capspay.Su_Tracking_Key_Set tks ON proj.tracking_key_set_id = tks.tracking_key_set_id
                                                                     AND tks.is_deleted = 0
                  INNER JOIN      Capspay.Cl_Client cl ON cl.client_id = proj.client_id
                                                          AND cl.is_deleted = 0
                  LEFT OUTER JOIN Capspay.Cl_Client_Type cl_type ON cl_type.client_type_id = cl.client_type_id
                                                                    AND cl_type.is_deleted = 0
                  INNER JOIN      Capspay.Tc_Timecard_Gross tcg ON tcd.timecard_day_id = tcg.timecard_day_id
                                                                   AND tcg.is_deleted = 0
                  INNER JOIN      Capspay.Em_Project_Employee proj_emp ON tch.project_employee_id = proj_emp.project_employee_id
                  INNER JOIN      Capspay.Em_Employee cl_emp ON cl_emp.employee_id = proj_emp.employee_id
                  INNER JOIN      Capspay.Hg_Schedule sched ON proj_emp.schedule_id = sched.schedule_id
                                                               AND 0 = sched.is_deleted
                  LEFT JOIN       Capspay.Su_Location loc ON tcd.location_id = loc.location_id
                                                             AND 0 = loc.is_deleted
                  LEFT JOIN       Capspay.Cl_Project_Location proj_loc ON tcd.location_id = proj_loc.location_id
                                                                          AND proj.project_id = proj_loc.project_id
                                                                          AND 0 = proj_loc.is_deleted
                  LEFT JOIN       Capspay.Hg_Schedule_Occupation sched_occ ON sched_occ.schedule_occupation_id = COALESCE(tcg.schedule_occupation_id, tcd.schedule_occupation_id,
                                                                                                                 tcheo.schedule_occupation_id)
                  LEFT JOIN       Capspay.Em_Occupation eo ON tcd.occupation_id = eo.occupation_id
                                                              AND eo.is_deleted = 0
                  INNER JOIN      Capspay.Hg_Union_Contract un_cont ON sched.union_contract_id = un_cont.union_contract_id
                                                                       AND 0 = un_cont.is_deleted
                  INNER JOIN      Capspay.Hg_Contract cont ON cont.contract_id = un_cont.contract_id
                                                              AND 0 = cont.is_deleted
                  INNER JOIN      Capspay.Ax_Union_Local un ON un.union_local_id = tch.union_local_id
                                                               AND un.is_deleted = 0
                  LEFT OUTER JOIN Capspay.Eo_Eor_Employee eemp ON cl_emp.eor_employee_id = eemp.eor_employee_id
                                                                  AND eemp.is_deleted = 0
                  LEFT OUTER JOIN Capspay.Aa_Employee_Type emptype ON emptype.employee_type_id = eemp.employee_type_id
                  LEFT OUTER JOIN Capspay.Su_Paytype_Mapping sugm ON sugm.gross_mapping_id = (SELECT TOP(1) gm.gross_mapping_id
                                                                                              FROM   Capspay.Su_Paytype_Mapping gm
                                                                                              WHERE  gm.g_mult = tcg.g_mult
                                                                                                     AND gm.is_deleted = 0
                                                                                                     AND (gm.htg_pay_code = '*'
                                                                                                           OR gm.htg_pay_code = tcg.pay_type_code)
                                                                                                     AND (gm.day_number IS NULL
                                                                                                           OR (gm.day_number = '5'
                                                                                                               AND tcd.g_work_day_num < 6)
                                                                                                           OR (gm.day_number = '6'
                                                                                                               AND tcd.g_work_day_num = 6)
                                                                                                           OR (gm.day_number = '7'
                                                                                                               AND tcd.g_work_day_num = 7))
                                                                                                     AND (gm.work_status_desc IS NULL
                                                                                                           OR gm.work_status_desc = tcd.work_status)
                                                                                                     AND (gm.contract_id IS NULL
                                                                                                           OR gm.contract_id = cont.contract_id)
                                                                                                     AND (gm.union_contract_id IS NULL
                                                                                                           OR gm.union_contract_id = un_cont.union_contract_id)
                                                                                                     AND (gm.schedule_id IS NULL
                                                                                                           OR gm.schedule_id = sched.schedule_id)
                                                                                                     AND (gm.schedule_occupation_id IS NULL
                                                                                                           OR gm.schedule_occupation_id = sched_occ.schedule_occupation_id)
                                                                                                     AND (gm.incl_gold_hrs_in_weekly_gty IS NULL
                                                                                                           OR gm.incl_gold_hrs_in_weekly_gty <= ' '
                                                                                                           OR (gm.incl_gold_hrs_in_weekly_gty = 'Y'
                                                                                                               AND cl.incl_gold_hrs_in_weekly_gty = 1)
                                                                                                           OR (gm.incl_gold_hrs_in_weekly_gty = 'N'
                                                                                                               AND cl.incl_gold_hrs_in_weekly_gty = 0))
                                                                                              ORDER  BY
                                                                                               CASE
                                                                                                 WHEN gm.htg_pay_code != '*' THEN
                                                                                                   not_null_count + 2000000
                                                                                                 ELSE
                                                                                                   not_null_count
                                                                                               END DESC,
                                                                                               sort_order DESC)
                  LEFT OUTER JOIN(SELECT     tch.timecard_header_id AS minMaxIdTimecardHeader,
                                             MIN(tcd.g_date) AS minDate,
                                             MAX(tcd.g_date) AS maxDate
                                  FROM       Capspay.Tc_Timecard_Day tcd
                                  INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = tcd.timecard_header_id
                                                                               AND tch.is_deleted = 0
                                  WHERE      tch.batch_id = @P_Batch_Id_New
                                             AND tcd.is_deleted = 0
                                             AND tch.timecard_type_id = 2
                                             AND tch.rate_units = 'W'
                                  GROUP      BY
                                   tch.timecard_header_id,
                                   tch.start_of_week) minmax ON minmax.minmaxidtimecardheader = tch.timecard_header_id
                                                                AND (tcd.g_date = minmax.mindate
                                                                      OR tcd.g_date = minmax.maxdate)
                  LEFT JOIN       Capspay.Pr_Pay_Type pt ON pt.pay_type = CASE
                                                                            WHEN sugm.pay_type_code IS NULL THEN
                                                                              '---'
                                                                            ELSE
                                                                              sugm.pay_type_code
                                                                          END
                                                            AND pt.is_deleted = 0
                  LEFT OUTER JOIN Capspay.Hg_Scale_Rate hsr ON hsr.is_deleted = 0
                                                               AND hsr.schedule_occupation_id = sched_occ.schedule_occupation_id
                                                               AND (hsr.scale_rate_id = (SELECT TOP(1) dr.scale_rate_id
                                                                                         FROM   Capspay.Hg_Scale_Rate dr
                                                                                         WHERE  dr.schedule_occupation_id = hsr.schedule_occupation_id
                                                                                                AND (dr.contract_type_id = proj.contract_type_id
                                                                                                      OR dr.contract_type_id IS NULL)
                                                                                                AND tcd.g_date >= dr.effective_date
                                                                                         ORDER  BY
                                                                                          dr.contract_type_id DESC,
                                                                                          dr.effective_date DESC))
                  LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Tk tch_tk ON tch.timecard_header_id = tch_tk.timecard_header_id
                                                                          AND tch_tk.is_deleted = 0
                  WHERE           tch.batch_id = @P_Batch_Id_New
                                  AND tch.is_deleted = 0
                                  AND ISNULL(tcha.is_negative_adjustment,0) = 0
                  GROUP           BY
                    pb.batch_id,
                    tch.timecard_header_id,
                    tcd.timecard_day_id,
                    tch.contract_id,
                    un.union_id,
                    tch.hire_location_id,
                    tch.voucher_number,
                    tcd.location_id,
                    COALESCE(eo.occupation_id, tcheo.occupation_id),
                    COALESCE(sched_occ.schedule_occupation_id, tcd.schedule_occupation_id, tcheo.schedule_occupation_id),
                    tcd.work_status,
                    sched_occ.occ_code,
                    sched_occ.description,
                    tcd.pay_rate,
                    CASE
                      WHEN tch.rate_units = 'W'
                           AND tcg.pay_type_code NOT LIKE 'FR-%' -- AND sched.on_call_ind = 1 
                           AND tch.guarantee_hours > 0
                           AND tch.guarantee_days > 0 THEN
                        tcg.g_calc_pay_rate / (tch.guarantee_hours / tch.guarantee_days)
                      WHEN tcg.pay_type_code NOT LIKE 'FR-%' THEN
                        tcg.g_calc_pay_rate
                      ELSE
                        COALESCE(tcg.g_gross, 0.00)
                    END,
                    tcd.hourly_ot_rate,
                    tcd.g_guarantee_hours,
                    CASE
                      WHEN tch.timecard_type_id = 2
                           AND tch.rate_units = 'W'
                           AND tcg.pay_type_code IN('WEEK', 'PWEEK', 'WOT') THEN
                        COALESCE(minmax.mindate, tcd.g_date)
                      ELSE
                        tcd.g_date
                    END,
                    CASE
                      WHEN tch.timecard_type_id = 2
                           AND tch.rate_units = 'W'
                           AND tcg.pay_type_code IN('WEEK', 'PWEEK', 'WOT') THEN
                        COALESCE(minmax.maxdate, tcd.g_date)
                      ELSE
                        tcd.g_date
                    END,
                    tcd.g_grid_index,
                    --eo.rate_units,
                    COALESCE(eo.rate_units, tcheo.rate_units),
                    tcd.g_work_day_num,
                    loc.loc_state,
                    CASE
                      WHEN cl_type.client_type = 'COMMERCIAL' THEN
                        CASE
                          WHEN COALESCE(tcg.tk1_val, '') > '' THEN
                            COALESCE((CASE
                                        WHEN (LEN(RTRIM(LTRIM(tcg.tk1_val))) < 3
                                              AND LEN(RTRIM(LTRIM(tcg.tk1_val))) > 0) THEN
                                          RIGHT(REPLICATE('0', 3) + LEFT(tcg.tk1_val, 3), 3)
                                        ELSE
                                          tcg.tk1_val
                                      END), '')
                          ELSE
                            CASE
                              WHEN COALESCE(tcd.tk1_val, '') > '' THEN
                                COALESCE((CASE
                                            WHEN (LEN(RTRIM(LTRIM(tcd.tk1_val))) < 3
                                                  AND LEN(RTRIM(LTRIM(tcd.tk1_val))) > 0) THEN
                                              RIGHT(REPLICATE('0', 3) + LEFT(tcd.tk1_val, 3), 3)
                                            ELSE
                                              tcd.tk1_val
                                          END), '')
                              ELSE
                                COALESCE((CASE
                                            WHEN (LEN(RTRIM(LTRIM(tch_tk.tk1_val))) < 3
                                                  AND LEN(RTRIM(LTRIM(tch_tk.tk1_val))) > 0) THEN
                                              RIGHT(REPLICATE('0', 3) + LEFT(tch_tk.tk1_val, 3), 3)
                                            ELSE
                                              tch_tk.tk1_val
                                          END), '')
                            END
                        END
                      ELSE
                        CASE
                          WHEN COALESCE(tcg.tk1_val, '') > '' THEN
                            COALESCE(tcg.tk1_val, '')
                          ELSE
                            CASE
                              WHEN COALESCE(tcd.tk1_val, '') > '' THEN
                                COALESCE(tcd.tk1_val, '')
                              ELSE
                                COALESCE(tch_tk.tk1_val, '')
                            END
                        END
                    END,
                    CASE
                      WHEN COALESCE(tcg.tk2_val, '') > '' THEN
                        COALESCE(tcg.tk2_val, '')
                      ELSE
                        CASE
                          WHEN COALESCE(tcd.tk2_val, '') > '' THEN
                            COALESCE(tcd.tk2_val, '')
                          ELSE
                            COALESCE(tch_tk.tk2_val, '')
                        END
                    END,
                    CASE
                      WHEN COALESCE(tcg.tk3_val, '') > '' THEN
                        COALESCE(tcg.tk3_val, '')
                      ELSE
                        CASE
                          WHEN COALESCE(tcd.tk3_val, '') > '' THEN
                            COALESCE(tcd.tk3_val, '')
                          ELSE
                            COALESCE(tch_tk.tk3_val, '')
                        END
                    END,
                    CASE
                      WHEN COALESCE(tcg.tk4_val, '') > '' THEN
                        COALESCE(tcg.tk4_val, '')
                      ELSE
                        CASE
                          WHEN COALESCE(tcd.tk4_val, '') > '' THEN
                            COALESCE(tcd.tk4_val, '')
                          ELSE
                            COALESCE(tch_tk.tk4_val, '')
                        END
                    END,
                    CASE
                      WHEN COALESCE(tcg.tk5_val, '') > '' THEN
                        COALESCE(tcg.tk5_val, '')
                      ELSE
                        CASE
                          WHEN COALESCE(tcd.tk5_val, '') > '' THEN
                            COALESCE(tcd.tk5_val, '')
                          ELSE
                            COALESCE(tch_tk.tk5_val, '')
                        END
                    END,
                    CASE
                      WHEN COALESCE(tcg.tk6_val, '') > '' THEN
                        COALESCE(tcg.tk6_val, '')
                      ELSE
                        CASE
                          WHEN COALESCE(tcd.tk6_val, '') > '' THEN
                            COALESCE(tcd.tk6_val, '')
                          ELSE
                            COALESCE(tch_tk.tk6_val, '')
                        END
                    END,
                    CASE
                      WHEN COALESCE(tcg.tk7_val, '') > '' THEN
                        COALESCE(tcg.tk7_val, '')
                      ELSE
                        CASE
                          WHEN COALESCE(tcd.tk7_val, '') > '' THEN
                            COALESCE(tcd.tk7_val, '')
                          ELSE
                            COALESCE(tch_tk.tk7_val, '')
                        END
                    END,
                    CASE
                      WHEN COALESCE(tcg.tk8_val, '') > '' THEN
                        COALESCE(tcg.tk8_val, '')
                      ELSE
                        CASE
                          WHEN COALESCE(tcd.tk8_val, '') > '' THEN
                            COALESCE(tcd.tk8_val, '')
                          ELSE
                            COALESCE(tch_tk.tk8_val, '')
                        END
                    END,
                    CASE
                      WHEN COALESCE(tcg.tk9_val, '') > '' THEN
                        COALESCE(tcg.tk9_val, '')
                      ELSE
                        CASE
                          WHEN COALESCE(tcd.tk9_val, '') > '' THEN
                            COALESCE(tcd.tk9_val, '')
                          ELSE
                            COALESCE(tch_tk.tk9_val, '')
                        END
                    END,
                    CASE
                      WHEN COALESCE(tcg.tk10_val, '') > '' THEN
                        COALESCE(tcg.tk10_val, '')
                      ELSE
                        CASE
                          WHEN COALESCE(tcd.tk10_val, '') > '' THEN
                            COALESCE(tcd.tk10_val, '')
                          ELSE
                            COALESCE(tch_tk.tk10_val, '')
                        END
                    END,
                    CASE
                      WHEN sugm.pay_type_code IS NULL THEN
                        '---'
                      ELSE
                        sugm.pay_type_code
                    END,
                    CASE
                      WHEN tcg.g_hours != 0
                           AND tcg.pay_type_code NOT LIKE 'FR-%' THEN
                        tcg.g_calc_pay_rate
                      ELSE
                        COALESCE(tcg.g_gross, 0.00)
                    END,
                    COALESCE(sugm.sort_order, 10),
                    tch.timecard_header_id,
                    tcg.timecard_gross_id,
                    proj.client_id,
                    proj.project_id,
                    cl_emp.eor_employee_id,
                    tch.project_employee_id,
                    un_cont.union_local_id,
                    tcd.g_work_zone,
                    tcd.g_is_on_prod,
                    --tcd.occ_description,
                    tcd.g_grid_index,
                    loc.loc_state,
                    tcg.pay_type_code,
                    tcg.g_mult,
                    pt.pay_type_id,
                    pt.is_multiple,
                    pt.is_usage,
                    pt.is_other_pay,
                    CASE
                      WHEN tcg.g_mult BETWEEN 100 AND 8000 THEN
                        ROUND(CONVERT(DECIMAL, tcg.g_mult) / 100, 4)
                      ELSE
                        pt.scale
                    END,
                    pt.is_vacation,
                    pt.is_holiday,
                    pt.is_misc,
                    pt.is_expense,
                    pt.is_taxable,
                    pt.is_compable,
                    pt.is_fringeable,
                    pt.is_commissionable,
                    pt.is_feesable,
                    CASE
                      WHEN emptype.employee_type_id != 2 THEN
                        pt.rev_mask
                      ELSE
                        pt.rev_mask_corp
                    END,
                    CASE
                      WHEN emptype.employee_type_id != 2 THEN
                        pt.exp_mask
                      ELSE
                        pt.exp_mask_corp
                    END,
                    CASE
                      WHEN tcd.g_work_zone = 'Distant' THEN
                        CASE
                          WHEN COALESCE(hsr.distant_hourly_scale_rate, 0) > 0 THEN
                            hsr.distant_hourly_scale_rate
                          WHEN cl_type.client_type = 'COMMERCIAL' THEN
                            COALESCE(hsr.hourly_scale_rate, 0)
                          ELSE
                            0.00
                        END
                      ELSE
                        COALESCE(hsr.hourly_scale_rate, 0)
                    END,
                    CASE
                      WHEN COALESCE(hsr.benefit_hourly_scale_rate, 0) > 0 THEN
                        COALESCE(hsr.benefit_hourly_scale_rate, 0)
                      ELSE
                        CASE
                          WHEN tcd.g_work_zone = 'Distant' THEN
                            CASE
                              WHEN COALESCE(hsr.distant_hourly_scale_rate, 0) > 0 THEN
                                hsr.distant_hourly_scale_rate
                              WHEN cl_type.client_type = 'COMMERCIAL' THEN
                                COALESCE(hsr.hourly_scale_rate, 0)
                              ELSE
                                0.00
                            END
                          ELSE
                            COALESCE(hsr.hourly_scale_rate, 0)
                        END
                    END,
                    COALESCE(pt.is_supplemental_pay, 0),
                    COALESCE(proj_loc.geocode, loc.geocode)
                  UNION
                  SELECT          pb.batch_id,
                                  tch.timecard_header_id,
                                  NULL AS idTimecard_day,
                                  NULL AS idTimecard_gross,
                                  e.timecard_expense_id,
                                  NULL AS idTimecard_other_pay,
                                  proj.client_id,
                                  proj.project_id,
                                  cl_emp.eor_employee_id,
                                  tch.project_employee_id,
                                  tch.contract_id,
                                  un.union_id,
                                  un_cont.union_local_id,
                                  tch.hire_location_id,
                                  tch.voucher_number,
                                  loc.location_id,
                                  tch.occupation_id,
                                  sched_occ.schedule_occupation_id AS idScheduleOccupation,
                                  NULL AS work_status,
                                  '' AS g_work_zone,
                                  0 AS g_is_on_prod,
                                  sched_occ.occ_code AS occ_code,
                                  sched_occ.[description] AS x_occ_description,
                                  tch.pay_rate,
                                  tch.hourly_pay_rate,
                                  tch.hourly_ot_rate,
                                  tch.guarantee_hours,
                                  COALESCE(e.expense_date, tch.start_of_week) AS x_work_start_date,
                                  COALESCE(e.expense_date, tch.start_of_week) AS x_work_end_date,
                                  99 AS gGridIndex,
                                  eo.rate_units,
                                  99 AS g_work_day_num,
                                  loc.loc_state AS work_state,
                                  COALESCE(NULLIF(e.tk1_val, ''), tch_tk.tk1_val) AS tk1_val,
                                  COALESCE(NULLIF(e.tk2_val, ''), tch_tk.tk2_val) AS tk2_val,
                                  COALESCE(NULLIF(e.tk3_val, ''), tch_tk.tk3_val) AS tk3_val,
                                  COALESCE(NULLIF(e.tk4_val, ''), tch_tk.tk4_val) AS tk4_val,
                                  COALESCE(NULLIF(e.tk5_val, ''), tch_tk.tk5_val) AS tk5_val,
                                  COALESCE(NULLIF(e.tk6_val, ''), tch_tk.tk6_val) AS tk6_val,
                                  COALESCE(NULLIF(e.tk7_val, ''), tch_tk.tk7_val) AS tk7_val,
                                  COALESCE(NULLIF(e.tk8_val, ''), tch_tk.tk8_val) AS tk8_val,
                                  COALESCE(NULLIF(e.tk9_val, ''), tch_tk.tk9_val) AS tk9_val,
                                  COALESCE(NULLIF(e.tk10_val, ''), tch_tk.tk10_val) AS tk10_val,
                                  ed.expense_code AS pay_type_code,
                                  ed.am_pay_code AS am_pay_code,
                                  e.expense_rate AS x_calc_pay_rate,
                                  100 AS g_mult,
                                  expense_quantity AS pay_units,
                                  SUM(isnull(e.expense_amount, 0)) AS g_gross,
                                  0 AS actual_work_hours,
                                  0 AS pension_hours,
                                  100000 AS sortOrder,
                                  pt.pay_type_id,
                                  pt.is_multiple,
                                  pt.is_usage,
                                  pt.is_other_pay,
                                  pt.scale,
                                  pt.is_vacation,
                                  pt.is_holiday,
                                  pt.is_misc,
                                  pt.is_expense,
                                  pt.is_taxable,
                                  pt.is_compable,
                                  pt.is_fringeable,
                                  pt.is_commissionable,
                                  pt.is_feesable,
                                  CASE
                                    WHEN emptype.employee_type_id != 2 THEN
                                      pt.rev_mask
                                    ELSE
                                      pt.rev_mask_corp
                                  END AS rev_mask,
                                  CASE
                                    WHEN emptype.employee_type_id != 2 THEN
                                      pt.exp_mask
                                    ELSE
                                      pt.exp_mask_corp
                                  END AS exp_mask,
                                  0 AS hourly_scale_rate,
                                  0 AS benefit_hourly_scale_rate,
                                  COALESCE(pt.is_supplemental_pay, 0) AS is_supplemental_pay,
                                  0 AS is_exp_sep_check,
                                  COALESCE(proj_loc.geocode, loc.geocode) AS geocode,
                                  0 AS deleted,
                                  0 AS update_count,
                                  GETDATE() AS create_datetime,
                                  GETDATE() AS update_datetime,
                                  @P_User_Id AS update_user
                  FROM            Capspay.Pa_Batch pb
                  INNER JOIN      Capspay.Tc_Timecard_Header tch ON pb.batch_id = tch.batch_id
                                                                    AND 0 = tch.is_deleted
                                                                    AND 0 = pb.is_deleted
                  LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_adjustment_id = tch.timecard_header_id
                                                                                AND tcha.is_deleted = 0
                  INNER JOIN      Capspay.Cl_Project proj ON proj.project_id = pb.project_id
                                                             AND proj.is_deleted = 0
                  INNER JOIN      Capspay.Em_Project_Employee proj_emp ON tch.project_employee_id = proj_emp.project_employee_id
                  INNER JOIN      Capspay.Em_Employee cl_emp ON cl_emp.employee_id = proj_emp.employee_id
                  INNER JOIN      Capspay.Tc_Expense e ON tch.timecard_header_id = e.timecard_header_id
                                                          AND 0 = e.is_deleted
                  INNER JOIN      Capspay.As_Expense_Definition ed ON e.expense_definition_id = ed.expense_definition_id
                                                                      AND 0 = ed.is_deleted
                  LEFT JOIN       Capspay.Su_Location loc ON e.location_id = loc.location_id
                                                             AND 0 = loc.is_deleted
                  LEFT JOIN       Capspay.Cl_Project_Location proj_loc ON e.location_id = proj_loc.location_id
                                                                          AND proj.project_id = proj_loc.project_id
                                                                          AND 0 = proj_loc.is_deleted
                  LEFT JOIN       Capspay.Em_Occupation eo ON tch.occupation_id = eo.occupation_id
                                                              AND 0 = eo.is_deleted
                  LEFT JOIN       Capspay.Hg_Schedule_Occupation sched_occ ON eo.schedule_occupation_id = sched_occ.schedule_occupation_id
                                                                              AND 0 = sched_occ.is_deleted
                  INNER JOIN      Capspay.Hg_Schedule sched ON sched_occ.schedule_id = sched.schedule_id
                                                               AND 0 = sched.is_deleted
                  INNER JOIN      Capspay.Hg_Union_Contract un_cont ON sched.union_contract_id = un_cont.union_contract_id
                                                                       AND 0 = un_cont.is_deleted
                  LEFT JOIN       Capspay.Pr_Pay_Type pt ON ed.am_pay_code = pt.pay_type
                                                            AND pt.is_deleted = 0
                  LEFT OUTER JOIN Capspay.Eo_Eor_Employee eemp ON cl_emp.eor_employee_id = eemp.eor_employee_id
                                                                  AND eemp.is_deleted = 0
                  LEFT OUTER JOIN Capspay.Aa_Employee_Type emptype ON emptype.employee_type_id = eemp.employee_type_id
                  LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Tk tch_tk ON tch.timecard_header_id = tch_tk.timecard_header_id
                                                                          AND tch_tk.is_deleted = 0
                  LEFT OUTER JOIN Capspay.Ax_Union_Local un ON un.union_local_id = tch.union_local_id
                                                               AND un.is_deleted = 0
                  WHERE           pb.batch_id = @P_Batch_Id_New
                                  AND e.is_deleted = 0
                                  AND ISNULL(tcha.is_negative_adjustment,0) = 0
                  ---- AND (@idtimecard = 0 OR pc.idTimecard_header = @idtimecard)
                  GROUP           BY
                    pb.batch_id,
                    un_cont.union_local_id,
                    sched_occ.schedule_occupation_id,
                    sched_occ.occ_code,
                    sched_occ.[description],
                    COALESCE(e.expense_date, tch.start_of_week),
                    COALESCE(e.expense_date, tch.start_of_week),
                    eo.rate_units,
                    loc.loc_state,
                    COALESCE(NULLIF(e.tk1_val, ''), tch_tk.tk1_val),
                    COALESCE(NULLIF(e.tk2_val, ''), tch_tk.tk2_val),
                    COALESCE(NULLIF(e.tk3_val, ''), tch_tk.tk3_val),
                    COALESCE(NULLIF(e.tk4_val, ''), tch_tk.tk4_val),
                    COALESCE(NULLIF(e.tk5_val, ''), tch_tk.tk5_val),
                    COALESCE(NULLIF(e.tk6_val, ''), tch_tk.tk6_val),
                    COALESCE(NULLIF(e.tk7_val, ''), tch_tk.tk7_val),
                    COALESCE(NULLIF(e.tk8_val, ''), tch_tk.tk8_val),
                    COALESCE(NULLIF(e.tk9_val, ''), tch_tk.tk9_val),
                    COALESCE(NULLIF(e.tk10_val, ''), tch_tk.tk10_val),
                    ed.expense_code,
                    ed.am_pay_code,
                    e.expense_rate,
                    tch.timecard_header_id,
                    e.timecard_expense_id,
                    proj.client_id,
                    proj.project_id,
                    cl_emp.eor_employee_id,
                    tch.project_employee_id,
                    tch.contract_id,
                    un.union_id,
                    tch.hire_location_id,
                    tch.voucher_number,
                    loc.location_id,
                    tch.occupation_id,
                    sched_occ.schedule_occupation_id,
                    tch.pay_rate,
                    tch.hourly_pay_rate,
                    tch.hourly_ot_rate,
                    tch.guarantee_hours,
                    loc.loc_state,
                    ed.expense_code,
                    ed.am_pay_code,
                    e.expense_rate,
                    expense_quantity,
                    pt.pay_type_id,
                    pt.is_multiple,
                    pt.is_usage,
                    pt.is_other_pay,
                    pt.scale,
                    pt.is_vacation,
                    pt.is_holiday,
                    pt.is_misc,
                    pt.is_expense,
                    pt.is_taxable,
                    pt.is_compable,
                    pt.is_fringeable,
                    pt.is_commissionable,
                    pt.is_feesable,
                    CASE
                      WHEN emptype.employee_type_id != 2 THEN
                        pt.rev_mask
                      ELSE
                        pt.rev_mask_corp
                    END,
                    CASE
                      WHEN emptype.employee_type_id != 2 THEN
                        pt.exp_mask
                      ELSE
                        pt.exp_mask_corp
                    END,
                    COALESCE(pt.is_supplemental_pay, 0),
                    COALESCE(proj_loc.geocode, loc.geocode)) AS TabAl

          --
          -- Now insert pay_card_gross rows
          --
          INSERT INTO Capspay.Tc_Timecard_Gross
                      (timecard_header_id,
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
                       --g_mp1units,
                       --g_mp2units,
                       --g_is_force,
                       g_calc_pay_rate,
                       g_mult,
                       g_hours,
                       g_gross,
                       --is_actual_work,
                       is_pensionable,
                       is_compable,
                       --is_billable,
                       is_holidayable,
                       is_vacationable,
                       is_taxable,
                       g_pension_hours,
                       --is_from_calc,
                       --schedule_occupation_id,
                       --tc_fringe_payout_id,
                       --tc_timecard_day_hnw_payout_id,
                       is_deleted,
                       update_count,
                       updated_on,
                       updated_by,
                       --temp_id,
                       hourly_scale_rate,
                       benefit_hourly_scale_rate,
                       pay_type_id,
                       scale,
                       --job_gl,
                       --proj_gl,
                       --work_div,
                       --work_dept,
                       --is_hide_rate,
                       --is_override_sick_time_hours,
                       --sick_time_hours,
                       --is_override_pay_amount,
                       work_state,
                       actual_work_hours,
                       --sort_order,
                       is_multiple,
                       is_usage,
                       exp_mask,
                       --exp_mask_corp,
                       is_commissionable,
                       is_expense,
                       is_feesable,
                       is_misc,
                       is_other_pay,
                       is_supplemental_pay,
                       rev_mask
          --rev_mask_corp
          )
          SELECT timecard_header_id,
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
                 am_pay_code,
                 --g_mp1units,
                 --g_mp2units,
                 --g_is_force,
                 x_calc_pay_rate,
                 g_mult,
                 pay_units,
                 g_gross,
                 --is_actual_work,
                 is_fringeable,
                 is_compable,
                 --is_billable,
                 is_holiday,
                 is_vacation,
                 is_taxable,
                 pension_hours,
                 --is_from_calc,
                 --schedule_occupation_id,
                 --tc_fringe_payout_id,
                 --tc_timecard_day_hnw_payout_id,
                 deleted,
                 update_count,
                 update_datetime,
                 update_user,
                 hourly_scale_rate,
                 benefit_hourly_scale_rate,
                 pay_type_id,
                 scale,
                 --job_gl,
                 --proj_gl,
                 --work_div,
                 --work_dept,
                 --is_hide_rate,
                 --is_override_sick_time_hours,
                 --sick_time_hours,
                 --is_override_pay_amount,
                 work_state,
                 actual_work_hours,
                 --sort_order,
                 is_multiple,
                 is_usage,
                 exp_mask,
                 --exp_mask_corp,
                 is_commissionable,
                 is_expense,
                 is_feesable,
                 is_misc,
                 is_other_pay,
                 is_supplemental_pay,
                 rev_mask
          --rev_mask_corp
          FROM   #tmp_batch_pcg_inserts


		--Clear the temp id for further reuse
		UPDATE CapsPay.Tc_Timecard_Header
		SET Temp_Id=NULL
		WHERE Batch_Id=@P_Batch_Id_New

          IF OBJECT_ID('tempdb..#tmp_batch_pcg_inserts') IS NOT NULL
            DROP TABLE #tmp_batch_pcg_inserts

          COMMIT TRANSACTION;
      END Try

      BEGIN Catch
          ROLLBACK TRANSACTION;

          THROW;
      END Catch
  END

Go 
