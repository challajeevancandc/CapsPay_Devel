package com.capspay.dto.eor;

import java.io.Serializable;
import java.math.BigDecimal;

public class DirectDepositAutomationDto implements Serializable {

	private static final long serialVersionUID = -8085933707292857088L;

	private Long invoiceGroupId;
	private int invoiceId;
	private int bankId;
	private long batchId;
	private Integer checkNumber;
	private BigDecimal checkAmount;
	private String employeeName;
	private String ssn;
	private String amCustomerNumber;
	private int isSentToAccounting;
	private Integer eorId;
	private String effectiveDate;
	private int totalCount;
	private String generatedFileName;
	private int checkCount = 0;
	private BigDecimal totalChecksAmount;
	private String checkNumbersSentToBank;
	private String employeeBankRouteNumber;
	private String employeeBankAccountNumber;
	private String employerBankRouteNumber;
	private String bankName;
	private String corpName;
	
	public Long getInvoiceGroupId() {
		return invoiceGroupId;
	}

	public void setInvoiceGroupId(Long invoiceGroupId) {
		this.invoiceGroupId = invoiceGroupId;
	}

	public int getInvoiceId() {
		return invoiceId;
	}

	public void setInvoiceId(int invoiceId) {
		this.invoiceId = invoiceId;
	}

	public int getBankId() {
		return bankId;
	}

	public void setBankId(int bankId) {
		this.bankId = bankId;
	}

	public long getBatchId() {
		return batchId;
	}

	public void setBatchId(long batchId) {
		this.batchId = batchId;
	}

	public Integer getCheckNumber() {
		return checkNumber;
	}

	public void setCheckNumber(Integer checkNumber) {
		this.checkNumber = checkNumber;
	}

	public BigDecimal getCheckAmount() {
		return checkAmount;
	}

	public void setCheckAmount(BigDecimal checkAmount) {
		this.checkAmount = checkAmount;
	}

	public String getEmployeeName() {
		return employeeName;
	}

	public void setEmployeeName(String employeeName) {
		this.employeeName = employeeName;
	}

	public String getSsn() {
		return ssn;
	}

	public void setSsn(String ssn) {
		this.ssn = ssn;
	}

	public String getAmCustomerNumber() {
		return amCustomerNumber;
	}

	public void setAmCustomerNumber(String amCustomerNumber) {
		this.amCustomerNumber = amCustomerNumber;
	}

	public int getIsSentToAccounting() {
		return isSentToAccounting;
	}

	public void setIsSentToAccounting(int isSentToAccounting) {
		this.isSentToAccounting = isSentToAccounting;
	}

	public Integer getEorId() {
		return eorId;
	}

	public void setEorId(Integer eorId) {
		this.eorId = eorId;
	}

	public String getEffectiveDate() {
		return effectiveDate;
	}

	public void setEffectiveDate(String effectiveDate) {
		this.effectiveDate = effectiveDate;
	}

	public int getTotalCount() {
		return totalCount;
	}

	public void setTotalCount(int totalCount) {
		this.totalCount = totalCount;
	}

	public String getGeneratedFileName() {
		return generatedFileName;
	}

	public void setGeneratedFileName(String generatedFileName) {
		this.generatedFileName = generatedFileName;
	}

	public int getCheckCount() {
		return checkCount;
	}

	public void setCheckCount(int checkCount) {
		this.checkCount = checkCount;
	}

	public BigDecimal getTotalChecksAmount() {
		return totalChecksAmount;
	}

	public void setTotalChecksAmount(BigDecimal totalChecksAmount) {
		this.totalChecksAmount = totalChecksAmount;
	}

	public String getCheckNumbersSentToBank() {
		return checkNumbersSentToBank;
	}

	public void setCheckNumbersSentToBank(String checkNumbersSentToBank) {
		this.checkNumbersSentToBank = checkNumbersSentToBank;
	}

	public String getEmployeeBankRouteNumber() {
		return employeeBankRouteNumber;
	}

	public void setEmployeeBankRouteNumber(String employeeBankRouteNumber) {
		this.employeeBankRouteNumber = employeeBankRouteNumber;
	}

	public String getEmployeeBankAccountNumber() {
		return employeeBankAccountNumber;
	}

	public void setEmployeeBankAccountNumber(String employeeBankAccountNumber) {
		this.employeeBankAccountNumber = employeeBankAccountNumber;
	}

	public String getEmployerBankRouteNumber() {
		return employerBankRouteNumber;
	}

	public void setEmployerBankRouteNumber(String employerBankRouteNumber) {
		this.employerBankRouteNumber = employerBankRouteNumber;
	}

	public String getBankName() {
		return bankName;
	}

	public void setBankName(String bankName) {
		this.bankName = bankName;
	}

	public String getCorpName() {
		return corpName;
	}

	public void setCorpName(String corpName) {
		this.corpName = corpName;
	}

}
