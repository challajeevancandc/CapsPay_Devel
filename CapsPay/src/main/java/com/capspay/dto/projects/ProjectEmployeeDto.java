package com.capspay.dto.projects;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.Date;
import java.util.List;

public class ProjectEmployeeDto implements Serializable {

	private static final long serialVersionUID = 959953080015790592L;

	private Integer projectEmployeeId;
	private Integer clientId;
	private Integer projectId;
	private Integer clientEmployeeId;
	private Integer contractId;
	private Integer contractUnionId;
	private Integer contractUnionScheduleId;
	private Integer hireLocationId;
	private String workersCompensationType;
	private Integer isOnProducerWeek;
	private Integer isOvertimeExempt;
	private Integer isRestrictTo8PerDay;
	private Integer isAllowPayBelowScale;
	private BigDecimal accrualPaidUnworkedHol;
	private Integer departmentId;
	private String amDepartment;
	private String cardNumber;
	private Integer isActive;
	private Integer isPayExpenseSepCheck;
	private Integer deleted;
	private Integer updateCount = 0;
	private Date updateDatetime;
	private Integer updateUser;
	private String userId;

	private Integer occupationId;
	private Integer contractUnionScheduleOccupationId;
	private String effectiveDate;
	private BigDecimal payRate;
	private BigDecimal distantPayRate;
	private String rateUnits;
	private BigDecimal hourlyPayRate;
	private BigDecimal distantHourlyPayRate;
	private Integer isPayPremiumOT;
	private BigDecimal payPremiumOTBasedOn;
	private BigDecimal distantPayPremiumOTBasedOn;
	private BigDecimal hourlyOTRate;
	private BigDecimal distantHourlyOTRate;
	private BigDecimal minimumCallHours;
	private BigDecimal guaranteeHours;
	private BigDecimal distantGuaranteeHours;
	private Integer guaranteeDays;
	private Integer distantGuaranteeDays;
	private BigDecimal productionFee;
	private BigDecimal distantProductionFee;
	private BigDecimal productionFeeCap;
	private BigDecimal distantProductionFeeCap;
	private String productionFeeUnits;
	private String tk1Default;
	private String tk2Default;
	private String tk3Default;
	private String tk4Default;
	private String tk5Default;
	private String tk6Default;
	private String tk7Default;
	private String tk8Default;
	private String tk9Default;
	private String tk10Default;
	private String distantTk1Default;
	private String distantTk2Default;
	private String distantTk3Default;
	private String distantTk4Default;
	private String distantTk5Default;
	private String distantTk6Default;
	private String distantTk7Default;
	private String distantTk8Default;
	private String distantTk9Default;
	private String distantTk10Default;

	private String lastName;
	private String firstName;
	private String ssn;
	private String unionId;
	private String scheduleCode;
	private String contractName;
	private String occupationCode;

	private String message;
	private Integer occupationInUse;
	private Integer totalCount;
	private Long batchId;
	private Integer eorEmployeeId;
	private Integer employeeTypeId;
	private Long timecardHeaderId;
	private Integer timecardTypeId;
	private BigDecimal totalGross;
	private Integer isTimecardFound = 0;
	private BigDecimal totalExpenses = BigDecimal.ZERO;
	private Integer isSickTimeAccrual = 0;
	private Integer isContractActive = 0;
	private Integer isApplyProducersWeek;
	private int eorId;
	private List<ProjectEmployeeOccupationDto> projectEmployeeOccupationDtoList;
	private String notes;
	private Integer isPayToAgent;
	private Integer agentId;
	private String agentNum;
	private String employeeType;
	private String corporationName;
	private String source;
	private Boolean isDataMigration = false;
	

	public Integer getProjectEmployeeId() {
		return projectEmployeeId;
	}

	public void setProjectEmployeeId(Integer projectEmployeeId) {
		this.projectEmployeeId = projectEmployeeId;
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

	public Integer getClientEmployeeId() {
		return clientEmployeeId;
	}

	public void setClientEmployeeId(Integer clientEmployeeId) {
		this.clientEmployeeId = clientEmployeeId;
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

	public Integer getHireLocationId() {
		return hireLocationId;
	}

	public void setHireLocationId(Integer hireLocationId) {
		this.hireLocationId = hireLocationId;
	}

	public String getWorkersCompensationType() {
		return workersCompensationType;
	}

	public void setWorkersCompensationType(String workersCompensationType) {
		this.workersCompensationType = workersCompensationType;
	}

	public Integer getIsOnProducerWeek() {
		return isOnProducerWeek;
	}

	public void setIsOnProducerWeek(Integer isOnProducerWeek) {
		this.isOnProducerWeek = isOnProducerWeek;
	}

	public Integer getIsOvertimeExempt() {
		return isOvertimeExempt;
	}

	public void setIsOvertimeExempt(Integer isOvertimeExempt) {
		this.isOvertimeExempt = isOvertimeExempt;
	}

	public Integer getIsRestrictTo8PerDay() {
		return isRestrictTo8PerDay;
	}

	public void setIsRestrictTo8PerDay(Integer isRestrictTo8PerDay) {
		this.isRestrictTo8PerDay = isRestrictTo8PerDay;
	}

	public Integer getIsAllowPayBelowScale() {
		return isAllowPayBelowScale;
	}

	public void setIsAllowPayBelowScale(Integer isAllowPayBelowScale) {
		this.isAllowPayBelowScale = isAllowPayBelowScale;
	}

	public BigDecimal getAccrualPaidUnworkedHol() {
		return accrualPaidUnworkedHol;
	}

	public void setAccrualPaidUnworkedHol(BigDecimal accrualPaidUnworkedHol) {
		this.accrualPaidUnworkedHol = accrualPaidUnworkedHol;
	}

	public Integer getDepartmentId() {
	    return departmentId;
	}

	public void setDepartmentId(Integer departmentId) {
	    this.departmentId = departmentId;
	}

	public String getAmDepartment() {
		return amDepartment;
	}

	public void setAmDepartment(String amDepartment) {
		this.amDepartment = amDepartment;
	}

	public String getCardNumber() {
		return cardNumber;
	}

	public void setCardNumber(String cardNumber) {
		this.cardNumber = cardNumber;
	}

	public Integer getIsActive() {
		return isActive;
	}

	public void setIsActive(Integer isActive) {
		this.isActive = isActive;
	}

	public Integer getIsPayExpenseSepCheck() {
		return isPayExpenseSepCheck;
	}

	public void setIsPayExpenseSepCheck(Integer isPayExpenseSepCheck) {
		this.isPayExpenseSepCheck = isPayExpenseSepCheck;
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

	public String getUserId() {
		return userId;
	}

	public void setUserId(String userId) {
		this.userId = userId;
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

	public String getEffectiveDate() {
		return effectiveDate;
	}

	public void setEffectiveDate(String effectiveDate) {
		this.effectiveDate = effectiveDate;
	}

	public BigDecimal getPayRate() {
		return payRate;
	}

	public void setPayRate(BigDecimal payRate) {
		this.payRate = payRate;
	}

	public BigDecimal getDistantPayRate() {
		return distantPayRate;
	}

	public void setDistantPayRate(BigDecimal distantPayRate) {
		this.distantPayRate = distantPayRate;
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

	public BigDecimal getDistantHourlyPayRate() {
		return distantHourlyPayRate;
	}

	public void setDistantHourlyPayRate(BigDecimal distantHourlyPayRate) {
		this.distantHourlyPayRate = distantHourlyPayRate;
	}

	public Integer getIsPayPremiumOT() {
		return isPayPremiumOT;
	}

	public void setIsPayPremiumOT(Integer isPayPremiumOT) {
		this.isPayPremiumOT = isPayPremiumOT;
	}

	public BigDecimal getPayPremiumOTBasedOn() {
		return payPremiumOTBasedOn;
	}

	public void setPayPremiumOTBasedOn(BigDecimal payPremiumOTBasedOn) {
		this.payPremiumOTBasedOn = payPremiumOTBasedOn;
	}

	public BigDecimal getDistantPayPremiumOTBasedOn() {
		return distantPayPremiumOTBasedOn;
	}

	public void setDistantPayPremiumOTBasedOn(BigDecimal distantPayPremiumOTBasedOn) {
		this.distantPayPremiumOTBasedOn = distantPayPremiumOTBasedOn;
	}

	public BigDecimal getHourlyOTRate() {
		return hourlyOTRate;
	}

	public void setHourlyOTRate(BigDecimal hourlyOTRate) {
		this.hourlyOTRate = hourlyOTRate;
	}

	public BigDecimal getDistantHourlyOTRate() {
		return distantHourlyOTRate;
	}

	public void setDistantHourlyOTRate(BigDecimal distantHourlyOTRate) {
		this.distantHourlyOTRate = distantHourlyOTRate;
	}

	public BigDecimal getMinimumCallHours() {
		return minimumCallHours;
	}

	public void setMinimumCallHours(BigDecimal minimumCallHours) {
		this.minimumCallHours = minimumCallHours;
	}

	public BigDecimal getGuaranteeHours() {
		return guaranteeHours;
	}

	public void setGuaranteeHours(BigDecimal guaranteeHours) {
		this.guaranteeHours = guaranteeHours;
	}

	public BigDecimal getDistantGuaranteeHours() {
		return distantGuaranteeHours;
	}

	public void setDistantGuaranteeHours(BigDecimal distantGuaranteeHours) {
		this.distantGuaranteeHours = distantGuaranteeHours;
	}

	public Integer getGuaranteeDays() {
		return guaranteeDays;
	}

	public void setGuaranteeDays(Integer guaranteeDays) {
		this.guaranteeDays = guaranteeDays;
	}

	public Integer getDistantGuaranteeDays() {
		return distantGuaranteeDays;
	}

	public void setDistantGuaranteeDays(Integer distantGuaranteeDays) {
		this.distantGuaranteeDays = distantGuaranteeDays;
	}

	public BigDecimal getProductionFee() {
		return productionFee;
	}

	public void setProductionFee(BigDecimal productionFee) {
		this.productionFee = productionFee;
	}

	public BigDecimal getDistantProductionFee() {
		return distantProductionFee;
	}

	public void setDistantProductionFee(BigDecimal distantProductionFee) {
		this.distantProductionFee = distantProductionFee;
	}

	public BigDecimal getProductionFeeCap() {
		return productionFeeCap;
	}

	public void setProductionFeeCap(BigDecimal productionFeeCap) {
		this.productionFeeCap = productionFeeCap;
	}

	public BigDecimal getDistantProductionFeeCap() {
		return distantProductionFeeCap;
	}

	public void setDistantProductionFeeCap(BigDecimal distantProductionFeeCap) {
		this.distantProductionFeeCap = distantProductionFeeCap;
	}

	public String getProductionFeeUnits() {
		return productionFeeUnits;
	}

	public void setProductionFeeUnits(String productionFeeUnits) {
		this.productionFeeUnits = productionFeeUnits;
	}

	public String getTk1Default() {
		return tk1Default;
	}

	public void setTk1Default(String tk1Default) {
		this.tk1Default = tk1Default;
	}

	public String getTk2Default() {
		return tk2Default;
	}

	public void setTk2Default(String tk2Default) {
		this.tk2Default = tk2Default;
	}

	public String getTk3Default() {
		return tk3Default;
	}

	public void setTk3Default(String tk3Default) {
		this.tk3Default = tk3Default;
	}

	public String getTk4Default() {
		return tk4Default;
	}

	public void setTk4Default(String tk4Default) {
		this.tk4Default = tk4Default;
	}

	public String getTk5Default() {
		return tk5Default;
	}

	public void setTk5Default(String tk5Default) {
		this.tk5Default = tk5Default;
	}

	public String getTk6Default() {
		return tk6Default;
	}

	public void setTk6Default(String tk6Default) {
		this.tk6Default = tk6Default;
	}

	public String getTk7Default() {
		return tk7Default;
	}

	public void setTk7Default(String tk7Default) {
		this.tk7Default = tk7Default;
	}

	public String getTk8Default() {
		return tk8Default;
	}

	public void setTk8Default(String tk8Default) {
		this.tk8Default = tk8Default;
	}

	public String getTk9Default() {
		return tk9Default;
	}

	public void setTk9Default(String tk9Default) {
		this.tk9Default = tk9Default;
	}

	public String getTk10Default() {
		return tk10Default;
	}

	public void setTk10Default(String tk10Default) {
		this.tk10Default = tk10Default;
	}

	public String getDistantTk1Default() {
		return distantTk1Default;
	}

	public void setDistantTk1Default(String distantTk1Default) {
		this.distantTk1Default = distantTk1Default;
	}

	public String getDistantTk2Default() {
		return distantTk2Default;
	}

	public void setDistantTk2Default(String distantTk2Default) {
		this.distantTk2Default = distantTk2Default;
	}

	public String getDistantTk3Default() {
		return distantTk3Default;
	}

	public void setDistantTk3Default(String distantTk3Default) {
		this.distantTk3Default = distantTk3Default;
	}

	public String getDistantTk4Default() {
		return distantTk4Default;
	}

	public void setDistantTk4Default(String distantTk4Default) {
		this.distantTk4Default = distantTk4Default;
	}

	public String getDistantTk5Default() {
		return distantTk5Default;
	}

	public void setDistantTk5Default(String distantTk5Default) {
		this.distantTk5Default = distantTk5Default;
	}

	public String getDistantTk6Default() {
		return distantTk6Default;
	}

	public void setDistantTk6Default(String distantTk6Default) {
		this.distantTk6Default = distantTk6Default;
	}

	public String getDistantTk7Default() {
		return distantTk7Default;
	}

	public void setDistantTk7Default(String distantTk7Default) {
		this.distantTk7Default = distantTk7Default;
	}

	public String getDistantTk8Default() {
		return distantTk8Default;
	}

	public void setDistantTk8Default(String distantTk8Default) {
		this.distantTk8Default = distantTk8Default;
	}

	public String getDistantTk9Default() {
		return distantTk9Default;
	}

	public void setDistantTk9Default(String distantTk9Default) {
		this.distantTk9Default = distantTk9Default;
	}

	public String getDistantTk10Default() {
		return distantTk10Default;
	}

	public void setDistantTk10Default(String distantTk10Default) {
		this.distantTk10Default = distantTk10Default;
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

	public String getUnionId() {
		return unionId;
	}

	public void setUnionId(String unionId) {
		this.unionId = unionId;
	}

	public String getScheduleCode() {
		return scheduleCode;
	}

	public void setScheduleCode(String scheduleCode) {
		this.scheduleCode = scheduleCode;
	}

	public String getContractName() {
		return contractName;
	}

	public void setContractName(String contractName) {
		this.contractName = contractName;
	}

	public String getOccupationCode() {
		return occupationCode;
	}

	public void setOccupationCode(String occupationCode) {
		this.occupationCode = occupationCode;
	}

	public String getMessage() {
		return message;
	}

	public void setMessage(String message) {
		this.message = message;
	}

	public Integer getOccupationInUse() {
		return occupationInUse;
	}

	public void setOccupationInUse(Integer occupationInUse) {
		this.occupationInUse = occupationInUse;
	}

	public Integer getTotalCount() {
		return totalCount;
	}

	public void setTotalCount(Integer totalCount) {
		this.totalCount = totalCount;
	}

	public Long getBatchId() {
		return batchId;
	}

	public void setBatchId(Long batchId) {
		this.batchId = batchId;
	}

	public Integer getEorEmployeeId() {
		return eorEmployeeId;
	}

	public void setEorEmployeeId(Integer eorEmployeeId) {
		this.eorEmployeeId = eorEmployeeId;
	}

	public Integer getEmployeeTypeId() {
		return employeeTypeId;
	}

	public void setEmployeeTypeId(Integer employeeTypeId) {
		this.employeeTypeId = employeeTypeId;
	}

	public Long getTimecardHeaderId() {
		return timecardHeaderId;
	}

	public void setTimecardHeaderId(Long timecardHeaderId) {
		this.timecardHeaderId = timecardHeaderId;
	}

	public Integer getTimecardTypeId() {
		return timecardTypeId;
	}

	public void setTimecardTypeId(Integer timecardTypeId) {
		this.timecardTypeId = timecardTypeId;
	}

	public BigDecimal getTotalGross() {
		return totalGross;
	}

	public void setTotalGross(BigDecimal totalGross) {
		this.totalGross = totalGross;
	}

	public Integer getIsTimecardFound() {
		return isTimecardFound;
	}

	public void setIsTimecardFound(Integer isTimecardFound) {
		this.isTimecardFound = isTimecardFound;
	}

	public BigDecimal getTotalExpenses() {
		return totalExpenses;
	}

	public void setTotalExpenses(BigDecimal totalExpenses) {
		this.totalExpenses = totalExpenses;
	}

	public List<ProjectEmployeeOccupationDto> getProjectEmployeeOccupationDtoList() {
		return projectEmployeeOccupationDtoList;
	}

	public void setProjectEmployeeOccupationDtoList(List<ProjectEmployeeOccupationDto> projectEmployeeOccupationDtoList) {
		this.projectEmployeeOccupationDtoList = projectEmployeeOccupationDtoList;
	}

	public int getEorId() {
		return eorId;
	}

	public void setEorId(int eorId) {
		this.eorId = eorId;
	}

	public Integer getIsSickTimeAccrual() {
		return isSickTimeAccrual;
	}

	public void setIsSickTimeAccrual(Integer isSickTimeAccrual) {
		this.isSickTimeAccrual = isSickTimeAccrual;
	}

	public Integer getIsContractActive() {
		return isContractActive;
	}

	public void setIsContractActive(Integer isContractActive) {
		this.isContractActive = isContractActive;
	}

	public Integer getIsApplyProducersWeek() {
		return isApplyProducersWeek;
	}

	public void setIsApplyProducersWeek(Integer isApplyProducersWeek) {
		this.isApplyProducersWeek = isApplyProducersWeek;
	}

	public String getNotes() {
		return notes;
	}

	public void setNotes(String notes) {
		this.notes = notes;
	}

	public Integer getIsPayToAgent() {
		return isPayToAgent;
	}

	public void setIsPayToAgent(Integer isPayToAgent) {
		this.isPayToAgent = isPayToAgent;
	}

	public Integer getAgentId() {
		return agentId;
	}

	public void setAgentId(Integer agentId) {
		this.agentId = agentId;
	}

	public String getAgentNum() {
		return agentNum;
	}

	public void setAgentNum(String agentNum) {
		this.agentNum = agentNum;
	}

	public String getEmployeeType() {
		return employeeType;
	}

	public void setEmployeeType(String employeeType) {
		this.employeeType = employeeType;
	}

	public String getCorporationName() {
		return corporationName;
	}

	public void setCorporationName(String corporationName) {
		this.corporationName = corporationName;
	}

	public String getSource() {
		return source;
	}

	public void setSource(String source) {
		this.source = source;
	}

	public Boolean getIsDataMigration() {
		return isDataMigration;
	}

	public void setIsDataMigration(Boolean isDataMigration) {
		this.isDataMigration = isDataMigration;
	}
}
