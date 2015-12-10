package com.capspay.model.projects;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.Date;

public class ProjectEmployee implements Serializable {

	private static final long serialVersionUID = -5991817574137421511L;

	private Long projectEmployeeId;
	private Long projectId;
	private Long employeeId;
	private Long contractId;
	private Long contractUnionId;
	private Long contractUnionScheduleId;
	private Long hireLocationId;
	private String workersCompensationType;
	private Integer isOnProducerWeek;
	private Integer isOvertimeExempt;
	private Integer isRestrictTo8PerDay;
	private Integer isAllowPayBelowScale;
	private BigDecimal accrualPaidUnworkedHol;
	private String amDepartment;
	private String cardNumber;
	private Integer isActive;
	private Integer isPayExpenseSepCheck;
	private Integer deleted;
	private Integer updateCount;
	private Date updateDatetime;
	private Long updateUser;

	public Long getProjectEmployeeId() {
		return projectEmployeeId;
	}

	public void setProjectEmployeeId(Long projectEmployeeId) {
		this.projectEmployeeId = projectEmployeeId;
	}

	public Long getProjectId() {
		return projectId;
	}

	public void setProjectId(Long projectId) {
		this.projectId = projectId;
	}

	public Long getEmployeeId() {
		return employeeId;
	}

	public void setEmployeeId(Long employeeId) {
		this.employeeId = employeeId;
	}

	public Long getContractId() {
		return contractId;
	}

	public void setContractId(Long contractId) {
		this.contractId = contractId;
	}

	public Long getContractUnionId() {
		return contractUnionId;
	}

	public void setContractUnionId(Long contractUnionId) {
		this.contractUnionId = contractUnionId;
	}

	public Long getContractUnionScheduleId() {
		return contractUnionScheduleId;
	}

	public void setContractUnionScheduleId(Long contractUnionScheduleId) {
		this.contractUnionScheduleId = contractUnionScheduleId;
	}

	public Long getHireLocationId() {
		return hireLocationId;
	}

	public void setHireLocationId(Long hireLocationId) {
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

	public Long getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Long updateUser) {
		this.updateUser = updateUser;
	}

}
