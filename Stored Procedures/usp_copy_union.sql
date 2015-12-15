/****** Object:  StoredProcedure [CapsPay].[usp_copy_union]    Script Date: 12/15/2015 12:52:39 PM ******/
DROP PROCEDURE [CapsPay].[usp_copy_union]
GO

/****** Object:  StoredProcedure [CapsPay].[usp_copy_union]    Script Date: 12/15/2015 12:52:39 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER OFF
GO


CREATE PROCEDURE [CapsPay].[usp_copy_union] @p_OldContractId   INT,
                                           @p_OldUnionLocalId INT,
                                           @p_NewContractId   INT,
                                           @p_NewUnionLocalId INT,
                                           @p_UpdateUserId    INT
AS
    SPROC:

  BEGIN
      SET NOCOUNT ON;
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

      -- This procedure was converted on Tue Feb 17 17:11:11 2015 using Ispirer SQLWays 6.0 Build 2621 64bit Licensed to CAPS Payroll - David Lee - US (Professional License, Ispirer SQLWays 6.0 MySQL to MSSQLServer Database Migration Tool, 200 GB, 3000 Tables, 175000 LOC, 12 Months, 20150815).
      DECLARE @SWGV_p_OldContractId VARCHAR(8000)
      DECLARE @SWGV_p_OldUnionLocalId VARCHAR(8000)
      DECLARE @SWGV_p_NewContractId VARCHAR(8000)
      DECLARE @SWGV_p_NewUnionLocalId VARCHAR(8000)
      DECLARE @SWGV_p_UpdateUserId VARCHAR(8000)

      BEGIN TRY
          SET @SWGV_p_OldContractId = @p_OldContractId
          SET @SWGV_p_OldUnionLocalId = @p_OldUnionLocalId
          SET @SWGV_p_NewContractId = @p_NewContractId
          SET @SWGV_p_NewUnionLocalId = @p_NewUnionLocalId
          SET @SWGV_p_UpdateUserId = @p_UpdateUserId

          IF @SWGV_p_OldContractId = 0
              OR @SWGV_p_NewContractId = 0
            RETURN

          BEGIN TRANSACTION

          SET @SWGV_p_OldContractId = @p_OldContractId
          SET @SWGV_p_OldUnionLocalId = @p_OldUnionLocalId
          SET @SWGV_p_NewContractId = @p_NewContractId
          SET @SWGV_p_NewUnionLocalId = @p_NewUnionLocalId
          SET @SWGV_p_UpdateUserId = @p_UpdateUserId

          INSERT INTO capspay.hg_union_contract
                      (contract_id,
                       union_local_id,
                       is_deleted,
                       update_count,
                       updated_on,
                       updated_by)
          SELECT DISTINCT
                 @SWGV_p_NewContractId,
                 @SWGV_p_NewUnionLocalId,
                 0 AS is_deleted,
                 0 AS update_count,
                 GETDATE() AS updated_on,
                 @SWGV_p_UpdateUserId AS updated_by
          FROM   capspay.hg_union_contract uc
          WHERE  uc.contract_id = @SWGV_p_OldContractId
                 AND uc.union_local_id = @SWGV_p_OldUnionLocalId
                 AND uc.is_deleted = 0

          INSERT INTO hg_schedule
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
                       Tc_Timecard_Type_Id,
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
                       Is_2X_After_8Hrs_1_Pnt_5X,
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
                     Tc_Timecard_Type_Id,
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
                     Is_2X_After_8Hrs_1_Pnt_5X,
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
                     @SWGV_p_UpdateUserId AS updated_by
          FROM       capspay.hg_schedule sch
          INNER JOIN capspay.hg_union_contract uc ON sch.union_contract_id = uc.union_contract_id
          INNER JOIN capspay.hg_union_contract newuc ON newuc.contract_id = @SWGV_p_NewContractId
                                                AND newuc.union_local_id = @SWGV_p_NewUnionLocalId
          WHERE      uc.contract_id = @SWGV_p_OldContractId
                     AND uc.union_local_id = @SWGV_p_OldUnionLocalId
                     AND uc.is_deleted = 0
                     AND newuc.is_deleted = 0
                     AND sch.is_deleted = 0

          INSERT INTO capspay.hg_schedule_occupation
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
                     @SWGV_p_UpdateUserId AS updated_by
          FROM       capspay.hg_schedule_occupation so
          INNER JOIN capspay.hg_schedule sch ON so.schedule_id = sch.schedule_id
          INNER JOIN capspay.hg_union_contract uc ON sch.union_contract_id = uc.union_contract_id
          INNER JOIN capspay.hg_union_contract newuc ON newuc.contract_id = @SWGV_p_NewContractId
                                                AND newuc.union_local_id = @SWGV_p_NewUnionLocalId
          INNER JOIN capspay.hg_schedule newsch ON newsch.union_contract_id = newuc.union_contract_id
                                           AND newsch.schedule_code = sch.schedule_code
          WHERE      uc.contract_id = @SWGV_p_OldContractId
                     AND uc.union_local_id = @SWGV_p_OldUnionLocalId
                     AND uc.is_deleted = 0
                     AND newuc.is_deleted = 0
                     AND sch.is_deleted = 0
                     AND so.is_deleted = 0
                     AND so.is_active = 1

          --
          INSERT INTO capspay.hg_scale_rate
                      (schedule_occupation_id,
                       work_zone,
                       is_prod,
                       contract_type,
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
                     sr.contract_type,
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
                     @SWGV_p_UpdateUserId AS updated_by
          FROM       capspay.hg_scale_rate sr
          INNER JOIN capspay.hg_schedule_occupation so ON sr.schedule_occupation_id = so.schedule_occupation_id
          INNER JOIN capspay.hg_schedule sch ON so.schedule_id = sch.schedule_id
          INNER JOIN capspay.hg_union_contract uc ON sch.union_contract_id = uc.union_contract_id
          INNER JOIN capspay.hg_union_contract newuc ON newuc.contract_id = @SWGV_p_NewContractId
                                                AND newuc.union_local_id = @SWGV_p_NewUnionLocalId
          INNER JOIN capspay.hg_schedule newsch ON newsch.union_contract_id = newuc.union_contract_id
                                           AND newsch.schedule_code = sch.schedule_code
          INNER JOIN capspay.hg_schedule_occupation newso ON newso.schedule_id = newsch.schedule_id
                                                     AND newso.occ_code = so.occ_code
                                                     AND newso.description = so.description
                                                     AND newso.am_occ_code = so.am_occ_code
          WHERE      uc.contract_id = @SWGV_p_OldContractId
                     AND uc.union_local_id = @SWGV_p_OldUnionLocalId
                     AND uc.is_deleted = 0
                     AND newuc.is_deleted = 0
                     AND sch.is_deleted = 0
                     AND so.is_deleted = 0
                     AND sr.is_deleted = 0

          COMMIT
      END TRY

      BEGIN CATCH
          ROLLBACK
      END CATCH
  END


GO


