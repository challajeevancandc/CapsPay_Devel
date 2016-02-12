package com.capspay.dto.timecard;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.List;

public class CrewTimecardHeaderDto implements Serializable {

	private static final long serialVersionUID = 7059048172801624909L;

	private Long timecardHeaderId;
	
	private String startOfWeek;

	private Integer locationId;
	
	private Integer projectLocationId;
	
	private String workLocation;

	private Integer unionLocalId;
	
	private String unionLocal;
	
	private Integer occupationId;

	private String jobTitle;

	private String taxFrequency;

	private Integer clientProductionJobNumberId;
	
	private String clientProductionJobNumber;

	private BigDecimal negotiationRate;

	private String rateUnit;

	private BigDecimal guaranteeHours;
		
	private BigDecimal hourlyPayRate;
	
	private Integer isPayPremiumOt;
	
	private BigDecimal scaleOtRate;
	
	private Integer guaranteeDays;
	
	private Integer isAllowPartialWorkWeek;
	
	private Integer isCfwtExempt;
	
	private Integer isSickTimeAccrual;
    
    private Integer hireLocationId;
    
    private BigDecimal dayOverride;
    
    private String timecardType;
    
    private String clientType;
    
    //Default batch Information
    private Long batchId;
    
    private String batchStatus ;
    
    private String workStartDate;
    
    private String timecardSOW;
    
    private String defaultWorkZone;
    
    private Integer isAllowWalkingMeals;
    
    private Integer isSuppressRegPay;
    
    private Integer isTravelAtOTPremRate;
    
    private Integer isDefaultOnProd;
	
	private Integer isWaiveMp;
	
	private Integer isIgnorePremiumOT;
	
	private Integer isAllowPremiumOT;
	
	private String contractType ;
	
	private String amDepartment;
	
	private Integer isOptionToWaiveMp;
	
	private Integer isForceToZeroScale;
	
	private Integer isUnlockCommOccPayRates;
	
	private Integer isUseCostcodeMapping;
	    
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
    
    private String unionId;
    
    private Integer contractUnionId;
    
    private Integer projectId;
    
    private Integer projectEmployeeId;
    
    private BigDecimal payRate;
    
    private Integer isPayPremiumOTBasedOn;
    
    private BigDecimal hourlyOTRate;
    
    private BigDecimal minCallHours;
    
    private String message;
	
	private List<TimecardDayDto> timecardDayList;

	public Long getTimecardHeaderId() {
		return timecardHeaderId;
	}

	public void setTimecardHeaderId(Long timecardHeaderId) {
		this.timecardHeaderId = timecardHeaderId;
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

	public Integer getIsSickTimeAccrual() {
		return isSickTimeAccrual;
	}

	public void setIsSickTimeAccrual(Integer isSickTimeAccrual) {
		this.isSickTimeAccrual = isSickTimeAccrual;
	}

	public Integer getHireLocationId() {
		return hireLocationId;
	}

	public void setHireLocationId(Integer hireLocationId) {
		this.hireLocationId = hireLocationId;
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

	public String getClientType() {
		return clientType;
	}

	public void setClientType(String clientType) {
		this.clientType = clientType;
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

	public String getMessage() {
		return message;
	}

	public void setMessage(String message) {
		this.message = message;
	}

	public List<TimecardDayDto> getTimecardDayList() {
		return timecardDayList;
	}

	public void setTimecardDayList(List<TimecardDayDto> timecardDayList) {
		this.timecardDayList = timecardDayList;
	}

	
}
