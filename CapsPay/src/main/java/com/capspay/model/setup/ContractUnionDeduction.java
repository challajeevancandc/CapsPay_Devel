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
@Table(name = "hg_union_contract_deduction")
public class ContractUnionDeduction implements Serializable {

	private static final long serialVersionUID = 4027812919406212998L;

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "idunion_contract_deduction")
	private Long contractUnionDeductionId;

	@Column(name = "idUnionContract")
	private Long contractUnionId;

	@Column(name = "idDeduction_type")
	private Long deductionTypeId;

	@Column(name = "is_billable_deduction")
	private Integer isBillableDeduction;

	@Column(name = "is_reduce_pensionable_wages")
	private Integer isReducePensionableWages;

	@Column(name = "is_exclude_vac")
	private Integer isExcludeVacationPay;

	@Column(name = "is_exclude_hol")
	private Integer isExcludeHolidayPay;

	@Column(name = "calc_by")
	private String calculateBy;

	@Column(name = "calc_on")
	private String calculateOn;

	@Column(name = "calc_rate", precision = 16, scale = 4)
	private BigDecimal calculateRate;

	@Column(name = "pay_cycle")
	private String payCycle;

	@Column(name = "cap_lifetime_amt", precision = 16, scale = 2)
	private BigDecimal capLifetimeAmount;

	@Column(name = "cap_ytd_amt", precision = 16, scale = 2)
	private BigDecimal capYtdAmount;

	@Column(name = "cap_work_period_amt", precision = 16, scale = 2)
	private BigDecimal capWorkPeriodAmount;

	@Column(name = "cap_month_amt", precision = 16, scale = 2)
	private BigDecimal capMonthAmount;

	@Column(name = "cap_check_amt", precision = 16, scale = 2)
	private BigDecimal capCheckAmount;

	@Column(name = "idpr_vendor")
	private Long prVendorId;

	@Column(name = "bank_account")
	private String bankAccount;

	@Column(name = "bank_route")
	private String bankRoute;

	@Column(name = "net_check_min", precision = 16, scale = 2)
	private BigDecimal netCheckMinimum;

	@Column(name = "inactive_reason")
	private String inActiveReason;

	@Column(name = "priority")
	private Integer priority;

	@Column(name = "effective_date")
	private Date effectiveDate;

	@Column(name = "cap_ytd_catchup_amt", precision = 16, scale = 2)
	private BigDecimal capYtdCatchupAmount;

	@Column(name = "zero_net")
	private Integer zeroNet;

	@Column(name = "emp_match_pct", precision = 16, scale = 4)
	private BigDecimal employerMatchPercent;

	@Column(name = "emp_match_amt", precision = 16, scale = 2)
	private BigDecimal employerMatchAmount;

	@Column(name = "is_active")
	private Integer isActive;

	@Column(name = "Deleted")
	private Integer deleted = 0;

	@Column(name = "update_count")
	private Integer updateCount = 0;

	@Column(name = "create_datetime", updatable = false)
	private Date createDatetime;

	@Column(name = "update_datetime")
	private Date updateDatetime = new Date();

	@Column(name = "update_user")
	private Long updateUser;

	public Long getContractUnionDeductionId() {
		return contractUnionDeductionId;
	}

	public void setContractUnionDeductionId(Long contractUnionDeductionId) {
		this.contractUnionDeductionId = contractUnionDeductionId;
	}

	public Long getContractUnionId() {
		return contractUnionId;
	}

	public void setContractUnionId(Long contractUnionId) {
		this.contractUnionId = contractUnionId;
	}

	public Long getDeductionTypeId() {
		return deductionTypeId;
	}

	public void setDeductionTypeId(Long deductionTypeId) {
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

	public Long getPrVendorId() {
		return prVendorId;
	}

	public void setPrVendorId(Long prVendorId) {
		this.prVendorId = prVendorId;
	}

	public String getBankAccount() {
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
	}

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

	public Date getEffectiveDate() {
		return effectiveDate;
	}

	public void setEffectiveDate(Date effectiveDate) {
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

	public Long getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Long updateUser) {
		this.updateUser = updateUser;
	}

}
