SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [CapsPay].[usp_htg_get_union_id_list] @P_Contract_Id            INT,
                                                       @P_Union_Local_Id         INT,
                                                       @P_Schedule_Occupation_Id INT,
                                                       @P_Contract_Type_Id       SMALLINT,
                                                       @P_Effective_Date         DATE
AS
  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      BEGIN Try
          IF @P_Contract_Id IS NULL
              OR @P_Union_Local_Id IS NULL
              OR @P_Schedule_Occupation_Id IS NULL
              OR @P_Contract_Type_Id IS NULL
              OR @P_Effective_Date IS NULL
            RETURN;

          SELECT          sched.schedule_id,
                          sched.is_exempt_ind AS overtimeExempt,
                          sched.is_scale_ot_ind AS scaleOTInd,
                          COALESCE(sched.is_pay_at_scale_rate, 0) AS payAtScaleRate,
                          COALESCE(sched.is_venue_high_time, 0) AS venueHighTime,
                          COALESCE(sched.is_venue_rigging_time, 0) AS venueRiggingTime,
                          COALESCE(sched.is_venue_const_time, 0) AS venueConstTime,
                          COALESCE(sched.is_venue_loading_time, 0) AS venueLoadingTime,
                          COALESCE(sched.is_venue_maint_costcode_time, 0) AS venueMaintCostcodeTime,
                          COALESCE(sched.venue_maint_costcode_value, '') AS venueMaintCostcodeValue,
                          COALESCE(sched.is_venue_job_title_day_split, 0) AS venueJobTitleDaySplit,
                          COALESCE(sched.is_2x_after_8hrs_1_pnt_5x, 0) AS set2xAfter8hrs15x,
                          COALESCE(sched.is_pay_2nd_meal, 0) AS pay2ndMeal,
                          COALESCE(sched.is_pay_wkly_unworked_hrs_at_1x, 0) AS payWklyUnworkedHrsAt1x,
                          COALESCE(sched.is_auto_apply_wrap_grace, 0) AS autoApplyWrapGrace,
                          COALESCE(sched.is_suppress_daily_guar_for_wkly, 0) AS suppressDailyGuarForWkly,
                          COALESCE(sched.is_display_mp_msg, 0) AS displayMpMsg,
                          COALESCE(sched.is_suppress_mp_waived_msg, 0) AS suppressMpWaivedMsg,
                          COALESCE(sched.is_stay_on_day7_until_break, 0) AS stayOnDay7UntilBreak,
                          COALESCE(sched.is_one_idle_breaks_wk, '0') AS oneIdleBreaksWk,
                          COALESCE(sched.is_hide_drive_time, '0') AS hideDriveTime,
                          '0' AS deductionCalced,
                          sched.schedule_code AS scheduleCode,
                          COALESCE(sched.is_waive_2_of_150, '0') AS waive2Of150,
                          sched.is_weekly_ot AS weeklyOT,
                          COALESCE(sched.ot_hourly_cap, '0.00') AS otHourlyCap,
                          sched.max_mult_when_ot_cap_reached AS maxMultWhenOtCapReached,
                          COALESCE(sched.prem_cap_day_6, '0.00') AS premCapDay6,
                          COALESCE(sched.prem_cap_day_7, '0.00') AS premCapDay7,
                          COALESCE(sched.weekly_cap, '0.00') AS weeklyCap,
                          COALESCE(sched.max_basic_hourly_rate, '0.00') AS maxBasicHourlyRate,
                          COALESCE(sched.sum_to_total, '') AS sumToTotal,
                          sched.is_pay_prod_fee AS schedPayProdFee,
                          COALESCE(sched_tc_type.timecard_type, '') AS timecardType,
                          COALESCE(sched.is_on_call_ind, '0') AS onCallInd,
                          sched.is_on_call_pay_same_as_non_exempt AS onCallPaySameAsNonExempt,
                          sched.is_on_call_pay_gold_ot_only AS onCallPayGoldOTOnly,
                          sched.is_on_call_pay_mp AS onCallPayMP,
                          sched.is_on_call_pay_np AS onCallPayNP,
                          sched.is_on_call_pay_rv AS onCallPayRV,
                          COALESCE(sched.gold_time_paid_gap_interval, '0.00') AS goldTimePaidGapInterval,
                          COALESCE(sched.gold_time_unpaid_gap_interval, '0.00') AS goldTimeUnpaidGapInterval,
                          sched.min_call_hrs AS minCallHrs,
                          COALESCE(sched.is_hide_guarantee_hrs, 0) AS hideGuaranteeHrs,
                          sched_occ.schedule_occupation_id,
                          sched_occ.[description] AS jobTitle,
                          sched_occ.is_calc_prod_fee AS calcProdFee,
                          sched_occ.occ_code AS occCode,
                          un_cont.union_contract_id,
                          cont.is_gold_time_supported AS goldTimeSupported,
                          cont.is_prev_wk_consec_days AS prevWkConsecDays,
                          cont.is_sunday_is_day_7 AS sundayIsDay7,
                          cont.is_calc_fringes AS contractCalcFringes,
                          cont.is_hire_locations_not_required AS doesNotRequireHireLocations,
                          cont.is_half_day_allowed AS isHalfDayAllowed,
                          cont.is_same_bump_on_premium_day AS sameBumpOnPremiumDay,
                          cont.ot_rounding_mins AS otRoundingMins,
                          COALESCE(cont.is_force_prem_ot_based_10, 0) AS isForcePremOtBased10,
                          COALESCE(cont.is_ndb_allowed, 0) AS nDBAllowed,
                          scale_rate.scale_rate AS scaleRate,
                          scale_rate.rate_units AS scaleRateUnits,
                          scale_rate.hourly_scale_rate AS hourlyScaleRate,
                          scale_rate.hourly_scale_ot_rate AS hourlyOTRate,
                          COALESCE((SELECT          TOP(1) niscale_rate.effective_date
                                    FROM            Capspay.Hg_Scale_Rate xiscale_rate
                                    INNER JOIN      Capspay.Hg_Scale_Rate niscale_rate ON niscale_rate.effective_date > xiscale_rate.effective_date
                                                                                          AND niscale_rate.schedule_occupation_id = niscale_rate.schedule_occupation_id
                                                                                          AND niscale_rate.is_deleted = 0
                                    LEFT OUTER JOIN Capspay.Hg_Contract_Type ncont_type ON ncont_type.contract_type_id = niscale_rate.contract_type_id
                                                                                           AND ncont_type.is_deleted = 0
                                                                                           AND (ncont_type.contract_type = 'COMMERCIAL'
                                                                                                 OR COALESCE(niscale_rate.contract_type_id, '') = '')
                                    LEFT OUTER JOIN Capspay.Hg_Contract_Type xcont_type ON xcont_type.contract_type_id = xiscale_rate.contract_type_id
                                                                                           AND xcont_type.is_deleted = 0
                                    WHERE           xiscale_rate.schedule_occupation_id = niscale_rate.schedule_occupation_id
                                                    AND (xcont_type.contract_type = 'COMMERCIAL'
                                                          OR COALESCE(xiscale_rate.contract_type_id, '') = '')
                                                    AND scale_rate.scale_rate_id = xiscale_rate.scale_rate_id
                                                    AND xiscale_rate.is_deleted = 0
                                    ORDER           BY
                                     COALESCE(ncont_type.contract_type, '') DESC,
                                     niscale_rate.effective_date), '2099-12-31') AS nextRateChange
          FROM            Capspay.Hg_Schedule_Occupation sched_occ
          INNER JOIN      Capspay.Hg_Scale_Rate scale_rate ON scale_rate.schedule_occupation_id = sched_occ.schedule_occupation_id
                                                              AND scale_rate.is_deleted = 0
                                                              AND sched_occ.is_active = 1
          INNER JOIN      Capspay.Hg_Schedule sched ON sched_occ.schedule_id = sched.schedule_id
                                                       AND sched.is_deleted = 0
          INNER JOIN      Capspay.Hg_Union_Contract un_cont ON sched.union_contract_id = un_cont.union_contract_id
                                                               AND un_cont.is_deleted = 0
          INNER JOIN      Capspay.Ax_Union_Local un ON un_cont.union_local_id = un.union_local_id
                                                       AND un.is_deleted = 0
          INNER JOIN      Capspay.Hg_Contract cont ON cont.contract_id = un_cont.contract_id
                                                      AND cont.is_deleted = 0
          LEFT OUTER JOIN Capspay.Tc_Timecard_Type sched_tc_type ON sched_tc_type.timecard_type_id = sched.timecard_type_id
          WHERE           cont.contract_id = @P_Contract_Id
                          AND un.union_local_id = @P_Union_Local_Id
                          AND sched_occ.schedule_occupation_id = @P_Schedule_Occupation_Id
                          AND sched_occ.is_deleted = 0
                          AND (scale_rate.scale_rate_id = (SELECT          TOP(1) iscale_rate.scale_rate_id
                                                           FROM            Capspay.Hg_Scale_Rate iscale_rate
                                                           LEFT OUTER JOIN Capspay.Hg_Contract_Type cont_type ON cont_type.contract_type_id = iscale_rate.contract_type_id
                                                                                                                 AND cont_type.is_deleted = 0
                                                           WHERE           iscale_rate.schedule_occupation_id = scale_rate.schedule_occupation_id
                                                                           AND (iscale_rate.contract_type_id = @P_Contract_Type_Id
                                                                                 OR iscale_rate.contract_type_id IS NULL)
                                                                           AND @P_Effective_Date >= iscale_rate.effective_date
                                                                           AND iscale_rate.is_deleted = 0
                                                           ORDER           BY
                                                            COALESCE(cont_type.contract_type, '') DESC,
                                                            iscale_rate.effective_date DESC))
      END Try

      BEGIN Catch
          THROW;
      END Catch
  END





GO
