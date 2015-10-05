package com.capspay.dto.setup;

import java.io.Serializable;
import java.math.BigDecimal;
import java.math.BigInteger;
import java.util.Date;

public class ContractUnionScheduleDto implements Serializable {

	private static final long serialVersionUID = -8664018879247887663L;
	
	private BigInteger contractUnionScheduleId;
	private BigInteger contractUnionId;
	private String scheduleCode;
	private String scheduleName;
	private String description;
	private BigDecimal minimumCallHours;
	private BigDecimal guaranteeHours;
	private int guaranteeDays;
	private BigDecimal distantGuaranteeHours;
	private int distantGuaranteeDays;
	private int isExemptInd;
	private int isOnCallInd;
	private int isWeeklyOT;
	private int isPayProdFee;
	private int isPayShortWeekStudio;
	private int isOnCallPaySameAsNonExempt;
	private int isPayGoldOTOnly;
	private int isOnCallPayMealPenalty;
	private int isOnCallPayNP;
	private int isOnCallPayRV;
	private int isOnCallPayLD;
	private String timeCardType;
	private int isWaive2Of150;
	private BigDecimal hourlyOTRateCap;
	private BigDecimal maximumMultiplierWhenOTCapReached;
	private BigDecimal premiumCapForDay6;
	private BigDecimal premiumCapForDay7;
	private BigDecimal weeklyCap;
	private BigDecimal maximumBasicHourlyRate;
	private String sumToTotal;
	private BigDecimal goldTimePaidGap;
	private BigDecimal goldTimeUnPaidGap;
	private int isUseScaleOTRate;
	private int isHideGuaranteeHours;
	private int isPayAtScaleRate;
	private int isVenueHighTime;
	private int isVenueRiggingTime;
	private int isVenueConstTime;
	private int isVenueLoadingTime;
	private int isVenueMaintCostCodeTime;
	private String VenueMaintCostCodeValue;
	private int isSet200After8Hours150x;
	private int isPaySecondMeal;
	private int isPayWeeklyUnWorkedHoursAt1x;
	private int isAutoApplyWrapGrace;
	private int isSupressDailyGuaranteeForWeekly;
	private int isDisplayMPMessage;
	private int isSuppressMPWaivedMessage;
	private int isStayOnDay7UntilBreak;
	private int isOneIdleDayBreaksWeek;
	private int isVenueJobTitleDaySplit;
	private int isDisallowPayHourlyOnTimeCard;
	private int isDisallowPayDailyOnTimeCard;
	private int isDisallowPayWeeklyOnTimeCard;
	private int isDisallowPayHourlyGuaranteesOnTimeCard;
	private int isHideDriveTime;
	private int deleted;
	private int updateCount;
	private Date updateDateTime;
	private Long updateUser;
	
	
	public BigInteger getContractUnionScheduleId() {
		return contractUnionScheduleId;
	}
	public void setContractUnionScheduleId(BigInteger contractUnionScheduleId) {
		this.contractUnionScheduleId = contractUnionScheduleId;
	}
	public BigInteger getContractUnionId() {
		return contractUnionId;
	}
	public void setContractUnionId(BigInteger contractUnionId) {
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
		this.distantGuaranteeHours = distantGuaranteeHours;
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
	
	public int getIsUseScaleOTRate() {
		return isUseScaleOTRate;
	}
	public void setIsUseScaleOTRate(int isUseScaleOTRate) {
		this.isUseScaleOTRate = isUseScaleOTRate;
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
	public String getVenueMaintCostCodeValue() {
		return VenueMaintCostCodeValue;
	}
	public void setVenueMaintCostCodeValue(String venueMaintCostCodeValue) {
		VenueMaintCostCodeValue = venueMaintCostCodeValue;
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
