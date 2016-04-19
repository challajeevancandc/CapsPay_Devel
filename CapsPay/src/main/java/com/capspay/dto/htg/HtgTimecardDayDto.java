package com.capspay.dto.htg;

import java.math.BigDecimal;

public class HtgTimecardDayDto {

	private int isHoliday;
	private int isTravel;

	private Integer isWaiveMp1;
	private Integer isWaiveMp2;
	/*
	 * private int isWorkZone; private int isTravelToLeave; private int
	 * isTravelToArrive; private int isUnPaidTravelHoursTo;
	 */
	private BigDecimal sagMakeUpWardToIn = BigDecimal.ZERO;
	private BigDecimal sagMakeUpWardToOut = BigDecimal.ZERO;
	private BigDecimal sagMakeUpWardFromIn = BigDecimal.ZERO;
	private BigDecimal sagMakeUpWardFromOut = BigDecimal.ZERO;
	private BigDecimal timeIn = BigDecimal.ZERO;
	private int isNdb;
	private int isHalfDay;
	private BigDecimal ndbTimeIn = BigDecimal.ZERO;
	private BigDecimal ndbTimeOut = BigDecimal.ZERO;
	private BigDecimal meal1TimeOut = BigDecimal.ZERO;
	private BigDecimal meal1TimeIn = BigDecimal.ZERO;
	private int isWalkingMeal1;
	private BigDecimal meal2TimeOut = BigDecimal.ZERO;
	private BigDecimal meal2TimeIn = BigDecimal.ZERO;
	private int isWalkingMeal2;
	private BigDecimal timeSetDismissal = BigDecimal.ZERO;
	private BigDecimal timeOut = BigDecimal.ZERO;
	private BigDecimal travelHours = BigDecimal.ZERO;
	private BigDecimal unPaidTravelHoursFrom = BigDecimal.ZERO;
	private BigDecimal unPaidTravelHoursTo = BigDecimal.ZERO;
	private BigDecimal travelFromLeave = BigDecimal.ZERO;
	private BigDecimal travelFromArrive = BigDecimal.ZERO;
	private BigDecimal travelToLeave = BigDecimal.ZERO;
	private BigDecimal travelToArrive = BigDecimal.ZERO;
	private BigDecimal sagWardrobe = BigDecimal.ZERO;
	private BigDecimal sagStuntAdjustment = BigDecimal.ZERO;
	private BigDecimal sagSmokePay = BigDecimal.ZERO;
	private BigDecimal sagWetPay = BigDecimal.ZERO;
	private BigDecimal sagNudePay = BigDecimal.ZERO;
	private BigDecimal rvHours = BigDecimal.ZERO;
	private BigDecimal rvHoursOverride = BigDecimal.ZERO;
	private int isWet;
	private int isSmoke;
	private int isDust;
	private int isSnow;
	private int isWig;
	private int isMakeup;
	private int isAdditionalSpot;
	private int isPhotoDouble;
	private int isIntegration;
	private int isForeignUse;
	private BigDecimal bump = BigDecimal.ZERO;
	private BigDecimal prodFee = BigDecimal.ZERO;
	private BigDecimal prodFeeCap = BigDecimal.ZERO;
	private BigDecimal distantProdFee = BigDecimal.ZERO;
	private BigDecimal distantProdFeeCap = BigDecimal.ZERO;
	private String prodFeeUnits;
	private BigDecimal allowance = BigDecimal.ZERO;
	private BigDecimal otherAdjustment = BigDecimal.ZERO;
	private int stuntAdjustment;
	private int isDayEndedInGold;
	private BigDecimal pensionHours = BigDecimal.ZERO;
	private BigDecimal actualUnPaidTravelHours = BigDecimal.ZERO;
	private int isCalcProdFee;
	private BigDecimal unWorkedPaidHours = BigDecimal.ZERO;
	private int isWorkTotalIncludeTravel;
	private BigDecimal venueHighHours = BigDecimal.ZERO;
	private BigDecimal venueHighMaintenance = BigDecimal.ZERO;
	private BigDecimal venueConstructHours = BigDecimal.ZERO;
	private BigDecimal venueConstructMaintenance = BigDecimal.ZERO;
	private BigDecimal venueRiggingHours = BigDecimal.ZERO;
	private BigDecimal venueRiggingMaintenance = BigDecimal.ZERO;
	private BigDecimal venueLoading100 = BigDecimal.ZERO;
	private BigDecimal venueLoading150 = BigDecimal.ZERO;
	private BigDecimal venueLoading200 = BigDecimal.ZERO;
	private int isTruckLoadingBump;
	private BigDecimal job100 = BigDecimal.ZERO;
	private BigDecimal job150 = BigDecimal.ZERO;
	private BigDecimal job200 = BigDecimal.ZERO;
	private BigDecimal punchTimeIn;
	private BigDecimal punchTimeMeal1Out = BigDecimal.ZERO;
	private BigDecimal punchTimeMeal1In = BigDecimal.ZERO;
	private BigDecimal punchTimeOut = BigDecimal.ZERO;
	private int isVenueMealPaid;
	private BigDecimal venueBaseMaintenance100 = BigDecimal.ZERO;
	private BigDecimal venueBaseMaintenance150 = BigDecimal.ZERO;
	private BigDecimal venueBaseMaintenance200 = BigDecimal.ZERO;
	private BigDecimal worked1xHours = BigDecimal.ZERO;
	private BigDecimal workedAllHours = BigDecimal.ZERO;
	private BigDecimal paid1xHours = BigDecimal.ZERO;
	private BigDecimal paidAllHours = BigDecimal.ZERO;

	private BigDecimal mpAmount = BigDecimal.ZERO;
	private BigDecimal npAmount = BigDecimal.ZERO;
	private BigDecimal np1xAmount = BigDecimal.ZERO;
	private int isContractUnionHoliday;
	private String holidayName;
	private String otRuleName;
	private String npRuleName;
	private String mpRuleName;
	private String codRuleName;
	private String cdRuleName;

	private BigDecimal minimumCallHours;

	private HtgCdRule cdRule;

	private String workState;
	
	private BigDecimal payRate = BigDecimal.ZERO;
	private BigDecimal scaleOtRate = BigDecimal.ZERO;
	private BigDecimal hourlyPayRate = BigDecimal.ZERO;
	private BigDecimal hourlyScaleRate = BigDecimal.ZERO;
	private BigDecimal hourlyOtRate = BigDecimal.ZERO;
	private BigDecimal otPremiumBasedOn = BigDecimal.ZERO;
	private BigDecimal guaranteeHours = BigDecimal.ZERO;
	
	private String gridDate;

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

	public int getIsHalfDay() {
		return isHalfDay;
	}

	public void setIsHalfDay(int isHalfDay) {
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

	public BigDecimal getMinimumCallHours() {
		return minimumCallHours;
	}

	public void setMinimumCallHours(BigDecimal minimumCallHours) {
		this.minimumCallHours = minimumCallHours;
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

	public String getGridDate() {
		return gridDate;
	}

	public void setGridDate(String gridDate) {
		this.gridDate = gridDate;
	}

}
