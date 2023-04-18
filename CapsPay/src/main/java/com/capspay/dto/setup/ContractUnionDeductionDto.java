package com.capspay.dto.setup;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.Date;

public class ContractUnionDeductionDto implements Serializable {

	private static final long serialVersionUID = 7131538196628620421L;

	private Integer contractUnionDeductionId;
	private Integer contractUnionId;
	private Integer deductionTypeId;
	private Integer isBillableDeduction;
	private Integer isReducePensionableWages;
	private Integer isExcludeVacationPay;
	private Integer isExcludeHolidayPay;
	private Integer isCalcOnPresumedSalary;
	private String calculateBy;
	private String calculateOn;
	private BigDecimal calculateRate;
	private String payCycle;
	private BigDecimal capLifetimeAmount;
	private BigDecimal capYtdAmount;
	private BigDecimal capWorkPeriodAmount;
	private BigDecimal capMonthAmount;
	private BigDecimal capCheckAmount;
	private Integer vendorId;
/*	private String bankAccount;
	private String bankRoute;*/
	private BigDecimal netCheckMinimum;
	private String inActiveReason;
	private Integer priority;
	private String effectiveDate;
	private BigDecimal capYtdCatchupAmount;
	private Integer zeroNet;
	private BigDecimal employerMatchPercent;
	private BigDecimal employerMatchAmount;
	private Integer isActive;
	private Integer deleted = 0;
	private Integer updateCount = 0;
	private Date createDatetime;
	private Date updateDatetime;
	private Integer updateUser;
	private String userId;
	private String deductionType;
	private String description;
	private String vendorNumber;
	private String vendorName;
	private String vendorAddress;
	private String vendorCity;
	private String vendorState;
	private String vendorZip;
	private String vendorCountry;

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

	public String getDeductionType() {
		return deductionType;
	}

	public void setDeductionType(String deductionType) {
		this.deductionType = deductionType;
	}

	public String getDescription() {
		return description;
	}

	public void setDescription(String description) {
		this.description = description;
	}

	public String getVendorName() {
		return vendorName;
	}

	public void setVendorName(String vendorName) {
		this.vendorName = vendorName;
	}

	public String getVendorAddress() {
		return vendorAddress;
	}

	public void setVendorAddress(String vendorAddress) {
		this.vendorAddress = vendorAddress;
	}

	public String getVendorCity() {
		return vendorCity;
	}

	public void setVendorCity(String vendorCity) {
		this.vendorCity = vendorCity;
	}

	public String getVendorState() {
		return vendorState;
	}

	public void setVendorState(String vendorState) {
		this.vendorState = vendorState;
	}

	public String getVendorZip() {
		return vendorZip;
	}

	public void setVendorZip(String vendorZip) {
		this.vendorZip = vendorZip;
	}

	public String getVendorCountry() {
		return vendorCountry;
	}

	public void setVendorCountry(String vendorCountry) {
		this.vendorCountry = vendorCountry;
	}

	public String getUserId() {
		return userId;
	}

	public void setUserId(String userId) {
		this.userId = userId;
	}

	public Integer getVendorId() {
		return vendorId;
	}

	public void setVendorId(Integer vendorId) {
		this.vendorId = vendorId;
	}

	public String getVendorNumber() {
		return vendorNumber;
	}

	public void setVendorNumber(String vendorNumber) {
		this.vendorNumber = vendorNumber;
	}

}
