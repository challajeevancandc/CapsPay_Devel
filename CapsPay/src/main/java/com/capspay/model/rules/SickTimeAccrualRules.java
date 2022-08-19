package com.capspay.model.rules;

import java.io.Serializable;
import java.math.BigDecimal;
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
@Table(name = "Sick_Time_Accrual_Rule")
public class SickTimeAccrualRules implements Serializable {

	private static final long serialVersionUID = -1550816591305916944L;
	
	public static final String GET_SICK_TIME_ACCRUAL_RULES_LIST = "SickTimeAccrualRules.getSickTimeAccrualRulesList";

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Rule_Id")
	private Integer sickTimeAccrualRuleId;
	
	@Column(name = "Rule_Name")
	private String ruleName;
	
	@Column(name = "State")
	private String state;
	
	@Column(name = "City")
	private String city;
	
	@Column(name = "Effective_Date")
	private String effectiveDate;
	
	@Column(name = "Employee_Min_Work_Hours")
	private Integer employeeMinimumWorkHours;
	
	@Column(name = "Employee_Min_Work_Days")
	private Integer employeeMinimumWorkDays;
	
	@Column(name = "Employee_Min_Weekly_Work_Hours")
	private Integer employeeMinimumWeeklyWorkHours;
	
	@Column(name = "Min_Employees_Count")
	private Integer minimumEmployeeCount;
	
	@Column(name = "Max_Employee_Count")
	private Integer maximumEmployeeCount;
	
	@Column(name = "Accrual_Min_Hours")
	private Integer accrualMinimumHours;
	
	@Column(name = "Accrual_Rate")
	private BigDecimal accrualRate;
	
	@Column(name = "Max_Accrual_Per_Year")
	private Integer maximumAccrualPerYear;
	
	@Column(name = "Is_Balance_Carry_Over")
	private Integer isBalanceCarryOver;
	
	@Column(name = "Is_Payout")
	private Integer isPayout;
	
	@Column(name = "Is_Carry_On_Rehire")
	private Integer isCarryOnRehire;
	
	@Column(name = "Rehired_Days")
	private Integer rehiredDays;
	
	@Column(name = "Wait_Period_Days")
	private Integer waitPeriodDays;
	
	@Column(name = "Rule_Order")
	private Integer ruleOrder;
	
	@Column(name = "Is_Active")
	private Integer isActive;
	
	@Column(name = "Is_Deleted")
	private Integer deleted;
	
	@Column(name = "is_show_on_check_stub")
	private Integer isShowOnCheckStub;
	
	@Column(name = "Balance_Carry_Over_Cap")
	private Integer balanceCarryOverCap;
	
	@Column(name = "Available_Balance_Cap")
	private Integer availableBalanceCap;
	
	@Column(name = "Updated_On")
	private Date updateDatetime;
	
	@Column(name = "Updated_By")
	private Integer updateUser;
	
	@Column(name = "Update_Count")
	private Integer updateCount;
	
	@Column(name = "Is_Show_Last_Pay_Period_Balance")
	private Integer isShowLastPayPeriodBalance;
	
	@Column(name = "Is_Display_YTD_Sick_Time_Used")
	private Integer isDisplayYTDSickTime;

	public Integer getIsDisplayYTDSickTime() {
		return isDisplayYTDSickTime;
	}

	public void setIsDisplayYTDSickTime(Integer isDisplayYTDSickTime) {
		this.isDisplayYTDSickTime = isDisplayYTDSickTime;
	}

	public Integer getSickTimeAccrualRuleId() {
		return sickTimeAccrualRuleId;
	}

	public void setSickTimeAccrualRuleId(Integer sickTimeAccrualRuleId) {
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

	public String getEffectiveDate() {
		return effectiveDate;
	}

	public void setEffectiveDate(String effectiveDate) {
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

	public void setEmployeeMinimumWeeklyWorkHours(Integer employeeMinimumWeeklyWorkHours) {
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

	public BigDecimal getAccrualRate() {
		return accrualRate;
	}

	public void setAccrualRate(BigDecimal accrualRate) {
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

	public Integer getRehiredDays() {
		return rehiredDays;
	}

	public void setRehiredDays(Integer rehiredDays) {
		this.rehiredDays = rehiredDays;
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

	public Integer getIsShowOnCheckStub() {
		return isShowOnCheckStub;
	}

	public void setIsShowOnCheckStub(Integer isShowOnCheckStub) {
		this.isShowOnCheckStub = isShowOnCheckStub;
	}

	public Integer getBalanceCarryOverCap() {
		return balanceCarryOverCap;
	}

	public void setBalanceCarryOverCap(Integer balanceCarryOverCap) {
		this.balanceCarryOverCap = balanceCarryOverCap;
	}

	public Integer getAvailableBalanceCap() {
		return availableBalanceCap;
	}

	public void setAvailableBalanceCap(Integer availableBalanceCap) {
		this.availableBalanceCap = availableBalanceCap;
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

	public Integer getUpdateCount() {
		return updateCount;
	}

	public void setUpdateCount(Integer updateCount) {
		this.updateCount = updateCount;
	}

	public Integer getIsShowLastPayPeriodBalance() {
		return isShowLastPayPeriodBalance;
	}

	public void setIsShowLastPayPeriodBalance(Integer isShowLastPayPeriodBalance) {
		this.isShowLastPayPeriodBalance = isShowLastPayPeriodBalance;
	}
	
}
