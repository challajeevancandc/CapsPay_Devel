package com.capspay.dto.timecard;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.List;

public class CrewTimecardHeaderDto implements Serializable {

	private static final long serialVersionUID = 7059048172801624909L;

	private Long timecardHeaderId;
	
	private Long timecardHeaderAdjustedFromId;
	
	private Integer isNegativeAdjustment;
	
	private String startOfWeek;

	private Integer locationId;
	
	private Integer projectLocationId;
	
	private String workLocation;

	private Integer unionLocalId;
	
	private String unionLocal;
	
	private Integer occupationId; // NEED TO CHECK
	
	private String occupationCode; 
	
	private Integer contractUnionScheduleOccupationId;

	private String jobTitle;

	private String taxFrequency;

	private Integer clientProductionJobNumberId;
	
	private String clientProductionJobNumber;

	private BigDecimal negotiationRate = BigDecimal.ZERO;

	private String rateUnit;

	private BigDecimal guaranteeHours = BigDecimal.ZERO;
		
	private BigDecimal hourlyPayRate = BigDecimal.ZERO;
	
	private Integer isPayPremiumOt;
	
	private Integer payPremiumOtType;
	
	private BigDecimal scaleRate = BigDecimal.ZERO;
	
	private String scaleRateUnit;
	
	private BigDecimal hourlyScaleRate = BigDecimal.ZERO;
	
	private BigDecimal scaleOtRate = BigDecimal.ZERO;
	
	private Integer guaranteeDays;
	
	private Integer isAllowPartialWorkWeek;
	
	private Integer isCfwtExempt;
	
	private Integer isCfwtExemptForBatch;
	
	private Integer isOvertimeExempt;
	
	private Integer isSickTimeAccrual;
    
	private Integer isSickTimeAccrualForProject;
	
    private Integer hireLocationId;
    
    private String hireLocationName;
    
    private BigDecimal dayOverride = BigDecimal.ZERO;
    
    private String timecardType;
    
    private Integer timecardTypeId;
    
    private String clientType;
    
    private String prevTimecardType;
    
    private Integer prevTimecardTypeId;
    
    private Integer otRoundingMinutes;
    
    private BigDecimal weeklyCap = BigDecimal.ZERO;
    
    private BigDecimal sumToTatal = BigDecimal.ZERO;
    
    private Integer isClientCalcTax;
    
    private Integer isPayProdFee;
    
    
    //Default batch Information
    private Long batchId;
    
    private String batchStatus ;
   
    private String workStartDate;
    
    private String timecardSOW;
    
    private String defaultWorkZone;
    
    private Integer isAllowWalkingMeals;
    
    private Integer isAllowPayBelowScale;
    
    private Integer isGoldTimeSuppoted;
    
    private Integer isSundayIsDay7;
    
    private Integer isSuppressRegPay;
    
    private Integer isTravelAtOTPremRate;
    
    private Integer isDefaultOnProd;
	
	private Integer isWaiveMp;
	
	private Integer isIgnorePremiumOT;
	
	private Integer isAllowPremiumOT;
	
	private String contractType ;
	
	private String amDepartment;
	
	private Integer isOnProducerWeek;
	
	private Integer restrictTo8PerDay;
	
	private String startOfProducersWeek;
	
	private Integer isOptionToWaiveMp;
	
	private Integer isForceToZeroScale;
	
	private Integer isForceNoFringeCalc;
	
	private Integer isUnlockCommOccPayRates;
	
	private Integer isUseCostcodeMapping;
	
	private BigDecimal distantPayRate = BigDecimal.ZERO;
	
	private BigDecimal distantHourlyPayRate = BigDecimal.ZERO;
	
	private BigDecimal distantGuaranteeDays = BigDecimal.ZERO;
	
	private BigDecimal distantGuaranteeHours = BigDecimal.ZERO;
	
	private BigDecimal distantHourlyOtRate = BigDecimal.ZERO;
	
	private Integer isForcePremOtBased10;
	
	private Integer isRetainColumns;
	    
   //Tracking keys information
    
    private String tk1Value;

	private String tk2Value;

	private String tk3Value;

	private String tk4Value;

	private String tk5Value;

	private String tk6Value;

	private String tk7Value;

	private String tk8Value;

	private String tk9Value;

	private String tk10Value;
	
	//Employee information
    
	private String ssn;
	    
	private String lastName;
	    
	private String firstName;
	
    private String fullAddress;
    
    private String employeeTypeName;
    
    private String corporationName;
    
    private Long eorEmployeeId;
    
    private Long employeeId;
    
    private Integer isCorp;
    
    private Integer contractId;
    
    private String contractName;
    
    private Integer scheduleId;
    
    private String scheduleCode;
    
    private String unionId;
    
    private Integer contractUnionId;
    
    private Integer clientId;
    
    private Integer projectId;
    
    private Integer projectEmployeeId;
    
    private BigDecimal payRate = BigDecimal.ZERO;
    
    private Integer isPayPremiumOTBasedOn;
    
    private BigDecimal otPremiumBasedOn = BigDecimal.ZERO;
    
    private Integer isPayAtScaleRate;
    
    private BigDecimal hourlyOTRate = BigDecimal.ZERO;
    
    private BigDecimal minCallHours = BigDecimal.ZERO;
    
    //total property
    private BigDecimal totalGross = BigDecimal.ZERO;
    
    private BigDecimal totalExpenses = BigDecimal.ZERO;
    
    private BigDecimal totalOtherPay = BigDecimal.ZERO;
    
    private BigDecimal estimatedGross = BigDecimal.ZERO;
    
    private BigDecimal totalEmployeeGross = BigDecimal.ZERO;
    
    
    private String message;
    
    //buttons hide or show porperty in timecard day grid
    private String venueMaintCostcodeValue;
    
    private Integer isVenueHighTime;
   
    private Integer isVenueConstructTime;
    
    private Integer isVenueRiggingTime;
    
    private Integer isRequiredHireLocation;
    
    private Integer isCpjnAvailable;
    
    private Integer isWorkStatusFound = 0;
    
    private Integer isOnProductionFound = 0;
    
    private Integer isWorkZoneFound = 0;
    
    private Integer isMeal2Found = 0;
    
    private Integer isWaiveMPFound = 0;
    
    private Integer isTrackingKeyFound = 0;
    
    private Integer isHalfDayFound = 0;
    
    private Integer isTravelHoursFound = 0;
    
    private Integer isUnpaidTravelHoursFound = 0;
    
    private Integer isSetDismissalFound = 0;
    
    private Integer isTravelTimesFound = 0;
    
    private Integer isMakeupFound = 0;
    
    private Integer isNdbFound = 0;
    
    private Integer isLocationFound = 0;
    
    private Integer isForceFound = 0;
    
    private Integer isForceHoursFound = 0;
    
    private Integer isWalkingFound = 0;
    
    private Integer isGraceFound = 0;
    
    private Integer isWaive150Found = 0;
    
    private Integer isWaiveNPFound = 0;
    
    private Integer isHolidayFound = 0;
    
    private Integer isOccFound = 0;
    
    private Integer isMaintFound = 0;
    
    private Integer isLoadingFound = 0;
    
    private Integer isDaySplitFound = 0;
    
    private Integer isNonUnion;
    
    private Integer isContractUnionHoliday;
    
    private Integer isHideDriveTime;
    
    private Integer isCalcProdFee;
    
    private Integer isHalfDayAllowed;
    
    private Integer isNdbAllowed;
    
    private Integer isHideGuaranteedHours;
    
    private Integer isVenueMaintCostcodeTime;
    
    private Integer isVenueLoadingTime;
    
    private Integer isVenueJobTitleDaySplit;
    
    private Integer isScaleOT;
    
    private Integer isFlagged;
    
    private Integer isPay2ndMeal;
    
    private Integer isPayWklyUnWorkedHrsAt1x;
    
    private Integer isAutoApplyWrapGrace;
    
    private Integer isSuppressDailyGuarForWkly;
    
    private Integer isDisplayMpMsg;
    
    private Integer isSuppressMpWaivedMsg;
    
    private Integer isStayOnDay7UntilBreak;
    
    private Integer isOneIdleBreaksWeek;
    
    private Integer priorPeriodWorkDays;
    
    private Integer isOverrideConsecutiveDay;
    
    private Integer isPayoutHoliday;
    
    private Integer isPayoutVacation;
    
    private Integer isPayoutOtOnly;
    
    private Integer isPayoutStOnly;
    
    private Integer isDeductionCalculated;
    
    private BigDecimal prodFee = BigDecimal.ZERO;
    
    private BigDecimal prodFeeCap = BigDecimal.ZERO;
    
    private BigDecimal distantProdFee = BigDecimal.ZERO;
    
    private BigDecimal distantProdFeeCap = BigDecimal.ZERO;
    
    private String prodFeeUnits;
    
    private String notes;
    
    private String wCompcode;
    
    private Integer isCalcFringes;
    
    private Integer isSameBumpOnPremiumDay;
    
    private Integer isCalcError;
    
    private Integer updateCount;
    
    private Integer deleted;
    
    private Integer updateUser;
    
    private Integer projectEmployeeUpdateCount;
    
    private Integer occUpdateCount;
    
    private String projectName;
    
    private String budgetType;
    
    private Integer isPrevWkConsecDays;
    
    private Integer textUpdateCount;
    
    private String userId;
    
    private String updateDatetime;
	
	private List<CrewTimecardDayDto> timecardDayList;

	public Long getTimecardHeaderId() {
		return timecardHeaderId;
	}

	public void setTimecardHeaderId(Long timecardHeaderId) {
		this.timecardHeaderId = timecardHeaderId;
	}

	public Long getTimecardHeaderAdjustedFromId() {
		return timecardHeaderAdjustedFromId;
	}

	public void setTimecardHeaderAdjustedFromId(Long timecardHeaderAdjustedFromId) {
		this.timecardHeaderAdjustedFromId = timecardHeaderAdjustedFromId;
	}

	public Integer getIsNegativeAdjustment() {
		return isNegativeAdjustment;
	}

	public void setIsNegativeAdjustment(Integer isNegativeAdjustment) {
		this.isNegativeAdjustment = isNegativeAdjustment;
	}

	public String getStartOfWeek() {
		return startOfWeek;
	}

	public void setStartOfWeek(String startOfWeek) {
		this.startOfWeek = startOfWeek;
	}

	public Integer getLocationId() {
		return locationId;
	}

	public void setLocationId(Integer locationId) {
		this.locationId = locationId;
	}

	public Integer getProjectLocationId() {
		return projectLocationId;
	}

	public void setProjectLocationId(Integer projectLocationId) {
		this.projectLocationId = projectLocationId;
	}

	public String getWorkLocation() {
		return workLocation;
	}

	public void setWorkLocation(String workLocation) {
		this.workLocation = workLocation;
	}

	public Integer getUnionLocalId() {
		return unionLocalId;
	}

	public void setUnionLocalId(Integer unionLocalId) {
		this.unionLocalId = unionLocalId;
	}

	public String getUnionLocal() {
		return unionLocal;
	}

	public void setUnionLocal(String unionLocal) {
		this.unionLocal = unionLocal;
	}

	public Integer getOccupationId() {
		return occupationId;
	}

	public void setOccupationId(Integer occupationId) {
		this.occupationId = occupationId;
	}

	public String getOccupationCode() {
		return occupationCode;
	}

	public void setOccupationCode(String occupationCode) {
		this.occupationCode = occupationCode;
	}

	public Integer getContractUnionScheduleOccupationId() {
		return contractUnionScheduleOccupationId;
	}

	public void setContractUnionScheduleOccupationId(
			Integer contractUnionScheduleOccupationId) {
		this.contractUnionScheduleOccupationId = contractUnionScheduleOccupationId;
	}

	public String getJobTitle() {
		return jobTitle;
	}

	public void setJobTitle(String jobTitle) {
		this.jobTitle = jobTitle;
	}

	public String getTaxFrequency() {
		return taxFrequency;
	}

	public void setTaxFrequency(String taxFrequency) {
		this.taxFrequency = taxFrequency;
	}

	public Integer getClientProductionJobNumberId() {
		return clientProductionJobNumberId;
	}

	public void setClientProductionJobNumberId(Integer clientProductionJobNumberId) {
		this.clientProductionJobNumberId = clientProductionJobNumberId;
	}

	public String getClientProductionJobNumber() {
		return clientProductionJobNumber;
	}

	public void setClientProductionJobNumber(String clientProductionJobNumber) {
		this.clientProductionJobNumber = clientProductionJobNumber;
	}

	public BigDecimal getNegotiationRate() {
		return negotiationRate;
	}

	public void setNegotiationRate(BigDecimal negotiationRate) {
		this.negotiationRate = negotiationRate;
	}

	public String getRateUnit() {
		return rateUnit;
	}

	public void setRateUnit(String rateUnit) {
		this.rateUnit = rateUnit;
	}

	public BigDecimal getGuaranteeHours() {
		return guaranteeHours;
	}

	public void setGuaranteeHours(BigDecimal guaranteeHours) {
		this.guaranteeHours = guaranteeHours;
	}

	public BigDecimal getHourlyPayRate() {
		return hourlyPayRate;
	}

	public void setHourlyPayRate(BigDecimal hourlyPayRate) {
		this.hourlyPayRate = hourlyPayRate;
	}

	public Integer getIsPayPremiumOt() {
		return isPayPremiumOt;
	}

	public void setIsPayPremiumOt(Integer isPayPremiumOt) {
		this.isPayPremiumOt = isPayPremiumOt;
	}

	public Integer getPayPremiumOtType() {
		return payPremiumOtType;
	}

	public void setPayPremiumOtType(Integer payPremiumOtType) {
		this.payPremiumOtType = payPremiumOtType;
	}

	public BigDecimal getScaleRate() {
		return scaleRate;
	}

	public void setScaleRate(BigDecimal scaleRate) {
		this.scaleRate = scaleRate;
	}

	public String getScaleRateUnit() {
		return scaleRateUnit;
	}

	public void setScaleRateUnit(String scaleRateUnit) {
		this.scaleRateUnit = scaleRateUnit;
	}

	public BigDecimal getHourlyScaleRate() {
		return hourlyScaleRate;
	}

	public void setHourlyScaleRate(BigDecimal hourlyScaleRate) {
		this.hourlyScaleRate = hourlyScaleRate;
	}

	public BigDecimal getScaleOtRate() {
		return scaleOtRate;
	}

	public void setScaleOtRate(BigDecimal scaleOtRate) {
		this.scaleOtRate = scaleOtRate;
	}

	public Integer getGuaranteeDays() {
		return guaranteeDays;
	}

	public void setGuaranteeDays(Integer guaranteeDays) {
		this.guaranteeDays = guaranteeDays;
	}

	public Integer getIsAllowPartialWorkWeek() {
		return isAllowPartialWorkWeek;
	}

	public void setIsAllowPartialWorkWeek(Integer isAllowPartialWorkWeek) {
		this.isAllowPartialWorkWeek = isAllowPartialWorkWeek;
	}

	public Integer getIsCfwtExempt() {
		return isCfwtExempt;
	}

	public void setIsCfwtExempt(Integer isCfwtExempt) {
		this.isCfwtExempt = isCfwtExempt;
	}

	public Integer getIsCfwtExemptForBatch() {
		return isCfwtExemptForBatch;
	}

	public void setIsCfwtExemptForBatch(Integer isCfwtExemptForBatch) {
		this.isCfwtExemptForBatch = isCfwtExemptForBatch;
	}

	public Integer getIsOvertimeExempt() {
		return isOvertimeExempt;
	}

	public void setIsOvertimeExempt(Integer isOvertimeExempt) {
		this.isOvertimeExempt = isOvertimeExempt;
	}

	public Integer getIsSickTimeAccrual() {
		return isSickTimeAccrual;
	}

	public void setIsSickTimeAccrual(Integer isSickTimeAccrual) {
		this.isSickTimeAccrual = isSickTimeAccrual;
	}

	public Integer getIsSickTimeAccrualForProject() {
		return isSickTimeAccrualForProject;
	}

	public void setIsSickTimeAccrualForProject(Integer isSickTimeAccrualForProject) {
		this.isSickTimeAccrualForProject = isSickTimeAccrualForProject;
	}

	public Integer getHireLocationId() {
		return hireLocationId;
	}

	public void setHireLocationId(Integer hireLocationId) {
		this.hireLocationId = hireLocationId;
	}

	public String getHireLocationName() {
		return hireLocationName;
	}

	public void setHireLocationName(String hireLocationName) {
		this.hireLocationName = hireLocationName;
	}

	public BigDecimal getDayOverride() {
		return dayOverride;
	}

	public void setDayOverride(BigDecimal dayOverride) {
		this.dayOverride = dayOverride;
	}

	public String getTimecardType() {
		return timecardType;
	}

	public void setTimecardType(String timecardType) {
		this.timecardType = timecardType;
	}

	public Integer getTimecardTypeId() {
		return timecardTypeId;
	}

	public void setTimecardTypeId(Integer timecardTypeId) {
		this.timecardTypeId = timecardTypeId;
	}

	public String getClientType() {
		return clientType;
	}

	public void setClientType(String clientType) {
		this.clientType = clientType;
	}

	public String getPrevTimecardType() {
		return prevTimecardType;
	}

	public void setPrevTimecardType(String prevTimecardType) {
		this.prevTimecardType = prevTimecardType;
	}

	public Integer getPrevTimecardTypeId() {
		return prevTimecardTypeId;
	}

	public void setPrevTimecardTypeId(Integer prevTimecardTypeId) {
		this.prevTimecardTypeId = prevTimecardTypeId;
	}

	public Integer getOtRoundingMinutes() {
		return otRoundingMinutes;
	}

	public void setOtRoundingMinutes(Integer otRoundingMinutes) {
		this.otRoundingMinutes = otRoundingMinutes;
	}

	public BigDecimal getWeeklyCap() {
		return weeklyCap;
	}

	public void setWeeklyCap(BigDecimal weeklyCap) {
		this.weeklyCap = weeklyCap;
	}

	public BigDecimal getSumToTatal() {
		return sumToTatal;
	}

	public void setSumToTatal(BigDecimal sumToTatal) {
		this.sumToTatal = sumToTatal;
	}

	public Integer getIsClientCalcTax() {
		return isClientCalcTax;
	}

	public void setIsClientCalcTax(Integer isClientCalcTax) {
		this.isClientCalcTax = isClientCalcTax;
	}

	public Integer getIsPayProdFee() {
		return isPayProdFee;
	}

	public void setIsPayProdFee(Integer isPayProdFee) {
		this.isPayProdFee = isPayProdFee;
	}

	public Long getBatchId() {
		return batchId;
	}

	public void setBatchId(Long batchId) {
		this.batchId = batchId;
	}

	public String getBatchStatus() {
		return batchStatus;
	}

	public void setBatchStatus(String batchStatus) {
		this.batchStatus = batchStatus;
	}

	public String getWorkStartDate() {
		return workStartDate;
	}

	public void setWorkStartDate(String workStartDate) {
		this.workStartDate = workStartDate;
	}

	public String getTimecardSOW() {
		return timecardSOW;
	}

	public void setTimecardSOW(String timecardSOW) {
		this.timecardSOW = timecardSOW;
	}

	public String getDefaultWorkZone() {
		return defaultWorkZone;
	}

	public void setDefaultWorkZone(String defaultWorkZone) {
		this.defaultWorkZone = defaultWorkZone;
	}

	public Integer getIsAllowWalkingMeals() {
		return isAllowWalkingMeals;
	}

	public void setIsAllowWalkingMeals(Integer isAllowWalkingMeals) {
		this.isAllowWalkingMeals = isAllowWalkingMeals;
	}

	public Integer getIsAllowPayBelowScale() {
		return isAllowPayBelowScale;
	}

	public void setIsAllowPayBelowScale(Integer isAllowPayBelowScale) {
		this.isAllowPayBelowScale = isAllowPayBelowScale;
	}

	public Integer getIsGoldTimeSuppoted() {
		return isGoldTimeSuppoted;
	}

	public void setIsGoldTimeSuppoted(Integer isGoldTimeSuppoted) {
		this.isGoldTimeSuppoted = isGoldTimeSuppoted;
	}

	public Integer getIsSundayIsDay7() {
		return isSundayIsDay7;
	}

	public void setIsSundayIsDay7(Integer isSundayIsDay7) {
		this.isSundayIsDay7 = isSundayIsDay7;
	}

	public Integer getIsSuppressRegPay() {
		return isSuppressRegPay;
	}

	public void setIsSuppressRegPay(Integer isSuppressRegPay) {
		this.isSuppressRegPay = isSuppressRegPay;
	}

	public Integer getIsTravelAtOTPremRate() {
		return isTravelAtOTPremRate;
	}

	public void setIsTravelAtOTPremRate(Integer isTravelAtOTPremRate) {
		this.isTravelAtOTPremRate = isTravelAtOTPremRate;
	}

	public Integer getIsDefaultOnProd() {
		return isDefaultOnProd;
	}

	public void setIsDefaultOnProd(Integer isDefaultOnProd) {
		this.isDefaultOnProd = isDefaultOnProd;
	}

	public Integer getIsWaiveMp() {
		return isWaiveMp;
	}

	public void setIsWaiveMp(Integer isWaiveMp) {
		this.isWaiveMp = isWaiveMp;
	}

	public Integer getIsIgnorePremiumOT() {
		return isIgnorePremiumOT;
	}

	public void setIsIgnorePremiumOT(Integer isIgnorePremiumOT) {
		this.isIgnorePremiumOT = isIgnorePremiumOT;
	}

	public Integer getIsAllowPremiumOT() {
		return isAllowPremiumOT;
	}

	public void setIsAllowPremiumOT(Integer isAllowPremiumOT) {
		this.isAllowPremiumOT = isAllowPremiumOT;
	}

	public String getContractType() {
		return contractType;
	}

	public void setContractType(String contractType) {
		this.contractType = contractType;
	}

	public String getAmDepartment() {
		return amDepartment;
	}

	public void setAmDepartment(String amDepartment) {
		this.amDepartment = amDepartment;
	}

	public Integer getIsOnProducerWeek() {
		return isOnProducerWeek;
	}

	public void setIsOnProducerWeek(Integer isOnProducerWeek) {
		this.isOnProducerWeek = isOnProducerWeek;
	}

	public Integer getRestrictTo8PerDay() {
		return restrictTo8PerDay;
	}

	public void setRestrictTo8PerDay(Integer restrictTo8PerDay) {
		this.restrictTo8PerDay = restrictTo8PerDay;
	}

	public String getStartOfProducersWeek() {
		return startOfProducersWeek;
	}

	public void setStartOfProducersWeek(String startOfProducersWeek) {
		this.startOfProducersWeek = startOfProducersWeek;
	}

	public Integer getIsOptionToWaiveMp() {
		return isOptionToWaiveMp;
	}

	public void setIsOptionToWaiveMp(Integer isOptionToWaiveMp) {
		this.isOptionToWaiveMp = isOptionToWaiveMp;
	}

	public Integer getIsForceToZeroScale() {
		return isForceToZeroScale;
	}

	public void setIsForceToZeroScale(Integer isForceToZeroScale) {
		this.isForceToZeroScale = isForceToZeroScale;
	}

	public Integer getIsForceNoFringeCalc() {
		return isForceNoFringeCalc;
	}

	public void setIsForceNoFringeCalc(Integer isForceNoFringeCalc) {
		this.isForceNoFringeCalc = isForceNoFringeCalc;
	}

	public Integer getIsUnlockCommOccPayRates() {
		return isUnlockCommOccPayRates;
	}

	public void setIsUnlockCommOccPayRates(Integer isUnlockCommOccPayRates) {
		this.isUnlockCommOccPayRates = isUnlockCommOccPayRates;
	}

	public Integer getIsUseCostcodeMapping() {
		return isUseCostcodeMapping;
	}

	public void setIsUseCostcodeMapping(Integer isUseCostcodeMapping) {
		this.isUseCostcodeMapping = isUseCostcodeMapping;
	}

	public BigDecimal getDistantPayRate() {
		return distantPayRate;
	}

	public void setDistantPayRate(BigDecimal distantPayRate) {
		this.distantPayRate = distantPayRate;
	}

	public BigDecimal getDistantHourlyPayRate() {
		return distantHourlyPayRate;
	}

	public void setDistantHourlyPayRate(BigDecimal distantHourlyPayRate) {
		this.distantHourlyPayRate = distantHourlyPayRate;
	}

	public BigDecimal getDistantGuaranteeDays() {
		return distantGuaranteeDays;
	}

	public void setDistantGuaranteeDays(BigDecimal distantGuaranteeDays) {
		this.distantGuaranteeDays = distantGuaranteeDays;
	}

	public BigDecimal getDistantGuaranteeHours() {
		return distantGuaranteeHours;
	}

	public void setDistantGuaranteeHours(BigDecimal distantGuaranteeHours) {
		this.distantGuaranteeHours = distantGuaranteeHours;
	}

	public BigDecimal getDistantHourlyOtRate() {
		return distantHourlyOtRate;
	}

	public void setDistantHourlyOtRate(BigDecimal distantHourlyOtRate) {
		this.distantHourlyOtRate = distantHourlyOtRate;
	}

	public Integer getIsForcePremOtBased10() {
		return isForcePremOtBased10;
	}

	public void setIsForcePremOtBased10(Integer isForcePremOtBased10) {
		this.isForcePremOtBased10 = isForcePremOtBased10;
	}

	public Integer getIsRetainColumns() {
		return isRetainColumns;
	}

	public void setIsRetainColumns(Integer isRetainColumns) {
		this.isRetainColumns = isRetainColumns;
	}

	public String getTk1Value() {
		return tk1Value;
	}

	public void setTk1Value(String tk1Value) {
		this.tk1Value = tk1Value;
	}

	public String getTk2Value() {
		return tk2Value;
	}

	public void setTk2Value(String tk2Value) {
		this.tk2Value = tk2Value;
	}

	public String getTk3Value() {
		return tk3Value;
	}

	public void setTk3Value(String tk3Value) {
		this.tk3Value = tk3Value;
	}

	public String getTk4Value() {
		return tk4Value;
	}

	public void setTk4Value(String tk4Value) {
		this.tk4Value = tk4Value;
	}

	public String getTk5Value() {
		return tk5Value;
	}

	public void setTk5Value(String tk5Value) {
		this.tk5Value = tk5Value;
	}

	public String getTk6Value() {
		return tk6Value;
	}

	public void setTk6Value(String tk6Value) {
		this.tk6Value = tk6Value;
	}

	public String getTk7Value() {
		return tk7Value;
	}

	public void setTk7Value(String tk7Value) {
		this.tk7Value = tk7Value;
	}

	public String getTk8Value() {
		return tk8Value;
	}

	public void setTk8Value(String tk8Value) {
		this.tk8Value = tk8Value;
	}

	public String getTk9Value() {
		return tk9Value;
	}

	public void setTk9Value(String tk9Value) {
		this.tk9Value = tk9Value;
	}

	public String getTk10Value() {
		return tk10Value;
	}

	public void setTk10Value(String tk10Value) {
		this.tk10Value = tk10Value;
	}

	public String getSsn() {
		return ssn;
	}

	public void setSsn(String ssn) {
		this.ssn = ssn;
	}

	public String getLastName() {
		return lastName;
	}

	public void setLastName(String lastName) {
		this.lastName = lastName;
	}

	public String getFirstName() {
		return firstName;
	}

	public void setFirstName(String firstName) {
		this.firstName = firstName;
	}

	public String getFullAddress() {
		return fullAddress;
	}

	public void setFullAddress(String fullAddress) {
		this.fullAddress = fullAddress;
	}

	public String getEmployeeTypeName() {
		return employeeTypeName;
	}

	public void setEmployeeTypeName(String employeeTypeName) {
		this.employeeTypeName = employeeTypeName;
	}

	public String getCorporationName() {
		return corporationName;
	}

	public void setCorporationName(String corporationName) {
		this.corporationName = corporationName;
	}

	public Long getEorEmployeeId() {
		return eorEmployeeId;
	}

	public void setEorEmployeeId(Long eorEmployeeId) {
		this.eorEmployeeId = eorEmployeeId;
	}

	public Long getEmployeeId() {
		return employeeId;
	}

	public void setEmployeeId(Long employeeId) {
		this.employeeId = employeeId;
	}

	public Integer getIsCorp() {
		return isCorp;
	}

	public void setIsCorp(Integer isCorp) {
		this.isCorp = isCorp;
	}

	public Integer getContractId() {
		return contractId;
	}

	public void setContractId(Integer contractId) {
		this.contractId = contractId;
	}

	public String getContractName() {
		return contractName;
	}

	public void setContractName(String contractName) {
		this.contractName = contractName;
	}

	public Integer getScheduleId() {
		return scheduleId;
	}

	public void setScheduleId(Integer scheduleId) {
		this.scheduleId = scheduleId;
	}

	public String getScheduleCode() {
		return scheduleCode;
	}

	public void setScheduleCode(String scheduleCode) {
		this.scheduleCode = scheduleCode;
	}

	public String getUnionId() {
		return unionId;
	}

	public void setUnionId(String unionId) {
		this.unionId = unionId;
	}

	public Integer getContractUnionId() {
		return contractUnionId;
	}

	public void setContractUnionId(Integer contractUnionId) {
		this.contractUnionId = contractUnionId;
	}

	public Integer getClientId() {
		return clientId;
	}

	public void setClientId(Integer clientId) {
		this.clientId = clientId;
	}

	public Integer getProjectId() {
		return projectId;
	}

	public void setProjectId(Integer projectId) {
		this.projectId = projectId;
	}

	public Integer getProjectEmployeeId() {
		return projectEmployeeId;
	}

	public void setProjectEmployeeId(Integer projectEmployeeId) {
		this.projectEmployeeId = projectEmployeeId;
	}

	public BigDecimal getPayRate() {
		return payRate;
	}

	public void setPayRate(BigDecimal payRate) {
		this.payRate = payRate;
	}

	public Integer getIsPayPremiumOTBasedOn() {
		return isPayPremiumOTBasedOn;
	}

	public void setIsPayPremiumOTBasedOn(Integer isPayPremiumOTBasedOn) {
		this.isPayPremiumOTBasedOn = isPayPremiumOTBasedOn;
	}

	public BigDecimal getOtPremiumBasedOn() {
		return otPremiumBasedOn;
	}

	public void setOtPremiumBasedOn(BigDecimal otPremiumBasedOn) {
		this.otPremiumBasedOn = otPremiumBasedOn;
	}

	public Integer getIsPayAtScaleRate() {
		return isPayAtScaleRate;
	}

	public void setIsPayAtScaleRate(Integer isPayAtScaleRate) {
		this.isPayAtScaleRate = isPayAtScaleRate;
	}

	public BigDecimal getHourlyOTRate() {
		return hourlyOTRate;
	}

	public void setHourlyOTRate(BigDecimal hourlyOTRate) {
		this.hourlyOTRate = hourlyOTRate;
	}

	public BigDecimal getMinCallHours() {
		return minCallHours;
	}

	public void setMinCallHours(BigDecimal minCallHours) {
		this.minCallHours = minCallHours;
	}

	public BigDecimal getTotalGross() {
		return totalGross;
	}

	public void setTotalGross(BigDecimal totalGross) {
		this.totalGross = totalGross;
	}

	public BigDecimal getTotalExpenses() {
		return totalExpenses;
	}

	public void setTotalExpenses(BigDecimal totalExpenses) {
		this.totalExpenses = totalExpenses;
	}

	public BigDecimal getTotalOtherPay() {
		return totalOtherPay;
	}

	public void setTotalOtherPay(BigDecimal totalOtherPay) {
		this.totalOtherPay = totalOtherPay;
	}

	public BigDecimal getEstimatedGross() {
		return estimatedGross;
	}

	public void setEstimatedGross(BigDecimal estimatedGross) {
		this.estimatedGross = estimatedGross;
	}

	public BigDecimal getTotalEmployeeGross() {
		return totalEmployeeGross;
	}

	public void setTotalEmployeeGross(BigDecimal totalEmployeeGross) {
		this.totalEmployeeGross = totalEmployeeGross;
	}

	public String getMessage() {
		return message;
	}

	public void setMessage(String message) {
		this.message = message;
	}

	public String getVenueMaintCostcodeValue() {
		return venueMaintCostcodeValue;
	}

	public void setVenueMaintCostcodeValue(String venueMaintCostcodeValue) {
		this.venueMaintCostcodeValue = venueMaintCostcodeValue;
	}

	public Integer getIsVenueHighTime() {
		return isVenueHighTime;
	}

	public void setIsVenueHighTime(Integer isVenueHighTime) {
		this.isVenueHighTime = isVenueHighTime;
	}

	public Integer getIsVenueConstructTime() {
		return isVenueConstructTime;
	}

	public void setIsVenueConstructTime(Integer isVenueConstructTime) {
		this.isVenueConstructTime = isVenueConstructTime;
	}

	public Integer getIsVenueRiggingTime() {
		return isVenueRiggingTime;
	}

	public void setIsVenueRiggingTime(Integer isVenueRiggingTime) {
		this.isVenueRiggingTime = isVenueRiggingTime;
	}

	public Integer getIsRequiredHireLocation() {
		return isRequiredHireLocation;
	}

	public void setIsRequiredHireLocation(Integer isRequiredHireLocation) {
		this.isRequiredHireLocation = isRequiredHireLocation;
	}

	public Integer getIsCpjnAvailable() {
		return isCpjnAvailable;
	}

	public void setIsCpjnAvailable(Integer isCpjnAvailable) {
		this.isCpjnAvailable = isCpjnAvailable;
	}

	public Integer getIsWorkStatusFound() {
		return isWorkStatusFound;
	}

	public void setIsWorkStatusFound(Integer isWorkStatusFound) {
		this.isWorkStatusFound = isWorkStatusFound;
	}

	public Integer getIsOnProductionFound() {
		return isOnProductionFound;
	}

	public void setIsOnProductionFound(Integer isOnProductionFound) {
		this.isOnProductionFound = isOnProductionFound;
	}

	public Integer getIsWorkZoneFound() {
		return isWorkZoneFound;
	}

	public void setIsWorkZoneFound(Integer isWorkZoneFound) {
		this.isWorkZoneFound = isWorkZoneFound;
	}

	public Integer getIsMeal2Found() {
		return isMeal2Found;
	}

	public void setIsMeal2Found(Integer isMeal2Found) {
		this.isMeal2Found = isMeal2Found;
	}

	public Integer getIsWaiveMPFound() {
		return isWaiveMPFound;
	}

	public void setIsWaiveMPFound(Integer isWaiveMPFound) {
		this.isWaiveMPFound = isWaiveMPFound;
	}

	public Integer getIsTrackingKeyFound() {
		return isTrackingKeyFound;
	}

	public void setIsTrackingKeyFound(Integer isTrackingKeyFound) {
		this.isTrackingKeyFound = isTrackingKeyFound;
	}

	public Integer getIsHalfDayFound() {
		return isHalfDayFound;
	}

	public void setIsHalfDayFound(Integer isHalfDayFound) {
		this.isHalfDayFound = isHalfDayFound;
	}

	public Integer getIsTravelHoursFound() {
		return isTravelHoursFound;
	}

	public void setIsTravelHoursFound(Integer isTravelHoursFound) {
		this.isTravelHoursFound = isTravelHoursFound;
	}

	public Integer getIsUnpaidTravelHoursFound() {
		return isUnpaidTravelHoursFound;
	}

	public void setIsUnpaidTravelHoursFound(Integer isUnpaidTravelHoursFound) {
		this.isUnpaidTravelHoursFound = isUnpaidTravelHoursFound;
	}

	public Integer getIsSetDismissalFound() {
		return isSetDismissalFound;
	}

	public void setIsSetDismissalFound(Integer isSetDismissalFound) {
		this.isSetDismissalFound = isSetDismissalFound;
	}

	public Integer getIsTravelTimesFound() {
		return isTravelTimesFound;
	}

	public void setIsTravelTimesFound(Integer isTravelTimesFound) {
		this.isTravelTimesFound = isTravelTimesFound;
	}

	public Integer getIsMakeupFound() {
		return isMakeupFound;
	}

	public void setIsMakeupFound(Integer isMakeupFound) {
		this.isMakeupFound = isMakeupFound;
	}

	public Integer getIsNdbFound() {
		return isNdbFound;
	}

	public void setIsNdbFound(Integer isNdbFound) {
		this.isNdbFound = isNdbFound;
	}

	public Integer getIsLocationFound() {
		return isLocationFound;
	}

	public void setIsLocationFound(Integer isLocationFound) {
		this.isLocationFound = isLocationFound;
	}

	public Integer getIsForceFound() {
		return isForceFound;
	}

	public void setIsForceFound(Integer isForceFound) {
		this.isForceFound = isForceFound;
	}

	public Integer getIsForceHoursFound() {
		return isForceHoursFound;
	}

	public void setIsForceHoursFound(Integer isForceHoursFound) {
		this.isForceHoursFound = isForceHoursFound;
	}

	public Integer getIsWalkingFound() {
		return isWalkingFound;
	}

	public void setIsWalkingFound(Integer isWalkingFound) {
		this.isWalkingFound = isWalkingFound;
	}

	public Integer getIsGraceFound() {
		return isGraceFound;
	}

	public void setIsGraceFound(Integer isGraceFound) {
		this.isGraceFound = isGraceFound;
	}

	public Integer getIsWaive150Found() {
		return isWaive150Found;
	}

	public void setIsWaive150Found(Integer isWaive150Found) {
		this.isWaive150Found = isWaive150Found;
	}

	public Integer getIsWaiveNPFound() {
		return isWaiveNPFound;
	}

	public void setIsWaiveNPFound(Integer isWaiveNPFound) {
		this.isWaiveNPFound = isWaiveNPFound;
	}

	public Integer getIsHolidayFound() {
		return isHolidayFound;
	}

	public void setIsHolidayFound(Integer isHolidayFound) {
		this.isHolidayFound = isHolidayFound;
	}

	public Integer getIsOccFound() {
		return isOccFound;
	}

	public void setIsOccFound(Integer isOccFound) {
		this.isOccFound = isOccFound;
	}

	public Integer getIsMaintFound() {
		return isMaintFound;
	}

	public void setIsMaintFound(Integer isMaintFound) {
		this.isMaintFound = isMaintFound;
	}

	public Integer getIsLoadingFound() {
		return isLoadingFound;
	}

	public void setIsLoadingFound(Integer isLoadingFound) {
		this.isLoadingFound = isLoadingFound;
	}

	public Integer getIsDaySplitFound() {
		return isDaySplitFound;
	}

	public void setIsDaySplitFound(Integer isDaySplitFound) {
		this.isDaySplitFound = isDaySplitFound;
	}

	public Integer getIsNonUnion() {
		return isNonUnion;
	}

	public void setIsNonUnion(Integer isNonUnion) {
		this.isNonUnion = isNonUnion;
	}

	public Integer getIsContractUnionHoliday() {
		return isContractUnionHoliday;
	}

	public void setIsContractUnionHoliday(Integer isContractUnionHoliday) {
		this.isContractUnionHoliday = isContractUnionHoliday;
	}

	public Integer getIsHideDriveTime() {
		return isHideDriveTime;
	}

	public void setIsHideDriveTime(Integer isHideDriveTime) {
		this.isHideDriveTime = isHideDriveTime;
	}

	public Integer getIsCalcProdFee() {
		return isCalcProdFee;
	}

	public void setIsCalcProdFee(Integer isCalcProdFee) {
		this.isCalcProdFee = isCalcProdFee;
	}

	public Integer getIsHalfDayAllowed() {
		return isHalfDayAllowed;
	}

	public void setIsHalfDayAllowed(Integer isHalfDayAllowed) {
		this.isHalfDayAllowed = isHalfDayAllowed;
	}

	public Integer getIsNdbAllowed() {
		return isNdbAllowed;
	}

	public void setIsNdbAllowed(Integer isNdbAllowed) {
		this.isNdbAllowed = isNdbAllowed;
	}

	public Integer getIsHideGuaranteedHours() {
		return isHideGuaranteedHours;
	}

	public void setIsHideGuaranteedHours(Integer isHideGuaranteedHours) {
		this.isHideGuaranteedHours = isHideGuaranteedHours;
	}

	public Integer getIsVenueMaintCostcodeTime() {
		return isVenueMaintCostcodeTime;
	}

	public void setIsVenueMaintCostcodeTime(Integer isVenueMaintCostcodeTime) {
		this.isVenueMaintCostcodeTime = isVenueMaintCostcodeTime;
	}

	public Integer getIsVenueLoadingTime() {
		return isVenueLoadingTime;
	}

	public void setIsVenueLoadingTime(Integer isVenueLoadingTime) {
		this.isVenueLoadingTime = isVenueLoadingTime;
	}

	public Integer getIsVenueJobTitleDaySplit() {
		return isVenueJobTitleDaySplit;
	}

	public void setIsVenueJobTitleDaySplit(Integer isVenueJobTitleDaySplit) {
		this.isVenueJobTitleDaySplit = isVenueJobTitleDaySplit;
	}

	public Integer getIsScaleOT() {
		return isScaleOT;
	}

	public void setIsScaleOT(Integer isScaleOT) {
		this.isScaleOT = isScaleOT;
	}

	public Integer getIsFlagged() {
		return isFlagged;
	}

	public void setIsFlagged(Integer isFlagged) {
		this.isFlagged = isFlagged;
	}

	public Integer getIsPay2ndMeal() {
		return isPay2ndMeal;
	}

	public void setIsPay2ndMeal(Integer isPay2ndMeal) {
		this.isPay2ndMeal = isPay2ndMeal;
	}

	public Integer getIsPayWklyUnWorkedHrsAt1x() {
		return isPayWklyUnWorkedHrsAt1x;
	}

	public void setIsPayWklyUnWorkedHrsAt1x(Integer isPayWklyUnWorkedHrsAt1x) {
		this.isPayWklyUnWorkedHrsAt1x = isPayWklyUnWorkedHrsAt1x;
	}

	public Integer getIsAutoApplyWrapGrace() {
		return isAutoApplyWrapGrace;
	}

	public void setIsAutoApplyWrapGrace(Integer isAutoApplyWrapGrace) {
		this.isAutoApplyWrapGrace = isAutoApplyWrapGrace;
	}

	public Integer getIsSuppressDailyGuarForWkly() {
		return isSuppressDailyGuarForWkly;
	}

	public void setIsSuppressDailyGuarForWkly(Integer isSuppressDailyGuarForWkly) {
		this.isSuppressDailyGuarForWkly = isSuppressDailyGuarForWkly;
	}

	public Integer getIsDisplayMpMsg() {
		return isDisplayMpMsg;
	}

	public void setIsDisplayMpMsg(Integer isDisplayMpMsg) {
		this.isDisplayMpMsg = isDisplayMpMsg;
	}

	public Integer getIsSuppressMpWaivedMsg() {
		return isSuppressMpWaivedMsg;
	}

	public void setIsSuppressMpWaivedMsg(Integer isSuppressMpWaivedMsg) {
		this.isSuppressMpWaivedMsg = isSuppressMpWaivedMsg;
	}

	public Integer getIsStayOnDay7UntilBreak() {
		return isStayOnDay7UntilBreak;
	}

	public void setIsStayOnDay7UntilBreak(Integer isStayOnDay7UntilBreak) {
		this.isStayOnDay7UntilBreak = isStayOnDay7UntilBreak;
	}

	public Integer getIsOneIdleBreaksWeek() {
		return isOneIdleBreaksWeek;
	}

	public void setIsOneIdleBreaksWeek(Integer isOneIdleBreaksWeek) {
		this.isOneIdleBreaksWeek = isOneIdleBreaksWeek;
	}

	public Integer getPriorPeriodWorkDays() {
		return priorPeriodWorkDays;
	}

	public void setPriorPeriodWorkDays(Integer priorPeriodWorkDays) {
		this.priorPeriodWorkDays = priorPeriodWorkDays;
	}

	public Integer getIsOverrideConsecutiveDay() {
		return isOverrideConsecutiveDay;
	}

	public void setIsOverrideConsecutiveDay(Integer isOverrideConsecutiveDay) {
		this.isOverrideConsecutiveDay = isOverrideConsecutiveDay;
	}

	public Integer getIsPayoutHoliday() {
		return isPayoutHoliday;
	}

	public void setIsPayoutHoliday(Integer isPayoutHoliday) {
		this.isPayoutHoliday = isPayoutHoliday;
	}

	public Integer getIsPayoutVacation() {
		return isPayoutVacation;
	}

	public void setIsPayoutVacation(Integer isPayoutVacation) {
		this.isPayoutVacation = isPayoutVacation;
	}

	public Integer getIsPayoutOtOnly() {
		return isPayoutOtOnly;
	}

	public void setIsPayoutOtOnly(Integer isPayoutOtOnly) {
		this.isPayoutOtOnly = isPayoutOtOnly;
	}

	public Integer getIsPayoutStOnly() {
		return isPayoutStOnly;
	}

	public void setIsPayoutStOnly(Integer isPayoutStOnly) {
		this.isPayoutStOnly = isPayoutStOnly;
	}

	public Integer getIsDeductionCalculated() {
		return isDeductionCalculated;
	}

	public void setIsDeductionCalculated(Integer isDeductionCalculated) {
		this.isDeductionCalculated = isDeductionCalculated;
	}

	public BigDecimal getProdFee() {
		return prodFee;
	}

	public void setProdFee(BigDecimal prodFee) {
		this.prodFee = prodFee;
	}

	public BigDecimal getProdFeeCap() {
		return prodFeeCap;
	}

	public void setProdFeeCap(BigDecimal prodFeeCap) {
		this.prodFeeCap = prodFeeCap;
	}

	public BigDecimal getDistantProdFee() {
		return distantProdFee;
	}

	public void setDistantProdFee(BigDecimal distantProdFee) {
		this.distantProdFee = distantProdFee;
	}

	public BigDecimal getDistantProdFeeCap() {
		return distantProdFeeCap;
	}

	public void setDistantProdFeeCap(BigDecimal distantProdFeeCap) {
		this.distantProdFeeCap = distantProdFeeCap;
	}

	public String getProdFeeUnits() {
		return prodFeeUnits;
	}

	public void setProdFeeUnits(String prodFeeUnits) {
		this.prodFeeUnits = prodFeeUnits;
	}

	public String getNotes() {
		return notes;
	}

	public void setNotes(String notes) {
		this.notes = notes;
	}

	public String getwCompcode() {
		return wCompcode;
	}

	public void setwCompcode(String wCompcode) {
		this.wCompcode = wCompcode;
	}

	public Integer getIsCalcFringes() {
		return isCalcFringes;
	}

	public void setIsCalcFringes(Integer isCalcFringes) {
		this.isCalcFringes = isCalcFringes;
	}

	public Integer getIsSameBumpOnPremiumDay() {
		return isSameBumpOnPremiumDay;
	}

	public void setIsSameBumpOnPremiumDay(Integer isSameBumpOnPremiumDay) {
		this.isSameBumpOnPremiumDay = isSameBumpOnPremiumDay;
	}

	public Integer getIsCalcError() {
		return isCalcError;
	}

	public void setIsCalcError(Integer isCalcError) {
		this.isCalcError = isCalcError;
	}

	public Integer getUpdateCount() {
		return updateCount;
	}

	public void setUpdateCount(Integer updateCount) {
		this.updateCount = updateCount;
	}

	public Integer getDeleted() {
		return deleted;
	}

	public void setDeleted(Integer deleted) {
		this.deleted = deleted;
	}

	public Integer getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Integer updateUser) {
		this.updateUser = updateUser;
	}

	public Integer getProjectEmployeeUpdateCount() {
		return projectEmployeeUpdateCount;
	}

	public void setProjectEmployeeUpdateCount(Integer projectEmployeeUpdateCount) {
		this.projectEmployeeUpdateCount = projectEmployeeUpdateCount;
	}

	public Integer getOccUpdateCount() {
		return occUpdateCount;
	}

	public void setOccUpdateCount(Integer occUpdateCount) {
		this.occUpdateCount = occUpdateCount;
	}

	public String getProjectName() {
		return projectName;
	}

	public void setProjectName(String projectName) {
		this.projectName = projectName;
	}

	public String getBudgetType() {
		return budgetType;
	}

	public void setBudgetType(String budgetType) {
		this.budgetType = budgetType;
	}

	public Integer getIsPrevWkConsecDays() {
		return isPrevWkConsecDays;
	}

	public void setIsPrevWkConsecDays(Integer isPrevWkConsecDays) {
		this.isPrevWkConsecDays = isPrevWkConsecDays;
	}

	public Integer getTextUpdateCount() {
		return textUpdateCount;
	}

	public void setTextUpdateCount(Integer textUpdateCount) {
		this.textUpdateCount = textUpdateCount;
	}

	public String getUserId() {
		return userId;
	}

	public void setUserId(String userId) {
		this.userId = userId;
	}

	public String getUpdateDatetime() {
		return updateDatetime;
	}

	public void setUpdateDatetime(String updateDatetime) {
		this.updateDatetime = updateDatetime;
	}

	public List<CrewTimecardDayDto> getTimecardDayList() {
		return timecardDayList;
	}

	public void setTimecardDayList(List<CrewTimecardDayDto> timecardDayList) {
		this.timecardDayList = timecardDayList;
	}

	
	
}
