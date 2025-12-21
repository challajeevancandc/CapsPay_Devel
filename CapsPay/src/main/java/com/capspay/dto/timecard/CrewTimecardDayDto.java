package com.capspay.dto.timecard;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.Date;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import com.capspay.dto.htg.HtgDayPunchData;

public class CrewTimecardDayDto implements Serializable {

	private static final long serialVersionUID = 1L;

	private Long timecardDayId;

	private Long timecardHeaderId;

	private Integer contractId = 0;

	private int gridIndex = 0;
	private Integer locationId;
	private String locationCode; // not in use
	private Integer projectLocationId = 0;
	private Integer clientProductionJobNumberId = 0;
	private Integer occupationId; // not in use
	private String occupationCode;
	private Integer contractUnionScheduleOccupationId = 0; // not in use
	private String jobTitle;
	private String gridDate;
	private String startOfWeek;
	private int gridConsecutiveDay = 0;
	private int gridDayNumber = 0;
	private String workStatus;
	private String workStatusDescription;
	private String workZone;
	private String workZoneDescription; // not in use

	private BigDecimal payRate = BigDecimal.ZERO;
	private BigDecimal scaleOtRate = BigDecimal.ZERO;
	private BigDecimal hourlyPayRate = BigDecimal.ZERO;
	private BigDecimal hourlyScaleRate = BigDecimal.ZERO;
	private BigDecimal hourlyOtRate = BigDecimal.ZERO;
	private BigDecimal otPremiumBasedOn = BigDecimal.ZERO;
	private BigDecimal guaranteeHours = BigDecimal.ZERO;
	/*
	 * private int isWaiveMp1; private int isWaiveMp2; private int isWaiveNp;
	 * private int isWaive150;
	 */
	private int isApplyGracePeriod1 = 0;
	private int isApplyGracePeriod2 = 0;
	private int isApplyWrapPeriod = 0;
	private int isAutoApplyWrapGrace = 0;
	private int isWork = 0;
	private int isProduction = 0;
	private int isIdle = 0;
	// private int isStuntAdjustment;
	private Integer isHoliday = 0;
	private int isTravel = 0;

	private Integer isWaiveMp1 = 0;
	private Integer isWaiveMp2 = 0;
	/*
	 * private int isWorkZone; private int isTravelToLeave; private int
	 * isTravelToArrive; private int isUnPaidTravelHoursTo;
	 */
	private BigDecimal sagMakeUpWardToIn = BigDecimal.ZERO;
	private BigDecimal sagMakeUpWardToOut = BigDecimal.ZERO;
	private BigDecimal sagMakeUpWardFromIn = BigDecimal.ZERO;
	private BigDecimal sagMakeUpWardFromOut = BigDecimal.ZERO;
	private BigDecimal timeIn = BigDecimal.ZERO;
	private Integer isNdb = 0;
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
	private BigDecimal prodFee = BigDecimal.ZERO; // not in ui
	private BigDecimal prodFeeCap = BigDecimal.ZERO; // not in ui
	private BigDecimal distantProdFee = BigDecimal.ZERO; /// not in ui
	private BigDecimal distantProdFeeCap = BigDecimal.ZERO;/// not in ui
	private String prodFeeUnits; /// not in ui
	private BigDecimal allowance = BigDecimal.ZERO;
	private BigDecimal otherAdjustment = BigDecimal.ZERO;
	private int stuntAdjustment = 0; // not in use
	private int isDayEndedInGold = 0; // not in ui
	private BigDecimal pensionHours = BigDecimal.ZERO; // not in ui
	private BigDecimal actualUnPaidTravelHours = BigDecimal.ZERO; // not in ui
	private int isCalcProdFee = 0; // not in ui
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
	private Integer deleted = 0;
	private Integer updateCount = 0;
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
	private String workStartDate; // not in ui
	private String workEndDate; // not in ui
	private String unionId;
	private String rateUnits; // not in ui
	private BigDecimal scaleRate = BigDecimal.ZERO;
	private Integer unionLocalId = 0;
	private int isCalcError = 0; // not in ui
	private String geocode;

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
	

	private Integer isContractUnionHoliday = 0;
	private String holidayName; // not in ui
	private String otRuleName;
	private String npRuleName;
	private String mpRuleName;
	private String codRuleName;
	private String cdRuleName;
	private String rvRuleName;

	private BigDecimal minimumCallHours = BigDecimal.ZERO;

	private BigDecimal stateMinimumCallHours = BigDecimal.ZERO;

	private String workState;

	private int isPayProdFee = 0; // not in ui
	
	private BigDecimal lastUsedMultiplier = BigDecimal.ZERO;
	private BigDecimal lastUsedRate = BigDecimal.ZERO;
	
	private BigDecimal elapsedHours = BigDecimal.ZERO;
	private BigDecimal deficitHours = BigDecimal.ZERO;
	private BigDecimal actaulHours =  BigDecimal.ZERO;
	private BigDecimal totalGross =  BigDecimal.ZERO;
	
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
	private int isRateLessThanExemptWage;

	private BigDecimal crewCallTime;

    private BigDecimal workHoursMoreThan;
    private BigDecimal minCall;

	private Integer is111MpApproved = 0;

	public Long getTimecardDayId() {
		return timecardDayId;
	}

	public void setTimecardDayId(Long timecardDayId) {
		this.timecardDayId = timecardDayId;
	}

	public Long getTimecardHeaderId() {
		return timecardHeaderId;
	}

	public void setTimecardHeaderId(Long timecardHeaderId) {
		this.timecardHeaderId = timecardHeaderId;
	}

	public Integer getContractId() {
		return contractId;
	}

	public void setContractId(Integer contractId) {
		this.contractId = contractId;
	}

	public int getGridIndex() {
		return gridIndex;
	}

	public void setGridIndex(int gridIndex) {
		this.gridIndex = gridIndex;
	}

	public Integer getLocationId() {
		return locationId;
	}

	public void setLocationId(Integer locationId) {
		this.locationId = locationId;
	}

	public String getLocationCode() {
		return locationCode;
	}

	public void setLocationCode(String locationCode) {
		this.locationCode = locationCode;
	}

	public Integer getProjectLocationId() {
		return projectLocationId;
	}

	public void setProjectLocationId(Integer projectLocationId) {
		this.projectLocationId = projectLocationId;
	}

	public Integer getClientProductionJobNumberId() {
		return clientProductionJobNumberId;
	}

	public void setClientProductionJobNumberId(Integer clientProductionJobNumberId) {
		this.clientProductionJobNumberId = clientProductionJobNumberId;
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

	public void setContractUnionScheduleOccupationId(Integer contractUnionScheduleOccupationId) {
		this.contractUnionScheduleOccupationId = contractUnionScheduleOccupationId;
	}

	public String getJobTitle() {
		return jobTitle;
	}

	public void setJobTitle(String jobTitle) {
		this.jobTitle = jobTitle;
	}

	public String getGridDate() {
		return gridDate;
	}

	public void setGridDate(String gridDate) {
		this.gridDate = gridDate;
	}

	public String getStartOfWeek() {
		return startOfWeek;
	}

	public void setStartOfWeek(String startOfWeek) {
		this.startOfWeek = startOfWeek;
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

	public BigDecimal getPayRate() {
		return payRate;
	}

	public void setPayRate(BigDecimal payRate) {
		this.payRate = payRate;
	}

	public BigDecimal getScaleOtRate() {
		return scaleOtRate;
	}

	public void setScaleOtRate(BigDecimal scaleOtRate) {
		this.scaleOtRate = scaleOtRate;
	}

	public BigDecimal getHourlyPayRate() {
		return hourlyPayRate;
	}

	public void setHourlyPayRate(BigDecimal hourlyPayRate) {
		this.hourlyPayRate = hourlyPayRate;
	}

	public BigDecimal getHourlyScaleRate() {
		return hourlyScaleRate;
	}

	public void setHourlyScaleRate(BigDecimal hourlyScaleRate) {
		this.hourlyScaleRate = hourlyScaleRate;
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

	public BigDecimal getGuaranteeHours() {
		return guaranteeHours;
	}

	public void setGuaranteeHours(BigDecimal guaranteeHours) {
		this.guaranteeHours = guaranteeHours;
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

	public int getIsAutoApplyWrapGrace() {
		return isAutoApplyWrapGrace;
	}

	public void setIsAutoApplyWrapGrace(int isAutoApplyWrapGrace) {
		this.isAutoApplyWrapGrace = isAutoApplyWrapGrace;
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

	public Integer getIsHoliday() {
		return isHoliday;
	}

	public void setIsHoliday(Integer isHoliday) {
		this.isHoliday = isHoliday;
	}

	public int getIsTravel() {
		return isTravel;
	}

	public void setIsTravel(int isTravel) {
		this.isTravel = isTravel;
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

	public Integer getIsNdb() {
		return isNdb;
	}

	public void setIsNdb(Integer isNdb) {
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

	public int getIsCalcProdFee() {
		return isCalcProdFee;
	}

	public void setIsCalcProdFee(int isCalcProdFee) {
		this.isCalcProdFee = isCalcProdFee;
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

	public String getWorkStartDate() {
		return workStartDate;
	}

	public void setWorkStartDate(String workStartDate) {
		this.workStartDate = workStartDate;
	}

	public String getWorkEndDate() {
		return workEndDate;
	}

	public void setWorkEndDate(String workEndDate) {
		this.workEndDate = workEndDate;
	}

	public String getUnionId() {
		return unionId;
	}

	public void setUnionId(String unionId) {
		this.unionId = unionId;
	}

	public String getRateUnits() {
		return rateUnits;
	}

	public void setRateUnits(String rateUnits) {
		this.rateUnits = rateUnits;
	}

	public BigDecimal getScaleRate() {
		return scaleRate;
	}

	public void setScaleRate(BigDecimal scaleRate) {
		this.scaleRate = scaleRate;
	}

	public Integer getUnionLocalId() {
		return unionLocalId;
	}

	public void setUnionLocalId(Integer unionLocalId) {
		this.unionLocalId = unionLocalId;
	}

	public int getIsCalcError() {
		return isCalcError;
	}

	public void setIsCalcError(int isCalcError) {
		this.isCalcError = isCalcError;
	}

	public BigDecimal getMpAmount() {
		return mpAmount;
	}

	public void setMpAmount(BigDecimal mpAmount) {
		this.mpAmount = mpAmount;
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

	public Integer getIsContractUnionHoliday() {
		return isContractUnionHoliday;
	}

	public void setIsContractUnionHoliday(Integer isContractUnionHoliday) {
		this.isContractUnionHoliday = isContractUnionHoliday;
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

	public String getWorkState() {
		return workState;
	}

	public void setWorkState(String workState) {
		this.workState = workState;
	}

	public int getIsPayProdFee() {
		return isPayProdFee;
	}

	public void setIsPayProdFee(int isPayProdFee) {
		this.isPayProdFee = isPayProdFee;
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

	public List<TimecardGrossDto> getTimecardGrossList() {
		return timecardGrossList;
	}

	public void setTimecardGrossList(List<TimecardGrossDto> timecardGrossList) {
		this.timecardGrossList = timecardGrossList;
	}

	public String getGeocode() {
		return geocode;
	}

	public void setGeocode(String geocode) {
		this.geocode = geocode;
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

	public BigDecimal getTotalGross() {
		return totalGross;
	}

	public void setTotalGross(BigDecimal totalGross) {
		this.totalGross = totalGross;
	}

	public BigDecimal getLongDayAmount() {
		return longDayAmount;
	}

	public void setLongDayAmount(BigDecimal longDayAmount) {
		this.longDayAmount = longDayAmount;
	}

	public void setForceAlreadyProcessed(int forceAlreadyProcessed) {
		this.forceAlreadyProcessed = forceAlreadyProcessed;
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

	public int getForceAlreadyProcessed() {
		return forceAlreadyProcessed;
	}

	public String getRvRuleName() {
		return rvRuleName;
	}

	public void setRvRuleName(String rvRuleName) {
		this.rvRuleName = rvRuleName;
	}

	public Integer getMpRuleId() {
		return mpRuleId;
	}

	public void setMpRuleId(Integer mpRuleId) {
		this.mpRuleId = mpRuleId;
	}

	public int getPriorityDay() {
		return priorityDay;
	}

	public void setPriorityDay(int priorityDay) {
		this.priorityDay = priorityDay;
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
	public int getIsRateLessThanExemptWage() {
		return isRateLessThanExemptWage;
	}

	public void setIsRateLessThanExemptWage(int isRateLessThanExemptWage) {
		this.isRateLessThanExemptWage = isRateLessThanExemptWage;
	}

	public BigDecimal getCrewCallTime() {
		return crewCallTime;
	}

	public void setCrewCallTime(BigDecimal crewCallTime) {
		this.crewCallTime = crewCallTime;
	}

    public  BigDecimal getWorkHoursMoreThan() {
        return workHoursMoreThan;
    }

    public void setWorkHoursMoreThan(BigDecimal workHoursMoreThan) {
        this.workHoursMoreThan = workHoursMoreThan;
    }

    public BigDecimal getMinCall() {
        return minCall;
    }

    public void setMinCall(BigDecimal minCall) {
        this.minCall = minCall;
    }

	public Integer getIs111MpApproved() { return is111MpApproved; }

	public void setIs111MpApproved(Integer is111MpApproved) { this.is111MpApproved = is111MpApproved; }
}