package com.capspay.model.projects;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.Date;

public class ProjectEmployee implements Serializable {

	private static final long serialVersionUID = -5991817574137421511L;

	private Integer projectEmployeeId;
	private Integer projectId;
	private Integer employeeId;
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
	private String cardNumber;
	private Integer isActive;
	private Integer isPayExpenseSepCheck;
	private Integer deleted;
	private Integer updateCount;
	private Date updateDatetime;
	private Integer updateUser;

	public Integer getProjectEmployeeId() {
		return projectEmployeeId;
	}

	public void setProjectEmployeeId(Integer projectEmployeeId) {
		this.projectEmployeeId = projectEmployeeId;
	}

	public Integer getProjectId() {
		return projectId;
	}

	public void setProjectId(Integer projectId) {
		this.projectId = projectId;
	}

	public Integer getEmployeeId() {
		return employeeId;
	}

	public void setEmployeeId(Integer employeeId) {
		this.employeeId = employeeId;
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

}
