package com.capspay.dto.eor;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.Date;

public class EorEmployeeGarnishmentDto implements Serializable {

	private static final long serialVersionUID = -8469976295631124108L;

	private Integer eorEmployeeGarnishmentId;
	private Integer eorEmployeeId;
	private Integer vendorId;
	private Integer priority;
	private String effectiveDate;
	private String expiryDate;
	private Integer garnishmentTypeId;
	private String identifier;
	private String accountNumber;
	private BigDecimal payWeeklyPeriodAmount;
	private BigDecimal payBiweeklyPeriodAmount;
	private BigDecimal paySemiMonthlyPeriodAmount;
	private BigDecimal payMonthlyPeriodAmount;
	private BigDecimal payAnnualPeriodAmount;
	private String docId;
	private String inactiveReason;
	private BigDecimal amountDue;
	private BigDecimal weeklyAmountDue;
	private BigDecimal biweeklyAmountDue;
	private BigDecimal semiMonthlyAmountDue;
	private BigDecimal monthlyAmountDue;
	private BigDecimal annualAmountDue;
	private BigDecimal finalAmount;
	private BigDecimal startingBalance;//
	private BigDecimal payWeeklyPeriodExemptAmount;
	private BigDecimal payBiweeklyPeriodExemptAmount;
	private BigDecimal paySemiMonthlyPeriodExemptAmount;
	private BigDecimal payMonthlyPeriodExemptAmount;
	private BigDecimal payAnnualPeriodExemptAmount;
	private String payCycle;
	private Integer addlStandardDeduction;
	private String filingStatus;
	private String received668D;
	private String state;
	private String orderIdentifier;
	private String caseIdentifier;
	private BigDecimal ccpaMax;
	private BigDecimal exemptPercent;
	private BigDecimal initialAmount;
	private String multipleOrders;
	private BigDecimal lumpSumPmt;
	private Integer excludeS125;
	private Integer isExclude401K;
	private BigDecimal maxPeriodPercent;
	private BigDecimal maxOrderPercent;
	private Integer isMinimumWageX30;//
	private Integer weeklyMinimumWageMultiplier;
	private Integer biweeklyMinimumWageMultiplier;
	private Integer semiMonthlyMinimumWageMultiplier;
	private Integer monthlyMinimumWageMultiplier;
	private Integer annualMinimumWageMultiplier;
	private BigDecimal creditAmount;
	private Integer creditGarnishmentTypeId;
	private String creditGarnishmentType;
	private Integer isActive;
	private Integer deleted;
	private Integer updateCount;
	private Date updateDatetime;
	private Date createDatetime;
	private Integer updateUser;
	private String employeeGanishmentDescription;

	private String userId;
	private String garnishmentType;
	private String vendorNumber;
	private String vendorName;
	private String vendorAddress;
	private String city;
	private String vendorState;
	private String zip;
	private String country;
	private String outstandingCredit;
	private String fipsCode;

	public Integer getEorEmployeeGarnishmentId() {
		return eorEmployeeGarnishmentId;
	}

	public void setEorEmployeeGarnishmentId(Integer eorEmployeeGarnishmentId) {
		this.eorEmployeeGarnishmentId = eorEmployeeGarnishmentId;
	}

	public Integer getEorEmployeeId() {
		return eorEmployeeId;
	}

	public void setEorEmployeeId(Integer eorEmployeeId) {
		this.eorEmployeeId = eorEmployeeId;
	}

	public Integer getVendorId() {
		return vendorId;
	}

	public void setVendorId(Integer vendorId) {
		this.vendorId = vendorId;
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

	public String getExpiryDate() {
		return expiryDate;
	}

	public void setExpiryDate(String expiryDate) {
		this.expiryDate = expiryDate;
	}

	public Integer getGarnishmentTypeId() {
		return garnishmentTypeId;
	}

	public void setGarnishmentTypeId(Integer garnishmentTypeId) {
		this.garnishmentTypeId = garnishmentTypeId;
	}

	public String getIdentifier() {
		return identifier;
	}

	public void setIdentifier(String identifier) {
		this.identifier = identifier;
	}

	public String getAccountNumber() {
		return accountNumber;
	}

	public void setAccountNumber(String accountNumber) {
		this.accountNumber = accountNumber;
	}

	

	public String getDocId() {
		return docId;
	}

	public void setDocId(String docId) {
		this.docId = docId;
	}

	public String getInactiveReason() {
		return inactiveReason;
	}

	public void setInactiveReason(String inactiveReason) {
		this.inactiveReason = inactiveReason;
	}

	public BigDecimal getAmountDue() {
		return amountDue;
	}

	public void setAmountDue(BigDecimal amountDue) {
		this.amountDue = amountDue;
	}

	public BigDecimal getFinalAmount() {
		return finalAmount;
	}

	public void setFinalAmount(BigDecimal finalAmount) {
		this.finalAmount = finalAmount;
	}

	public BigDecimal getStartingBalance() {
		return startingBalance;
	}

	public void setStartingBalance(BigDecimal startingBalance) {
		this.startingBalance = startingBalance;
	}

	public String getPayCycle() {
		return payCycle;
	}

	public void setPayCycle(String payCycle) {
		this.payCycle = payCycle;
	}

	public Integer getAddlStandardDeduction() {
		return addlStandardDeduction;
	}

	public void setAddlStandardDeduction(Integer addlStandardDeduction) {
		this.addlStandardDeduction = addlStandardDeduction;
	}

	public String getFilingStatus() {
		return filingStatus;
	}

	public void setFilingStatus(String filingStatus) {
		this.filingStatus = filingStatus;
	}

	public String getReceived668D() {
		return received668D;
	}

	public void setReceived668D(String received668d) {
		received668D = received668d;
	}

	public String getState() {
		return state;
	}

	public void setState(String state) {
		this.state = state;
	}

	public String getOrderIdentifier() {
		return orderIdentifier;
	}

	public void setOrderIdentifier(String orderIdentifier) {
		this.orderIdentifier = orderIdentifier;
	}

	public String getCaseIdentifier() {
		return caseIdentifier;
	}

	public void setCaseIdentifier(String caseIdentifier) {
		this.caseIdentifier = caseIdentifier;
	}

	public BigDecimal getCcpaMax() {
		return ccpaMax;
	}

	public void setCcpaMax(BigDecimal ccpaMax) {
		this.ccpaMax = ccpaMax;
	}

	public BigDecimal getExemptPercent() {
		return exemptPercent;
	}

	public void setExemptPercent(BigDecimal exemptPercent) {
		this.exemptPercent = exemptPercent;
	}

	public BigDecimal getInitialAmount() {
		return initialAmount;
	}

	public void setInitialAmount(BigDecimal initialAmount) {
		this.initialAmount = initialAmount;
	}

	public String getMultipleOrders() {
		return multipleOrders;
	}

	public void setMultipleOrders(String multipleOrders) {
		this.multipleOrders = multipleOrders;
	}

	public BigDecimal getLumpSumPmt() {
		return lumpSumPmt;
	}

	public void setLumpSumPmt(BigDecimal lumpSumPmt) {
		this.lumpSumPmt = lumpSumPmt;
	}

	public Integer getExcludeS125() {
		return excludeS125;
	}

	public void setExcludeS125(Integer excludeS125) {
		this.excludeS125 = excludeS125;
	}

	public Integer getIsExclude401K() {
		return isExclude401K;
	}

	public void setIsExclude401K(Integer isExclude401K) {
		this.isExclude401K = isExclude401K;
	}

	public BigDecimal getMaxPeriodPercent() {
		return maxPeriodPercent;
	}

	public void setMaxPeriodPercent(BigDecimal maxPeriodPercent) {
		this.maxPeriodPercent = maxPeriodPercent;
	}

	public BigDecimal getMaxOrderPercent() {
		return maxOrderPercent;
	}

	public void setMaxOrderPercent(BigDecimal maxOrderPercent) {
		this.maxOrderPercent = maxOrderPercent;
	}

	public Integer getIsMinimumWageX30() {
		return isMinimumWageX30;
	}

	public void setIsMinimumWageX30(Integer isMinimumWageX30) {
		this.isMinimumWageX30 = isMinimumWageX30;
	}

	public BigDecimal getCreditAmount() {
		return creditAmount;
	}

	public void setCreditAmount(BigDecimal creditAmount) {
		this.creditAmount = creditAmount;
	}

	public Integer getCreditGarnishmentTypeId() {
	    return creditGarnishmentTypeId;
	}

	public void setCreditGarnishmentTypeId(Integer creditGarnishmentTypeId) {
	    this.creditGarnishmentTypeId = creditGarnishmentTypeId;
	}

	public String getCreditGarnishmentType() {
		return creditGarnishmentType;
	}

	public void setCreditGarnishmentType(String creditGarnishmentType) {
		this.creditGarnishmentType = creditGarnishmentType;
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

	public Date getUpdateDatetime() {
		return updateDatetime;
	}

	public void setUpdateDatetime(Date updateDatetime) {
		this.updateDatetime = updateDatetime;
	}

	public Date getCreateDatetime() {
		return createDatetime;
	}

	public void setCreateDatetime(Date createDatetime) {
		this.createDatetime = createDatetime;
	}

	public Integer getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Integer updateUser) {
		this.updateUser = updateUser;
	}

	public String getEmployeeGanishmentDescription() {
		return employeeGanishmentDescription;
	}

	public void setEmployeeGanishmentDescription(String employeeGanishmentDescription) {
		this.employeeGanishmentDescription = employeeGanishmentDescription;
	}

	public String getUserId() {
		return userId;
	}

	public void setUserId(String userId) {
		this.userId = userId;
	}

	public String getGarnishmentType() {
		return garnishmentType;
	}

	public void setGarnishmentType(String garnishmentType) {
		this.garnishmentType = garnishmentType;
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

	public String getVendorAddress() {
		return vendorAddress;
	}

	public void setVendorAddress(String vendorAddress) {
		this.vendorAddress = vendorAddress;
	}

	public String getCity() {
		return city;
	}

	public void setCity(String city) {
		this.city = city;
	}

	public String getVendorState() {
		return vendorState;
	}

	public void setVendorState(String vendorState) {
		this.vendorState = vendorState;
	}

	public String getZip() {
		return zip;
	}

	public void setZip(String zip) {
		this.zip = zip;
	}

	public String getCountry() {
		return country;
	}

	public void setCountry(String country) {
		this.country = country;
	}

	public String getOutstandingCredit() {
		return outstandingCredit;
	}

	public void setOutstandingCredit(String outstandingCredit) {
		this.outstandingCredit = outstandingCredit;
	}

	public String getFipsCode() {
		return fipsCode;
	}

	public void setFipsCode(String fipsCode) {
		this.fipsCode = fipsCode;
	}

	public BigDecimal getPayWeeklyPeriodAmount() {
		return payWeeklyPeriodAmount;
	}

	public void setPayWeeklyPeriodAmount(BigDecimal payWeeklyPeriodAmount) {
		this.payWeeklyPeriodAmount = payWeeklyPeriodAmount;
	}

	public BigDecimal getPayBiweeklyPeriodAmount() {
		return payBiweeklyPeriodAmount;
	}

	public void setPayBiweeklyPeriodAmount(BigDecimal payBiweeklyPeriodAmount) {
		this.payBiweeklyPeriodAmount = payBiweeklyPeriodAmount;
	}

	public BigDecimal getPaySemiMonthlyPeriodAmount() {
		return paySemiMonthlyPeriodAmount;
	}

	public void setPaySemiMonthlyPeriodAmount(BigDecimal paySemiMonthlyPeriodAmount) {
		this.paySemiMonthlyPeriodAmount = paySemiMonthlyPeriodAmount;
	}

	public BigDecimal getPayMonthlyPeriodAmount() {
		return payMonthlyPeriodAmount;
	}

	public void setPayMonthlyPeriodAmount(BigDecimal payMonthlyPeriodAmount) {
		this.payMonthlyPeriodAmount = payMonthlyPeriodAmount;
	}

	public BigDecimal getPayAnnualPeriodAmount() {
		return payAnnualPeriodAmount;
	}

	public void setPayAnnualPeriodAmount(BigDecimal payAnnualPeriodAmount) {
		this.payAnnualPeriodAmount = payAnnualPeriodAmount;
	}

	public BigDecimal getWeeklyAmountDue() {
		return weeklyAmountDue;
	}

	public void setWeeklyAmountDue(BigDecimal weeklyAmountDue) {
		this.weeklyAmountDue = weeklyAmountDue;
	}

	public BigDecimal getBiweeklyAmountDue() {
		return biweeklyAmountDue;
	}

	public void setBiweeklyAmountDue(BigDecimal biweeklyAmountDue) {
		this.biweeklyAmountDue = biweeklyAmountDue;
	}

	public BigDecimal getSemiMonthlyAmountDue() {
		return semiMonthlyAmountDue;
	}

	public void setSemiMonthlyAmountDue(BigDecimal semiMonthlyAmountDue) {
		this.semiMonthlyAmountDue = semiMonthlyAmountDue;
	}

	public BigDecimal getMonthlyAmountDue() {
		return monthlyAmountDue;
	}

	public void setMonthlyAmountDue(BigDecimal monthlyAmountDue) {
		this.monthlyAmountDue = monthlyAmountDue;
	}

	public BigDecimal getAnnualAmountDue() {
		return annualAmountDue;
	}

	public void setAnnualAmountDue(BigDecimal annualAmountDue) {
		this.annualAmountDue = annualAmountDue;
	}

	public BigDecimal getPayWeeklyPeriodExemptAmount() {
		return payWeeklyPeriodExemptAmount;
	}

	public void setPayWeeklyPeriodExemptAmount(BigDecimal payWeeklyPeriodExemptAmount) {
		this.payWeeklyPeriodExemptAmount = payWeeklyPeriodExemptAmount;
	}

	public BigDecimal getPayBiweeklyPeriodExemptAmount() {
		return payBiweeklyPeriodExemptAmount;
	}

	public void setPayBiweeklyPeriodExemptAmount(BigDecimal payBiweeklyPeriodExemptAmount) {
		this.payBiweeklyPeriodExemptAmount = payBiweeklyPeriodExemptAmount;
	}

	public BigDecimal getPaySemiMonthlyPeriodExemptAmount() {
		return paySemiMonthlyPeriodExemptAmount;
	}

	public void setPaySemiMonthlyPeriodExemptAmount(BigDecimal paySemiMonthlyPeriodExemptAmount) {
		this.paySemiMonthlyPeriodExemptAmount = paySemiMonthlyPeriodExemptAmount;
	}

	public BigDecimal getPayMonthlyPeriodExemptAmount() {
		return payMonthlyPeriodExemptAmount;
	}

	public void setPayMonthlyPeriodExemptAmount(BigDecimal payMonthlyPeriodExemptAmount) {
		this.payMonthlyPeriodExemptAmount = payMonthlyPeriodExemptAmount;
	}

	public BigDecimal getPayAnnualPeriodExemptAmount() {
		return payAnnualPeriodExemptAmount;
	}

	public void setPayAnnualPeriodExemptAmount(BigDecimal payAnnualPeriodExemptAmount) {
		this.payAnnualPeriodExemptAmount = payAnnualPeriodExemptAmount;
	}

	public Integer getWeeklyMinimumWageMultiplier() {
		return weeklyMinimumWageMultiplier;
	}

	public void setWeeklyMinimumWageMultiplier(Integer weeklyMinimumWageMultiplier) {
		this.weeklyMinimumWageMultiplier = weeklyMinimumWageMultiplier;
	}

	public Integer getBiweeklyMinimumWageMultiplier() {
		return biweeklyMinimumWageMultiplier;
	}

	public void setBiweeklyMinimumWageMultiplier(Integer biweeklyMinimumWageMultiplier) {
		this.biweeklyMinimumWageMultiplier = biweeklyMinimumWageMultiplier;
	}

	public Integer getSemiMonthlyMinimumWageMultiplier() {
		return semiMonthlyMinimumWageMultiplier;
	}

	public void setSemiMonthlyMinimumWageMultiplier(Integer semiMonthlyMinimumWageMultiplier) {
		this.semiMonthlyMinimumWageMultiplier = semiMonthlyMinimumWageMultiplier;
	}

	public Integer getMonthlyMinimumWageMultiplier() {
		return monthlyMinimumWageMultiplier;
	}

	public void setMonthlyMinimumWageMultiplier(Integer monthlyMinimumWageMultiplier) {
		this.monthlyMinimumWageMultiplier = monthlyMinimumWageMultiplier;
	}

	public Integer getAnnualMinimumWageMultiplier() {
		return annualMinimumWageMultiplier;
	}

	public void setAnnualMinimumWageMultiplier(Integer annualMinimumWageMultiplier) {
		this.annualMinimumWageMultiplier = annualMinimumWageMultiplier;
	}

	
	
}