package com.capspay.dto.timecard;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.Date;
import java.util.List;



public class HourTimecardDto implements Serializable {

	private static final long serialVersionUID = -1985404879250899532L;

	// Initialized from TimeCard

	private Long timecardHeaderId;
	private Integer eorId;
	private Integer clientId;
	private String clientType;
	private Integer projectId;
	private Long batchId;
	private String batchType;
	private Integer projectEmployeeId;
	// private Integer occupationId;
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
	private String corporationName;

	// Coalesce From TimeCardHeader - EmOccupation
	private BigDecimal payRate;
	private String rateUnits = "H";
	private BigDecimal hourlyPayRate;
	private Integer isPayPremiumOT;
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
	private String workStartWeek; // coalesced from  tc_timecard_header.startOfWeek in  HRCPayCardCompositeSqlMap.selectPcPayCardCompositeById
	private String dueDate;
	private Integer clientProductionJobNumberId;
	private String productionJobNumber;
	private String batchStatus;

	// EOR Employee
	private Integer isCwftExempt;
	private Integer isCfwtExemptForBatch;
	private Integer isSickTimeAccrual;
	private Integer isSickTimeAccrualForProject;
	private Integer isVacationAccrual;
	private Integer updateCount;
	private String updateUser;
	private String expenseLocation;
	private Integer projectLocationId;
	private String contractType;
	private String message;
	private String homeDivision;
	private Integer isCorp;
	private Long timecardHeaderAdjustmentId;
	private Integer isNegativeAdjustment;
	private Integer isAdjustBilling;
	private Integer isAdjustEOR;
	private Integer isVoidCheck;
	private Integer isAdjustOrigGeocode;
	private Integer isAdjustPendingEORTax;
	private String residentGeocode;
	private Integer workPeriodDay;
	private Integer workPeriodWeek;
	private Integer workPeriodByWeek;
	private Integer workPeriodSemiMonth;
	private Integer workPeriodMonth;
	private Integer workPeriodQuarter;
	private Integer workPeriodSemiAnnual;
	private Integer workPeriodAnnual;
	private Date updateDatetime;
	private Integer workZoneId;
	private Integer workStatusId;
	private Integer deleted;
	

	// list of HourTimecard Gross List
	private List<HourTimecardGrossDto> hourTimecardGrossList;

	

	public Long getTimecardHeaderId() {
		return timecardHeaderId;
	}

	public void setTimecardHeaderId(Long timecardHeaderId) {
		this.timecardHeaderId = timecardHeaderId;
	}

	public Integer getEorId() {
		return eorId;
	}

	public void setEorId(Integer eorId) {
		this.eorId = eorId;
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

	public Long getBatchId() {
		return batchId;
	}

	public void setBatchId(Long batchId) {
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

	public String getCorporationName() {
		return corporationName;
	}

	public void setCorporationName(String corporationName) {
		this.corporationName = corporationName;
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

	public Integer getIsPayPremiumOT() {
		return isPayPremiumOT;
	}

	public void setIsPayPremiumOT(Integer isPayPremiumOT) {
		this.isPayPremiumOT = isPayPremiumOT;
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

	public void setContractUnionScheduleOccupationId(Integer contractUnionScheduleOccupationId) {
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

	public Integer getIsCwftExempt() {
		return isCwftExempt;
	}

	public void setIsCwftExempt(Integer isCwftExempt) {
		this.isCwftExempt = isCwftExempt;
	}

	public Integer getIsCfwtExemptForBatch() {
		return isCfwtExemptForBatch;
	}

	public void setIsCfwtExemptForBatch(Integer isCfwtExemptForBatch) {
		this.isCfwtExemptForBatch = isCfwtExemptForBatch;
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

	public String getMessage() {
		return message;
	}

	public void setMessage(String message) {
		this.message = message;
	}

	public String getHomeDivision() {
		return homeDivision;
	}

	public void setHomeDivision(String homeDivision) {
		this.homeDivision = homeDivision;
	}

	public Integer getIsCorp() {
		return isCorp;
	}

	public void setIsCorp(Integer isCorp) {
		this.isCorp = isCorp;
	}

	public Long getTimecardHeaderAdjustmentId() {
		return timecardHeaderAdjustmentId;
	}

	public void setTimecardHeaderAdjustmentId(Long timecardHeaderAdjustmentId) {
		this.timecardHeaderAdjustmentId = timecardHeaderAdjustmentId;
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

	public Integer getWorkPeriodDay() {
		return workPeriodDay;
	}

	public void setWorkPeriodDay(Integer workPeriodDay) {
		this.workPeriodDay = workPeriodDay;
	}

	public Integer getWorkPeriodWeek() {
		return workPeriodWeek;
	}

	public void setWorkPeriodWeek(Integer workPeriodWeek) {
		this.workPeriodWeek = workPeriodWeek;
	}

	public Integer getWorkPeriodByWeek() {
		return workPeriodByWeek;
	}

	public void setWorkPeriodByWeek(Integer workPeriodByWeek) {
		this.workPeriodByWeek = workPeriodByWeek;
	}

	public Integer getWorkPeriodSemiMonth() {
		return workPeriodSemiMonth;
	}

	public void setWorkPeriodSemiMonth(Integer workPeriodSemiMonth) {
		this.workPeriodSemiMonth = workPeriodSemiMonth;
	}

	public Integer getWorkPeriodMonth() {
		return workPeriodMonth;
	}

	public void setWorkPeriodMonth(Integer workPeriodMonth) {
		this.workPeriodMonth = workPeriodMonth;
	}

	public Integer getWorkPeriodQuarter() {
		return workPeriodQuarter;
	}

	public void setWorkPeriodQuarter(Integer workPeriodQuarter) {
		this.workPeriodQuarter = workPeriodQuarter;
	}

	public Integer getWorkPeriodSemiAnnual() {
		return workPeriodSemiAnnual;
	}

	public void setWorkPeriodSemiAnnual(Integer workPeriodSemiAnnual) {
		this.workPeriodSemiAnnual = workPeriodSemiAnnual;
	}

	public Integer getWorkPeriodAnnual() {
		return workPeriodAnnual;
	}

	public void setWorkPeriodAnnual(Integer workPeriodAnnual) {
		this.workPeriodAnnual = workPeriodAnnual;
	}

	public Date getUpdateDatetime() {
		return updateDatetime;
	}

	public void setUpdateDatetime(Date updateDatetime) {
		this.updateDatetime = updateDatetime;
	}

	public Integer getWorkZoneId() {
		return workZoneId;
	}

	public void setWorkZoneId(Integer workZoneId) {
		this.workZoneId = workZoneId;
	}

	public Integer getWorkStatusId() {
		return workStatusId;
	}

	public void setWorkStatusId(Integer workStatusId) {
		this.workStatusId = workStatusId;
	}

	public Integer getDeleted() {
		return deleted;
	}

	public void setDeleted(Integer deleted) {
		this.deleted = deleted;
	}

	public List<HourTimecardGrossDto> getHourTimecardGrossList() {
		return hourTimecardGrossList;
	}

	public void setHourTimecardGrossList(List<HourTimecardGrossDto> hourTimecardGrossList) {
		this.hourTimecardGrossList = hourTimecardGrossList;
	}

}
