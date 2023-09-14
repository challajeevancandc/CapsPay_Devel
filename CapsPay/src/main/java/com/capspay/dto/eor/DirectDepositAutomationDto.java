package com.capspay.dto.eor;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.List;

public class DirectDepositAutomationDto implements Serializable {

	private static final long serialVersionUID = -8085933707292857088L;

	private Long invoiceGroupId;
	private String invoiceIds;
	private int bankId;
	private String batchIds;
	private Integer checkNumber;
	private BigDecimal checkAmount;
	private String employeeName;
	private String empName;
	private String ssn;
	private String amCustomerNumber;
	private int isSentToAccounting;
	private Integer eorId;
	private String effectiveDate;
	private int totalCount;
	private String generatedFileName;
	private int checkCount = 0;
	private BigDecimal totalChecksAmount;
	private String employeeBankRouteNumber;
	private String employeeBankAccountNumber;
	private String employerBankRouteNumber;
	private String bankName;
	private String corpName;
	private String achFileHeaderRecordType;
	private String achFileHeaderImmediateDestination; 
	private String achFileHeaderImmediateOrigin;
	private String achFileHeaderImmediateOriginName;
	private String achFileHeaderImmediateDestinationName; 
	private String achBatchHeaderRecordType;
	private String achBatchHeaderServiceClassCode;
	private String achBatchHeaderCompanyName;
	private String achBatchHeaderDiscretionaryData;
	private String achBatchHeaderCompanyId;
	private String achBatchHeaderCompanyEntryDescription;
	private String achBatchHeaderImmediateOriginDfi;
	private String employeeTransactionCode;
	private String employerTransactionCode;
	private String achEntryDetailRecordType;
	private String achBatchHeaderStandardEntryClassCode;
	private String achFileHeaderPriorityCode;
	private String achBatchControlRecordType;
	private String achBatchControlServiceClassCode;
	private String achFileControlRecordType;
	private String employerBankAccountNumber;
	private String checkDate;
	private int batchNumber;
	private Long psPaymentId;
	private String errorMessage;
	private String ddEffectiveDate;
	private String unmaskedSSN;
	private Long size;
	
	private List<PaymentRecordUpdateDto> checkNumbers = new ArrayList<PaymentRecordUpdateDto>();;
	
	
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

	public int getBankId() {
		return bankId;
	}

	public void setBankId(int bankId) {
		this.bankId = bankId;
	}

	public String getBatchIds() {
		return batchIds;
	}

	public void setBatchIds(String batchIds) {
		this.batchIds = batchIds;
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

	public String getAchFileHeaderRecordType() {
		return achFileHeaderRecordType;
	}

	public void setAchFileHeaderRecordType(String achFileHeaderRecordType) {
		this.achFileHeaderRecordType = achFileHeaderRecordType;
	}

	public String getAchFileHeaderImmediateDestination() {
		return achFileHeaderImmediateDestination;
	}

	public void setAchFileHeaderImmediateDestination(String achFileHeaderImmediateDestination) {
		this.achFileHeaderImmediateDestination = achFileHeaderImmediateDestination;
	}

	public String getAchFileHeaderImmediateOrigin() {
		return achFileHeaderImmediateOrigin;
	}

	public void setAchFileHeaderImmediateOrigin(String achFileHeaderImmediateOrigin) {
		this.achFileHeaderImmediateOrigin = achFileHeaderImmediateOrigin;
	}

	public String getAchFileHeaderImmediateOriginName() {
		return achFileHeaderImmediateOriginName;
	}

	public void setAchFileHeaderImmediateOriginName(String achFileHeaderImmediateOriginName) {
		this.achFileHeaderImmediateOriginName = achFileHeaderImmediateOriginName;
	}

	public String getAchFileHeaderImmediateDestinationName() {
		return achFileHeaderImmediateDestinationName;
	}

	public void setAchFileHeaderImmediateDestinationName(String achFileHeaderImmediateDestinationName) {
		this.achFileHeaderImmediateDestinationName = achFileHeaderImmediateDestinationName;
	}

	public String getAchBatchHeaderRecordType() {
		return achBatchHeaderRecordType;
	}

	public void setAchBatchHeaderRecordType(String achBatchHeaderRecordType) {
		this.achBatchHeaderRecordType = achBatchHeaderRecordType;
	}

	public String getAchBatchHeaderServiceClassCode() {
		return achBatchHeaderServiceClassCode;
	}

	public void setAchBatchHeaderServiceClassCode(String achBatchHeaderServiceClassCode) {
		this.achBatchHeaderServiceClassCode = achBatchHeaderServiceClassCode;
	}

	public String getAchBatchHeaderCompanyName() {
		return achBatchHeaderCompanyName;
	}

	public void setAchBatchHeaderCompanyName(String achBatchHeaderCompanyName) {
		this.achBatchHeaderCompanyName = achBatchHeaderCompanyName;
	}

	public String getAchBatchHeaderDiscretionaryData() {
		return achBatchHeaderDiscretionaryData;
	}

	public void setAchBatchHeaderDiscretionaryData(String achBatchHeaderDiscretionaryData) {
		this.achBatchHeaderDiscretionaryData = achBatchHeaderDiscretionaryData;
	}

	public String getAchBatchHeaderCompanyId() {
		return achBatchHeaderCompanyId;
	}

	public void setAchBatchHeaderCompanyId(String achBatchHeaderCompanyId) {
		this.achBatchHeaderCompanyId = achBatchHeaderCompanyId;
	}

	public String getAchBatchHeaderCompanyEntryDescription() {
		return achBatchHeaderCompanyEntryDescription;
	}

	public void setAchBatchHeaderCompanyEntryDescription(String achBatchHeaderCompanyEntryDescription) {
		this.achBatchHeaderCompanyEntryDescription = achBatchHeaderCompanyEntryDescription;
	}

	public String getAchBatchHeaderImmediateOriginDfi() {
		return achBatchHeaderImmediateOriginDfi;
	}

	public void setAchBatchHeaderImmediateOriginDfi(String achBatchHeaderImmediateOriginDfi) {
		this.achBatchHeaderImmediateOriginDfi = achBatchHeaderImmediateOriginDfi;
	}

	public String getEmployeeTransactionCode() {
		return employeeTransactionCode;
	}

	public void setEmployeeTransactionCode(String employeeTransactionCode) {
		this.employeeTransactionCode = employeeTransactionCode;
	}

	public String getEmployerTransactionCode() {
		return employerTransactionCode;
	}

	public void setEmployerTransactionCode(String employerTransactionCode) {
		this.employerTransactionCode = employerTransactionCode;
	}

	public String getAchEntryDetailRecordType() {
		return achEntryDetailRecordType;
	}

	public void setAchEntryDetailRecordType(String achEntryDetailRecordType) {
		this.achEntryDetailRecordType = achEntryDetailRecordType;
	}

	public String getAchBatchHeaderStandardEntryClassCode() {
		return achBatchHeaderStandardEntryClassCode;
	}

	public void setAchBatchHeaderStandardEntryClassCode(String achBatchHeaderStandardEntryClassCode) {
		this.achBatchHeaderStandardEntryClassCode = achBatchHeaderStandardEntryClassCode;
	}

	public String getAchFileHeaderPriorityCode() {
		return achFileHeaderPriorityCode;
	}

	public void setAchFileHeaderPriorityCode(String achFileHeaderPriorityCode) {
		this.achFileHeaderPriorityCode = achFileHeaderPriorityCode;
	}

	public List<PaymentRecordUpdateDto> getCheckNumbers() {
		return checkNumbers;
	}

	public void setCheckNumbers(List<PaymentRecordUpdateDto> checkNumbers) {
		this.checkNumbers = checkNumbers;
	}

	public String getAchBatchControlRecordType() {
		return achBatchControlRecordType;
	}

	public void setAchBatchControlRecordType(String achBatchControlRecordType) {
		this.achBatchControlRecordType = achBatchControlRecordType;
	}

	public String getAchBatchControlServiceClassCode() {
		return achBatchControlServiceClassCode;
	}

	public void setAchBatchControlServiceClassCode(
			String achBatchControlServiceClassCode) {
		this.achBatchControlServiceClassCode = achBatchControlServiceClassCode;
	}

	public String getAchFileControlRecordType() {
		return achFileControlRecordType;
	}

	public void setAchFileControlRecordType(String achFileControlRecordType) {
		this.achFileControlRecordType = achFileControlRecordType;
	}

	public String getEmployerBankAccountNumber() {
		return employerBankAccountNumber;
	}

	public void setEmployerBankAccountNumber(String employerBankAccountNumber) {
		this.employerBankAccountNumber = employerBankAccountNumber;
	}

	public String getCheckDate() {
		return checkDate;
	}

	public void setCheckDate(String checkDate) {
		this.checkDate = checkDate;
	}

	public int getBatchNumber() {
		return batchNumber;
	}

	public void setBatchNumber(int batchNumber) {
		this.batchNumber = batchNumber;
	}

	public Long getPsPaymentId() {
		return psPaymentId;
	}

	public void setPsPaymentId(Long psPaymentId) {
		this.psPaymentId = psPaymentId;
	}

	public String getErrorMessage() {
		return errorMessage;
	}

	public void setErrorMessage(String errorMessage) {
		this.errorMessage = errorMessage;
	}

	public String getDdEffectiveDate() {
		return ddEffectiveDate;
	}

	public void setDdEffectiveDate(String ddEffectiveDate) {
		this.ddEffectiveDate = ddEffectiveDate;
	}

	public String getUnmaskedSSN() {
		return unmaskedSSN;
	}

	public void setUnmaskedSSN(String unmaskedSSN) {
		this.unmaskedSSN = unmaskedSSN;
	}

	public Long getSize() {
		return size;
	}

	public void setSize(Long size) {
		this.size = size;
	}
	
}
