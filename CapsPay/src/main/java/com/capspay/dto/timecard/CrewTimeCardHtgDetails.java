package com.capspay.dto.timecard;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.Date;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import com.capspay.dto.combo.HireLocationComboDto;
import com.capspay.dto.htg.HtgCdRule;
import com.capspay.dto.htg.HtgCodRule;
import com.capspay.dto.htg.HtgMpRule;
import com.capspay.dto.htg.HtgNpRule;
import com.capspay.dto.htg.HtgOtPremiumMultiplierDto;
import com.capspay.dto.htg.HtgOtRule;
import com.capspay.dto.htg.HtgRvRule;
import com.capspay.dto.htg.HtgSohRule;

public class CrewTimeCardHtgDetails implements Serializable {

	private static final long serialVersionUID = -7238174137410862629L;

	private int isCommercialCard;

	// Contract
	private String contractName;
	private int timeRoundingPunchMinutes;
	private int timeRoundingDayMinutes;
	private int otRoundingMinutes;
	private int isGoldTimeSupported;
	private int isConsecutiveDayFromPreviousWeek;
	private int isSundayDay7;
	private BigDecimal travelMaxHours = BigDecimal.ZERO;
	private BigDecimal travelMinHours = BigDecimal.ZERO;
	private int isHalfDayAllowed;
	private int isNdbAllowed;
	private int isDoesNotRequireHireLoacation;
	private int isNonUnion;
	private int isForcePremOtBasedOn10;
	private int isSameBumpOnPremiumDays;
	private int isHideDriveTime;
	
	private int unionLocalId;

	// Schedule
	private int unionContractId;
	private int scheduleId;
	private int isExemptIndicator;
	private int isWeeklyOt; // Used for SAG
	private int isOneIdleDayBreakWeek;
	private int isPayProdFee;
	private int isDisAllowPayHourly;
	private int isDisAllowPayDaily;
	private int isDisAllowPayWeekly;
	private int isDisAllowPayHourlyGuarantee;
	private int isShowDailyRate;
	private BigDecimal hourlyOtCap;
	private BigDecimal hourlyOtRate;
	

	private int isAllowBelowScaleRate;

	// Schedule occupation
	private int scheduleOccupationId;
	private BigDecimal hourlyScaleRate = BigDecimal.ZERO;
	private BigDecimal hourlyScaleOtRate = BigDecimal.ZERO;

	private BigDecimal distantScaleRate = BigDecimal.ZERO;
	private BigDecimal distantScheduleScaleRate = BigDecimal.ZERO;
	private BigDecimal distantScheduleScaleOtRate = BigDecimal.ZERO;
	private BigDecimal prodFee = BigDecimal.ZERO;
	private BigDecimal distantProdFee = BigDecimal.ZERO;
	private BigDecimal benefitHourlyScaleRate = BigDecimal.ZERO;
	private String prodFeeUnits;
	private BigDecimal maxBasicHourlyRate = BigDecimal.ZERO;

	// For On call contracts
	private int isOnCallIndicator;
	private int isOnCallPaySameAsNonExempt;
	private int isPayGoldOTOnly;
	private int isOnCallPayMp;
	private int isOnCallPayNp;
	private int isOnCallPayRv;
	private int isOnCallPayLd;
	private String sumToTotal;
	private int isScaleOtIndicator;
	private int isOnCallPayGoldOtOnly;
	private int isAllowPartialWeek;
	private int isPayAtScaleRate;

	// Minimum Call Setup
	private BigDecimal minimumCallHours = BigDecimal.ZERO;

	private BigDecimal stateMinimumCallHours = BigDecimal.ZERO;
	private BigDecimal rpvMinCallHours = BigDecimal.ZERO;
	private BigDecimal rpvMinCallMultiplier = BigDecimal.ZERO;

	// Contract - union - scale rate
	private BigDecimal scaleRate = BigDecimal.ZERO;

	// Minimum wages
	private BigDecimal minimumWage = BigDecimal.ZERO;

	// Previous Week details
	private BigDecimal previousWeekHours = BigDecimal.ZERO;
	private BigDecimal previous1xWeekHours = BigDecimal.ZERO;
	private BigDecimal previous1xWeekWorkHours = BigDecimal.ZERO;
	private BigDecimal previousWeekWorkHours = BigDecimal.ZERO;


	// Batch Level settings
	private int isBatchWaiveMp;

	// From Current Time card
	// private BigDecimal guaranteeHours = BigDecimal.ZERO;
	private BigDecimal previousDayTimeOut = BigDecimal.ZERO;
	private String rateUnit;
	private String timecardType;
	private int timecardTypeId;

	// Client
	private int payPremiumOtType;
	private int isIgnorePremiumOt;
	
	// Batch
	private int isAllowWalkingMeal = 0;

	private BigDecimal dailyGuaranteeHours = BigDecimal.ZERO;
	private BigDecimal dailyMinCall = BigDecimal.ZERO;
	private BigDecimal otHourlyCap = BigDecimal.ZERO;

	// For Day & Weekly calculation
	private BigDecimal totalActualHours = BigDecimal.ZERO;
	private BigDecimal totalOneXHours = BigDecimal.ZERO;
	private BigDecimal totalHours = BigDecimal.ZERO;
	private BigDecimal workedHours = BigDecimal.ZERO;
	private BigDecimal totalWeeklyHours = BigDecimal.ZERO;
	private BigDecimal totalWeeklyWorkedHours = BigDecimal.ZERO;
	private BigDecimal totalMealHours = BigDecimal.ZERO;
	private BigDecimal totalElapsedHours = BigDecimal.ZERO;
	private BigDecimal totalProdFee = BigDecimal.ZERO;
	
	private BigDecimal totalWeeklyGaurHours = BigDecimal.ZERO;  // Applies to only Weeky timecards
	private BigDecimal totalWeeklyGaurGross = BigDecimal.ZERO;  // Applies to only Weeky timecards
	private int isPaidFullWeek = 0;
	
	private int hasPriorTcHours = 0;

	// Used for RV & NP calculation
	private BigDecimal workStartTime = BigDecimal.ZERO;
	private BigDecimal workEndTime = BigDecimal.ZERO;
	private BigDecimal hourlyBumpRate = BigDecimal.ZERO;
	private int isCodChange;

	private BigDecimal previousDayMultiplier = BigDecimal.ZERO;
	private BigDecimal previousDayRate = BigDecimal.ZERO;
	private BigDecimal previousGross = BigDecimal.ZERO;

	private int prevDistantDays;
	private int isFirstWeek;
	private int isPreviousDayIdle;

	private int idleDays = 0;
	private int consecutiveIdleDays = 0;

	private int firstDayToCount = -1;

	private String weekType = "LOCAL";

	private int resetWorkWeekForIdleDays = 0;

	// Project related data
	private Integer projectSpecialRuleId;
	private String projectSpecialRule;
	private String budgetId;
	private String budgetType;
	private Integer projectCategoryId;
	private String projectCategory;

	private int daysInWeek = 7;
	private int numberOfDaysWorked = 0;
	private int isSickTimeAccrual;

	private BigDecimal workWeekHours;

	private BigDecimal cdPayHours = BigDecimal.ZERO;

	private Map<String, HtgMpRule> mpRules = new HashMap<String, HtgMpRule>();
	private Map<String, HtgNpRule> npRules = new HashMap<String, HtgNpRule>();
	private Map<String, HtgRvRule> rvRules = new HashMap<String, HtgRvRule>();
	private Map<String, HtgCodRule> codRules = new HashMap<String, HtgCodRule>();
	private Map<String, HtgCodRule> codNextDayRules = new HashMap<String, HtgCodRule>();
	private Map<String, HtgOtRule> otRules = new HashMap<String, HtgOtRule>();
	private Map<String, HtgCdRule> cdRules = new HashMap<String, HtgCdRule>();

	private Map<String, HtgOtRule> otRuleByCd = new HashMap<String, HtgOtRule>();

	// OT details
	private List<HtgOtPremiumMultiplierDto> otPremiumMultiplierList = new ArrayList<HtgOtPremiumMultiplierDto>();
	
	//Soh Rules
	private Map<String, HtgSohRule> sohRules = new HashMap<String, HtgSohRule>();
	
	private int isOnProducerWeek = 0;
	
	private BigDecimal weeklyDuration = BigDecimal.ZERO;
	
	private boolean isWeeklyBandApplied;
	
	private Date prevWorkDate;
	
	private int consecutiveDayNum;
	
	private Integer isAtScale;
	
	private Integer totalWeeklyMPs=0;

	private Integer contractId;

	private BigDecimal guaranteeHrs = BigDecimal.ZERO;
	private int guaranteeDays;

	private List<Map<String,String>> holidayDates;
	private List<Map<String,Object>> projectSpecialRuleList;

	public int getIsCommercialCard() {
		return isCommercialCard;
	}

	public void setIsCommercialCard(int isCommercialCard) {
		this.isCommercialCard = isCommercialCard;
	}

	public String getContractName() {
		return contractName;
	}

	public void setContractName(String contractName) {
		this.contractName = contractName;
	}

	public int getTimeRoundingPunchMinutes() {
		return timeRoundingPunchMinutes;
	}

	public void setTimeRoundingPunchMinutes(int timeRoundingPunchMinutes) {
		this.timeRoundingPunchMinutes = timeRoundingPunchMinutes;
	}

	public int getTimeRoundingDayMinutes() {
		return timeRoundingDayMinutes;
	}

	public void setTimeRoundingDayMinutes(int timeRoundingDayMinutes) {
		this.timeRoundingDayMinutes = timeRoundingDayMinutes;
	}

	public int getOtRoundingMinutes() {
		return otRoundingMinutes;
	}

	public void setOtRoundingMinutes(int otRoundingMinutes) {
		this.otRoundingMinutes = otRoundingMinutes;
	}

	public int getIsGoldTimeSupported() {
		return isGoldTimeSupported;
	}

	public void setIsGoldTimeSupported(int isGoldTimeSupported) {
		this.isGoldTimeSupported = isGoldTimeSupported;
	}

	public int getIsConsecutiveDayFromPreviousWeek() {
		return isConsecutiveDayFromPreviousWeek;
	}

	public void setIsConsecutiveDayFromPreviousWeek(int isConsecutiveDayFromPreviousWeek) {
		this.isConsecutiveDayFromPreviousWeek = isConsecutiveDayFromPreviousWeek;
	}

	public int getIsSundayDay7() {
		return isSundayDay7;
	}

	public void setIsSundayDay7(int isSundayDay7) {
		this.isSundayDay7 = isSundayDay7;
	}

	public BigDecimal getTravelMaxHours() {
		return travelMaxHours;
	}

	public void setTravelMaxHours(BigDecimal travelMaxHours) {
		this.travelMaxHours = travelMaxHours;
	}

	public BigDecimal getTravelMinHours() {
		return travelMinHours;
	}

	public void setTravelMinHours(BigDecimal travelMinHours) {
		this.travelMinHours = travelMinHours;
	}

	public int getIsHalfDayAllowed() {
		return isHalfDayAllowed;
	}

	public void setIsHalfDayAllowed(int isHalfDayAllowed) {
		this.isHalfDayAllowed = isHalfDayAllowed;
	}

	public int getIsNdbAllowed() {
		return isNdbAllowed;
	}

	public void setIsNdbAllowed(int isNdbAllowed) {
		this.isNdbAllowed = isNdbAllowed;
	}

	public int getIsDoesNotRequireHireLoacation() {
		return isDoesNotRequireHireLoacation;
	}

	public void setIsDoesNotRequireHireLoacation(int isDoesNotRequireHireLoacation) {
		this.isDoesNotRequireHireLoacation = isDoesNotRequireHireLoacation;
	}

	public int getIsNonUnion() {
		return isNonUnion;
	}

	public void setIsNonUnion(int isNonUnion) {
		this.isNonUnion = isNonUnion;
	}

	public int getIsForcePremOtBasedOn10() {
		return isForcePremOtBasedOn10;
	}

	public void setIsForcePremOtBasedOn10(int isForcePremOtBasedOn10) {
		this.isForcePremOtBasedOn10 = isForcePremOtBasedOn10;
	}

	public int getIsSameBumpOnPremiumDays() {
		return isSameBumpOnPremiumDays;
	}

	public void setIsSameBumpOnPremiumDays(int isSameBumpOnPremiumDays) {
		this.isSameBumpOnPremiumDays = isSameBumpOnPremiumDays;
	}

	public int getUnionContractId() {
		return unionContractId;
	}

	public void setUnionContractId(int unionContractId) {
		this.unionContractId = unionContractId;
	}

	public int getScheduleId() {
		return scheduleId;
	}

	public void setScheduleId(int scheduleId) {
		this.scheduleId = scheduleId;
	}

	public int getIsExemptIndicator() {
		return isExemptIndicator;
	}

	public void setIsExemptIndicator(int isExemptIndicator) {
		this.isExemptIndicator = isExemptIndicator;
	}

	public int getIsWeeklyOt() {
		return isWeeklyOt;
	}

	public void setIsWeeklyOt(int isWeeklyOt) {
		this.isWeeklyOt = isWeeklyOt;
	}

	public int getIsOneIdleDayBreakWeek() {
		return isOneIdleDayBreakWeek;
	}

	public void setIsOneIdleDayBreakWeek(int isOneIdleDayBreakWeek) {
		this.isOneIdleDayBreakWeek = isOneIdleDayBreakWeek;
	}

	public int getIsPayProdFee() {
		return isPayProdFee;
	}

	public void setIsPayProdFee(int isPayProdFee) {
		this.isPayProdFee = isPayProdFee;
	}

	public int getIsDisAllowPayHourly() {
		return isDisAllowPayHourly;
	}

	public void setIsDisAllowPayHourly(int isDisAllowPayHourly) {
		this.isDisAllowPayHourly = isDisAllowPayHourly;
	}

	public int getIsDisAllowPayDaily() {
		return isDisAllowPayDaily;
	}

	public void setIsDisAllowPayDaily(int isDisAllowPayDaily) {
		this.isDisAllowPayDaily = isDisAllowPayDaily;
	}

	public int getIsDisAllowPayWeekly() {
		return isDisAllowPayWeekly;
	}

	public void setIsDisAllowPayWeekly(int isDisAllowPayWeekly) {
		this.isDisAllowPayWeekly = isDisAllowPayWeekly;
	}

	public int getIsDisAllowPayHourlyGuarantee() {
		return isDisAllowPayHourlyGuarantee;
	}

	public void setIsDisAllowPayHourlyGuarantee(int isDisAllowPayHourlyGuarantee) {
		this.isDisAllowPayHourlyGuarantee = isDisAllowPayHourlyGuarantee;
	}

	public BigDecimal getHourlyOtCap() {
		return hourlyOtCap;
	}

	public void setHourlyOtCap(BigDecimal hourlyOtCap) {
		this.hourlyOtCap = hourlyOtCap;
	}

	public BigDecimal getHourlyOtRate() {
		return hourlyOtRate;
	}

	public void setHourlyOtRate(BigDecimal hourlyOtRate) {
		this.hourlyOtRate = hourlyOtRate;
	}

	public int getIsAllowBelowScaleRate() {
		return isAllowBelowScaleRate;
	}

	public void setIsAllowBelowScaleRate(int isAllowBelowScaleRate) {
		this.isAllowBelowScaleRate = isAllowBelowScaleRate;
	}

	public int getScheduleOccupationId() {
		return scheduleOccupationId;
	}

	public void setScheduleOccupationId(int scheduleOccupationId) {
		this.scheduleOccupationId = scheduleOccupationId;
	}

	public BigDecimal getHourlyScaleRate() {
		return hourlyScaleRate;
	}

	public void setHourlyScaleRate(BigDecimal hourlyScaleRate) {
		this.hourlyScaleRate = hourlyScaleRate;
	}

	public BigDecimal getHourlyScaleOtRate() {
		return hourlyScaleOtRate;
	}

	public void setHourlyScaleOtRate(BigDecimal hourlyScaleOtRate) {
		this.hourlyScaleOtRate = hourlyScaleOtRate;
	}

	public BigDecimal getDistantScaleRate() {
		return distantScaleRate;
	}

	public void setDistantScaleRate(BigDecimal distantScaleRate) {
		this.distantScaleRate = distantScaleRate;
	}

	public BigDecimal getDistantScheduleScaleRate() {
		return distantScheduleScaleRate;
	}

	public void setDistantScheduleScaleRate(BigDecimal distantScheduleScaleRate) {
		this.distantScheduleScaleRate = distantScheduleScaleRate;
	}

	public BigDecimal getDistantScheduleScaleOtRate() {
		return distantScheduleScaleOtRate;
	}

	public void setDistantScheduleScaleOtRate(BigDecimal distantScheduleScaleOtRate) {
		this.distantScheduleScaleOtRate = distantScheduleScaleOtRate;
	}

	public BigDecimal getProdFee() {
		return prodFee;
	}

	public void setProdFee(BigDecimal prodFee) {
		this.prodFee = prodFee;
	}

	public BigDecimal getDistantProdFee() {
		return distantProdFee;
	}

	public void setDistantProdFee(BigDecimal distantProdFee) {
		this.distantProdFee = distantProdFee;
	}

	public BigDecimal getBenefitHourlyScaleRate() {
		return benefitHourlyScaleRate;
	}

	public void setBenefitHourlyScaleRate(BigDecimal benefitHourlyScaleRate) {
		this.benefitHourlyScaleRate = benefitHourlyScaleRate;
	}

	public String getProdFeeUnits() {
		return prodFeeUnits;
	}

	public void setProdFeeUnits(String prodFeeUnits) {
		this.prodFeeUnits = prodFeeUnits;
	}

	public BigDecimal getMaxBasicHourlyRate() {
		return maxBasicHourlyRate;
	}

	public void setMaxBasicHourlyRate(BigDecimal maxBasicHourlyRate) {
		this.maxBasicHourlyRate = maxBasicHourlyRate;
	}

	public int getIsOnCallIndicator() {
		return isOnCallIndicator;
	}

	public void setIsOnCallIndicator(int isOnCallIndicator) {
		this.isOnCallIndicator = isOnCallIndicator;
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

	public int getIsOnCallPayMp() {
		return isOnCallPayMp;
	}

	public void setIsOnCallPayMp(int isOnCallPayMp) {
		this.isOnCallPayMp = isOnCallPayMp;
	}

	public int getIsOnCallPayNp() {
		return isOnCallPayNp;
	}

	public void setIsOnCallPayNp(int isOnCallPayNp) {
		this.isOnCallPayNp = isOnCallPayNp;
	}

	public int getIsOnCallPayRv() {
		return isOnCallPayRv;
	}

	public void setIsOnCallPayRv(int isOnCallPayRv) {
		this.isOnCallPayRv = isOnCallPayRv;
	}

	public int getIsOnCallPayLd() {
		return isOnCallPayLd;
	}

	public void setIsOnCallPayLd(int isOnCallPayLd) {
		this.isOnCallPayLd = isOnCallPayLd;
	}

	public String getSumToTotal() {
		return sumToTotal;
	}

	public void setSumToTotal(String sumToTotal) {
		this.sumToTotal = sumToTotal;
	}

	public int getIsScaleOtIndicator() {
		return isScaleOtIndicator;
	}

	public void setIsScaleOtIndicator(int isScaleOtIndicator) {
		this.isScaleOtIndicator = isScaleOtIndicator;
	}

	public int getIsOnCallPayGoldOtOnly() {
		return isOnCallPayGoldOtOnly;
	}

	public void setIsOnCallPayGoldOtOnly(int isOnCallPayGoldOtOnly) {
		this.isOnCallPayGoldOtOnly = isOnCallPayGoldOtOnly;
	}

	public int getIsAllowPartialWeek() {
		return isAllowPartialWeek;
	}

	public void setIsAllowPartialWeek(int isAllowPartialWeek) {
		this.isAllowPartialWeek = isAllowPartialWeek;
	}

	public int getIsPayAtScaleRate() {
		return isPayAtScaleRate;
	}

	public void setIsPayAtScaleRate(int isPayAtScaleRate) {
		this.isPayAtScaleRate = isPayAtScaleRate;
	}

	public BigDecimal getMinimumCallHours() {
		return minimumCallHours;
	}

	public void setMinimumCallHours(BigDecimal minimumCallHours) {
		this.minimumCallHours = minimumCallHours;
	}

	public BigDecimal getStateMinimumCallHours() {
		return stateMinimumCallHours;
	}

	public void setStateMinimumCallHours(BigDecimal stateMinimumCallHours) {
		this.stateMinimumCallHours = stateMinimumCallHours;
	}

	public BigDecimal getRpvMinCallHours() {
		return rpvMinCallHours;
	}

	public void setRpvMinCallHours(BigDecimal rpvMinCallHours) {
		this.rpvMinCallHours = rpvMinCallHours;
	}

	public BigDecimal getRpvMinCallMultiplier() {
		return rpvMinCallMultiplier;
	}

	public void setRpvMinCallMultiplier(BigDecimal rpvMinCallMultiplier) {
		this.rpvMinCallMultiplier = rpvMinCallMultiplier;
	}

	public BigDecimal getScaleRate() {
		return scaleRate;
	}

	public void setScaleRate(BigDecimal scaleRate) {
		this.scaleRate = scaleRate;
	}

	public BigDecimal getMinimumWage() {
		return minimumWage;
	}

	public void setMinimumWage(BigDecimal minimumWage) {
		this.minimumWage = minimumWage;
	}

	public BigDecimal getPreviousWeekHours() {
		return previousWeekHours;
	}

	public void setPreviousWeekHours(BigDecimal previousWeekHours) {
		this.previousWeekHours = previousWeekHours;
	}

	public BigDecimal getPrevious1xWeekHours() {
		return previous1xWeekHours;
	}

	public void setPrevious1xWeekHours(BigDecimal previous1xWeekHours) {
		this.previous1xWeekHours = previous1xWeekHours;
	}

	public int getIsBatchWaiveMp() {
		return isBatchWaiveMp;
	}

	public void setIsBatchWaiveMp(int isBatchWaiveMp) {
		this.isBatchWaiveMp = isBatchWaiveMp;
	}

	public BigDecimal getPreviousDayTimeOut() {
		return previousDayTimeOut;
	}

	public void setPreviousDayTimeOut(BigDecimal previousDayTimeOut) {
		this.previousDayTimeOut = previousDayTimeOut;
	}

	public String getRateUnit() {
		return rateUnit;
	}

	public void setRateUnit(String rateUnit) {
		this.rateUnit = rateUnit;
	}

	public String getTimecardType() {
		return timecardType;
	}

	public void setTimecardType(String timecardType) {
		this.timecardType = timecardType;
	}

	public int getTimecardTypeId() {
		return timecardTypeId;
	}

	public void setTimecardTypeId(int timecardTypeId) {
		this.timecardTypeId = timecardTypeId;
	}

	public int getPayPremiumOtType() {
		return payPremiumOtType;
	}

	public void setPayPremiumOtType(int payPremiumOtType) {
		this.payPremiumOtType = payPremiumOtType;
	}

	public int getIsIgnorePremiumOt() {
		return isIgnorePremiumOt;
	}

	public void setIsIgnorePremiumOt(int isIgnorePremiumOt) {
		this.isIgnorePremiumOt = isIgnorePremiumOt;
	}

	public BigDecimal getDailyGuaranteeHours() {
		return dailyGuaranteeHours;
	}

	public void setDailyGuaranteeHours(BigDecimal dailyGuaranteeHours) {
		this.dailyGuaranteeHours = dailyGuaranteeHours;
	}

	public BigDecimal getDailyMinCall() {
		return dailyMinCall;
	}

	public void setDailyMinCall(BigDecimal dailyMinCall) {
		this.dailyMinCall = dailyMinCall;
	}

	public BigDecimal getOtHourlyCap() {
		return otHourlyCap;
	}

	public void setOtHourlyCap(BigDecimal otHourlyCap) {
		this.otHourlyCap = otHourlyCap;
	}

	public BigDecimal getTotalActualHours() {
		return totalActualHours;
	}

	public void setTotalActualHours(BigDecimal totalActualHours) {
		this.totalActualHours = totalActualHours;
	}

	public BigDecimal getTotalOneXHours() {
		return totalOneXHours;
	}

	public void setTotalOneXHours(BigDecimal totalOneXHours) {
		this.totalOneXHours = totalOneXHours;
	}

	public BigDecimal getTotalHours() {
		return totalHours;
	}

	public void setTotalHours(BigDecimal totalHours) {
		this.totalHours = totalHours;
	}

	public BigDecimal getWorkedHours() {
		return workedHours;
	}

	public void setWorkedHours(BigDecimal workedHours) {
		this.workedHours = workedHours;
	}

	public BigDecimal getTotalWeeklyHours() {
		return totalWeeklyHours;
	}

	public void setTotalWeeklyHours(BigDecimal totalWeeklyHours) {
		this.totalWeeklyHours = totalWeeklyHours;
	}

	public BigDecimal getTotalWeeklyWorkedHours() {
		return totalWeeklyWorkedHours;
	}

	public void setTotalWeeklyWorkedHours(BigDecimal totalWeeklyWorkedHours) {
		this.totalWeeklyWorkedHours = totalWeeklyWorkedHours;
	}

	public BigDecimal getTotalMealHours() {
		return totalMealHours;
	}

	public void setTotalMealHours(BigDecimal totalMealHours) {
		this.totalMealHours = totalMealHours;
	}

	public BigDecimal getTotalElapsedHours() {
		return totalElapsedHours;
	}

	public void setTotalElapsedHours(BigDecimal totalElapsedHours) {
		this.totalElapsedHours = totalElapsedHours;
	}

	public BigDecimal getWorkStartTime() {
		return workStartTime;
	}

	public void setWorkStartTime(BigDecimal workStartTime) {
		this.workStartTime = workStartTime;
	}

	public BigDecimal getWorkEndTime() {
		return workEndTime;
	}

	public void setWorkEndTime(BigDecimal workEndTime) {
		this.workEndTime = workEndTime;
	}

	public BigDecimal getHourlyBumpRate() {
		return hourlyBumpRate;
	}

	public void setHourlyBumpRate(BigDecimal hourlyBumpRate) {
		this.hourlyBumpRate = hourlyBumpRate;
	}

	public int getIsCodChange() {
		return isCodChange;
	}

	public void setIsCodChange(int isCodChange) {
		this.isCodChange = isCodChange;
	}

	public BigDecimal getPreviousDayMultiplier() {
		return previousDayMultiplier;
	}

	public void setPreviousDayMultiplier(BigDecimal previousDayMultiplier) {
		this.previousDayMultiplier = previousDayMultiplier;
	}

	public BigDecimal getPreviousDayRate() {
		return previousDayRate;
	}

	public void setPreviousDayRate(BigDecimal previousDayRate) {
		this.previousDayRate = previousDayRate;
	}

	public BigDecimal getPreviousGross() {
		return previousGross;
	}

	public void setPreviousGross(BigDecimal previousGross) {
		this.previousGross = previousGross;
	}

	public int getPrevDistantDays() {
		return prevDistantDays;
	}

	public void setPrevDistantDays(int prevDistantDays) {
		this.prevDistantDays = prevDistantDays;
	}

	public int getIsFirstWeek() {
		return isFirstWeek;
	}

	public void setIsFirstWeek(int isFirstWeek) {
		this.isFirstWeek = isFirstWeek;
	}

	public int getIsPreviousDayIdle() {
		return isPreviousDayIdle;
	}

	public void setIsPreviousDayIdle(int isPreviousDayIdle) {
		this.isPreviousDayIdle = isPreviousDayIdle;
	}

	public int getIdleDays() {
		return idleDays;
	}

	public void setIdleDays(int idleDays) {
		this.idleDays = idleDays;
	}

	public int getConsecutiveIdleDays() {
		return consecutiveIdleDays;
	}

	public void setConsecutiveIdleDays(int consecutiveIdleDays) {
		this.consecutiveIdleDays = consecutiveIdleDays;
	}

	public int getFirstDayToCount() {
		return firstDayToCount;
	}

	public void setFirstDayToCount(int firstDayToCount) {
		this.firstDayToCount = firstDayToCount;
	}

	public String getWeekType() {
		return weekType;
	}

	public void setWeekType(String weekType) {
		this.weekType = weekType;
	}

	public int getResetWorkWeekForIdleDays() {
		return resetWorkWeekForIdleDays;
	}

	public void setResetWorkWeekForIdleDays(int resetWorkWeekForIdleDays) {
		this.resetWorkWeekForIdleDays = resetWorkWeekForIdleDays;
	}

	public Integer getProjectSpecialRuleId() {
		return projectSpecialRuleId;
	}

	public void setProjectSpecialRuleId(Integer projectSpecialRuleId) {
		this.projectSpecialRuleId = projectSpecialRuleId;
	}

	public String getProjectSpecialRule() {
		return projectSpecialRule;
	}

	public void setProjectSpecialRule(String projectSpecialRule) {
		this.projectSpecialRule = projectSpecialRule;
	}

	public String getBudgetId() {
		return budgetId;
	}

	public void setBudgetId(String budgetId) {
		this.budgetId = budgetId;
	}

	public String getBudgetType() {
		return budgetType;
	}

	public void setBudgetType(String budgetType) {
		this.budgetType = budgetType;
	}

	public Integer getProjectCategoryId() {
		return projectCategoryId;
	}

	public void setProjectCategoryId(Integer projectCategoryId) {
		this.projectCategoryId = projectCategoryId;
	}

	public String getProjectCategory() {
		return projectCategory;
	}

	public void setProjectCategory(String projectCategory) {
		this.projectCategory = projectCategory;
	}

	public int getDaysInWeek() {
		return daysInWeek;
	}

	public void setDaysInWeek(int daysInWeek) {
		this.daysInWeek = daysInWeek;
	}

	public int getNumberOfDaysWorked() {
		return numberOfDaysWorked;
	}

	public void setNumberOfDaysWorked(int numberOfDaysWorked) {
		this.numberOfDaysWorked = numberOfDaysWorked;
	}

	public BigDecimal getWorkWeekHours() {
		return workWeekHours;
	}

	public void setWorkWeekHours(BigDecimal workWeekHours) {
		this.workWeekHours = workWeekHours;
	}

	public BigDecimal getCdPayHours() {
		return cdPayHours;
	}

	public void setCdPayHours(BigDecimal cdPayHours) {
		this.cdPayHours = cdPayHours;
	}

	public Map<String, HtgMpRule> getMpRules() {
		return mpRules;
	}

	public void setMpRules(Map<String, HtgMpRule> mpRules) {
		this.mpRules = mpRules;
	}

	public Map<String, HtgNpRule> getNpRules() {
		return npRules;
	}

	public void setNpRules(Map<String, HtgNpRule> npRules) {
		this.npRules = npRules;
	}

	public Map<String, HtgRvRule> getRvRules() {
		return rvRules;
	}

	public void setRvRules(Map<String, HtgRvRule> rvRules) {
		this.rvRules = rvRules;
	}

	public Map<String, HtgCodRule> getCodRules() {
		return codRules;
	}

	public void setCodRules(Map<String, HtgCodRule> codRules) {
		this.codRules = codRules;
	}

	public Map<String, HtgOtRule> getOtRules() {
		return otRules;
	}

	public void setOtRules(Map<String, HtgOtRule> otRules) {
		this.otRules = otRules;
	}

	public Map<String, HtgCdRule> getCdRules() {
		return cdRules;
	}

	public void setCdRules(Map<String, HtgCdRule> cdRules) {
		this.cdRules = cdRules;
	}

	public Map<String, HtgOtRule> getOtRuleByCd() {
		return otRuleByCd;
	}

	public void setOtRuleByCd(Map<String, HtgOtRule> otRuleByCd) {
		this.otRuleByCd = otRuleByCd;
	}

	public List<HtgOtPremiumMultiplierDto> getOtPremiumMultiplierList() {
		return otPremiumMultiplierList;
	}

	public void setOtPremiumMultiplierList(List<HtgOtPremiumMultiplierDto> otPremiumMultiplierList) {
		this.otPremiumMultiplierList = otPremiumMultiplierList;
	}

	public int getIsAllowWalkingMeal() {
		return isAllowWalkingMeal;
	}

	public void setIsAllowWalkingMeal(int isAllowWalkingMeal) {
		this.isAllowWalkingMeal = isAllowWalkingMeal;
	}

	public Map<String, HtgCodRule> getCodNextDayRules() {
		return codNextDayRules;
	}

	public void setCodNextDayRules(Map<String, HtgCodRule> codNextDayRules) {
		this.codNextDayRules = codNextDayRules;
	}

	public int getIsHideDriveTime() {
		return isHideDriveTime;
	}

	public void setIsHideDriveTime(int isHideDriveTime) {
		this.isHideDriveTime = isHideDriveTime;
	}

	public int getIsShowDailyRate() {
		return isShowDailyRate;
	}

	public void setIsShowDailyRate(int isShowDailyRate) {
		this.isShowDailyRate = isShowDailyRate;
	}

	public BigDecimal getPrevious1xWeekWorkHours() {
		return previous1xWeekWorkHours;
	}

	public void setPrevious1xWeekWorkHours(BigDecimal previous1xWeekWorkHours) {
		this.previous1xWeekWorkHours = previous1xWeekWorkHours;
	}

	public BigDecimal getPreviousWeekWorkHours() {
		return previousWeekWorkHours;
	}

	public void setPreviousWeekWorkHours(BigDecimal previousWeekWorkHours) {
		this.previousWeekWorkHours = previousWeekWorkHours;
	}

	public int getUnionLocalId() {
		return unionLocalId;
	}

	public void setUnionLocalId(int unionLocalId) {
		this.unionLocalId = unionLocalId;
	}

	public BigDecimal getTotalProdFee() {
		return totalProdFee;
	}

	public void setTotalProdFee(BigDecimal totalProdFee) {
		this.totalProdFee = totalProdFee;
	}

	public BigDecimal getTotalWeeklyGaurHours() {
		return totalWeeklyGaurHours;
	}

	public void setTotalWeeklyGaurHours(BigDecimal totalWeeklyGaurHours) {
		this.totalWeeklyGaurHours = totalWeeklyGaurHours;
	}

	public BigDecimal getTotalWeeklyGaurGross() {
		return totalWeeklyGaurGross;
	}

	public void setTotalWeeklyGaurGross(BigDecimal totalWeeklyGaurGross) {
		this.totalWeeklyGaurGross = totalWeeklyGaurGross;
	}

	public int getIsPaidFullWeek() {
		return isPaidFullWeek;
	}

	public void setIsPaidFullWeek(int isPaidFullWeek) {
		this.isPaidFullWeek = isPaidFullWeek;
	}

	public int getHasPriorTcHours() {
		return hasPriorTcHours;
	}

	public void setHasPriorTcHours(int hasPriorTcHours) {
		this.hasPriorTcHours = hasPriorTcHours;
	}

	public int getIsSickTimeAccrual() {
		return isSickTimeAccrual;
	}

	public void setIsSickTimeAccrual(int isSickTimeAccrual) {
		this.isSickTimeAccrual = isSickTimeAccrual;
	}

	public Map<String, HtgSohRule> getSohRules() {
		return sohRules;
	}

	public void setSohRules(Map<String, HtgSohRule> sohRules) {
		this.sohRules = sohRules;
	}

	public int getIsOnProducerWeek() {
		return isOnProducerWeek;
	}

	public void setIsOnProducerWeek(int isOnProducerWeek) {
		this.isOnProducerWeek = isOnProducerWeek;
	}

	public BigDecimal getWeeklyDuration() {
		return weeklyDuration;
	}

	public void setWeeklyDuration(BigDecimal weeklyDuration) {
		this.weeklyDuration = weeklyDuration;
	}

	public boolean isWeeklyBandApplied() {
		return isWeeklyBandApplied;
	}

	public void setWeeklyBandApplied(boolean isWeeklyBandApplied) {
		this.isWeeklyBandApplied = isWeeklyBandApplied;
	}

	public Date getPrevWorkDate() {
		return prevWorkDate;
	}

	public void setPrevWorkDate(Date prevWorkDate) {
		this.prevWorkDate = prevWorkDate;
	}
	public int getConsecutiveDayNum() {
		return consecutiveDayNum;
	}

	public void setConsecutiveDayNum(int consecutiveDayNum) {
		this.consecutiveDayNum = consecutiveDayNum;
	}

	public Integer getIsAtScale() {
		return isAtScale;
	}

	public void setIsAtScale(Integer isAtScale) {
		this.isAtScale = isAtScale;
	}

	public Integer getTotalWeeklyMPs() {
		return totalWeeklyMPs;
	}

	public void setTotalWeeklyMPs(Integer totalWeeklyMPs) {
		this.totalWeeklyMPs = totalWeeklyMPs;
	}

	public Integer getContractId() {
		return contractId;
	}

	public void setContractId(Integer contractId) {
		this.contractId = contractId;
	}

	public BigDecimal getGuaranteeHrs() {
		return guaranteeHrs;
	}

	public void setGuaranteeHrs(BigDecimal guaranteeHrs) {
		this.guaranteeHrs = guaranteeHrs;
	}

	public int getGuaranteeDays() {
		return guaranteeDays;
	}

	public void setGuaranteeDays(int guaranteeDays) {
		this.guaranteeDays = guaranteeDays;
	}

	public List<Map<String, String>> getHolidayDates() {
		return holidayDates;
	}

	public void setHolidayDates(List<Map<String, String>> holidayDates) {
		this.holidayDates = holidayDates;
	}

	public List<Map<String, Object>> getProjectSpecialRuleList() {
		return projectSpecialRuleList;
	}

	public void setProjectSpecialRuleList(List<Map<String, Object>> projectSpecialRuleList) {
		this.projectSpecialRuleList = projectSpecialRuleList;
	}
}
