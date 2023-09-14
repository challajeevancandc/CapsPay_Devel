package com.capspay.dto.eor;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.Date;
import java.util.List;

public class PositivePayAutomationFileDto implements Serializable {

	private static final long serialVersionUID = -7030571542470106158L;

	private String employeeBankAccountNumber;
	private String employeeBankRouteNumber;
	private Integer checkNumber;
	private BigDecimal checkAmount;
	private Date checkDate;
	private String paymentTypeIndication;
	private String payee;
	private String bankName;
	private String corpName;
	private Long invoiceGroupId;
	private String invoiceIds;
	private String employeeName;
	private String empName;
	private String ssn;
	private BigDecimal totalChecksAmount;
	private String checkNumbersSentToBank;
	private String generatedFileName;
	private int checkCount = 0;
	private int totalCount;
	private Integer eorId;
	private String employerBankAccountNumber;
	private Long psPaymentId;
	private List<PaymentRecordUpdateDto> checkNumbers = new ArrayList<PaymentRecordUpdateDto>();
	private Long size;

	public String getEmployeeBankAccountNumber() {
		return employeeBankAccountNumber;
	}

	public void setEmployeeBankAccountNumber(String employeeBankAccountNumber) {
		this.employeeBankAccountNumber = employeeBankAccountNumber;
	}

	public String getEmployeeBankRouteNumber() {
		return employeeBankRouteNumber;
	}

	public void setEmployeeBankRouteNumber(String employeeBankRouteNumber) {
		this.employeeBankRouteNumber = employeeBankRouteNumber;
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

	public Date getCheckDate() {
		return checkDate;
	}

	public void setCheckDate(Date checkDate) {
		this.checkDate = checkDate;
	}

	public String getPaymentTypeIndication() {
		return paymentTypeIndication;
	}

	public void setPaymentTypeIndication(String paymentTypeIndication) {
		this.paymentTypeIndication = paymentTypeIndication;
	}

	public String getPayee() {
		return payee;
	}

	public void setPayee(String payee) {
		this.payee = payee;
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

	public Long getInvoiceGroupId() {
		return invoiceGroupId;
	}

	public void setInvoiceGroupId(Long invoiceGroupId) {
		this.invoiceGroupId = invoiceGroupId;
	}

	public String getInvoiceIds() {
		return invoiceIds;
	}

	public void setInvoiceIds(String invoiceIds) {
		this.invoiceIds = invoiceIds;
	}

	public String getEmployeeName() {
		return employeeName;
	}

	public void setEmployeeName(String employeeName) {
		this.employeeName = employeeName;
	}

	public String getEmpName() {
		return empName;
	}

	public void setEmpName(String empName) {
		this.empName = empName;
	}

	public String getSsn() {
		return ssn;
	}

	public void setSsn(String ssn) {
		this.ssn = ssn;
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

	public int getTotalCount() {
		return totalCount;
	}

	public void setTotalCount(int totalCount) {
		this.totalCount = totalCount;
	}

	public Integer getEorId() {
		return eorId;
	}

	public void setEorId(Integer eorId) {
		this.eorId = eorId;
	}

	public String getEmployerBankAccountNumber() {
		return employerBankAccountNumber;
	}

	public void setEmployerBankAccountNumber(String employerBankAccountNumber) {
		this.employerBankAccountNumber = employerBankAccountNumber;
	}

	public List<PaymentRecordUpdateDto> getCheckNumbers() {
		return checkNumbers;
	}

	public void setCheckNumbers(List<PaymentRecordUpdateDto> checkNumbers) {
		this.checkNumbers = checkNumbers;
	}

	public Long getPsPaymentId() {
		return psPaymentId;
	}

	public void setPsPaymentId(Long psPaymentId) {
		this.psPaymentId = psPaymentId;
	}

	public Long getSize() {
		return size;
	}

	public void setSize(Long size) {
		this.size = size;
	}

	

}
