package com.capspay.dto.timecard;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.TreeMap;

public class DeductionDto implements Serializable {

	private static final long serialVersionUID = 1L;
	
	private Long timecardDeductionId;
	private Long timecardHeaderId;
	private Long deductionTypeId;
	private Long eorEmployeeDeductionId;
	private Integer contractUnionDeductionId;
	private Integer batchDeductionId;
	private Integer vendorId;
	private String vendorNumber;
	private String vendorName;
	private String deductionDate;
	private com.symmetry.ste.BenefitType deductionType;
	private String description;
	private String calculatedOn;
	private String calculatedBy;
	private BigDecimal calculatedRate;
	private BigDecimal amountCalculatedOn;
	private BigDecimal amount;
	private BigDecimal calculatedDeductionAmount;
	private String note;
	private Integer isOneTimeDeduction;
	private Integer isBillableDeduction;
	private Integer isNotTaken;
	private Integer isZeroNet;
	private Integer preTax;
	private Integer priority;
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
	private Integer updateCount;
	private Integer deleted;
	private Integer isActive;
	private Integer isExcludeVacation;
	private Integer isExcludeHoliday;
	private Integer isDateRangeUsed;
	
	private BigDecimal periodGross;
	private BigDecimal period1XGross;
	private BigDecimal periodHours;
	private BigDecimal period1xHours;
	private BigDecimal periodTaxableGross;
	private BigDecimal periodPensionableGross;
	private BigDecimal periodScaleGross;
	private BigDecimal periodDays;
	private BigDecimal periodVac;
	private BigDecimal periodHol;
	private Long invoiceGroupId;
	
	public TreeMap<String, DeductionDto> preTaxDeductions;
	public TreeMap<String, DeductionDto> postTaxDeductions;
	
	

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

	public Long getDeductionTypeId() {
		return deductionTypeId;
	}

	public void setDeductionTypeId(Long deductionTypeId) {
		this.deductionTypeId = deductionTypeId;
	}

	public Long getEorEmployeeDeductionId() {
		return eorEmployeeDeductionId;
	}

	public void setEorEmployeeDeductionId(Long eorEmployeeDeductionId) {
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

	public String getCalculatedBy() {
		return calculatedBy;
	}

	public void setCalculatedBy(String calculatedBy) {
		this.calculatedBy = calculatedBy;
	}

	public BigDecimal getCalculatedRate() {
		return calculatedRate;
	}

	public void setCalculatedRate(BigDecimal calculatedRate) {
		this.calculatedRate = calculatedRate;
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

	public Integer getIsOneTimeDeduction() {
		return isOneTimeDeduction;
	}

	public void setIsOneTimeDeduction(Integer isOneTimeDeduction) {
		this.isOneTimeDeduction = isOneTimeDeduction;
	}

	public Integer getIsBillableDeduction() {
		return isBillableDeduction;
	}

	public void setIsBillableDeduction(Integer isBillableDeduction) {
		this.isBillableDeduction = isBillableDeduction;
	}

	public Integer getIsNotTaken() {
		return isNotTaken;
	}

	public void setIsNotTaken(Integer isNotTaken) {
		this.isNotTaken = isNotTaken;
	}

	public Integer getIsZeroNet() {
		return isZeroNet;
	}

	public void setIsZeroNet(Integer isZeroNet) {
		this.isZeroNet = isZeroNet;
	}

	public Integer getPreTax() {
		return preTax;
	}

	public void setPreTax(Integer preTax) {
		this.preTax = preTax;
	}

	public Integer getPriority() {
		return priority;
	}

	public void setPriority(Integer priority) {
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

	public Integer getUpdateCount() {
		return updateCount;
	}

	public void setUpdateCount(Integer updateCount) {
		this.updateCount = updateCount;
	}

	public Integer getDeleted() {
		return deleted;
	}

	public void setDeleted(Integer deleted) {
		this.deleted = deleted;
	}

	public Integer getIsActive() {
		return isActive;
	}

	public void setIsActive(Integer isActive) {
		this.isActive = isActive;
	}

	public Integer getIsExcludeVacation() {
		return isExcludeVacation;
	}

	public void setIsExcludeVacation(Integer isExcludeVacation) {
		this.isExcludeVacation = isExcludeVacation;
	}

	public Integer getIsExcludeHoliday() {
		return isExcludeHoliday;
	}

	public void setIsExcludeHoliday(Integer isExcludeHoliday) {
		this.isExcludeHoliday = isExcludeHoliday;
	}

	public Integer getIsDateRangeUsed() {
		return isDateRangeUsed;
	}

	public void setIsDateRangeUsed(Integer isDateRangeUsed) {
		this.isDateRangeUsed = isDateRangeUsed;
	}

	public BigDecimal getPeriodGross() {
		return periodGross;
	}

	public void setPeriodGross(BigDecimal periodGross) {
		this.periodGross = periodGross;
	}

	public BigDecimal getPeriod1XGross() {
		return period1XGross;
	}

	public void setPeriod1XGross(BigDecimal period1xGross) {
		period1XGross = period1xGross;
	}

	public BigDecimal getPeriodHours() {
		return periodHours;
	}

	public void setPeriodHours(BigDecimal periodHours) {
		this.periodHours = periodHours;
	}

	public BigDecimal getPeriod1xHours() {
		return period1xHours;
	}

	public void setPeriod1xHours(BigDecimal period1xHours) {
		this.period1xHours = period1xHours;
	}

	public BigDecimal getPeriodTaxableGross() {
		return periodTaxableGross;
	}

	public void setPeriodTaxableGross(BigDecimal periodTaxableGross) {
		this.periodTaxableGross = periodTaxableGross;
	}

	public BigDecimal getPeriodPensionableGross() {
		return periodPensionableGross;
	}

	public void setPeriodPensionableGross(BigDecimal periodPensionableGross) {
		this.periodPensionableGross = periodPensionableGross;
	}

	public BigDecimal getPeriodScaleGross() {
		return periodScaleGross;
	}

	public void setPeriodScaleGross(BigDecimal periodScaleGross) {
		this.periodScaleGross = periodScaleGross;
	}

	public BigDecimal getPeriodDays() {
		return periodDays;
	}

	public void setPeriodDays(BigDecimal periodDays) {
		this.periodDays = periodDays;
	}

	public BigDecimal getPeriodVac() {
		return periodVac;
	}

	public void setPeriodVac(BigDecimal periodVac) {
		this.periodVac = periodVac;
	}

	public BigDecimal getPeriodHol() {
		return periodHol;
	}

	public void setPeriodHol(BigDecimal periodHol) {
		this.periodHol = periodHol;
	}

	public Long getInvoiceGroupId() {
		return invoiceGroupId;
	}

	public void setInvoiceGroupId(Long invoiceGroupId) {
		this.invoiceGroupId = invoiceGroupId;
	}

	public TreeMap<String, DeductionDto> getPreTaxDeductions() {
		return preTaxDeductions;
	}

	public void setPreTaxDeductions(TreeMap<String, DeductionDto> preTaxDeductions) {
		this.preTaxDeductions = preTaxDeductions;
	}

	public TreeMap<String, DeductionDto> getPostTaxDeductions() {
		return postTaxDeductions;
	}

	public void setPostTaxDeductions(TreeMap<String, DeductionDto> postTaxDeductions) {
		this.postTaxDeductions = postTaxDeductions;
	}

}
