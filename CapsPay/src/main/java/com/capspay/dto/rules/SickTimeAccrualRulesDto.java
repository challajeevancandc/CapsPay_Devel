package com.capspay.dto.rules;

import java.io.Serializable;
import java.util.Date;

public class SickTimeAccrualRulesDto implements Serializable {

	private static final long serialVersionUID = 8558230733492566159L;

	private Long sickTimeAccrualRuleId;
	private String ruleName;
	private String state;
	private String city;
	private Date effectiveDate;
	private Integer employeeMinimumWorkHours;
	private Integer employeeMinimumWorkDays;
	private Integer employeeMinimumWeeklyWorkHours;
	private Integer minimumEmployeeCount;
	private Integer maximumEmployeeCount;
	private Integer accrualMinimumHours;
	private Integer accrualRate;
	private Integer maximumAccrualPerYear;
	private Integer isBalanceCarryOver;
	private Integer isPayout;
	private Integer isCarryOnRehire;
	private Integer rehiredMonths;
	private Integer waitPeriodDays;
	private Integer ruleOrder;
	private Integer isActive;
	private Integer deleted = 0;
	private Long updateUser;

	public Long getSickTimeAccrualRuleId() {
		return sickTimeAccrualRuleId;
	}

	public void setSickTimeAccrualRuleId(Long sickTimeAccrualRuleId) {
		this.sickTimeAccrualRuleId = sickTimeAccrualRuleId;
	}

	public String getRuleName() {
		return ruleName;
	}

	public void setRuleName(String ruleName) {
		this.ruleName = ruleName;
	}

	public String getState() {
		return state;
	}

	public void setState(String state) {
		this.state = state;
	}

	public String getCity() {
		return city;
	}

	public void setCity(String city) {
		this.city = city;
	}

	public Date getEffectiveDate() {
		return effectiveDate;
	}

	public void setEffectiveDate(Date effectiveDate) {
		this.effectiveDate = effectiveDate;
	}

	public Integer getEmployeeMinimumWorkHours() {
		return employeeMinimumWorkHours;
	}

	public void setEmployeeMinimumWorkHours(Integer employeeMinimumWorkHours) {
		this.employeeMinimumWorkHours = employeeMinimumWorkHours;
	}

	public Integer getEmployeeMinimumWorkDays() {
		return employeeMinimumWorkDays;
	}

	public void setEmployeeMinimumWorkDays(Integer employeeMinimumWorkDays) {
		this.employeeMinimumWorkDays = employeeMinimumWorkDays;
	}

	public Integer getEmployeeMinimumWeeklyWorkHours() {
		return employeeMinimumWeeklyWorkHours;
	}

	public void setEmployeeMinimumWeeklyWorkHours(
			Integer employeeMinimumWeeklyWorkHours) {
		this.employeeMinimumWeeklyWorkHours = employeeMinimumWeeklyWorkHours;
	}

	public Integer getMinimumEmployeeCount() {
		return minimumEmployeeCount;
	}

	public void setMinimumEmployeeCount(Integer minimumEmployeeCount) {
		this.minimumEmployeeCount = minimumEmployeeCount;
	}

	public Integer getMaximumEmployeeCount() {
		return maximumEmployeeCount;
	}

	public void setMaximumEmployeeCount(Integer maximumEmployeeCount) {
		this.maximumEmployeeCount = maximumEmployeeCount;
	}

	public Integer getAccrualMinimumHours() {
		return accrualMinimumHours;
	}

	public void setAccrualMinimumHours(Integer accrualMinimumHours) {
		this.accrualMinimumHours = accrualMinimumHours;
	}

	public Integer getAccrualRate() {
		return accrualRate;
	}

	public void setAccrualRate(Integer accrualRate) {
		this.accrualRate = accrualRate;
	}

	public Integer getMaximumAccrualPerYear() {
		return maximumAccrualPerYear;
	}

	public void setMaximumAccrualPerYear(Integer maximumAccrualPerYear) {
		this.maximumAccrualPerYear = maximumAccrualPerYear;
	}

	public Integer getIsBalanceCarryOver() {
		return isBalanceCarryOver;
	}

	public void setIsBalanceCarryOver(Integer isBalanceCarryOver) {
		this.isBalanceCarryOver = isBalanceCarryOver;
	}

	public Integer getIsPayout() {
		return isPayout;
	}

	public void setIsPayout(Integer isPayout) {
		this.isPayout = isPayout;
	}

	public Integer getIsCarryOnRehire() {
		return isCarryOnRehire;
	}

	public void setIsCarryOnRehire(Integer isCarryOnRehire) {
		this.isCarryOnRehire = isCarryOnRehire;
	}

	public Integer getRehiredMonths() {
		return rehiredMonths;
	}

	public void setRehiredMonths(Integer rehiredMonths) {
		this.rehiredMonths = rehiredMonths;
	}

	public Integer getWaitPeriodDays() {
		return waitPeriodDays;
	}

	public void setWaitPeriodDays(Integer waitPeriodDays) {
		this.waitPeriodDays = waitPeriodDays;
	}

	public Integer getRuleOrder() {
		return ruleOrder;
	}

	public void setRuleOrder(Integer ruleOrder) {
		this.ruleOrder = ruleOrder;
	}

	public Integer getIsActive() {
		return isActive;
	}

	public void setIsActive(Integer isActive) {
		this.isActive = isActive;
	}

	public Integer getDeleted() {
		return deleted;
	}

	public void setDeleted(Integer deleted) {
		this.deleted = deleted;
	}

	public Long getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Long updateUser) {
		this.updateUser = updateUser;
	}

}
