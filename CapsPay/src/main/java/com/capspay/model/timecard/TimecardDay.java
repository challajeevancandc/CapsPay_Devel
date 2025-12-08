package com.capspay.model.timecard;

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
@Table(name = "Tc_Timecard_Day")
public class TimecardDay implements Serializable {

	private static final long serialVersionUID = -4834198950889249892L;

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Timecard_Day_Id")
	private Long timecardDayId;

	@Column(name = "Timecard_Header_Id")
	private Long timecardHeaderId;

	@Column(name = "G_Grid_Index")
	private Integer gridIndex;

	@Column(name = "Location_Id")
	private Integer locationId;

	@Column(name = "Project_Location_Id")
	private Integer projectLocationId;

	@Column(name = "Client_Prod_Job_Num_Id")
	private Integer clientProductionJobNumberId;

	@Column(name = "Occupation_Id")
	private Integer occupationId;

	@Column(name = "Schedule_Occupation_Id")
	private Integer contractUnionScheduleOccupationId;

	@Column(name = "G_Date")
	private String gridDate;

	@Column(name = "G_Day_Of_Week")
	private Integer gridDayOfWeek;

	@Column(name = "G_Work_Day_Num")
	private Integer gridWorkDayNumber;

	@Column(name = "Work_Status")
	private String workStatus;

	@Column(name = "Pay_Rate")
	private BigDecimal payRate;

	@Column(name = "Hourly_Pay_Rate")
	private BigDecimal hourlyPayRate;

	@Column(name = "Ot_Premium_Based_On")
	private BigDecimal otPremiumBasedOn;

	@Column(name = "Hourly_Ot_Rate")
	private BigDecimal hourlyOTRate;

	@Column(name = "G_Guarantee_Hours")
	private BigDecimal guaranteeHours;

	@Column(name = "G_Is_Waive_Mp1")
	private Integer isWaiveMp1;

	@Column(name = "G_Is_Waive_Mp2")
	private Integer isWaiveMp2;

	@Column(name = "G_Is_Apply_Grace_Period_1")
	private Integer isApplyGracePeriod1;

	@Column(name = "G_Is_Apply_Grace_Period_2")
	private Integer isApplyGracePeriod2;

	@Column(name = "G_Is_Apply_Wrap_Period")
	private Integer isApplyWrapPeriod;

	@Column(name = "G_Is_Work")
	private Integer isWork;

	@Column(name = "G_Is_On_Prod")
	private Integer isProduction;

	@Column(name = "G_Is_Idle")
	private Integer isIdle;

	@Column(name = "G_Is_Holiday")
	private Integer isHoliday;

	@Column(name = "G_Is_Travel")
	private Integer isTravel;
	//
	@Column(name = "G_Work_Zone")
	private String workZone;

	@Column(name = "Travel_To_Leave")
	private BigDecimal travelToLeave;

	@Column(name = "Travel_To_Arrive")
	private BigDecimal travelToArrive;

	@Column(name = "G_Unpaid_Travel_Hours_To")
	private BigDecimal unPaidTravelHoursTo;

	@Column(name = "Sag_Makeup_Ward_To_In")
	private BigDecimal sagMakeUpWardToIn;

	@Column(name = "Sag_Makeup_Ward_To_Out")
	private BigDecimal sagMakeUpWardToOut;

	@Column(name = "Sag_Makeup_Ward_From_In")
	private BigDecimal sagMakeUpWardFromIn;

	@Column(name = "Sag_Makeup_Ward_From_Out")
	private BigDecimal sagMakeUpWardFromOut;

	@Column(name = "G_Time_In")
	private BigDecimal timeIn;

	@Column(name = "G_Is_Ndb")
	private Integer isNdb;

	@Column(name = "G_Is_Half_Day")
	private Integer isHalfDay;

	@Column(name = "G_Time_Ndb_In")
	private BigDecimal ndbTimeIn;

	@Column(name = "G_Time_Ndb_Out")
	private BigDecimal ndbTimeOut;

	@Column(name = "G_Time_M1_Out")
	private BigDecimal meal1TimeOut;

	@Column(name = "G_Time_M1_In")
	private BigDecimal meal1TimeIn;

	@Column(name = "G_Is_Walking_M1")
	private Integer isWalkingMeal1;

	@Column(name = "G_Time_M2_Out")
	private BigDecimal meal2TimeOut;

	@Column(name = "G_Time_M2_In")
	private BigDecimal meal2TimeIn;

	@Column(name = "G_Is_Walking_M2")
	private Integer isWalkingMeal2;

	@Column(name = "G_Time_Set_Dismissal")
	private BigDecimal timeSetDismissal;

	@Column(name = "G_Time_Out")
	private BigDecimal timeOut;

	@Column(name = "G_Travel_Hours")
	private BigDecimal travelHours;

	@Column(name = "G_Unpaid_Travel_Hours_From")
	private BigDecimal unPaidTravelHoursFrom;

	@Column(name = "Travel_From_Leave")
	private BigDecimal travelFromLeave;

	@Column(name = "Travel_From_Arrive")
	private BigDecimal travelFromArrive;

	@Column(name = "Sag_Wardrobe")
	private BigDecimal sagWardrobe;

	@Column(name = "Sag_Stunt_Adj")
	private BigDecimal sagStuntAdjustment;

	@Column(name = "Sag_Smoke_Pay")
	private BigDecimal sagSmokePay;

	@Column(name = "Sag_Wet_Pay")
	private BigDecimal sagWetPay;

	@Column(name = "Sag_Nude_Pay")
	private BigDecimal sagNudePay;

	@Column(name = "Rv_Hours")
	private BigDecimal rvHours;

	@Column(name = "Rv_Hours_Override")
	private BigDecimal rvHoursOverride;

	@Column(name = "G_Is_Wet")
	private Integer isWet;

	@Column(name = "G_Is_Smoke")
	private Integer isSmoke;

	@Column(name = "G_Is_Dust")
	private Integer isDust;

	@Column(name = "G_Is_Snow")
	private Integer isSnow;

	@Column(name = "G_Is_Wig")
	private Integer isWig;

	@Column(name = "G_Is_Makeup")
	private Integer isMakeup;

	@Column(name = "G_Is_Additional_Spot")
	private Integer isAdditionalSpot;

	@Column(name = "G_Is_Photodouble")
	private Integer isPhotoDouble;

	@Column(name = "G_Is_Integration")
	private Integer isIntegration;

	@Column(name = "G_Is_Foreign_Use")
	private Integer isForeignUse;

	@Column(name = "G_Bump")
	private BigDecimal bump;

	@Column(name = "G_Allowance")
	private BigDecimal allowance;

	@Column(name = "G_Other_Adjustment")
	private BigDecimal otherAdjustment;

	@Column(name = "G_Stunt_Adjustment")
	private BigDecimal stuntAdjustment;

	@Column(name = "Is_Day_Ended_In_Gold")
	private Integer isDayEndedInGold;

	@Column(name = "G_Pension_Hours")
	private BigDecimal pensionHours;

	@Column(name = "Actual_Unpaid_Travel_Hours")
	private BigDecimal actualUnPaidTravelHours;

	@Column(name = "G_Is_Calc_Prod_Fee")
	private Integer isCalcProdFee;

	@Column(name = "Unworked_Paid_Hrs")
	private BigDecimal unWorkedPaidHours;

	@Column(name = "Is_Wk_Tot_Include_Travel")
	private Integer isWorkTotalIncludeTravel;

	@Column(name = "Venue_High_Hours")
	private BigDecimal venueHighHours;

	@Column(name = "Venue_High_Maint")
	private BigDecimal venueHighMaintenance;

	@Column(name = "Venue_Construct_Hours")
	private BigDecimal venueConstructHours;

	@Column(name = "Venue_Construct_Maint")
	private BigDecimal venueConstructMaintenance;

	@Column(name = "Venue_Rigging_Hours")
	private BigDecimal venueRiggingHours;

	@Column(name = "Venue_Rigging_Maint")
	private BigDecimal venueRiggingMaintenance;

	@Column(name = "Venue_Loading_100")
	private BigDecimal venueLoading100;

	@Column(name = "Venue_Loading_150")
	private BigDecimal venueLoading150;

	@Column(name = "Venue_Loading_200")
	private BigDecimal venueLoading200;

	@Column(name = "Is_Truck_Loading_Bump")
	private Integer isTruckLoadingBump;

	@Column(name = "Job_100")
	private BigDecimal job100;

	@Column(name = "Job_150")
	private BigDecimal job150;

	@Column(name = "Job_200")
	private BigDecimal job200;

	@Column(name = "G_Punch_Time_In")
	private BigDecimal punchTimeIn;

	@Column(name = "G_Punch_Time_M1_Out")
	private BigDecimal punchTimeMeal1Out;

	@Column(name = "G_Punch_Time_M1_In")
	private BigDecimal punchTimeMeal1In;

	@Column(name = "G_Punch_Time_Out")
	private BigDecimal punchTimeOut;

	@Column(name = "Is_Venue_Meal_Paid")
	private Integer isVenueMealPaid;;

	@Column(name = "Venue_Base_Maint_100")
	private BigDecimal venueBaseMaintenance100;

	@Column(name = "Venue_Base_Maint_150")
	private BigDecimal venueBaseMaintenance150;

	@Column(name = "Venue_Base_Maint_200")
	private BigDecimal venueBaseMaintenance200;

	@Column(name = "Worked_1X_Hours")
	private BigDecimal worked1xHours;

	@Column(name = "Worked_All_Hours")
	private BigDecimal workedAllHours;

	@Column(name = "Paid_1X_Hours")
	private BigDecimal paid1xHours;

	@Column(name = "Paid_All_Hours")
	private BigDecimal paidAllHours;

	@Column(name = "Is_Hourcard_Day")
	private Integer isHourcardDay;

	@Column(name = "Is_Deleted")
	private Integer deleted;

	@Column(name = "Update_Count")
	private Integer updateCount;

	@Column(name = "Updated_On")
	private Date updateDatetime;

	@Column(name = "Updated_By")
	private Integer updateUser;

	@Column(name = "Sick_Or_Vacation")
	private String sickOrVacation;

	@Column(name = "Sick_Or_Vacation_Hrs")
	private BigDecimal sickOrVacationHours;

	@Column(name = "Ot_Rule_Id")
	private Integer otRuleId;

	@Column(name = "Meal_Penalty_Id")
	private Integer mpRuleId;

	@Column(name = "Hg_Consec_Day_Rule_Id")
	private Integer cdRuleId;

	@Column(name = "Hg_Rest_Violation_Rule_Id")
	private Integer rvRuleId;

	@Column(name = "Night_Premium_Id")
	private Integer npRuleId;

	@Column(name = "Tk1_Val")
	private String tk1Value;

	@Column(name = "Tk2_Val")
	private String tk2Value;

	@Column(name = "Tk3_Val")
	private String tk3Value;

	@Column(name = "Tk4_Val")
	private String tk4Value;

	@Column(name = "Tk5_Val")
	private String tk5Value;

	@Column(name = "Tk6_Val")
	private String tk6Value;

	@Column(name = "Tk7_Val")
	private String tk7Value;

	@Column(name = "Tk8_Val")
	private String tk8Value;

	@Column(name = "Tk9_Val")
	private String tk9Value;

	@Column(name = "Tk10_Val")
	private String tk10Value;

	@Column(name = "OT_Rule_Name")
	private String otRuleName;
	
	@Column(name = "NP_Rule_Name")
	private String npRuleName;
	
	@Column(name = "MP_Rule_Name")
	private String mpRuleName;
	
	@Column(name = "COD_Rule_Name")
	private String codRuleName;
	
	@Column(name = "CD_Rule_Name")
	private String cdRuleName;
	
	@Column(name = "RV_Rule_Name")
	private String rvRuleName;
	
	@Column(name = "Hg_Change_Of_Day_Rule_Id")
	private Integer codRuleId;
	
	@Column(name = "G_Pension_Gross")
	private BigDecimal pensionGross;
	
	@Column(name = "G_Pension_Units")
	private BigDecimal pensionUnits;
	
	@Column(name = "Is_Disallow_InOut_Times")
	private Integer isDisallowInOutTimes;
	
	@Column(name = "Spread_Of_Hours_Rule_Id")
	private Integer sohRuleId;
	
	@Column(name = "SOH_Rule_Name")
	private String sohRuleName;

	@Column(name = "Is_111_MP_Approved")
	private Integer is111MpApproved;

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

	public Integer getGridIndex() {
		return gridIndex;
	}

	public void setGridIndex(Integer gridIndex) {
		this.gridIndex = gridIndex;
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

	public Integer getContractUnionScheduleOccupationId() {
		return contractUnionScheduleOccupationId;
	}

	public void setContractUnionScheduleOccupationId(Integer contractUnionScheduleOccupationId) {
		this.contractUnionScheduleOccupationId = contractUnionScheduleOccupationId;
	}

	public String getGridDate() {
		return gridDate;
	}

	public void setGridDate(String gridDate) {
		this.gridDate = gridDate;
	}

	public Integer getGridDayOfWeek() {
		return gridDayOfWeek;
	}

	public void setGridDayOfWeek(Integer gridDayOfWeek) {
		this.gridDayOfWeek = gridDayOfWeek;
	}

	public Integer getGridWorkDayNumber() {
		return gridWorkDayNumber;
	}

	public void setGridWorkDayNumber(Integer gridWorkDayNumber) {
		this.gridWorkDayNumber = gridWorkDayNumber;
	}

	public String getWorkStatus() {
		return workStatus;
	}

	public void setWorkStatus(String workStatus) {
		this.workStatus = workStatus;
	}

	public BigDecimal getPayRate() {
		return payRate;
	}

	public void setPayRate(BigDecimal payRate) {
		this.payRate = payRate;
	}

	public BigDecimal getHourlyPayRate() {
		return hourlyPayRate;
	}

	public void setHourlyPayRate(BigDecimal hourlyPayRate) {
		this.hourlyPayRate = hourlyPayRate;
	}

	public BigDecimal getOtPremiumBasedOn() {
		return otPremiumBasedOn;
	}

	public void setOtPremiumBasedOn(BigDecimal otPremiumBasedOn) {
		this.otPremiumBasedOn = otPremiumBasedOn;
	}

	public BigDecimal getHourlyOTRate() {
		return hourlyOTRate;
	}

	public void setHourlyOTRate(BigDecimal hourlyOTRate) {
		this.hourlyOTRate = hourlyOTRate;
	}

	public BigDecimal getGuaranteeHours() {
		return guaranteeHours;
	}

	public void setGuaranteeHours(BigDecimal guaranteeHours) {
		this.guaranteeHours = guaranteeHours;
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

	public Integer getIsApplyGracePeriod1() {
		return isApplyGracePeriod1;
	}

	public void setIsApplyGracePeriod1(Integer isApplyGracePeriod1) {
		this.isApplyGracePeriod1 = isApplyGracePeriod1;
	}

	public Integer getIsApplyGracePeriod2() {
		return isApplyGracePeriod2;
	}

	public void setIsApplyGracePeriod2(Integer isApplyGracePeriod2) {
		this.isApplyGracePeriod2 = isApplyGracePeriod2;
	}

	public Integer getIsApplyWrapPeriod() {
		return isApplyWrapPeriod;
	}

	public void setIsApplyWrapPeriod(Integer isApplyWrapPeriod) {
		this.isApplyWrapPeriod = isApplyWrapPeriod;
	}

	public Integer getIsWork() {
		return isWork;
	}

	public void setIsWork(Integer isWork) {
		this.isWork = isWork;
	}

	public Integer getIsProduction() {
		return isProduction;
	}

	public void setIsProduction(Integer isProduction) {
		this.isProduction = isProduction;
	}

	public Integer getIsIdle() {
		return isIdle;
	}

	public void setIsIdle(Integer isIdle) {
		this.isIdle = isIdle;
	}

	public Integer getIsHoliday() {
		return isHoliday;
	}

	public void setIsHoliday(Integer isHoliday) {
		this.isHoliday = isHoliday;
	}

	public Integer getIsTravel() {
		return isTravel;
	}

	public void setIsTravel(Integer isTravel) {
		this.isTravel = isTravel;
	}

	public String getWorkZone() {
		return workZone;
	}

	public void setWorkZone(String workZone) {
		this.workZone = workZone;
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

	public BigDecimal getUnPaidTravelHoursTo() {
		return unPaidTravelHoursTo;
	}

	public void setUnPaidTravelHoursTo(BigDecimal unPaidTravelHoursTo) {
		this.unPaidTravelHoursTo = unPaidTravelHoursTo;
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

	public Integer getIsWalkingMeal1() {
		return isWalkingMeal1;
	}

	public void setIsWalkingMeal1(Integer isWalkingMeal1) {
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

	public Integer getIsWalkingMeal2() {
		return isWalkingMeal2;
	}

	public void setIsWalkingMeal2(Integer isWalkingMeal2) {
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

	public Integer getIsWet() {
		return isWet;
	}

	public void setIsWet(Integer isWet) {
		this.isWet = isWet;
	}

	public Integer getIsSmoke() {
		return isSmoke;
	}

	public void setIsSmoke(Integer isSmoke) {
		this.isSmoke = isSmoke;
	}

	public Integer getIsDust() {
		return isDust;
	}

	public void setIsDust(Integer isDust) {
		this.isDust = isDust;
	}

	public Integer getIsSnow() {
		return isSnow;
	}

	public void setIsSnow(Integer isSnow) {
		this.isSnow = isSnow;
	}

	public Integer getIsWig() {
		return isWig;
	}

	public void setIsWig(Integer isWig) {
		this.isWig = isWig;
	}

	public Integer getIsMakeup() {
		return isMakeup;
	}

	public void setIsMakeup(Integer isMakeup) {
		this.isMakeup = isMakeup;
	}

	public Integer getIsAdditionalSpot() {
		return isAdditionalSpot;
	}

	public void setIsAdditionalSpot(Integer isAdditionalSpot) {
		this.isAdditionalSpot = isAdditionalSpot;
	}

	public Integer getIsPhotoDouble() {
		return isPhotoDouble;
	}

	public void setIsPhotoDouble(Integer isPhotoDouble) {
		this.isPhotoDouble = isPhotoDouble;
	}

	public Integer getIsIntegration() {
		return isIntegration;
	}

	public void setIsIntegration(Integer isIntegration) {
		this.isIntegration = isIntegration;
	}

	public Integer getIsForeignUse() {
		return isForeignUse;
	}

	public void setIsForeignUse(Integer isForeignUse) {
		this.isForeignUse = isForeignUse;
	}

	public BigDecimal getBump() {
		return bump;
	}

	public void setBump(BigDecimal bump) {
		this.bump = bump;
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

	public BigDecimal getStuntAdjustment() {
		return stuntAdjustment;
	}

	public void setStuntAdjustment(BigDecimal stuntAdjustment) {
		this.stuntAdjustment = stuntAdjustment;
	}

	public Integer getIsDayEndedInGold() {
		return isDayEndedInGold;
	}

	public void setIsDayEndedInGold(Integer isDayEndedInGold) {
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

	public Integer getIsCalcProdFee() {
		return isCalcProdFee;
	}

	public void setIsCalcProdFee(Integer isCalcProdFee) {
		this.isCalcProdFee = isCalcProdFee;
	}

	public BigDecimal getUnWorkedPaidHours() {
		return unWorkedPaidHours;
	}

	public void setUnWorkedPaidHours(BigDecimal unWorkedPaidHours) {
		this.unWorkedPaidHours = unWorkedPaidHours;
	}

	public Integer getIsWorkTotalIncludeTravel() {
		return isWorkTotalIncludeTravel;
	}

	public void setIsWorkTotalIncludeTravel(Integer isWorkTotalIncludeTravel) {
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

	public Integer getIsTruckLoadingBump() {
		return isTruckLoadingBump;
	}

	public void setIsTruckLoadingBump(Integer isTruckLoadingBump) {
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

	public Integer getIsVenueMealPaid() {
		return isVenueMealPaid;
	}

	public void setIsVenueMealPaid(Integer isVenueMealPaid) {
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

	public Integer getIsHourcardDay() {
		return isHourcardDay;
	}

	public void setIsHourcardDay(Integer isHourcardDay) {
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

	public Integer getMpRuleId() {
		return mpRuleId;
	}

	public void setMpRuleId(Integer mpRuleId) {
		this.mpRuleId = mpRuleId;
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

	public Integer getCodRuleId() {
		return codRuleId;
	}

	public void setCodRuleId(Integer codRuleId) {
		this.codRuleId = codRuleId;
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

	public Integer getIs111MpApproved() { return is111MpApproved; }

	public void setIs111MpApproved(Integer is111MpApproved) { this.is111MpApproved = is111MpApproved; }
}
