package com.capspay.model.rules;

import java.io.Serializable;
import java.util.Date;

import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.NamedQueries;
import javax.persistence.NamedQuery;
import javax.persistence.Table;
/**
 * model for rules - SickTimeAccrualRules
 * 
 * @author svangara
 * 
 */
@NamedQueries({
	@NamedQuery(name="SickTimeAccrualRules.getSickTimeAccrualRulesList" , 
	                      query="SELECT s FROM SickTimeAccrualRules s WHERE s.deleted = 0 ORDER BY s.ruleName ")
})

@Entity
@Table(name = "sick_time_accrual_rule")
public class SickTimeAccrualRules implements Serializable {

	private static final long serialVersionUID = -1550816591305916944L;
	
	public static final String GET_SICK_TIME_ACCRUAL_RULES_LIST = "SickTimeAccrualRules.getSickTimeAccrualRulesList";

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "rule_id")
	private Long sickTimeAccrualRuleId;
	
	@Column(name = "rule_name")
	private String ruleName;
	
	@Column(name = "state")
	private String state;
	
	@Column(name = "city")
	private String city;
	
	@Column(name = "effective_date")
	private Date effectiveDate;
	
	@Column(name = "employee_min_work_hours")
	private Integer employeeMinimumWorkHours;
	
	@Column(name = "employee_min_work_days")
	private Integer employeeMinimumWorkDays;
	
	@Column(name = "employee_min_weekly_work_hours")
	private Integer employeeMinimumWeeklyWorkHours;
	
	@Column(name = "min_employees_count")
	private Integer minimumEmployeeCount;
	
	@Column(name = "max_employee_count")
	private Integer maximumEmployeeCount;
	
	@Column(name = "accrual_min_hours")
	private Integer accrualMinimumHours;
	
	@Column(name = "accrual_rate")
	private Integer accrualRate;
	
	@Column(name = "max_accrual_per_year")
	private Integer maximumAccrualPerYear;
	
	@Column(name = "is_balance_carry_over")
	private Integer isBalanceCarryOver;
	
	@Column(name = "is_payout")
	private Integer isPayout;
	
	@Column(name = "is_carry_on_rehire")
	private Integer isCarryOnRehire;
	
	@Column(name = "rehired_months")
	private Integer rehiredMonths;
	
	@Column(name = "wait_period_days")
	private Integer waitPeriodDays;
	
	@Column(name = "rule_order")
	private Integer ruleOrder;
	
	@Column(name = "is_active")
	private Integer isActive;
	
	@Column(name = "deleted")
	private Integer deleted = 0;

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
	
}
