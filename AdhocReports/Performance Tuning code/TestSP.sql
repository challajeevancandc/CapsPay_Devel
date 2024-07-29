SET ANSI_NULLS ON

GO

SET QUOTED_IDENTIFIER ON

GO

CREATE PROCEDURE [CapsPay].[usp_htg_get_timecard_details_list_test] @P_Tch_Id   BIGINT,
                                                               @P_Batch_Id BIGINT
AS 
   BEGIN
      SET NOCOUNT ON;
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

     BEGIN TRY
          IF @P_Tch_Id = 0
             AND @P_Batch_Id = 0
            RETURN;
			
			DROP TABLE IF EXISTS #tmp_Work_Start_Date
			SELECT DISTINCT Timecard_Header_Id,Work_Start_Date
			INTO #tmp_Work_Start_Date
			FROM CapsPay.Tc_Timecard_Gross 
			WHERE Timecard_Header_Id =@P_Tch_Id AND Is_Deleted =0

			DROP TABLE IF EXISTS #tmp_tch
			CREATE TABLE #tmp_tch
			(rate_units VARCHAR(3),
       pay_rate DECIMAL(16,6),
       hourly_pay_rate DECIMAL(16,6),
			 Occupation_Id INT,
			 Timecard_Header_Id BIGINT,
			 Batch_Id BIGINT,
			 Project_Employee_Id INT,
			 Last_Name VARCHAR(200),
			 First_Name VARCHAR(200),
			 Eor_Employee_Id INT,
			 ssn VARCHAR(20))

			IF(ISNULL(@P_Tch_Id,0)!=0)
			BEGIN
			INSERT INTO #tmp_tch
			(
			    rate_units,
			    pay_rate,
			    hourly_pay_rate,
			    Occupation_Id,
			    Timecard_Header_Id,
			    Batch_Id,
				Project_Employee_Id,
				Last_Name,
				First_Name,
				Eor_Employee_Id,
				ssn
			)
			SELECT rate_units,
			    pay_rate,
			    hourly_pay_rate,
			    Occupation_Id,
			    Timecard_Header_Id,
			    Batch_Id,
				Project_Employee_Id,
				Last_Name,
				First_Name,
				Eor_Employee_Id,
				ssn
			FROM CapsPay.Tc_Timecard_Header tch
			WHERE tch.Timecard_Header_Id=@P_Tch_Id
			END
			ELSE
      BEGIN
			INSERT INTO #tmp_tch
			(
			    rate_units,
			    pay_rate,
			    hourly_pay_rate,
			    Occupation_Id,
			    Timecard_Header_Id,
			    Batch_Id,
				Project_Employee_Id,
				Last_Name,
				First_Name,
				Eor_Employee_Id,
				ssn
			)
			SELECT rate_units,
			    pay_rate,
			    hourly_pay_rate,
			    Occupation_Id,
			    Timecard_Header_Id,
			    Batch_Id,
				Project_Employee_Id,
				Last_Name,
				First_Name,
				Eor_Employee_Id,
				ssn
			FROM CapsPay.Tc_Timecard_Header tch
			WHERE tch.Batch_Id=@P_Batch_Id
            AND tch.Is_Deleted=0
			END;

			DROP TABLE IF EXISTS #employeeinfo;
			SELECT projemp.Project_Employee_Id,
			       NULL AS eor_loan_out_corp_id,
			       NULL AS employee_type_id,
			       NULL AS Agent_Id,
				   projemp.Agent_Id AS projAgentId,
			       NULL AS Is_Pay_To_Agent,
				   projemp.Is_Pay_To_Agent AS projIsPayToAgent,
			       COALESCE(clemp.last_name,tch.last_name) AS lastName,
             COALESCE(clemp.first_name,tch.first_name) AS firstName,
					   COALESCE(tch.Eor_Employee_Id,clemp.Eor_Employee_Id) AS eorEmployeeId,
					   ISNULL(clemp.ssn,tch.ssn) AS ssn,
             projemp.is_overtime_exempt,
             projemp.is_restrict_to_8_per_day,
             projemp.is_allow_pay_below_scale,
             projemp.is_on_producer_week,
             projemp.employee_id,
             Projemp.schedule_id,
             projemp.update_count,
             projemp.contract_id,
             projemp.hire_location_id,
             projemp.wcomp_type_code,
             ISNULL(projemp.Is_Draft,0) AS isPEDraft,
             ISNULL(clemp.Is_Draft,0) AS isCEDraft
				   INTO #employeeinfo
			FROM #tmp_tch tch
			JOIN CapsPay.Em_Project_Employee projemp ON projemp.Project_Employee_Id = tch.Project_Employee_Id AND projemp.Is_Deleted=0
			JOIN CapsPay.Em_Employee clemp ON clemp.Employee_Id = projemp.Employee_Id AND clemp.Is_Deleted=0

			UPDATE clemp SET lastname=COALESCE(empm.last_name,clemp.lastname),
						     clemp.firstName=COALESCE(empm.First_name,clemp.firstName) ,
					         clemp.eorEmployeeId=COALESCE(clemp.eorEmployeeId,emp.eor_employee_id),
								clemp.eor_loan_out_corp_id = emp.eor_loan_out_corp_id,
								clemp.employee_type_id = emp.employee_type_id,
								clemp.Agent_Id = emp.Agent_Id,
								clemp.Is_Pay_To_Agent = emp.Is_Pay_To_Agent
			FROM #employeeinfo clemp
			JOIN CapsPay.Eo_Eor_Employee emp ON emp.Eor_Employee_Id = clemp.eorEmployeeId AND emp.Is_Deleted=0
			JOIN CapsPay.Eo_Eor_Employee_Master empm ON empm.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id AND empm.Is_Deleted=0

			DROP TABLE IF EXISTS #tmp_occ
			SELECT occ.schedule_occupation_id AS contractUnionScheduleOccupationId,
                          occ.distant_pay_rate AS distantPayRate,
                          occ.distant_hourly_pay_rate AS distantHourlyPayRate,
                          occ.distant_guarantee_days AS distantGuaranteeDays,
                          occ.distant_guarantee_hours AS distantGuaranteeHours,
                          occ.distant_hourly_ot_rate AS distantHourlyOtRate,
						              occ.update_count AS occUpdateCount,
                          occ.tk1_default ,
                          occ.tk2_default ,
                          occ.tk3_default ,
                          occ.tk4_default ,
                          occ.tk5_default ,
                          occ.tk6_default ,
                          occ.tk7_default ,
                          occ.tk8_default ,
                          occ.tk9_default ,
                          occ.tk10_default,
						              COALESCE(Tch.rate_units, occ.rate_units) AS rateUnit,
                          COALESCE(Tch.pay_rate, occ.pay_rate) AS payRate,
                          COALESCE(Tch.hourly_pay_rate, occ.hourly_pay_rate) AS hourlyPayRate,
						              occ.ot_premium_based_on,
						              occ.guarantee_hours,
						              occ.hourly_ot_rate,
						              occ.min_call_hrs,
						              occ.guarantee_days,
						              COALESCE(occ.prod_fee, 0.00) AS prodFee,
                          COALESCE(occ.prod_fee_cap, 0.00) AS prodFeeCap,
                          COALESCE(occ.distant_prod_fee, 0.00) AS distantProdFee,
                          COALESCE(occ.distant_prod_fee_cap, 0.00) AS distantProdFeeCap,
                          COALESCE(occ.prod_fee_units, '') AS prodFeeUnits,
						              occ.Occupation_Id
						              INTO #tmp_occ
			                   FROM #tmp_tch tch
			            JOIN CapsPay.Em_Occupation occ ON occ.Occupation_Id = tch.Occupation_Id AND occ.Is_Deleted=0
			IF NOT EXISTS (SELECT 1 FROM CapsPay.Tc_Timecard_Header
			WHERE  Timecard_Header_Id =@P_Tch_Id AND Is_Deleted =0 AND Tc_Automation_Tracking_Id IS NOT NULL)

			BEGIN
			INSERT INTO temptable
(
    [timecardHeaderId],
    [timecardHeaderAdjustedFromId],
    [isFlagged],
    [isNegativeAdjustment],
    [isAllowWalkingMeals],
    [isSuppressRegPay],
    [defaultWorkZone],
    [isDefaultOnProd],
    [isTravelAtOTPremRate],
    [isprojIgnorePremiumOT],
    [isAllowPremiumOT],
    [workStartDate],
    [batchStatus],
    [batchType],
    [dueDate],
    [lastname],
    [firstname],
    [ssn],
    [employeeTypeName],
    [fullAddress],
    [isOnProducerWeek],
    [startOfProducersWeek],
    [isOvertimeExempt],
    [restrictTo8PerDay],
    [isAllowPayBelowScale],
    [hireLocationName],
    [batchId],
    [projectId],
    [projectEmployeeId],
    [employeeId],
    [occupationId],
    [scaleRate],
    [scaleRateUnit],
    [hourlyScaleRate],
    [contractUnionId],
    [scheduleId],
    [contractUnionScheduleOccupationId],
    [distantPayRate],
    [distantHourlyPayRate],
    [distantGuaranteeDays],
    [distantGuaranteeHours],
    [distantHourlyOtRate],
    [projectEmployeeUpdateCount],
    [occUpdateCount],
    [projectName],
    [contractType],
    [projectCategory],
    [projectSpecialRule],
    [budgetType],
    [clientId],
    [isOptionToWaiveMp],
    [isGoldTimeSuppoted],
    [isPrevWkConsecDays],
    [isSundayIsDay7],
    [isCalcFringes],
    [isRequiredHireLocation],
    [isSameBumpOnPremiumDay],
    [isForcePremOtBased10],
    [otRoundingMinutes],
    [isNdbAllowed],
    [isHalfDayAllowed],
    [isForceToZeroScale],
    [amDepartment],
    [isClientCalcTax],
    [isUnlockCommOccPayRates],
    [timecardSOW],
    [isUseCostcodeMapping],
    [isIgnorePremiumOT],
    [clientType],
    [scheduleCode],
    [weeklyCap],
    [sumToTotal],
    [isPayProdFee],
    [isScaleOT],
    [isHideGuaranteedHours],
    [isPayAtScaleRate],
    [isVenueHighTime],
    [isVenueRiggingTime],
    [isVenueConstructTime],
    [isVenueLoadingTime],
    [isVenueMaintCostcodeTime],
    [venueMaintCostcodeValue],
    [isVenueJobTitleDaySplit],
    [isPay2ndMeal],
    [isPayWklyUnWorkedHrsAt1x],
    [isAutoApplyWrapGrace],
    [isSuppressDailyGuarForWkly],
    [isDisplayMpMsg],
    [isSuppressMpWaivedMsg],
    [isStayOnDay7UntilBreak],
    [isOneIdleBreaksWeek],
    [isHideDriveTime],
    [isHideUnpaidTravel],
    [isCalcProdFee],
    [timecardType],
    [timecardTypeId],
    [prevTimecardType],
    [prevTimecardTypeId],
    [workLocation],
    [workstate],
    [workCountry],
    [tk1Value],
    [tk2Value],
    [tk3Value],
    [tk4Value],
    [tk5Value],
    [tk6Value],
    [tk7Value],
    [tk8Value],
    [tk9Value],
    [tk10Value],
    [clientProductionJobNumberId],
    [startOfWeek],
    [contractId],
    [contractName],
    [occupationCode],
    [Jobtitle],
    [locationId],
    [locationCode],
    [projectLocationId],
    [rateUnit],
    [payRate],
    [hourlyPayRate],
    [isPayPremiumOt],
    [payPremiumOTBasedOn],
    [hourlyOTRate],
    [minCallHours],
    [guaranteeHours],
    [guaranteeDays],
    [isAllowPartialWorkWeek],
    [hireLocationId],
    [wCompcode],
    [isNonUnion],
    [unionid],
    [isNewCommercial],
    [isCalcError],
    [dayOverride],
    [isOverrideConsecutiveDay],
    [isPayoutHoliday],
    [isPayoutVacation],
    [isPayoutOtOnly],
    [isPayoutStOnly],
    [totalGross],
    [estimatedGross],
    [totalExpenses],
    [totalOtherPay],
    [taxFrequency],
    [voucherNumber],
    [isDeductionCalculated],
    [prodFee],
    [prodFeeCap],
    [distantProdFee],
    [distantProdFeeCap],
    [prodFeeUnits],
    [deleted],
    [updateCount],
    [updateDatetime],
    [updateUser],
    [createdBy],
    [createdOn],
    [notes],
    [textUpdateCount],
    [isCpjnAvailable],
    [corporationName],
    [isCfwtExempt],
    [isCfwtExemptForBatch],
    [isSickTimeAccrual],
    [isSickTimeAccrualForProject],
    [userId],
    [createdId],
    [Is_Allow_Pay_Below_Scale],
    [unionLocalId],
    [unionLocal],
    [textId],
    [eorEmployeeId],
    [isAuto],
    [isPensionAdjustment],
    [isHomeState],
    [payrollSourceId],
    [isPEDraft],
    [isCEDraft],
    [agentName],
    [agentAddress],
    [roundedGross],
    [source]
)
          -----Results
          SELECT          DISTINCT
                          COALESCE(Tch.timecard_header_id, -1) AS timecardHeaderId,
                          tch.timecard_header_adjusted_from_id AS timecardHeaderAdjustedFromId,
                          ISNULL(tch.is_flagged, 0) AS isFlagged,
                          ISNULL(tcha.is_negative_adjustment, 0) AS isNegativeAdjustment,
                          ISNULL(pb.is_allow_walking_meals, 0) AS isAllowWalkingMeals,
                          ISNULL(pb.is_suppress_reg_pay, 0) AS isSuppressRegPay,
                          COALESCE(pb.default_work_zone, '') AS defaultWorkZone,
                          COALESCE(pb.is_default_on_prod, 0) AS isDefaultOnProd,
                          ISNULL(pb.is_travel_at_ot_prem_rate, 0) AS isTravelAtOTPremRate,
                          ISNULL(pb.is_ignore_premium_ot, 0) AS isprojIgnorePremiumOT,
                          ISNULL(un.is_allow_ot_premium, 0) AS isAllowPremiumOT,
                          pb.work_start_date AS workStartDate,
                          pb.batch_status AS batchStatus,
                          pb.batch_type AS batchType,
                          COALESCE(pb.due_date, CAST(CONVERT(VARCHAR, GETDATE(), 10) AS DATE)) AS dueDate,
                          emp.lastname, 
                          emp.firstname,
                          emp.ssn,
                          emp_type.employee_type AS employeeTypeName,
                          CONCAT(COALESCE(emp_addr.addr_line_1, ''), ' ', COALESCE(emp_addr.addr_line_2, ''), ' ', COALESCE(emp_addr.city, ''), ' ', COALESCE(emp_addr.state, ''), ' ',
                          COALESCE(emp_addr.zip, '')
                          ) fullAddress,
                          IIF(tch_cont.is_apply_producers_week = 1,ISNULL(proj_emp.is_on_producer_week, 0),0) AS isOnProducerWeek,
                          proj.start_of_producers_week AS startOfProducersWeek,
                          ISNULL(proj_emp.is_overtime_exempt, 0) AS isOvertimeExempt,
                          ISNULL(proj_emp.is_restrict_to_8_per_day, 0) AS restrictTo8PerDay,
                          ISNULL(proj_emp.is_allow_pay_below_scale, 0) AS isAllowPayBelowScale,
                          COALESCE(hire_loc.hire_location_name, '') AS hireLocationName,
                          tch.batch_id AS batchId,
                          proj_emp.project_id AS projectId,
                          tch.project_employee_id AS projectEmployeeId,
                          proj_emp.employee_id AS employeeId,
                          tch.occupation_id AS occupationId,
                          COALESCE(scale_rate.scale_rate, 0.000000) AS scaleRate,
                          scale_rate.rate_units AS scaleRateUnit,
                          ISNULL(CONVERT(VARCHAR, scale_rate.hourly_scale_rate), 0) AS hourlyScaleRate,
                          COALESCE(un_cont.union_contract_id, 0) AS contractUnionId,
                          proj_emp.schedule_id AS scheduleId,
                          occ.contractUnionScheduleOccupationId,
                          occ.distantPayRate,
                          occ.distantHourlyPayRate,
                          occ.distantGuaranteeDays,
                          occ.distantGuaranteeHours,
                          occ.distantHourlyOtRate,
                          proj_emp.update_count AS projectEmployeeUpdateCount,
                          occ.occUpdateCount,
                          proj.proj_name AS projectName,
                          cont_type.contract_type AS contractType,
                          COALESCE(proj_cat.project_category, '') AS projectCategory,
                          COALESCE(proj_sr.project_special_rule, '') AS projectSpecialRule,
                          budget_type.budget_type AS budgetType,
                          proj.client_id AS clientId,
                          ISNULL(proj.is_option_to_waive_mp, 0) AS isOptionToWaiveMp,
                          ISNULL(cont.is_gold_time_supported, 0) AS isGoldTimeSuppoted,
                          ISNULL(cont.is_prev_wk_consec_days, 0) AS isPrevWkConsecDays,
                          ISNULL(cont.is_sunday_is_day_7, 0) AS isSundayIsDay7,
                          ISNULL(cont.is_calc_fringes, 0) AS isCalcFringes,
                          ISNULL(cont.is_hire_locations_not_required, 0) AS isRequiredHireLocation,
                          ISNULL(cont.is_same_bump_on_premium_day, 0) AS isSameBumpOnPremiumDay,
                          COALESCE(cont.is_force_prem_ot_based_10, 0) AS isForcePremOtBased10,
                          cont.ot_rounding_mins AS otRoundingMinutes,
                          COALESCE(cont.is_ndb_allowed, 0) AS isNdbAllowed,
                          ISNULL(cont.is_half_day_allowed, 0) AS isHalfDayAllowed,
                          ISNULL(proj.is_force_zero_scale, 0) AS isForceToZeroScale,
                          dept.department_name AS amDepartment,
                          ISNULL(Cl.is_calc_taxes, 0) AS isClientCalcTax,
                          COALESCE(Cl.is_unlock_comm_occ_pay_rates, 0) AS isUnlockCommOccPayRates,
                          Cl.time_card_sow AS timecardSOW,
                          ISNULL(Cl.is_use_costcode_mapping, 0) AS isUseCostcodeMapping,
                          Cl.ignore_premium_ot AS isIgnorePremiumOT,
                          Cl_type.client_type AS clientType,
                          COALESCE(sched.schedule_code, '') AS scheduleCode,
                          COALESCE(sched.weekly_cap, 0.00) AS weeklyCap,
                          COALESCE(sched.sum_to_total, '') AS sumToTotal,
                          COALESCE(sched.is_pay_prod_fee, 0) AS isPayProdFee,
                          COALESCE(sched.is_scale_ot_ind, 0) AS isScaleOT,
                          COALESCE(sched.is_hide_guarantee_hrs, 0) AS isHideGuaranteedHours,
                          COALESCE(sched.is_pay_at_scale_rate, 0) AS isPayAtScaleRate,
                          COALESCE(sched.is_venue_high_time, 0) AS isVenueHighTime,
                          COALESCE(sched.is_venue_rigging_time, 0) AS isVenueRiggingTime,
                          COALESCE(sched.is_venue_const_time, 0) AS isVenueConstructTime,
                          COALESCE(sched.is_venue_loading_time, 0) AS isVenueLoadingTime,
                          COALESCE(sched.is_venue_maint_costcode_time, 0) AS isVenueMaintCostcodeTime,
                          COALESCE(sched.venue_maint_costcode_value, 0) AS venueMaintCostcodeValue,
                          COALESCE(sched.is_venue_job_title_day_split, 0) AS isVenueJobTitleDaySplit,
                          COALESCE(sched.is_pay_2nd_meal, 0) AS isPay2ndMeal,
                          COALESCE(sched.is_pay_wkly_unworked_hrs_at_1x, 0) AS isPayWklyUnWorkedHrsAt1x,
                          COALESCE(sched.is_auto_apply_wrap_grace, 0) AS isAutoApplyWrapGrace,
                          COALESCE(sched.is_suppress_daily_guar_for_wkly, 0) AS isSuppressDailyGuarForWkly,
                          COALESCE(sched.is_display_mp_msg, 0) AS isDisplayMpMsg,
                          COALESCE(sched.is_suppress_mp_waived_msg, 0) AS isSuppressMpWaivedMsg,
                          COALESCE(sched.is_stay_on_day7_until_break, 0) AS isStayOnDay7UntilBreak,
                          COALESCE(sched.is_one_idle_breaks_wk, 0) AS isOneIdleBreaksWeek,
                          COALESCE(sched.is_hide_drive_time, 0) AS isHideDriveTime,
                          IIF(cont.is_hide_unpaid_travel = 1
                               OR sched.is_hide_unpaid_travel = 1, 1, 0) AS isHideUnpaidTravel,
                          COALESCE(sched_occ.is_calc_prod_fee, 0) AS isCalcProdFee,
                          CASE
                            WHEN (COALESCE(tch_tc_type.timecard_type, '') != 'HRC') THEN
                              COALESCE(sched_tc_type.timecard_type, '')
                            ELSE
                              COALESCE(tch_tc_type.timecard_type, sched_tc_type.timecard_type, '')
                          END AS timecardType,
                          Tch.timecard_type_id AS timecardTypeId,
                          COALESCE(tch_prev_tc_type.timecard_type, '') AS prevTimecardType,
                          Tch.prev_timecard_type_id AS prevTimecardTypeId,
                          CASE
                            WHEN COALESCE(sched_tc_type.timecard_type, tch_tc_type.timecard_type, '') = '1DSAG' THEN
                              COALESCE(pb_loc.loc_name, '')
                            ELSE
                              COALESCE(tch_loc.loc_name, pb_loc.loc_name, '')
                          END AS workLocation,
                          CASE
                            WHEN COALESCE(sched_tc_type.timecard_type, tch_tc_type.timecard_type, '') = '1DSAG' THEN
                              COALESCE(pb_loc.loc_state, '')
                            ELSE
                              COALESCE(tch_loc.loc_state, pb_loc.loc_state, '')
                          END AS workstate,
                          CASE
                            WHEN COALESCE(sched_tc_type.timecard_type, tch_tc_type.timecard_type, '') = '1DSAG' THEN
                              COALESCE(pb_loc.country, '')
                            ELSE
                              COALESCE(tch_loc.country, pb_loc.country, '')
                          END AS workCountry,
                          COALESCE(Tch_tk.tk1_val, occ.tk1_default) AS tk1Value,
                          COALESCE(Tch_tk.tk2_val, occ.tk2_default) AS tk2Value,
                          COALESCE(Tch_tk.tk3_val, occ.tk3_default) AS tk3Value,
                          COALESCE(Tch_tk.tk4_val, occ.tk4_default) AS tk4Value,
                          COALESCE(Tch_tk.tk5_val, occ.tk5_default) AS tk5Value,
                          COALESCE(Tch_tk.tk6_val, occ.tk6_default) AS tk6Value,
                          COALESCE(Tch_tk.tk7_val, occ.tk7_default) AS tk7Value,
                          COALESCE(Tch_tk.tk8_val, occ.tk8_default) AS tk8Value,
                          COALESCE(Tch_tk.tk9_val, occ.tk9_default) AS tk9Value,
                          COALESCE(Tch_tk.tk10_val, occ.tk10_default) AS tk10Value,
                          COALESCE(Tch.client_prod_job_num_id, COALESCE(pb.client_prod_job_num_id, '')) AS clientProductionJobNumberId,
                          COALESCE(Tch.start_of_week, pb.work_start_date) AS startOfWeek,
                          COALESCE(Tch.contract_id, proj_emp.contract_id) AS contractId,
                          COALESCE(tch_cont.[contract_name], cont.[contract_name]) AS contractName,
                          sched_occ.occ_code AS occupationCode,
                          sched_occ.[description] AS Jobtitle,
						  CASE
                            WHEN COALESCE(sched_tc_type.timecard_type, tch_tc_type.timecard_type, '') = '1DSAG' THEN
                              COALESCE(pb_loc.location_id, Tch.location_id, -1)
                            ELSE
                              COALESCE(Tch.location_id, COALESCE(pb_loc.location_id, -1))
                          END AS locationId,
                          --COALESCE(Tch.location_id, COALESCE(pb_loc.location_id, -1)) AS locationId,
						   CASE
                            WHEN COALESCE(sched_tc_type.timecard_type, tch_tc_type.timecard_type, '') = '1DSAG' THEN
                              COALESCE(pb_loc.Loc_Code, tch_loc.Loc_Code, '')
                            ELSE
                              COALESCE(tch_loc.Loc_Code, pb_loc.Loc_Code, '')
                          END AS locationCode,
                          CASE
                            WHEN COALESCE(sched_tc_type.timecard_type, tch_tc_type.timecard_type, '') = '1DSAG' THEN
                              COALESCE(pb.project_location_id, Tch.project_location_id, -1)
                            ELSE
                              COALESCE(Tch.project_location_id, pb.project_location_id, -1)
                          END AS projectLocationId,
						  --COALESCE(Tch.project_location_id, pb.project_location_id, -1) AS projectLocationId,
                          occ.rateUnit,
                          occ.payRate,
                          occ.hourlyPayRate,
                          CASE
                            WHEN pb.is_ignore_premium_ot = 1 THEN
                              0
                            WHEN Cl.ignore_premium_ot = 1 THEN
                              0
                            WHEN Tch.is_pay_premium_ot IS NOT NULL THEN
                              Tch.is_pay_premium_ot
                            WHEN cl_type.client_type = 'COMMERCIAL' THEN
                              1
                            ELSE
                              0
                          END AS isPayPremiumOt,
                          CASE
                            WHEN Cl_type.client_type = 'COMMERCIAL'
                                 AND occ.ot_premium_based_on > 0 THEN
                              occ.ot_premium_based_on
                            WHEN Cl_type.client_type = 'COMMERCIAL'
                                 AND occ.guarantee_hours > 0
                                 AND occ.rateUnit != 'W' THEN
                              occ.guarantee_hours
                            ELSE
                              COALESCE(Tch.ot_premium_based_on, occ.ot_premium_based_on)
                          END AS payPremiumOTBasedOn,
                          COALESCE(Tch.hourly_ot_rate, COALESCE(occ.hourly_ot_rate, 0.00)) AS hourlyOTRate,
                          COALESCE(Tch.min_call_hrs, CASE
                                                       WHEN occ.min_call_hrs > 0 THEN
                                                         occ.min_call_hrs
                                                       ELSE
                                                         COALESCE(sched.min_call_hrs, 0)
                                                     END) AS minCallHours,
                          COALESCE(Tch.guarantee_hours, occ.guarantee_hours) AS guaranteeHours,
                          COALESCE(Tch.guarantee_days, occ.guarantee_days) AS guaranteeDays,
                          COALESCE(Tch.is_allow_partial_work_week, 0) AS isAllowPartialWorkWeek,
                          CASE
                            WHEN pb.batch_type != 'Extras'
                                 AND Cl_type.client_type = 'COMMERCIAL' THEN
                              Tch.hire_location_id
                            ELSE
                              COALESCE(Tch.hire_location_id, proj_emp.hire_location_id)
                          END AS hireLocationId,
                          proj_emp.wcomp_type_code AS wCompcode,
                          COALESCE(un.is_non_union, 0) AS isNonUnion,
                          COALESCE(un.union_id, '') AS unionid,
                          COALESCE(Tch.is_new_commercial, 0) AS isNewCommercial,
                          ISNULL(Tch.is_calc_error, 0) AS isCalcError,
                          COALESCE(Tch.prior_period_work_days, 0) AS dayOverride,
                          COALESCE(Tch.is_override_consec_days, 0) AS isOverrideConsecutiveDay,
                          COALESCE(Tch.is_payout_holiday, 0) AS isPayoutHoliday,
                          COALESCE(Tch.is_payout_vacation, 0) AS isPayoutVacation,
                          COALESCE(Tch.is_payout_ot_only, 0) AS isPayoutOtOnly,
                          COALESCE(Tch.is_payout_st_only, 0) AS isPayoutStOnly,
                          COALESCE(Tch.total_gross, 0.00) AS totalGross,
                          COALESCE(Tch.estimated_gross, 0.00) AS estimatedGross,
                          COALESCE(Tch.total_expenses, 0.00) AS totalExpenses,
                          COALESCE(Tch.total_otherpay, 0.00) AS totalOtherPay,
                          COALESCE(Tch.pay_freq, '') AS taxFrequency,
                          COALESCE(Tch.voucher_number, '') AS voucherNumber,
                          COALESCE(Tch.is_deductions_calced, 0) AS isDeductionCalculated,
                          occ.prodFee,
                          occ.prodFeeCap,
                          occ.distantProdFee,
                          occ.distantProdFeeCap,
                          occ.prodFeeUnits,
                          COALESCE(Tch.is_deleted, 0) AS deleted,
                          COALESCE(Tch.update_count, 0) AS updateCount,
                          COALESCE(Tch.updated_on, 0) AS updateDatetime,
                          COALESCE(Tch.updated_by, 0) AS updateUser,
                          COALESCE(Tch.created_by, 0) AS createdBy,
                          COALESCE(Tch.created_on, '') AS createdOn,
                          COALESCE(tch_txt.comment, '') AS notes,
                          COALESCE(tch_txt.update_count, -1) AS textUpdateCount,
                          CASE
                            WHEN Cpjn.client_prod_job_num_id IS NULL THEN
                              0
                            ELSE
                              1
                          END AS isCpjnAvailable,
                          eor_lo_corp.corp_name AS corporationName,
                          tch.is_cfwt_exempt AS isCfwtExempt,
                          pb.is_cfwt_exempt AS isCfwtExemptForBatch,
                          tch.is_sick_time_accrual AS isSickTimeAccrual,
                          proj.is_sick_time_accrual AS isSickTimeAccrualForProject,
                          sysUsr.[user_id] AS userId,
                          cUsr.[user_id] AS createdId,
                          ISNULL(proj_emp.is_allow_pay_below_scale, proj.is_allow_pay_below_scale) AS Is_Allow_Pay_Below_Scale,
                          un.union_local_id AS unionLocalId,
                          un.description AS unionLocal,
                          tch_txt.text_id AS textId,
                          emp.eorEmployeeId,
                          COALESCE(Tch.is_auto, 0) AS isAuto,
                          COALESCE(tcha.is_pension_adjustment, 0) AS isPensionAdjustment,
                          IIF(COALESCE(tch_loc.loc_name, '') = 'HOME STATE', 1, 0) AS isHomeState,
						  ISNULL(pb.Payroll_Soruce_Id,0) as payrollSourceId,
						  0 AS isPEDraft,
						  0 AS isCEDraft, 
					   COALESCE(ag.Agent_Name,empag.Agent_Name,'') AS agentName,
					 IIF(ag.Agent_Id IS NOT NULL, CONCAT(
								COALESCE(ag.Addr_Line_1, ''),
								' ',
								COALESCE(ag.Addr_Line_2, ''),
								' ',
								COALESCE(ag.City, ''),
								' ',
								COALESCE(ag.[State], ''),
								' ',
								COALESCE(ag.Zip, '')
							),CONCAT(
								COALESCE(empag.Addr_Line_1, ''),
								' ',
								COALESCE(empag.Addr_Line_2, ''),
								' ',
								COALESCE(empag.City, ''),
								' ',
								COALESCE(empag.[State], ''),
								' ',
								COALESCE(empag.Zip, '')
							)) AS agentAddress,
							tch.Rounded_Gross AS roundedGross,
							tch.Source AS source
          FROM            Capspay.Tc_Timecard_Header tch
          INNER JOIN      Capspay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                                 AND pb.is_deleted = 0
					INNER JOIN #tmp_tch ON #tmp_tch.Batch_Id = pb.Batch_Id
		      LEFT JOIN #tmp_Work_Start_Date #tmp_wsd ON #tmp_wsd.Timecard_Header_Id = tch.Timecard_Header_Id
          INNER JOIN      Capspay.Em_Project_Employee proj_emp ON tch.project_employee_id = proj_emp.project_employee_id
                                                                  AND proj_emp.is_deleted = 0
          LEFT OUTER JOIN #tmp_occ occ ON tch.occupation_id = occ.occupation_id
          LEFT OUTER JOIN Capspay.Hg_Schedule_Occupation sched_occ ON occ.contractUnionScheduleOccupationId = sched_occ.schedule_occupation_id
                                                                      AND sched_occ.is_deleted = 0
          LEFT OUTER JOIN Capspay.Hg_Scale_Rate scale_rate ON sched_occ.schedule_occupation_id = scale_rate.schedule_occupation_id
                                                              AND scale_rate.is_deleted = 0
          INNER JOIN      Capspay.Hg_Contract cont ON cont.contract_id = proj_emp.contract_id AND cont.Is_Deleted = 0
          LEFT OUTER JOIN Capspay.Su_Hire_Location hire_loc ON proj_emp.hire_location_id = hire_loc.hire_location_id AND hire_loc.Is_Deleted =0
          LEFT OUTER JOIN Capspay.Su_Location pb_loc ON pb.location_id = pb_loc.location_id
                                                        AND pb_loc.is_deleted = 0
          INNER JOIN      Capspay.Cl_Project proj ON pb.project_id = proj.project_id
                                                     AND proj.is_deleted = 0
          INNER JOIN      Capspay.Cl_Client Cl ON proj.client_id = Cl.client_id
                                                  AND Cl.is_deleted = 0
          LEFT OUTER JOIN Capspay.Su_Tracking_Key_Set Tks ON proj.tracking_key_set_id = Tks.tracking_key_set_id
                                                             AND Tks.is_deleted = 0
          LEFT OUTER JOIN Capspay.Hg_Schedule sched ON sched_occ.schedule_id = sched.schedule_id
                                                       AND COALESCE(sched.is_deleted, 0) = 0
          LEFT OUTER JOIN Capspay.Hg_Union_Contract un_cont ON un_cont.union_contract_id = sched.union_contract_id
                                                               AND COALESCE(un_cont.is_deleted, 0) = 0
          LEFT OUTER JOIN Capspay.Ax_Union_Local un ON un.union_local_id = un_cont.union_local_id
                                                       AND COALESCE(un.is_deleted, 0) = 0
          LEFT OUTER JOIN Capspay.Su_Location tch_loc ON tch_loc.location_id = Tch.location_id
                                                         AND COALESCE(tch_loc.is_deleted, 0) = 0
          LEFT OUTER JOIN
            (
                SELECT stxt.Parent_Key,
                       stxt.Text_Id,
                       stxt.Comment,
					   stxt.Updated_On,
					   stxt.Update_Count
                FROM CapsPay.Su_Text stxt
                    JOIN
                    (
                        SELECT txt.Parent_Key,
                               MAX(txt.Text_Id) AS Text_Id
                        FROM CapsPay.Tc_Timecard_Header tch
                            JOIN CapsPay.Su_Text txt
                                ON txt.Parent_Key = tch.Timecard_Header_Id
                                   AND COALESCE(txt.Is_Deleted, 0) = 0
                        WHERE tch.Is_Deleted = 0
                              AND txt.parent_table = 'TCH'
                                  AND (@P_Tch_Id = 0
                                        OR tch.timecard_header_id = @P_Tch_Id)
                                  AND (@P_Batch_Id = 0
                                        OR tch.batch_id = @P_Batch_Id)
                        GROUP BY
                            --txt.Updated_On,
                            txt.Parent_Key
                    ) AS a
                        ON a.Text_Id = stxt.Text_Id
						WHERE stxt.Is_Deleted = 0
            ) tch_txt
                ON tch_txt.Parent_Key = tch.Timecard_Header_Id
          LEFT OUTER JOIN Capspay.Cl_Client_Prod_Job_Num Cpjn ON proj.client_id = Cpjn.client_id
                                                                 AND Cpjn.is_deleted = 0
          LEFT OUTER JOIN #employeeinfo emp ON emp.Project_Employee_Id = tch.Project_Employee_Id
          LEFT OUTER JOIN Capspay.Eo_Eor_Loan_Out_Corp eor_lo_corp ON emp.eor_loan_out_corp_id = eor_lo_corp.eor_loan_out_corp_id
                                                                      AND eor_lo_corp.is_deleted = 0
          LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON tch.timecard_header_id = tcha.timecard_header_id
                                                                        AND tcha.is_deleted = 0
          LEFT OUTER JOIN Capspay.Hg_Contract_Type cont_type ON proj.contract_type_id = cont_type.contract_type_id
                                                                AND cont_type.is_deleted = 0
          LEFT OUTER JOIN Capspay.Cl_Project_Category proj_cat ON proj_cat.project_category_id= ISNULL(proj.project_category_id,cl.Project_Category_Id)
                                                                  AND proj_cat.is_deleted = 0
          LEFT OUTER JOIN Capspay.Cl_Project_Special_Rule proj_sr ON pb.project_special_rule_id = proj_sr.project_special_rule_id
                                                                     AND proj_sr.is_deleted = 0
          LEFT OUTER JOIN Capspay.Cl_Budget_Type budget_type ON proj.budget_type_id = budget_type.budget_type_id
                                                                AND budget_type.is_deleted = 0
          LEFT OUTER JOIN Capspay.Cl_Department dept ON proj.department_id = dept.department_id
                                                        AND dept.is_deleted = 0
          LEFT OUTER JOIN Capspay.Cl_Client_Type cl_type ON Cl.client_type_id = cl_type.client_type_id
                                                            AND cl_type.is_deleted = 0
          LEFT OUTER JOIN Capspay.Tc_Timecard_Type tch_tc_type ON tch.timecard_type_id = tch_tc_type.timecard_type_id
                                                                  AND tch_tc_type.is_deleted = 0
          LEFT OUTER JOIN Capspay.Tc_Timecard_Type sched_tc_type ON sched.timecard_type_id = sched_tc_type.timecard_type_id
                                                                    AND sched_tc_type.is_deleted = 0
          LEFT OUTER JOIN Capspay.Tc_Timecard_Type tch_prev_tc_type ON tch.prev_timecard_type_id = tch_prev_tc_type.timecard_type_id
                                                                       AND tch_prev_tc_type.is_deleted = 0
          LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Tk tch_tk ON tch.timecard_header_id = tch_tk.timecard_header_id
                                                                  AND tch_tk.is_deleted = 0
          LEFT OUTER JOIN Capspay.Hg_Contract tch_cont ON tch.contract_id = tch_cont.contract_id
                                                          AND tch_cont.is_deleted = 0
          LEFT OUTER JOIN Capspay.Aa_Employee_Type emp_type ON emp.employee_type_id = emp_type.employee_type_id
                                                               AND emp_type.is_deleted = 0
          LEFT OUTER JOIN Capspay.Eo_Eor_Employee_Address emp_addr WITH ( NOLOCK ) ON emp_addr.eor_employee_id = emp.eorEmployeeId
                                                                                      AND emp_addr.addr_type = 'P'
                                                                                      AND emp_addr.is_latest = 1
                                                                                      AND emp_addr.is_deleted = 0
          LEFT OUTER JOIN Capspay.Sys_Security_User sysUsr ON tch.updated_by = sysUsr.security_user_id
          LEFT OUTER JOIN CapsPay.Sys_Security_User cUsr ON cUsr.security_user_id = tch.created_by
    LEFT JOIN CapsPay.Ax_Agent ag ON ag.Agent_Id = proj_emp.Agent_Id
		   AND ag.Is_Deleted=0 AND ag.Is_Active=1 
		   AND ISNULL(proj_emp.Is_Pay_To_Agent,0)=1 
		   LEFT JOIN CapsPay.Ax_Agent empag ON empag.Agent_Id = emp.Agent_Id
		   AND empag.Is_Deleted=0 AND empag.Is_Active=1 
		    AND ISNULL(emp.Is_Pay_To_Agent,0)=1 
          WHERE           tch.is_deleted = 0
                          AND (@P_Batch_Id = 0
                                OR tch.batch_id = @P_Batch_Id)
                          AND (@P_Tch_Id = 0
                                OR tch.timecard_header_id = @P_Tch_Id)
								and tch.Tc_Automation_Tracking_Id is null
                          AND ((sched_occ.schedule_occupation_id IS NULL)
                                OR (scale_rate.scale_rate_id = (SELECT          TOP(1) iscale_Rate.scale_rate_id
                                                                FROM            Capspay.Hg_Scale_Rate iscale_Rate
                                                                LEFT OUTER JOIN Capspay.Hg_Contract_Type cont_type ON cont_type.contract_type_id = iscale_Rate.contract_type_id AND cont_type.Is_Deleted = 0
                                                                WHERE           iscale_rate.schedule_occupation_id = scale_rate.schedule_occupation_id
                                                                                AND iscale_rate.is_deleted = 0
                                                                                AND (iscale_rate.contract_type_id = proj.contract_type_id
                                                                                      OR COALESCE(iscale_rate.contract_type_id, '') = '')
                                                                                AND COALESCE(#tmp_wsd.Work_Start_Date,Tch.start_of_week, pb.work_start_date) >= iscale_rate.effective_date
                                                                ORDER           BY
                                                                 COALESCE(cont_type.contract_type, '') DESC,
                                                                 iscale_rate.effective_date DESC)))		
																 END
  ELSE
  BEGIN
  INSERT INTO temptable
(
    [timecardHeaderId],
    [timecardHeaderAdjustedFromId],
    [isFlagged],
    [isNegativeAdjustment],
    [isAllowWalkingMeals],
    [isSuppressRegPay],
    [defaultWorkZone],
    [isDefaultOnProd],
    [isTravelAtOTPremRate],
    [isprojIgnorePremiumOT],
    [isAllowPremiumOT],
    [workStartDate],
    [batchStatus],
    [batchType],
    [dueDate],
    [lastname],
    [firstname],
    [ssn],
    [employeeTypeName],
    [fullAddress],
    [isOnProducerWeek],
    [startOfProducersWeek],
    [isOvertimeExempt],
    [restrictTo8PerDay],
    [isAllowPayBelowScale],
    [hireLocationName],
    [batchId],
    [projectId],
    [projectEmployeeId],
    [employeeId],
    [occupationId],
    [scaleRate],
    [scaleRateUnit],
    [hourlyScaleRate],
    [contractUnionId],
    [scheduleId],
    [contractUnionScheduleOccupationId],
    [distantPayRate],
    [distantHourlyPayRate],
    [distantGuaranteeDays],
    [distantGuaranteeHours],
    [distantHourlyOtRate],
    [projectEmployeeUpdateCount],
    [occUpdateCount],
    [projectName],
    [contractType],
    [projectCategory],
    [projectSpecialRule],
    [budgetType],
    [clientId],
    [isOptionToWaiveMp],
    [isGoldTimeSuppoted],
    [isPrevWkConsecDays],
    [isSundayIsDay7],
    [isCalcFringes],
    [isRequiredHireLocation],
    [isSameBumpOnPremiumDay],
    [isForcePremOtBased10],
    [otRoundingMinutes],
    [isNdbAllowed],
    [isHalfDayAllowed],
    [isForceToZeroScale],
    [amDepartment],
    [isClientCalcTax],
    [isUnlockCommOccPayRates],
    [timecardSOW],
    [isUseCostcodeMapping],
    [isIgnorePremiumOT],
    [clientType],
    [scheduleCode],
    [weeklyCap],
    [sumToTotal],
    [isPayProdFee],
    [isScaleOT],
    [isHideGuaranteedHours],
    [isPayAtScaleRate],
    [isVenueHighTime],
    [isVenueRiggingTime],
    [isVenueConstructTime],
    [isVenueLoadingTime],
    [isVenueMaintCostcodeTime],
    [venueMaintCostcodeValue],
    [isVenueJobTitleDaySplit],
    [isPay2ndMeal],
    [isPayWklyUnWorkedHrsAt1x],
    [isAutoApplyWrapGrace],
    [isSuppressDailyGuarForWkly],
    [isDisplayMpMsg],
    [isSuppressMpWaivedMsg],
    [isStayOnDay7UntilBreak],
    [isOneIdleBreaksWeek],
    [isHideDriveTime],
    [isHideUnpaidTravel],
    [isCalcProdFee],
    [timecardType],
    [timecardTypeId],
    [prevTimecardType],
    [prevTimecardTypeId],
    [workLocation],
    [workstate],
    [workCountry],
    [tk1Value],
    [tk2Value],
    [tk3Value],
    [tk4Value],
    [tk5Value],
    [tk6Value],
    [tk7Value],
    [tk8Value],
    [tk9Value],
    [tk10Value],
    [clientProductionJobNumberId],
    [startOfWeek],
    [contractId],
    [contractName],
    [occupationCode],
    [Jobtitle],
    [locationId],
    [locationCode],
    [projectLocationId],
    [rateUnit],
    [payRate],
    [hourlyPayRate],
    [isPayPremiumOt],
    [payPremiumOTBasedOn],
    [hourlyOTRate],
    [minCallHours],
    [guaranteeHours],
    [guaranteeDays],
    [isAllowPartialWorkWeek],
    [hireLocationId],
    [wCompcode],
    [isNonUnion],
    [unionid],
    [isNewCommercial],
    [isCalcError],
    [dayOverride],
    [isOverrideConsecutiveDay],
    [isPayoutHoliday],
    [isPayoutVacation],
    [isPayoutOtOnly],
    [isPayoutStOnly],
    [totalGross],
    [estimatedGross],
    [totalExpenses],
    [totalOtherPay],
    [taxFrequency],
    [voucherNumber],
    [isDeductionCalculated],
    [prodFee],
    [prodFeeCap],
    [distantProdFee],
    [distantProdFeeCap],
    [prodFeeUnits],
    [deleted],
    [updateCount],
    [updateDatetime],
    [updateUser],
    [createdBy],
    [createdOn],
    [notes],
    [textUpdateCount],
    [isCpjnAvailable],
    [corporationName],
    [isCfwtExempt],
    [isCfwtExemptForBatch],
    [isSickTimeAccrual],
    [isSickTimeAccrualForProject],
    [userId],
    [createdId],
    [Is_Allow_Pay_Below_Scale],
    [unionLocalId],
    [unionLocal],
    [textId],
    [eorEmployeeId],
    [isAuto],
    [isPensionAdjustment],
    [isHomeState],
    [payrollSourceId],
    [isPEDraft],
    [isCEDraft],
    [agentName],
    [agentAddress],
    [roundedGross],
    [source]
)
 SELECT          DISTINCT
                          COALESCE(Tch.timecard_header_id, -1) AS timecardHeaderId,
                          tch.timecard_header_adjusted_from_id AS timecardHeaderAdjustedFromId,
                          ISNULL(tch.is_flagged, 0) AS isFlagged,
                          ISNULL(tcha.is_negative_adjustment, 0) AS isNegativeAdjustment,
                          ISNULL(pb.is_allow_walking_meals, 0) AS isAllowWalkingMeals,
                          ISNULL(pb.is_suppress_reg_pay, 0) AS isSuppressRegPay,
                          COALESCE(pb.default_work_zone, '') AS defaultWorkZone,
                          COALESCE(pb.is_default_on_prod, 0) AS isDefaultOnProd,
                          ISNULL(pb.is_travel_at_ot_prem_rate, 0) AS isTravelAtOTPremRate,
                          ISNULL(pb.is_ignore_premium_ot, 0) AS isprojIgnorePremiumOT,
                          ISNULL(un.is_allow_ot_premium, 0) AS isAllowPremiumOT,
                          pb.work_start_date AS workStartDate,
                          pb.batch_status AS batchStatus,
                          pb.batch_type AS batchType,
                          COALESCE(pb.due_date, CAST(CONVERT(VARCHAR, GETDATE(), 10) AS DATE)) AS dueDate,
                          proj_emp.lastName,
                          proj_emp.firstName,
                          proj_emp.ssn,
                          emp_type.employee_type AS employeeTypeName,
                          CONCAT(COALESCE(emp_addr.addr_line_1, ''), ' ', COALESCE(emp_addr.addr_line_2, ''), ' ', COALESCE(emp_addr.city, ''), ' ', COALESCE(emp_addr.state, ''), ' ',
                          COALESCE(emp_addr.zip, '')
                          ) fullAddress,
                          IIF(tch_cont.is_apply_producers_week = 1,ISNULL(proj_emp.is_on_producer_week, 0),0) AS isOnProducerWeek,
                          proj.start_of_producers_week AS startOfProducersWeek,
                          ISNULL(proj_emp.is_overtime_exempt, 0) AS isOvertimeExempt,
                          ISNULL(proj_emp.is_restrict_to_8_per_day, 0) AS restrictTo8PerDay,
                          ISNULL(proj_emp.is_allow_pay_below_scale, 0) AS isAllowPayBelowScale,
                          COALESCE(hire_loc.hire_location_name, '') AS hireLocationName,
                          tch.batch_id AS batchId,
                          proj.project_id AS projectId,
                          tch.project_employee_id AS projectEmployeeId,
                          proj_emp.employee_id AS employeeId,
                          tch.occupation_id AS occupationId,
                          COALESCE(scale_rate.scale_rate, 0.000000) AS scaleRate,
                          scale_rate.rate_units AS scaleRateUnit,
                          ISNULL(CONVERT(VARCHAR, scale_rate.hourly_scale_rate), 0) AS hourlyScaleRate,
                          COALESCE(un_cont.union_contract_id, 0) AS contractUnionId,
                          proj_emp.schedule_id AS scheduleId,
                          occ.schedule_occupation_id AS contractUnionScheduleOccupationId,
                          occ.distant_pay_rate AS distantPayRate,
                          occ.distant_hourly_pay_rate AS distantHourlyPayRate,
                          occ.distant_guarantee_days AS distantGuaranteeDays,
                          occ.distant_guarantee_hours AS distantGuaranteeHours,
                          occ.distant_hourly_ot_rate AS distantHourlyOtRate,
                          proj_emp.update_count AS projectEmployeeUpdateCount,
                          occ.update_count AS occUpdateCount,
                          proj.proj_name AS projectName,
                          cont_type.contract_type AS contractType,
                          COALESCE(proj_cat.project_category, '') AS projectCategory,
                          COALESCE(proj_sr.project_special_rule, '') AS projectSpecialRule,
                          budget_type.budget_type AS budgetType,
                          proj.client_id AS clientId,
                          ISNULL(proj.is_option_to_waive_mp, 0) AS isOptionToWaiveMp,
                          ISNULL(cont.is_gold_time_supported, 0) AS isGoldTimeSuppoted,
                          ISNULL(cont.is_prev_wk_consec_days, 0) AS isPrevWkConsecDays,
                          ISNULL(cont.is_sunday_is_day_7, 0) AS isSundayIsDay7,
                          ISNULL(cont.is_calc_fringes, 0) AS isCalcFringes,
                          ISNULL(cont.is_hire_locations_not_required, 0) AS isRequiredHireLocation,
                          ISNULL(cont.is_same_bump_on_premium_day, 0) AS isSameBumpOnPremiumDay,
                          COALESCE(cont.is_force_prem_ot_based_10, 0) AS isForcePremOtBased10,
                          cont.ot_rounding_mins AS otRoundingMinutes,
                          COALESCE(cont.is_ndb_allowed, 0) AS isNdbAllowed,
                          ISNULL(cont.is_half_day_allowed, 0) AS isHalfDayAllowed,
                          ISNULL(proj.is_force_zero_scale, 0) AS isForceToZeroScale,
                          dept.department_name AS amDepartment,
                          ISNULL(Cl.is_calc_taxes, 0) AS isClientCalcTax,
                          COALESCE(Cl.is_unlock_comm_occ_pay_rates, 0) AS isUnlockCommOccPayRates,
                          Cl.time_card_sow AS timecardSOW,
                          ISNULL(Cl.is_use_costcode_mapping, 0) AS isUseCostcodeMapping,
                          Cl.ignore_premium_ot AS isIgnorePremiumOT,
                          Cl_type.client_type AS clientType,
                          COALESCE(sched.schedule_code, '') AS scheduleCode,
                          COALESCE(sched.weekly_cap, 0.00) AS weeklyCap,
                          COALESCE(sched.sum_to_total, '') AS sumToTotal,
                          COALESCE(sched.is_pay_prod_fee, 0) AS isPayProdFee,
                          COALESCE(sched.is_scale_ot_ind, 0) AS isScaleOT,
                          COALESCE(sched.is_hide_guarantee_hrs, 0) AS isHideGuaranteedHours,
                          COALESCE(sched.is_pay_at_scale_rate, 0) AS isPayAtScaleRate,
                          COALESCE(sched.is_venue_high_time, 0) AS isVenueHighTime,
                          COALESCE(sched.is_venue_rigging_time, 0) AS isVenueRiggingTime,
                          COALESCE(sched.is_venue_const_time, 0) AS isVenueConstructTime,
                          COALESCE(sched.is_venue_loading_time, 0) AS isVenueLoadingTime,
                          COALESCE(sched.is_venue_maint_costcode_time, 0) AS isVenueMaintCostcodeTime,
                          COALESCE(sched.venue_maint_costcode_value, 0) AS venueMaintCostcodeValue,
                          COALESCE(sched.is_venue_job_title_day_split, 0) AS isVenueJobTitleDaySplit,
                          COALESCE(sched.is_pay_2nd_meal, 0) AS isPay2ndMeal,
                          COALESCE(sched.is_pay_wkly_unworked_hrs_at_1x, 0) AS isPayWklyUnWorkedHrsAt1x,
                          COALESCE(sched.is_auto_apply_wrap_grace, 0) AS isAutoApplyWrapGrace,
                          COALESCE(sched.is_suppress_daily_guar_for_wkly, 0) AS isSuppressDailyGuarForWkly,
                          COALESCE(sched.is_display_mp_msg, 0) AS isDisplayMpMsg,
                          COALESCE(sched.is_suppress_mp_waived_msg, 0) AS isSuppressMpWaivedMsg,
                          COALESCE(sched.is_stay_on_day7_until_break, 0) AS isStayOnDay7UntilBreak,
                          COALESCE(sched.is_one_idle_breaks_wk, 0) AS isOneIdleBreaksWeek,
                          COALESCE(sched.is_hide_drive_time, 0) AS isHideDriveTime,
                          IIF(cont.is_hide_unpaid_travel = 1
                               OR sched.is_hide_unpaid_travel = 1, 1, 0) AS isHideUnpaidTravel,
                          COALESCE(sched_occ.is_calc_prod_fee, 0) AS isCalcProdFee,
                          CASE
                            WHEN (COALESCE(tch_tc_type.timecard_type, '') != 'HRC') THEN
                              COALESCE(sched_tc_type.timecard_type, '')
                            ELSE
                              COALESCE(tch_tc_type.timecard_type, sched_tc_type.timecard_type, '')
                          END AS timecardType,
                          Tch.timecard_type_id AS timecardTypeId,
                          COALESCE(tch_prev_tc_type.timecard_type, '') AS prevTimecardType,
                          Tch.prev_timecard_type_id AS prevTimecardTypeId,
                          CASE
                            WHEN COALESCE(sched_tc_type.timecard_type, tch_tc_type.timecard_type, '') = '1DSAG' THEN
                              COALESCE(pb_loc.loc_name, '')
                            ELSE
                              COALESCE(tch_loc.loc_name, pb_loc.loc_name, '')
                          END AS workLocation,
                          CASE
                            WHEN COALESCE(sched_tc_type.timecard_type, tch_tc_type.timecard_type, '') = '1DSAG' THEN
                              COALESCE(pb_loc.loc_state, '')
                            ELSE
                              COALESCE(tch_loc.loc_state, pb_loc.loc_state, '')
                          END AS workstate,
                          CASE
                            WHEN COALESCE(sched_tc_type.timecard_type, tch_tc_type.timecard_type, '') = '1DSAG' THEN
                              COALESCE(pb_loc.country, '')
                            ELSE
                              COALESCE(tch_loc.country, pb_loc.country, '')
                          END AS workCountry,
                          COALESCE(Tch_tk.tk1_val, occ.tk1_default) AS tk1Value,
                          COALESCE(Tch_tk.tk2_val, occ.tk2_default) AS tk2Value,
                          COALESCE(Tch_tk.tk3_val, occ.tk3_default) AS tk3Value,
                          COALESCE(Tch_tk.tk4_val, occ.tk4_default) AS tk4Value,
                          COALESCE(Tch_tk.tk5_val, occ.tk5_default) AS tk5Value,
                          COALESCE(Tch_tk.tk6_val, occ.tk6_default) AS tk6Value,
                          COALESCE(Tch_tk.tk7_val, occ.tk7_default) AS tk7Value,
                          COALESCE(Tch_tk.tk8_val, occ.tk8_default) AS tk8Value,
                          COALESCE(Tch_tk.tk9_val, occ.tk9_default) AS tk9Value,
                          COALESCE(Tch_tk.tk10_val, occ.tk10_default) AS tk10Value,
                          COALESCE(Tch.client_prod_job_num_id, COALESCE(pb.client_prod_job_num_id, '')) AS clientProductionJobNumberId,
                          COALESCE(Tch.start_of_week, pb.work_start_date) AS startOfWeek,
                          COALESCE(Tch.contract_id, proj_emp.contract_id) AS contractId,
                          COALESCE(tch_cont.[contract_name], cont.[contract_name]) AS contractName,
                          sched_occ.occ_code AS occupationCode,
                          sched_occ.[description] AS Jobtitle,
						  CASE
                            WHEN COALESCE(sched_tc_type.timecard_type, tch_tc_type.timecard_type, '') = '1DSAG' THEN
                              COALESCE(pb_loc.location_id, Tch.location_id, -1)
                            ELSE
                              COALESCE(Tch.location_id, COALESCE(pb_loc.location_id, -1))
                          END AS locationId,
                          --COALESCE(Tch.location_id, COALESCE(pb_loc.location_id, -1)) AS locationId,
						   CASE
                            WHEN COALESCE(sched_tc_type.timecard_type, tch_tc_type.timecard_type, '') = '1DSAG' THEN
                              COALESCE(pb_loc.Loc_Code, tch_loc.Loc_Code, '')
                            ELSE
                              COALESCE(tch_loc.Loc_Code, pb_loc.Loc_Code, '')
                          END AS locationCode,
                          CASE
                            WHEN COALESCE(sched_tc_type.timecard_type, tch_tc_type.timecard_type, '') = '1DSAG' THEN
                              COALESCE(pb.project_location_id, Tch.project_location_id, -1)
                            ELSE
                              COALESCE(Tch.project_location_id, pb.project_location_id, -1)
                          END AS projectLocationId,
						  --COALESCE(Tch.project_location_id, pb.project_location_id, -1) AS projectLocationId,
                          COALESCE(Tch.rate_units, occ.rate_units) AS rateUnit,
                          COALESCE(Tch.pay_rate, occ.pay_rate) AS payRate,
                          COALESCE(Tch.hourly_pay_rate, occ.hourly_pay_rate) AS hourlyPayRate,
                          CASE
                            WHEN pb.is_ignore_premium_ot = 1 THEN
                              0
                            WHEN Cl.ignore_premium_ot = 1 THEN
                              0
                            WHEN Tch.is_pay_premium_ot IS NOT NULL THEN
                              Tch.is_pay_premium_ot
                            WHEN cl_type.client_type = 'COMMERCIAL' THEN
                              1
                            ELSE
                              0
                          END AS isPayPremiumOt,
                          CASE
                            WHEN Cl_type.client_type = 'COMMERCIAL'
                                 AND occ.ot_premium_based_on > 0 THEN
                              occ.ot_premium_based_on
                            WHEN Cl_type.client_type = 'COMMERCIAL'
                                 AND occ.guarantee_hours > 0
                                 AND COALESCE(Tch.rate_units, occ.rate_units) != 'W' THEN
                              occ.guarantee_hours
                            ELSE
                              COALESCE(Tch.ot_premium_based_on, occ.ot_premium_based_on)
                          END AS payPremiumOTBasedOn,
                          COALESCE(Tch.hourly_ot_rate, COALESCE(occ.hourly_ot_rate, 0.00)) AS hourlyOTRate,
                          COALESCE(Tch.min_call_hrs, CASE
                                                       WHEN occ.min_call_hrs > 0 THEN
                                                         occ.min_call_hrs
                                                       ELSE
                                                         COALESCE(sched.min_call_hrs, 0)
                                                     END) AS minCallHours,
                          COALESCE(Tch.guarantee_hours, occ.guarantee_hours) AS guaranteeHours,
                          COALESCE(Tch.guarantee_days, occ.guarantee_days) AS guaranteeDays,
                          COALESCE(Tch.is_allow_partial_work_week, 0) AS isAllowPartialWorkWeek,
                          CASE
                            WHEN pb.batch_type != 'Extras'
                                 AND Cl_type.client_type = 'COMMERCIAL' THEN
                              Tch.hire_location_id
                            ELSE
                              COALESCE(Tch.hire_location_id, proj_emp.hire_location_id)
                          END AS hireLocationId,
                          proj_emp.wcomp_type_code AS wCompcode,
                          COALESCE(un.is_non_union, 0) AS isNonUnion,
                          COALESCE(un.union_id, '') AS unionid,
                          COALESCE(Tch.is_new_commercial, 0) AS isNewCommercial,
                          ISNULL(Tch.is_calc_error, 0) AS isCalcError,
                          COALESCE(Tch.prior_period_work_days, 0) AS dayOverride,
                          COALESCE(Tch.is_override_consec_days, 0) AS isOverrideConsecutiveDay,
                          COALESCE(Tch.is_payout_holiday, 0) AS isPayoutHoliday,
                          COALESCE(Tch.is_payout_vacation, 0) AS isPayoutVacation,
                          COALESCE(Tch.is_payout_ot_only, 0) AS isPayoutOtOnly,
                          COALESCE(Tch.is_payout_st_only, 0) AS isPayoutStOnly,
                          COALESCE(Tch.total_gross, 0.00) AS totalGross,
                          COALESCE(Tch.estimated_gross, 0.00) AS estimatedGross,
                          COALESCE(Tch.total_expenses, 0.00) AS totalExpenses,
                          COALESCE(Tch.total_otherpay, 0.00) AS totalOtherPay,
                          COALESCE(Tch.pay_freq, '') AS taxFrequency,
                          COALESCE(Tch.voucher_number, '') AS voucherNumber,
                          COALESCE(Tch.is_deductions_calced, 0) AS isDeductionCalculated,
                          COALESCE(occ.prod_fee, 0.00) AS prodFee,
                          COALESCE(occ.prod_fee_cap, 0.00) AS prodFeeCap,
                          COALESCE(occ.distant_prod_fee, 0.00) AS distantProdFee,
                          COALESCE(occ.distant_prod_fee_cap, 0.00) AS distantProdFeeCap,
                          COALESCE(occ.prod_fee_units, '') AS prodFeeUnits,
                          COALESCE(Tch.is_deleted, 0) AS deleted,
                          COALESCE(Tch.update_count, 0) AS updateCount,
                          COALESCE(Tch.updated_on, 0) AS updateDatetime,
                          COALESCE(Tch.updated_by, 0) AS updateUser,
                          COALESCE(Tch.created_by, 0) AS createdBy,
                          COALESCE(Tch.created_on, '') AS createdOn,
                          COALESCE(tch_txt.comment, '') AS notes,
                          COALESCE(tch_txt.update_count, -1) AS textUpdateCount,
                          CASE
                            WHEN Cpjn.client_prod_job_num_id IS NULL THEN
                              0
                            ELSE
                              1
                          END AS isCpjnAvailable,
                          eor_lo_corp.corp_name AS corporationName,
                          tch.is_cfwt_exempt AS isCfwtExempt,
                          pb.is_cfwt_exempt AS isCfwtExemptForBatch,
                          tch.is_sick_time_accrual AS isSickTimeAccrual,
                          proj.is_sick_time_accrual AS isSickTimeAccrualForProject,
                          sysUsr.[user_id] AS userId,
                          cUsr.[user_id] AS createdId,
                          ISNULL(proj_emp.is_allow_pay_below_scale, proj.is_allow_pay_below_scale) AS Is_Allow_Pay_Below_Scale,
                          un.union_local_id AS unionLocalId,
                          un.description AS unionLocal,
                          tch_txt.text_id AS textId,
                          proj_emp.eorEmployeeId,
                          COALESCE(Tch.is_auto, 0) AS isAuto,
                          COALESCE(tcha.is_pension_adjustment, 0) AS isPensionAdjustment,
                          IIF(COALESCE(tch_loc.loc_name, '') = 'HOME STATE', 1, 0) AS isHomeState,
						  ISNULL(pb.Payroll_Soruce_Id,0) as payrollSourceId,
						 proj_emp.isPEDraft,
						  proj_emp.isCEDraft,
						   COALESCE(ag.Agent_Name,empag.Agent_Name,'') AS agentName,
					 IIF(ag.Agent_Id IS NOT NULL, CONCAT(
								COALESCE(ag.Addr_Line_1, ''),
								' ',
								COALESCE(ag.Addr_Line_2, ''),
								' ',
								COALESCE(ag.City, ''),
								' ',
								COALESCE(ag.[State], ''),
								' ',
								COALESCE(ag.Zip, '')
							),CONCAT(
								COALESCE(empag.Addr_Line_1, ''),
								' ',
								COALESCE(empag.Addr_Line_2, ''),
								' ',
								COALESCE(empag.City, ''),
								' ',
								COALESCE(empag.[State], ''),
								' ',
								COALESCE(empag.Zip, '')
							)) AS agentAddress,
							tch.Rounded_Gross AS roundedGross,
							tch.Source AS source
          FROM            Capspay.Tc_Timecard_Header tch
          INNER JOIN      Capspay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                                 AND pb.is_deleted = 0
			INNER JOIN #tmp_tch ON #tmp_tch.Batch_Id = pb.Batch_Id
		   LEFT JOIN #tmp_Work_Start_Date #tmp_wsd ON #tmp_wsd.Timecard_Header_Id = tch.Timecard_Header_Id
          LEFT JOIN     #employeeinfo proj_emp ON tch.project_employee_id = proj_emp.project_employee_id
          LEFT OUTER JOIN Capspay.Em_Occupation occ ON tch.occupation_id = occ.occupation_id
                                                       AND occ.is_deleted = 0
          LEFT OUTER JOIN Capspay.Hg_Schedule_Occupation sched_occ ON occ.schedule_occupation_id = sched_occ.schedule_occupation_id
                                                                      AND sched_occ.is_deleted = 0
          LEFT OUTER JOIN Capspay.Hg_Scale_Rate scale_rate ON sched_occ.schedule_occupation_id = scale_rate.schedule_occupation_id
                                                              AND scale_rate.is_deleted = 0
          LEFT JOIN      Capspay.Hg_Contract cont ON cont.contract_id = proj_emp.contract_id AND cont.Is_Deleted = 0
          LEFT OUTER JOIN Capspay.Su_Hire_Location hire_loc ON proj_emp.hire_location_id = hire_loc.hire_location_id AND hire_loc.Is_Deleted = 0
          LEFT OUTER JOIN Capspay.Su_Location pb_loc ON pb.location_id = pb_loc.location_id
                                                        AND pb_loc.is_deleted = 0
          INNER JOIN      Capspay.Cl_Project proj ON pb.project_id = proj.project_id
                                                     AND proj.is_deleted = 0
          INNER JOIN      Capspay.Cl_Client Cl ON proj.client_id = Cl.client_id
                                                  AND Cl.is_deleted = 0
          LEFT OUTER JOIN Capspay.Su_Tracking_Key_Set Tks ON proj.tracking_key_set_id = Tks.tracking_key_set_id
                                                             AND Tks.is_deleted = 0
          LEFT OUTER JOIN Capspay.Hg_Schedule sched ON sched_occ.schedule_id = sched.schedule_id
                                                       AND COALESCE(sched.is_deleted, 0) = 0
          LEFT OUTER JOIN Capspay.Hg_Union_Contract un_cont ON un_cont.union_contract_id = sched.union_contract_id
                                                               AND COALESCE(un_cont.is_deleted, 0) = 0
          LEFT OUTER JOIN Capspay.Ax_Union_Local un ON un.union_local_id = ISNULL(un_cont.union_local_id,tch.union_local_id)
                                                       AND COALESCE(un.is_deleted, 0) = 0
          LEFT OUTER JOIN Capspay.Su_Location tch_loc ON tch_loc.location_id = Tch.location_id
                                                         AND COALESCE(tch_loc.is_deleted, 0) = 0
          LEFT OUTER JOIN (SELECT txt.parent_key,
                                  MAX(txt.comment) AS comment,
                                  MAX(txt.update_count) AS update_count,
                                  MAX(txt.text_id) AS Text_Id
                           FROM   Capspay.Tc_Timecard_Header tch
                           JOIN   Capspay.Su_Text txt ON txt.parent_key = tch.timecard_header_id
                                                         AND COALESCE(txt.is_deleted, 0) = 0
                           WHERE  tch.is_deleted = 0
                                  AND txt.parent_table = 'TCH'
                                  AND (@P_Tch_Id = 0
                                        OR tch.timecard_header_id = @P_Tch_Id)
                                  AND (@P_Batch_Id = 0
                                        OR tch.batch_id = @P_Batch_Id)
                           GROUP  BY
                            txt.parent_key) tch_txt ON tch_txt.parent_key = Tch.timecard_header_id
          LEFT OUTER JOIN Capspay.Cl_Client_Prod_Job_Num Cpjn ON proj.client_id = Cpjn.client_id
                                                                 AND Cpjn.is_deleted = 0
          LEFT OUTER JOIN Capspay.Eo_Eor_Loan_Out_Corp eor_lo_corp ON proj_emp.eor_loan_out_corp_id = eor_lo_corp.eor_loan_out_corp_id
                                                                      AND eor_lo_corp.is_deleted = 0
          LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON tch.timecard_header_id = tcha.timecard_header_id
                                                                        AND tcha.is_deleted = 0
          LEFT OUTER JOIN Capspay.Hg_Contract_Type cont_type ON proj.contract_type_id = cont_type.contract_type_id
                                                                AND cont_type.is_deleted = 0
          LEFT OUTER JOIN Capspay.Cl_Project_Category proj_cat ON  proj_cat.project_category_id = ISNULL(proj.project_category_id, cl.Project_Category_Id)
                                                                  AND proj_cat.is_deleted = 0
          LEFT OUTER JOIN Capspay.Cl_Project_Special_Rule proj_sr ON pb.project_special_rule_id = proj_sr.project_special_rule_id
                                                                     AND proj_sr.is_deleted = 0
          LEFT OUTER JOIN Capspay.Cl_Budget_Type budget_type ON proj.budget_type_id = budget_type.budget_type_id
                                                                AND budget_type.is_deleted = 0
          LEFT OUTER JOIN Capspay.Cl_Department dept ON proj.department_id = dept.department_id
                                                        AND dept.is_deleted = 0
          LEFT OUTER JOIN Capspay.Cl_Client_Type cl_type ON Cl.client_type_id = cl_type.client_type_id
                                                            AND cl_type.is_deleted = 0
          LEFT OUTER JOIN Capspay.Tc_Timecard_Type tch_tc_type ON tch.timecard_type_id = tch_tc_type.timecard_type_id
                                                                  AND tch_tc_type.is_deleted = 0
          LEFT OUTER JOIN Capspay.Tc_Timecard_Type sched_tc_type ON sched.timecard_type_id = sched_tc_type.timecard_type_id
                                                                    AND sched_tc_type.is_deleted = 0
          LEFT OUTER JOIN Capspay.Tc_Timecard_Type tch_prev_tc_type ON tch.prev_timecard_type_id = tch_prev_tc_type.timecard_type_id
                                                                       AND tch_prev_tc_type.is_deleted = 0
          LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Tk tch_tk ON tch.timecard_header_id = tch_tk.timecard_header_id
                                                                  AND tch_tk.is_deleted = 0
          LEFT OUTER JOIN Capspay.Hg_Contract tch_cont ON tch.contract_id = tch_cont.contract_id
                                                          AND tch_cont.is_deleted = 0
          LEFT OUTER JOIN Capspay.Aa_Employee_Type emp_type ON proj_emp.employee_type_id = emp_type.employee_type_id
                                                               AND emp_type.is_deleted = 0
          LEFT OUTER JOIN Capspay.Eo_Eor_Employee_Address emp_addr WITH ( NOLOCK ) ON emp_addr.eor_employee_id = proj_emp.eoremployeeid
                                                                                      AND emp_addr.addr_type = 'P'
                                                                                      AND emp_addr.is_latest = 1
                                                                                      AND emp_addr.is_deleted = 0
          LEFT OUTER JOIN Capspay.Sys_Security_User sysUsr ON tch.updated_by = sysUsr.security_user_id
          LEFT OUTER JOIN CapsPay.Sys_Security_User cUsr ON cUsr.security_user_id = tch.created_by
          LEFT JOIN CapsPay.Ax_Agent ag ON ag.Agent_Id = proj_emp.projAgentId
		   AND ag.Is_Deleted=0 AND ag.Is_Active=1 
		   AND ISNULL(proj_emp.projIsPayToAgent,0)=1 
		   LEFT JOIN CapsPay.Ax_Agent empag ON empag.Agent_Id = proj_emp.Agent_Id
		   AND empag.Is_Deleted=0 AND empag.Is_Active=1 
		    AND ISNULL(proj_emp.Is_Pay_To_Agent,0)=1 
          WHERE           tch.is_deleted = 0
                          AND (@P_Batch_Id = 0
                                OR tch.batch_id = @P_Batch_Id)
                          AND (@P_Tch_Id = 0
                                OR tch.timecard_header_id = @P_Tch_Id)
						  AND tch.Tc_Automation_Tracking_Id is not null
                          AND ((sched_occ.schedule_occupation_id IS NULL)
                                OR (scale_rate.scale_rate_id = (SELECT          TOP(1) iscale_Rate.scale_rate_id
                                                                FROM            Capspay.Hg_Scale_Rate iscale_Rate
                                                                LEFT OUTER JOIN Capspay.Hg_Contract_Type cont_type ON cont_type.contract_type_id = iscale_Rate.contract_type_id AND cont_type.Is_Deleted = 0
                                                                WHERE           iscale_rate.schedule_occupation_id = scale_rate.schedule_occupation_id
                                                                                AND iscale_rate.is_deleted = 0
                                                                                AND (iscale_rate.contract_type_id = proj.contract_type_id
                                                                                      OR COALESCE(iscale_rate.contract_type_id, '') = '')
                                                                                AND COALESCE(#tmp_wsd.Work_Start_Date,Tch.start_of_week, pb.work_start_date) >= iscale_rate.effective_date
                                                                ORDER           BY
                                                                 COALESCE(cont_type.contract_type, '') DESC,
                                                                 iscale_rate.effective_date DESC)))
																 END
      END TRY

      BEGIN CATCH
          THROW;
      END CATCH
  END 
