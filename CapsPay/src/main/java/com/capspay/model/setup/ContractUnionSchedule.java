package com.capspay.model.setup;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.Date;

import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.NamedQueries;
import javax.persistence.NamedQuery;
import javax.persistence.Table;

@NamedQueries({
	@NamedQuery(name = "ContractUnionSchedule.getContractUnionScheduleList", 
			query = "SELECT c FROM ContractUnionSchedule c WHERE c.deleted = 0 AND c.contractUnionId =:contractUnionId")
})

@Entity
@Table(name = "hg_schedule")
public class ContractUnionSchedule implements Serializable {

	private static final long serialVersionUID = 6556283319135110639L;
	
	public static final String GET_UNION_SHEDULE_LIST = "ContractUnionSchedule.getContractUnionScheduleList";

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "idSchedule")
	private Long unionScheduleId;
	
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
	private int guaranteeDays;
	
	@Column(name = "distant_guarantee_hrs", precision = 9, scale = 2)
	private BigDecimal distantGuaranteeHours;
	
	@Column(name = "distant_guarantee_days")
	private int distantGuaranteeDays;
	
	@Column(name = "exempt_ind")
	private int isExemptInd;
	
	@Column(name = "on_call_ind")
	private int isOnCallInd = 0;
	
	@Column(name = "weekly_ot")
	private int isWeeklyOT = 0;
	
	@Column(name = "pay_prod_fee")
	private int isPayProdFee = 0;
	
	@Column(name = "pay_short_week_studio")
	private int isPayShortWeekStudio = 0;
	
	@Column(name = "on_call_pay_same_as_non_exempt")
	private int isOnCallPaySameAsNonExempt = 0;
	
	@Column(name = "on_call_pay_gold_ot_only")
	private int isPayGoldOTOnly = 0;
	
	@Column(name = "on_call_pay_mp")
	private int isOnCallPayMealPenalty = 0;
	
	@Column(name = "on_call_pay_np")
	private int isOnCallPayNP = 0;
	
	@Column(name = "on_call_pay_rv")
	private int isOnCallPayRV = 0;
	
	@Column(name = "on_call_pay_ld")
	private int isOnCallPayLD = 0;
	
	@Column(name = "timecard_type")
	private String timeCardType = "";
	
	@Column(name = "waive_2_of_150")
	private int isWaive2Of150 = 0;
	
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
	private int scaleOtInd = 0;
	
	@Column(name = "hide_guarantee_hrs")
	private int isHideGuaranteeHours = 0;
	
	@Column(name = "pay_at_scale_rate")
	private int isPayAtScaleRate = 0;
	
	@Column(name = "venue_high_time")
	private int isVenueHighTime = 0;
	
	@Column(name = "venue_rigging_time")
	private int isVenueRiggingTime = 0;
	
	@Column(name = "venue_const_time")
	private int isVenueConstTime = 0;
	
	@Column(name = "venue_loading_time")
	private int isVenueLoadingTime = 0;
	
	@Column(name = "venue_maint_costcode_time")
	private int isVenueMaintCostCodeTime = 0;
	
	@Column(name = "venue_maint_costcode_value")
	private int isVenueMaintCostCodeValue = 0;
	
	@Column(name = "[set_2x_after_8hrs_1.5x]")
	private int isSet200After8Hours150x = 0;
	
	@Column(name = "pay_2nd_meal")
	private int isPaySecondMeal = 0;
	
	@Column(name = "pay_wkly_unworked_hrs_at_1x")
	private int isPayWeeklyUnWorkedHoursAt1x = 0;
	
	@Column(name = "auto_apply_wrap_grace")
	private int isAutoApplyWrapGrace = 0;
	
	@Column(name = "suppress_daily_guar_for_wkly")
	private int isSupressDailyGuaranteeForWeekly = 0;
	
	@Column(name = "display_mp_msg")
	private int isDisplayMPMessage = 0;
	
	@Column(name = "suppress_mp_waived_msg")
	private int isSuppressMPWaivedMessage = 0;
	
	@Column(name = "stay_on_day7_until_break")
	private int isStayOnDay7UntilBreak = 0;
	
	@Column(name = "one_idle_breaks_wk")
	private int isOneIdleDayBreaksWeek = 0;
	
	@Column(name = "venue_job_title_day_split")
	private int isVenueJobTitleDaySplit = 0;
	
	@Column(name = "disallow_pay_hourly")
	private int isDisallowPayHourlyOnTimeCard = 0;
	
	@Column(name = "disallow_pay_daily")
	private int isDisallowPayDailyOnTimeCard = 0;
	
	@Column(name = "disallow_pay_weekly")
	private int isDisallowPayWeeklyOnTimeCard = 0;
	
	@Column(name = "disallow_hourly_guarantee")
	private int isDisallowPayHourlyGuaranteesOnTimeCard = 0;
	
	@Column(name = "is_hide_drive_time")
	private int isHideDriveTime = 0;
	
	@Column(name = "Deleted")
	private int deleted = 0;
	
	@Column(name = "update_count")
	private int updateCount = 0;
	
	@Column(name = "update_datetime")
	private Date updateDateTime = new Date();
	
	@Column(name = "update_user")
	private Long updateUser;

	public Long getUnionScheduleId() {
		return unionScheduleId;
	}

	public void setUnionScheduleId(Long unionScheduleId) {
		this.unionScheduleId = unionScheduleId;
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
		if(minimumCallHours == null){
			this.minimumCallHours = new BigDecimal(0.00);
		}else{
			this.minimumCallHours = minimumCallHours;
		}
	}

	public BigDecimal getGuaranteeHours() {
		return guaranteeHours;
	}

	public void setGuaranteeHours(BigDecimal guaranteeHours) {
		if(guaranteeHours == null){
			this.guaranteeHours = new BigDecimal(0.00);
		}else{
			this.guaranteeHours = guaranteeHours;
		}
	}

	public int getGuaranteeDays() {
		return guaranteeDays;
	}

	public void setGuaranteeDays(int guaranteeDays) {
		this.guaranteeDays = guaranteeDays;
	}

	public BigDecimal getDistantGuaranteeHours() {
		return distantGuaranteeHours;
	}

	public void setDistantGuaranteeHours(BigDecimal distantGuaranteeHours) {
		if(distantGuaranteeHours == null){
			this.distantGuaranteeHours = new BigDecimal(0.00);
		}else{
			this.distantGuaranteeHours = distantGuaranteeHours;
		}
		
	}

	public int getDistantGuaranteeDays() {
		return distantGuaranteeDays;
	}

	public void setDistantGuaranteeDays(int distantGuaranteeDays) {
		this.distantGuaranteeDays = distantGuaranteeDays;
	}

	public int getIsExemptInd() {
		return isExemptInd;
	}

	public void setIsExemptInd(int isExemptInd) {
		this.isExemptInd = isExemptInd;
	}

	public int getIsOnCallInd() {
		return isOnCallInd;
	}

	public void setIsOnCallInd(int isOnCallInd) {
		this.isOnCallInd = isOnCallInd;
	}

	public int getIsWeeklyOT() {
		return isWeeklyOT;
	}

	public void setIsWeeklyOT(int isWeeklyOT) {
		this.isWeeklyOT = isWeeklyOT;
	}

	public int getIsPayProdFee() {
		return isPayProdFee;
	}

	public void setIsPayProdFee(int isPayProdFee) {
		this.isPayProdFee = isPayProdFee;
	}

	public int getIsPayShortWeekStudio() {
		return isPayShortWeekStudio;
	}

	public void setIsPayShortWeekStudio(int isPayShortWeekStudio) {
		this.isPayShortWeekStudio = isPayShortWeekStudio;
	}

	public int getIsOnCallPaySameAsNonExempt() {
		return isOnCallPaySameAsNonExempt;
	}

	public void setIsOnCallPaySameAsNonExempt(int isOnCallPaySameAsNonExempt) {
		this.isOnCallPaySameAsNonExempt = isOnCallPaySameAsNonExempt;
	}

	public int getIsPayGoldOTOnly() {
		return isPayGoldOTOnly;
	}

	public void setIsPayGoldOTOnly(int isPayGoldOTOnly) {
		this.isPayGoldOTOnly = isPayGoldOTOnly;
	}

	public int getIsOnCallPayMealPenalty() {
		return isOnCallPayMealPenalty;
	}

	public void setIsOnCallPayMealPenalty(int isOnCallPayMealPenalty) {
		this.isOnCallPayMealPenalty = isOnCallPayMealPenalty;
	}

	public int getIsOnCallPayNP() {
		return isOnCallPayNP;
	}

	public void setIsOnCallPayNP(int isOnCallPayNP) {
		this.isOnCallPayNP = isOnCallPayNP;
	}

	public int getIsOnCallPayRV() {
		return isOnCallPayRV;
	}

	public void setIsOnCallPayRV(int isOnCallPayRV) {
		this.isOnCallPayRV = isOnCallPayRV;
	}

	public int getIsOnCallPayLD() {
		return isOnCallPayLD;
	}

	public void setIsOnCallPayLD(int isOnCallPayLD) {
		this.isOnCallPayLD = isOnCallPayLD;
	}

	public String getTimeCardType() {
		return timeCardType;
	}

	public void setTimeCardType(String timeCardType) {
		this.timeCardType = timeCardType;
	}

	public int getIsWaive2Of150() {
		return isWaive2Of150;
	}

	public void setIsWaive2Of150(int isWaive2Of150) {
		this.isWaive2Of150 = isWaive2Of150;
	}

	public BigDecimal getHourlyOTRateCap() {
		return hourlyOTRateCap;
	}

	public void setHourlyOTRateCap(BigDecimal hourlyOTRateCap) {
		if(hourlyOTRateCap == null){
			this.hourlyOTRateCap = new BigDecimal(0.00);
		}else{
			this.hourlyOTRateCap = hourlyOTRateCap;
		}
	}

	public BigDecimal getMaximumMultiplierWhenOTCapReached() {
		return maximumMultiplierWhenOTCapReached;
	}

	public void setMaximumMultiplierWhenOTCapReached(BigDecimal maximumMultiplierWhenOTCapReached) {
		if(maximumMultiplierWhenOTCapReached == null){
			this.maximumMultiplierWhenOTCapReached = new BigDecimal(0.00);
		}else{
			this.maximumMultiplierWhenOTCapReached = maximumMultiplierWhenOTCapReached;
		}
	}

	public BigDecimal getPremiumCapForDay6() {
		return premiumCapForDay6;
	}

	public void setPremiumCapForDay6(BigDecimal premiumCapForDay6) {
		if(premiumCapForDay6 == null){
			this.premiumCapForDay6 = new BigDecimal(0.00);
		}else{
			this.premiumCapForDay6 = premiumCapForDay6;
		}
	}

	public BigDecimal getPremiumCapForDay7() {
		return premiumCapForDay7;
	}

	public void setPremiumCapForDay7(BigDecimal premiumCapForDay7) {
		if(premiumCapForDay7 == null){
			this.premiumCapForDay7 = new BigDecimal(0.00);
		}else{
			this.premiumCapForDay7 = premiumCapForDay7;
		}
	}

	public BigDecimal getWeeklyCap() {
		return weeklyCap;
	}

	public void setWeeklyCap(BigDecimal weeklyCap) {
		if(weeklyCap == null){
			this.weeklyCap = new BigDecimal(0.00);
		}else{
			this.weeklyCap = weeklyCap;
		}
	}

	public BigDecimal getMaximumBasicHourlyRate() {
		return maximumBasicHourlyRate;
	}

	public void setMaximumBasicHourlyRate(BigDecimal maximumBasicHourlyRate) {
		if(maximumBasicHourlyRate == null){
			this.maximumBasicHourlyRate = new BigDecimal(0.00);
		}else{
			this.maximumBasicHourlyRate = maximumBasicHourlyRate;
		}
	}

	public String getSumToTotal() {
		return sumToTotal;
	}

	public void setSumToTotal(String sumToTotal) {
		if(sumToTotal==null){
			this.sumToTotal = "";
		}else{
			this.sumToTotal = sumToTotal;
		}
	}

	public BigDecimal getGoldTimePaidGap() {
		return goldTimePaidGap;
	}

	public void setGoldTimePaidGap(BigDecimal goldTimePaidGap) {
		if(goldTimePaidGap == null){
			this.goldTimePaidGap = new BigDecimal(0.00);
		}else{
			this.goldTimePaidGap = goldTimePaidGap;
		}
	}

	public BigDecimal getGoldTimeUnPaidGap() {
		return goldTimeUnPaidGap;
	}

	public void setGoldTimeUnPaidGap(BigDecimal goldTimeUnPaidGap) {
		if(goldTimeUnPaidGap == null){
			this.goldTimeUnPaidGap = new BigDecimal(0.00);
		}else{
			this.goldTimeUnPaidGap = goldTimeUnPaidGap;
		}
	}

	public int getScaleOtInd() {
		return scaleOtInd;
	}

	public void setScaleOtInd(int scaleOtInd) {
		this.scaleOtInd = scaleOtInd;
	}

	public int getIsHideGuaranteeHours() {
		return isHideGuaranteeHours;
	}

	public void setIsHideGuaranteeHours(int isHideGuaranteeHours) {
		this.isHideGuaranteeHours = isHideGuaranteeHours;
	}

	public int getIsPayAtScaleRate() {
		return isPayAtScaleRate;
	}

	public void setIsPayAtScaleRate(int isPayAtScaleRate) {
		this.isPayAtScaleRate = isPayAtScaleRate;
	}

	public int getIsVenueHighTime() {
		return isVenueHighTime;
	}

	public void setIsVenueHighTime(int isVenueHighTime) {
		this.isVenueHighTime = isVenueHighTime;
	}

	public int getIsVenueRiggingTime() {
		return isVenueRiggingTime;
	}

	public void setIsVenueRiggingTime(int isVenueRiggingTime) {
		this.isVenueRiggingTime = isVenueRiggingTime;
	}

	public int getIsVenueConstTime() {
		return isVenueConstTime;
	}

	public void setIsVenueConstTime(int isVenueConstTime) {
		this.isVenueConstTime = isVenueConstTime;
	}

	public int getIsVenueLoadingTime() {
		return isVenueLoadingTime;
	}

	public void setIsVenueLoadingTime(int isVenueLoadingTime) {
		this.isVenueLoadingTime = isVenueLoadingTime;
	}

	public int getIsVenueMaintCostCodeTime() {
		return isVenueMaintCostCodeTime;
	}

	public void setIsVenueMaintCostCodeTime(int isVenueMaintCostCodeTime) {
		this.isVenueMaintCostCodeTime = isVenueMaintCostCodeTime;
	}

	public int getIsVenueMaintCostCodeValue() {
		return isVenueMaintCostCodeValue;
	}

	public void setIsVenueMaintCostCodeValue(int isVenueMaintCostCodeValue) {
		this.isVenueMaintCostCodeValue = isVenueMaintCostCodeValue;
	}

	public int getIsSet200After8Hours150x() {
		return isSet200After8Hours150x;
	}

	public void setIsSet200After8Hours150x(int isSet200After8Hours150x) {
		this.isSet200After8Hours150x = isSet200After8Hours150x;
	}

	public int getIsPaySecondMeal() {
		return isPaySecondMeal;
	}

	public void setIsPaySecondMeal(int isPaySecondMeal) {
		this.isPaySecondMeal = isPaySecondMeal;
	}

	public int getIsPayWeeklyUnWorkedHoursAt1x() {
		return isPayWeeklyUnWorkedHoursAt1x;
	}

	public void setIsPayWeeklyUnWorkedHoursAt1x(int isPayWeeklyUnWorkedHoursAt1x) {
		this.isPayWeeklyUnWorkedHoursAt1x = isPayWeeklyUnWorkedHoursAt1x;
	}

	public int getIsAutoApplyWrapGrace() {
		return isAutoApplyWrapGrace;
	}

	public void setIsAutoApplyWrapGrace(int isAutoApplyWrapGrace) {
		this.isAutoApplyWrapGrace = isAutoApplyWrapGrace;
	}

	public int getIsSupressDailyGuaranteeForWeekly() {
		return isSupressDailyGuaranteeForWeekly;
	}

	public void setIsSupressDailyGuaranteeForWeekly(
			int isSupressDailyGuaranteeForWeekly) {
		this.isSupressDailyGuaranteeForWeekly = isSupressDailyGuaranteeForWeekly;
	}

	public int getIsDisplayMPMessage() {
		return isDisplayMPMessage;
	}

	public void setIsDisplayMPMessage(int isDisplayMPMessage) {
		this.isDisplayMPMessage = isDisplayMPMessage;
	}

	public int getIsSuppressMPWaivedMessage() {
		return isSuppressMPWaivedMessage;
	}

	public void setIsSuppressMPWaivedMessage(int isSuppressMPWaivedMessage) {
		this.isSuppressMPWaivedMessage = isSuppressMPWaivedMessage;
	}

	public int getIsStayOnDay7UntilBreak() {
		return isStayOnDay7UntilBreak;
	}

	public void setIsStayOnDay7UntilBreak(int isStayOnDay7UntilBreak) {
		this.isStayOnDay7UntilBreak = isStayOnDay7UntilBreak;
	}

	public int getIsOneIdleDayBreaksWeek() {
		return isOneIdleDayBreaksWeek;
	}

	public void setIsOneIdleDayBreaksWeek(int isOneIdleDayBreaksWeek) {
		this.isOneIdleDayBreaksWeek = isOneIdleDayBreaksWeek;
	}

	public int getIsVenueJobTitleDaySplit() {
		return isVenueJobTitleDaySplit;
	}

	public void setIsVenueJobTitleDaySplit(int isVenueJobTitleDaySplit) {
		this.isVenueJobTitleDaySplit = isVenueJobTitleDaySplit;
	}

	public int getIsDisallowPayHourlyOnTimeCard() {
		return isDisallowPayHourlyOnTimeCard;
	}

	public void setIsDisallowPayHourlyOnTimeCard(int isDisallowPayHourlyOnTimeCard) {
		this.isDisallowPayHourlyOnTimeCard = isDisallowPayHourlyOnTimeCard;
	}

	public int getIsDisallowPayDailyOnTimeCard() {
		return isDisallowPayDailyOnTimeCard;
	}

	public void setIsDisallowPayDailyOnTimeCard(int isDisallowPayDailyOnTimeCard) {
		this.isDisallowPayDailyOnTimeCard = isDisallowPayDailyOnTimeCard;
	}

	public int getIsDisallowPayWeeklyOnTimeCard() {
		return isDisallowPayWeeklyOnTimeCard;
	}

	public void setIsDisallowPayWeeklyOnTimeCard(int isDisallowPayWeeklyOnTimeCard) {
		this.isDisallowPayWeeklyOnTimeCard = isDisallowPayWeeklyOnTimeCard;
	}

	public int getIsDisallowPayHourlyGuaranteesOnTimeCard() {
		return isDisallowPayHourlyGuaranteesOnTimeCard;
	}

	public void setIsDisallowPayHourlyGuaranteesOnTimeCard(
			int isDisallowPayHourlyGuaranteesOnTimeCard) {
		this.isDisallowPayHourlyGuaranteesOnTimeCard = isDisallowPayHourlyGuaranteesOnTimeCard;
	}

	public int getIsHideDriveTime() {
		return isHideDriveTime;
	}

	public void setIsHideDriveTime(int isHideDriveTime) {
		this.isHideDriveTime = isHideDriveTime;
	}

	public int getDeleted() {
		return deleted;
	}

	public void setDeleted(int deleted) {
		this.deleted = deleted;
	}

	public int getUpdateCount() {
		return updateCount;
	}

	public void setUpdateCount(int updateCount) {
		this.updateCount = updateCount;
	}

	public Date getUpdateDateTime() {
		return updateDateTime;
	}

	public void setUpdateDateTime(Date updateDateTime) {
		this.updateDateTime = updateDateTime;
	}

	public Long getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Long updateUser) {
		this.updateUser = updateUser;
	}
	
}
