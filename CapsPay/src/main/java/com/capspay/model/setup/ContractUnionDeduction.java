package com.capspay.model.setup;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.Date;

import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.Table;

@Entity
@Table(name = "Hg_Union_Contract_Deduction")
public class ContractUnionDeduction implements Serializable {

	private static final long serialVersionUID = 4027812919406212998L;

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Union_Contract_Deduction_Id")
	private Integer contractUnionDeductionId;

	@Column(name = "Union_Contract_Id")
	private Integer contractUnionId;

	@Column(name = "Deduction_Type_Id")
	private Integer deductionTypeId;

	@Column(name = "Is_Billable_Deduction")
	private Integer isBillableDeduction;

	@Column(name = "Is_Reduce_Pensionable_Wages")
	private Integer isReducePensionableWages;

	@Column(name = "Is_Exclude_Vac")
	private Integer isExcludeVacationPay;

	@Column(name = "Is_Exclude_Hol")
	private Integer isExcludeHolidayPay;
	
	@Column(name = "Is_Calc_On_Presumed_Sal")
	private Integer isCalcOnPresumedSalary;

	@Column(name = "Calc_By")
	private String calculateBy;

	@Column(name = "Calc_On")
	private String calculateOn;

	@Column(name = "Calc_Rate", precision = 16, scale = 4)
	private BigDecimal calculateRate;

	@Column(name = "Pay_Cycle")
	private String payCycle;

	@Column(name = "Cap_Lifetime_Amt", precision = 16, scale = 2)
	private BigDecimal capLifetimeAmount;

	@Column(name = "Cap_Ytd_Amt", precision = 16, scale = 2)
	private BigDecimal capYtdAmount;

	@Column(name = "Cap_Work_Period_Amt", precision = 16, scale = 2)
	private BigDecimal capWorkPeriodAmount;

	@Column(name = "Cap_Month_Amt", precision = 16, scale = 2)
	private BigDecimal capMonthAmount;

	@Column(name = "Cap_Check_Amt", precision = 16, scale = 2)
	private BigDecimal capCheckAmount;

	@Column(name = "Pr_Vendor_Id")
	private Integer vendorId;

/*	@Column(name = "bank_account")
	private String bankAccount;

	@Column(name = "bank_route")
	private String bankRoute;*/

	@Column(name = "Net_Check_Min", precision = 16, scale = 2)
	private BigDecimal netCheckMinimum;

	@Column(name = "Inactive_Reason")
	private String inActiveReason;

	@Column(name = "Priority")
	private Integer priority;

	@Column(name = "Effective_Date")
	private String effectiveDate;

	@Column(name = "Cap_Ytd_Catchup_Amt", precision = 16, scale = 2)
	private BigDecimal capYtdCatchupAmount;

	@Column(name = "Is_Zero_Net")
	private Integer zeroNet;

	@Column(name = "Emp_Match_Pct", precision = 16, scale = 4)
	private BigDecimal employerMatchPercent;

	@Column(name = "Emp_Match_Amt", precision = 16, scale = 2)
	private BigDecimal employerMatchAmount;

	@Column(name = "Is_Active")
	private Integer isActive;

	@Column(name = "Is_Deleted")
	private Integer deleted;

	@Column(name = "Update_Count")
	private Integer updateCount;

	@Column(name = "Created_On", updatable = false)
	private Date createDatetime;

	@Column(name = "Updated_On")
	private Date updateDatetime;

	@Column(name = "Updated_By")
	private Integer updateUser;

	public Integer getContractUnionDeductionId() {
		return contractUnionDeductionId;
	}

	public void setContractUnionDeductionId(Integer contractUnionDeductionId) {
		this.contractUnionDeductionId = contractUnionDeductionId;
	}

	public Integer getContractUnionId() {
		return contractUnionId;
	}

	public void setContractUnionId(Integer contractUnionId) {
		this.contractUnionId = contractUnionId;
	}

	public Integer getDeductionTypeId() {
		return deductionTypeId;
	}

	public void setDeductionTypeId(Integer deductionTypeId) {
		this.deductionTypeId = deductionTypeId;
	}

	public Integer getIsBillableDeduction() {
		return isBillableDeduction;
	}

	public void setIsBillableDeduction(Integer isBillableDeduction) {
		this.isBillableDeduction = isBillableDeduction;
	}

	public Integer getIsReducePensionableWages() {
		return isReducePensionableWages;
	}

	public void setIsReducePensionableWages(Integer isReducePensionableWages) {
		this.isReducePensionableWages = isReducePensionableWages;
	}

	public Integer getIsExcludeVacationPay() {
		return isExcludeVacationPay;
	}

	public void setIsExcludeVacationPay(Integer isExcludeVacationPay) {
		this.isExcludeVacationPay = isExcludeVacationPay;
	}

	public Integer getIsExcludeHolidayPay() {
		return isExcludeHolidayPay;
	}

	public void setIsExcludeHolidayPay(Integer isExcludeHolidayPay) {
		this.isExcludeHolidayPay = isExcludeHolidayPay;
	}
    
	public Integer getIsCalcOnPresumedSalary() {
		return isCalcOnPresumedSalary;
	}

	public void setIsCalcOnPresumedSalary(Integer isCalcOnPresumedSalary) {
		this.isCalcOnPresumedSalary = isCalcOnPresumedSalary;
	}
	public String getCalculateBy() {
		return calculateBy;
	}

	public void setCalculateBy(String calculateBy) {
		this.calculateBy = calculateBy;
	}

	public String getCalculateOn() {
		return calculateOn;
	}

	public void setCalculateOn(String calculateOn) {
		this.calculateOn = calculateOn;
	}

	public BigDecimal getCalculateRate() {
		return calculateRate;
	}

	public void setCalculateRate(BigDecimal calculateRate) {
		this.calculateRate = calculateRate;
	}

	public String getPayCycle() {
		return payCycle;
	}

	public void setPayCycle(String payCycle) {
		this.payCycle = payCycle;
	}

	public BigDecimal getCapLifetimeAmount() {
		return capLifetimeAmount;
	}

	public void setCapLifetimeAmount(BigDecimal capLifetimeAmount) {
		this.capLifetimeAmount = capLifetimeAmount;
	}

	public BigDecimal getCapYtdAmount() {
		return capYtdAmount;
	}

	public void setCapYtdAmount(BigDecimal capYtdAmount) {
		this.capYtdAmount = capYtdAmount;
	}

	public BigDecimal getCapWorkPeriodAmount() {
		return capWorkPeriodAmount;
	}

	public void setCapWorkPeriodAmount(BigDecimal capWorkPeriodAmount) {
		this.capWorkPeriodAmount = capWorkPeriodAmount;
	}

	public BigDecimal getCapMonthAmount() {
		return capMonthAmount;
	}

	public void setCapMonthAmount(BigDecimal capMonthAmount) {
		this.capMonthAmount = capMonthAmount;
	}

	public BigDecimal getCapCheckAmount() {
		return capCheckAmount;
	}

	public void setCapCheckAmount(BigDecimal capCheckAmount) {
		this.capCheckAmount = capCheckAmount;
	}

	/*public String getBankAccount() {
		return bankAccount;
	}

	public void setBankAccount(String bankAccount) {
		this.bankAccount = bankAccount;
	}

	public String getBankRoute() {
		return bankRoute;
	}

	public void setBankRoute(String bankRoute) {
		this.bankRoute = bankRoute;
	}*/

	public BigDecimal getNetCheckMinimum() {
		return netCheckMinimum;
	}

	public void setNetCheckMinimum(BigDecimal netCheckMinimum) {
		this.netCheckMinimum = netCheckMinimum;
	}

	public String getInActiveReason() {
		return inActiveReason;
	}

	public void setInActiveReason(String inActiveReason) {
		this.inActiveReason = inActiveReason;
	}

	public Integer getPriority() {
		return priority;
	}

	public void setPriority(Integer priority) {
		this.priority = priority;
	}

	public String getEffectiveDate() {
		return effectiveDate;
	}

	public void setEffectiveDate(String effectiveDate) {
		this.effectiveDate = effectiveDate;
	}

	public BigDecimal getCapYtdCatchupAmount() {
		return capYtdCatchupAmount;
	}

	public void setCapYtdCatchupAmount(BigDecimal capYtdCatchupAmount) {
		this.capYtdCatchupAmount = capYtdCatchupAmount;
	}

	public Integer getZeroNet() {
		return zeroNet;
	}

	public void setZeroNet(Integer zeroNet) {
		this.zeroNet = zeroNet;
	}

	public BigDecimal getEmployerMatchPercent() {
		return employerMatchPercent;
	}

	public void setEmployerMatchPercent(BigDecimal employerMatchPercent) {
		this.employerMatchPercent = employerMatchPercent;
	}

	public BigDecimal getEmployerMatchAmount() {
		return employerMatchAmount;
	}

	public void setEmployerMatchAmount(BigDecimal employerMatchAmount) {
		this.employerMatchAmount = employerMatchAmount;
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

	public Integer getUpdateCount() {
		return updateCount;
	}

	public void setUpdateCount(Integer updateCount) {
		this.updateCount = updateCount;
	}

	public Date getCreateDatetime() {
		return createDatetime;
	}

	public void setCreateDatetime(Date createDatetime) {
		this.createDatetime = createDatetime;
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

	public Integer getVendorId() {
		return vendorId;
	}

	public void setVendorId(Integer vendorId) {
		this.vendorId = vendorId;
	}

}
