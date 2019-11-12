package com.capspay.model.eor;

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
@Table(name = "Eo_Eor_Employee_Garnishment")
public class EorEmployeeGarnishment implements Serializable {

	private static final long serialVersionUID = 6078845441569624640L;

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Eor_Employee_Garnishment_Id")
	private Integer eorEmployeeGarnishmentId;
	
	@Column(name = "Eor_Employee_Id")
	private Integer eorEmployeeId;
	
	@Column(name = "Pr_Vendor_Id")
	private Integer vendorId;
	
	@Column(name = "Priority")
	private Integer priority;
	
	@Column(name = "Effective_Date")
	private String effectiveDate;
	
	@Column(name = "Expiry_Date")
	private String expiryDate;
	
	@Column(name = "Garnishment_Type_Id")
	private Integer garnishmentTypeId;
	
	@Column(name = "Identifier")
	private String identifier;
	
	@Column(name = "Account_Number")
	private String accountNumber;
	
	@Column(name = "Pay_Period_Amt")
	private BigDecimal payPeriodAmount;
	
	@Column(name = "Doc_Id")
	private String docId;
	
	@Column(name = "Inactive_Reason")
	private String inactiveReason;
	
	@Column(name = "Amt_Due")
	private BigDecimal amountDue;
	
	@Column(name = "Final_Amt")
	private BigDecimal finalAmount;
	
	@Column(name = "Starting_Balance")
	private BigDecimal startingBalance;
	
	@Column(name = "Pay_Period_Exempt_Amt")
	private BigDecimal payPeriodExemptAmount;
	
	@Column(name = "Pay_Cycle")
	private String payCycle;
	
	@Column(name = "Addl_Standard_Deduction")
	private Integer addlStandardDeduction;
	
	@Column(name = "Filing_Status")
	private String filingStatus;
	
	@Column(name = "Received_668D")
	private String received668D;
	
	@Column(name = "State")
	private String state;
	
	@Column(name = "Order_Identifier")
	private String orderIdentifier;
	
	@Column(name = "Case_Identifier")
	private String caseIdentifier;
	
	@Column(name = "Ccpa_Max")
	private BigDecimal ccpaMax;
	
	@Column(name = "Exempt_Pct")
	private BigDecimal exemptPercent;
	
	@Column(name = "Initial_Amt")
	private BigDecimal initialAmount;
	
	@Column(name = "Multiple_Orders")
	private String multipleOrders;
	
	@Column(name = "Lump_Sum_Pmt")
	private BigDecimal lumpSumPmt;
	
	@Column(name = "Exclude_S125")
	private Integer excludeS125;
	
	@Column(name = "Is_Exclude_401K")
	private Integer isExclude401K;
	
	@Column(name = "Max_Period_Pct")
	private BigDecimal maxPeriodPercent;
	
	@Column(name = "Max_Order_Pct")
	private BigDecimal maxOrderPercent;
	
	@Column(name = "Is_Min_Wage_X30")
	private Integer isMinimumWageX30;
	
	@Column(name = "Min_Wage_Multiplier")
	private Integer minimumWageMultiplier;
	
	@Column(name = "Credit_Amt")
	private BigDecimal creditAmount;
	
	@Column(name = "Credit_Garnishment_Type_Id")
	private Integer creditGarnishmentTypeId;
	
	@Column(name = "Is_Active")
	private Integer isActive;
	
	@Column(name = "Is_Deleted")
	private Integer deleted;
	
	@Column(name = "Update_Count")
	private Integer updateCount;
	
	@Column(name = "Updated_On")
	private Date updateDatetime;
	
	@Column(name = "Created_On", updatable = false)
	private Date createDatetime;
	
	@Column(name = "Updated_By")
	private Integer updateUser;

	@Column(name = "Employee_Ganishment_Description")
	private String employeeGanishmentDescription;
	
	@Column(name = "FIPS_Code")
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

	public BigDecimal getPayPeriodAmount() {
		return payPeriodAmount;
	}

	public void setPayPeriodAmount(BigDecimal payPeriodAmount) {
		this.payPeriodAmount = payPeriodAmount;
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

	public BigDecimal getPayPeriodExemptAmount() {
		return payPeriodExemptAmount;
	}

	public void setPayPeriodExemptAmount(BigDecimal payPeriodExemptAmount) {
		this.payPeriodExemptAmount = payPeriodExemptAmount;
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

	public Integer getMinimumWageMultiplier() {
		return minimumWageMultiplier;
	}

	public void setMinimumWageMultiplier(Integer minimumWageMultiplier) {
		this.minimumWageMultiplier = minimumWageMultiplier;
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

	public String getFipsCode() {
		return fipsCode;
	}

	public void setFipsCode(String fipsCode) {
		this.fipsCode = fipsCode;
	}

}
