package com.capspay.dto.common;

import java.math.BigDecimal;
import java.util.Date;

public class ProcessTimecardDto {
    private Integer id;
    private Integer eorId;
    private Long timecardHeaderId;
    private Long timecardDayId;
    private Integer timecardTypeId;
    private String timecardType;
    private String startOfWeek;
    private String ssn;
    private Integer eorEmployeeId;
    private Integer employeeId;
    private Integer employeeTypeId;
    private String empType;
    private String firstName;
    private String lastName;
    private Integer loanOutId;
    private String loanOutName;
    private String middleName;
    private Long batchId;
    private String batchStatus;
    private String batchType;
    private Integer clientId;
    private String clientType;
    private Integer projectId;
    private Integer projectLocationID;
    private Integer locationId;
    private String workStatus;
    private String workZone;
    private String geocode;
    private String locationCode;
    private Integer unionLocalId;
    private String unionId;
    private String contractType;
    private String occupationCode;
    private Integer updateUser;
    private Integer isClientUser;
    private Integer hireLocationId;
    private BigDecimal negotiationRate;
    private BigDecimal dmnegotiationRate;
    private String rateUnit;
    private BigDecimal guaranteeHours;
    private BigDecimal dmguaranteeHours;
    private Integer guaranteeDays;
    private BigDecimal hourlyPayRate;
    private BigDecimal hourlyOTRate;
    private Integer isPayPremiumOt;
    private Integer isAllowPartialWorkWeek;
    private Integer isCfwtExempt;
    private Integer isDeductionCalculated;
    private BigDecimal estimatedGross;
    private Integer contractId;
    private String gridDate;
    private Integer gridIndex;
    private BigDecimal timeIn;
    private BigDecimal timeOut;
    private String tk1value;
    private String tk2value;
    private String tk3value;
    private String tk4value;
    private String tk5value;
    private String tk6value;
    private String tk7value;
    private String tk8value;
    private String tk9value;
    private String tk10value;
    private BigDecimal unPaidTravelHoursFrom;
    private BigDecimal unPaidTravelHoursTo;
    private BigDecimal travelHours;
    private Integer isNdb;
    private Integer isHalfDay;
    private BigDecimal NDBTimeOut;
    private BigDecimal NDBTimeIn;
    private BigDecimal meal1TimeOut;
    private BigDecimal meal1TimeIn;
    private BigDecimal meal2TimeOut;
    private BigDecimal meal2TimeIn;
    private Integer isApplyGracePeriod1;
    private Integer isApplyGracePeriod2;
    private Integer isApplyWrapPeriod;
    private Integer isWalkingMeal1;
    private Integer minimumCallHours;
    private BigDecimal totalGross;
    private Integer isdeleted;
    private Integer updateCount;
    private Date updatedOn;
    private Integer updatedBy;
    private String timecardTrackingId;
    private String zipCode;
    private Integer tcDocumentPageNumbers;
    private String defaultMsgs;
    private Integer isErrored;
    private Integer projectEmployeeId;
    private Integer occupationId;
    private Integer contractUnionScheduleOccupationId;
    private String jobTitle;
    private String employeeName;
    private String expenseAcct;
    private String expenseDate;
    private Integer expenseId;
    private String expenseName;
    private BigDecimal expenseRate;
    private Integer isexpense;
    private BigDecimal Dayrate;
    private BigDecimal mTimeIn;
    private BigDecimal mTimeOut;
    private BigDecimal mNDBTimeOut;
    private BigDecimal mNDBTimeIn;
    private BigDecimal mMeal1TimeOut;
    private BigDecimal mMeal1TimeIn;
    private BigDecimal mMeal2TimeOut;
    private BigDecimal mMeal2TimeIn;
    private Integer taxId;
    private Integer isMaskSSN;
    private Integer isfirstlastname;
    private Integer isMilitaryTime;
    private String source;
    private Long timecardExpenseId;
    private String sourceTable;
    private String timecardDayTrackingId;
    private String expenseTrackingId;
    private Integer isValidationFailed;
    private String trackingId;
    private String rentalDays;

    public Integer getId() {
        return id;
    }

    public void setId(Integer id) {
        this.id = id;
    }

    public Integer getEorId() {
        return eorId;
    }

    public void setEorId(Integer eorId) {
        this.eorId = eorId;
    }

    public Long getTimecardHeaderId() {
        return timecardHeaderId;
    }

    public void setTimecardHeaderId(Long timecardHeaderId) {
        this.timecardHeaderId = timecardHeaderId;
    }

    public Long getTimecardDayId() {
        return timecardDayId;
    }

    public void setTimecardDayId(Long timecardDayId) {
        this.timecardDayId = timecardDayId;
    }

    public Integer getTimecardTypeId() {
        return timecardTypeId;
    }

    public void setTimecardTypeId(Integer timecardTypeId) {
        this.timecardTypeId = timecardTypeId;
    }

    public String getTimecardType() {
        return timecardType;
    }

    public void setTimecardType(String timecardType) {
        this.timecardType = timecardType;
    }

    public String getStartOfWeek() {
        return startOfWeek;
    }

    public void setStartOfWeek(String startOfWeek) {
        this.startOfWeek = startOfWeek;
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

    public Integer getEmployeeId() {
        return employeeId;
    }

    public void setEmployeeId(Integer employeeId) {
        this.employeeId = employeeId;
    }

    public Integer getEmployeeTypeId() {
        return employeeTypeId;
    }

    public void setEmployeeTypeId(Integer employeeTypeId) {
        this.employeeTypeId = employeeTypeId;
    }

    public String getEmpType() {
        return empType;
    }

    public void setEmpType(String empType) {
        this.empType = empType;
    }

    public String getFirstName() {
        return firstName;
    }

    public void setFirstName(String firstName) {
        this.firstName = firstName;
    }

    public String getLastName() {
        return lastName;
    }

    public void setLastName(String lastName) {
        this.lastName = lastName;
    }

    public Integer getLoanOutId() {
        return loanOutId;
    }

    public void setLoanOutId(Integer loanOutId) {
        this.loanOutId = loanOutId;
    }

    public String getLoanOutName() {
        return loanOutName;
    }

    public void setLoanOutName(String loanOutName) {
        this.loanOutName = loanOutName;
    }

    public String getMiddleName() {
        return middleName;
    }

    public void setMiddleName(String middleName) {
        this.middleName = middleName;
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

    public Integer getClientId() {
        return clientId;
    }

    public void setClientId(Integer clientId) {
        this.clientId = clientId;
    }

    public String getClientType() {
        return clientType;
    }

    public void setClientType(String clientType) {
        this.clientType = clientType;
    }

    public Integer getProjectId() {
        return projectId;
    }

    public void setProjectId(Integer projectId) {
        this.projectId = projectId;
    }

    public Integer getProjectLocationID() {
        return projectLocationID;
    }

    public void setProjectLocationID(Integer projectLocationID) {
        this.projectLocationID = projectLocationID;
    }

    public Integer getLocationId() {
        return locationId;
    }

    public void setLocationId(Integer locationId) {
        this.locationId = locationId;
    }

    public String getWorkStatus() {
        return workStatus;
    }

    public void setWorkStatus(String workStatus) {
        this.workStatus = workStatus;
    }

    public String getWorkZone() {
        return workZone;
    }

    public void setWorkZone(String workZone) {
        this.workZone = workZone;
    }

    public String getGeocode() {
        return geocode;
    }

    public void setGeocode(String geocode) {
        this.geocode = geocode;
    }

    public String getLocationCode() {
        return locationCode;
    }

    public void setLocationCode(String locationCode) {
        this.locationCode = locationCode;
    }

    public Integer getUnionLocalId() {
        return unionLocalId;
    }

    public void setUnionLocalId(Integer unionLocalId) {
        this.unionLocalId = unionLocalId;
    }

    public String getUnionId() {
        return unionId;
    }

    public void setUnionId(String unionId) {
        this.unionId = unionId;
    }

    public String getContractType() {
        return contractType;
    }

    public void setContractType(String contractType) {
        this.contractType = contractType;
    }

    public String getOccupationCode() {
        return occupationCode;
    }

    public void setOccupationCode(String occupationCode) {
        this.occupationCode = occupationCode;
    }

    public Integer getUpdateUser() {
        return updateUser;
    }

    public void setUpdateUser(Integer updateUser) {
        this.updateUser = updateUser;
    }

    public Integer getIsClientUser() {
        return isClientUser;
    }

    public void setIsClientUser(Integer isClientUser) {
        this.isClientUser = isClientUser;
    }

    public Integer getHireLocationId() {
        return hireLocationId;
    }

    public void setHireLocationId(Integer hireLocationId) {
        this.hireLocationId = hireLocationId;
    }

    public BigDecimal getNegotiationRate() {
        return negotiationRate;
    }

    public void setNegotiationRate(BigDecimal negotiationRate) {
        this.negotiationRate = negotiationRate;
    }

    public BigDecimal getDmnegotiationRate() {
        return dmnegotiationRate;
    }

    public void setDmnegotiationRate(BigDecimal dmnegotiationRate) {
        this.dmnegotiationRate = dmnegotiationRate;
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

    public BigDecimal getDmguaranteeHours() {
        return dmguaranteeHours;
    }

    public void setDmguaranteeHours(BigDecimal dmguaranteeHours) {
        this.dmguaranteeHours = dmguaranteeHours;
    }

    public Integer getGuaranteeDays() {
        return guaranteeDays;
    }

    public void setGuaranteeDays(Integer guaranteeDays) {
        this.guaranteeDays = guaranteeDays;
    }

    public BigDecimal getHourlyPayRate() {
        return hourlyPayRate;
    }

    public void setHourlyPayRate(BigDecimal hourlyPayRate) {
        this.hourlyPayRate = hourlyPayRate;
    }

    public BigDecimal getHourlyOTRate() {
        return hourlyOTRate;
    }

    public void setHourlyOTRate(BigDecimal hourlyOTRate) {
        this.hourlyOTRate = hourlyOTRate;
    }

    public Integer getIsPayPremiumOt() {
        return isPayPremiumOt;
    }

    public void setIsPayPremiumOt(Integer isPayPremiumOt) {
        this.isPayPremiumOt = isPayPremiumOt;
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

    public Integer getIsDeductionCalculated() {
        return isDeductionCalculated;
    }

    public void setIsDeductionCalculated(Integer isDeductionCalculated) {
        this.isDeductionCalculated = isDeductionCalculated;
    }

    public BigDecimal getEstimatedGross() {
        return estimatedGross;
    }

    public void setEstimatedGross(BigDecimal estimatedGross) {
        this.estimatedGross = estimatedGross;
    }

    public Integer getContractId() {
        return contractId;
    }

    public void setContractId(Integer contractId) {
        this.contractId = contractId;
    }

    public String getGridDate() {
        return gridDate;
    }

    public void setGridDate(String gridDate) {
        this.gridDate = gridDate;
    }

    public Integer getGridIndex() {
        return gridIndex;
    }

    public void setGridIndex(Integer gridIndex) {
        this.gridIndex = gridIndex;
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

    public String getTk1value() {
        return tk1value;
    }

    public void setTk1value(String tk1value) {
        this.tk1value = tk1value;
    }

    public String getTk2value() {
        return tk2value;
    }

    public void setTk2value(String tk2value) {
        this.tk2value = tk2value;
    }

    public String getTk3value() {
        return tk3value;
    }

    public void setTk3value(String tk3value) {
        this.tk3value = tk3value;
    }

    public String getTk4value() {
        return tk4value;
    }

    public void setTk4value(String tk4value) {
        this.tk4value = tk4value;
    }

    public String getTk5value() {
        return tk5value;
    }

    public void setTk5value(String tk5value) {
        this.tk5value = tk5value;
    }

    public String getTk6value() {
        return tk6value;
    }

    public void setTk6value(String tk6value) {
        this.tk6value = tk6value;
    }

    public String getTk7value() {
        return tk7value;
    }

    public void setTk7value(String tk7value) {
        this.tk7value = tk7value;
    }

    public String getTk8value() {
        return tk8value;
    }

    public void setTk8value(String tk8value) {
        this.tk8value = tk8value;
    }

    public String getTk9value() {
        return tk9value;
    }

    public void setTk9value(String tk9value) {
        this.tk9value = tk9value;
    }

    public String getTk10value() {
        return tk10value;
    }

    public void setTk10value(String tk10value) {
        this.tk10value = tk10value;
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

    public BigDecimal getTravelHours() {
        return travelHours;
    }

    public void setTravelHours(BigDecimal travelHours) {
        this.travelHours = travelHours;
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

    public BigDecimal getNDBTimeOut() {
        return NDBTimeOut;
    }

    public void setNDBTimeOut(BigDecimal NDBTimeOut) {
        this.NDBTimeOut = NDBTimeOut;
    }

    public BigDecimal getNDBTimeIn() {
        return NDBTimeIn;
    }

    public void setNDBTimeIn(BigDecimal NDBTimeIn) {
        this.NDBTimeIn = NDBTimeIn;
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

    public Integer getIsWalkingMeal1() {
        return isWalkingMeal1;
    }

    public void setIsWalkingMeal1(Integer isWalkingMeal1) {
        this.isWalkingMeal1 = isWalkingMeal1;
    }

    public Integer getMinimumCallHours() {
        return minimumCallHours;
    }

    public void setMinimumCallHours(Integer minimumCallHours) {
        this.minimumCallHours = minimumCallHours;
    }

    public BigDecimal getTotalGross() {
        return totalGross;
    }

    public void setTotalGross(BigDecimal totalGross) {
        this.totalGross = totalGross;
    }

    public Integer getIsdeleted() {
        return isdeleted;
    }

    public void setIsdeleted(Integer isdeleted) {
        this.isdeleted = isdeleted;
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

    public Integer getUpdatedBy() {
        return updatedBy;
    }

    public void setUpdatedBy(Integer updatedBy) {
        this.updatedBy = updatedBy;
    }

    public String getTimecardTrackingId() {
        return timecardTrackingId;
    }

    public void setTimecardTrackingId(String timecardTrackingId) {
        this.timecardTrackingId = timecardTrackingId;
    }

    public String getZipCode() {
        return zipCode;
    }

    public void setZipCode(String zipCode) {
        this.zipCode = zipCode;
    }

    public Integer getTcDocumentPageNumbers() {
        return tcDocumentPageNumbers;
    }

    public void setTcDocumentPageNumbers(Integer tcDocumentPageNumbers) {
        this.tcDocumentPageNumbers = tcDocumentPageNumbers;
    }

    public String getDefaultMsgs() {
        return defaultMsgs;
    }

    public void setDefaultMsgs(String defaultMsgs) {
        this.defaultMsgs = defaultMsgs;
    }

    public Integer getIsErrored() {
        return isErrored;
    }

    public void setIsErrored(Integer isErrored) {
        this.isErrored = isErrored;
    }

    public Integer getProjectEmployeeId() {
        return projectEmployeeId;
    }

    public void setProjectEmployeeId(Integer projectEmployeeId) {
        this.projectEmployeeId = projectEmployeeId;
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

    public String getJobTitle() {
        return jobTitle;
    }

    public void setJobTitle(String jobTitle) {
        this.jobTitle = jobTitle;
    }

    public String getEmployeeName() {
        return employeeName;
    }

    public void setEmployeeName(String employeeName) {
        this.employeeName = employeeName;
    }

    public String getExpenseAcct() {
        return expenseAcct;
    }

    public void setExpenseAcct(String expenseAcct) {
        this.expenseAcct = expenseAcct;
    }

    public String getExpenseDate() {
        return expenseDate;
    }

    public void setExpenseDate(String expenseDate) {
        this.expenseDate = expenseDate;
    }

    public Integer getExpenseId() {
        return expenseId;
    }

    public void setExpenseId(Integer expenseId) {
        this.expenseId = expenseId;
    }

    public String getExpenseName() {
        return expenseName;
    }

    public void setExpenseName(String expenseName) {
        this.expenseName = expenseName;
    }

    public BigDecimal getExpenseRate() {
        return expenseRate;
    }

    public void setExpenseRate(BigDecimal expenseRate) {
        this.expenseRate = expenseRate;
    }

    public Integer getIsexpense() {
        return isexpense;
    }

    public void setIsexpense(Integer isexpense) {
        this.isexpense = isexpense;
    }

    public BigDecimal getDayrate() {
        return Dayrate;
    }

    public void setDayrate(BigDecimal dayrate) {
        Dayrate = dayrate;
    }

    public BigDecimal getmTimeIn() {
        return mTimeIn;
    }

    public void setmTimeIn(BigDecimal mTimeIn) {
        this.mTimeIn = mTimeIn;
    }

    public BigDecimal getmTimeOut() {
        return mTimeOut;
    }

    public void setmTimeOut(BigDecimal mTimeOut) {
        this.mTimeOut = mTimeOut;
    }

    public BigDecimal getmNDBTimeOut() {
        return mNDBTimeOut;
    }

    public void setmNDBTimeOut(BigDecimal mNDBTimeOut) {
        this.mNDBTimeOut = mNDBTimeOut;
    }

    public BigDecimal getmNDBTimeIn() {
        return mNDBTimeIn;
    }

    public void setmNDBTimeIn(BigDecimal mNDBTimeIn) {
        this.mNDBTimeIn = mNDBTimeIn;
    }

    public BigDecimal getmMeal1TimeOut() {
        return mMeal1TimeOut;
    }

    public void setmMeal1TimeOut(BigDecimal mMeal1TimeOut) {
        this.mMeal1TimeOut = mMeal1TimeOut;
    }

    public BigDecimal getmMeal1TimeIn() {
        return mMeal1TimeIn;
    }

    public void setmMeal1TimeIn(BigDecimal mMeal1TimeIn) {
        this.mMeal1TimeIn = mMeal1TimeIn;
    }

    public BigDecimal getmMeal2TimeOut() {
        return mMeal2TimeOut;
    }

    public void setmMeal2TimeOut(BigDecimal mMeal2TimeOut) {
        this.mMeal2TimeOut = mMeal2TimeOut;
    }

    public BigDecimal getmMeal2TimeIn() {
        return mMeal2TimeIn;
    }

    public void setmMeal2TimeIn(BigDecimal mMeal2TimeIn) {
        this.mMeal2TimeIn = mMeal2TimeIn;
    }

    public Integer getTaxId() {
        return taxId;
    }

    public void setTaxId(Integer taxId) {
        this.taxId = taxId;
    }

    public Integer getIsMaskSSN() {
        return isMaskSSN;
    }

    public void setIsMaskSSN(Integer isMaskSSN) {
        this.isMaskSSN = isMaskSSN;
    }

    public Integer getIsfirstlastname() {
        return isfirstlastname;
    }

    public void setIsfirstlastname(Integer isfirstlastname) {
        this.isfirstlastname = isfirstlastname;
    }

    public Integer getIsMilitaryTime() {
        return isMilitaryTime;
    }

    public void setIsMilitaryTime(Integer isMilitaryTime) {
        this.isMilitaryTime = isMilitaryTime;
    }

    public String getSource() {
        return source;
    }

    public void setSource(String source) {
        this.source = source;
    }

    public Long getTimecardExpenseId() {
        return timecardExpenseId;
    }

    public void setTimecardExpenseId(Long timecardExpenseId) {
        this.timecardExpenseId = timecardExpenseId;
    }

    public String getSourceTable() {
        return sourceTable;
    }

    public void setSourceTable(String sourceTable) {
        this.sourceTable = sourceTable;
    }

    public String getTimecardDayTrackingId() {
        return timecardDayTrackingId;
    }

    public void setTimecardDayTrackingId(String timecardDayTrackingId) {
        this.timecardDayTrackingId = timecardDayTrackingId;
    }

    public String getExpenseTrackingId() {
        return expenseTrackingId;
    }

    public void setExpenseTrackingId(String expenseTrackingId) {
        this.expenseTrackingId = expenseTrackingId;
    }

    public Integer getIsValidationFailed() {
        return isValidationFailed;
    }

    public void setIsValidationFailed(Integer isValidationFailed) {
        this.isValidationFailed = isValidationFailed;
    }

    public String getTrackingId() {
        return trackingId;
    }

    public void setTrackingId(String trackingId) {
        this.trackingId = trackingId;
    }

    public String getRentalDays() {
        return rentalDays;
    }

    public void setRentalDays(String rentalDays) {
        this.rentalDays = rentalDays;
    }
}
