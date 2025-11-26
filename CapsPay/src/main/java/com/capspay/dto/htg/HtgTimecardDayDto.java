package com.capspay.dto.htg;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import com.capspay.dto.timecard.TimecardGrossDto;

public class HtgTimecardDayDto implements Serializable {

	private static final long serialVersionUID = 1L;

	private Integer contractUnionScheduleOccupationId;

	private String gridDate;
	private String workStatus;
	private String workStatusDescription;
	private int gridConsecutiveDay;
	private int gridDayNumber;
	private String workZone;
	private String workZoneDescription;

	private BigDecimal timeIn = BigDecimal.ZERO;
	private BigDecimal timeOut = BigDecimal.ZERO;

	private BigDecimal sagMakeUpWardToIn = BigDecimal.ZERO;
	private BigDecimal sagMakeUpWardToOut = BigDecimal.ZERO;
	private BigDecimal sagMakeUpWardFromIn = BigDecimal.ZERO;
	private BigDecimal sagMakeUpWardFromOut = BigDecimal.ZERO;

	private int isNdb;
	private BigDecimal ndbTimeIn = BigDecimal.ZERO;
	private BigDecimal ndbTimeOut = BigDecimal.ZERO;

	private BigDecimal meal1TimeOut = BigDecimal.ZERO;
	private BigDecimal meal1TimeIn = BigDecimal.ZERO;
	private int isWalkingMeal1;

	private BigDecimal meal2TimeOut = BigDecimal.ZERO;
	private BigDecimal meal2TimeIn = BigDecimal.ZERO;
	private int isWalkingMeal2;

	private Integer isHalfDay=0;

	private BigDecimal travelHours = BigDecimal.ZERO; // Drive Time
	private BigDecimal unPaidTravelHoursFrom = BigDecimal.ZERO;
	private BigDecimal unPaidTravelHoursTo = BigDecimal.ZERO;
	private BigDecimal travelFromLeave = BigDecimal.ZERO;
	private BigDecimal travelFromArrive = BigDecimal.ZERO;
	private BigDecimal travelToLeave = BigDecimal.ZERO;
	private BigDecimal travelToArrive = BigDecimal.ZERO;

	private BigDecimal bump = BigDecimal.ZERO;

	private int isApplyGracePeriod1;
	private int isApplyGracePeriod2;
	private int isApplyWrapPeriod;
	private int isAutoApplyWrapGrace;
	private int isWork;
	private int isProduction;
	private int isIdle;
	private int isHoliday;
	private int isTravel;

	private Integer isWaiveMp1;
	private Integer isWaiveMp2;

	private Integer otRuleId;
	private Integer mpRuleId;
	private Integer cdRuleId;
	private Integer codRuleId;
	private Integer rvRuleId;
	private Integer npRuleId;

	// Venue
	private int isVenueMealPaid;

	// Only for HTG Calculation

	private int forceAlreadyProcessed = 0;
	private BigDecimal mpAmount = BigDecimal.ZERO;
	private int meal1Units = 0;
	private int meal2Units = 0;

	private BigDecimal pensionHours = BigDecimal.ZERO;
	private BigDecimal timeSetDismissal = BigDecimal.ZERO; // TODO Functionality

	private BigDecimal npAmount = BigDecimal.ZERO;
	private BigDecimal np1xAmount = BigDecimal.ZERO;

	private BigDecimal longDayAmount = BigDecimal.ZERO;

	private BigDecimal rvCalculatedGross = BigDecimal.ZERO;
	private BigDecimal rvCalculatedHours = BigDecimal.ZERO;

	private int isContractUnionHoliday;
	private String holidayName; // not in ui
	private String otRuleName;
	private String npRuleName;
	private String mpRuleName;
	private String codRuleName;
	private String cdRuleName;
	private String rvRuleName;

	private BigDecimal minimumCallHours = BigDecimal.ZERO;

	private BigDecimal stateMinimumCallHours = BigDecimal.ZERO;

	private HtgCdRule cdRule;

	private String workState;

	private int isPayProdFee;
	private BigDecimal prodFee = BigDecimal.ZERO;

	private BigDecimal lastUsedMultiplier;
	private BigDecimal lastUsedRate;

	private BigDecimal elapsedHours = BigDecimal.ZERO;
	private BigDecimal deficitHours = BigDecimal.ZERO;
	private BigDecimal actaulHours = BigDecimal.ZERO;
	private BigDecimal totalGross = BigDecimal.ZERO;

	private BigDecimal payRate = BigDecimal.ZERO;
	private BigDecimal scaleOtRate = BigDecimal.ZERO;
	private BigDecimal hourlyPayRate = BigDecimal.ZERO;
	private BigDecimal hourlyScaleRate = BigDecimal.ZERO;
	private BigDecimal hourlyOtRate = BigDecimal.ZERO;
	private BigDecimal otPremiumBasedOn = BigDecimal.ZERO;
	private BigDecimal guaranteeHours = BigDecimal.ZERO;

	private BigDecimal paid1xHours = BigDecimal.ZERO;
	private BigDecimal paidAllHours = BigDecimal.ZERO;
	private Integer deleted;
	private Integer locationId;

	private BigDecimal actualUnPaidTravelHours;

	private List<TimecardGrossDto> timecardGrossList = new ArrayList<TimecardGrossDto>();

	private int isRateLessThanScale;
	private int isRateLessThanScaleOt;
	private int isRateLessThanStateMinWage;

	private int isMeal1Ignored = 0;
	private int isMeal2Ignored = 0;

	private String sickOrVacation;
	private BigDecimal sickOrVacationHours = BigDecimal.ZERO;
	private BigDecimal totalHours = BigDecimal.ZERO;
	
	private Map<Integer, List<HtgDayPunchData>> npDetails = new HashMap<Integer, List<HtgDayPunchData>>();
	private String sohRuleName;
	
	private Integer sohRuleId;

	private int isStateMinCallHours = 0;
    private BigDecimal workHoursMoreThan;
    private BigDecimal minCall;

	public Integer getContractUnionScheduleOccupationId() {
		return contractUnionScheduleOccupationId;
	}

	public void setContractUnionScheduleOccupationId(
			Integer contractUnionScheduleOccupationId) {
		this.contractUnionScheduleOccupationId = contractUnionScheduleOccupationId;
	}

	public String getGridDate() {
		return gridDate;
	}

	public void setGridDate(String gridDate) {
		this.gridDate = gridDate;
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

	public BigDecimal getTimeIn() {
		return timeIn;
	}

	public void setTimeIn(BigDecimal timeIn) {
		this.timeIn = timeIn;
	}

	public BigDecimal getTimeOut() {
		return timeOut;
	}

	public void setTimeOut(BigDecimal timeOut) {
		this.timeOut = timeOut;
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

	public int getIsNdb() {
		return isNdb;
	}

	public void setIsNdb(int isNdb) {
		this.isNdb = isNdb;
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

	public Integer getIsHalfDay() {
		return isHalfDay;
	}

	public void setIsHalfDay(Integer isHalfDay) {
		this.isHalfDay = isHalfDay;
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

	public BigDecimal getBump() {
		return bump;
	}

	public void setBump(BigDecimal bump) {
		this.bump = bump;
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

	public int getIsVenueMealPaid() {
		return isVenueMealPaid;
	}

	public void setIsVenueMealPaid(int isVenueMealPaid) {
		this.isVenueMealPaid = isVenueMealPaid;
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

	public BigDecimal getPensionHours() {
		return pensionHours;
	}

	public void setPensionHours(BigDecimal pensionHours) {
		this.pensionHours = pensionHours;
	}

	public BigDecimal getTimeSetDismissal() {
		return timeSetDismissal;
	}

	public void setTimeSetDismissal(BigDecimal timeSetDismissal) {
		this.timeSetDismissal = timeSetDismissal;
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

	public int getIsContractUnionHoliday() {
		return isContractUnionHoliday;
	}

	public void setIsContractUnionHoliday(int isContractUnionHoliday) {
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

	public BigDecimal getStateMinimumCallHours() {
		return stateMinimumCallHours;
	}

	public void setStateMinimumCallHours(BigDecimal stateMinimumCallHours) {
		this.stateMinimumCallHours = stateMinimumCallHours;
	}

	public HtgCdRule getCdRule() {
		return cdRule;
	}

	public void setCdRule(HtgCdRule cdRule) {
		this.cdRule = cdRule;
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

	public Integer getDeleted() {
		return deleted;
	}

	public void setDeleted(Integer deleted) {
		this.deleted = deleted;
	}

	public Integer getLocationId() {
		return locationId;
	}

	public void setLocationId(Integer locationId) {
		this.locationId = locationId;
	}

	public List<TimecardGrossDto> getTimecardGrossList() {
		return timecardGrossList;
	}

	public void setTimecardGrossList(List<TimecardGrossDto> timecardGrossList) {
		this.timecardGrossList = timecardGrossList;
	}

	public int getIsRateLessThanScale() {
		return isRateLessThanScale;
	}

	public void setIsRateLessThanScale(int isRateLessThanScale) {
		this.isRateLessThanScale = isRateLessThanScale;
	}

	public int getIsRateLessThanScaleOt() {
		return isRateLessThanScaleOt;
	}

	public void setIsRateLessThanScaleOt(int isRateLessThanScaleOt) {
		this.isRateLessThanScaleOt = isRateLessThanScaleOt;
	}

	public int getIsRateLessThanStateMinWage() {
		return isRateLessThanStateMinWage;
	}

	public void setIsRateLessThanStateMinWage(int isRateLessThanStateMinWage) {
		this.isRateLessThanStateMinWage = isRateLessThanStateMinWage;
	}

	public BigDecimal getActualUnPaidTravelHours() {
		return actualUnPaidTravelHours;
	}

	public void setActualUnPaidTravelHours(BigDecimal actualUnPaidTravelHours) {
		this.actualUnPaidTravelHours = actualUnPaidTravelHours;
	}

	public int getIsMeal1Ignored() {
		return isMeal1Ignored;
	}

	public void setIsMeal1Ignored(int isMeal1Ignored) {
		this.isMeal1Ignored = isMeal1Ignored;
	}

	public int getIsMeal2Ignored() {
		return isMeal2Ignored;
	}

	public void setIsMeal2Ignored(int isMeal2Ignored) {
		this.isMeal2Ignored = isMeal2Ignored;
	}

    public int getIsStateMinCallHours() {
		return isStateMinCallHours;
	}

	public void setIsStateMinCallHours(int isStateMinCallHours) {
		this.isStateMinCallHours = isStateMinCallHours;
	}

	public BigDecimal getProdFee() {
		return prodFee;
	}

	public void setProdFee(BigDecimal prodFee) {
		this.prodFee = prodFee;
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

	public BigDecimal getTotalHours() {
		return totalHours;
	}

	public void setTotalHours(BigDecimal totalHours) {
		this.totalHours = totalHours;
	}

	public Map<Integer, List<HtgDayPunchData>> getNpDetails() {
		return npDetails;
	}

	public void setNpDetails(Map<Integer, List<HtgDayPunchData>> npDetails) {
		this.npDetails = npDetails;
	}

	public String getSohRuleName() {
		return sohRuleName;
	}

	public void setSohRuleName(String sohRuleName) {
		this.sohRuleName = sohRuleName;
	}

	public Integer getSohRuleId() {
		return sohRuleId;
	}

	public void setSohRuleId(Integer sohRuleId) {
		this.sohRuleId = sohRuleId;
	}

    public BigDecimal getWorkHoursMoreThan() {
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
}
