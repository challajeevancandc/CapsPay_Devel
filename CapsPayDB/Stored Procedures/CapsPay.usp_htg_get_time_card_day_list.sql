SET QUOTED_IDENTIFIER ON

GO

SET ANSI_NULLS ON

GO

CREATE PROCEDURE [CapsPay].[usp_htg_get_time_card_day_list] @P_Tch_Id VARCHAR(255)
AS
  BEGIN
      SET NOCOUNT ON;
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

      BEGIN TRY
          IF @P_Tch_Id = 0
            RETURN;

          ---Results
          SELECT          DISTINCT
                          tcd.timecard_header_id AS timecardHeaderId,
                          tcd.timecard_day_id AS timecardDayId,
                          tch.is_calc_error AS isCalcError,
                          tcd.g_grid_index AS gridIndex,
                          tcd.location_id AS locationId,
                          tcd.project_location_id AS projectLocationId,
                          COALESCE(loc.loc_code, '') + ' - '
                          + COALESCE(proj_loc.zip, '') AS locationCode,--workLocation
                          COALESCE(loc.loc_state, '') AS workState,
                          tcd.g_date AS gridDate,
                          tch.start_of_week AS startOfWeek,
                          tcd.g_day_of_week AS gridDayOfWeek,
                          tcd.g_work_day_num AS gridConsecutiveDay,
                          tcd.g_day_of_week AS gridDayNumber,
                          tcd.g_is_waive_mp1 AS isWaiveMp1,
                          tcd.g_is_waive_mp2 AS isWaiveMp2,
                          tcd.g_is_idle AS isIdle,
                          tcd.g_is_holiday AS isHoliday,
                          COALESCE(tcd.g_is_half_day, 0) AS isHalfDay,
                          tcd.g_is_travel AS isTravel,
                          tcd.g_is_work AS isWork,
                          tcd.g_is_on_prod AS isProduction,
                          COALESCE(tcd.travel_to_leave, 0.00) AS travelToLeave,
                          COALESCE(tcd.travel_to_arrive, 0.00) AS travelToArrive,
                          COALESCE(tcd.sag_makeup_ward_to_in, 0.00) AS sagMakeUpWardToIn,
                          COALESCE(tcd.sag_makeup_ward_to_out, 0.00) AS sagMakeUpWardToOut,
                          tcd.g_time_in AS timeIn,
                          tcd.g_is_ndb AS isNdb,
                          COALESCE(tcd.g_time_ndb_out, 0.00) AS ndbTimeOut,
                          tcd.g_time_ndb_in AS ndbTimeIn,
                          tcd.g_time_m1_out AS meal1TimeOut,
                          tcd.g_time_m1_in AS meal1TimeIn,
                          tcd.g_is_walking_m1 AS isWalkingMeal1,
                          tcd.g_time_m2_out AS meal2TimeOut,
                          tcd.g_time_m2_in AS meal2TimeIn,
                          tcd.g_is_walking_m2 AS isWalkingMeal2,
                          tcd.g_time_out AS [timeOut],
                          COALESCE(tcd.g_punch_time_in, 0) AS punchTimeIn,
                          COALESCE(tcd.g_punch_time_m1_out, 0) AS punchTimeMeal1Out,
                          COALESCE(tcd.g_punch_time_m1_in, 0) AS punchTimeMeal1In,
                          COALESCE(tcd.g_punch_time_out, 0) AS punchTimeOut,
                          COALESCE(tcd.g_travel_hours, 0) AS travelHours,
                          COALESCE(tcd.g_unpaid_travel_hours_to, 0) AS unPaidTravelHoursTo,
                          COALESCE(tcd.g_unpaid_travel_hours_from, 0) AS unPaidTravelHoursFrom,
                          COALESCE(tcd.g_time_set_dismissal, 0) AS timeSetDismissal,
                          COALESCE(tcd.sag_makeup_ward_from_in, 0.00) AS sagMakeUpWardFromIn,
                          COALESCE(tcd.sag_makeup_ward_from_out, 0.00) AS sagMakeUpWardFromOut,
                          COALESCE(tcd.travel_from_leave, 0.00) AS travelFromLeave,
                          COALESCE(tcd.travel_from_arrive, 0.00) AS travelFromArrive,
                          tcd.sag_wardrobe AS sagWardrobe,
                          tcd.sag_stunt_adj AS sagStuntAdjustment,
                          tcd.sag_smoke_pay AS sagSmokePay,
                          tcd.sag_wet_pay AS sagWetPay,
                          tcd.sag_nude_pay AS sagNudePay,
                          occ.schedule_occupation_id AS contractUnionScheduleOccupationId,
                          COALESCE(occ.prod_fee, 0.00) AS prodFee,
                          COALESCE(occ.distant_prod_fee, 0.00) AS distantProdFee,
                          COALESCE(occ.prod_fee_cap, 0.00) AS prodFeeCap,
                          COALESCE(occ.distant_prod_fee_cap, 0.00) AS distantProdFeeCap,
                          COALESCE(occ.prod_fee_units, '') AS prodFeeUnits,
                          tcd.occupation_id AS occupationId,
                          sched_occ.occ_code AS occupationCode,
                          sched_occ.[description] AS jobTitle,
                          COALESCE(tcd.pay_rate, tch.pay_rate) AS payRate,
                          COALESCE(tcd.g_guarantee_hours, 0) AS guaranteeHours,
                          COALESCE(tcd.ot_premium_based_on, 0) AS otPremiumBasedOn,
                          COALESCE(tcd.hourly_ot_rate, 0.00) AS hourlyOtRate,
                          COALESCE(scale_rate.scale_rate, 0.00) AS scaleRate,
                          scale_rate.rate_units AS rateUnits,
                          COALESCE(scale_rate.hourly_scale_rate, 0.00) AS hourlyScaleRate,
                          tcd.g_work_zone AS workZone,
                          COALESCE(tcd.ot_rule_name, '') AS otRuleName,
                          tcd.ot_rule_id AS otRuleId,
                          tcd.meal_penalty_id AS mPRuleId,
                          COALESCE(tcd.mp_rule_name, '') AS mpRuleName,
                          COALESCE(tcd.cd_rule_name, '') AS cdRuleName,
                          tcd.hg_consec_day_rule_id AS cdRuleId,
                          COALESCE(tcd.cod_rule_name, '') AS codRuleName,
                          tcd.hg_change_of_day_rule_id AS codRuleId,
                          COALESCE(tcd.rv_rule_name, '') AS rvRuleName,
                          tcd.hg_rest_violation_rule_id AS rvRuleId,
                          tcd.rv_hours AS rvHours,
                          tcd.rv_hours_override AS rvHoursOverride,
                          COALESCE(tcd.np_rule_name, '') AS npRuleName,
                          tcd.night_premium_id AS npRuleId,
                          COALESCE(g_is_wet, 0) AS isWet,
                          COALESCE(g_is_smoke, 0) AS isSmoke,
                          COALESCE(g_is_dust, 0) AS isDust,
                          COALESCE(g_is_snow, 0) AS isSnow,
                          COALESCE(g_is_wig, 0) AS isWig,
                          COALESCE(g_is_makeup, 0) AS isMakeup,
                          COALESCE(g_bump, 0) AS bump,
                          COALESCE(g_allowance, 0) AS allowance,
                          COALESCE(g_other_adjustment, 0) AS otherAdjustment,
                          COALESCE(g_stunt_adjustment, 0) AS stuntAdjustment,
                          COALESCE(g_is_additional_spot, 0) AS isAdditionalSpot,
                          COALESCE(g_is_photodouble, 0) AS isPhotoDouble,
                          COALESCE(g_is_integration, 0) AS isIntegration,
                          COALESCE(g_is_foreign_use, 0) AS isForeignUse,
                          COALESCE(ws.work_status, tcd.work_status) AS workStatus,
                          CASE
                            WHEN tcd.work_status > ' ' THEN
                              COALESCE(ws.work_status_desc, '*' + tcd.work_status)
                            ELSE
                              ''
                          END AS workStatusDescription,
                          COALESCE(is_day_ended_in_gold, 0) AS isDayEndedInGold,
                          COALESCE(unworked_paid_hrs, 0) AS unWorkedPaidHours,
                          COALESCE(worked_1x_hours, 0) AS worked1xHours,
                          COALESCE(worked_all_hours, 0) AS workedAllHours,
                          COALESCE(paid_1x_hours, 0) AS paid1xHours,
                          COALESCE(paid_all_hours, 0) AS paidAllHours,
                          g_is_apply_grace_period_1 AS isApplyGracePeriod1,
                          g_is_apply_grace_period_2 AS isApplyGracePeriod2,
                          g_is_apply_wrap_period AS isApplyWrapPeriod,
                          COALESCE(is_wk_tot_include_travel, 0) AS isWorkTotalIncludeTravel,
                          COALESCE(g_pension_hours, 0) AS pensionHours,
                          COALESCE(actual_unpaid_travel_hours, 0) AS actualUnPaidTravelHours,
                          COALESCE(venue_high_hours, 0.00) AS venueHighHours,
                          COALESCE(venue_high_maint, 0.00) AS venueHighMaintenance,
                          COALESCE(venue_construct_hours, 0.00) AS venueConstructHours,
                          COALESCE(venue_construct_maint, 0.00) AS venueConstructMaintenance,
                          COALESCE(venue_rigging_hours, 0.00) AS venueRiggingHours,
                          COALESCE(venue_rigging_maint, 0.00) AS venueRiggingMaintenance,
                          COALESCE(venue_loading_100, 0.00) AS venueLoading100,
                          COALESCE(venue_loading_150, 0.00) AS venueLoading150,
                          COALESCE(venue_loading_200, 0.00) AS venueLoading200,
                          COALESCE(venue_base_maint_100, 0.00) AS venueBaseMaintenance100,
                          COALESCE(venue_base_maint_150, 0.00) AS venueBaseMaintenance150,
                          COALESCE(venue_base_maint_200, 0.00) AS venueBaseMaintenance200,
                          COALESCE(is_venue_meal_paid, 0) AS isVenueMealPaid,
                          COALESCE(job_100, 0.00) AS job100,
                          COALESCE(job_150, 0.00) AS job150,
                          COALESCE(job_200, 0.00) AS job200,
                          '1' AS isTruckLoadingBump,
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
                          COALESCE(tcd.client_prod_job_num_id, '') AS clientProductionJobNumberId,
                          tcd.is_deleted AS deleted,
                          tcd.update_count AS updateCount,
                          tcd.updated_on AS updateDatetime,
                          tcd.updated_by AS updateUser,
                          proj_emp.update_count AS projectEmployeeUpdateCount,
                          occ.update_count AS occupationUpdateCount,
                          tcd.sick_or_vacation AS sickOrVacation,
                          tcd.sick_or_vacation_hrs AS sickOrVacationHours,
						  tcd.G_Pension_Gross AS pensionGross,
						  tcd.G_Pension_Units AS pensionUnits,
						  tcd.Is_Disallow_InOut_Times AS isDisallowInOutTimes,
						  tcd.Spread_Of_Hours_Rule_Id AS sohRuleId,
						  tcd.SOH_Rule_Name AS sohRuleName,
                          tcd.Is_111_MP_Approved AS is111MpApproved,
						  pbd.Crew_Call_Time AS crewCallTime
          FROM            Capspay.Tc_Timecard_Day tcd
          INNER JOIN      Capspay.Tc_Timecard_Header tch ON tcd.timecard_header_id = tch.timecard_header_id
                                                            AND tch.is_deleted = 0
          INNER JOIN      Capspay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                                 AND pb.is_deleted = 0
		  LEFT JOIN    CapsPay.Pa_Batch_Defaults pbd ON pbd.Batch_Id = pb.Batch_Id AND tcd.G_Date=pbd.Shoot_Date AND pbd.Is_Deleted=0
          INNER JOIN      Capspay.Cl_Project proj ON pb.project_id = proj.project_id
                                                     AND proj.is_deleted = 0
          INNER JOIN      Capspay.Em_Project_Employee proj_emp ON proj_emp.project_employee_id = tch.project_employee_id
                                                                  AND proj_emp.is_deleted = 0
          LEFT JOIN       Capspay.Em_Occupation occ ON occ.occupation_id = tcd.occupation_id
                                                       AND occ.is_deleted = 0
          LEFT JOIN       Capspay.Hg_Schedule_Occupation sched_occ ON sched_occ.schedule_occupation_id = occ.schedule_occupation_id
          LEFT OUTER JOIN Capspay.Su_Location loc ON loc.location_id = tcd.location_id
                                                     AND loc.is_deleted = 0
          LEFT OUTER JOIN Capspay.Cl_Project_Location proj_loc ON proj_loc.project_id = proj.project_id
                                                                  AND proj_loc.project_location_id = ISNULL(tcd.project_location_id, tch.project_location_id)
                                                                  AND proj_loc.is_deleted = 0
          LEFT OUTER JOIN Capspay.Su_Work_Status ws ON tcd.work_status = ws.work_status_desc
                                                       AND proj.contract_type_id = ws.contract_type_id
                                                       AND ws.is_deleted = 0
                                                       AND (ISNULL(ws.union_local_id, 0) = ISNULL((SELECT TOP(1) ws2.union_local_id
                                                                                                   FROM   Capspay.Su_Work_Status ws2
                                                                                                   JOIN   Capspay.Hg_Contract_Type cont_type ON cont_type.contract_type_id = ws2.contract_type_id
                                                                                                   WHERE  tcd.work_status = ws2.work_status_desc
                                                                                                          AND ws2.is_deleted = 0
                                                                                                          AND (ws2.contract_type_id = proj.contract_type_id
                                                                                                                OR COALESCE(ws2.contract_type_id, '') = '')
																										  AND (ws2.Union_Local_Id IS NULL OR
                                                                                                          tch.Union_Local_Id=ws2.Union_Local_Id)
                                                                                                   ORDER  BY
                                                                                                    COALESCE(cont_type.contract_type, '') DESC,
                                                                                                    COALESCE(ws2.work_status_desc, '') DESC,
                                                                                                    COALESCE(ws2.union_local_id, 0) DESC), 0))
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
						  and iif((pb.Payroll_Soruce_Id=10 and tch.is_calc_error=1),0,1)=1
	UNION ALL
          SELECT          DISTINCT
                          tcd.timecard_header_id AS timecardHeaderId,
                          tcd.timecard_day_id AS timecardDayId,
                          tch.is_calc_error AS isCalcError,
                          tcd.g_grid_index AS gridIndex,
                          tcd.location_id AS locationId,
                          tcd.project_location_id AS projectLocationId,
                          COALESCE(loc.loc_code, '') + ' - '
                          + COALESCE(proj_loc.zip, '') AS locationCode,--workLocation
                          COALESCE(loc.loc_state, '') AS workState,
                          tcd.g_date AS gridDate,
                          tch.start_of_week AS startOfWeek,
                          tcd.g_day_of_week AS gridDayOfWeek,
                          tcd.g_work_day_num AS gridConsecutiveDay,
                          tcd.g_day_of_week AS gridDayNumber,
                          tcd.g_is_waive_mp1 AS isWaiveMp1,
                          tcd.g_is_waive_mp2 AS isWaiveMp2,
                          tcd.g_is_idle AS isIdle,
                          tcd.g_is_holiday AS isHoliday,
                          COALESCE(tcd.g_is_half_day, 0) AS isHalfDay,
                          tcd.g_is_travel AS isTravel,
                          tcd.g_is_work AS isWork,
                          tcd.g_is_on_prod AS isProduction,
                          COALESCE(tcd.travel_to_leave, 0.00) AS travelToLeave,
                          COALESCE(tcd.travel_to_arrive, 0.00) AS travelToArrive,
                          COALESCE(tcd.sag_makeup_ward_to_in, 0.00) AS sagMakeUpWardToIn,
                          COALESCE(tcd.sag_makeup_ward_to_out, 0.00) AS sagMakeUpWardToOut,
                          tcd.g_time_in AS timeIn,
                          tcd.g_is_ndb AS isNdb,
                          COALESCE(tcd.g_time_ndb_out, 0.00) AS ndbTimeOut,
                          tcd.g_time_ndb_in AS ndbTimeIn,
                          tcd.g_time_m1_out AS meal1TimeOut,
                          tcd.g_time_m1_in AS meal1TimeIn,
                          tcd.g_is_walking_m1 AS isWalkingMeal1,
                          tcd.g_time_m2_out AS meal2TimeOut,
                          tcd.g_time_m2_in AS meal2TimeIn,
                          tcd.g_is_walking_m2 AS isWalkingMeal2,
                          tcd.g_time_out AS [timeOut],
                          COALESCE(tcd.g_punch_time_in, 0) AS punchTimeIn,
                          COALESCE(tcd.g_punch_time_m1_out, 0) AS punchTimeMeal1Out,
                          COALESCE(tcd.g_punch_time_m1_in, 0) AS punchTimeMeal1In,
                          COALESCE(tcd.g_punch_time_out, 0) AS punchTimeOut,
                          COALESCE(tcd.g_travel_hours, 0) AS travelHours,
                          COALESCE(tcd.g_unpaid_travel_hours_to, 0) AS unPaidTravelHoursTo,
                          COALESCE(tcd.g_unpaid_travel_hours_from, 0) AS unPaidTravelHoursFrom,
                          COALESCE(tcd.g_time_set_dismissal, 0) AS timeSetDismissal,
                          COALESCE(tcd.sag_makeup_ward_from_in, 0.00) AS sagMakeUpWardFromIn,
                          COALESCE(tcd.sag_makeup_ward_from_out, 0.00) AS sagMakeUpWardFromOut,
                          COALESCE(tcd.travel_from_leave, 0.00) AS travelFromLeave,
                          COALESCE(tcd.travel_from_arrive, 0.00) AS travelFromArrive,
                          tcd.sag_wardrobe AS sagWardrobe,
                          tcd.sag_stunt_adj AS sagStuntAdjustment,
                          tcd.sag_smoke_pay AS sagSmokePay,
                          tcd.sag_wet_pay AS sagWetPay,
                          tcd.sag_nude_pay AS sagNudePay,
                          occ.schedule_occupation_id AS contractUnionScheduleOccupationId,
                          COALESCE(occ.prod_fee, 0.00) AS prodFee,
                          COALESCE(occ.distant_prod_fee, 0.00) AS distantProdFee,
                          COALESCE(occ.prod_fee_cap, 0.00) AS prodFeeCap,
                          COALESCE(occ.distant_prod_fee_cap, 0.00) AS distantProdFeeCap,
                          COALESCE(occ.prod_fee_units, '') AS prodFeeUnits,
                          tcd.occupation_id AS occupationId,
                          sched_occ.occ_code AS occupationCode,
                          sched_occ.[description] AS jobTitle,
                          COALESCE(tcd.pay_rate, tch.pay_rate) AS payRate,
                          COALESCE(tcd.g_guarantee_hours, 0) AS guaranteeHours,
                          COALESCE(tcd.ot_premium_based_on, 0) AS otPremiumBasedOn,
                          COALESCE(tcd.hourly_ot_rate, 0.00) AS hourlyOtRate,
                          COALESCE(scale_rate.scale_rate, 0.00) AS scaleRate,
                          scale_rate.rate_units AS rateUnits,
                          COALESCE(scale_rate.hourly_scale_rate, 0.00) AS hourlyScaleRate,
                          tcd.g_work_zone AS workZone,
                          COALESCE(tcd.ot_rule_name, '') AS otRuleName,
                          tcd.ot_rule_id AS otRuleId,
                          tcd.meal_penalty_id AS mPRuleId,
                          COALESCE(tcd.mp_rule_name, '') AS mpRuleName,
                          COALESCE(tcd.cd_rule_name, '') AS cdRuleName,
                          tcd.hg_consec_day_rule_id AS cdRuleId,
                          COALESCE(tcd.cod_rule_name, '') AS codRuleName,
                          tcd.hg_change_of_day_rule_id AS codRuleId,
                          COALESCE(tcd.rv_rule_name, '') AS rvRuleName,
                          tcd.hg_rest_violation_rule_id AS rvRuleId,
                          tcd.rv_hours AS rvHours,
                          tcd.rv_hours_override AS rvHoursOverride,
                          COALESCE(tcd.np_rule_name, '') AS npRuleName,
                          tcd.night_premium_id AS npRuleId,
                          COALESCE(g_is_wet, 0) AS isWet,
                          COALESCE(g_is_smoke, 0) AS isSmoke,
                          COALESCE(g_is_dust, 0) AS isDust,
                          COALESCE(g_is_snow, 0) AS isSnow,
                          COALESCE(g_is_wig, 0) AS isWig,
                          COALESCE(g_is_makeup, 0) AS isMakeup,
                          COALESCE(g_bump, 0) AS bump,
                          COALESCE(g_allowance, 0) AS allowance,
                          COALESCE(g_other_adjustment, 0) AS otherAdjustment,
                          COALESCE(g_stunt_adjustment, 0) AS stuntAdjustment,
                          COALESCE(g_is_additional_spot, 0) AS isAdditionalSpot,
                          COALESCE(g_is_photodouble, 0) AS isPhotoDouble,
                          COALESCE(g_is_integration, 0) AS isIntegration,
                          COALESCE(g_is_foreign_use, 0) AS isForeignUse,
                          COALESCE(ws.work_status, tcd.work_status) AS workStatus,
                          CASE
                            WHEN tcd.work_status > ' ' THEN
                              COALESCE(ws.work_status_desc, '*' + tcd.work_status)
                            ELSE
                              ''
                          END AS workStatusDescription,
                          COALESCE(is_day_ended_in_gold, 0) AS isDayEndedInGold,
                          COALESCE(unworked_paid_hrs, 0) AS unWorkedPaidHours,
                          COALESCE(worked_1x_hours, 0) AS worked1xHours,
                          COALESCE(worked_all_hours, 0) AS workedAllHours,
                          COALESCE(paid_1x_hours, 0) AS paid1xHours,
                          COALESCE(paid_all_hours, 0) AS paidAllHours,
                          g_is_apply_grace_period_1 AS isApplyGracePeriod1,
                          g_is_apply_grace_period_2 AS isApplyGracePeriod2,
                          g_is_apply_wrap_period AS isApplyWrapPeriod,
                          COALESCE(is_wk_tot_include_travel, 0) AS isWorkTotalIncludeTravel,
                          COALESCE(g_pension_hours, 0) AS pensionHours,
                          COALESCE(actual_unpaid_travel_hours, 0) AS actualUnPaidTravelHours,
                          COALESCE(venue_high_hours, 0.00) AS venueHighHours,
                          COALESCE(venue_high_maint, 0.00) AS venueHighMaintenance,
                          COALESCE(venue_construct_hours, 0.00) AS venueConstructHours,
                          COALESCE(venue_construct_maint, 0.00) AS venueConstructMaintenance,
                          COALESCE(venue_rigging_hours, 0.00) AS venueRiggingHours,
                          COALESCE(venue_rigging_maint, 0.00) AS venueRiggingMaintenance,
                          COALESCE(venue_loading_100, 0.00) AS venueLoading100,
                          COALESCE(venue_loading_150, 0.00) AS venueLoading150,
                          COALESCE(venue_loading_200, 0.00) AS venueLoading200,
                          COALESCE(venue_base_maint_100, 0.00) AS venueBaseMaintenance100,
                          COALESCE(venue_base_maint_150, 0.00) AS venueBaseMaintenance150,
                          COALESCE(venue_base_maint_200, 0.00) AS venueBaseMaintenance200,
                          COALESCE(is_venue_meal_paid, 0) AS isVenueMealPaid,
                          COALESCE(job_100, 0.00) AS job100,
                          COALESCE(job_150, 0.00) AS job150,
                          COALESCE(job_200, 0.00) AS job200,
                          '1' AS isTruckLoadingBump,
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
                          COALESCE(tcd.client_prod_job_num_id, '') AS clientProductionJobNumberId,
                          tcd.is_deleted AS deleted,
                          tcd.update_count AS updateCount,
                          tcd.updated_on AS updateDatetime,
                          tcd.updated_by AS updateUser,
                          proj_emp.update_count AS projectEmployeeUpdateCount,
                          occ.update_count AS occupationUpdateCount,
                          tcd.sick_or_vacation AS sickOrVacation,
                          tcd.sick_or_vacation_hrs AS sickOrVacationHours,
						  tcd.G_Pension_Gross AS pensionGross,
						  tcd.G_Pension_Units AS pensionUnits,
						  tcd.Is_Disallow_InOut_Times AS isDisallowInOutTimes,
						  tcd.Spread_Of_Hours_Rule_Id AS sohRuleId,
						  tcd.SOH_Rule_Name AS sohRuleName,
                          tcd.Is_111_MP_Approved AS is111MpApproved,
						  pbd.Crew_Call_Time AS crewCallTime
          FROM            Capspay.Tc_Timecard_Day tcd
          INNER JOIN      Capspay.Tc_Timecard_Header tch ON tcd.timecard_header_id = tch.timecard_header_id
                                                            AND tch.is_deleted = 0
          INNER JOIN      Capspay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                                 AND pb.is_deleted = 0
		  left JOIN      CapsPay.Pa_Batch_Defaults pbd ON pbd.Batch_Id = pb.Batch_Id AND tcd.G_Date=pbd.Shoot_Date AND pbd.Is_Deleted=0
          INNER JOIN      Capspay.Cl_Project proj ON pb.project_id = proj.project_id
                                                     AND proj.is_deleted = 0
          LEFT JOIN      Capspay.Em_Project_Employee proj_emp ON proj_emp.project_employee_id = tch.project_employee_id
                                                                  AND proj_emp.is_deleted = 0
          LEFT JOIN       Capspay.Em_Occupation occ ON occ.occupation_id = tcd.occupation_id
                                                       AND occ.is_deleted = 0
          LEFT JOIN       Capspay.Hg_Schedule_Occupation sched_occ ON sched_occ.schedule_occupation_id = occ.schedule_occupation_id
          LEFT OUTER JOIN Capspay.Su_Location loc ON loc.location_id = tcd.location_id
                                                     AND loc.is_deleted = 0
          LEFT OUTER JOIN Capspay.Cl_Project_Location proj_loc ON proj_loc.project_id = proj.project_id
                                                                  AND proj_loc.project_location_id = ISNULL(tcd.project_location_id, tch.project_location_id)
                                                                  AND proj_loc.is_deleted = 0
          LEFT OUTER JOIN Capspay.Su_Work_Status ws ON tcd.work_status = ws.work_status_desc
                                                       AND proj.contract_type_id = ws.contract_type_id
                                                       AND ws.is_deleted = 0
                                                       AND (ISNULL(ws.union_local_id, 0) = ISNULL((SELECT TOP(1) ws2.union_local_id
                                                                                                   FROM   Capspay.Su_Work_Status ws2
                                                                                                   JOIN   Capspay.Hg_Contract_Type cont_type ON cont_type.contract_type_id = ws2.contract_type_id
                                                                                                   WHERE  tcd.work_status = ws2.work_status_desc
                                                                                                          AND ws2.is_deleted = 0
                                                                                                          AND (ws2.contract_type_id = proj.contract_type_id
                                                                                                                OR COALESCE(ws2.contract_type_id, '') = '')
																										  AND (ws2.Union_Local_Id IS NULL OR
                                                                                                          tch.Union_Local_Id=ws2.Union_Local_Id)
                                                                                                   ORDER  BY
                                                                                                    COALESCE(cont_type.contract_type, '') DESC,
                                                                                                    COALESCE(ws2.work_status_desc, '') DESC,
                                                                                                    COALESCE(ws2.union_local_id, 0) DESC), 0))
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
						  and iif((pb.Payroll_Soruce_Id=10 and tch.is_calc_error=1),0,1)=0
          ORDER           BY
            tcd.updated_on,
            tcd.timecard_day_id
      END TRY

      BEGIN CATCH
          THROW;
      END CATCH
  END

GO 
