package com.capspay.dto.timecard;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.Date;
import java.util.List;

import com.capspay.dto.batch.TimecardDeductionDto;
import com.capspay.dto.combo.TCWorkStatusComboDto;
import com.capspay.dto.combo.UnionComboDto;
import com.capspay.dto.timecard.OneDaySagTotalDto;
import com.capspay.dto.common.MessageDto;

public class OneDaySagHeaderDto implements Serializable {
	
	private static final long serialVersionUID = 1L;

	private Long timecardHeaderId;
	
	private Long timecardHeaderAdjustedFromId;
	
	private int isNegativeAdjustment;
	
	private String startOfWeek;

	private Integer locationId;
	
	private Integer projectLocationId;
	
	private String workLocation; 

	private Integer unionLocalId;
		
	private Integer contractUnionScheduleOccupationId; // NEED TO CHECK
	
	private String occupationCode; 
	
	private String jobTitle;

	private String taxFrequency;

	private Integer clientProductionJobNumberId;
	
	private int isForcePremOtBased10;
	
	private Integer isContractUnionHoliday = 0;
	
	private Integer isHoliday = 0;

	private BigDecimal negotiationRate = BigDecimal.ZERO;

	private String rateUnit;

	private BigDecimal guaranteeHours = BigDecimal.ZERO;
		
	private BigDecimal hourlyPayRate = BigDecimal.ZERO;
	
	private int isPayPremiumOt;
	
	private int payPremiumOtType; //in service layer
	
	private BigDecimal scaleRate = BigDecimal.ZERO; 
	
	private String scaleRateUnit;
	
	private BigDecimal hourlyScaleRate = BigDecimal.ZERO; //not in use
	
	private BigDecimal scaleOtRate = BigDecimal.ZERO;
	
	//private int guaranteeDays;
	
	private int isAllowPartialWorkWeek;
	
	private int isCfwtExempt;
	
	private int isCfwtExemptForBatch;
	
	private int isSickTimeAccrual;
    
	private int isSickTimeAccrualForProject;

    private String sumToTotal;
    
   // private int dayOverride;
    
    private String timecardType;
    
    private Integer timecardTypeId;
    
    private String clientType;
    
    private String prevTimecardType;
    
    private Integer prevTimecardTypeId;
      
    //Default batch Information
    private Long batchId;
    
    private String batchStatus ;
   
    private String workStartDate;
    
    private String timecardSOW;
    
    private String defaultWorkZone;
    
    private int isAllowWalkingMeals;
    
    private int isAllowPayBelowScale;
    
    private int isGoldTimeSuppoted;
    
    private int isSundayIsDay7;
    
    private int isSuppressRegPay;
    
    private int isTravelAtOTPremRate;
    
    private int isDefaultOnProd;
	
	private int isWaiveMp;
	
	private int isIgnorePremiumOT;
	
	private int isAllowPremiumOT;
	
	private String contractType ;
	
	private String amDepartment;
	
	private int isOnProducerWeek;
	
	private int restrictTo8PerDay;
	
	private String startOfProducersWeek;
	
	private int isOptionToWaiveMp;
	
	private int isForceToZeroScale;
	
	private int isForceNoFringeCalc;
	
	private int isUnlockCommOccPayRates;
	
	private int isUseCostcodeMapping;
	
	private int isPayAtScaleRate;
	
	private String batchType;
	
	//private int isRetainColumns;
	    
   //Tracking keys information
    
   /* private String tk1Value;

	private String tk2Value;

	private String tk3Value;

	private String tk4Value;

	private String tk5Value;

	private String tk6Value;

	private String tk7Value;

	private String tk8Value;

	private String tk9Value;

	private String tk10Value;*/
	
	//Employee information
  	
   /* private String fullAddress;
    
    private String employeeTypeName;
    
    private String corporationName;
    
   
    
    private int isCorp;*/
    
    private Integer contractId;
    
    private String contractName;
    
    private Integer contractUnionScheduleId;
    
    private String scheduleCode;
    
       
    private BigDecimal payRate = BigDecimal.ZERO;
    
    private BigDecimal payPremiumOTBasedOn = BigDecimal.ZERO;
    
    //total property
    private BigDecimal totalGross = BigDecimal.ZERO;
    
    private BigDecimal totalExpenses = BigDecimal.ZERO;
    
    private BigDecimal totalOtherPay = BigDecimal.ZERO;
    
    private BigDecimal estimatedGross = BigDecimal.ZERO;
    
    private BigDecimal totalEmployeeGross = BigDecimal.ZERO;
   
    private String notes;
    
    private String wCompcode; 
    
   // private int isCalcFringes; // not in use
    
    private int isCalcError;
    
    private Integer updateCount = 0;
    
    private Integer deleted = 0;
    
    private Integer updateUser;
    
    private int projectEmployeeUpdateCount;
    
    private int occUpdateCount;
    
    private int isPrevWkConsecDays;
    
    private int textUpdateCount;
    
    private String userId;

    private Date updateDatetime;

    private Integer createdBy;

    private Date createDatetime;

    private String createdId;

    private String workState;
    
    private String workCountry;
    
    //one day sag information
    private String ssn;
    
	private String lastName;
	    
	private String firstName;
	
	private Integer eorEmployeeId;
	    
    private Integer employeeId;
    
    private String employeeTypeName;
	
    private String projectName;
    
    private BigDecimal basicWageRate;
    
    private String unionId;
    
    private Integer contractUnionId;
    
    private Integer clientId;
    
    private Integer projectId;
    
    private Integer projectEmployeeId;
    
    private String voucherNumber;
    
    private BigDecimal meal1Start = BigDecimal.ZERO;
    
    private BigDecimal meal1Finish = BigDecimal.ZERO;
    
    private Integer meal1Grace;
    
    private BigDecimal meal2Start = BigDecimal.ZERO;
    
    private BigDecimal meal2Finish = BigDecimal.ZERO;
    
    private Integer meal2Wrap;
    
    private BigDecimal travelStartBeforeWork = BigDecimal.ZERO;
    
    private BigDecimal travelFinishBeforeWork = BigDecimal.ZERO;
    
    private BigDecimal travelStartAfterWork = BigDecimal.ZERO;
    
    private BigDecimal travelFinishAfterWork = BigDecimal.ZERO;
    
    private Integer isNdb = 0;
    
    private BigDecimal ndbStart = BigDecimal.ZERO;
    
    private BigDecimal ndbEnd = BigDecimal.ZERO;
    
    private BigDecimal workStartingTime = BigDecimal.ZERO;
    
    private BigDecimal workEndTime = BigDecimal.ZERO;
    
    private BigDecimal wardrobe = BigDecimal.ZERO;
    
    private BigDecimal miles = BigDecimal.ZERO;
    
    private BigDecimal mileage = BigDecimal.ZERO;
    
    private Integer isAuto=0 ;
    
    private BigDecimal auto = BigDecimal.ZERO;
    
    private int isWet = 0;
    
    private int isDust = 0;
    
    private int isSmoke = 0;
    
    private int isSnow = 0;
    
    private int isWig = 0;
    
    private int isMakeUp = 0;
    
    private int isPhotoDouble = 0;
    
    private BigDecimal bump = BigDecimal.ZERO;
    
    private BigDecimal totalBump = BigDecimal.ZERO;
    
    private BigDecimal allowance = BigDecimal.ZERO;
    
    private BigDecimal props = BigDecimal.ZERO;
    
    private BigDecimal adjustment = BigDecimal.ZERO;
    
    private BigDecimal additionalSpot = BigDecimal.ZERO;
    
    private BigDecimal integrationFee = BigDecimal.ZERO;
    
    private String workStatus;
    
    private String workStatusDescription;
    
    private BigDecimal foreignUse = BigDecimal.ZERO;
    
    private Integer isFlagged; 
	
    private String errorMessage;
    
    private int isSuccess = 1;
    
//    private Integer clientEmployeeId;
    
    private Integer occupationId;
    
    private Integer otherPayDefinitionId;
    
    private Integer textId;
    
    private String residentGeoCode;
    
    private Long timecardDayId;
    
    private BigDecimal dailyPay = BigDecimal.ZERO;
    
    private String fringeStatus;
    
    private List<CrewTimecardDayDto> timecardDayList;
    
    private List<UnionComboDto> unionLocalList;
    
    private List<TimecardOccupationComboDto> occupationList;
    
    private List<TCWorkStatusComboDto> workStatusList;
    
    private List<PayDetailDto> payDetailList;
    
    private List<ExpenseDto> expenseList;
	
    private List<TimecardDeductionDto> deductions;
    
    private List<OneDaySagTotalDto> totalList = new ArrayList<OneDaySagTotalDto>();
    
    private List<MessageDto> messageList = new ArrayList<MessageDto>();
    
    private Integer isPensionAdjustment = 0;
    
    private int isHomePlan;
    
    private int isMinWageError = 0;
    
    private BigDecimal roundedGross = BigDecimal.ZERO;
    
    private Integer isClientUser = 0; 

	private int isExemptWageError = 0;

	private String source;

	private Integer isHtgCaluculate;

	private Integer isGarnishmentExists;

	private Integer isStandardTime;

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

	public Integer getContractUnionScheduleOccupationId() {
		return contractUnionScheduleOccupationId;
	}

	public void setContractUnionScheduleOccupationId(
			Integer contractUnionScheduleOccupationId) {
		this.contractUnionScheduleOccupationId = contractUnionScheduleOccupationId;
	}

	public String getOccupationCode() {
		return occupationCode;
	}

	public void setOccupationCode(String occupationCode) {
		this.occupationCode = occupationCode;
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

	public int getIsForcePremOtBased10() {
		return isForcePremOtBased10;
	}

	public void setIsForcePremOtBased10(int isForcePremOtBased10) {
		this.isForcePremOtBased10 = isForcePremOtBased10;
	}

	public Integer getIsContractUnionHoliday() {
		return isContractUnionHoliday;
	}

	public void setIsContractUnionHoliday(Integer isContractUnionHoliday) {
		this.isContractUnionHoliday = isContractUnionHoliday;
	}

	public Integer getIsHoliday() {
		return isHoliday;
	}

	public void setIsHoliday(Integer isHoliday) {
		this.isHoliday = isHoliday;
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

	public String getSumToTotal() {
		return sumToTotal;
	}

	public void setSumToTotal(String sumToTotal) {
		this.sumToTotal = sumToTotal;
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

	public int getIsPayAtScaleRate() {
		return isPayAtScaleRate;
	}

	public void setIsPayAtScaleRate(int isPayAtScaleRate) {
		this.isPayAtScaleRate = isPayAtScaleRate;
	}

	public String getBatchType() {
		return batchType;
	}

	public void setBatchType(String batchType) {
		this.batchType = batchType;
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

	public Integer getContractUnionScheduleId() {
		return contractUnionScheduleId;
	}

	public void setContractUnionScheduleId(Integer contractUnionScheduleId) {
		this.contractUnionScheduleId = contractUnionScheduleId;
	}

	public String getScheduleCode() {
		return scheduleCode;
	}

	public void setScheduleCode(String scheduleCode) {
		this.scheduleCode = scheduleCode;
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

	public int getIsCalcError() {
		return isCalcError;
	}

	public void setIsCalcError(int isCalcError) {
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

	public Date getUpdateDatetime() {
		return updateDatetime;
	}

	public void setUpdateDatetime(Date updateDatetime) {
		this.updateDatetime = updateDatetime;
	}

	public Integer getCreatedBy() {
		return createdBy;
	}

	public void setCreatedBy(Integer createdBy) {
		this.createdBy = createdBy;
	}

	public Date getCreateDatetime() {
		return createDatetime;
	}

	public void setCreateDatetime(Date createDatetime) {
		this.createDatetime = createDatetime;
	}

	public String getCreatedId() {
		return createdId;
	}

	public void setCreatedId(String createdId) {
		this.createdId = createdId;
	}

	public String getWorkState() {
		return workState;
	}

	public void setWorkState(String workState) {
		this.workState = workState;
	}

	public String getWorkCountry() {
		return workCountry;
	}

	public void setWorkCountry(String workCountry) {
		this.workCountry = workCountry;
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

	public String getEmployeeTypeName() {
		return employeeTypeName;
	}

	public void setEmployeeTypeName(String employeeTypeName) {
		this.employeeTypeName = employeeTypeName;
	}

	public String getProjectName() {
		return projectName;
	}

	public void setProjectName(String projectName) {
		this.projectName = projectName;
	}

	public BigDecimal getBasicWageRate() {
		return basicWageRate;
	}

	public void setBasicWageRate(BigDecimal basicWageRate) {
		this.basicWageRate = basicWageRate;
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

	public String getVoucherNumber() {
		return voucherNumber;
	}

	public void setVoucherNumber(String voucherNumber) {
		this.voucherNumber = voucherNumber;
	}

	public BigDecimal getMeal1Start() {
		return meal1Start;
	}

	public void setMeal1Start(BigDecimal meal1Start) {
		this.meal1Start = meal1Start;
	}

	public BigDecimal getMeal1Finish() {
		return meal1Finish;
	}

	public void setMeal1Finish(BigDecimal meal1Finish) {
		this.meal1Finish = meal1Finish;
	}

	public Integer getMeal1Grace() {
		return meal1Grace;
	}

	public void setMeal1Grace(Integer meal1Grace) {
		this.meal1Grace = meal1Grace;
	}

	public BigDecimal getMeal2Start() {
		return meal2Start;
	}

	public void setMeal2Start(BigDecimal meal2Start) {
		this.meal2Start = meal2Start;
	}

	public BigDecimal getMeal2Finish() {
		return meal2Finish;
	}

	public void setMeal2Finish(BigDecimal meal2Finish) {
		this.meal2Finish = meal2Finish;
	}

	public Integer getMeal2Wrap() {
		return meal2Wrap;
	}

	public void setMeal2Wrap(Integer meal2Wrap) {
		this.meal2Wrap = meal2Wrap;
	}

	public BigDecimal getTravelStartBeforeWork() {
		return travelStartBeforeWork;
	}

	public void setTravelStartBeforeWork(BigDecimal travelStartBeforeWork) {
		this.travelStartBeforeWork = travelStartBeforeWork;
	}

	public BigDecimal getTravelFinishBeforeWork() {
		return travelFinishBeforeWork;
	}

	public void setTravelFinishBeforeWork(BigDecimal travelFinishBeforeWork) {
		this.travelFinishBeforeWork = travelFinishBeforeWork;
	}

	public BigDecimal getTravelStartAfterWork() {
		return travelStartAfterWork;
	}

	public void setTravelStartAfterWork(BigDecimal travelStartAfterWork) {
		this.travelStartAfterWork = travelStartAfterWork;
	}

	public BigDecimal getTravelFinishAfterWork() {
		return travelFinishAfterWork;
	}

	public void setTravelFinishAfterWork(BigDecimal travelFinishAfterWork) {
		this.travelFinishAfterWork = travelFinishAfterWork;
	}

	public Integer getIsNdb() {
		return isNdb;
	}

	public void setIsNdb(Integer isNdb) {
		this.isNdb = isNdb;
	}

	public BigDecimal getNdbStart() {
		return ndbStart;
	}

	public void setNdbStart(BigDecimal ndbStart) {
		this.ndbStart = ndbStart;
	}

	public BigDecimal getNdbEnd() {
		return ndbEnd;
	}

	public void setNdbEnd(BigDecimal ndbEnd) {
		this.ndbEnd = ndbEnd;
	}

	public BigDecimal getWorkStartingTime() {
		return workStartingTime;
	}

	public void setWorkStartingTime(BigDecimal workStartingTime) {
		this.workStartingTime = workStartingTime;
	}

	public BigDecimal getWorkEndTime() {
		return workEndTime;
	}

	public void setWorkEndTime(BigDecimal workEndTime) {
		this.workEndTime = workEndTime;
	}

	public BigDecimal getWardrobe() {
		return wardrobe;
	}

	public void setWardrobe(BigDecimal wardrobe) {
		this.wardrobe = wardrobe;
	}

	public BigDecimal getMiles() {
		return miles;
	}

	public void setMiles(BigDecimal miles) {
		this.miles = miles;
	}

	public BigDecimal getMileage() {
		return mileage;
	}

	public void setMileage(BigDecimal mileage) {
		this.mileage = mileage;
	}

	public Integer getIsAuto() {
		return isAuto;
	}

	public void setIsAuto(Integer isAuto) {
		this.isAuto = isAuto;
	}

	public BigDecimal getAuto() {
		return auto;
	}

	public void setAuto(BigDecimal auto) {
		this.auto = auto;
	}

	public int getIsWet() {
		return isWet;
	}

	public void setIsWet(int isWet) {
		this.isWet = isWet;
	}

	public int getIsDust() {
		return isDust;
	}

	public void setIsDust(int isDust) {
		this.isDust = isDust;
	}

	public int getIsSmoke() {
		return isSmoke;
	}

	public void setIsSmoke(int isSmoke) {
		this.isSmoke = isSmoke;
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

	public int getIsMakeUp() {
		return isMakeUp;
	}

	public void setIsMakeUp(int isMakeUp) {
		this.isMakeUp = isMakeUp;
	}

	public int getIsPhotoDouble() {
		return isPhotoDouble;
	}

	public void setIsPhotoDouble(int isPhotoDouble) {
		this.isPhotoDouble = isPhotoDouble;
	}

	public BigDecimal getBump() {
		return bump;
	}

	public void setBump(BigDecimal bump) {
		this.bump = bump;
	}

	public BigDecimal getTotalBump() {
		return totalBump;
	}

	public void setTotalBump(BigDecimal totalBump) {
		this.totalBump = totalBump;
	}

	public BigDecimal getAllowance() {
		return allowance;
	}

	public void setAllowance(BigDecimal allowance) {
		this.allowance = allowance;
	}

	public BigDecimal getProps() {
		return props;
	}

	public void setProps(BigDecimal props) {
		this.props = props;
	}

	public BigDecimal getAdjustment() {
		return adjustment;
	}

	public void setAdjustment(BigDecimal adjustment) {
		this.adjustment = adjustment;
	}

	public BigDecimal getAdditionalSpot() {
		return additionalSpot;
	}

	public void setAdditionalSpot(BigDecimal additionalSpot) {
		this.additionalSpot = additionalSpot;
	}

	public BigDecimal getIntegrationFee() {
		return integrationFee;
	}

	public void setIntegrationFee(BigDecimal integrationFee) {
		this.integrationFee = integrationFee;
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

	public BigDecimal getForeignUse() {
		return foreignUse;
	}

	public void setForeignUse(BigDecimal foreignUse) {
		this.foreignUse = foreignUse;
	}

	public Integer getIsFlagged() {
		return isFlagged;
	}

	public void setIsFlagged(Integer isFlagged) {
		this.isFlagged = isFlagged;
	}

	public String getErrorMessage() {
		return errorMessage;
	}

	public void setErrorMessage(String errorMessage) {
		this.errorMessage = errorMessage;
	}

	public int getIsSuccess() {
		return isSuccess;
	}

	public void setIsSuccess(int isSuccess) {
		this.isSuccess = isSuccess;
	}

	public Integer getOccupationId() {
		return occupationId;
	}

	public void setOccupationId(Integer occupationId) {
		this.occupationId = occupationId;
	}

	public Integer getOtherPayDefinitionId() {
		return otherPayDefinitionId;
	}

	public void setOtherPayDefinitionId(Integer otherPayDefinitionId) {
		this.otherPayDefinitionId = otherPayDefinitionId;
	}

	public Integer getTextId() {
		return textId;
	}

	public void setTextId(Integer textId) {
		this.textId = textId;
	}

	public String getResidentGeoCode() {
		return residentGeoCode;
	}

	public void setResidentGeoCode(String residentGeoCode) {
		this.residentGeoCode = residentGeoCode;
	}

	public Long getTimecardDayId() {
		return timecardDayId;
	}

	public void setTimecardDayId(Long timecardDayId) {
		this.timecardDayId = timecardDayId;
	}

	public BigDecimal getDailyPay() {
		return dailyPay;
	}

	public void setDailyPay(BigDecimal dailyPay) {
		this.dailyPay = dailyPay;
	}

	public String getFringeStatus() {
		return fringeStatus;
	}

	public void setFringeStatus(String fringeStatus) {
		this.fringeStatus = fringeStatus;
	}

	public List<CrewTimecardDayDto> getTimecardDayList() {
		return timecardDayList;
	}

	public void setTimecardDayList(List<CrewTimecardDayDto> timecardDayList) {
		this.timecardDayList = timecardDayList;
	}

	public List<UnionComboDto> getUnionLocalList() {
		return unionLocalList;
	}

	public void setUnionLocalList(List<UnionComboDto> unionLocalList) {
		this.unionLocalList = unionLocalList;
	}

	public List<TimecardOccupationComboDto> getOccupationList() {
		return occupationList;
	}

	public void setOccupationList(List<TimecardOccupationComboDto> occupationList) {
		this.occupationList = occupationList;
	}

	public List<TCWorkStatusComboDto> getWorkStatusList() {
		return workStatusList;
	}

	public void setWorkStatusList(List<TCWorkStatusComboDto> workStatusList) {
		this.workStatusList = workStatusList;
	}

	public List<PayDetailDto> getPayDetailList() {
		return payDetailList;
	}

	public void setPayDetailList(List<PayDetailDto> payDetailList) {
		this.payDetailList = payDetailList;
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

	public List<OneDaySagTotalDto> getTotalList() {
		return totalList;
	}

	public void setTotalList(List<OneDaySagTotalDto> totalList) {
		this.totalList = totalList;
	}

	public List<MessageDto> getMessageList() {
		return messageList;
	}

	public void setMessageList(List<MessageDto> messageList) {
		this.messageList = messageList;
	}

	public Integer getIsPensionAdjustment() {
		return isPensionAdjustment;
	}

	public void setIsPensionAdjustment(Integer isPensionAdjustment) {
		this.isPensionAdjustment = isPensionAdjustment;
	}

	public int getIsHomePlan() {
		return isHomePlan;
	}

	public void setIsHomePlan(int isHomePlan) {
		this.isHomePlan = isHomePlan;
	}

	public int getIsMinWageError() {
		return isMinWageError;
	}

	public void setIsMinWageError(int isMinWageError) {
		this.isMinWageError = isMinWageError;
	}

	public BigDecimal getRoundedGross() {
		return roundedGross;
	}

	public void setRoundedGross(BigDecimal roundedGross) {
		this.roundedGross = roundedGross;
	}

	public Integer getIsClientUser() {
		return isClientUser;
	}

	public void setIsClientUser(Integer isClientUser) {
		this.isClientUser = isClientUser;
	}

	public int getIsExemptWageError() {
		return isExemptWageError;
	}

	public void setIsExemptWageError(int isExemptWageError) {
		this.isExemptWageError = isExemptWageError;
	}

	public String getSource() {
		return source;
	}

	public void setSource(String source) {
		this.source = source;
	}

	public Integer getIsHtgCaluculate() {
		return isHtgCaluculate;
	}

	public void setIsHtgCaluculate(Integer isHtgCaluculate) {
		this.isHtgCaluculate = isHtgCaluculate;
	}

	public Integer getIsGarnishmentExists() {
		return isGarnishmentExists;
	}

	public void setIsGarnishmentExists(Integer isGarnishmentExists) {
		this.isGarnishmentExists = isGarnishmentExists;
	}

	public Integer getIsStandardTime() {
		return isStandardTime;
	}

	public void setIsStandardTime(Integer isStandardTime) {
		this.isStandardTime = isStandardTime;
	}
}