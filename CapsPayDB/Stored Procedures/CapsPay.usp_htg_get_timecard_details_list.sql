SET ANSI_NULLS ON

GO

SET QUOTED_IDENTIFIER ON

GO

CREATE PROCEDURE [CapsPay].[usp_htg_get_timecard_details_list] @P_Tch_Id   BIGINT,
                                                               @P_Batch_Id BIGINT
AS
  BEGIN
      SET NOCOUNT ON;
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
	
	SET @P_Tch_Id=ISNULL(@P_Tch_Id,0);
	  SET @P_Batch_Id = ISNULL(@P_Batch_Id,0);

      BEGIN TRY
          IF @P_Tch_Id = 0
             AND @P_Batch_Id = 0
      BEGIN
	  RETURN;
	END;

DROP TABLE IF EXISTS #timecards
CREATE TABLE #timecards
(Timecard_Header_Id BIGINT,
 Batch_Id BIGINT)

 IF(ISNULL(@P_Batch_Id,0)=0)
 BEGIN
 INSERT INTO #timecards
     (
         Timecard_Header_Id,
         Batch_Id
     )
SELECT Timecard_Header_Id,Batch_Id
FROM CapsPay.Tc_Timecard_Header
WHERE Timecard_Header_Id=@P_Tch_Id
AND Is_Deleted=0
END
ELSE
BEGIN
 INSERT INTO #timecards
     (
         Timecard_Header_Id,
         Batch_Id
     )
SELECT Timecard_Header_Id,Batch_Id
FROM CapsPay.Tc_Timecard_Header
WHERE Batch_Id=@P_Batch_Id
AND Is_Deleted=0
END
CREATE INDEX IX_Timecards ON #timecards(Timecard_Header_Id) INCLUDE(Batch_Id);

DROP TABLE IF EXISTS #timecard_details
CREATE TABLE #timecard_details
(
timecardHeaderId bigint,
timecardHeaderAdjustedFromId BIGINT,
isFlagged BIT,
isAllowWalkingMeals BIT,
isSuppressRegPay BIT,
defaultWorkZone VARCHAR(20),
isDefaultOnProd BIT,
isTravelAtOTPremRate BIT,
isIgnorePremiumOT BIT,
workStartDate DATE,
batchStatus VARCHAR(15),
batchType VARCHAR(15),
dueDate DATE,
batchId BIGINT,
projectEmployeeId BIGINT,
occupationId BIGINT,
timecardTypeId INT,
prevTimecardTypeId INT,
clientProductionJobNumberId INT,
startOfWeek DATE,
contract_id INT,
Location_Id INT,
Project_Location_Id BIGINT,
rate_units VARCHAR(3),
pay_rate DECIMAL(16,6),
hourly_pay_rate DECIMAL(16,6),
is_ignore_premium_ot BIT,
Is_Pay_Premium_Ot BIT,
Ot_Premium_Based_On DECIMAL(6,4),
hourly_ot_rate DECIMAL(16,6),
Min_Call_Hrs DECIMAL(5,2),
Guarantee_Hours DECIMAL(5,2),
Guarantee_Days SMALLINT,
Is_Allow_Partial_Work_Week BIT,
Hire_Location_Id INT,
isNewCommercial BIT,
isCalcError BIT,
dayOverride INT,
isOverrideConsecutiveDay BIT,
isPayoutHoliday BIT,
isPayoutVacation BIT,
isPayoutOtOnly BIT,
isPayoutStOnly BIT,
totalGross DECIMAL(20,2),
estimatedGross DECIMAL(20,2),
totalExpenses DECIMAL(20,2),
totalOtherPay DECIMAL(20,2),
taxFrequency VARCHAR(10),
voucherNumber VARCHAR(15),
isDeductionCalculated BIT,
deleted int,
updateCount int,
updateDatetime DATETIME,
updateUser INT,
createdBy INT,
createdOn DATETIME,
isCfwtExempt BIT,
isCfwtExemptForBatch BIT,
isSickTimeAccrual BIT,
eorEmployeeId INT,
isAuto BIT,
--isPensionAdjustment BIT,
payrollSourceId INT,
roundedGross DECIMAL(2,2),
source VARCHAR(200),
isPaySheetPerTimecard BIT,
Tc_Automation_Tracking_Id VARCHAR(100),
Batch_Project_Location_Id BIGINT,
Batch_Location_Id INT,
Batch_Project_Id INT,
Project_Special_Rule_Id INT,
client_type VARCHAR(500),
Contract_Type_Id INT)

INSERT INTO #timecard_details
    (
        timecardHeaderId,
        timecardHeaderAdjustedFromId,
        isFlagged,
        isAllowWalkingMeals,
        isSuppressRegPay,
        defaultWorkZone,
        isDefaultOnProd,
        isTravelAtOTPremRate,
        isIgnorePremiumOT,
        workStartDate,
        batchStatus,
        batchType,
        dueDate,
        batchId,
        projectEmployeeId,
        occupationId,
        timecardTypeId,
        prevTimecardTypeId,
        clientProductionJobNumberId,
        startOfWeek,
        contract_id,
        Location_Id,
        Project_Location_Id,
        rate_units,
        pay_rate,
        hourly_pay_rate,
        is_ignore_premium_ot,
        Is_Pay_Premium_Ot,
        Ot_Premium_Based_On,
        hourly_ot_rate,
        Min_Call_Hrs,
        Guarantee_Hours,
        Guarantee_Days,
        Is_Allow_Partial_Work_Week,
        Hire_Location_Id,
        isNewCommercial,
        isCalcError,
        dayOverride,
        isOverrideConsecutiveDay,
        isPayoutHoliday,
        isPayoutVacation,
        isPayoutOtOnly,
        isPayoutStOnly,
        totalGross,
        estimatedGross,
        totalExpenses,
        totalOtherPay,
        taxFrequency,
        voucherNumber,
        isDeductionCalculated,
        deleted,
        updateCount,
        updateDatetime,
        updateUser,
        createdBy,
        createdOn,
        isCfwtExempt,
        isCfwtExemptForBatch,
        isSickTimeAccrual,
        eorEmployeeId,
        isAuto,
        --isPensionAdjustment,
        payrollSourceId,
        roundedGross,
        source,
        isPaySheetPerTimecard,
		Tc_Automation_Tracking_Id,
		Batch_Project_Location_Id,
		Batch_Location_Id,
		Batch_Project_Id,
		Project_Special_Rule_Id,
		client_type,
		Contract_Type_Id
    )
SELECT          DISTINCT
ISNULL(Tch.timecard_header_id, -1) AS timecardHeaderId,
tch.timecard_header_adjusted_from_id AS timecardHeaderAdjustedFromId,
ISNULL(tch.is_flagged, 0) AS isFlagged,
ISNULL(pb.is_allow_walking_meals, 0) AS isAllowWalkingMeals,
ISNULL(pb.is_suppress_reg_pay, 0) AS isSuppressRegPay,
COALESCE(pb.default_work_zone, '') AS defaultWorkZone,
COALESCE(pb.is_default_on_prod, 0) AS isDefaultOnProd,
ISNULL(pb.is_travel_at_ot_prem_rate, 0) AS isTravelAtOTPremRate,
ISNULL(pb.is_ignore_premium_ot, 0) AS isIgnorePremiumOT,
pb.work_start_date AS workStartDate,
pb.batch_status AS batchStatus,
pb.batch_type AS batchType,
COALESCE(pb.due_date, CAST(CONVERT(VARCHAR, GETDATE(), 10) AS DATE)) AS dueDate,
tch.batch_id AS batchId,
tch.project_employee_id AS projectEmployeeId,
tch.occupation_id AS occupationId,
Tch.timecard_type_id AS timecardTypeId,
Tch.prev_timecard_type_id AS prevTimecardTypeId,
COALESCE(Tch.client_prod_job_num_id, COALESCE(pb.client_prod_job_num_id, '')) AS clientProductionJobNumberId,
COALESCE(Tch.start_of_week, pb.work_start_date) AS startOfWeek,
Tch.contract_id,
tch.Location_Id,
tch.Project_Location_Id,
Tch.rate_units,
Tch.pay_rate,
Tch.hourly_pay_rate,
pb.is_ignore_premium_ot,
tch.Is_Pay_Premium_Ot,
tch.Ot_Premium_Based_On,
tch.hourly_ot_rate,
tch.Min_Call_Hrs,
tch.Guarantee_Hours,
tch.Guarantee_Days,
tch.Is_Allow_Partial_Work_Week,
tch.Hire_Location_Id,
ISNULL(Tch.is_new_commercial, 0) AS isNewCommercial,
ISNULL(Tch.is_calc_error, 0) AS isCalcError,
ISNULL(Tch.prior_period_work_days, 0) AS dayOverride,
ISNULL(Tch.is_override_consec_days, 0) AS isOverrideConsecutiveDay,
ISNULL(Tch.is_payout_holiday, 0) AS isPayoutHoliday,
ISNULL(Tch.is_payout_vacation, 0) AS isPayoutVacation,
ISNULL(Tch.is_payout_ot_only, 0) AS isPayoutOtOnly,
ISNULL(Tch.is_payout_st_only, 0) AS isPayoutStOnly,
ISNULL(Tch.total_gross, 0.00) AS totalGross,
ISNULL(Tch.estimated_gross, 0.00) AS estimatedGross,
ISNULL(Tch.total_expenses, 0.00) AS totalExpenses,
ISNULL(Tch.total_otherpay, 0.00) AS totalOtherPay,
ISNULL(Tch.pay_freq, '') AS taxFrequency,
ISNULL(Tch.voucher_number, '') AS voucherNumber,
ISNULL(Tch.is_deductions_calced, 0) AS isDeductionCalculated,
ISNULL(Tch.is_deleted, 0) AS deleted,
ISNULL(Tch.update_count, 0) AS updateCount,
ISNULL(Tch.updated_on, 0) AS updateDatetime,
ISNULL(Tch.updated_by, 0) AS updateUser,
ISNULL(Tch.created_by, 0) AS createdBy,
ISNULL(Tch.created_on, '') AS createdOn,
tch.is_cfwt_exempt AS isCfwtExempt,
pb.is_cfwt_exempt AS isCfwtExemptForBatch,
tch.is_sick_time_accrual AS isSickTimeAccrual,
tch.eor_employee_id AS eorEmployeeId,
ISNULL(Tch.is_auto, 0) AS isAuto,
--ISNULL(tcha.is_pension_adjustment, 0) AS isPensionAdjustment,
ISNULL(pb.Payroll_Soruce_Id,0) as payrollSourceId,
tch.Rounded_Gross AS roundedGross,
tch.Source AS source,
ISNULL(pb.Is_Pay_Sheet_Per_Timecard,0) AS isPaySheetPerTimecard,
tch.Tc_Automation_Tracking_Id,
pb.project_location_id,
pb.Location_Id,
pb.Project_Id,
pb.Project_Special_Rule_Id,
cltype.Client_Type,
proj.Contract_Type_Id
FROM #timecards t
JOIN CapsPay.Tc_Timecard_Header tch ON tch.Timecard_Header_Id = t.Timecard_Header_Id
JOIN CapsPay.Pa_Batch pb ON pb.Batch_Id = t.Batch_Id
JOIN CapsPay.Cl_Project proj ON proj.Project_Id = pb.Project_Id AND proj.Is_Deleted=0
JOIN CapsPay.Cl_Client cl ON cl.Client_Id = proj.Client_Id AND cl.Is_Deleted=0
JOIN CapsPay.Cl_Client_Type cltype ON cltype.Client_Type_Id = cl.Client_Type_Id AND cltype.Is_Deleted=0

CREATE INDEX IX_Timecards ON #timecard_details(timecardHeaderId) INCLUDE(batchId);

DROP TABLE IF EXISTS #tch_text;
                SELECT stxt.Parent_Key,
                       stxt.Text_Id,
                       stxt.Comment,
					   stxt.Updated_On,
					   stxt.Update_Count
					   INTO #tch_text
                FROM CapsPay.Su_Text stxt
                    JOIN
                    (
                        SELECT txt.Parent_Key,
                               MAX(txt.Text_Id) AS Text_Id
                        FROM #timecards tch
                            JOIN CapsPay.Su_Text txt
                                ON txt.Parent_Key = tch.Timecard_Header_Id
                                   AND COALESCE(txt.Is_Deleted, 0) = 0
                        WHERE  txt.parent_table = 'TCH'
                        GROUP BY
                            txt.Parent_Key
                    ) AS a
                        ON a.Text_Id = stxt.Text_Id

DROP TABLE IF EXISTS #occupation_details
SELECT t.timecardHeaderId,
occ.schedule_occupation_id AS contractUnionScheduleOccupationId,
                          occ.distant_pay_rate AS distantPayRate,
                          occ.distant_hourly_pay_rate AS distantHourlyPayRate,
                          occ.distant_guarantee_days AS distantGuaranteeDays,
                          occ.distant_guarantee_hours AS distantGuaranteeHours,
                          occ.distant_hourly_ot_rate AS distantHourlyOtRate,
                          occ.update_count AS occUpdateCount,
						  COALESCE(sched_occ.is_calc_prod_fee, 0) AS isCalcProdFee,
                          occ.tk1_default AS tk1Value,
                          occ.tk2_default AS tk2Value,
                          occ.tk3_default AS tk3Value,
                          occ.tk4_default AS tk4Value,
                          occ.tk5_default AS tk5Value,
                          occ.tk6_default AS tk6Value,
                          occ.tk7_default AS tk7Value,
                          occ.tk8_default AS tk8Value,
                          occ.tk9_default AS tk9Value,
                          occ.tk10_default AS tk10Value,
                          sched_occ.occ_code AS occupationCode,
                          sched_occ.[description] AS Jobtitle,
                          COALESCE(t.rate_units, occ.rate_units) AS rateUnit,
                          COALESCE(t.pay_rate, occ.pay_rate) AS payRate,
                          COALESCE(t.hourly_pay_rate, occ.hourly_pay_rate) AS hourlyPayRate,
                          CASE
                            WHEN t.client_type = 'COMMERCIAL'
                                 AND occ.ot_premium_based_on > 0 THEN
                              occ.ot_premium_based_on
                            WHEN t.client_type = 'COMMERCIAL'
                                 AND occ.guarantee_hours > 0
                                 AND COALESCE(t.rate_units, occ.rate_units) != 'W' THEN
                              occ.guarantee_hours
                            ELSE
                              COALESCE(t.Ot_Premium_Based_On, occ.ot_premium_based_on)
                          END AS payPremiumOTBasedOn,
                          COALESCE(t.hourly_ot_rate, COALESCE(occ.hourly_ot_rate, 0.00)) AS hourlyOTRate,
                          COALESCE(t.Min_Call_Hrs, CASE
                                                       WHEN occ.min_call_hrs > 0 THEN
                                                         occ.min_call_hrs
                                                       ELSE
                                                         COALESCE(sched.min_call_hrs, 0)
                                                     END) AS minCallHours,
                          COALESCE(t.Guarantee_Hours, occ.guarantee_hours) AS guaranteeHours,
                          COALESCE(t.Guarantee_Days, occ.guarantee_days) AS guaranteeDays,
                          COALESCE(occ.prod_fee, 0.00) AS prodFee,
                          COALESCE(occ.prod_fee_cap, 0.00) AS prodFeeCap,
                          COALESCE(occ.distant_prod_fee, 0.00) AS distantProdFee,
                          COALESCE(occ.distant_prod_fee_cap, 0.00) AS distantProdFeeCap,
                          COALESCE(occ.prod_fee_units, '') AS prodFeeUnits,
						  t.startOfWeek,
						  t.Contract_Type_Id,
						  occ.Occupation_Id,
						  sched.Union_Contract_Id,
						  sched.Timecard_Type_Id,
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
                          sched.is_hide_unpaid_travel AS isHideUnpaidTravel,
						  sched.Schedule_Id
INTO #occupation_details
FROM #timecard_details t
INNER JOIN Capspay.Em_Occupation occ ON t.occupationId = occ.occupation_id
                                            AND occ.is_deleted = 0
INNER JOIN Capspay.Hg_Schedule_Occupation sched_occ ON occ.schedule_occupation_id = sched_occ.schedule_occupation_id
                                                            AND sched_occ.is_deleted = 0
LEFT OUTER JOIN Capspay.Hg_Schedule sched ON sched_occ.schedule_id = sched.schedule_id
                                            AND COALESCE(sched.is_deleted, 0) = 0
LEFT OUTER JOIN Capspay.Hg_Scale_Rate scale_rate ON sched_occ.schedule_occupation_id = scale_rate.schedule_occupation_id
                                                    AND scale_rate.is_deleted = 0
DROP TABLE IF EXISTS #scale_rate;
SELECT occ.timecardHeaderId,scale_rate.Schedule_Occupation_Id,ISNULL(scale_rate.scale_rate, 0.000000) AS scaleRate,
scale_rate.rate_units AS scaleRateUnit,
ISNULL(CONVERT(VARCHAR, scale_rate.hourly_scale_rate), 0) AS hourlyScaleRate
INTO #scale_rate
FROM #occupation_details occ
JOIN Capspay.Hg_Scale_Rate scale_rate ON occ.contractUnionScheduleOccupationId = scale_rate.schedule_occupation_id
                                                    AND scale_rate.is_deleted = 0
WHERE            (scale_rate.scale_rate_id = (SELECT          TOP(1) iscale_Rate.scale_rate_id
                                                    FROM            Capspay.Hg_Scale_Rate iscale_Rate
                                                    LEFT OUTER JOIN Capspay.Hg_Contract_Type cont_type ON cont_type.contract_type_id = iscale_Rate.contract_type_id
                                                    WHERE           iscale_rate.schedule_occupation_id = scale_rate.schedule_occupation_id
                                                                    AND iscale_rate.is_deleted = 0
                                                                    AND (iscale_rate.contract_type_id = occ.Contract_Type_Id
                                                                            OR COALESCE(iscale_rate.contract_type_id, '') = '')
                                                                    AND occ.startOfWeek >= iscale_rate.effective_date
                                                    ORDER           BY
                                                        COALESCE(cont_type.contract_type, '') DESC,
                                                        iscale_rate.effective_date DESC))
          -----Results
          SELECT          DISTINCT
                          t.timecardHeaderId,
                          t.timecardHeaderAdjustedFromId,
                          t.isFlagged,
                          ISNULL(tcha.is_negative_adjustment, 0) AS isNegativeAdjustment,
                          t.isAllowWalkingMeals,
                          t.isSuppressRegPay,
                          t.defaultWorkZone,
                          t.isDefaultOnProd,
                          t.isTravelAtOTPremRate,
                          t.isIgnorePremiumOT,
                          ISNULL(un.is_allow_ot_premium, 0) AS isAllowPremiumOT,
                          t.workStartDate,
                          t.batchStatus,
                          t.batchType,
                          t.dueDate,
                          cl_emp.last_name AS lastName,
                          cl_emp.first_name AS firstName,
                          cl_emp.ssn AS ssn,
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
                          t.batchId,
                          proj_emp.project_id AS projectId,
                          t.projectEmployeeId,
                          proj_emp.employee_id AS employeeId,
                          t.occupationId,
                          scale_rate.scaleRate,
                          scale_rate.scaleRateUnit,
                          scale_rate.hourlyScaleRate,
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
                          occ.scheduleCode,
                          occ.weeklyCap,
                          occ.sumToTotal,
                          occ.isPayProdFee,
                          occ.isScaleOT,
                          occ.isHideGuaranteedHours,
                          occ.isPayAtScaleRate,
                          occ.isVenueHighTime,
                          occ.isVenueRiggingTime,
                          occ.isVenueConstructTime,
                          occ.isVenueLoadingTime,
                          occ.isVenueMaintCostcodeTime,
                          occ.venueMaintCostcodeValue,
                          occ.isVenueJobTitleDaySplit,
                          occ.isPay2ndMeal,
                          occ.isPayWklyUnWorkedHrsAt1x,
                          occ.isAutoApplyWrapGrace,
                          occ.isSuppressDailyGuarForWkly,
                          occ.isDisplayMpMsg,
                          occ.isSuppressMpWaivedMsg,
                          occ.isStayOnDay7UntilBreak,
                          occ.isOneIdleBreaksWeek,
                          occ.isHideDriveTime,
                          IIF(cont.is_hide_unpaid_travel = 1
                               OR occ.isHideUnpaidTravel = 1, 1, 0) AS isHideUnpaidTravel,
                          occ.isCalcProdFee,
                          CASE
                            WHEN (COALESCE(tch_tc_type.timecard_type, '') != 'HRC') THEN
                              COALESCE(sched_tc_type.timecard_type, '')
                            ELSE
                              COALESCE(tch_tc_type.timecard_type, sched_tc_type.timecard_type, '')
                          END AS timecardType,
                          t.timecardTypeId,
                          COALESCE(tch_prev_tc_type.timecard_type, '') AS prevTimecardType,
                          t.prevTimecardTypeId,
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
                          COALESCE(Tch_tk.tk1_val, occ.tk1Value) AS tk1Value,
                          COALESCE(Tch_tk.tk2_val, occ.tk2Value) AS tk2Value,
                          COALESCE(Tch_tk.tk3_val, occ.tk3Value) AS tk3Value,
                          COALESCE(Tch_tk.tk4_val, occ.tk4Value) AS tk4Value,
                          COALESCE(Tch_tk.tk5_val, occ.tk5Value) AS tk5Value,
                          COALESCE(Tch_tk.tk6_val, occ.tk6Value) AS tk6Value,
                          COALESCE(Tch_tk.tk7_val, occ.tk7Value) AS tk7Value,
                          COALESCE(Tch_tk.tk8_val, occ.tk8Value) AS tk8Value,
                          COALESCE(Tch_tk.tk9_val, occ.tk9Value) AS tk9Value,
                          COALESCE(Tch_tk.tk10_val, occ.tk10Value) AS tk10Value,
                          t.clientProductionJobNumberId,
                          t.startOfWeek,
                          COALESCE(t.contract_id, proj_emp.contract_id) AS contractId,
                          COALESCE(tch_cont.[contract_name], cont.[contract_name]) AS contractName,
                          occ.occupationCode,
                          occ.Jobtitle,
						  CASE
                            WHEN COALESCE(sched_tc_type.timecard_type, tch_tc_type.timecard_type, '') = '1DSAG' THEN
                              COALESCE(pb_loc.location_id, t.Location_Id, -1)
                            ELSE
                              t.Location_Id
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
                              COALESCE(t.Batch_Project_Location_Id, t.Project_Location_Id, -1)
                            ELSE
                              COALESCE(t.Project_Location_Id, t.Batch_Project_Location_Id, -1)
                          END AS projectLocationId,
						  --COALESCE(Tch.project_location_id, pb.project_location_id, -1) AS projectLocationId,
                          occ.rateUnit,
                          occ.payRate,
                          occ.hourlyPayRate,
                          CASE
                            WHEN t.is_ignore_premium_ot = 1 THEN
                              0
                            WHEN Cl.ignore_premium_ot = 1 THEN
                              0
                            WHEN t.Is_Pay_Premium_Ot IS NOT NULL THEN
                              t.Is_Pay_Premium_Ot
                            WHEN cl_type.client_type = 'COMMERCIAL' THEN
                              1
                            ELSE
                              0
                          END AS isPayPremiumOt,
                          occ.payPremiumOTBasedOn,
                          occ.hourlyOTRate,
                          occ.minCallHours,
                          occ.guaranteeHours,
                          occ.guaranteeDays,
                          ISNULL(t.Is_Allow_Partial_Work_Week, 0) AS isAllowPartialWorkWeek,
                          CASE
                            WHEN t.batchType != 'Extras'
                                 AND Cl_type.client_type = 'COMMERCIAL' THEN
                              t.Hire_Location_Id
                            ELSE
                              COALESCE(t.Hire_Location_Id, proj_emp.hire_location_id)
                          END AS hireLocationId,
                          proj_emp.wcomp_type_code AS wCompcode,
                          COALESCE(un.is_non_union, 0) AS isNonUnion,
                          COALESCE(un.union_id, '') AS unionid,
                          t.isNewCommercial,
                          t.isCalcError,
                          t.dayOverride,
                          t.isOverrideConsecutiveDay,
                          t.isPayoutHoliday,
                          t.isPayoutVacation,
                          t.isPayoutOtOnly,
                          t.isPayoutStOnly,
                          t.totalGross,
                          t.estimatedGross,
                          t.totalExpenses,
                          t.totalOtherPay,
                          t.taxFrequency,
                          t.voucherNumber,
                          t.isDeductionCalculated,
                          occ.prodFee,
                          occ.prodFeeCap,
                          occ.distantProdFee,
                          occ.distantProdFeeCap,
                          occ.prodFeeUnits,
                          t.deleted,
                          t.updateCount,
                          t.updateDatetime,
                          t.updateUser,
                          t.createdBy,
                          t.createdOn,
                          COALESCE(tch_txt.comment, '') AS notes,
                          COALESCE(tch_txt.update_count, -1) AS textUpdateCount,
                          CASE
                            WHEN Cpjn.client_prod_job_num_id IS NULL THEN
                              0
                            ELSE
                              1
                          END AS isCpjnAvailable,
                          eor_lo_corp.corp_name AS corporationName,
                          t.isCfwtExempt,
                          t.isCfwtExemptForBatch,
                          t.isSickTimeAccrual,
                          proj.is_sick_time_accrual AS isSickTimeAccrualForProject,
                          sysUsr.[user_id] AS userId,
                          cUsr.[user_id] AS createdId,
                          ISNULL(proj_emp.is_allow_pay_below_scale, proj.is_allow_pay_below_scale) AS Is_Allow_Pay_Below_Scale,
                          un.union_local_id AS unionLocalId,
                          un.description AS unionLocal,
                          tch_txt.text_id AS textId,
                          t.eorEmployeeId,
                          t.isAuto,
                          COALESCE(tcha.is_pension_adjustment, 0) AS isPensionAdjustment,
                          IIF(COALESCE(tch_loc.loc_name, '') = 'HOME STATE', 1, 0) AS isHomeState,
						  t.payrollSourceId,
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
							t.roundedGross,
							t.source,
							t.isPaySheetPerTimecard,
							proj.Tenant_Id AS tenantId
          FROM            #timecard_details t
          INNER JOIN      Capspay.Em_Project_Employee proj_emp ON t.projectEmployeeId = proj_emp.project_employee_id
                                                                  AND proj_emp.is_deleted = 0
          INNER JOIN      Capspay.Em_Employee cl_emp ON proj_emp.employee_id = cl_emp.employee_id
                                                        AND cl_emp.is_deleted = 0
		  LEFT OUTER JOIN #occupation_details occ ON occ.timecardHeaderId = t.timecardHeaderId
		  AND occ.Occupation_Id=t.occupationId
		  LEFT OUTER JOIN #scale_rate scale_rate ON scale_rate.timecardHeaderId = occ.timecardHeaderId
		  AND scale_rate.Schedule_Occupation_Id=occ.contractUnionScheduleOccupationId
          INNER JOIN      Capspay.Hg_Contract cont ON cont.contract_id = proj_emp.contract_id
          LEFT OUTER JOIN Capspay.Su_Hire_Location hire_loc ON proj_emp.hire_location_id = hire_loc.hire_location_id
          LEFT OUTER JOIN Capspay.Su_Location pb_loc ON t.Batch_Location_Id = pb_loc.location_id
                                                        AND pb_loc.is_deleted = 0
          INNER JOIN      Capspay.Cl_Project proj ON t.Batch_Project_Id = proj.project_id
                                                     AND proj.is_deleted = 0
          INNER JOIN      Capspay.Cl_Client Cl ON proj.client_id = Cl.client_id
                                                  AND Cl.is_deleted = 0
          LEFT OUTER JOIN Capspay.Su_Tracking_Key_Set Tks ON proj.tracking_key_set_id = Tks.tracking_key_set_id
                                                             AND Tks.is_deleted = 0
          LEFT OUTER JOIN Capspay.Hg_Union_Contract un_cont ON un_cont.union_contract_id = occ.Union_Contract_Id
                                                               AND COALESCE(un_cont.is_deleted, 0) = 0
          LEFT OUTER JOIN Capspay.Ax_Union_Local un ON un.union_local_id = un_cont.union_local_id
                                                       AND COALESCE(un.is_deleted, 0) = 0
          LEFT OUTER JOIN Capspay.Su_Location tch_loc ON tch_loc.location_id = t.Location_Id
                                                         AND COALESCE(tch_loc.is_deleted, 0) = 0
          LEFT OUTER JOIN
            #tch_text tch_txt
                ON tch_txt.Parent_Key = t.timecardHeaderId
          LEFT OUTER JOIN Capspay.Cl_Client_Prod_Job_Num Cpjn ON proj.client_id = Cpjn.client_id
                                                                 AND Cpjn.is_deleted = 0
          LEFT OUTER JOIN Capspay.Eo_Eor_Employee emp ON cl_emp.eor_employee_id = emp.eor_employee_id
                                                         AND emp.is_deleted = 0
          LEFT OUTER JOIN Capspay.Eo_Eor_Loan_Out_Corp eor_lo_corp ON emp.eor_loan_out_corp_id = eor_lo_corp.eor_loan_out_corp_id
                                                                      AND eor_lo_corp.is_deleted = 0
          LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON t.timecardHeaderId = tcha.timecard_header_id
                                                                        AND tcha.is_deleted = 0
          LEFT OUTER JOIN Capspay.Hg_Contract_Type cont_type ON proj.contract_type_id = cont_type.contract_type_id
                                                                AND cont_type.is_deleted = 0
          LEFT OUTER JOIN Capspay.Cl_Project_Category proj_cat ON proj_cat.project_category_id= ISNULL(proj.project_category_id,cl.Project_Category_Id)
                                                                  AND proj_cat.is_deleted = 0
          LEFT OUTER JOIN Capspay.Cl_Project_Special_Rule proj_sr ON t.Project_Special_Rule_Id = proj_sr.project_special_rule_id
                                                                     AND proj_sr.is_deleted = 0
          LEFT OUTER JOIN Capspay.Cl_Budget_Type budget_type ON proj.budget_type_id = budget_type.budget_type_id
                                                                AND budget_type.is_deleted = 0
          LEFT OUTER JOIN Capspay.Cl_Department dept ON proj.department_id = dept.department_id
                                                        AND dept.is_deleted = 0
          LEFT OUTER JOIN Capspay.Cl_Client_Type cl_type ON Cl.client_type_id = cl_type.client_type_id
                                                            AND cl_type.is_deleted = 0
          LEFT OUTER JOIN Capspay.Tc_Timecard_Type tch_tc_type ON t.timecardTypeId = tch_tc_type.timecard_type_id
                                                                  AND tch_tc_type.is_deleted = 0
          LEFT OUTER JOIN Capspay.Tc_Timecard_Type sched_tc_type ON occ.Timecard_Type_Id = sched_tc_type.timecard_type_id
                                                                    AND sched_tc_type.is_deleted = 0
          LEFT OUTER JOIN Capspay.Tc_Timecard_Type tch_prev_tc_type ON t.prevTimecardTypeId = tch_prev_tc_type.timecard_type_id
                                                                       AND tch_prev_tc_type.is_deleted = 0
          LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Tk tch_tk ON t.timecardHeaderId = tch_tk.timecard_header_id
                                                                  AND tch_tk.is_deleted = 0
          LEFT OUTER JOIN Capspay.Hg_Contract tch_cont ON t.contract_id = tch_cont.contract_id
                                                          AND tch_cont.is_deleted = 0
          LEFT OUTER JOIN Capspay.Aa_Employee_Type emp_type ON emp.employee_type_id = emp_type.employee_type_id
                                                               AND emp_type.is_deleted = 0
          LEFT OUTER JOIN Capspay.Eo_Eor_Employee_Address emp_addr WITH ( NOLOCK ) ON emp_addr.eor_employee_id = emp.eor_employee_id
                                                                                      AND emp_addr.addr_type = 'P'
                                                                                      AND emp_addr.is_latest = 1
                                                                                      AND emp_addr.is_deleted = 0
          LEFT OUTER JOIN Capspay.Sys_Security_User sysUsr ON t.updateUser = sysUsr.security_user_id
          LEFT OUTER JOIN CapsPay.Sys_Security_User cUsr ON cUsr.security_user_id = t.createdBy
		  LEFT JOIN CapsPay.Ax_Agent ag ON ag.Agent_Id = proj_emp.Agent_Id
				AND ag.Is_Deleted=0 AND ag.Is_Active=1 
				AND ISNULL(proj_emp.Is_Pay_To_Agent,0)=1 
				LEFT JOIN CapsPay.Ax_Agent empag ON empag.Agent_Id = emp.Agent_Id
				AND empag.Is_Deleted=0 AND empag.Is_Active=1 
				AND ISNULL(emp.Is_Pay_To_Agent,0)=1;
      END TRY

      BEGIN CATCH
          THROW;
      END CATCH
  END 
