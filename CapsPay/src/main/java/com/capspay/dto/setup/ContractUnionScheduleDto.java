package com.capspay.dto.setup;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.Date;

public class ContractUnionScheduleDto implements Serializable {

	private static final long serialVersionUID = -8664018879247887663L;

	private Integer contractUnionScheduleId;
	private Integer contractUnionId;
	private String scheduleCode;
	private String scheduleName;
	private String description;
	private BigDecimal minimumCallHours;
	private BigDecimal guaranteeHours;
	private Integer guaranteeDays;
	private BigDecimal distantGuaranteeHours;
	private Integer distantGuaranteeDays;
	private Integer isExemptInd;
	private Integer isOnCallInd;
	private Integer isWeeklyOT;
	private Integer isPayProdFee;
	private Integer isPayShortWeekStudio;
	private Integer isOnCallPaySameAsNonExempt;
	private Integer isPayGoldOTOnly;
	private Integer isOnCallPayMealPenalty;
	private Integer isOnCallPayNP;
	private Integer isOnCallPayRV;
	private Integer isOnCallPayLD;
	private String timeCardType;
	private Integer isWaive2Of150;
	private BigDecimal hourlyOTRateCap;
	private BigDecimal maximumMultiplierWhenOTCapReached;
	private BigDecimal premiumCapForDay6;
	private BigDecimal premiumCapForDay7;
	private BigDecimal weeklyCap;
	private BigDecimal maximumBasicHourlyRate;
	private String sumToTotal;
	private BigDecimal goldTimePaidGap;
	private BigDecimal goldTimeUnPaidGap;
	private Integer isUseScaleOTRate;
	private Integer isHideGuaranteeHours;
	private Integer isPayAtScaleRate;
	private Integer isVenueHighTime;
	private Integer isVenueRiggingTime;
	private Integer isVenueConstTime;
	private Integer isVenueLoadingTime;
	private Integer isVenueMaintCostCodeTime;
	private String venueMaintCostCodeValue;
	private Integer isSet200After8Hours150x;
	private Integer isPaySecondMeal;
	private Integer isPayWeeklyUnWorkedHoursAt1x;
	private Integer isAutoApplyWrapGrace;
	private Integer isSupressDailyGuaranteeForWeekly;
	private Integer isDisplayMPMessage;
	private Integer isSuppressMPWaivedMessage;
	private Integer isStayOnDay7UntilBreak;
	private Integer isOneIdleDayBreaksWeek;
	private Integer isVenueJobTitleDaySplit;
	private Integer isDisallowPayHourlyOnTimeCard;
	private Integer isDisallowPayDailyOnTimeCard;
	private Integer isDisallowPayWeeklyOnTimeCard;
	private Integer isDisallowPayHourlyGuaranteesOnTimeCard;
	private Integer isHideDriveTime;
	private Integer isShowDailyRate;
	private Integer deleted;
	private Integer updateCount;
	private Date updateDatetime;
	private Integer updateUser;
	private String message = "";
	private String userId;
	private Integer timeCardTypeId;
	private Integer isHideUnpaidTravel;

	public Integer getContractUnionScheduleId() {
		return contractUnionScheduleId;
	}

	public void setContractUnionScheduleId(Integer contractUnionScheduleId) {
		this.contractUnionScheduleId = contractUnionScheduleId;
	}

	public Integer getContractUnionId() {
		return contractUnionId;
	}

	public void setContractUnionId(Integer contractUnionId) {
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

	public void setMaximumMultiplierWhenOTCapReached(BigDecimal maximumMultiplierWhenOTCapReached) {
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

	public void setIsSupressDailyGuaranteeForWeekly(Integer isSupressDailyGuaranteeForWeekly) {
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

	public void setUpdateDatetime(Date updateDatetime) {
		this.updateDatetime = updateDatetime;
	}

	public Integer getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Integer updateUser) {
		this.updateUser = updateUser;
	}

	public String getMessage() {
		return message;
	}

	public void setMessage(String message) {
		this.message = message;
	}

	public String getUserId() {
		return userId;
	}

	public void setUserId(String userId) {
		this.userId = userId;
	}

	public Integer getTimeCardTypeId() {
		return timeCardTypeId;
	}

	public void setTimeCardTypeId(Integer timeCardTypeId) {
		this.timeCardTypeId = timeCardTypeId;
	}

	public Integer getIsShowDailyRate() {
		return isShowDailyRate;
	}

	public void setIsShowDailyRate(Integer isShowDailyRate) {
		this.isShowDailyRate = isShowDailyRate;
	}

	public Integer getIsHideUnpaidTravel() {
		return isHideUnpaidTravel;
	}

	public void setIsHideUnpaidTravel(Integer isHideUnpaidTravel) {
		this.isHideUnpaidTravel = isHideUnpaidTravel;
	}

}