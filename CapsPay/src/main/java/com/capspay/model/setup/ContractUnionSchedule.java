package com.capspay.model.setup;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.Date;

import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.Table;


@Entity
@Table(name = "hg_schedule")
public class ContractUnionSchedule implements Serializable {

	private static final long serialVersionUID = 6556283319135110639L;
	
	public static final String GET_UNION_SHEDULE_LIST = "ContractUnionSchedule.getContractUnionScheduleList";

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "idSchedule")
	private Long contractUnionScheduleId;
	
	@Column(name = "idUnionContract")
	private Long contractUnionId;
	
	@Column(name = "schedule_code")
	private String scheduleCode;
	
	@Column(name = "schedule_name")
	private String scheduleName;
	
	@Column(name = "description")
	private String description;
	
	@Column(name = "min_call_hrs", precision = 9, scale = 2)
	private BigDecimal minimumCallHours;
	
	@Column(name = "guarantee_hrs", precision = 9, scale = 2)
	private BigDecimal guaranteeHours;
	
	@Column(name = "guarantee_days")
	private Integer guaranteeDays;
	
	@Column(name = "distant_guarantee_hrs", precision = 9, scale = 2)
	private BigDecimal distantGuaranteeHours;
	
	@Column(name = "distant_guarantee_days")
	private Integer distantGuaranteeDays;
	
	@Column(name = "exempt_ind")
	private Integer isExemptInd;
	
	@Column(name = "on_call_ind")
	private Integer isOnCallInd = 0;
	
	@Column(name = "weekly_ot")
	private Integer isWeeklyOT = 0;
	
	@Column(name = "pay_prod_fee")
	private Integer isPayProdFee = 0;
	
	@Column(name = "pay_short_week_studio")
	private Integer isPayShortWeekStudio = 0;
	
	@Column(name = "on_call_pay_same_as_non_exempt")
	private Integer isOnCallPaySameAsNonExempt = 0;
	
	@Column(name = "on_call_pay_gold_ot_only")
	private Integer isPayGoldOTOnly = 0;
	
	@Column(name = "on_call_pay_mp")
	private Integer isOnCallPayMealPenalty = 0;
	
	@Column(name = "on_call_pay_np")
	private Integer isOnCallPayNP = 0;
	
	@Column(name = "on_call_pay_rv")
	private Integer isOnCallPayRV = 0;
	
	@Column(name = "on_call_pay_ld")
	private Integer isOnCallPayLD = 0;
	
	@Column(name = "timecard_type")
	private String timeCardType = "";
	
	@Column(name = "waive_2_of_150")
	private Integer isWaive2Of150 = 0;
	
	@Column(name = "ot_hourly_cap", precision = 20, scale = 6)
	private BigDecimal hourlyOTRateCap = new BigDecimal(0.00);
	
	@Column(name = "max_mult_when_ot_cap_reached", precision = 4, scale = 2)
	private BigDecimal maximumMultiplierWhenOTCapReached = new BigDecimal(0.00);
	
	@Column(name = "prem_cap_day_6", precision = 9, scale = 2)
	private BigDecimal premiumCapForDay6 = new BigDecimal(0.00);
	
	@Column(name = "prem_cap_day_7", precision = 9, scale = 2)
	private BigDecimal premiumCapForDay7 = new BigDecimal(0.00);
	
	@Column(name = "weekly_cap", precision = 9, scale = 2)
	private BigDecimal weeklyCap = new BigDecimal(0.00);
	
	@Column(name = "max_basic_hourly_rate", precision = 20, scale = 6)
	private BigDecimal maximumBasicHourlyRate = new BigDecimal(0.00);
	
	@Column(name = "sum_to_total")
	private String sumToTotal = "";
	
	@Column(name = "gold_time_paid_gap_interval", precision = 9, scale = 2)
	private BigDecimal goldTimePaidGap = new BigDecimal(0.00);
	
	@Column(name = "gold_time_unpaid_gap_interval", precision = 9, scale = 2)
	private BigDecimal goldTimeUnPaidGap = new BigDecimal(0.00);
	
	@Column(name = "scale_OT_ind")
	private Integer isUseScaleOTRate = 0;
	
	@Column(name = "hide_guarantee_hrs")
	private Integer isHideGuaranteeHours = 0;
	
	@Column(name = "pay_at_scale_rate")
	private Integer isPayAtScaleRate = 0;
	
	@Column(name = "venue_high_time")
	private Integer isVenueHighTime = 0;
	
	@Column(name = "venue_rigging_time")
	private Integer isVenueRiggingTime = 0;
	
	@Column(name = "venue_const_time")
	private Integer isVenueConstTime = 0;
	
	@Column(name = "venue_loading_time")
	private Integer isVenueLoadingTime = 0;
	
	@Column(name = "venue_maint_costcode_time")
	private Integer isVenueMaintCostCodeTime = 0;
	
	@Column(name = "venue_maint_costcode_value")
	private String venueMaintCostCodeValue;
	
	@Column(name = "[set_2x_after_8hrs_1.5x]")
	private Integer isSet200After8Hours150x = 0;
	
	@Column(name = "pay_2nd_meal")
	private Integer isPaySecondMeal = 0;
	
	@Column(name = "pay_wkly_unworked_hrs_at_1x")
	private Integer isPayWeeklyUnWorkedHoursAt1x = 0;
	
	@Column(name = "auto_apply_wrap_grace")
	private Integer isAutoApplyWrapGrace = 0;
	
	@Column(name = "suppress_daily_guar_for_wkly")
	private Integer isSupressDailyGuaranteeForWeekly = 0;
	
	@Column(name = "display_mp_msg")
	private Integer isDisplayMPMessage = 0;
	
	@Column(name = "suppress_mp_waived_msg")
	private Integer isSuppressMPWaivedMessage = 0;
	
	@Column(name = "stay_on_day7_until_break")
	private Integer isStayOnDay7UntilBreak = 0;
	
	@Column(name = "one_idle_breaks_wk")
	private Integer isOneIdleDayBreaksWeek = 0;
	
	@Column(name = "venue_job_title_day_split")
	private Integer isVenueJobTitleDaySplit = 0;
	
	@Column(name = "disallow_pay_hourly")
	private Integer isDisallowPayHourlyOnTimeCard = 0;
	
	@Column(name = "disallow_pay_daily")
	private Integer isDisallowPayDailyOnTimeCard = 0;
	
	@Column(name = "disallow_pay_weekly")
	private Integer isDisallowPayWeeklyOnTimeCard = 0;
	
	@Column(name = "disallow_hourly_guarantee")
	private Integer isDisallowPayHourlyGuaranteesOnTimeCard = 0;
	
	@Column(name = "is_hide_drive_time")
	private Integer isHideDriveTime = 0;
	
	@Column(name = "Deleted")
	private Integer deleted = 0;
	
	@Column(name = "update_count")
	private Integer updateCount = 0;
	
	@Column(name = "update_datetime")
	private Date updateDatetime = new Date();
	
	@Column(name = "update_user")
	private Long updateUser;


	public Long getContractUnionScheduleId() {
		return contractUnionScheduleId;
	}

	public void setContractUnionScheduleId(Long contractUnionScheduleId) {
		this.contractUnionScheduleId = contractUnionScheduleId;
	}

	public Long getContractUnionId() {
		return contractUnionId;
	}

	public void setContractUnionId(Long contractUnionId) {
		this.contractUnionId = contractUnionId;
	}

	public String getScheduleCode() {
		return scheduleCode;
	}

	public void setScheduleCode(String scheduleCode) {
		this.scheduleCode = scheduleCode;
	}

	public String getScheduleName() {
		return scheduleName;
	}

	public void setScheduleName(String scheduleName) {
		this.scheduleName = scheduleName;
	}

	public String getDescription() {
		return description;
	}

	public void setDescription(String description) {
		this.description = description;
	}

	public BigDecimal getMinimumCallHours() {
		return minimumCallHours;
	}

	public void setMinimumCallHours(BigDecimal minimumCallHours) {
		this.minimumCallHours = minimumCallHours;
	}

	public BigDecimal getGuaranteeHours() {
		return guaranteeHours;
	}

	public void setGuaranteeHours(BigDecimal guaranteeHours) {
		this.guaranteeHours = guaranteeHours;
	}

	public Integer getGuaranteeDays() {
		return guaranteeDays;
	}

	public void setGuaranteeDays(Integer guaranteeDays) {
		this.guaranteeDays = guaranteeDays;
	}

	public BigDecimal getDistantGuaranteeHours() {
		return distantGuaranteeHours;
	}

	public void setDistantGuaranteeHours(BigDecimal distantGuaranteeHours) {
		this.distantGuaranteeHours = distantGuaranteeHours;
	}

	public Integer getDistantGuaranteeDays() {
		return distantGuaranteeDays;
	}

	public void setDistantGuaranteeDays(Integer distantGuaranteeDays) {
		this.distantGuaranteeDays = distantGuaranteeDays;
	}

	public Integer getIsExemptInd() {
		return isExemptInd;
	}

	public void setIsExemptInd(Integer isExemptInd) {
		this.isExemptInd = isExemptInd;
	}

	public Integer getIsOnCallInd() {
		return isOnCallInd;
	}

	public void setIsOnCallInd(Integer isOnCallInd) {
		this.isOnCallInd = isOnCallInd;
	}

	public Integer getIsWeeklyOT() {
		return isWeeklyOT;
	}

	public void setIsWeeklyOT(Integer isWeeklyOT) {
		this.isWeeklyOT = isWeeklyOT;
	}

	public Integer getIsPayProdFee() {
		return isPayProdFee;
	}

	public void setIsPayProdFee(Integer isPayProdFee) {
		this.isPayProdFee = isPayProdFee;
	}

	public Integer getIsPayShortWeekStudio() {
		return isPayShortWeekStudio;
	}

	public void setIsPayShortWeekStudio(Integer isPayShortWeekStudio) {
		this.isPayShortWeekStudio = isPayShortWeekStudio;
	}

	public Integer getIsOnCallPaySameAsNonExempt() {
		return isOnCallPaySameAsNonExempt;
	}

	public void setIsOnCallPaySameAsNonExempt(Integer isOnCallPaySameAsNonExempt) {
		this.isOnCallPaySameAsNonExempt = isOnCallPaySameAsNonExempt;
	}

	public Integer getIsPayGoldOTOnly() {
		return isPayGoldOTOnly;
	}

	public void setIsPayGoldOTOnly(Integer isPayGoldOTOnly) {
		this.isPayGoldOTOnly = isPayGoldOTOnly;
	}

	public Integer getIsOnCallPayMealPenalty() {
		return isOnCallPayMealPenalty;
	}

	public void setIsOnCallPayMealPenalty(Integer isOnCallPayMealPenalty) {
		this.isOnCallPayMealPenalty = isOnCallPayMealPenalty;
	}

	public Integer getIsOnCallPayNP() {
		return isOnCallPayNP;
	}

	public void setIsOnCallPayNP(Integer isOnCallPayNP) {
		this.isOnCallPayNP = isOnCallPayNP;
	}

	public Integer getIsOnCallPayRV() {
		return isOnCallPayRV;
	}

	public void setIsOnCallPayRV(Integer isOnCallPayRV) {
		this.isOnCallPayRV = isOnCallPayRV;
	}

	public Integer getIsOnCallPayLD() {
		return isOnCallPayLD;
	}

	public void setIsOnCallPayLD(Integer isOnCallPayLD) {
		this.isOnCallPayLD = isOnCallPayLD;
	}

	public String getTimeCardType() {
		return timeCardType;
	}

	public void setTimeCardType(String timeCardType) {
		this.timeCardType = timeCardType;
	}

	public Integer getIsWaive2Of150() {
		return isWaive2Of150;
	}

	public void setIsWaive2Of150(Integer isWaive2Of150) {
		this.isWaive2Of150 = isWaive2Of150;
	}

	public BigDecimal getHourlyOTRateCap() {
		return hourlyOTRateCap;
	}

	public void setHourlyOTRateCap(BigDecimal hourlyOTRateCap) {
		this.hourlyOTRateCap = hourlyOTRateCap;
	}

	public BigDecimal getMaximumMultiplierWhenOTCapReached() {
		return maximumMultiplierWhenOTCapReached;
	}

	public void setMaximumMultiplierWhenOTCapReached(
			BigDecimal maximumMultiplierWhenOTCapReached) {
		this.maximumMultiplierWhenOTCapReached = maximumMultiplierWhenOTCapReached;
	}

	public BigDecimal getPremiumCapForDay6() {
		return premiumCapForDay6;
	}

	public void setPremiumCapForDay6(BigDecimal premiumCapForDay6) {
		this.premiumCapForDay6 = premiumCapForDay6;
	}

	public BigDecimal getPremiumCapForDay7() {
		return premiumCapForDay7;
	}

	public void setPremiumCapForDay7(BigDecimal premiumCapForDay7) {
		this.premiumCapForDay7 = premiumCapForDay7;
	}

	public BigDecimal getWeeklyCap() {
		return weeklyCap;
	}

	public void setWeeklyCap(BigDecimal weeklyCap) {
		this.weeklyCap = weeklyCap;
	}

	public BigDecimal getMaximumBasicHourlyRate() {
		return maximumBasicHourlyRate;
	}

	public void setMaximumBasicHourlyRate(BigDecimal maximumBasicHourlyRate) {
		this.maximumBasicHourlyRate = maximumBasicHourlyRate;
	}

	public String getSumToTotal() {
		return sumToTotal;
	}

	public void setSumToTotal(String sumToTotal) {
		this.sumToTotal = sumToTotal;
	}

	public BigDecimal getGoldTimePaidGap() {
		return goldTimePaidGap;
	}

	public void setGoldTimePaidGap(BigDecimal goldTimePaidGap) {
		this.goldTimePaidGap = goldTimePaidGap;
	}

	public BigDecimal getGoldTimeUnPaidGap() {
		return goldTimeUnPaidGap;
	}

	public void setGoldTimeUnPaidGap(BigDecimal goldTimeUnPaidGap) {
		this.goldTimeUnPaidGap = goldTimeUnPaidGap;
	}

	public Integer getIsUseScaleOTRate() {
		return isUseScaleOTRate;
	}

	public void setIsUseScaleOTRate(Integer isUseScaleOTRate) {
		this.isUseScaleOTRate = isUseScaleOTRate;
	}

	public Integer getIsHideGuaranteeHours() {
		return isHideGuaranteeHours;
	}

	public void setIsHideGuaranteeHours(Integer isHideGuaranteeHours) {
		this.isHideGuaranteeHours = isHideGuaranteeHours;
	}

	public Integer getIsPayAtScaleRate() {
		return isPayAtScaleRate;
	}

	public void setIsPayAtScaleRate(Integer isPayAtScaleRate) {
		this.isPayAtScaleRate = isPayAtScaleRate;
	}

	public Integer getIsVenueHighTime() {
		return isVenueHighTime;
	}

	public void setIsVenueHighTime(Integer isVenueHighTime) {
		this.isVenueHighTime = isVenueHighTime;
	}

	public Integer getIsVenueRiggingTime() {
		return isVenueRiggingTime;
	}

	public void setIsVenueRiggingTime(Integer isVenueRiggingTime) {
		this.isVenueRiggingTime = isVenueRiggingTime;
	}

	public Integer getIsVenueConstTime() {
		return isVenueConstTime;
	}

	public void setIsVenueConstTime(Integer isVenueConstTime) {
		this.isVenueConstTime = isVenueConstTime;
	}

	public Integer getIsVenueLoadingTime() {
		return isVenueLoadingTime;
	}

	public void setIsVenueLoadingTime(Integer isVenueLoadingTime) {
		this.isVenueLoadingTime = isVenueLoadingTime;
	}

	public Integer getIsVenueMaintCostCodeTime() {
		return isVenueMaintCostCodeTime;
	}

	public void setIsVenueMaintCostCodeTime(Integer isVenueMaintCostCodeTime) {
		this.isVenueMaintCostCodeTime = isVenueMaintCostCodeTime;
	}
	public String getVenueMaintCostCodeValue() {
		return venueMaintCostCodeValue;
	}

	public void setVenueMaintCostCodeValue(String venueMaintCostCodeValue) {
		this.venueMaintCostCodeValue = venueMaintCostCodeValue;
	}

	public void setUpdateDatetime(Date updateDatetime) {
		this.updateDatetime = updateDatetime;
	}

	public Integer getIsSet200After8Hours150x() {
		return isSet200After8Hours150x;
	}

	public void setIsSet200After8Hours150x(Integer isSet200After8Hours150x) {
		this.isSet200After8Hours150x = isSet200After8Hours150x;
	}

	public Integer getIsPaySecondMeal() {
		return isPaySecondMeal;
	}

	public void setIsPaySecondMeal(Integer isPaySecondMeal) {
		this.isPaySecondMeal = isPaySecondMeal;
	}

	public Integer getIsPayWeeklyUnWorkedHoursAt1x() {
		return isPayWeeklyUnWorkedHoursAt1x;
	}

	public void setIsPayWeeklyUnWorkedHoursAt1x(Integer isPayWeeklyUnWorkedHoursAt1x) {
		this.isPayWeeklyUnWorkedHoursAt1x = isPayWeeklyUnWorkedHoursAt1x;
	}

	public Integer getIsAutoApplyWrapGrace() {
		return isAutoApplyWrapGrace;
	}

	public void setIsAutoApplyWrapGrace(Integer isAutoApplyWrapGrace) {
		this.isAutoApplyWrapGrace = isAutoApplyWrapGrace;
	}

	public Integer getIsSupressDailyGuaranteeForWeekly() {
		return isSupressDailyGuaranteeForWeekly;
	}

	public void setIsSupressDailyGuaranteeForWeekly(
			Integer isSupressDailyGuaranteeForWeekly) {
		this.isSupressDailyGuaranteeForWeekly = isSupressDailyGuaranteeForWeekly;
	}

	public Integer getIsDisplayMPMessage() {
		return isDisplayMPMessage;
	}

	public void setIsDisplayMPMessage(Integer isDisplayMPMessage) {
		this.isDisplayMPMessage = isDisplayMPMessage;
	}

	public Integer getIsSuppressMPWaivedMessage() {
		return isSuppressMPWaivedMessage;
	}

	public void setIsSuppressMPWaivedMessage(Integer isSuppressMPWaivedMessage) {
		this.isSuppressMPWaivedMessage = isSuppressMPWaivedMessage;
	}

	public Integer getIsStayOnDay7UntilBreak() {
		return isStayOnDay7UntilBreak;
	}

	public void setIsStayOnDay7UntilBreak(Integer isStayOnDay7UntilBreak) {
		this.isStayOnDay7UntilBreak = isStayOnDay7UntilBreak;
	}

	public Integer getIsOneIdleDayBreaksWeek() {
		return isOneIdleDayBreaksWeek;
	}

	public void setIsOneIdleDayBreaksWeek(Integer isOneIdleDayBreaksWeek) {
		this.isOneIdleDayBreaksWeek = isOneIdleDayBreaksWeek;
	}

	public Integer getIsVenueJobTitleDaySplit() {
		return isVenueJobTitleDaySplit;
	}

	public void setIsVenueJobTitleDaySplit(Integer isVenueJobTitleDaySplit) {
		this.isVenueJobTitleDaySplit = isVenueJobTitleDaySplit;
	}

	public Integer getIsDisallowPayHourlyOnTimeCard() {
		return isDisallowPayHourlyOnTimeCard;
	}

	public void setIsDisallowPayHourlyOnTimeCard(Integer isDisallowPayHourlyOnTimeCard) {
		this.isDisallowPayHourlyOnTimeCard = isDisallowPayHourlyOnTimeCard;
	}

	public Integer getIsDisallowPayDailyOnTimeCard() {
		return isDisallowPayDailyOnTimeCard;
	}

	public void setIsDisallowPayDailyOnTimeCard(Integer isDisallowPayDailyOnTimeCard) {
		this.isDisallowPayDailyOnTimeCard = isDisallowPayDailyOnTimeCard;
	}

	public Integer getIsDisallowPayWeeklyOnTimeCard() {
		return isDisallowPayWeeklyOnTimeCard;
	}

	public void setIsDisallowPayWeeklyOnTimeCard(Integer isDisallowPayWeeklyOnTimeCard) {
		this.isDisallowPayWeeklyOnTimeCard = isDisallowPayWeeklyOnTimeCard;
	}

	public Integer getIsDisallowPayHourlyGuaranteesOnTimeCard() {
		return isDisallowPayHourlyGuaranteesOnTimeCard;
	}

	public void setIsDisallowPayHourlyGuaranteesOnTimeCard(Integer isDisallowPayHourlyGuaranteesOnTimeCard) {
		this.isDisallowPayHourlyGuaranteesOnTimeCard = isDisallowPayHourlyGuaranteesOnTimeCard;
	}

	public Integer getIsHideDriveTime() {
		return isHideDriveTime;
	}

	public void setIsHideDriveTime(Integer isHideDriveTime) {
		this.isHideDriveTime = isHideDriveTime;
	}

	public Integer getDeleted() {
		return deleted;
	}

	public void setDeleted(Integer deleted) {
		this.deleted = deleted;
	}

	public Integer getUpdateCount() {
		return updateCount;
	}

	public void setUpdateCount(Integer updateCount) {
		this.updateCount = updateCount;
	}

	public Date getUpdateDatetime() {
		return updateDatetime;
	}

	public void setUpdateDateTime(Date updateDatetime) {
		this.updateDatetime = updateDatetime;
	}

	public Long getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Long updateUser) {
		this.updateUser = updateUser;
	}

	public static long getSerialversionuid() {
		return serialVersionUID;
	}

	
	
}
