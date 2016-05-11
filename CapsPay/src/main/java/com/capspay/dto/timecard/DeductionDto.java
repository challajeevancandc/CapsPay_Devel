package com.capspay.dto.timecard;

import java.io.Serializable;
import java.math.BigDecimal;

public class DeductionDto implements Serializable {

	private static final long serialVersionUID = 1L;

	private Long timecardDeductionId;
	private Long timecardHeaderId;
	private Integer deductionTypeId;
	private Integer eorEmployeeDeductionId;
	private Integer contractUnionDeductionId;
	private Integer batchDeductionId;
	private Integer vendorId;
	private String vendorNumber;
	private String vendorName;
	private String deductionDate;
	private com.symmetry.ste.BenefitType deductionType;
	private String description;
	private String calculatedOn;
	private BigDecimal amountCalculatedOn;
	private BigDecimal amount;
	private BigDecimal calculatedDeductionAmount;
	private String note;
	private int isOneTimeDeduction;
	private int isBillableDeduction;
	private int isNotTaken;
	private int isZeroNet;
	// private int preTax;
	private int priority;
	private String bankAccount;
	private String bankRoute;
	private String tk1Value;
	private String tk2Value;
	private String tk3Value;
	private String tk4Value;
	private String tk5Value;
	private String tk6Value;
	private String tk7Value;
	private String tk8Value;
	private String tk9Value;
	private String tk10Value;
	private Integer clientProdJobNumberId;
	private String batchType;
	private int updateCount;
	private int deleted;
	private int isActive;
	private int isExcludeVacation;
	private int isExcludeHoliday;
	private int isDateRangeUsed;

	/*
	 * private BigDecimal periodGross; private BigDecimal period1XGross; private
	 * BigDecimal periodHours; private BigDecimal period1xHours; private
	 * BigDecimal periodTaxableGross; private BigDecimal periodPensionableGross;
	 * private BigDecimal periodScaleGross; private BigDecimal periodDays;
	 * private BigDecimal periodVac; private BigDecimal periodHol;
	 */
	private Long invoiceGroupId;

	private Integer eorEmployeeId;
	private String ssn;
	private Integer contractUnionId;
	private int isPreTax;
	private Integer symmetryTaxId;
	private String payFrequency;
	private String employeeType;
	private Integer symmetryNRA;
	private Long batchId;
	private String startOfWeek;
	private Integer workPeriod;
	private String workMonth;
	private String workQuarter;
	private String payPeriod;
	private String payMonth;
	private String payQuarter;
	private String calculateBy;
	private String calcOn;
	private BigDecimal calculateRate;
	private BigDecimal capLifetimeAmount;
	private BigDecimal capYtdAmount;
	private BigDecimal capWorkPeriodAmount;
	private BigDecimal capMonthAmount;
	private BigDecimal capCheckAmount;
	private BigDecimal employeeMatchAmount;
	private String inActiveReason;
	private BigDecimal topUpLimit;
	private BigDecimal netCheckMinimum;
	private String payCycle;
	private String unionId;
	private int updateUser;
	private String payDate;
	private int sequence;
	private Integer employeeTypeId;
	private String workStartDate;
	private String workEndDate;
	private String employeeNumber;
	private String lastName;
	private String firstName;

	public Long getTimecardDeductionId() {
		return timecardDeductionId;
	}

	public void setTimecardDeductionId(Long timecardDeductionId) {
		this.timecardDeductionId = timecardDeductionId;
	}

	public Long getTimecardHeaderId() {
		return timecardHeaderId;
	}

	public void setTimecardHeaderId(Long timecardHeaderId) {
		this.timecardHeaderId = timecardHeaderId;
	}

	public Integer getDeductionTypeId() {
		return deductionTypeId;
	}

	public void setDeductionTypeId(Integer deductionTypeId) {
		this.deductionTypeId = deductionTypeId;
	}

	public Integer getEorEmployeeDeductionId() {
		return eorEmployeeDeductionId;
	}

	public void setEorEmployeeDeductionId(Integer eorEmployeeDeductionId) {
		this.eorEmployeeDeductionId = eorEmployeeDeductionId;
	}

	public Integer getContractUnionDeductionId() {
		return contractUnionDeductionId;
	}

	public void setContractUnionDeductionId(Integer contractUnionDeductionId) {
		this.contractUnionDeductionId = contractUnionDeductionId;
	}

	public Integer getBatchDeductionId() {
		return batchDeductionId;
	}

	public void setBatchDeductionId(Integer batchDeductionId) {
		this.batchDeductionId = batchDeductionId;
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

	public String getVendorName() {
		return vendorName;
	}

	public void setVendorName(String vendorName) {
		this.vendorName = vendorName;
	}

	public String getDeductionDate() {
		return deductionDate;
	}

	public void setDeductionDate(String deductionDate) {
		this.deductionDate = deductionDate;
	}

	public com.symmetry.ste.BenefitType getDeductionType() {
		return deductionType;
	}

	public void setDeductionType(com.symmetry.ste.BenefitType deductionType) {
		this.deductionType = deductionType;
	}

	public String getDescription() {
		return description;
	}

	public void setDescription(String description) {
		this.description = description;
	}

	public String getCalculatedOn() {
		return calculatedOn;
	}

	public void setCalculatedOn(String calculatedOn) {
		this.calculatedOn = calculatedOn;
	}

	public BigDecimal getAmountCalculatedOn() {
		return amountCalculatedOn;
	}

	public void setAmountCalculatedOn(BigDecimal amountCalculatedOn) {
		this.amountCalculatedOn = amountCalculatedOn;
	}

	public BigDecimal getAmount() {
		return amount;
	}

	public void setAmount(BigDecimal amount) {
		this.amount = amount;
	}

	public BigDecimal getCalculatedDeductionAmount() {
		return calculatedDeductionAmount;
	}

	public void setCalculatedDeductionAmount(BigDecimal calculatedDeductionAmount) {
		this.calculatedDeductionAmount = calculatedDeductionAmount;
	}

	public String getNote() {
		return note;
	}

	public void setNote(String note) {
		this.note = note;
	}

	public int getIsOneTimeDeduction() {
		return isOneTimeDeduction;
	}

	public void setIsOneTimeDeduction(int isOneTimeDeduction) {
		this.isOneTimeDeduction = isOneTimeDeduction;
	}

	public int getIsBillableDeduction() {
		return isBillableDeduction;
	}

	public void setIsBillableDeduction(int isBillableDeduction) {
		this.isBillableDeduction = isBillableDeduction;
	}

	public int getIsNotTaken() {
		return isNotTaken;
	}

	public void setIsNotTaken(int isNotTaken) {
		this.isNotTaken = isNotTaken;
	}

	public int getIsZeroNet() {
		return isZeroNet;
	}

	public void setIsZeroNet(int isZeroNet) {
		this.isZeroNet = isZeroNet;
	}

	public int getPriority() {
		return priority;
	}

	public void setPriority(int priority) {
		this.priority = priority;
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

	public String getTk1Value() {
		return tk1Value;
	}

	public void setTk1Value(String tk1Value) {
		this.tk1Value = tk1Value;
	}

	public String getTk2Value() {
		return tk2Value;
	}

	public void setTk2Value(String tk2Value) {
		this.tk2Value = tk2Value;
	}

	public String getTk3Value() {
		return tk3Value;
	}

	public void setTk3Value(String tk3Value) {
		this.tk3Value = tk3Value;
	}

	public String getTk4Value() {
		return tk4Value;
	}

	public void setTk4Value(String tk4Value) {
		this.tk4Value = tk4Value;
	}

	public String getTk5Value() {
		return tk5Value;
	}

	public void setTk5Value(String tk5Value) {
		this.tk5Value = tk5Value;
	}

	public String getTk6Value() {
		return tk6Value;
	}

	public void setTk6Value(String tk6Value) {
		this.tk6Value = tk6Value;
	}

	public String getTk7Value() {
		return tk7Value;
	}

	public void setTk7Value(String tk7Value) {
		this.tk7Value = tk7Value;
	}

	public String getTk8Value() {
		return tk8Value;
	}

	public void setTk8Value(String tk8Value) {
		this.tk8Value = tk8Value;
	}

	public String getTk9Value() {
		return tk9Value;
	}

	public void setTk9Value(String tk9Value) {
		this.tk9Value = tk9Value;
	}

	public String getTk10Value() {
		return tk10Value;
	}

	public void setTk10Value(String tk10Value) {
		this.tk10Value = tk10Value;
	}

	public Integer getClientProdJobNumberId() {
		return clientProdJobNumberId;
	}

	public void setClientProdJobNumberId(Integer clientProdJobNumberId) {
		this.clientProdJobNumberId = clientProdJobNumberId;
	}

	public String getBatchType() {
		return batchType;
	}

	public void setBatchType(String batchType) {
		this.batchType = batchType;
	}

	public int getUpdateCount() {
		return updateCount;
	}

	public void setUpdateCount(int updateCount) {
		this.updateCount = updateCount;
	}

	public int getDeleted() {
		return deleted;
	}

	public void setDeleted(int deleted) {
		this.deleted = deleted;
	}

	public int getIsActive() {
		return isActive;
	}

	public void setIsActive(int isActive) {
		this.isActive = isActive;
	}

	public int getIsExcludeVacation() {
		return isExcludeVacation;
	}

	public void setIsExcludeVacation(int isExcludeVacation) {
		this.isExcludeVacation = isExcludeVacation;
	}

	public int getIsExcludeHoliday() {
		return isExcludeHoliday;
	}

	public void setIsExcludeHoliday(int isExcludeHoliday) {
		this.isExcludeHoliday = isExcludeHoliday;
	}

	public int getIsDateRangeUsed() {
		return isDateRangeUsed;
	}

	public void setIsDateRangeUsed(int isDateRangeUsed) {
		this.isDateRangeUsed = isDateRangeUsed;
	}

	public Long getInvoiceGroupId() {
		return invoiceGroupId;
	}

	public void setInvoiceGroupId(Long invoiceGroupId) {
		this.invoiceGroupId = invoiceGroupId;
	}

	public Integer getEorEmployeeId() {
		return eorEmployeeId;
	}

	public void setEorEmployeeId(Integer eorEmployeeId) {
		this.eorEmployeeId = eorEmployeeId;
	}

	public String getSsn() {
		return ssn;
	}

	public void setSsn(String ssn) {
		this.ssn = ssn;
	}

	public Integer getContractUnionId() {
		return contractUnionId;
	}

	public void setContractUnionId(Integer contractUnionId) {
		this.contractUnionId = contractUnionId;
	}

	public int getIsPreTax() {
		return isPreTax;
	}

	public void setIsPreTax(int isPreTax) {
		this.isPreTax = isPreTax;
	}

	public Integer getSymmetryTaxId() {
		return symmetryTaxId;
	}

	public void setSymmetryTaxId(Integer symmetryTaxId) {
		this.symmetryTaxId = symmetryTaxId;
	}

	public String getPayFrequency() {
		return payFrequency;
	}

	public void setPayFrequency(String payFrequency) {
		this.payFrequency = payFrequency;
	}

	public String getEmployeeType() {
		return employeeType;
	}

	public void setEmployeeType(String employeeType) {
		this.employeeType = employeeType;
	}

	public Integer getSymmetryNRA() {
		return symmetryNRA;
	}

	public void setSymmetryNRA(Integer symmetryNRA) {
		this.symmetryNRA = symmetryNRA;
	}

	public Long getBatchId() {
		return batchId;
	}

	public void setBatchId(Long batchId) {
		this.batchId = batchId;
	}

	public String getStartOfWeek() {
		return startOfWeek;
	}

	public void setStartOfWeek(String startOfWeek) {
		this.startOfWeek = startOfWeek;
	}

	public Integer getWorkPeriod() {
		return workPeriod;
	}

	public void setWorkPeriod(Integer workPeriod) {
		this.workPeriod = workPeriod;
	}

	public String getWorkMonth() {
		return workMonth;
	}

	public void setWorkMonth(String workMonth) {
		this.workMonth = workMonth;
	}

	public String getWorkQuarter() {
		return workQuarter;
	}

	public void setWorkQuarter(String workQuarter) {
		this.workQuarter = workQuarter;
	}

	public String getPayPeriod() {
		return payPeriod;
	}

	public void setPayPeriod(String payPeriod) {
		this.payPeriod = payPeriod;
	}

	public String getPayMonth() {
		return payMonth;
	}

	public void setPayMonth(String payMonth) {
		this.payMonth = payMonth;
	}

	public String getPayQuarter() {
		return payQuarter;
	}

	public void setPayQuarter(String payQuarter) {
		this.payQuarter = payQuarter;
	}

	public String getCalculateBy() {
		return calculateBy;
	}

	public void setCalculateBy(String calculateBy) {
		this.calculateBy = calculateBy;
	}

	public String getCalcOn() {
		return calcOn;
	}

	public void setCalcOn(String calcOn) {
		this.calcOn = calcOn;
	}

	public BigDecimal getCalculateRate() {
		return calculateRate;
	}

	public void setCalculateRate(BigDecimal calculateRate) {
		this.calculateRate = calculateRate;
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

	public BigDecimal getEmployeeMatchAmount() {
		return employeeMatchAmount;
	}

	public void setEmployeeMatchAmount(BigDecimal employeeMatchAmount) {
		this.employeeMatchAmount = employeeMatchAmount;
	}

	public String getInActiveReason() {
		return inActiveReason;
	}

	public void setInActiveReason(String inActiveReason) {
		this.inActiveReason = inActiveReason;
	}

	public BigDecimal getTopUpLimit() {
		return topUpLimit;
	}

	public void setTopUpLimit(BigDecimal topUpLimit) {
		this.topUpLimit = topUpLimit;
	}

	public BigDecimal getNetCheckMinimum() {
		return netCheckMinimum;
	}

	public void setNetCheckMinimum(BigDecimal netCheckMinimum) {
		this.netCheckMinimum = netCheckMinimum;
	}

	public String getPayCycle() {
		return payCycle;
	}

	public void setPayCycle(String payCycle) {
		this.payCycle = payCycle;
	}

	public String getUnionId() {
		return unionId;
	}

	public void setUnionId(String unionId) {
		this.unionId = unionId;
	}

	public int getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(int updateUser) {
		this.updateUser = updateUser;
	}

	public String getPayDate() {
		return payDate;
	}

	public void setPayDate(String payDate) {
		this.payDate = payDate;
	}

	public int getSequence() {
		return sequence;
	}

	public void setSequence(int sequence) {
		this.sequence = sequence;
	}

	public Integer getEmployeeTypeId() {
		return employeeTypeId;
	}

	public void setEmployeeTypeId(Integer employeeTypeId) {
		this.employeeTypeId = employeeTypeId;
	}

	public String getWorkStartDate() {
		return workStartDate;
	}

	public void setWorkStartDate(String workStartDate) {
		this.workStartDate = workStartDate;
	}

	public String getWorkEndDate() {
		return workEndDate;
	}

	public void setWorkEndDate(String workEndDate) {
		this.workEndDate = workEndDate;
	}

	public String getEmployeeNumber() {
		return employeeNumber;
	}

	public void setEmployeeNumber(String employeeNumber) {
		this.employeeNumber = employeeNumber;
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

}
