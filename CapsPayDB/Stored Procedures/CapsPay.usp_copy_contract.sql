SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [CapsPay].[usp_copy_contract] @P_Contract_Id_Old INT,
                                               @P_Contract_Id_New INT,
                                               @P_User_Id  INT
AS
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

  BEGIN
      BEGIN TRY
          IF @P_Contract_Id_Old = 0
              OR @P_Contract_Id_New = 0
            RETURN

          BEGIN TRANSACTION

          INSERT INTO Capspay.Hg_Contract_Hire_Location
                      (hire_location_id,
                       contract_id,
                       is_deleted,
                       update_count,
                       updated_on,
                       updated_by)
          SELECT loc.hire_location_id,
                 @P_Contract_Id_New,
                 0 AS is_deleted,
                 0 AS update_count,
                 GETDATE() AS updated_on,
                 @P_User_Id AS updated_by
          FROM   Capspay.Hg_Contract_Hire_Location loc
          WHERE  loc.contract_id = @P_Contract_Id_Old
                 AND loc.is_deleted = 0

          INSERT INTO Capspay.Hg_Contract_Work_Location
                      (location_id,
                       contract_id,
                       is_deleted,
                       update_count,
                       updated_on,
                       updated_by)
          SELECT loc.location_id,
                 @P_Contract_Id_New,
                 0 AS is_deleted,
                 0 AS update_count,
                 GETDATE() AS updated_on,
                 @P_User_Id AS updated_by
          FROM   Capspay.Hg_Contract_Work_Location loc
          WHERE  loc.contract_id = @P_Contract_Id_Old
                 AND loc.is_deleted = 0

          INSERT INTO Capspay.Hg_Union_Contract
                      (contract_id,
                       union_local_id,
                       is_deleted,
                       update_count,
                       updated_on,
                       updated_by)
          SELECT     DISTINCT
                     @P_Contract_Id_New,
                     uc.union_local_id,
                     0 AS is_deleted,
                     0 AS update_count,
                     GETDATE() AS updated_on,
                     @P_User_Id AS updated_by
          FROM       Capspay.Hg_Union_Contract uc
          INNER JOIN Capspay.Ax_Union_Local ul ON uc.union_local_id = ul.union_local_id
                                                  AND ul.is_deleted = 0
          WHERE      uc.contract_id = @P_Contract_Id_Old
                     AND uc.is_deleted = 0

          INSERT INTO Capspay.Hg_Schedule
                      (union_contract_id,
                       schedule_code,
                       schedule_name,
                       description,
                       min_call_hrs,
                       guarantee_hrs,
                       guarantee_days,
                       distant_guarantee_hrs,
                       distant_guarantee_days,
                       is_exempt_ind,
                       is_on_call_ind,
                       is_weekly_ot,
                       is_pay_prod_fee,
                       is_pay_short_week_studio,
                       is_on_call_pay_same_as_non_exempt,
                       is_on_call_pay_gold_ot_only,
                       is_on_call_pay_mp,
                       is_on_call_pay_np,
                       is_on_call_pay_rv,
                       is_on_call_pay_ld,
                       timecard_type_id,
                       is_waive_2_of_150,
                       ot_hourly_cap,
                       max_mult_when_ot_cap_reached,
                       prem_cap_day_6,
                       prem_cap_day_7,
                       weekly_cap,
                       max_basic_hourly_rate,
                       sum_to_total,
                       gold_time_paid_gap_interval,
                       gold_time_unpaid_gap_interval,
                       is_scale_ot_ind,
                       is_hide_guarantee_hrs,
                       is_pay_at_scale_rate,
                       is_venue_high_time,
                       is_venue_rigging_time,
                       is_venue_const_time,
                       is_venue_loading_time,
                       is_venue_maint_costcode_time,
                       venue_maint_costcode_value,
                       is_2x_after_8hrs_1_pnt_5x,
                       is_pay_2nd_meal,
                       is_pay_wkly_unworked_hrs_at_1x,
                       is_auto_apply_wrap_grace,
                       is_suppress_daily_guar_for_wkly,
                       is_display_mp_msg,
                       is_suppress_mp_waived_msg,
                       is_stay_on_day7_until_break,
                       is_one_idle_breaks_wk,
                       is_venue_job_title_day_split,
                       is_disallow_pay_hourly,
                       is_disallow_pay_daily,
                       is_disallow_pay_weekly,
                       is_disallow_hourly_guarantee,
                       is_hide_drive_time,
                       is_deleted,
                       update_count,
                       updated_on,
                       updated_by)
          SELECT     DISTINCT
                     newuc.union_contract_id,
                     schedule_code,
                     schedule_name,
                     sch.description,
                     min_call_hrs,
                     guarantee_hrs,
                     guarantee_days,
                     distant_guarantee_hrs,
                     distant_guarantee_days,
                     is_exempt_ind,
                     is_on_call_ind,
                     is_weekly_ot,
                     is_pay_prod_fee,
                     is_pay_short_week_studio,
                     is_on_call_pay_same_as_non_exempt,
                     is_on_call_pay_gold_ot_only,
                     is_on_call_pay_mp,
                     is_on_call_pay_np,
                     is_on_call_pay_rv,
                     is_on_call_pay_ld,
                     timecard_type_id,
                     is_waive_2_of_150,
                     ot_hourly_cap,
                     max_mult_when_ot_cap_reached,
                     prem_cap_day_6,
                     prem_cap_day_7,
                     weekly_cap,
                     max_basic_hourly_rate,
                     sum_to_total,
                     gold_time_paid_gap_interval,
                     gold_time_unpaid_gap_interval,
                     is_scale_ot_ind,
                     is_hide_guarantee_hrs,
                     is_pay_at_scale_rate,
                     is_venue_high_time,
                     is_venue_rigging_time,
                     is_venue_const_time,
                     is_venue_loading_time,
                     is_venue_maint_costcode_time,
                     venue_maint_costcode_value,
                     is_2x_after_8hrs_1_pnt_5x,
                     is_pay_2nd_meal,
                     is_pay_wkly_unworked_hrs_at_1x,
                     is_auto_apply_wrap_grace,
                     is_suppress_daily_guar_for_wkly,
                     is_display_mp_msg,
                     is_suppress_mp_waived_msg,
                     is_stay_on_day7_until_break,
                     is_one_idle_breaks_wk,
                     is_venue_job_title_day_split,
                     is_disallow_pay_hourly,
                     is_disallow_pay_daily,
                     is_disallow_pay_weekly,
                     is_disallow_hourly_guarantee,
                     is_hide_drive_time,
                     0 AS is_deleted,
                     0 AS update_count,
                     GETDATE() AS updated_on,
                     @P_User_Id AS updated_by
          FROM       Capspay.Hg_Schedule sch
          INNER JOIN Capspay.Hg_Union_Contract uc ON sch.union_contract_id = uc.union_contract_id
          INNER JOIN Capspay.Hg_Union_Contract newuc ON newuc.contract_id = @P_Contract_Id_New
                                                        AND newuc.union_local_id = uc.union_local_id
          WHERE      uc.contract_id = @P_Contract_Id_Old
                     AND uc.is_deleted = 0
                     AND sch.is_deleted = 0

          --
          INSERT INTO Capspay.Hg_Schedule_Occupation
                      (schedule_id,
                       occ_code,
                       description,
                       am_occ_code,
                       guarantee_hours,
                       guarantee_days,
                       is_calc_prod_fee,
                       distant_guarantee_hours,
                       distant_guarantee_days,
                       wcomp_type_code,
                       wcomp_fee_override,
                       union_occ_code,
                       is_talent,
                       is_allowed_for_corp,
                       is_active,
                       is_deleted,
                       update_count,
                       updated_on,
                       updated_by)
          SELECT     DISTINCT
                     newsch.schedule_id,
                     so.occ_code,
                     so.description,
                     so.am_occ_code,
                     so.guarantee_hours,
                     so.guarantee_days,
                     so.is_calc_prod_fee,
                     so.distant_guarantee_hours,
                     so.distant_guarantee_days,
                     so.wcomp_type_code,
                     so.wcomp_fee_override,
                     so.union_occ_code,
                     so.is_talent,
                     so.is_allowed_for_corp,
                     so.is_active,
                     0 AS is_deleted,
                     0 AS update_count,
                     GETDATE() AS updated_on,
                     @P_User_Id AS updated_by
          FROM       Capspay.Hg_Schedule_Occupation so
          INNER JOIN Capspay.Hg_Schedule sch ON so.schedule_id = sch.schedule_id
          INNER JOIN Capspay.Hg_Union_Contract uc ON sch.union_contract_id = uc.union_contract_id
          INNER JOIN Capspay.Hg_Union_Contract newuc ON newuc.contract_id = @P_Contract_Id_New
                                                        AND newuc.union_local_id = uc.union_local_id
          INNER JOIN Capspay.Hg_Schedule newsch ON newsch.union_contract_id = newuc.union_contract_id
                                                   AND newsch.schedule_code = sch.schedule_code
          WHERE      uc.contract_id = @P_Contract_Id_Old
                     AND uc.is_deleted = 0
                     AND sch.is_deleted = 0
                     AND so.is_deleted = 0
                     AND so.is_active = 1

          --
          INSERT INTO Capspay.Hg_Scale_Rate
                      (schedule_occupation_id,
                       work_zone,
                       is_prod,
                       contract_type_id,
                       scale_rate,
                       distant_scale_rate,
                       rate_units,
                       hourly_scale_rate,
                       distant_hourly_scale_rate,
                       benefit_hourly_scale_rate,
                       hourly_scale_ot_rate,
                       distant_hourly_scale_ot_rate,
                       scale_prod_fee,
                       distant_scale_prod_fee,
                       scale_prod_fee_units,
                       effective_date,
                       is_deleted,
                       update_count,
                       updated_on,
                       updated_by)
          SELECT     newso.schedule_occupation_id,
                     sr.work_zone,
                     sr.is_prod,
                     sr.contract_type_id,
                     sr.scale_rate,
                     sr.distant_scale_rate,
                     sr.rate_units,
                     sr.hourly_scale_rate,
                     sr.distant_hourly_scale_rate,
                     sr.benefit_hourly_scale_rate,
                     sr.hourly_scale_ot_rate,
                     sr.distant_hourly_scale_ot_rate,
                     sr.scale_prod_fee,
                     sr.distant_scale_prod_fee,
                     sr.scale_prod_fee_units,
                     sr.effective_date,
                     0 AS isDeleted,
                     0 AS update_count,
                     GETDATE() AS updated_on,
                     @P_User_Id AS updated_by
          FROM       Capspay.Hg_Scale_Rate sr
          INNER JOIN Capspay.Hg_Schedule_Occupation so ON sr.schedule_occupation_id = so.schedule_occupation_id
          INNER JOIN Capspay.Hg_Schedule sch ON so.schedule_id = sch.schedule_id
          INNER JOIN Capspay.Hg_Union_Contract uc ON sch.union_contract_id = uc.union_contract_id
          INNER JOIN Capspay.Hg_Union_Contract newuc ON newuc.contract_id = @P_Contract_Id_New
                                                        AND newuc.union_local_id = uc.union_local_id
          INNER JOIN Capspay.Hg_Schedule newsch ON newsch.union_contract_id = newuc.union_contract_id
                                                   AND newsch.schedule_code = sch.schedule_code
          INNER JOIN Capspay.Hg_Schedule_Occupation newso ON newso.schedule_id = newsch.schedule_id
                                                             AND newso.occ_code = so.occ_code
                                                             AND newso.description = so.description
                                                             AND newso.am_occ_code = so.am_occ_code
          WHERE      uc.contract_id = @P_Contract_Id_Old
                     AND uc.is_deleted = 0
                     AND sch.is_deleted = 0
                     AND so.is_deleted = 0
                     AND sr.is_deleted = 0

          UPDATE Capspay.Hg_Ot_Rule_Assignment
          SET    is_deleted = 1
          WHERE  contract_id = @P_Contract_Id_New

          INSERT INTO Capspay.Hg_Ot_Rule_Assignment
                      (contract_id,
                       effective_date,
                       union_contract_id,
                       schedule_id,
                       schedule_occupation_id,
                       hire_location_id,
                       contract_type_id,
                       project_category_id,
                       project_special_rule_id,
                       holiday_code,
                       work_zone,
                       work_state,
                       is_prod,
                       budget_type_id,
                       ot_rule_id,
                       number_of_days_worked,
                       day_number,
                       is_deleted,
                       update_count,
                       updated_on,
                       updated_by)
          SELECT          @P_Contract_Id_New,
                          asg.effective_date,
                          newuc.union_contract_id,
                          newsch.schedule_id,
                          newso.schedule_occupation_id,
                          asg.hire_location_id,
                          asg.contract_type_id,
                          asg.project_category_id,
                          asg.project_special_rule_id,
                          asg.holiday_code,
                          asg.work_zone,
                          asg.work_state,
                          asg.is_prod,
                          asg.budget_type_id,
                          asg.ot_rule_id,
                          asg.number_of_days_worked,
                          asg.day_number,
                          0 AS is_deleted,
                          0 AS update_count,
                          GETDATE() AS updated_on,
                          @P_User_Id AS updated_by
          FROM            Capspay.Hg_Ot_Rule_Assignment asg
          LEFT OUTER JOIN Capspay.Hg_Union_Contract uc ON asg.union_contract_id = uc.union_contract_id
                                                          AND uc.is_deleted = 0
          LEFT OUTER JOIN Capspay.Hg_Schedule sch ON asg.schedule_id = sch.schedule_id
                                                     AND sch.is_deleted = 0
          LEFT OUTER JOIN Capspay.Hg_Schedule_Occupation so ON asg.schedule_occupation_id = so.schedule_occupation_id
                                                               AND so.is_deleted = 0
          LEFT OUTER JOIN Capspay.Hg_Union_Contract newuc ON newuc.contract_id = @P_Contract_Id_New
                                                             AND newuc.union_local_id = uc.union_local_id
          LEFT OUTER JOIN Capspay.Hg_Schedule newsch ON newsch.union_contract_id = newuc.union_contract_id
                                                        AND newsch.schedule_code = sch.schedule_code
          LEFT OUTER JOIN Capspay.Hg_Schedule_Occupation newso ON newso.schedule_id = newsch.schedule_id
                                                                  AND newso.occ_code = so.occ_code
                                                                  AND newso.description = so.description
                                                                  AND newso.am_occ_code = so.am_occ_code
          WHERE           asg.contract_id = @P_Contract_Id_Old
                          AND (uc.union_local_id IS NULL
                                OR uc.union_local_id = newuc.union_local_id)
                          AND (sch.schedule_code IS NULL
                                OR sch.schedule_code = newsch.schedule_code)
                          AND (so.occ_code IS NULL
                                OR so.occ_code = newso.occ_code)
                          AND asg.is_deleted = 0

          UPDATE Capspay.Hg_Meal_Penalty_Assignment
          SET    is_deleted = 1
          WHERE  contract_id = @P_Contract_Id_New

          INSERT INTO Capspay.Hg_Meal_Penalty_Assignment
                      (contract_id,
                       effective_date,
                       union_contract_id,
                       schedule_id,
                       schedule_occupation_id,
                       hire_location_id,
                       contract_type_id,
                       project_category_id,
                       project_special_rule_id,
                       work_zone,
                       work_state,
                       is_prod,
                       budget_type_id,
                       meal_penalty_id,
                       is_deleted,
                       update_count,
                       updated_on,
                       updated_by)
          SELECT          @P_Contract_Id_New,
                          asg.effective_date,
                          newuc.union_contract_id,
                          newsch.schedule_id,
                          newso.schedule_occupation_id,
                          asg.hire_location_id,
                          asg.contract_type_id,
                          asg.project_category_id,
                          asg.project_special_rule_id,
                          asg.work_zone,
                          asg.work_state,
                          asg.is_prod,
                          asg.budget_type_id,
                          asg.meal_penalty_id,
                          0 AS is_deleted,
                          0 AS update_count,
                          GETDATE() AS updated_on,
                          @P_User_Id AS updated_by
          FROM            Capspay.Hg_Meal_Penalty_Assignment asg
          LEFT OUTER JOIN Capspay.Hg_Union_Contract uc ON asg.union_contract_id = uc.union_contract_id
                                                          AND uc.is_deleted = 0
          LEFT OUTER JOIN Capspay.Hg_Schedule sch ON asg.schedule_id = sch.schedule_id
                                                     AND sch.is_deleted = 0
          LEFT OUTER JOIN Capspay.Hg_Schedule_Occupation so ON asg.schedule_occupation_id = so.schedule_occupation_id
                                                               AND so.is_deleted = 0
          LEFT OUTER JOIN Capspay.Hg_Union_Contract newuc ON newuc.contract_id = @P_Contract_Id_New
                                                             AND newuc.union_local_id = uc.union_local_id
          LEFT OUTER JOIN Capspay.Hg_Schedule newsch ON newsch.union_contract_id = newuc.union_contract_id
                                                        AND newsch.schedule_code = sch.schedule_code
          LEFT OUTER JOIN Capspay.Hg_Schedule_Occupation newso ON newso.schedule_id = newsch.schedule_id
                                                                  AND newso.occ_code = so.occ_code
                                                                  AND newso.description = so.description
                                                                  AND newso.am_occ_code = so.am_occ_code
          WHERE           asg.contract_id = @P_Contract_Id_Old
                          AND (uc.union_local_id IS NULL
                                OR uc.union_local_id = newuc.union_local_id)
                          AND (sch.schedule_code IS NULL
                                OR sch.schedule_code = newsch.schedule_code)
                          AND (so.occ_code IS NULL
                                OR so.occ_code = newso.occ_code)
                          AND asg.is_deleted = 0

          UPDATE Capspay.Hg_Consec_Day_Rule_Assignment
          SET    is_deleted = 1
          WHERE  contract_id = @P_Contract_Id_New

          INSERT INTO Capspay.Hg_Consec_Day_Rule_Assignment
                      (contract_id,
                       unworked_day_type,
                       work_status_desc,
                       day_number,
                       day_of_week,
                       union_contract_id,
                       schedule_id,
                       schedule_occupation_id,
                       hire_location_id,
                       contract_type_id,
                       project_category_id,
                       project_special_rule_id,
                       work_zone,
                       is_prod,
                       budget_type_id,
                       hg_consec_day_rule_id,
                       is_deleted,
                       update_count,
                       updated_on,
                       updated_by)
          SELECT          @P_Contract_Id_New,
                          asg.unworked_day_type,
                          asg.work_status_desc,
                          asg.day_number,
                          asg.day_of_week,
                          newuc.union_contract_id,
                          newsch.schedule_id,
                          newso.schedule_occupation_id,
                          asg.hire_location_id,
                          asg.contract_type_id,
                          asg.project_category_id,
                          asg.project_special_rule_id,
                          asg.work_zone,
                          asg.is_prod,
                          asg.budget_type_id,
                          asg.hg_consec_day_rule_id,
                          0 AS is_deleted,
                          0 AS update_count,
                          GETDATE() AS updated_on,
                          @P_User_Id AS updated_by
          FROM            Capspay.Hg_Consec_Day_Rule_Assignment asg
          LEFT OUTER JOIN Capspay.Hg_Union_Contract uc ON asg.union_contract_id = uc.union_contract_id
                                                          AND uc.is_deleted = 0
          LEFT OUTER JOIN Capspay.Hg_Schedule sch ON asg.schedule_id = sch.schedule_id
                                                     AND sch.is_deleted = 0
          LEFT OUTER JOIN Capspay.Hg_Schedule_Occupation so ON asg.schedule_occupation_id = so.schedule_occupation_id
                                                               AND so.is_deleted = 0
          LEFT OUTER JOIN Capspay.Hg_Union_Contract newuc ON newuc.contract_id = @P_Contract_Id_New
                                                             AND newuc.union_local_id = uc.union_local_id
          LEFT OUTER JOIN Capspay.Hg_Schedule newsch ON newsch.union_contract_id = newuc.union_contract_id
                                                        AND newsch.schedule_code = sch.schedule_code
          LEFT OUTER JOIN Capspay.Hg_Schedule_Occupation newso ON newso.schedule_id = newsch.schedule_id
                                                                  AND newso.occ_code = so.occ_code
                                                                  AND newso.description = so.description
                                                                  AND newso.am_occ_code = so.am_occ_code
          WHERE           asg.contract_id = @P_Contract_Id_Old
                          AND (uc.union_local_id IS NULL
                                OR uc.union_local_id = newuc.union_local_id)
                          AND (sch.schedule_code IS NULL
                                OR sch.schedule_code = newsch.schedule_code)
                          AND (so.occ_code IS NULL
                                OR so.occ_code = newso.occ_code)
                          AND asg.is_deleted = 0

          UPDATE CapsPay.Hg_Rest_Violation_Rule_Assignment
          SET    is_deleted = 1
          WHERE  contract_id = @P_Contract_Id_New

          INSERT INTO Capspay.Hg_Rest_Violation_Rule_Assignment
                      (contract_id,
                       union_contract_id,
                       schedule_id,
                       schedule_occupation_id,
                       hire_location_id,
                       contract_type_id,
                       project_category_id,
                       project_special_rule,
                       work_zone,
                       is_prod,
                       budget_type_id,
                       hg_rest_violation_rule_id,
                       prior_day_elapsed_hrs,
                       --day_number,
                       --day_of_week,
                       is_deleted,
                       update_count,
                       updated_on,
                       updated_by)
          SELECT          @P_Contract_Id_New,
                          newuc.union_contract_id,
                          newsch.schedule_id,
                          newso.schedule_occupation_id,
                          asg.hire_location_id,
                          asg.contract_type_id,
                          asg.project_category_id,
                          asg.project_special_rule,
                          asg.work_zone,
                          asg.is_prod,
                          asg.budget_type_id,
                          asg.hg_rest_violation_rule_id,
                          asg.prior_day_elapsed_hrs,
                          --asg.day_number,
                          --asg.day_of_week,
                          0 AS is_deleted,
                          0 AS update_count,
                          GETDATE() AS updated_on,
                          @P_User_Id AS updated_by
          FROM            Capspay.Hg_Rest_Violation_Rule_Assignment asg
          LEFT OUTER JOIN Capspay.Hg_Union_Contract uc ON asg.union_contract_id = uc.union_contract_id
                                                          AND uc.is_deleted = 0
          LEFT OUTER JOIN Capspay.Hg_Schedule sch ON asg.schedule_id = sch.schedule_id
                                                     AND sch.is_deleted = 0
          LEFT OUTER JOIN Capspay.Hg_Schedule_Occupation so ON asg.schedule_occupation_id = so.schedule_occupation_id
                                                               AND so.is_deleted = 0
          LEFT OUTER JOIN Capspay.Hg_Union_Contract newuc ON newuc.contract_id = @P_Contract_Id_New
                                                             AND newuc.union_local_id = uc.union_local_id
          LEFT OUTER JOIN Capspay.Hg_Schedule newsch ON newsch.union_contract_id = newuc.union_contract_id
                                                        AND newsch.schedule_code = sch.schedule_code
          LEFT OUTER JOIN Capspay.Hg_Schedule_Occupation newso ON newso.schedule_id = newsch.schedule_id
                                                                  AND newso.occ_code = so.occ_code
                                                                  AND newso.description = so.description
                                                                  AND newso.am_occ_code = so.am_occ_code
          WHERE           asg.contract_id = @P_Contract_Id_Old
                          AND (uc.union_local_id IS NULL
                                OR uc.union_local_id = newuc.union_local_id)
                          AND (sch.schedule_code IS NULL
                                OR sch.schedule_code = newsch.schedule_code)
                          AND (so.occ_code IS NULL
                                OR so.occ_code = newso.occ_code)
                          AND asg.is_deleted = 0

          --
          UPDATE CapsPay.Hg_Night_Premium_Assignment
          SET    is_deleted = 1
          WHERE  contract_id = @P_Contract_Id_New

          --
          INSERT INTO Capspay.Hg_Night_Premium_Assignment
                      (contract_id,
                       effective_date,
                       union_contract_id,
                       schedule_id,
                       schedule_occupation_id,
                       hire_location_id,
                       contract_type_id,
                       project_category_id,
                       project_special_rule_id,
                       work_zone,
                       work_state,
                       is_prod,
                       budget_type_id,
                       night_premium_id,
                       is_deleted,
                       update_count,
                       updated_on,
                       updated_by)
          SELECT          @P_Contract_Id_New,
                          asg.effective_date,
                          newuc.union_contract_id,
                          newsch.schedule_id,
                          newso.schedule_occupation_id,
                          asg.hire_location_id,
                          asg.contract_type_id,
                          asg.project_category_id,
                          asg.project_special_rule_id,
                          asg.work_zone,
                          asg.work_state,
                          asg.is_prod,
                          asg.budget_type_id,
                          asg.night_premium_id,
                          0 AS is_deleted,
                          0 AS update_count,
                          GETDATE() AS updated_on,
                          @P_User_Id AS updated_by
          FROM            Capspay.Hg_Night_Premium_Assignment asg
          LEFT OUTER JOIN Capspay.Hg_Union_Contract uc ON asg.union_contract_id = uc.union_contract_id
                                                          AND uc.is_deleted = 0
          LEFT OUTER JOIN Capspay.Hg_Schedule sch ON asg.schedule_id = sch.schedule_id
                                                     AND sch.is_deleted = 0
          LEFT OUTER JOIN Capspay.Hg_Schedule_Occupation so ON asg.schedule_occupation_id = so.schedule_occupation_id
                                                               AND so.is_deleted = 0
          LEFT OUTER JOIN Capspay.Hg_Union_Contract newuc ON newuc.contract_id = @P_Contract_Id_New
                                                             AND newuc.union_local_id = uc.union_local_id
          LEFT OUTER JOIN Capspay.Hg_Schedule newsch ON newsch.union_contract_id = newuc.union_contract_id
                                                        AND newsch.schedule_code = sch.schedule_code
          LEFT OUTER JOIN Capspay.Hg_Schedule_Occupation newso ON newso.schedule_id = newsch.schedule_id
                                                                  AND newso.occ_code = so.occ_code
                                                                  AND newso.description = so.description
                                                                  AND newso.am_occ_code = so.am_occ_code
          WHERE           asg.contract_id = @P_Contract_Id_Old
                          AND (uc.union_local_id IS NULL
                                OR uc.union_local_id = newuc.union_local_id)
                          AND (sch.schedule_code IS NULL
                                OR sch.schedule_code = newsch.schedule_code)
                          AND (so.occ_code IS NULL
                                OR so.occ_code = newso.occ_code)
                          AND asg.is_deleted = 0

          UPDATE CapsPay.Hg_Min_Call_Assignment
          SET    is_deleted = 1
          WHERE  contract_id = @P_Contract_Id_New

          INSERT INTO Capspay.Hg_Min_Call_Assignment
                      (contract_id,
                       day_type,
                       day_number,
                       day_of_week,
                       union_contract_id,
                       schedule_id,
                       schedule_occupation_id,
                       hire_location_id,
                       contract_type_id,
                       project_category_id,
                       project_special_rule_id,
                       work_zone,
                       is_prod,
                       budget_type_id,
                       min_call_hours,
                       number_of_days_worked,
                       rpv_min_call_hours,
                       rpv_min_call_mult,
                       is_deleted,
                       update_count,
                       updated_on,
                       updated_by)
          SELECT          @P_Contract_Id_New,
                          asg.day_type,
                          asg.day_number,
                          asg.day_of_week,
                          newuc.union_contract_id,
                          newsch.schedule_id,
                          newso.schedule_occupation_id,
                          asg.hire_location_id,
                          asg.contract_type_id,
                          asg.project_category_id,
                          asg.project_special_rule_id,
                          asg.work_zone,
                          asg.is_prod,
                          asg.budget_type_id,
                          asg.min_call_hours,
                          asg.number_of_days_worked,
                          asg.rpv_min_call_hours,
                          asg.rpv_min_call_mult,
                          0 AS is_deleted,
                          0 AS update_count,
                          GETDATE() AS updated_on,
                          @P_User_Id AS updated_by
          FROM            Capspay.Hg_Min_Call_Assignment asg
          LEFT OUTER JOIN Capspay.Hg_Union_Contract uc ON asg.union_contract_id = uc.union_contract_id
                                                          AND uc.is_deleted = 0
          LEFT OUTER JOIN Capspay.Hg_Schedule sch ON asg.schedule_id = sch.schedule_id
                                                     AND sch.is_deleted = 0
          LEFT OUTER JOIN Capspay.Hg_Schedule_Occupation so ON asg.schedule_occupation_id = so.schedule_occupation_id
                                                               AND so.is_deleted = 0
          LEFT OUTER JOIN Capspay.Hg_Union_Contract newuc ON newuc.contract_id = @P_Contract_Id_New
                                                             AND newuc.union_local_id = uc.union_local_id
          LEFT OUTER JOIN Capspay.Hg_Schedule newsch ON newsch.union_contract_id = newuc.union_contract_id
                                                        AND newsch.schedule_code = sch.schedule_code
          LEFT OUTER JOIN Capspay.Hg_Schedule_Occupation newso ON newso.schedule_id = newsch.schedule_id
                                                                  AND newso.occ_code = so.occ_code
                                                                  AND newso.description = so.description
                                                                  AND newso.am_occ_code = so.am_occ_code
          WHERE           asg.contract_id = @P_Contract_Id_Old
                          AND (uc.union_local_id IS NULL
                                OR uc.union_local_id = newuc.union_local_id)
                          AND (sch.schedule_code IS NULL
                                OR sch.schedule_code = newsch.schedule_code)
                          AND (so.occ_code IS NULL
                                OR so.occ_code = newso.occ_code)
                          AND asg.is_deleted = 0

          --
          UPDATE CapsPay.Fr_Fringe_Rule_Assignment
          SET    is_deleted = 1
          WHERE  contract_id = @P_Contract_Id_New

          INSERT INTO Capspay.Fr_Fringe_Rule_Assignment
                      (contract_id,
                       day_type,
                       work_status_desc,
                       day_number,
                       day_of_week,
                       union_contract_id,
                       schedule_id,
                       schedule_occupation_id,
                       hire_location_id,
                       --contract_type_id,
                       --sub_contract_type,
                       work_zone,
                       is_prod,
                       budget_type_id,
                       project_category_id,
                       project_special_rule_id,
                       fr_fringe_rule_id,
                       is_deleted,
                       update_count,
                       updated_on,
                       updated_by)
          SELECT          @P_Contract_Id_New,
                          asg.day_type,
                          asg.work_status_desc,
                          asg.day_number,
                          asg.day_of_week,
                          newuc.union_contract_id,
                          newsch.schedule_id,
                          newso.schedule_occupation_id,
                          asg.hire_location_id,
                          --asg.contract_type,
                          --asg.sub_contract_type,
                          asg.work_zone,
                          asg.is_prod,
                          asg.budget_type_id,
                          asg.project_category_id,
                          asg.project_special_rule_id,
                          asg.fr_fringe_rule_id,
                          0 AS is_deleted,
                          0 AS update_count,
                          GETDATE() AS updated_on,
                          @P_User_Id AS updated_by
          FROM            Capspay.Fr_Fringe_Rule_Assignment asg
          LEFT OUTER JOIN Capspay.Hg_Union_Contract uc ON asg.union_contract_id = uc.union_contract_id
                                                          AND uc.is_deleted = 0
          LEFT OUTER JOIN Capspay.Hg_Schedule sch ON asg.schedule_id = sch.schedule_id
                                                     AND sch.is_deleted = 0
          LEFT OUTER JOIN Capspay.Hg_Schedule_Occupation so ON asg.schedule_occupation_id = so.schedule_occupation_id
                                                               AND so.is_deleted = 0
          LEFT OUTER JOIN Capspay.Hg_Union_Contract newuc ON newuc.contract_id = @P_Contract_Id_New
                                                             AND newuc.union_local_id = uc.union_local_id
          LEFT OUTER JOIN Capspay.Hg_Schedule newsch ON newsch.union_contract_id = newuc.union_contract_id
                                                        AND newsch.schedule_code = sch.schedule_code
          LEFT OUTER JOIN Capspay.Hg_Schedule_Occupation newso ON newso.schedule_id = newsch.schedule_id
                                                                  AND newso.occ_code = so.occ_code
                                                                  AND newso.description = so.description
                                                                  AND newso.am_occ_code = so.am_occ_code
          WHERE           asg.contract_id = @P_Contract_Id_Old
                          AND (uc.union_local_id IS NULL
                                OR uc.union_local_id = newuc.union_local_id)
                          AND (sch.schedule_code IS NULL
                                OR sch.schedule_code = newsch.schedule_code)
                          AND (so.occ_code IS NULL
                                OR so.occ_code = newso.occ_code)
                          AND asg.is_deleted = 0

          --
          UPDATE CapsPay.Hg_Prod_Fee_Assignment
          SET    is_deleted = 1
          WHERE  contract_id = @P_Contract_Id_New

          --
          INSERT INTO Capspay.Hg_Prod_Fee_Assignment
                      (contract_id,
                       union_contract_id,
                       schedule_id,
                       schedule_occupation_id,
                       hire_location_id,
                       work_status,
                       work_status_desc,
                       day_number,
                       day_of_week,
                       work_zone,
                       is_prod,
                       budget_type_id,
                       project_category_id,
                       project_special_rule_id,
                       is_pay_prod_fee,
                       is_deleted,
                       update_count,
                       updated_on,
                       updated_by)
          SELECT          @P_Contract_Id_New,
                          newuc.union_contract_id,
                          newsch.schedule_id,
                          newso.schedule_occupation_id,
                          asg.hire_location_id,
                          asg.work_status,
                          asg.work_status_desc,
                          asg.day_number,
                          asg.day_of_week,
                          asg.work_zone,
                          is_prod,
                          asg.budget_type_id,
                          asg.project_category_id,
                          asg.project_special_rule_id,
                          asg.is_pay_prod_fee,
                          0 AS is_deleted,
                          0 AS update_count,
                          GETDATE() AS updated_on,
                          @P_User_Id AS updated_by
          FROM            Capspay.Hg_Prod_Fee_Assignment asg
          LEFT OUTER JOIN Capspay.Hg_Union_Contract uc ON asg.union_contract_id = uc.union_contract_id
                                                          AND uc.is_deleted = 0
          LEFT OUTER JOIN Capspay.Hg_Schedule sch ON asg.schedule_id = sch.schedule_id
                                                     AND sch.is_deleted = 0
          LEFT OUTER JOIN Capspay.Hg_Schedule_Occupation so ON asg.schedule_occupation_id = so.schedule_occupation_id
                                                               AND so.is_deleted = 0
          LEFT OUTER JOIN Capspay.Hg_Union_Contract newuc ON newuc.contract_id = @P_Contract_Id_New
                                                             AND newuc.union_local_id = uc.union_local_id
          LEFT OUTER JOIN Capspay.Hg_Schedule newsch ON newsch.union_contract_id = newuc.union_contract_id
                                                        AND newsch.schedule_code = sch.schedule_code
          LEFT OUTER JOIN Capspay.Hg_Schedule_Occupation newso ON newso.schedule_id = newsch.schedule_id
                                                                  AND newso.occ_code = so.occ_code
                                                                  AND newso.description = so.description
                                                                  AND newso.am_occ_code = so.am_occ_code
          WHERE           asg.contract_id = @P_Contract_Id_Old
                          AND (uc.union_local_id IS NULL
                                OR uc.union_local_id = newuc.union_local_id)
                          AND (sch.schedule_code IS NULL
                                OR sch.schedule_code = newsch.schedule_code)
                          AND (so.occ_code IS NULL
                                OR so.occ_code = newso.occ_code)
                          AND asg.is_deleted = 0

          UPDATE Capspay.Hg_Min_Call_Assignment
          SET    is_deleted = 1
          WHERE  contract_id = @P_Contract_Id_New

          INSERT INTO Capspay.Hg_Min_Call_Assignment
                      (contract_id,
                       day_type,
                       day_number,
                       day_of_week,
                       union_contract_id,
                       schedule_id,
                       schedule_occupation_id,
                       hire_location_id,
                       contract_type_id,
                       project_category_id,
                       project_special_rule_id,
                       work_zone,
                       is_prod,
                       budget_type_id,
                       min_call_hours,
                       number_of_days_worked,
                       rpv_min_call_hours,
                       rpv_min_call_mult,
                       is_deleted,
                       update_count,
                       updated_on,
                       updated_by)
          SELECT          @P_Contract_Id_New,
                          asg.day_type,
                          asg.day_number,
                          asg.day_of_week,
                          newuc.union_contract_id,
                          newsch.schedule_id,
                          newso.schedule_occupation_id,
                          asg.hire_location_id,
                          asg.contract_type_id,
                          asg.project_category_id,
                          asg.project_special_rule_id,
                          asg.work_zone,
                          asg.is_prod,
                          asg.budget_type_id,
                          asg.min_call_hours,
                          asg.number_of_days_worked,
                          asg.rpv_min_call_hours,
                          asg.rpv_min_call_mult,
                          0 AS is_deleted,
                          0 AS update_count,
                          GETDATE() AS updated_on,
                          @P_User_Id AS updated_by
          FROM            CapsPay.Hg_Min_Call_Assignment asg
          LEFT OUTER JOIN Capspay.Hg_Union_Contract uc ON asg.union_contract_id = uc.union_contract_id
                                                          AND uc.is_deleted = 0
          LEFT OUTER JOIN Capspay.Hg_Schedule sch ON asg.schedule_id = sch.schedule_id
                                                     AND sch.is_deleted = 0
          LEFT OUTER JOIN Capspay.Hg_Schedule_Occupation so ON asg.schedule_occupation_id = so.schedule_occupation_id
                                                               AND so.is_deleted = 0
          LEFT OUTER JOIN Capspay.Hg_Union_Contract newuc ON newuc.contract_id = @P_Contract_Id_New
                                                             AND newuc.union_local_id = uc.union_local_id
          LEFT OUTER JOIN Capspay.Hg_Schedule newsch ON newsch.union_contract_id = newuc.union_contract_id
                                                        AND newsch.schedule_code = sch.schedule_code
          LEFT OUTER JOIN Capspay.Hg_Schedule_Occupation newso ON newso.schedule_id = newsch.schedule_id
                                                                  AND newso.occ_code = so.occ_code
                                                                  AND newso.description = so.description
                                                                  AND newso.am_occ_code = so.am_occ_code
          WHERE           asg.contract_id = @P_Contract_Id_Old
                          AND (uc.union_local_id IS NULL
                                OR uc.union_local_id = newuc.union_local_id)
                          AND (sch.schedule_code IS NULL
                                OR sch.schedule_code = newsch.schedule_code)
                          AND (so.occ_code IS NULL
                                OR so.occ_code = newso.occ_code)
                          AND asg.is_deleted = 0

          --------------------------------------------------------------
          -- Change day Rule assignment Copy
          --#3137
          INSERT INTO Capspay.Hg_Change_Of_Day_Rule_Assignment
                      (
          --Hg_Change_Of_Day_Rule_Assignment_Id
                      contract_id,
                       work_status,
                       work_status_desc,
                       day_number,
                       day_of_week,
                       union_contract_id,
                       schedule_id,
                       schedule_occupation_id,
                       hire_location_id
                       --,contract_type_id
                       ,
                       work_zone,
                       is_prod,
                       budget_type_id,
                       project_category_id,
                       project_special_rule_id,
                       hg_change_of_day_rule_id,
                       is_deleted,
                       updated_on,
                       update_count,
                       updated_by)
          SELECT @P_Contract_Id_New AS contract_id,
                 t1.work_status AS workStatus,
                 t1.work_status_desc AS workStatus_desc,
                 t1.day_number AS dayNumber,
                 t1.day_of_week AS dayOfWeek,
                 t1.union_contract_id AS union_contract_id,
                 t1.schedule_id AS schedule_id,
                 t1.schedule_occupation_id AS scheduleoccupationid,
                 t1.hire_location_id AS HireLocationId,
                 --t1.contract_type_id AS contract_type_id,
                 t1.work_zone AS workZone,
                 t1.is_prod AS prod,
                 t1.budget_type_id AS Budget_Type_Id,
                 t1.project_category_id AS projectCategory,
                 t1.project_special_rule_id AS project_special_rule_id,
                 t1.hg_change_of_day_rule_id AS idhg_change_of_day_rule,
                 0 AS is_deleted,
                 GETDATE(),
                 0 AS update_count,
                 @P_User_Id AS updated_by
          FROM   Capspay.Hg_Change_Of_Day_Rule_Assignment t1
          WHERE  t1.is_deleted = 0
                 AND t1.contract_id = @P_Contract_Id_Old

          --------------------------------------------------------------
          -- Benefits Copy
          --#3137
         
		  INSERT INTO CapsPay.Hg_Union_Contract_Benefit_Group
		  (
		      Union_Contract_Id,
		      Benefit_Group_Id,
		      Effective_Date,
		      Union_Code,
		      Rate_Group,
		      Production_Code,
		      Created_On,
		      Is_Deleted,
		      Update_Count,
		      Updated_On,
		      Updated_By,
		      Sag_Xml_Contract_Type_Id
		  )
		 
          SELECT nhgc.union_contract_id,
                 hucbg.benefit_group_id,
                 hucbg.effective_date,
                 hucbg.union_code,
                 hucbg.rate_group,
                 hucbg.production_code,
                 GETDATE(),
                 0,
                 0,
                 GETDATE(),
                 @P_User_Id,
				 Sag_Xml_Contract_Type_Id
          FROM   Capspay.Hg_Union_Contract_Benefit_Group hucbg
          JOIN   Capspay.Hg_Union_Contract ohgc ON hucbg.union_contract_id = ohgc.union_contract_id
                                                   AND ohgc.is_deleted = 0
                                                   AND ohgc.contract_id = @P_Contract_Id_Old
          JOIN   Capspay.Hg_Union_Contract nhgc ON ohgc.union_local_id = nhgc.union_local_id
                                                   AND nhgc.is_deleted = 0
                                                   AND nhgc.contract_id = @P_Contract_Id_New
          WHERE  hucbg.is_deleted = 0

          --------------------------------------------------------------
          -- Deductions Copy
          --#3137
          INSERT INTO Capspay.Hg_Union_Contract_Deduction
                      (union_contract_id,
                       deduction_type_id,
                       is_billable_deduction,
                       is_reduce_pensionable_wages,
                       is_exclude_vac,
                       is_exclude_hol,
                       calc_by,
                       calc_on,
                       calc_rate,
                       pay_cycle,
                       cap_lifetime_amt,
                       cap_ytd_amt,
                       cap_work_period_amt,
                       cap_month_amt,
                       cap_check_amt,
                       pr_vendor_id
                       --Drop_bank_account
                       --Drop_bank_route
                       ,
                       net_check_min,
                       inactive_reason,
                       priority,
                       effective_date,
                       cap_ytd_catchup_amt,
                       is_zero_net,
                       emp_match_pct,
                       emp_match_amt,
                       is_active
                       --,Drop_DROP_Is_Zz_Is_Apply
                       --Drop_zz_cdedcode
                       --Drop_zz_cdedtype
                       --Drop_zz_check_max
                       ,
                       created_on,
                       is_deleted,
                       update_count,
                       updated_on,
                       updated_by)
          SELECT nhgc.union_contract_id,
                 hucd.deduction_type_id,
                 hucd.is_billable_deduction,
                 hucd.is_reduce_pensionable_wages,
                 hucd.is_exclude_vac,
                 hucd.is_exclude_hol,
                 hucd.calc_by,
                 hucd.calc_on,
                 hucd.calc_rate,
                 hucd.pay_cycle,
                 hucd.cap_lifetime_amt,
                 hucd.cap_ytd_amt,
                 hucd.cap_work_period_amt,
                 hucd.cap_month_amt,
                 hucd.cap_check_amt,
                 hucd.pr_vendor_id,
                 --hucd.bank_account,
                 --hucd.bank_route,
                 hucd.net_check_min,
                 hucd.inactive_reason,
                 hucd.priority,
                 hucd.effective_date,
                 hucd.cap_ytd_catchup_amt,
                 hucd.is_zero_net,
                 hucd.emp_match_pct,
                 hucd.emp_match_amt,
                 hucd.is_active,
                 --hucd.zz_is_apply,
                 --hucd.zz_cdedcode,
                 --hucd.zz_cdedtype,
                 --hucd.zz_check_max,
                 GETDATE(),
                 0,
                 0,
                 GETDATE(),
                 @P_User_Id
          FROM   Capspay.Hg_Union_Contract_Deduction hucd
          JOIN   Capspay.Hg_Union_Contract ohgc ON hucd.union_contract_id = ohgc.union_contract_id
                                                   AND ohgc.is_deleted = 0
                                                   AND ohgc.contract_id = @P_Contract_Id_Old
          JOIN   Capspay.Hg_Union_Contract nhgc ON ohgc.union_local_id = nhgc.union_local_id
                                                   AND nhgc.is_deleted = 0
                                                   AND nhgc.contract_id = @P_Contract_Id_New
          WHERE  hucd.is_deleted = 0

          --------------------------------------------------------------
          -- Expense Scale Rate Copy
          --#5947
         
		  INSERT INTO CapsPay.As_Expense_Scale_Rate
		  (
		      Expense_Definition_Id,
		      Contract_Id,
		      Scale_Rate,
		      Is_Deleted,
		      Update_Count,
		      Updated_On,
		      Updated_By
		  )
		  SELECT expense_definition_id,
                 @P_Contract_Id_New,
                 scale_rate,
                 0,
                 0,
                 GETDATE(),
                 @P_User_Id
          FROM   Capspay.As_Expense_Scale_Rate

          WHERE  Is_Deleted = 0 AND contract_id = @P_Contract_Id_Old

          --------------------------------------------------------------
          --Copy Union Holidays
          INSERT INTO Capspay.Ax_Union_Holiday
                      (holiday_def_id,
                       contract_id,
                       union_local_id,
                       is_deleted,
                       update_count,
                       updated_on,
                       updated_by)
          SELECT holiday_def_id,
                 @P_Contract_Id_New AS Contract_Id,
                 union_local_id,
                 0 AS Is_Deleted,
                 0 AS Update_Count,
                 GETDATE() AS Updated_On,
                 @P_User_Id AS Updated_By
          FROM   Capspay.Ax_Union_Holiday
          WHERE  contract_id = @P_Contract_Id_Old
				 AND Is_Deleted = 0
				 AND Union_Local_Id IS NULL

          INSERT INTO Capspay.Ax_Union_Holiday
                      (holiday_def_id,
                       contract_id,
                       union_local_id,
                       is_deleted,
                       update_count,
                       updated_on,
                       updated_by)
          SELECT holiday_def_id,
                 @P_Contract_Id_New AS Contract_Id,
                 uh.union_local_id,
                 0 AS Is_Deleted,
                 0 AS Update_Count,
                 GETDATE() AS Updated_On,
                 @P_User_Id AS Updated_By
          FROM   Capspay.Ax_Union_Holiday uh
		  INNER JOIN Capspay.Ax_Union_Local ul ON uh.union_local_id = ul.union_local_id
                                                  AND ul.is_deleted = 0
          WHERE  uh.contract_id = @P_Contract_Id_Old
				 AND uh.Is_Deleted = 0
				 AND uh.Union_Local_Id IS NOT NULL

		  COMMIT
      END TRY

      BEGIN CATCH
          ROLLBACK;
		THROW;
      END CATCH
  END

GO