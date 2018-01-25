SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [CapsPay].[usp_copy_union] @P_Oldcontractid   INT,
                                            @P_Oldunionlocalid INT,
                                            @P_Newcontractid   INT,
                                            @P_Newunionlocalid INT,
                                            @P_Updateuserid    INT
AS
    SPROC:

  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      -- This procedure was converted on Tue Feb 17 17:11:11 2015 using Ispirer SQLWays 6.0 Build 2621 64bit Licensed to CAPS Payroll - David Lee - US (Professional License, Ispirer SQLWays 6.0 MySQL to MSSQLServer Database Migration Tool, 200 GB, 3000 Tables, 175000 LOC, 12 Months, 20150815).
      DECLARE @Swgv_P_Oldcontractid VARCHAR(8000)
      DECLARE @Swgv_P_Oldunionlocalid VARCHAR(8000)
      DECLARE @Swgv_P_Newcontractid VARCHAR(8000)
      DECLARE @Swgv_P_Newunionlocalid VARCHAR(8000)
      DECLARE @Swgv_P_Updateuserid VARCHAR(8000)

      BEGIN Try
          SET @Swgv_P_Oldcontractid = @P_Oldcontractid
          SET @Swgv_P_Oldunionlocalid = @P_Oldunionlocalid
          SET @Swgv_P_Newcontractid = @P_Newcontractid
          SET @Swgv_P_Newunionlocalid = @P_Newunionlocalid
          SET @Swgv_P_Updateuserid = @P_Updateuserid

          IF @Swgv_P_Oldcontractid = 0
              OR @Swgv_P_Newcontractid = 0
            RETURN

          BEGIN TRANSACTION

          SET @Swgv_P_Oldcontractid = @P_Oldcontractid
          SET @Swgv_P_Oldunionlocalid = @P_Oldunionlocalid
          SET @Swgv_P_Newcontractid = @P_Newcontractid
          SET @Swgv_P_Newunionlocalid = @P_Newunionlocalid
          SET @Swgv_P_Updateuserid = @P_Updateuserid

          INSERT INTO Capspay.Hg_Union_Contract
                      (contract_id,
                       union_local_id,
                       is_deleted,
                       update_count,
                       updated_on,
                       updated_by)
          SELECT DISTINCT
                 @Swgv_P_Newcontractid,
                 @Swgv_P_Newunionlocalid,
                 0 AS is_deleted,
                 0 AS update_count,
                 GETDATE() AS updated_on,
                 @Swgv_P_Updateuserid AS updated_by
          FROM   Capspay.Hg_Union_Contract uc
          WHERE  uc.contract_id = @Swgv_P_Oldcontractid
                 AND uc.union_local_id = @Swgv_P_Oldunionlocalid
                 AND uc.is_deleted = 0

          INSERT INTO Hg_Schedule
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
                     @Swgv_P_Updateuserid AS updated_by
          FROM       Capspay.Hg_Schedule sch
          INNER JOIN Capspay.Hg_Union_Contract uc ON sch.union_contract_id = uc.union_contract_id
          INNER JOIN Capspay.Hg_Union_Contract newuc ON newuc.contract_id = @Swgv_P_Newcontractid
                                                        AND newuc.union_local_id = @Swgv_P_Newunionlocalid
          WHERE      uc.contract_id = @Swgv_P_Oldcontractid
                     AND uc.union_local_id = @Swgv_P_Oldunionlocalid
                     AND uc.is_deleted = 0
                     AND newuc.is_deleted = 0
                     AND sch.is_deleted = 0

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
                     @Swgv_P_Updateuserid AS updated_by
          FROM       Capspay.Hg_Schedule_Occupation so
          INNER JOIN Capspay.Hg_Schedule sch ON so.schedule_id = sch.schedule_id
          INNER JOIN Capspay.Hg_Union_Contract uc ON sch.union_contract_id = uc.union_contract_id
          INNER JOIN Capspay.Hg_Union_Contract newuc ON newuc.contract_id = @Swgv_P_Newcontractid
                                                        AND newuc.union_local_id = @Swgv_P_Newunionlocalid
          INNER JOIN Capspay.Hg_Schedule newsch ON newsch.union_contract_id = newuc.union_contract_id
                                                   AND newsch.schedule_code = sch.schedule_code
          WHERE      uc.contract_id = @Swgv_P_Oldcontractid
                     AND uc.union_local_id = @Swgv_P_Oldunionlocalid
                     AND uc.is_deleted = 0
                     AND newuc.is_deleted = 0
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
                     0 AS is_deleted,
                     0 AS update_count,
                     GETDATE() AS updated_on,
                     @Swgv_P_Updateuserid AS updated_by
          FROM       Capspay.Hg_Scale_Rate sr
          INNER JOIN Capspay.Hg_Schedule_Occupation so ON sr.schedule_occupation_id = so.schedule_occupation_id
          INNER JOIN Capspay.Hg_Schedule sch ON so.schedule_id = sch.schedule_id
          INNER JOIN Capspay.Hg_Union_Contract uc ON sch.union_contract_id = uc.union_contract_id
          INNER JOIN Capspay.Hg_Union_Contract newuc ON newuc.contract_id = @Swgv_P_Newcontractid
                                                        AND newuc.union_local_id = @Swgv_P_Newunionlocalid
          INNER JOIN Capspay.Hg_Schedule newsch ON newsch.union_contract_id = newuc.union_contract_id
                                                   AND newsch.schedule_code = sch.schedule_code
          INNER JOIN Capspay.Hg_Schedule_Occupation newso ON newso.schedule_id = newsch.schedule_id
                                                             AND newso.occ_code = so.occ_code
                                                             AND newso.description = so.description
                                                             AND newso.am_occ_code = so.am_occ_code
          WHERE      uc.contract_id = @Swgv_P_Oldcontractid
                     AND uc.union_local_id = @Swgv_P_Oldunionlocalid
                     AND uc.is_deleted = 0
                     AND newuc.is_deleted = 0
                     AND sch.is_deleted = 0
                     AND so.is_deleted = 0
                     AND sr.is_deleted = 0

          COMMIT
      END Try

      BEGIN Catch
          ROLLBACK
      END Catch
  END





GO
