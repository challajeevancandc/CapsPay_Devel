package com.capspay.dao.setup.impl;

import java.util.ArrayList;
import java.util.List;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;
import javax.persistence.Query;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Repository;

import com.capspay.dao.setup.ContractUnionScheduleDao;
import com.capspay.model.setup.ContractUnionSchedule;

/**
 * @author apuppala
 *
 */
@Repository
public class ContractUnionScheduleDaoImpl implements ContractUnionScheduleDao {
	
	private static final Logger logger = LoggerFactory.getLogger(ContractUnionScheduleDaoImpl.class);
	
	@PersistenceContext	
	EntityManager entityManager;

	/**
	 * get all Contract Union Schedule list of Setup section(admin)
	 * 
	 * @return
	 */
	@SuppressWarnings("unchecked")
	@Override
	public List<ContractUnionSchedule> getContractUnionScheduleList(final Long contractUnionId) {
		logger.info("ContractUnionScheduleDaoImpl -> getContractUnionScheduleList");
//		List<Object[]> resultList = new ArrayList<Object[]>();
		List<ContractUnionSchedule> contractUnionSchedule = new ArrayList<ContractUnionSchedule>();
		Query query = null;
		try {
			query = entityManager.createNamedQuery(ContractUnionSchedule.GET_UNION_SHEDULE_LIST);
			/*query = entityManager.createNativeQuery(" SELECT t1.IDSCHEDULE AS unionScheduleId,"
					+" t1.IDUNIONCONTRACT AS unionContractId,"
					+" t1.SCHEDULE_CODE AS scheduleCode,"
					+" t1.SCHEDULE_NAME AS scheduleName,"
					+" t1.DESCRIPTION AS description,"
					+" t1.EXEMPT_IND AS isExemptInd,"
					+" COALESCE(t1.ON_CALL_IND, '0') AS isOnCallInd,"
					+" COALESCE(t1.on_call_pay_same_as_non_exempt, '0') AS isOnCallPaySameAsNonExempt,"
					+" COALESCE(t1.on_call_pay_gold_ot_only, '0') AS isPayGoldOTOnly,"
					+" COALESCE(t1.on_call_pay_mp, '0') AS isOnCallPayMealPenalty,"
					+" COALESCE(t1.on_call_pay_np, '0') AS isOnCallPayNP,"
					+" COALESCE(t1.on_call_pay_rv, '0') AS isOnCallPayRV,"
					+" COALESCE(t1.on_call_pay_ld, '0') AS isOnCallPayLD,"
					+" COALESCE(t1.scale_OT_ind, '0') AS scaleOtInd,"
					+" t1.MIN_CALL_HRS AS minimumCallHours,"
					+" t1.GUARANTEE_DAYS AS guaranteeDays,"
					+" t1.GUARANTEE_HRS AS guaranteeHours,"
					+" t1.distant_guarantee_hrs AS distantGuaranteeHours,"
					+" t1.distant_guarantee_days AS distantGuaranteeDays,"
					+" COALESCE(t1.timecard_type, '') AS timeCardType,"
					+" COALESCE(t1.waive_2_of_150, '0') AS isWaive2Of150,"
					+" COALESCE(t1.weekly_ot, '0') AS isWeeklyOT,"
					+" COALESCE(t1.ot_hourly_cap, '0.00') AS hourlyOTRateCap,"
					+" COALESCE(t1.max_mult_when_ot_cap_reached, '0.00') AS maximumMultiplierWhenOTCapReached,"
					+" COALESCE(t1.prem_cap_day_6, '0.00') AS premiumCapForDay6,"
					+" COALESCE(t1.prem_cap_day_7, '0.00') AS premiumCapForDay7,"
					+" COALESCE(t1.weekly_cap, '0.00') AS weeklyCap,"
					+" COALESCE(t1.max_basic_hourly_rate, '0.00') AS maximumBasicHourlyRate,"
					+" COALESCE(t1.sum_to_total, '') AS sumToTotal,"
					+" COALESCE(t1.gold_time_paid_gap_interval, '0.00') AS goldTimePaidGap,"
					+" COALESCE(t1.gold_time_unpaid_gap_interval, '0.00') AS goldTimeUnPaidGap,"
					+" t1.pay_prod_fee AS isPayProdFee,"
					+" t1.pay_short_week_studio AS isPayShortWeekStudio,"
					+" t1.hide_guarantee_hrs AS isHideGuaranteeHours,"
					+" COALESCE(t1.pay_at_scale_rate, 0) AS isPayAtScaleRate,"
					+" COALESCE(t1.venue_high_time, 0) AS isVenueHighTime,"
					+" COALESCE(t1.venue_rigging_time, 0) AS isVenueRiggingTime,"
					+" COALESCE(t1.venue_const_time, 0) AS isVenueConstTime,"
					+" COALESCE(t1.venue_loading_time, 0) AS isVenueLoadingTime,"
					+" COALESCE(t1.venue_maint_costcode_time, 0) AS isVenueMaintCostCodeTime,"
					+" COALESCE(t1.venue_maint_costcode_value, '') AS isVenueMaintCostCodeValue,"
					+" COALESCE(t1.venue_job_title_day_split, 0) AS isVenueJobTitleDaySplit,"
					+" COALESCE(t1.pay_2nd_meal, 0) AS isPaySecondMeal,"
					+" COALESCE(t1.pay_wkly_unworked_hrs_at_1x, 0) AS isPayWeeklyUnWorkedHoursAt1x,"
					+" COALESCE(t1.auto_apply_wrap_grace, 0) AS isAutoApplyWrapGrace,"
					+" COALESCE(t1.suppress_daily_guar_for_wkly, 0) AS isSupressDailyGuaranteeForWeekly,"
					+" COALESCE(t1.display_mp_msg, 0) AS isDisplayMPMessage,"
					+" COALESCE(t1.suppress_mp_waived_msg, 0) AS isSuppressMPWaivedMessage,"
					+" COALESCE(t1.stay_on_day7_until_break, 0) AS isStayOnDay7UntilBreak,"
					+" COALESCE(t1.[set_2x_after_8hrs_1.5x], 0) AS isSet200After8Hours150x,"
					+" COALESCE(t1.one_idle_breaks_wk, 0) AS isOneIdleDayBreaksWeek,"
					+" t1.disallow_pay_hourly AS isDisallowPayHourlyOnTimeCard,"
					+" t1.disallow_pay_daily AS isDisallowPayDailyOnTimeCard,"
					+" t1.disallow_pay_weekly AS isDisallowPayWeeklyOnTimeCard,"
					+" t1.disallow_hourly_guarantee AS isDisallowPayHourlyGuaranteesOnTimeCard,"
					+" t1.is_hide_drive_time AS isHideDriveTime,"
					+" t1.DELETED AS deleted,"
					+" t1.UPDATE_COUNT AS updateCount,"
					+" t1.UPDATE_USER AS updateUser"
					+" FROM   hg_schedule t1"
					+" WHERE  t1.IDUNIONCONTRACT = :contractUnionId"
					+" AND t1.Deleted = 0"
					+" ORDER  BY"
					+" t1.SCHEDULE_CODE,"
					+" t1.SCHEDULE_NAME" 
					);*/
			query.setParameter("contractUnionId", contractUnionId);
			contractUnionSchedule = query.getResultList();
		} catch (Exception e) {
			e.printStackTrace();
		}
		return contractUnionSchedule;
	}

	/**
	 * For adding/Updating/Deleting Contract Union Schedule
	 * 
	 */
	@Override
	public ContractUnionSchedule saveOrUpdateContractUnionSchedule(ContractUnionSchedule contractUnionSchedule) {
		logger.info("ContractUnionScheduleDaoImpl -> getContractUnionScheduleList");
		contractUnionSchedule = entityManager.merge(contractUnionSchedule);
		return contractUnionSchedule;
	}

}
