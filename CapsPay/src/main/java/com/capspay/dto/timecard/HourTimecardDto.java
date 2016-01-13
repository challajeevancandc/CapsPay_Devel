package com.capspay.dto.timecard;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.List;



public class HourTimecardDto implements Serializable {

	private static final long serialVersionUID = -1985404879250899532L;

	// Initialized from TimeCard
	private Integer clientId;
	
	private Integer projectId;
	
	private Integer batchId;
	
	private String batchType;
	
	private Integer projectEmployeeId;
	
	private String clientType;
	
	private Integer timecardHeaderId;
	
	private Integer paycardId;
	
	private Integer paycardIdAdjustedFrom;
	
	private Integer occupationId;
	
	private Integer eorId;
	
	private Integer isNegativeAdjustment;
	
	private Integer isAdjustBilling;
	
	private Integer isAdjustEOR;
	
	private Integer isVoidCheck;
	
	private Integer isAdjustOrigGeocode;
	
	private Integer isAdjustPendingEORTax;
	
	private String residentGeocode;
	
	private String checkMemo;
	
	private Integer employeeTypeId;
	
	private Integer flagged;

	// From ClProject
	private String projectName;

	// From EmProjectEmployee
	private Integer employeeId;
	
	private String contractName;
	
	private Integer contractId;
	
	private Integer contractUnionId;
	
	private Integer contractUnionScheduleId;
	
	private String wcompTypeCode;

	// From EmEmployee
	private String lastName;
	
	private String firstName;
	
	private String ssn;
	
	private Integer eorEmployeeId;
	
	private String fullAddress;
	
	private String employeeTypeName;
	
	private String corpName;
	
	// From AaEmployeeType when EoEorEmployee exists (e.g. SSN)
	private boolean isCorp;

	// Coalesce From TimeCardHeader - EmOccupation
	private BigDecimal payRate;
	
	private String rateUnits = "H";
	
	private BigDecimal hourlyPayRate;
	
	private Integer payPremiumOT;
	
	private BigDecimal otPremiumBasedOn = BigDecimal.valueOf(10.0000D);
	
	private BigDecimal hourlyOTRate;

	// Coalesce From TimeCardHeader - PaBatch
	private Integer locationId;

	// From AxUnionLocal
	private String unionId;

	// Coalesce From TimeCardHeader - EmScheduleOccupation
	private Integer contractUnionScheduleOccupationId;
	
	private String occupationCode;
	
	private String occupationDescription; // aka JobTitle

	// From TcTimecardHeader
	private String timecardType;
	
	private String prevTimecardType;

	// From PaBatch
	private String workStartWeek; // coalesced from tc_timecard_header.startOfWeek in HRCPayCardCompositeSqlMap.selectPcPayCardCompositeById
	
	private String dueDate;
	
	private Integer clientProductionJobNumberId;
	
	private String productionJobNumber;
	
	private String batchStatus;
	
	// SuTrackingKeySet
	private String tk1Name;
	
	private Integer tk1Allow;
	
	private Integer tk1Req;
	
	private String tk2Name;
	
	private Integer tk2Allow;
	
	private Integer tk2Req;
	
	private String tk3Name;
	
	private Integer tk3Allow;
	
	private Integer tk3Req;
	
	private String tk4Name;
	
	private Integer tk4Allow;
	
	private Integer tk4Req;
	
	private String tk5Name;
	
	private Integer tk5Allow;
	
	private Integer tk5Req;
	
	private String tk6Name;
	
	private Integer tk6Allow;
	
	private Integer tk6Req;
	
	private String tk7Name;
	
	private Integer tk7Allow;
	
	private Integer tk7Req;
	
	private String tk8Name;
	
	private Integer tk8Allow;
	
	private Integer tk8Req;
	
	private String tk9Name;
	
	private Integer tk9Allow;
	
	private Integer tk9Req;
	
	private String tk10Name;
	
	private Integer tk10Allow;
	
	private Integer tk10Req;
	
	// EOR Employee
	private Integer isCwftExempt;
	
	private String isCfwtExemptForBatch;
	
	private Integer isSickTimeAccrual;
	
	private String isSickTimeAccrualForProject;
	
	private Integer isVacationAccrual;
	
	private Integer updateCount;
	
	private String updateUser;
	
	private String expenseLocation;
	
	private Integer projectLocationId;
	
	private String contractType;
	
	//list of HourTimecard Gross List
	private List<HourTimecardGrossDto> hourTimecardGrossList;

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

	public Integer getBatchId() {
		return batchId;
	}

	public void setBatchId(Integer batchId) {
		this.batchId = batchId;
	}

	public String getBatchType() {
		return batchType;
	}

	public void setBatchType(String batchType) {
		this.batchType = batchType;
	}

	public Integer getProjectEmployeeId() {
		return projectEmployeeId;
	}

	public void setProjectEmployeeId(Integer projectEmployeeId) {
		this.projectEmployeeId = projectEmployeeId;
	}

	public String getClientType() {
		return clientType;
	}

	public void setClientType(String clientType) {
		this.clientType = clientType;
	}

	public Integer getTimecardHeaderId() {
		return timecardHeaderId;
	}

	public void setTimecardHeaderId(Integer timecardHeaderId) {
		this.timecardHeaderId = timecardHeaderId;
	}

	public Integer getPaycardId() {
		return paycardId;
	}

	public void setPaycardId(Integer paycardId) {
		this.paycardId = paycardId;
	}

	public Integer getPaycardIdAdjustedFrom() {
		return paycardIdAdjustedFrom;
	}

	public void setPaycardIdAdjustedFrom(Integer paycardIdAdjustedFrom) {
		this.paycardIdAdjustedFrom = paycardIdAdjustedFrom;
	}

	public Integer getOccupationId() {
		return occupationId;
	}

	public void setOccupationId(Integer occupationId) {
		this.occupationId = occupationId;
	}

	public Integer getEorId() {
		return eorId;
	}

	public void setEorId(Integer eorId) {
		this.eorId = eorId;
	}

	public Integer getIsNegativeAdjustment() {
		return isNegativeAdjustment;
	}

	public void setIsNegativeAdjustment(Integer isNegativeAdjustment) {
		this.isNegativeAdjustment = isNegativeAdjustment;
	}

	public Integer getIsAdjustBilling() {
		return isAdjustBilling;
	}

	public void setIsAdjustBilling(Integer isAdjustBilling) {
		this.isAdjustBilling = isAdjustBilling;
	}

	public Integer getIsAdjustEOR() {
		return isAdjustEOR;
	}

	public void setIsAdjustEOR(Integer isAdjustEOR) {
		this.isAdjustEOR = isAdjustEOR;
	}

	public Integer getIsVoidCheck() {
		return isVoidCheck;
	}

	public void setIsVoidCheck(Integer isVoidCheck) {
		this.isVoidCheck = isVoidCheck;
	}

	public Integer getIsAdjustOrigGeocode() {
		return isAdjustOrigGeocode;
	}

	public void setIsAdjustOrigGeocode(Integer isAdjustOrigGeocode) {
		this.isAdjustOrigGeocode = isAdjustOrigGeocode;
	}

	public Integer getIsAdjustPendingEORTax() {
		return isAdjustPendingEORTax;
	}

	public void setIsAdjustPendingEORTax(Integer isAdjustPendingEORTax) {
		this.isAdjustPendingEORTax = isAdjustPendingEORTax;
	}

	public String getResidentGeocode() {
		return residentGeocode;
	}

	public void setResidentGeocode(String residentGeocode) {
		this.residentGeocode = residentGeocode;
	}

	public String getCheckMemo() {
		return checkMemo;
	}

	public void setCheckMemo(String checkMemo) {
		this.checkMemo = checkMemo;
	}

	public Integer getEmployeeTypeId() {
		return employeeTypeId;
	}

	public void setEmployeeTypeId(Integer employeeTypeId) {
		this.employeeTypeId = employeeTypeId;
	}

	public Integer getFlagged() {
		return flagged;
	}

	public void setFlagged(Integer flagged) {
		this.flagged = flagged;
	}

	public String getProjectName() {
		return projectName;
	}

	public void setProjectName(String projectName) {
		this.projectName = projectName;
	}

	public Integer getEmployeeId() {
		return employeeId;
	}

	public void setEmployeeId(Integer employeeId) {
		this.employeeId = employeeId;
	}

	public String getContractName() {
		return contractName;
	}

	public void setContractName(String contractName) {
		this.contractName = contractName;
	}

	public Integer getContractId() {
		return contractId;
	}

	public void setContractId(Integer contractId) {
		this.contractId = contractId;
	}

	public Integer getContractUnionId() {
		return contractUnionId;
	}

	public void setContractUnionId(Integer contractUnionId) {
		this.contractUnionId = contractUnionId;
	}

	public Integer getContractUnionScheduleId() {
		return contractUnionScheduleId;
	}

	public void setContractUnionScheduleId(Integer contractUnionScheduleId) {
		this.contractUnionScheduleId = contractUnionScheduleId;
	}

	public String getWcompTypeCode() {
		return wcompTypeCode;
	}

	public void setWcompTypeCode(String wcompTypeCode) {
		this.wcompTypeCode = wcompTypeCode;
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

	public String getSsn() {
		return ssn;
	}

	public void setSsn(String ssn) {
		this.ssn = ssn;
	}

	public Integer getEorEmployeeId() {
		return eorEmployeeId;
	}

	public void setEorEmployeeId(Integer eorEmployeeId) {
		this.eorEmployeeId = eorEmployeeId;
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

	public String getCorpName() {
		return corpName;
	}

	public void setCorpName(String corpName) {
		this.corpName = corpName;
	}

	public boolean isCorp() {
		return isCorp;
	}

	public void setCorp(boolean isCorp) {
		this.isCorp = isCorp;
	}

	public BigDecimal getPayRate() {
		return payRate;
	}

	public void setPayRate(BigDecimal payRate) {
		this.payRate = payRate;
	}

	public String getRateUnits() {
		return rateUnits;
	}

	public void setRateUnits(String rateUnits) {
		this.rateUnits = rateUnits;
	}

	public BigDecimal getHourlyPayRate() {
		return hourlyPayRate;
	}

	public void setHourlyPayRate(BigDecimal hourlyPayRate) {
		this.hourlyPayRate = hourlyPayRate;
	}

	public Integer getPayPremiumOT() {
		return payPremiumOT;
	}

	public void setPayPremiumOT(Integer payPremiumOT) {
		this.payPremiumOT = payPremiumOT;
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

	public Integer getLocationId() {
		return locationId;
	}

	public void setLocationId(Integer locationId) {
		this.locationId = locationId;
	}

	public String getUnionId() {
		return unionId;
	}

	public void setUnionId(String unionId) {
		this.unionId = unionId;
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

	public String getOccupationDescription() {
		return occupationDescription;
	}

	public void setOccupationDescription(String occupationDescription) {
		this.occupationDescription = occupationDescription;
	}

	public String getTimecardType() {
		return timecardType;
	}

	public void setTimecardType(String timecardType) {
		this.timecardType = timecardType;
	}

	public String getPrevTimecardType() {
		return prevTimecardType;
	}

	public void setPrevTimecardType(String prevTimecardType) {
		this.prevTimecardType = prevTimecardType;
	}

	public String getWorkStartWeek() {
		return workStartWeek;
	}

	public void setWorkStartWeek(String workStartWeek) {
		this.workStartWeek = workStartWeek;
	}

	public String getDueDate() {
		return dueDate;
	}

	public void setDueDate(String dueDate) {
		this.dueDate = dueDate;
	}

	public Integer getClientProductionJobNumberId() {
		return clientProductionJobNumberId;
	}

	public void setClientProductionJobNumberId(Integer clientProductionJobNumberId) {
		this.clientProductionJobNumberId = clientProductionJobNumberId;
	}

	public String getProductionJobNumber() {
		return productionJobNumber;
	}

	public void setProductionJobNumber(String productionJobNumber) {
		this.productionJobNumber = productionJobNumber;
	}

	public String getBatchStatus() {
		return batchStatus;
	}

	public void setBatchStatus(String batchStatus) {
		this.batchStatus = batchStatus;
	}

	public String getTk1Name() {
		return tk1Name;
	}

	public void setTk1Name(String tk1Name) {
		this.tk1Name = tk1Name;
	}

	public Integer getTk1Allow() {
		return tk1Allow;
	}

	public void setTk1Allow(Integer tk1Allow) {
		this.tk1Allow = tk1Allow;
	}

	public Integer getTk1Req() {
		return tk1Req;
	}

	public void setTk1Req(Integer tk1Req) {
		this.tk1Req = tk1Req;
	}

	public String getTk2Name() {
		return tk2Name;
	}

	public void setTk2Name(String tk2Name) {
		this.tk2Name = tk2Name;
	}

	public Integer getTk2Allow() {
		return tk2Allow;
	}

	public void setTk2Allow(Integer tk2Allow) {
		this.tk2Allow = tk2Allow;
	}

	public Integer getTk2Req() {
		return tk2Req;
	}

	public void setTk2Req(Integer tk2Req) {
		this.tk2Req = tk2Req;
	}

	public String getTk3Name() {
		return tk3Name;
	}

	public void setTk3Name(String tk3Name) {
		this.tk3Name = tk3Name;
	}

	public Integer getTk3Allow() {
		return tk3Allow;
	}

	public void setTk3Allow(Integer tk3Allow) {
		this.tk3Allow = tk3Allow;
	}

	public Integer getTk3Req() {
		return tk3Req;
	}

	public void setTk3Req(Integer tk3Req) {
		this.tk3Req = tk3Req;
	}

	public String getTk4Name() {
		return tk4Name;
	}

	public void setTk4Name(String tk4Name) {
		this.tk4Name = tk4Name;
	}

	public Integer getTk4Allow() {
		return tk4Allow;
	}

	public void setTk4Allow(Integer tk4Allow) {
		this.tk4Allow = tk4Allow;
	}

	public Integer getTk4Req() {
		return tk4Req;
	}

	public void setTk4Req(Integer tk4Req) {
		this.tk4Req = tk4Req;
	}

	public String getTk5Name() {
		return tk5Name;
	}

	public void setTk5Name(String tk5Name) {
		this.tk5Name = tk5Name;
	}

	public Integer getTk5Allow() {
		return tk5Allow;
	}

	public void setTk5Allow(Integer tk5Allow) {
		this.tk5Allow = tk5Allow;
	}

	public Integer getTk5Req() {
		return tk5Req;
	}

	public void setTk5Req(Integer tk5Req) {
		this.tk5Req = tk5Req;
	}

	public String getTk6Name() {
		return tk6Name;
	}

	public void setTk6Name(String tk6Name) {
		this.tk6Name = tk6Name;
	}

	public Integer getTk6Allow() {
		return tk6Allow;
	}

	public void setTk6Allow(Integer tk6Allow) {
		this.tk6Allow = tk6Allow;
	}

	public Integer getTk6Req() {
		return tk6Req;
	}

	public void setTk6Req(Integer tk6Req) {
		this.tk6Req = tk6Req;
	}

	public String getTk7Name() {
		return tk7Name;
	}

	public void setTk7Name(String tk7Name) {
		this.tk7Name = tk7Name;
	}

	public Integer getTk7Allow() {
		return tk7Allow;
	}

	public void setTk7Allow(Integer tk7Allow) {
		this.tk7Allow = tk7Allow;
	}

	public Integer getTk7Req() {
		return tk7Req;
	}

	public void setTk7Req(Integer tk7Req) {
		this.tk7Req = tk7Req;
	}

	public String getTk8Name() {
		return tk8Name;
	}

	public void setTk8Name(String tk8Name) {
		this.tk8Name = tk8Name;
	}

	public Integer getTk8Allow() {
		return tk8Allow;
	}

	public void setTk8Allow(Integer tk8Allow) {
		this.tk8Allow = tk8Allow;
	}

	public Integer getTk8Req() {
		return tk8Req;
	}

	public void setTk8Req(Integer tk8Req) {
		this.tk8Req = tk8Req;
	}

	public String getTk9Name() {
		return tk9Name;
	}

	public void setTk9Name(String tk9Name) {
		this.tk9Name = tk9Name;
	}

	public Integer getTk9Allow() {
		return tk9Allow;
	}

	public void setTk9Allow(Integer tk9Allow) {
		this.tk9Allow = tk9Allow;
	}

	public Integer getTk9Req() {
		return tk9Req;
	}

	public void setTk9Req(Integer tk9Req) {
		this.tk9Req = tk9Req;
	}

	public String getTk10Name() {
		return tk10Name;
	}

	public void setTk10Name(String tk10Name) {
		this.tk10Name = tk10Name;
	}

	public Integer getTk10Allow() {
		return tk10Allow;
	}

	public void setTk10Allow(Integer tk10Allow) {
		this.tk10Allow = tk10Allow;
	}

	public Integer getTk10Req() {
		return tk10Req;
	}

	public void setTk10Req(Integer tk10Req) {
		this.tk10Req = tk10Req;
	}

	public Integer getIsCwftExempt() {
		return isCwftExempt;
	}

	public void setIsCwftExempt(Integer isCwftExempt) {
		this.isCwftExempt = isCwftExempt;
	}

	public String getIsCfwtExemptForBatch() {
		return isCfwtExemptForBatch;
	}

	public void setIsCfwtExemptForBatch(String isCfwtExemptForBatch) {
		this.isCfwtExemptForBatch = isCfwtExemptForBatch;
	}

	public Integer getIsSickTimeAccrual() {
		return isSickTimeAccrual;
	}

	public void setIsSickTimeAccrual(Integer isSickTimeAccrual) {
		this.isSickTimeAccrual = isSickTimeAccrual;
	}

	public String getIsSickTimeAccrualForProject() {
		return isSickTimeAccrualForProject;
	}

	public void setIsSickTimeAccrualForProject(String isSickTimeAccrualForProject) {
		this.isSickTimeAccrualForProject = isSickTimeAccrualForProject;
	}

	public Integer getIsVacationAccrual() {
		return isVacationAccrual;
	}

	public void setIsVacationAccrual(Integer isVacationAccrual) {
		this.isVacationAccrual = isVacationAccrual;
	}

	public Integer getUpdateCount() {
		return updateCount;
	}

	public void setUpdateCount(Integer updateCount) {
		this.updateCount = updateCount;
	}

	public String getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(String updateUser) {
		this.updateUser = updateUser;
	}

	public String getExpenseLocation() {
		return expenseLocation;
	}

	public void setExpenseLocation(String expenseLocation) {
		this.expenseLocation = expenseLocation;
	}

	public Integer getProjectLocationId() {
		return projectLocationId;
	}

	public void setProjectLocationId(Integer projectLocationId) {
		this.projectLocationId = projectLocationId;
	}

	public String getContractType() {
		return contractType;
	}

	public void setContractType(String contractType) {
		this.contractType = contractType;
	}

	public List<HourTimecardGrossDto> getHourTimecardGrossList() {
		return hourTimecardGrossList;
	}

	public void setHourTimecardGrossList(List<HourTimecardGrossDto> hourTimecardGrossList) {
		this.hourTimecardGrossList = hourTimecardGrossList;
	}
	
	

}
