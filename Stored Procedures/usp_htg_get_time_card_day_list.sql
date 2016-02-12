DROP PROCEDURE [CapsPay].[usp_htg_get_time_card_day_list]

Go

CREATE PROCEDURE [CapsPay].[usp_htg_get_time_card_day_list] @P_Tch_Id VARCHAR(255)
AS
  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      BEGIN Try
          IF @P_Tch_Id = 0
            RETURN
              ---Results
              SELECT          DISTINCT
                              tcd.timecard_day_id AS gIdTimecardDay,
                              COALESCE(tch.is_calc_error, 'N') AS tcdCalcError,
                              tcd.g_grid_index AS gGridIndex,
                              tcd.location_id AS gIdLocation,
                              COALESCE(tcd.project_location_id, -1) AS gIdProjectLocation,
                              COALESCE(loc.loc_code, '') + ' - '
                              + COALESCE(proj_loc.zip, '') AS gWorkLocation,
                              COALESCE(loc.loc_state, '') AS gWorkState,
                              tcd.g_date AS gDate,
                              tch.start_of_week AS gSOW,
                              tcd.g_day_of_week AS gDayOfWeek,
                              tcd.g_work_day_num AS gWorkDayNum,
                              tcd.g_is_waive_mp1 AS gWaiveMP1,
                              tcd.g_is_waive_mp2 AS gWaiveMP2,
                              tcd.g_is_idle AS gIdle,
                              tcd.g_is_holiday AS gHoliday,
                              COALESCE(tcd.g_is_half_day, 0) AS gHalfday,
                              tcd.g_is_travel AS gTravel,
                              tcd.g_is_work AS gWork,
                              tcd.g_is_on_prod AS gOnProd,
                              COALESCE(tcd.travel_to_leave, '') AS gTravelToLeave,
                              COALESCE(tcd.travel_to_arrive, '') AS gTravelToArrive,
                              COALESCE(tcd.sag_makeup_ward_to_in, '') AS gSagMakeupWardToIn,
                              COALESCE(tcd.sag_makeup_ward_to_out, '') AS gSagMakeupWardToOut,
                              tcd.g_time_in AS gTimeIn,
                              tcd.g_is_ndb AS gNdb,
                              --COALESCE(tcd.g_time_ndb_out,'') AS gTimeNdbOut,
                              tcd.g_time_ndb_in AS gTimeNdbIn,
                              tcd.g_time_m1_out AS gTimeM1Out,
                              tcd.g_time_m1_in AS gTimeM1In,
                              tcd.g_is_walking_m1 AS gWalkingM1,
                              tcd.g_time_m2_out AS gTimeM2Out,
                              tcd.g_time_m2_in AS gTimeM2In,
                              tcd.g_is_walking_m2 AS gWalkingM2,
                              tcd.g_time_out AS gTimeOut,
                              COALESCE(tcd.g_punch_time_in, 0) AS pTimeIn,
                              COALESCE(tcd.g_punch_time_m1_out, 0) AS pTimeM1Out,
                              COALESCE(tcd.g_punch_time_m1_in, 0) AS pTimeM1In,
                              COALESCE(tcd.g_punch_time_out, 0) AS pTimeOut,
                              COALESCE(tcd.g_travel_hours, 0) AS gTravelHours,
                              COALESCE(tcd.g_unpaid_travel_hours_to, 0) AS gUnpaidTravelHoursTo,
                              COALESCE(tcd.g_unpaid_travel_hours_from, 0) AS gUnpaidTravelHoursFrom,
                              COALESCE(tcd.g_time_set_dismissal, 0) AS gTimeSetDismissal,
                              COALESCE(tcd.sag_makeup_ward_from_in, '') AS gSagMakeupWardFromIn,
                              COALESCE(tcd.sag_makeup_ward_from_out, '') AS gSagMakeupWardFromOut,
                              COALESCE(tcd.travel_from_leave, '') AS gTravelFromLeave,
                              COALESCE(tcd.travel_from_arrive, '') AS gTravelFromArrive,
                              tcd.sag_wardrobe AS gSagWardrobe,
                              tcd.sag_stunt_adj AS gSagStuntAdj,
                              tcd.sag_smoke_pay AS gSagSmokePay,
                              tcd.sag_wet_pay AS gSagWetPay,
                              tcd.sag_nude_pay AS gSagNudePay,
                              occ.schedule_occupation_id AS gIdScheduleOccupation,
                              COALESCE(occ.prod_fee, '0.00') AS prodFee,
                              COALESCE(occ.distant_prod_fee, '0.00') AS distantProdFee,
                              COALESCE(occ.prod_fee_cap, '0.00') AS prodFeeCap,
                              COALESCE(occ.distant_prod_fee_cap, '0.00') AS distantProdFeeCap,
                              COALESCE(occ.prod_fee_units, '') AS prodFeeUnits,
                              tcd.occupation_id AS gIdOccupation,
                              sched_occ.occ_code AS gOccCode,
                              sched_occ.[description] AS gJobTitle,
                              COALESCE(tcd.pay_rate, occ.pay_rate) AS gPayRate,
                              COALESCE(tcd.g_guarantee_hours, occ.guarantee_hours) AS gGuaranteeHours,
                              COALESCE(tcd.ot_premium_based_on, occ.ot_premium_based_on) AS gPayPremiumOTBasedOn,
                              COALESCE(tcd.hourly_ot_rate, COALESCE(occ.hourly_ot_rate, '0.00')) AS gHourlyOTRate,
                              COALESCE(scale_rate.scale_rate, 0.00) AS gScaleRate,
                              COALESCE(scale_rate.rate_units, '0.00') AS gScaleRateUnits,
                              COALESCE(scale_rate.hourly_scale_rate, 0.00) AS gHourlyScaleRate,
                              tcd.g_work_zone AS gWorkZone,
                              COALESCE(ot_rule.rule_name, '') AS otRuleName,
                              COALESCE(mp_rule.mp_name, '') AS mpRuleName,
                              COALESCE(cd_rule.rule_name, '') AS cdRuleName,
                              COALESCE(cod_rule.rule_name, '') AS codRuleName,
                              COALESCE(rv_rule.rule_name, '') AS rvRuleName,
                              tcd.rv_hours AS rvHours,
                              tcd.rv_hours_override AS rvHoursOverride,
                              COALESCE(np_rule.np_name, '') AS npRuleName,
                              COALESCE(g_is_wet, '0') AS g_wet,
                              COALESCE(g_is_smoke, '0') AS g_smoke,
                              COALESCE(g_is_dust, '0') AS g_dust,
                              COALESCE(g_is_snow, '0') AS g_snow,
                              COALESCE(g_is_wig, '0') AS g_wig,
                              COALESCE(g_is_makeup, '0') AS g_makeup,
                              COALESCE(g_bump, '0') AS g_bump,
                              COALESCE(g_allowance, '0') AS g_allowance,
                              COALESCE(g_other_adjustment, '0') AS g_other_adjustment,
                              COALESCE(g_stunt_adjustment, '0') AS g_stunt_adjustment,
                              COALESCE(g_is_additional_spot, '0') AS g_additional_spot,
                              COALESCE(g_is_photodouble, '0') AS g_photodouble,
                              COALESCE(g_is_integration, '0') AS g_integration,
                              COALESCE(g_is_foreign_use, '0') AS g_foreign_use,
                              COALESCE(ws.work_status, tcd.work_status) AS g_work_status,
                              CASE
                                WHEN tcd.work_status > ' ' THEN
                                  COALESCE(ws.work_status_desc, '*' + tcd.work_status)
                                ELSE
                                  ''
                              END AS g_work_status_desc,
                              COALESCE(is_day_ended_in_gold, '0') AS gDayEndedInGold,
                              COALESCE(unworked_paid_hrs, '0') AS gUnworkedPaidHrs,
                              COALESCE(worked_1x_hours, '0') AS g_Worked1XHours,
                              COALESCE(worked_all_hours, '0') AS g_WorkedAllHours,
                              COALESCE(paid_1x_hours, '0') AS g_Paid1XHours,
                              COALESCE(paid_all_hours, '0') AS g_PaidAllHours,
                              g_is_apply_grace_period_1 AS gApplyGracePeriod1,
                              g_is_apply_grace_period_2 AS gApplyGracePeriod2,
                              g_is_apply_wrap_period AS gApplyWrapPeriod,
                              COALESCE(is_wk_tot_include_travel, '0') AS g_WeekTotalIncludeTravel,
                              COALESCE(g_pension_hours, '0') AS g_PensionHours,
                              COALESCE(actual_unpaid_travel_hours, '0') AS actualUnpaidTravelHours,
                              COALESCE(venue_high_hours, 0.00) AS gVenueHighHours,
                              COALESCE(venue_high_maint, 0.00) AS gVenueHighMaint,
                              COALESCE(venue_construct_hours, 0.00) AS gVenueConstructHours,
                              COALESCE(venue_construct_maint, 0.00) AS gVenueConstructMaint,
                              COALESCE(venue_rigging_hours, 0.00) AS gVenueRiggingHours,
                              COALESCE(venue_rigging_maint, 0.00) AS gVenueRiggingMaint,
                              COALESCE(venue_loading_100, 0.00) AS gVenueLoading100,
                              COALESCE(venue_loading_150, 0.00) AS gVenueLoading150,
                              COALESCE(venue_loading_200, 0.00) AS gVenueLoading200,
                              COALESCE(venue_base_maint_100, 0.00) AS gVenueBaseMaint100,
                              COALESCE(venue_base_maint_150, 0.00) AS gVenueBaseMaint150,
                              COALESCE(venue_base_maint_200, 0.00) AS gVenueBaseMaint200,
                              COALESCE(is_venue_meal_paid, '0') AS gVenueMealPaid,
                              COALESCE(job_100, 0.00) AS gJob100,
                              COALESCE(job_150, 0.00) AS gJob150,
                              COALESCE(job_200, 0.00) AS gJob200,
                              '1' AS gTruckLoadingBump,
                              COALESCE(tcd.tk1_val, '') AS tk1Value,
                              COALESCE(tcd.tk2_val, '') AS tk2Value,
                              COALESCE(tcd.tk3_val, '') AS tk3Value,
                              COALESCE(tcd.tk4_val, '') AS tk4Value,
                              COALESCE(tcd.tk5_val, '') AS tk5Value,
                              COALESCE(tcd.tk6_val, '') AS tk6Value,
                              COALESCE(tcd.tk7_val, '') AS tk7Value,
                              COALESCE(tcd.tk8_val, '') AS tk8Value,
                              COALESCE(tcd.tk9_val, '') AS tk9Value,
                              COALESCE(tcd.tk10_val, '') AS tk10Value,
                              COALESCE(tcd.client_prod_job_num_id, COALESCE(pb.client_prod_job_num_id, '')) AS gIdclientProdJobNum,
                              tcd.is_deleted AS tcdDeleted,
                              tcd.update_count AS tcdUpdateCount,
                              tcd.updated_on AS tcdUpdateDatetime,
                              tcd.updated_by AS tcdUpdateUser,
                              proj_emp.update_count AS peUpdateCount,
                              occ.update_count AS peOccUpdateCount,
                              tcd.sick_or_vacation AS g_sickVacation,
                              tcd.sick_or_vacation_hrs AS g_sickVacationHrs
              FROM            Capspay.Tc_Timecard_Day tcd
              INNER JOIN      Capspay.Tc_Timecard_Header tch ON tcd.timecard_header_id = tch.timecard_header_id
                                                                AND tch.is_deleted = 0
              INNER JOIN      Capspay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                                     AND pb.is_deleted = 0
              INNER JOIN      Capspay.Cl_Project proj ON pb.project_id = proj.project_id
                                                         AND proj.is_deleted = 0
              INNER JOIN      Capspay.Em_Project_Employee proj_emp ON proj_emp.project_employee_id = tch.project_employee_id
                                                                      AND proj_emp.is_deleted = 0
              INNER JOIN      Capspay.Em_Occupation occ ON occ.occupation_id = tcd.occupation_id
                                                           AND occ.is_deleted = 0
              INNER JOIN      Capspay.Hg_Schedule_Occupation sched_occ ON sched_occ.schedule_occupation_id = occ.schedule_occupation_id
              LEFT OUTER JOIN Capspay.Su_Location loc ON loc.location_id = tcd.location_id
                                                         AND loc.is_deleted = 0
              LEFT OUTER JOIN Capspay.Cl_Project_Location proj_loc ON proj_loc.project_id = proj.project_id
                                                                      AND proj_loc.project_location_id = tcd.project_location_id
                                                                      AND proj_loc.is_deleted = 0
              LEFT OUTER JOIN Capspay.Hg_Ot_Rule ot_rule ON tcd.ot_rule_id = ot_rule.ot_rule_id
                                                            AND ot_rule.is_deleted = 0
              LEFT OUTER JOIN Capspay.Hg_Meal_Penalty mp_rule ON tcd.meal_penalty_id = mp_rule.meal_penalty_id
                                                                 AND mp_rule.is_deleted = 0
              LEFT OUTER JOIN Capspay.Hg_Consec_Day_Rule cd_rule ON tcd.meal_penalty_id = cd_rule.hg_consec_day_rule_id
                                                                    AND cd_rule.is_deleted = 0
              LEFT OUTER JOIN Capspay.Hg_Change_Of_Day_Rule cod_rule ON cod_rule.hg_change_of_day_rule_id = tcd.hg_change_of_day_rule_id
                                                                        AND cod_rule.is_deleted = 0
              LEFT OUTER JOIN Capspay.Hg_Rest_Violation_Rule rv_rule ON rv_rule.hg_rest_violation_rule_id = tcd.hg_rest_violation_rule_id
                                                                        AND rv_rule.is_deleted = 0
              LEFT OUTER JOIN Capspay.Hg_Night_Premium np_rule ON np_rule.night_premium_id = tcd.night_premium_id
                                                                  AND np_rule.is_deleted = 0
              LEFT OUTER JOIN Capspay.Su_Work_Status ws ON tcd.work_status = ws.work_status_desc
                                                           AND proj.contract_type_id = ws.contract_type_id
                                                           AND ws.is_deleted = 0
                                                           AND (ws.union_local_id = (SELECT TOP(1) ws2.union_local_id
                                                                                     FROM   Capspay.Su_Work_Status ws2
                                                                                     JOIN   Capspay.Hg_Contract_Type cont_type ON cont_type.contract_type_id = ws2.contract_type_id
                                                                                     WHERE  tcd.work_status = ws2.work_status_desc
                                                                                            AND ws2.is_deleted = 0
                                                                                            AND (ws2.contract_type_id = proj.contract_type_id
                                                                                                  OR COALESCE(ws2.contract_type_id, '') = '')
                                                                                     ORDER  BY
                                                                                      COALESCE(cont_type.contract_type, '') DESC,
                                                                                      COALESCE(ws2.work_status_desc, '') DESC,
                                                                                      COALESCE(ws2.union_local_id, '0') DESC))
              LEFT OUTER JOIN Capspay.Hg_Scale_Rate scale_rate ON scale_rate.schedule_occupation_id = occ.schedule_occupation_id
                                                                  AND scale_rate.is_deleted = 0
                                                                  AND (scale_rate.scale_rate_id = (SELECT          TOP(1) scale_rate_id
                                                                                                   FROM            Capspay.Hg_Scale_Rate iscale_rate
                                                                                                   LEFT OUTER JOIN Capspay.Hg_Contract_Type cont_type ON cont_type.contract_type_id =
                                                                                                                                                         iscale_rate.contract_type_id
                                                                                                                                                         AND cont_type.is_deleted = 0
                                                                                                   WHERE           iscale_rate.schedule_occupation_id = scale_rate.schedule_occupation_id
                                                                                                                   AND iscale_rate.is_deleted = 0
                                                                                                                   AND (iscale_rate.contract_type_id = proj.contract_type_id
                                                                                                                         OR COALESCE(iscale_rate.contract_type_id, '') = '')
                                                                                                                   AND tcd.g_date >= iscale_rate.effective_date
                                                                                                   ORDER           BY
                                                                                                    COALESCE(cont_type.contract_type, '') DESC,
                                                                                                    iscale_rate.effective_date DESC))
              WHERE           tcd.timecard_header_id = @P_Tch_Id
                              AND tcd.is_deleted = 0
              ORDER           BY
                tcd.timecard_day_id
      END Try

      BEGIN Catch
          THROW;
      END Catch
  END

Go 
