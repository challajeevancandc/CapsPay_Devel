package com.capspay.dto.timecard;

import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.Date;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import com.capspay.dto.batch.TimecardDeductionDto;
import com.capspay.dto.common.KeyValuePairDto;
import com.capspay.dto.common.MessageDto;
import com.capspay.dto.htg.HtgDayPunchData;

public class AutomateIngestionTimecardDto {
	
	private Long timecardHeaderId;
	private String timeCardTrackingId;
	private String tcDocumentPageNumbers;
	private String defaultMsgs;
	private Integer isErrored;
	private Long timecardHeaderAdjustedFromId;
	private int isNegativeAdjustment = 0;
	private String startOfWeek;
	private Integer locationId;
	private Integer projectLocationId; 
	private String workLocation; // not in use 
	private Integer unionLocalId; 
	private String unionLocal; // not in use 
	private Integer occupationId; // NEED TO CHECK 
	private String occupationCode; 
	private Integer contractUnionScheduleOccupationId; // later we will remove 
	private String jobTitle; 
	private String taxFrequency; 
	private Integer clientProductionJobNumberId; 
	private String clientProductionJobNumber; // not in use 
	private BigDecimal negotiationRate = BigDecimal.ZERO; 
	private String rateUnit; 
	private BigDecimal guaranteeHours = BigDecimal.ZERO; 
	private BigDecimal hourlyPayRate = BigDecimal.ZERO; 
	private int isPayPremiumOt = 0; 
	private int payPremiumOtType = 0; // in service layer 
	private BigDecimal scaleRate = BigDecimal.ZERO; // not in use 
	private String scaleRateUnit; // not in use 
	private BigDecimal hourlyScaleRate = BigDecimal.ZERO; // not in use 
	private BigDecimal scaleOtRate = BigDecimal.ZERO; 
	private int guaranteeDays = 0; 
	private int isAllowPartialWorkWeek = 0; 
	private int isCfwtExempt = 0; 
	private int isCfwtExemptForBatch = 0; 
	private int isOvertimeExempt = 0; // not in use 
	private int isSickTimeAccrual = 0; 
	private int isSickTimeAccrualForProject = 0; 
	private Integer hireLocationId; 
	private String hireLocationName; // not in use 
	private String sumToTotal; 
	private int dayOverride = 0; 
	private String timecardType; 
	private Integer timecardTypeId; 
	private String clientType; 
	private String prevTimecardType; 
	private Integer prevTimecardTypeId; 
	private int otRoundingMinutes = 0; // not in use 
	private BigDecimal weeklyCap = BigDecimal.ZERO; // not use in Ui 
	private BigDecimal sumToTatal = BigDecimal.ZERO; // not use in Ui 
	private int isClientCalcTax = 0; // not use in ui 
	private int isPayProdFee = 0; // not in ui but u are using in htg 
	
	// Default batch Information 
	private Long batchId; 
	private String batchStatus; 
	private String batchType;	
	private String workStartDate; 
	private String timecardSOW; 
	private String defaultWorkZone; 
	private int isAllowWalkingMeals = 0; 
	private int isAllowPayBelowScale = 0; 
	private int isGoldTimeSuppoted = 0; 
	private int isSundayIsDay7 = 0; 
	private int isSuppressRegPay = 0; 
	private int isTravelAtOTPremRate = 0; 
	private int isDefaultOnProd = 0; 
	private int isWaiveMp = 0; 
	private int isIgnorePremiumOT = 0; 
	private int isAllowPremiumOT = 0; 
	private String contractType; 
	private String amDepartment; 
	private int isOnProducerWeek = 0; 
	private int restrictTo8PerDay = 0; 
	private String startOfProducersWeek; 
	private int isOptionToWaiveMp = 0; 
	private int isForceToZeroScale = 0; 
	private int isForceNoFringeCalc = 0; 
	private int isUnlockCommOccPayRates = 0; 
	private int isUseCostcodeMapping = 0; 
	private BigDecimal distantPayRate = BigDecimal.ZERO; 
	private BigDecimal distantHourlyPayRate = BigDecimal.ZERO; 
	private int distantGuaranteeDays = 0; 
	private BigDecimal distantGuaranteeHours = BigDecimal.ZERO; 
	private BigDecimal distantHourlyOtRate = BigDecimal.ZERO; 
	private int isForcePremOtBased10 = 0; // not in ui 
	private int isRetainColumns = 0; 
	
	// Tracking keys information 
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
	
	// Employee information 
	private String ssn; 
	private String lastName; 
	private String firstName; 
	private String fullAddress; 
	private String employeeTypeName; 
	private String corporationName; 
	private Integer eorEmployeeId; 
	private Integer employeeId; 
	private int isCorp = 0; 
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
	private BigDecimal payPremiumOTBasedOn = BigDecimal.ZERO; 
	private int isPayAtScaleRate = 0; // not use in ui but you are using in htg 
	private BigDecimal hourlyOTRate = BigDecimal.ZERO; // not use in ui but // column in table 
	private BigDecimal minCallHours = BigDecimal.ZERO; // not use in ui but// column in table 
	
	// total property
	private BigDecimal totalGross = BigDecimal.ZERO; 
	private BigDecimal totalExpenses = BigDecimal.ZERO; 
	private BigDecimal totalOtherPay = BigDecimal.ZERO; 
	private BigDecimal estimatedGross = BigDecimal.ZERO; 
	private BigDecimal totalEmployeeGross = BigDecimal.ZERO; 
	 
	private String venueMaintCostcodeValue; 
	private int isVenueHighTime = 0; 
	private int isVenueConstructTime = 0; 
	private int isVenueRiggingTime = 0; 
	private int isRequiredHireLocation = 0; 
	private int isCpjnAvailable = 0; 
	private int isWorkStatusFound = 0; 
	private int isOnProductionFound = 0; 
	private int isWorkZoneFound = 0; 
	private int isMeal2Found = 0; 
	private int isWaiveMPFound = 0; 
	private int isTrackingKeyFound = 0; 
	private int isHalfDayFound = 0; 
	private int isTravelHoursFound = 0; 
	private int isUnpaidTravelHoursFound = 0; 
	private int isSetDismissalFound = 0; 
	private int isTravelTimesFound = 0; 
	private int isMakeupFound = 0; 
	private int isNdbFound = 0; 
	private int isLocationFound = 0; 
	private int isForceFound = 0; 
	private int isForceHoursFound = 0; 
	private int isWalkingFound = 0; 
	private int isGraceFound = 0; 
	private int isWaive150Found = 0; 
	private int isWaiveNPFound = 0; 
	private int isHolidayFound = 0; 
	private int isOccFound = 0; 
	private int isMaintFound = 0; 
	private int isLoadingFound = 0; 
	private int isDaySplitFound = 0; 
	private int isNonUnion = 0; 
	private int isContractUnionHoliday = 0; 
	private int isHideDriveTime = 0;
	private int isHideUnpaidTravel = 0; 
	private int isCalcProdFee = 0; 
	private int isHalfDayAllowed = 0; 
	private int isNdbAllowed = 0; 
	private int isHideGuaranteedHours = 0; 
	private int isVenueMaintCostcodeTime = 0; 
	private int isVenueLoadingTime = 0; 
	private int isVenueJobTitleDaySplit = 0; 
	private int isScaleOT = 0; 
	private int isFlagged = 0; 
	private int isPay2ndMeal = 0; 
	private int isPayWklyUnWorkedHrsAt1x = 0; 
	private int isAutoApplyWrapGrace = 0; 
	private int isSuppressDailyGuarForWkly = 0; 
	private int isDisplayMpMsg = 0; 
	private int isSuppressMpWaivedMsg = 0; 
	private int isStayOnDay7UntilBreak = 0; 
	private int isOneIdleBreaksWeek = 0; 
	private int priorPeriodWorkDays = 0; 
	private int isOverrideConsecutiveDay = 0; 
	private int isPayoutHoliday = 0; 
	private int isPayoutVacation = 0; 
	private int isPayoutOtOnly = 0; 
	private int isPayoutStOnly = 0; 
	private int isDeductionCalculated = 0; 
	private BigDecimal prodFee = BigDecimal.ZERO; // not use in ui 
	private BigDecimal prodFeeCap = BigDecimal.ZERO; // not use in ui 
	private BigDecimal distantProdFee = BigDecimal.ZERO; // not use in ui 
	private BigDecimal distantProdFeeCap = BigDecimal.ZERO; // not use in ui 
	private String prodFeeUnits; // not use in ui 
	private String notes; 
	private String wCompcode; // not in use 
	private int isCalcFringes = 0; 
	private int isSameBumpOnPremiumDay = 0; // NOT IN USE 
	private int isCalcError = 0; 
	private int updateCount = 0; 
	private int deleted = 0; 
	private int updateUser = 0; 
	private int projectEmployeeUpdateCount = 0; 
	private int occUpdateCount = 0; 
	private String projectName; // not use in ui 
	private String budgetType; // not use in ui 
	private int isPrevWkConsecDays = 0; 
	private int textUpdateCount = 0; 
	private String userId; 	
	private String createdId;
	private String createdOn; 
	private String updateDatetime; 
	private String workState; 
	private String fringeStatus;
	private String errorMessage; 
	private int isSucces = 0; 
	private String geocode;
	private Integer textId; 
	private Integer isStartOfWeekChanged = 0; 
	private int isOnCallIndicator = 0; 
	private Integer isClientUser = 0; 
	private List<CrewTimecardDayDto> timecardDayList; 
	private List<MessageDto> messageList = new ArrayList<MessageDto>();
	private List<KeyValuePairDto> totalList = new ArrayList<KeyValuePairDto>();
	private List<ExpenseDto> expenseList;
	List<TimecardDeductionDto> deductions;
	private int isEtcTimecard = 0;
	private int isMinWageError = 0;
	private int isPensionAdjustment = 0;
	private int isHomeState; 
	private Integer homeStateLocationId;
	private Integer homeStateProjectLocationId;
	private String locationCode;
	private int isHomeStateExpense = 0;
	private int isAuto = 0;
	private String voucherNumber;
	
	//TimecardDay details
	private Long timecardDayId;
	private int gridIndex = 0;
	private String dayLocationCode; 
	private String gridDate;
	private int gridConsecutiveDay = 0;
	private int gridDayNumber = 0;
	private String workStatus;
	private String workStatusDescription;
	private String workZone;
	private String workZoneDescription; // not in use
	
	private BigDecimal hourlyOtRate = BigDecimal.ZERO;
	private BigDecimal otPremiumBasedOn = BigDecimal.ZERO;

	private int isApplyGracePeriod1 = 0;
	private int isApplyGracePeriod2 = 0;
	private int isApplyWrapPeriod = 0;
	private int isWork = 0;
	private int isProduction = 0;
	private int isIdle = 0;
	private int isHoliday = 0;
	private int isTravel = 0;

	private Integer isWaiveMp1;
	private Integer isWaiveMp2;
	
	private BigDecimal sagMakeUpWardToIn = BigDecimal.ZERO;
	private BigDecimal sagMakeUpWardToOut = BigDecimal.ZERO;
	private BigDecimal sagMakeUpWardFromIn = BigDecimal.ZERO;
	private BigDecimal sagMakeUpWardFromOut = BigDecimal.ZERO;
	private BigDecimal timeIn = BigDecimal.ZERO;
	private int isNdb = 0;
	private Integer isHalfDay = 0;
	private BigDecimal ndbTimeIn = BigDecimal.ZERO;
	private BigDecimal ndbTimeOut = BigDecimal.ZERO;
	private BigDecimal meal1TimeOut = BigDecimal.ZERO;
	private BigDecimal meal1TimeIn = BigDecimal.ZERO;
	private int isWalkingMeal1 = 0;
	private BigDecimal meal2TimeOut = BigDecimal.ZERO;
	private BigDecimal meal2TimeIn = BigDecimal.ZERO;
	private int isWalkingMeal2 = 0;
	private BigDecimal timeSetDismissal = BigDecimal.ZERO;
	private BigDecimal timeOut = BigDecimal.ZERO;
	private BigDecimal travelHours = BigDecimal.ZERO;
	private BigDecimal unPaidTravelHoursFrom = BigDecimal.ZERO;
	private BigDecimal unPaidTravelHoursTo = BigDecimal.ZERO;
	private BigDecimal travelFromLeave = BigDecimal.ZERO;
	private BigDecimal travelFromArrive = BigDecimal.ZERO;
	private BigDecimal travelToLeave = BigDecimal.ZERO;
	private BigDecimal travelToArrive = BigDecimal.ZERO;
	private BigDecimal sagWardrobe = BigDecimal.ZERO; // not in use
	private BigDecimal sagStuntAdjustment = BigDecimal.ZERO;
	private BigDecimal sagSmokePay = BigDecimal.ZERO; // not in use
	private BigDecimal sagWetPay = BigDecimal.ZERO; // not in use
	private BigDecimal sagNudePay = BigDecimal.ZERO; // not in use
	private BigDecimal rvHours = BigDecimal.ZERO;
	private BigDecimal rvHoursOverride = BigDecimal.ZERO;
	private int isWet = 0;
	private int isSmoke = 0;
	private int isDust = 0;
	private int isSnow = 0;
	private int isWig = 0;
	private int isMakeup = 0;
	private int isAdditionalSpot = 0; // not in use
	private int isPhotoDouble = 0; // not in use
	private int isIntegration = 0; // not in use
	private int isForeignUse = 0; // not in use
	private BigDecimal bump = BigDecimal.ZERO;
	private BigDecimal dayProdFee = BigDecimal.ZERO; // not in ui
	private BigDecimal dayProdFeeCap = BigDecimal.ZERO; // not in ui
	private BigDecimal dayDistantProdFee = BigDecimal.ZERO; /// not in ui
	private BigDecimal dayDistantProdFeeCap = BigDecimal.ZERO;/// not in ui
	private BigDecimal allowance = BigDecimal.ZERO;
	private BigDecimal otherAdjustment = BigDecimal.ZERO;
	private int stuntAdjustment = 0; // not in use
	private int isDayEndedInGold = 0; // not in ui
	private BigDecimal pensionHours = BigDecimal.ZERO; // not in ui
	private BigDecimal actualUnPaidTravelHours = BigDecimal.ZERO; // not in ui
	private BigDecimal unWorkedPaidHours = BigDecimal.ZERO; // not in ui
	private int isWorkTotalIncludeTravel = 0; // not in ui
	private BigDecimal venueHighHours = BigDecimal.ZERO;
	private BigDecimal venueHighMaintenance = BigDecimal.ZERO;
	private BigDecimal venueConstructHours = BigDecimal.ZERO;
	private BigDecimal venueConstructMaintenance = BigDecimal.ZERO;
	private BigDecimal venueRiggingHours = BigDecimal.ZERO;
	private BigDecimal venueRiggingMaintenance = BigDecimal.ZERO;
	private BigDecimal venueLoading100 = BigDecimal.ZERO;
	private BigDecimal venueLoading150 = BigDecimal.ZERO;
	private BigDecimal venueLoading200 = BigDecimal.ZERO;
	private int isTruckLoadingBump = 0;
	private BigDecimal job100 = BigDecimal.ZERO;
	private BigDecimal job150 = BigDecimal.ZERO;
	private BigDecimal job200 = BigDecimal.ZERO;
	private BigDecimal punchTimeIn;
	private BigDecimal punchTimeMeal1Out = BigDecimal.ZERO;
	private BigDecimal punchTimeMeal1In = BigDecimal.ZERO;
	private BigDecimal punchTimeOut = BigDecimal.ZERO;
	private int isVenueMealPaid = 0;
	private BigDecimal venueBaseMaintenance100 = BigDecimal.ZERO;
	private BigDecimal venueBaseMaintenance150 = BigDecimal.ZERO;
	private BigDecimal venueBaseMaintenance200 = BigDecimal.ZERO;
	private BigDecimal worked1xHours = BigDecimal.ZERO; // not in ui
	private BigDecimal workedAllHours = BigDecimal.ZERO; // not in ui
	private BigDecimal paid1xHours = BigDecimal.ZERO;// not in ui
	private BigDecimal paidAllHours = BigDecimal.ZERO;// not in ui
	private int isHourcardDay = 0; // not in ui
	private Date updatedOn;
	private int updatedBy = 0;
	private String sickOrVacation;
	private BigDecimal sickOrVacationHours = BigDecimal.ZERO;
	private Integer otRuleId;
	private Integer mpRuleId;
	private Integer cdRuleId;
	private Integer codRuleId;
	private Integer rvRuleId;
	private Integer npRuleId;
	private String workEndDate; // not in ui
	private String rateUnits; // not in ui
	
	// Only for HTG Calculation
	private int forceAlreadyProcessed = 0;
	private BigDecimal mpAmount = BigDecimal.ZERO;
	private int meal1Units = 0;
	private int meal2Units = 0;
	
	private BigDecimal npAmount = BigDecimal.ZERO;
	private BigDecimal np1xAmount = BigDecimal.ZERO;
	
	private BigDecimal longDayAmount = BigDecimal.ZERO;
	
	private BigDecimal rvCalculatedGross = BigDecimal.ZERO;
	private BigDecimal rvCalculatedHours = BigDecimal.ZERO;
	
	private String holidayName; // not in ui
	private String otRuleName;
	private String npRuleName;
	private String mpRuleName;
	private String codRuleName;
	private String cdRuleName;
	private String rvRuleName;

	private BigDecimal minimumCallHours = BigDecimal.ZERO;
	private String dayWorkState;
	
	private BigDecimal lastUsedMultiplier = BigDecimal.ZERO;
	private BigDecimal lastUsedRate = BigDecimal.ZERO;
	
	private BigDecimal elapsedHours = BigDecimal.ZERO;
	private BigDecimal deficitHours = BigDecimal.ZERO;
	private BigDecimal actaulHours =  BigDecimal.ZERO;
	
	private List<TimecardGrossDto> timecardGrossList;
	
	private int isCodRuleChangeDay = 0;
	private int isCodRuleChangeStartDay = 0;
	
	private int priorityDay;
	private Map<Integer, List<HtgDayPunchData>> npDetails = new HashMap<Integer, List<HtgDayPunchData>>();

	private BigDecimal pensionGross = BigDecimal.ZERO;
	private BigDecimal pensionUnits = BigDecimal.ZERO;
	private Integer isDisallowInOutTimes = 0;
	
	private Integer sohRuleId;
	private String sohRuleName;
	
	private String AICPCode;
	private String GlCCode;
	private Integer eorId;
	
	
	public String getAICPCode() {
		return AICPCode;
	}

	public void setAICPCode(String aICPCode) {
		AICPCode = aICPCode;
	}

	public String getGlCCode() {
		return GlCCode;
	}

	public void setGlCCode(String glCCode) {
		GlCCode = glCCode;
	}

	public Integer getEorId() {
		return eorId;
	}

	public void setEorId(Integer eorId) {
		this.eorId = eorId;
	}
	
	public int getIsMinWageError() {
		return isMinWageError;
	}

	public String getTimeCardTrackingId() {
		return timeCardTrackingId;
	}

	public String getTcDocumentPageNumbers() {
		return tcDocumentPageNumbers;
	}

	public String getDefaultMsgs() {
		return defaultMsgs;
	}

	public Integer getIsErrored() {
		return isErrored;
	}

	public void setIsMinWageError(int isMinWageError) {
		this.isMinWageError = isMinWageError;
	}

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

	public int getIsNegativeAdjustment() {
		return isNegativeAdjustment;
	}

	public void setIsNegativeAdjustment(int isNegativeAdjustment) {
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

	public int getIsPayPremiumOt() {
		return isPayPremiumOt;
	}

	public void setIsPayPremiumOt(int isPayPremiumOt) {
		this.isPayPremiumOt = isPayPremiumOt;
	}

	public int getPayPremiumOtType() {
		return payPremiumOtType;
	}

	public void setPayPremiumOtType(int payPremiumOtType) {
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

	public int getGuaranteeDays() {
		return guaranteeDays;
	}

	public void setGuaranteeDays(int guaranteeDays) {
		this.guaranteeDays = guaranteeDays;
	}

	public int getIsAllowPartialWorkWeek() {
		return isAllowPartialWorkWeek;
	}

	public void setIsAllowPartialWorkWeek(int isAllowPartialWorkWeek) {
		this.isAllowPartialWorkWeek = isAllowPartialWorkWeek;
	}

	public int getIsCfwtExempt() {
		return isCfwtExempt;
	}

	public void setIsCfwtExempt(int isCfwtExempt) {
		this.isCfwtExempt = isCfwtExempt;
	}

	public int getIsCfwtExemptForBatch() {
		return isCfwtExemptForBatch;
	}

	public void setIsCfwtExemptForBatch(int isCfwtExemptForBatch) {
		this.isCfwtExemptForBatch = isCfwtExemptForBatch;
	}

	public int getIsOvertimeExempt() {
		return isOvertimeExempt;
	}

	public void setIsOvertimeExempt(int isOvertimeExempt) {
		this.isOvertimeExempt = isOvertimeExempt;
	}

	public int getIsSickTimeAccrual() {
		return isSickTimeAccrual;
	}

	public void setIsSickTimeAccrual(int isSickTimeAccrual) {
		this.isSickTimeAccrual = isSickTimeAccrual;
	}

	public int getIsSickTimeAccrualForProject() {
		return isSickTimeAccrualForProject;
	}

	public void setIsSickTimeAccrualForProject(int isSickTimeAccrualForProject) {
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

	public String getSumToTotal() {
		return sumToTotal;
	}

	public void setSumToTotal(String sumToTotal) {
		this.sumToTotal = sumToTotal;
	}

	public int getDayOverride() {
		return dayOverride;
	}

	public void setDayOverride(int dayOverride) {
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

	public int getOtRoundingMinutes() {
		return otRoundingMinutes;
	}

	public void setOtRoundingMinutes(int otRoundingMinutes) {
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

	public int getIsClientCalcTax() {
		return isClientCalcTax;
	}

	public void setIsClientCalcTax(int isClientCalcTax) {
		this.isClientCalcTax = isClientCalcTax;
	}

	public int getIsPayProdFee() {
		return isPayProdFee;
	}

	public void setIsPayProdFee(int isPayProdFee) {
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

	public String getBatchType() {
		return batchType;
	}

	public void setBatchType(String batchType) {
		this.batchType = batchType;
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

	public int getIsAllowWalkingMeals() {
		return isAllowWalkingMeals;
	}

	public void setIsAllowWalkingMeals(int isAllowWalkingMeals) {
		this.isAllowWalkingMeals = isAllowWalkingMeals;
	}

	public int getIsAllowPayBelowScale() {
		return isAllowPayBelowScale;
	}

	public void setIsAllowPayBelowScale(int isAllowPayBelowScale) {
		this.isAllowPayBelowScale = isAllowPayBelowScale;
	}

	public int getIsGoldTimeSuppoted() {
		return isGoldTimeSuppoted;
	}

	public void setIsGoldTimeSuppoted(int isGoldTimeSuppoted) {
		this.isGoldTimeSuppoted = isGoldTimeSuppoted;
	}

	public int getIsSundayIsDay7() {
		return isSundayIsDay7;
	}

	public void setIsSundayIsDay7(int isSundayIsDay7) {
		this.isSundayIsDay7 = isSundayIsDay7;
	}

	public int getIsSuppressRegPay() {
		return isSuppressRegPay;
	}

	public void setIsSuppressRegPay(int isSuppressRegPay) {
		this.isSuppressRegPay = isSuppressRegPay;
	}

	public int getIsTravelAtOTPremRate() {
		return isTravelAtOTPremRate;
	}

	public void setIsTravelAtOTPremRate(int isTravelAtOTPremRate) {
		this.isTravelAtOTPremRate = isTravelAtOTPremRate;
	}

	public int getIsDefaultOnProd() {
		return isDefaultOnProd;
	}

	public void setIsDefaultOnProd(int isDefaultOnProd) {
		this.isDefaultOnProd = isDefaultOnProd;
	}

	public int getIsWaiveMp() {
		return isWaiveMp;
	}

	public void setIsWaiveMp(int isWaiveMp) {
		this.isWaiveMp = isWaiveMp;
	}

	public int getIsIgnorePremiumOT() {
		return isIgnorePremiumOT;
	}

	public void setIsIgnorePremiumOT(int isIgnorePremiumOT) {
		this.isIgnorePremiumOT = isIgnorePremiumOT;
	}

	public int getIsAllowPremiumOT() {
		return isAllowPremiumOT;
	}

	public void setIsAllowPremiumOT(int isAllowPremiumOT) {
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

	public int getIsOnProducerWeek() {
		return isOnProducerWeek;
	}

	public void setIsOnProducerWeek(int isOnProducerWeek) {
		this.isOnProducerWeek = isOnProducerWeek;
	}

	public int getRestrictTo8PerDay() {
		return restrictTo8PerDay;
	}

	public void setRestrictTo8PerDay(int restrictTo8PerDay) {
		this.restrictTo8PerDay = restrictTo8PerDay;
	}

	public String getStartOfProducersWeek() {
		return startOfProducersWeek;
	}

	public void setStartOfProducersWeek(String startOfProducersWeek) {
		this.startOfProducersWeek = startOfProducersWeek;
	}

	public int getIsOptionToWaiveMp() {
		return isOptionToWaiveMp;
	}

	public void setIsOptionToWaiveMp(int isOptionToWaiveMp) {
		this.isOptionToWaiveMp = isOptionToWaiveMp;
	}

	public int getIsForceToZeroScale() {
		return isForceToZeroScale;
	}

	public void setIsForceToZeroScale(int isForceToZeroScale) {
		this.isForceToZeroScale = isForceToZeroScale;
	}

	public int getIsForceNoFringeCalc() {
		return isForceNoFringeCalc;
	}

	public void setIsForceNoFringeCalc(int isForceNoFringeCalc) {
		this.isForceNoFringeCalc = isForceNoFringeCalc;
	}

	public int getIsUnlockCommOccPayRates() {
		return isUnlockCommOccPayRates;
	}

	public void setIsUnlockCommOccPayRates(int isUnlockCommOccPayRates) {
		this.isUnlockCommOccPayRates = isUnlockCommOccPayRates;
	}

	public int getIsUseCostcodeMapping() {
		return isUseCostcodeMapping;
	}

	public void setIsUseCostcodeMapping(int isUseCostcodeMapping) {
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

	public int getDistantGuaranteeDays() {
		return distantGuaranteeDays;
	}

	public void setDistantGuaranteeDays(int distantGuaranteeDays) {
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

	public int getIsForcePremOtBased10() {
		return isForcePremOtBased10;
	}

	public void setIsForcePremOtBased10(int isForcePremOtBased10) {
		this.isForcePremOtBased10 = isForcePremOtBased10;
	}

	public int getIsRetainColumns() {
		return isRetainColumns;
	}

	public void setIsRetainColumns(int isRetainColumns) {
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

	public Integer getEorEmployeeId() {
		return eorEmployeeId;
	}

	public void setEorEmployeeId(Integer eorEmployeeId) {
		this.eorEmployeeId = eorEmployeeId;
	}

	public Integer getEmployeeId() {
		return employeeId;
	}

	public void setEmployeeId(Integer employeeId) {
		this.employeeId = employeeId;
	}

	public int getIsCorp() {
		return isCorp;
	}

	public void setIsCorp(int isCorp) {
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

	public BigDecimal getPayPremiumOTBasedOn() {
		return payPremiumOTBasedOn;
	}

	public void setPayPremiumOTBasedOn(BigDecimal payPremiumOTBasedOn) {
		this.payPremiumOTBasedOn = payPremiumOTBasedOn;
	}

	public int getIsPayAtScaleRate() {
		return isPayAtScaleRate;
	}

	public void setIsPayAtScaleRate(int isPayAtScaleRate) {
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

	public String getVenueMaintCostcodeValue() {
		return venueMaintCostcodeValue;
	}

	public void setVenueMaintCostcodeValue(String venueMaintCostcodeValue) {
		this.venueMaintCostcodeValue = venueMaintCostcodeValue;
	}

	public int getIsVenueHighTime() {
		return isVenueHighTime;
	}

	public void setIsVenueHighTime(int isVenueHighTime) {
		this.isVenueHighTime = isVenueHighTime;
	}

	public int getIsVenueConstructTime() {
		return isVenueConstructTime;
	}

	public void setIsVenueConstructTime(int isVenueConstructTime) {
		this.isVenueConstructTime = isVenueConstructTime;
	}

	public int getIsVenueRiggingTime() {
		return isVenueRiggingTime;
	}

	public void setIsVenueRiggingTime(int isVenueRiggingTime) {
		this.isVenueRiggingTime = isVenueRiggingTime;
	}

	public int getIsRequiredHireLocation() {
		return isRequiredHireLocation;
	}

	public void setIsRequiredHireLocation(int isRequiredHireLocation) {
		this.isRequiredHireLocation = isRequiredHireLocation;
	}

	public int getIsCpjnAvailable() {
		return isCpjnAvailable;
	}

	public void setIsCpjnAvailable(int isCpjnAvailable) {
		this.isCpjnAvailable = isCpjnAvailable;
	}

	public int getIsWorkStatusFound() {
		return isWorkStatusFound;
	}

	public void setIsWorkStatusFound(int isWorkStatusFound) {
		this.isWorkStatusFound = isWorkStatusFound;
	}

	public int getIsOnProductionFound() {
		return isOnProductionFound;
	}

	public void setIsOnProductionFound(int isOnProductionFound) {
		this.isOnProductionFound = isOnProductionFound;
	}

	public int getIsWorkZoneFound() {
		return isWorkZoneFound;
	}

	public void setIsWorkZoneFound(int isWorkZoneFound) {
		this.isWorkZoneFound = isWorkZoneFound;
	}

	public int getIsMeal2Found() {
		return isMeal2Found;
	}

	public void setIsMeal2Found(int isMeal2Found) {
		this.isMeal2Found = isMeal2Found;
	}

	public int getIsWaiveMPFound() {
		return isWaiveMPFound;
	}

	public void setIsWaiveMPFound(int isWaiveMPFound) {
		this.isWaiveMPFound = isWaiveMPFound;
	}

	public int getIsTrackingKeyFound() {
		return isTrackingKeyFound;
	}

	public void setIsTrackingKeyFound(int isTrackingKeyFound) {
		this.isTrackingKeyFound = isTrackingKeyFound;
	}

	public int getIsHalfDayFound() {
		return isHalfDayFound;
	}

	public void setIsHalfDayFound(int isHalfDayFound) {
		this.isHalfDayFound = isHalfDayFound;
	}

	public int getIsTravelHoursFound() {
		return isTravelHoursFound;
	}

	public void setIsTravelHoursFound(int isTravelHoursFound) {
		this.isTravelHoursFound = isTravelHoursFound;
	}

	public int getIsUnpaidTravelHoursFound() {
		return isUnpaidTravelHoursFound;
	}

	public void setIsUnpaidTravelHoursFound(int isUnpaidTravelHoursFound) {
		this.isUnpaidTravelHoursFound = isUnpaidTravelHoursFound;
	}

	public int getIsSetDismissalFound() {
		return isSetDismissalFound;
	}

	public void setIsSetDismissalFound(int isSetDismissalFound) {
		this.isSetDismissalFound = isSetDismissalFound;
	}

	public int getIsTravelTimesFound() {
		return isTravelTimesFound;
	}

	public void setIsTravelTimesFound(int isTravelTimesFound) {
		this.isTravelTimesFound = isTravelTimesFound;
	}

	public int getIsMakeupFound() {
		return isMakeupFound;
	}

	public void setIsMakeupFound(int isMakeupFound) {
		this.isMakeupFound = isMakeupFound;
	}

	public int getIsNdbFound() {
		return isNdbFound;
	}

	public void setIsNdbFound(int isNdbFound) {
		this.isNdbFound = isNdbFound;
	}

	public int getIsLocationFound() {
		return isLocationFound;
	}

	public void setIsLocationFound(int isLocationFound) {
		this.isLocationFound = isLocationFound;
	}

	public int getIsForceFound() {
		return isForceFound;
	}

	public void setIsForceFound(int isForceFound) {
		this.isForceFound = isForceFound;
	}

	public int getIsForceHoursFound() {
		return isForceHoursFound;
	}

	public void setIsForceHoursFound(int isForceHoursFound) {
		this.isForceHoursFound = isForceHoursFound;
	}

	public int getIsWalkingFound() {
		return isWalkingFound;
	}

	public void setIsWalkingFound(int isWalkingFound) {
		this.isWalkingFound = isWalkingFound;
	}

	public int getIsGraceFound() {
		return isGraceFound;
	}

	public void setIsGraceFound(int isGraceFound) {
		this.isGraceFound = isGraceFound;
	}

	public int getIsWaive150Found() {
		return isWaive150Found;
	}

	public void setIsWaive150Found(int isWaive150Found) {
		this.isWaive150Found = isWaive150Found;
	}

	public int getIsWaiveNPFound() {
		return isWaiveNPFound;
	}

	public void setIsWaiveNPFound(int isWaiveNPFound) {
		this.isWaiveNPFound = isWaiveNPFound;
	}

	public int getIsHolidayFound() {
		return isHolidayFound;
	}

	public void setIsHolidayFound(int isHolidayFound) {
		this.isHolidayFound = isHolidayFound;
	}

	public int getIsOccFound() {
		return isOccFound;
	}

	public void setIsOccFound(int isOccFound) {
		this.isOccFound = isOccFound;
	}

	public int getIsMaintFound() {
		return isMaintFound;
	}

	public void setIsMaintFound(int isMaintFound) {
		this.isMaintFound = isMaintFound;
	}

	public int getIsLoadingFound() {
		return isLoadingFound;
	}

	public void setIsLoadingFound(int isLoadingFound) {
		this.isLoadingFound = isLoadingFound;
	}

	public int getIsDaySplitFound() {
		return isDaySplitFound;
	}

	public void setIsDaySplitFound(int isDaySplitFound) {
		this.isDaySplitFound = isDaySplitFound;
	}

	public int getIsNonUnion() {
		return isNonUnion;
	}

	public void setIsNonUnion(int isNonUnion) {
		this.isNonUnion = isNonUnion;
	}

	public int getIsContractUnionHoliday() {
		return isContractUnionHoliday;
	}

	public void setIsContractUnionHoliday(int isContractUnionHoliday) {
		this.isContractUnionHoliday = isContractUnionHoliday;
	}

	public int getIsHideDriveTime() {
		return isHideDriveTime;
	}

	public void setIsHideDriveTime(int isHideDriveTime) {
		this.isHideDriveTime = isHideDriveTime;
	}

	public int getIsHideUnpaidTravel() {
		return isHideUnpaidTravel;
	}

	public void setIsHideUnpaidTravel(int isHideUnpaidTravel) {
		this.isHideUnpaidTravel = isHideUnpaidTravel;
	}

	public int getIsCalcProdFee() {
		return isCalcProdFee;
	}

	public void setIsCalcProdFee(int isCalcProdFee) {
		this.isCalcProdFee = isCalcProdFee;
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

	public int getIsHideGuaranteedHours() {
		return isHideGuaranteedHours;
	}

	public void setIsHideGuaranteedHours(int isHideGuaranteedHours) {
		this.isHideGuaranteedHours = isHideGuaranteedHours;
	}

	public int getIsVenueMaintCostcodeTime() {
		return isVenueMaintCostcodeTime;
	}

	public void setIsVenueMaintCostcodeTime(int isVenueMaintCostcodeTime) {
		this.isVenueMaintCostcodeTime = isVenueMaintCostcodeTime;
	}

	public int getIsVenueLoadingTime() {
		return isVenueLoadingTime;
	}

	public void setIsVenueLoadingTime(int isVenueLoadingTime) {
		this.isVenueLoadingTime = isVenueLoadingTime;
	}

	public int getIsVenueJobTitleDaySplit() {
		return isVenueJobTitleDaySplit;
	}

	public void setIsVenueJobTitleDaySplit(int isVenueJobTitleDaySplit) {
		this.isVenueJobTitleDaySplit = isVenueJobTitleDaySplit;
	}

	public int getIsScaleOT() {
		return isScaleOT;
	}

	public void setIsScaleOT(int isScaleOT) {
		this.isScaleOT = isScaleOT;
	}

	public int getIsFlagged() {
		return isFlagged;
	}

	public void setIsFlagged(int isFlagged) {
		this.isFlagged = isFlagged;
	}

	public int getIsPay2ndMeal() {
		return isPay2ndMeal;
	}

	public void setIsPay2ndMeal(int isPay2ndMeal) {
		this.isPay2ndMeal = isPay2ndMeal;
	}

	public int getIsPayWklyUnWorkedHrsAt1x() {
		return isPayWklyUnWorkedHrsAt1x;
	}

	public void setIsPayWklyUnWorkedHrsAt1x(int isPayWklyUnWorkedHrsAt1x) {
		this.isPayWklyUnWorkedHrsAt1x = isPayWklyUnWorkedHrsAt1x;
	}

	public int getIsAutoApplyWrapGrace() {
		return isAutoApplyWrapGrace;
	}

	public void setIsAutoApplyWrapGrace(int isAutoApplyWrapGrace) {
		this.isAutoApplyWrapGrace = isAutoApplyWrapGrace;
	}

	public int getIsSuppressDailyGuarForWkly() {
		return isSuppressDailyGuarForWkly;
	}

	public void setIsSuppressDailyGuarForWkly(int isSuppressDailyGuarForWkly) {
		this.isSuppressDailyGuarForWkly = isSuppressDailyGuarForWkly;
	}

	public int getIsDisplayMpMsg() {
		return isDisplayMpMsg;
	}

	public void setIsDisplayMpMsg(int isDisplayMpMsg) {
		this.isDisplayMpMsg = isDisplayMpMsg;
	}

	public int getIsSuppressMpWaivedMsg() {
		return isSuppressMpWaivedMsg;
	}

	public void setIsSuppressMpWaivedMsg(int isSuppressMpWaivedMsg) {
		this.isSuppressMpWaivedMsg = isSuppressMpWaivedMsg;
	}

	public int getIsStayOnDay7UntilBreak() {
		return isStayOnDay7UntilBreak;
	}

	public void setIsStayOnDay7UntilBreak(int isStayOnDay7UntilBreak) {
		this.isStayOnDay7UntilBreak = isStayOnDay7UntilBreak;
	}

	public int getIsOneIdleBreaksWeek() {
		return isOneIdleBreaksWeek;
	}

	public void setIsOneIdleBreaksWeek(int isOneIdleBreaksWeek) {
		this.isOneIdleBreaksWeek = isOneIdleBreaksWeek;
	}

	public int getPriorPeriodWorkDays() {
		return priorPeriodWorkDays;
	}

	public void setPriorPeriodWorkDays(int priorPeriodWorkDays) {
		this.priorPeriodWorkDays = priorPeriodWorkDays;
	}

	public int getIsOverrideConsecutiveDay() {
		return isOverrideConsecutiveDay;
	}

	public void setIsOverrideConsecutiveDay(int isOverrideConsecutiveDay) {
		this.isOverrideConsecutiveDay = isOverrideConsecutiveDay;
	}

	public int getIsPayoutHoliday() {
		return isPayoutHoliday;
	}

	public void setIsPayoutHoliday(int isPayoutHoliday) {
		this.isPayoutHoliday = isPayoutHoliday;
	}

	public int getIsPayoutVacation() {
		return isPayoutVacation;
	}

	public void setIsPayoutVacation(int isPayoutVacation) {
		this.isPayoutVacation = isPayoutVacation;
	}

	public int getIsPayoutOtOnly() {
		return isPayoutOtOnly;
	}

	public void setIsPayoutOtOnly(int isPayoutOtOnly) {
		this.isPayoutOtOnly = isPayoutOtOnly;
	}

	public int getIsPayoutStOnly() {
		return isPayoutStOnly;
	}

	public void setIsPayoutStOnly(int isPayoutStOnly) {
		this.isPayoutStOnly = isPayoutStOnly;
	}

	public int getIsDeductionCalculated() {
		return isDeductionCalculated;
	}

	public void setIsDeductionCalculated(int isDeductionCalculated) {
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

	public int getIsCalcFringes() {
		return isCalcFringes;
	}

	public void setIsCalcFringes(int isCalcFringes) {
		this.isCalcFringes = isCalcFringes;
	}

	public int getIsSameBumpOnPremiumDay() {
		return isSameBumpOnPremiumDay;
	}

	public void setIsSameBumpOnPremiumDay(int isSameBumpOnPremiumDay) {
		this.isSameBumpOnPremiumDay = isSameBumpOnPremiumDay;
	}

	public int getIsCalcError() {
		return isCalcError;
	}

	public void setIsCalcError(int isCalcError) {
		this.isCalcError = isCalcError;
	}

	public int getUpdateCount() {
		return updateCount;
	}

	public void setUpdateCount(int updateCount) {
		this.updateCount = updateCount;
	}

	public int getDeleted() {
		return deleted;
	}

	public void setDeleted(int deleted) {
		this.deleted = deleted;
	}

	public int getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(int updateUser) {
		this.updateUser = updateUser;
	}

	public int getProjectEmployeeUpdateCount() {
		return projectEmployeeUpdateCount;
	}

	public void setProjectEmployeeUpdateCount(int projectEmployeeUpdateCount) {
		this.projectEmployeeUpdateCount = projectEmployeeUpdateCount;
	}

	public int getOccUpdateCount() {
		return occUpdateCount;
	}

	public void setOccUpdateCount(int occUpdateCount) {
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

	public int getIsPrevWkConsecDays() {
		return isPrevWkConsecDays;
	}

	public void setIsPrevWkConsecDays(int isPrevWkConsecDays) {
		this.isPrevWkConsecDays = isPrevWkConsecDays;
	}

	public int getTextUpdateCount() {
		return textUpdateCount;
	}

	public void setTextUpdateCount(int textUpdateCount) {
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

	public String getWorkState() {
		return workState;
	}

	public void setWorkState(String workState) {
		this.workState = workState;
	}

	public String getFringeStatus() {
		return fringeStatus;
	}

	public void setFringeStatus(String fringeStatus) {
		this.fringeStatus = fringeStatus;
	}

	public String getErrorMessage() {
		return errorMessage;
	}

	public void setErrorMessage(String errorMessage) {
		this.errorMessage = errorMessage;
	}

	public int getIsSucces() {
		return isSucces;
	}

	public void setIsSucces(int isSucces) {
		this.isSucces = isSucces;
	}

	public String getGeocode() {
		return geocode;
	}

	public void setGeocode(String geocode) {
		this.geocode = geocode;
	}

	public Integer getTextId() {
		return textId;
	}

	public void setTextId(Integer textId) {
		this.textId = textId;
	}

	public Integer getIsStartOfWeekChanged() {
		return isStartOfWeekChanged;
	}

	public void setIsStartOfWeekChanged(Integer isStartOfWeekChanged) {
		this.isStartOfWeekChanged = isStartOfWeekChanged;
	}

	public int getIsOnCallIndicator() {
		return isOnCallIndicator;
	}

	public void setIsOnCallIndicator(int isOnCallIndicator) {
		this.isOnCallIndicator = isOnCallIndicator;
	}

	public Integer getIsClientUser() {
		return isClientUser;
	}

	public void setIsClientUser(Integer isClientUser) {
		this.isClientUser = isClientUser;
	}

	public List<CrewTimecardDayDto> getTimecardDayList() {
		return timecardDayList;
	}

	public void setTimecardDayList(List<CrewTimecardDayDto> timecardDayList) {
		this.timecardDayList = timecardDayList;
	}

	public List<MessageDto> getMessageList() {
		return messageList;
	}

	public void setMessageList(List<MessageDto> messageList) {
		this.messageList = messageList;
	}

	public List<KeyValuePairDto> getTotalList() {
		return totalList;
	}

	public void setTotalList(List<KeyValuePairDto> totalList) {
		this.totalList = totalList;
	}

	public List<ExpenseDto> getExpenseList() {
		return expenseList;
	}

	public void setExpenseList(List<ExpenseDto> expenseList) {
		this.expenseList = expenseList;
	}

	public List<TimecardDeductionDto> getDeductions() {
		return deductions;
	}

	public void setDeductions(List<TimecardDeductionDto> deductions) {
		this.deductions = deductions;
	}

	public int getIsEtcTimecard() {
		return isEtcTimecard;
	}

	public void setIsEtcTimecard(int isEtcTimecard) {
		this.isEtcTimecard = isEtcTimecard;
	}

	public String getCreatedId() {
		return createdId;
	}

	public void setCreatedId(String createdId) {
		this.createdId = createdId;
	}

	public String getCreatedOn() {
		return createdOn;
	}

	public void setCreatedOn(String createdOn) {
		this.createdOn = createdOn;
	}

	public int getIsPensionAdjustment() {
		return isPensionAdjustment;
	}

	public void setIsPensionAdjustment(int isPensionAdjustment) {
		this.isPensionAdjustment = isPensionAdjustment;
	}

	public int getIsHomeState() {
		return isHomeState;
	}

	public void setIsHomeState(int isHomeState) {
		this.isHomeState = isHomeState;
	}

	public Integer getHomeStateLocationId() {
		return homeStateLocationId;
	}

	public void setHomeStateLocationId(Integer homeStateLocationId) {
		this.homeStateLocationId = homeStateLocationId;
	}

	public Integer getHomeStateProjectLocationId() {
		return homeStateProjectLocationId;
	}

	public void setHomeStateProjectLocationId(Integer homeStateProjectLocationId) {
		this.homeStateProjectLocationId = homeStateProjectLocationId;
	}

	public String getLocationCode() {
		return locationCode;
	}

	public void setLocationCode(String locationCode) {
		this.locationCode = locationCode;
	}

	public int getIsHomeStateExpense() {
		return isHomeStateExpense;
	}

	public void setIsHomeStateExpense(int isHomeStateExpense) {
		this.isHomeStateExpense = isHomeStateExpense;
	}

	public int getIsAuto() {
		return isAuto;
	}

	public void setIsAuto(int isAuto) {
		this.isAuto = isAuto;
	}

	public String getVoucherNumber() {
		return voucherNumber;
	}

	public void setVoucherNumber(String voucherNumber) {
		this.voucherNumber = voucherNumber;
	}

	public Long getTimecardDayId() {
		return timecardDayId;
	}

	public void setTimecardDayId(Long timecardDayId) {
		this.timecardDayId = timecardDayId;
	}

	public int getGridIndex() {
		return gridIndex;
	}

	public void setGridIndex(int gridIndex) {
		this.gridIndex = gridIndex;
	}

	public String getDayLocationCode() {
		return dayLocationCode;
	}

	public void setDayLocationCode(String dayLocationCode) {
		this.dayLocationCode = dayLocationCode;
	}

	public String getGridDate() {
		return gridDate;
	}

	public void setGridDate(String gridDate) {
		this.gridDate = gridDate;
	}

	public int getGridConsecutiveDay() {
		return gridConsecutiveDay;
	}

	public void setGridConsecutiveDay(int gridConsecutiveDay) {
		this.gridConsecutiveDay = gridConsecutiveDay;
	}

	public int getGridDayNumber() {
		return gridDayNumber;
	}

	public void setGridDayNumber(int gridDayNumber) {
		this.gridDayNumber = gridDayNumber;
	}

	public String getWorkStatus() {
		return workStatus;
	}

	public void setWorkStatus(String workStatus) {
		this.workStatus = workStatus;
	}

	public String getWorkStatusDescription() {
		return workStatusDescription;
	}

	public void setWorkStatusDescription(String workStatusDescription) {
		this.workStatusDescription = workStatusDescription;
	}

	public String getWorkZone() {
		return workZone;
	}

	public void setWorkZone(String workZone) {
		this.workZone = workZone;
	}

	public String getWorkZoneDescription() {
		return workZoneDescription;
	}

	public void setWorkZoneDescription(String workZoneDescription) {
		this.workZoneDescription = workZoneDescription;
	}

	public BigDecimal getHourlyOtRate() {
		return hourlyOtRate;
	}

	public void setHourlyOtRate(BigDecimal hourlyOtRate) {
		this.hourlyOtRate = hourlyOtRate;
	}

	public BigDecimal getOtPremiumBasedOn() {
		return otPremiumBasedOn;
	}

	public void setOtPremiumBasedOn(BigDecimal otPremiumBasedOn) {
		this.otPremiumBasedOn = otPremiumBasedOn;
	}

	public int getIsApplyGracePeriod1() {
		return isApplyGracePeriod1;
	}

	public void setIsApplyGracePeriod1(int isApplyGracePeriod1) {
		this.isApplyGracePeriod1 = isApplyGracePeriod1;
	}

	public int getIsApplyGracePeriod2() {
		return isApplyGracePeriod2;
	}

	public void setIsApplyGracePeriod2(int isApplyGracePeriod2) {
		this.isApplyGracePeriod2 = isApplyGracePeriod2;
	}

	public int getIsApplyWrapPeriod() {
		return isApplyWrapPeriod;
	}

	public void setIsApplyWrapPeriod(int isApplyWrapPeriod) {
		this.isApplyWrapPeriod = isApplyWrapPeriod;
	}

	public int getIsWork() {
		return isWork;
	}

	public void setIsWork(int isWork) {
		this.isWork = isWork;
	}

	public int getIsProduction() {
		return isProduction;
	}

	public void setIsProduction(int isProduction) {
		this.isProduction = isProduction;
	}

	public int getIsIdle() {
		return isIdle;
	}

	public void setIsIdle(int isIdle) {
		this.isIdle = isIdle;
	}

	public int getIsHoliday() {
		return isHoliday;
	}

	public void setIsHoliday(int isHoliday) {
		this.isHoliday = isHoliday;
	}

	public int getIsTravel() {
		return isTravel;
	}

	public void setIsTravel(int isTravel) {
		this.isTravel = isTravel;
	}

	public Integer getIsWaiveMp1() {
		return isWaiveMp1;
	}

	public void setIsWaiveMp1(Integer isWaiveMp1) {
		this.isWaiveMp1 = isWaiveMp1;
	}

	public Integer getIsWaiveMp2() {
		return isWaiveMp2;
	}

	public void setIsWaiveMp2(Integer isWaiveMp2) {
		this.isWaiveMp2 = isWaiveMp2;
	}

	public BigDecimal getSagMakeUpWardToIn() {
		return sagMakeUpWardToIn;
	}

	public void setSagMakeUpWardToIn(BigDecimal sagMakeUpWardToIn) {
		this.sagMakeUpWardToIn = sagMakeUpWardToIn;
	}

	public BigDecimal getSagMakeUpWardToOut() {
		return sagMakeUpWardToOut;
	}

	public void setSagMakeUpWardToOut(BigDecimal sagMakeUpWardToOut) {
		this.sagMakeUpWardToOut = sagMakeUpWardToOut;
	}

	public BigDecimal getSagMakeUpWardFromIn() {
		return sagMakeUpWardFromIn;
	}

	public void setSagMakeUpWardFromIn(BigDecimal sagMakeUpWardFromIn) {
		this.sagMakeUpWardFromIn = sagMakeUpWardFromIn;
	}

	public BigDecimal getSagMakeUpWardFromOut() {
		return sagMakeUpWardFromOut;
	}

	public void setSagMakeUpWardFromOut(BigDecimal sagMakeUpWardFromOut) {
		this.sagMakeUpWardFromOut = sagMakeUpWardFromOut;
	}

	public BigDecimal getTimeIn() {
		return timeIn;
	}

	public void setTimeIn(BigDecimal timeIn) {
		this.timeIn = timeIn;
	}

	public int getIsNdb() {
		return isNdb;
	}

	public void setIsNdb(int isNdb) {
		this.isNdb = isNdb;
	}

	public Integer getIsHalfDay() {
		return isHalfDay;
	}

	public void setIsHalfDay(Integer isHalfDay) {
		this.isHalfDay = isHalfDay;
	}

	public BigDecimal getNdbTimeIn() {
		return ndbTimeIn;
	}

	public void setNdbTimeIn(BigDecimal ndbTimeIn) {
		this.ndbTimeIn = ndbTimeIn;
	}

	public BigDecimal getNdbTimeOut() {
		return ndbTimeOut;
	}

	public void setNdbTimeOut(BigDecimal ndbTimeOut) {
		this.ndbTimeOut = ndbTimeOut;
	}

	public BigDecimal getMeal1TimeOut() {
		return meal1TimeOut;
	}

	public void setMeal1TimeOut(BigDecimal meal1TimeOut) {
		this.meal1TimeOut = meal1TimeOut;
	}

	public BigDecimal getMeal1TimeIn() {
		return meal1TimeIn;
	}

	public void setMeal1TimeIn(BigDecimal meal1TimeIn) {
		this.meal1TimeIn = meal1TimeIn;
	}

	public int getIsWalkingMeal1() {
		return isWalkingMeal1;
	}

	public void setIsWalkingMeal1(int isWalkingMeal1) {
		this.isWalkingMeal1 = isWalkingMeal1;
	}

	public BigDecimal getMeal2TimeOut() {
		return meal2TimeOut;
	}

	public void setMeal2TimeOut(BigDecimal meal2TimeOut) {
		this.meal2TimeOut = meal2TimeOut;
	}

	public BigDecimal getMeal2TimeIn() {
		return meal2TimeIn;
	}

	public void setMeal2TimeIn(BigDecimal meal2TimeIn) {
		this.meal2TimeIn = meal2TimeIn;
	}

	public int getIsWalkingMeal2() {
		return isWalkingMeal2;
	}

	public void setIsWalkingMeal2(int isWalkingMeal2) {
		this.isWalkingMeal2 = isWalkingMeal2;
	}

	public BigDecimal getTimeSetDismissal() {
		return timeSetDismissal;
	}

	public void setTimeSetDismissal(BigDecimal timeSetDismissal) {
		this.timeSetDismissal = timeSetDismissal;
	}

	public BigDecimal getTimeOut() {
		return timeOut;
	}

	public void setTimeOut(BigDecimal timeOut) {
		this.timeOut = timeOut;
	}

	public BigDecimal getTravelHours() {
		return travelHours;
	}

	public void setTravelHours(BigDecimal travelHours) {
		this.travelHours = travelHours;
	}

	public BigDecimal getUnPaidTravelHoursFrom() {
		return unPaidTravelHoursFrom;
	}

	public void setUnPaidTravelHoursFrom(BigDecimal unPaidTravelHoursFrom) {
		this.unPaidTravelHoursFrom = unPaidTravelHoursFrom;
	}

	public BigDecimal getUnPaidTravelHoursTo() {
		return unPaidTravelHoursTo;
	}

	public void setUnPaidTravelHoursTo(BigDecimal unPaidTravelHoursTo) {
		this.unPaidTravelHoursTo = unPaidTravelHoursTo;
	}

	public BigDecimal getTravelFromLeave() {
		return travelFromLeave;
	}

	public void setTravelFromLeave(BigDecimal travelFromLeave) {
		this.travelFromLeave = travelFromLeave;
	}

	public BigDecimal getTravelFromArrive() {
		return travelFromArrive;
	}

	public void setTravelFromArrive(BigDecimal travelFromArrive) {
		this.travelFromArrive = travelFromArrive;
	}

	public BigDecimal getTravelToLeave() {
		return travelToLeave;
	}

	public void setTravelToLeave(BigDecimal travelToLeave) {
		this.travelToLeave = travelToLeave;
	}

	public BigDecimal getTravelToArrive() {
		return travelToArrive;
	}

	public void setTravelToArrive(BigDecimal travelToArrive) {
		this.travelToArrive = travelToArrive;
	}

	public BigDecimal getSagWardrobe() {
		return sagWardrobe;
	}

	public void setSagWardrobe(BigDecimal sagWardrobe) {
		this.sagWardrobe = sagWardrobe;
	}

	public BigDecimal getSagStuntAdjustment() {
		return sagStuntAdjustment;
	}

	public void setSagStuntAdjustment(BigDecimal sagStuntAdjustment) {
		this.sagStuntAdjustment = sagStuntAdjustment;
	}

	public BigDecimal getSagSmokePay() {
		return sagSmokePay;
	}

	public void setSagSmokePay(BigDecimal sagSmokePay) {
		this.sagSmokePay = sagSmokePay;
	}

	public BigDecimal getSagWetPay() {
		return sagWetPay;
	}

	public void setSagWetPay(BigDecimal sagWetPay) {
		this.sagWetPay = sagWetPay;
	}

	public BigDecimal getSagNudePay() {
		return sagNudePay;
	}

	public void setSagNudePay(BigDecimal sagNudePay) {
		this.sagNudePay = sagNudePay;
	}

	public BigDecimal getRvHours() {
		return rvHours;
	}

	public void setRvHours(BigDecimal rvHours) {
		this.rvHours = rvHours;
	}

	public BigDecimal getRvHoursOverride() {
		return rvHoursOverride;
	}

	public void setRvHoursOverride(BigDecimal rvHoursOverride) {
		this.rvHoursOverride = rvHoursOverride;
	}

	public int getIsWet() {
		return isWet;
	}

	public void setIsWet(int isWet) {
		this.isWet = isWet;
	}

	public int getIsSmoke() {
		return isSmoke;
	}

	public void setIsSmoke(int isSmoke) {
		this.isSmoke = isSmoke;
	}

	public int getIsDust() {
		return isDust;
	}

	public void setIsDust(int isDust) {
		this.isDust = isDust;
	}

	public int getIsSnow() {
		return isSnow;
	}

	public void setIsSnow(int isSnow) {
		this.isSnow = isSnow;
	}

	public int getIsWig() {
		return isWig;
	}

	public void setIsWig(int isWig) {
		this.isWig = isWig;
	}

	public int getIsMakeup() {
		return isMakeup;
	}

	public void setIsMakeup(int isMakeup) {
		this.isMakeup = isMakeup;
	}

	public int getIsAdditionalSpot() {
		return isAdditionalSpot;
	}

	public void setIsAdditionalSpot(int isAdditionalSpot) {
		this.isAdditionalSpot = isAdditionalSpot;
	}

	public int getIsPhotoDouble() {
		return isPhotoDouble;
	}

	public void setIsPhotoDouble(int isPhotoDouble) {
		this.isPhotoDouble = isPhotoDouble;
	}

	public int getIsIntegration() {
		return isIntegration;
	}

	public void setIsIntegration(int isIntegration) {
		this.isIntegration = isIntegration;
	}

	public int getIsForeignUse() {
		return isForeignUse;
	}

	public void setIsForeignUse(int isForeignUse) {
		this.isForeignUse = isForeignUse;
	}

	public BigDecimal getBump() {
		return bump;
	}

	public void setBump(BigDecimal bump) {
		this.bump = bump;
	}

	public BigDecimal getDayProdFee() {
		return dayProdFee;
	}

	public void setDayProdFee(BigDecimal dayProdFee) {
		this.dayProdFee = dayProdFee;
	}

	public BigDecimal getDayProdFeeCap() {
		return dayProdFeeCap;
	}

	public void setDayProdFeeCap(BigDecimal dayProdFeeCap) {
		this.dayProdFeeCap = dayProdFeeCap;
	}

	public BigDecimal getDayDistantProdFee() {
		return dayDistantProdFee;
	}

	public void setDayDistantProdFee(BigDecimal dayDistantProdFee) {
		this.dayDistantProdFee = dayDistantProdFee;
	}

	public BigDecimal getDayDistantProdFeeCap() {
		return dayDistantProdFeeCap;
	}

	public void setDayDistantProdFeeCap(BigDecimal dayDistantProdFeeCap) {
		this.dayDistantProdFeeCap = dayDistantProdFeeCap;
	}

	public BigDecimal getAllowance() {
		return allowance;
	}

	public void setAllowance(BigDecimal allowance) {
		this.allowance = allowance;
	}

	public BigDecimal getOtherAdjustment() {
		return otherAdjustment;
	}

	public void setOtherAdjustment(BigDecimal otherAdjustment) {
		this.otherAdjustment = otherAdjustment;
	}

	public int getStuntAdjustment() {
		return stuntAdjustment;
	}

	public void setStuntAdjustment(int stuntAdjustment) {
		this.stuntAdjustment = stuntAdjustment;
	}

	public int getIsDayEndedInGold() {
		return isDayEndedInGold;
	}

	public void setIsDayEndedInGold(int isDayEndedInGold) {
		this.isDayEndedInGold = isDayEndedInGold;
	}

	public BigDecimal getPensionHours() {
		return pensionHours;
	}

	public void setPensionHours(BigDecimal pensionHours) {
		this.pensionHours = pensionHours;
	}

	public BigDecimal getActualUnPaidTravelHours() {
		return actualUnPaidTravelHours;
	}

	public void setActualUnPaidTravelHours(BigDecimal actualUnPaidTravelHours) {
		this.actualUnPaidTravelHours = actualUnPaidTravelHours;
	}

	public BigDecimal getUnWorkedPaidHours() {
		return unWorkedPaidHours;
	}

	public void setUnWorkedPaidHours(BigDecimal unWorkedPaidHours) {
		this.unWorkedPaidHours = unWorkedPaidHours;
	}

	public int getIsWorkTotalIncludeTravel() {
		return isWorkTotalIncludeTravel;
	}

	public void setIsWorkTotalIncludeTravel(int isWorkTotalIncludeTravel) {
		this.isWorkTotalIncludeTravel = isWorkTotalIncludeTravel;
	}

	public BigDecimal getVenueHighHours() {
		return venueHighHours;
	}

	public void setVenueHighHours(BigDecimal venueHighHours) {
		this.venueHighHours = venueHighHours;
	}

	public BigDecimal getVenueHighMaintenance() {
		return venueHighMaintenance;
	}

	public void setVenueHighMaintenance(BigDecimal venueHighMaintenance) {
		this.venueHighMaintenance = venueHighMaintenance;
	}

	public BigDecimal getVenueConstructHours() {
		return venueConstructHours;
	}

	public void setVenueConstructHours(BigDecimal venueConstructHours) {
		this.venueConstructHours = venueConstructHours;
	}

	public BigDecimal getVenueConstructMaintenance() {
		return venueConstructMaintenance;
	}

	public void setVenueConstructMaintenance(BigDecimal venueConstructMaintenance) {
		this.venueConstructMaintenance = venueConstructMaintenance;
	}

	public BigDecimal getVenueRiggingHours() {
		return venueRiggingHours;
	}

	public void setVenueRiggingHours(BigDecimal venueRiggingHours) {
		this.venueRiggingHours = venueRiggingHours;
	}

	public BigDecimal getVenueRiggingMaintenance() {
		return venueRiggingMaintenance;
	}

	public void setVenueRiggingMaintenance(BigDecimal venueRiggingMaintenance) {
		this.venueRiggingMaintenance = venueRiggingMaintenance;
	}

	public BigDecimal getVenueLoading100() {
		return venueLoading100;
	}

	public void setVenueLoading100(BigDecimal venueLoading100) {
		this.venueLoading100 = venueLoading100;
	}

	public BigDecimal getVenueLoading150() {
		return venueLoading150;
	}

	public void setVenueLoading150(BigDecimal venueLoading150) {
		this.venueLoading150 = venueLoading150;
	}

	public BigDecimal getVenueLoading200() {
		return venueLoading200;
	}

	public void setVenueLoading200(BigDecimal venueLoading200) {
		this.venueLoading200 = venueLoading200;
	}

	public int getIsTruckLoadingBump() {
		return isTruckLoadingBump;
	}

	public void setIsTruckLoadingBump(int isTruckLoadingBump) {
		this.isTruckLoadingBump = isTruckLoadingBump;
	}

	public BigDecimal getJob100() {
		return job100;
	}

	public void setJob100(BigDecimal job100) {
		this.job100 = job100;
	}

	public BigDecimal getJob150() {
		return job150;
	}

	public void setJob150(BigDecimal job150) {
		this.job150 = job150;
	}

	public BigDecimal getJob200() {
		return job200;
	}

	public void setJob200(BigDecimal job200) {
		this.job200 = job200;
	}

	public BigDecimal getPunchTimeIn() {
		return punchTimeIn;
	}

	public void setPunchTimeIn(BigDecimal punchTimeIn) {
		this.punchTimeIn = punchTimeIn;
	}

	public BigDecimal getPunchTimeMeal1Out() {
		return punchTimeMeal1Out;
	}

	public void setPunchTimeMeal1Out(BigDecimal punchTimeMeal1Out) {
		this.punchTimeMeal1Out = punchTimeMeal1Out;
	}

	public BigDecimal getPunchTimeMeal1In() {
		return punchTimeMeal1In;
	}

	public void setPunchTimeMeal1In(BigDecimal punchTimeMeal1In) {
		this.punchTimeMeal1In = punchTimeMeal1In;
	}

	public BigDecimal getPunchTimeOut() {
		return punchTimeOut;
	}

	public void setPunchTimeOut(BigDecimal punchTimeOut) {
		this.punchTimeOut = punchTimeOut;
	}

	public int getIsVenueMealPaid() {
		return isVenueMealPaid;
	}

	public void setIsVenueMealPaid(int isVenueMealPaid) {
		this.isVenueMealPaid = isVenueMealPaid;
	}

	public BigDecimal getVenueBaseMaintenance100() {
		return venueBaseMaintenance100;
	}

	public void setVenueBaseMaintenance100(BigDecimal venueBaseMaintenance100) {
		this.venueBaseMaintenance100 = venueBaseMaintenance100;
	}

	public BigDecimal getVenueBaseMaintenance150() {
		return venueBaseMaintenance150;
	}

	public void setVenueBaseMaintenance150(BigDecimal venueBaseMaintenance150) {
		this.venueBaseMaintenance150 = venueBaseMaintenance150;
	}

	public BigDecimal getVenueBaseMaintenance200() {
		return venueBaseMaintenance200;
	}

	public void setVenueBaseMaintenance200(BigDecimal venueBaseMaintenance200) {
		this.venueBaseMaintenance200 = venueBaseMaintenance200;
	}

	public BigDecimal getWorked1xHours() {
		return worked1xHours;
	}

	public void setWorked1xHours(BigDecimal worked1xHours) {
		this.worked1xHours = worked1xHours;
	}

	public BigDecimal getWorkedAllHours() {
		return workedAllHours;
	}

	public void setWorkedAllHours(BigDecimal workedAllHours) {
		this.workedAllHours = workedAllHours;
	}

	public BigDecimal getPaid1xHours() {
		return paid1xHours;
	}

	public void setPaid1xHours(BigDecimal paid1xHours) {
		this.paid1xHours = paid1xHours;
	}

	public BigDecimal getPaidAllHours() {
		return paidAllHours;
	}

	public void setPaidAllHours(BigDecimal paidAllHours) {
		this.paidAllHours = paidAllHours;
	}

	public int getIsHourcardDay() {
		return isHourcardDay;
	}

	public void setIsHourcardDay(int isHourcardDay) {
		this.isHourcardDay = isHourcardDay;
	}

	public Date getUpdatedOn() {
		return updatedOn;
	}

	public void setUpdatedOn(Date updatedOn) {
		this.updatedOn = updatedOn;
	}

	public int getUpdatedBy() {
		return updatedBy;
	}

	public void setUpdatedBy(int updatedBy) {
		this.updatedBy = updatedBy;
	}

	public String getSickOrVacation() {
		return sickOrVacation;
	}

	public void setSickOrVacation(String sickOrVacation) {
		this.sickOrVacation = sickOrVacation;
	}

	public BigDecimal getSickOrVacationHours() {
		return sickOrVacationHours;
	}

	public void setSickOrVacationHours(BigDecimal sickOrVacationHours) {
		this.sickOrVacationHours = sickOrVacationHours;
	}

	public Integer getOtRuleId() {
		return otRuleId;
	}

	public void setOtRuleId(Integer otRuleId) {
		this.otRuleId = otRuleId;
	}

	public Integer getMpRuleId() {
		return mpRuleId;
	}

	public void setMpRuleId(Integer mpRuleId) {
		this.mpRuleId = mpRuleId;
	}

	public Integer getCdRuleId() {
		return cdRuleId;
	}

	public void setCdRuleId(Integer cdRuleId) {
		this.cdRuleId = cdRuleId;
	}

	public Integer getCodRuleId() {
		return codRuleId;
	}

	public void setCodRuleId(Integer codRuleId) {
		this.codRuleId = codRuleId;
	}

	public Integer getRvRuleId() {
		return rvRuleId;
	}

	public void setRvRuleId(Integer rvRuleId) {
		this.rvRuleId = rvRuleId;
	}

	public Integer getNpRuleId() {
		return npRuleId;
	}

	public void setNpRuleId(Integer npRuleId) {
		this.npRuleId = npRuleId;
	}

	public String getWorkEndDate() {
		return workEndDate;
	}

	public void setWorkEndDate(String workEndDate) {
		this.workEndDate = workEndDate;
	}

	public String getRateUnits() {
		return rateUnits;
	}

	public void setRateUnits(String rateUnits) {
		this.rateUnits = rateUnits;
	}

	public int getForceAlreadyProcessed() {
		return forceAlreadyProcessed;
	}

	public void setForceAlreadyProcessed(int forceAlreadyProcessed) {
		this.forceAlreadyProcessed = forceAlreadyProcessed;
	}

	public BigDecimal getMpAmount() {
		return mpAmount;
	}

	public void setMpAmount(BigDecimal mpAmount) {
		this.mpAmount = mpAmount;
	}

	public int getMeal1Units() {
		return meal1Units;
	}

	public void setMeal1Units(int meal1Units) {
		this.meal1Units = meal1Units;
	}

	public int getMeal2Units() {
		return meal2Units;
	}

	public void setMeal2Units(int meal2Units) {
		this.meal2Units = meal2Units;
	}

	public BigDecimal getNpAmount() {
		return npAmount;
	}

	public void setNpAmount(BigDecimal npAmount) {
		this.npAmount = npAmount;
	}

	public BigDecimal getNp1xAmount() {
		return np1xAmount;
	}

	public void setNp1xAmount(BigDecimal np1xAmount) {
		this.np1xAmount = np1xAmount;
	}

	public BigDecimal getLongDayAmount() {
		return longDayAmount;
	}

	public void setLongDayAmount(BigDecimal longDayAmount) {
		this.longDayAmount = longDayAmount;
	}

	public BigDecimal getRvCalculatedGross() {
		return rvCalculatedGross;
	}

	public void setRvCalculatedGross(BigDecimal rvCalculatedGross) {
		this.rvCalculatedGross = rvCalculatedGross;
	}

	public BigDecimal getRvCalculatedHours() {
		return rvCalculatedHours;
	}

	public void setRvCalculatedHours(BigDecimal rvCalculatedHours) {
		this.rvCalculatedHours = rvCalculatedHours;
	}

	public String getHolidayName() {
		return holidayName;
	}

	public void setHolidayName(String holidayName) {
		this.holidayName = holidayName;
	}

	public String getOtRuleName() {
		return otRuleName;
	}

	public void setOtRuleName(String otRuleName) {
		this.otRuleName = otRuleName;
	}

	public String getNpRuleName() {
		return npRuleName;
	}

	public void setNpRuleName(String npRuleName) {
		this.npRuleName = npRuleName;
	}

	public String getMpRuleName() {
		return mpRuleName;
	}

	public void setMpRuleName(String mpRuleName) {
		this.mpRuleName = mpRuleName;
	}

	public String getCodRuleName() {
		return codRuleName;
	}

	public void setCodRuleName(String codRuleName) {
		this.codRuleName = codRuleName;
	}

	public String getCdRuleName() {
		return cdRuleName;
	}

	public void setCdRuleName(String cdRuleName) {
		this.cdRuleName = cdRuleName;
	}

	public String getRvRuleName() {
		return rvRuleName;
	}

	public void setRvRuleName(String rvRuleName) {
		this.rvRuleName = rvRuleName;
	}

	public BigDecimal getMinimumCallHours() {
		return minimumCallHours;
	}

	public void setMinimumCallHours(BigDecimal minimumCallHours) {
		this.minimumCallHours = minimumCallHours;
	}

	public String getDayWorkState() {
		return dayWorkState;
	}

	public void setDayWorkState(String dayWorkState) {
		this.dayWorkState = dayWorkState;
	}

	public BigDecimal getLastUsedMultiplier() {
		return lastUsedMultiplier;
	}

	public void setLastUsedMultiplier(BigDecimal lastUsedMultiplier) {
		this.lastUsedMultiplier = lastUsedMultiplier;
	}

	public BigDecimal getLastUsedRate() {
		return lastUsedRate;
	}

	public void setLastUsedRate(BigDecimal lastUsedRate) {
		this.lastUsedRate = lastUsedRate;
	}

	public BigDecimal getElapsedHours() {
		return elapsedHours;
	}

	public void setElapsedHours(BigDecimal elapsedHours) {
		this.elapsedHours = elapsedHours;
	}

	public BigDecimal getDeficitHours() {
		return deficitHours;
	}

	public void setDeficitHours(BigDecimal deficitHours) {
		this.deficitHours = deficitHours;
	}

	public BigDecimal getActaulHours() {
		return actaulHours;
	}

	public void setActaulHours(BigDecimal actaulHours) {
		this.actaulHours = actaulHours;
	}

	public List<TimecardGrossDto> getTimecardGrossList() {
		return timecardGrossList;
	}

	public void setTimecardGrossList(List<TimecardGrossDto> timecardGrossList) {
		this.timecardGrossList = timecardGrossList;
	}

	public int getIsCodRuleChangeDay() {
		return isCodRuleChangeDay;
	}

	public void setIsCodRuleChangeDay(int isCodRuleChangeDay) {
		this.isCodRuleChangeDay = isCodRuleChangeDay;
	}

	public int getIsCodRuleChangeStartDay() {
		return isCodRuleChangeStartDay;
	}

	public void setIsCodRuleChangeStartDay(int isCodRuleChangeStartDay) {
		this.isCodRuleChangeStartDay = isCodRuleChangeStartDay;
	}

	public int getPriorityDay() {
		return priorityDay;
	}

	public void setPriorityDay(int priorityDay) {
		this.priorityDay = priorityDay;
	}

	public Map<Integer, List<HtgDayPunchData>> getNpDetails() {
		return npDetails;
	}

	public void setNpDetails(Map<Integer, List<HtgDayPunchData>> npDetails) {
		this.npDetails = npDetails;
	}

	public BigDecimal getPensionGross() {
		return pensionGross;
	}

	public void setPensionGross(BigDecimal pensionGross) {
		this.pensionGross = pensionGross;
	}

	public BigDecimal getPensionUnits() {
		return pensionUnits;
	}

	public void setPensionUnits(BigDecimal pensionUnits) {
		this.pensionUnits = pensionUnits;
	}

	public Integer getIsDisallowInOutTimes() {
		return isDisallowInOutTimes;
	}

	public void setIsDisallowInOutTimes(Integer isDisallowInOutTimes) {
		this.isDisallowInOutTimes = isDisallowInOutTimes;
	}

	public Integer getSohRuleId() {
		return sohRuleId;
	}

	public void setSohRuleId(Integer sohRuleId) {
		this.sohRuleId = sohRuleId;
	}

	public String getSohRuleName() {
		return sohRuleName;
	}

	public void setSohRuleName(String sohRuleName) {
		this.sohRuleName = sohRuleName;
	}

	public void setTimeCardTrackingId(String timeCardTrackingId) {
		this.timeCardTrackingId = timeCardTrackingId;
	}

	public void setTcDocumentPageNumbers(String tcDocumentPageNumbers) {
		this.tcDocumentPageNumbers = tcDocumentPageNumbers;
	}

	public void setDefaultMsgs(String defaultMsgs) {
		this.defaultMsgs = defaultMsgs;
	}

	public void setIsErrored(Integer isErrored) {
		this.isErrored = isErrored;
	}
}
