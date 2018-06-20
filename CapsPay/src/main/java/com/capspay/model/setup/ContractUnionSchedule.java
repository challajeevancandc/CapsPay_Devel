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
@Table(name = "Hg_Schedule")
public class ContractUnionSchedule implements Serializable {

	private static final long serialVersionUID = 6556283319135110639L;

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Schedule_Id")
	private Integer contractUnionScheduleId;

	@Column(name = "Union_Contract_Id")
	private Integer contractUnionId;

	@Column(name = "Schedule_Code")
	private String scheduleCode;

	@Column(name = "Schedule_Name")
	private String scheduleName;

	@Column(name = "Description")
	private String description;

	@Column(name = "Min_Call_Hrs", precision = 9, scale = 2)
	private BigDecimal minimumCallHours;

	@Column(name = "Guarantee_Hrs", precision = 9, scale = 2)
	private BigDecimal guaranteeHours;

	@Column(name = "Guarantee_Days")
	private Integer guaranteeDays;

	@Column(name = "Distant_Guarantee_Hrs", precision = 9, scale = 2)
	private BigDecimal distantGuaranteeHours;

	@Column(name = "Distant_Guarantee_Days")
	private Integer distantGuaranteeDays;

	@Column(name = "Is_Exempt_Ind")
	private Integer isExemptInd;

	@Column(name = "Is_On_Call_Ind")
	private Integer isOnCallInd;

	@Column(name = "Is_Weekly_Ot")
	private Integer isWeeklyOT;

	@Column(name = "Is_Pay_Prod_Fee")
	private Integer isPayProdFee;

	@Column(name = "Is_Pay_Short_Week_Studio")
	private Integer isPayShortWeekStudio;

	@Column(name = "Is_On_Call_Pay_Same_As_Non_Exempt")
	private Integer isOnCallPaySameAsNonExempt;

	@Column(name = "Is_On_Call_Pay_Gold_Ot_Only")
	private Integer isPayGoldOTOnly;

	@Column(name = "Is_On_Call_Pay_Mp")
	private Integer isOnCallPayMealPenalty;

	@Column(name = "Is_On_Call_Pay_Np")
	private Integer isOnCallPayNP;

	@Column(name = "Is_On_Call_Pay_Rv")
	private Integer isOnCallPayRV;

	@Column(name = "Is_On_Call_Pay_Ld")
	private Integer isOnCallPayLD;

	@Column(name = "Timecard_Type_Id")
	private Integer timeCardTypeId;

	@Column(name = "Is_Waive_2_Of_150")
	private Integer isWaive2Of150;

	@Column(name = "Ot_Hourly_Cap", precision = 20, scale = 6)
	private BigDecimal hourlyOTRateCap;

	@Column(name = "Max_Mult_When_Ot_Cap_Reached", precision = 4, scale = 2)
	private BigDecimal maximumMultiplierWhenOTCapReached;

	@Column(name = "Prem_Cap_Day_6", precision = 9, scale = 2)
	private BigDecimal premiumCapForDay6;

	@Column(name = "Prem_Cap_Day_7", precision = 9, scale = 2)
	private BigDecimal premiumCapForDay7;

	@Column(name = "Weekly_Cap", precision = 9, scale = 2)
	private BigDecimal weeklyCap;

	@Column(name = "Max_Basic_Hourly_Rate", precision = 20, scale = 6)
	private BigDecimal maximumBasicHourlyRate;

	@Column(name = "Sum_To_Total")
	private String sumToTotal = "";

	@Column(name = "Gold_Time_Paid_Gap_Interval", precision = 9, scale = 2)
	private BigDecimal goldTimePaidGap;

	@Column(name = "Gold_Time_Unpaid_Gap_Interval", precision = 9, scale = 2)
	private BigDecimal goldTimeUnPaidGap;

	@Column(name = "Is_Scale_Ot_Ind")
	private Integer isUseScaleOTRate;

	@Column(name = "Is_Hide_Guarantee_Hrs")
	private Integer isHideGuaranteeHours;

	@Column(name = "Is_Pay_At_Scale_Rate")
	private Integer isPayAtScaleRate;

	@Column(name = "Is_Venue_High_Time")
	private Integer isVenueHighTime;

	@Column(name = "Is_Venue_Rigging_Time")
	private Integer isVenueRiggingTime;

	@Column(name = "Is_Venue_Const_Time")
	private Integer isVenueConstTime;

	@Column(name = "Is_Venue_Loading_Time")
	private Integer isVenueLoadingTime;

	@Column(name = "Is_Venue_Maint_Costcode_Time")
	private Integer isVenueMaintCostCodeTime;

	@Column(name = "Venue_Maint_Costcode_Value")
	private String venueMaintCostCodeValue;

	@Column(name = "Is_2X_After_8Hrs_1_Pnt_5X")
	private Integer isSet200After8Hours150x;

	@Column(name = "Is_Pay_2Nd_Meal")
	private Integer isPaySecondMeal;

	@Column(name = "Is_Pay_Wkly_Unworked_Hrs_At_1X")
	private Integer isPayWeeklyUnWorkedHoursAt1x;

	@Column(name = "Is_Auto_Apply_Wrap_Grace")
	private Integer isAutoApplyWrapGrace;

	@Column(name = "Is_Suppress_Daily_Guar_For_Wkly")
	private Integer isSupressDailyGuaranteeForWeekly;

	@Column(name = "Is_Display_Mp_Msg")
	private Integer isDisplayMPMessage;

	@Column(name = "Is_Suppress_Mp_Waived_Msg")
	private Integer isSuppressMPWaivedMessage;

	@Column(name = "Is_Stay_On_Day7_Until_Break")
	private Integer isStayOnDay7UntilBreak;

	@Column(name = "Is_One_Idle_Breaks_Wk")
	private Integer isOneIdleDayBreaksWeek;

	@Column(name = "Is_Venue_Job_Title_Day_Split")
	private Integer isVenueJobTitleDaySplit;

	@Column(name = "Is_Disallow_Pay_Hourly")
	private Integer isDisallowPayHourlyOnTimeCard;

	@Column(name = "Is_Disallow_Pay_Daily")
	private Integer isDisallowPayDailyOnTimeCard;

	@Column(name = "Is_Disallow_Pay_Weekly")
	private Integer isDisallowPayWeeklyOnTimeCard;

	@Column(name = "Is_Disallow_Hourly_Guarantee")
	private Integer isDisallowPayHourlyGuaranteesOnTimeCard;

	@Column(name = "Is_Hide_Drive_Time")
	private Integer isHideDriveTime;
	
	@Column(name = "Is_Show_Daily_Rate")
	private Integer isShowDailyRate;
	
	@Column(name = "Is_Hide_Unpaid_Travel")
	private Integer isHideUnpaidTravel;

	@Column(name = "Is_Deleted")
	private Integer deleted;

	@Column(name = "Update_Count")
	private Integer updateCount;

	@Column(name = "Updated_On")
	private Date updateDatetime;

	@Column(name = "Updated_By")
	private Integer updateUser;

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

	public Integer getTimeCardTypeId() {
		return timeCardTypeId;
	}

	public void setTimeCardTypeId(Integer timeCardTypeId) {
		this.timeCardTypeId = timeCardTypeId;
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

	public void setIsDisallowPayHourlyOnTimeCard(
			Integer isDisallowPayHourlyOnTimeCard) {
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

	public Integer getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Integer updateUser) {
		this.updateUser = updateUser;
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