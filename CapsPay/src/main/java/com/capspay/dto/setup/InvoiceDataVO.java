/**
 * 
 */
package com.capspay.dto.setup;

import java.math.BigDecimal;

/**
 * @author vyella
 *
 */
public class InvoiceDataVO {
	
	private Long invoiceGroupId;
	
	private String status;
	
	private String ddEffectiveDate;
	
	private Integer processState;
	
	private String bankNo;
	
	private Long fromCheckNum;
	
	private Long toCheckNum;
	
	private String invoiceRptName;
	
	private String batchEntryRptName;
	
	private String clientBatchEntryRptName;
	
	private String clientCoordinatorName;
	
	private BigDecimal invoiceTotal;
	
	private Integer isNetCalcError=0;
	
	private int errors;
	
	private Long batchId;
	private String userId;
	
	private Integer isInvoiceTotalMismatch=0;
	
	private String payDate;
	
	private String creditTerms;
	
	private int warnings;

	private Long isFinalized;
	private Long isSentToAccounting;
	private Long isCheckPrinted;
	private Long isReadyToPrint;
	private Long approvalStatus;

	private String checkPrintDate;
	
	public Long getInvoiceGroupId() {
		return invoiceGroupId;
	}

	public void setInvoiceGroupId(Long invoiceGroupId) {
		this.invoiceGroupId = invoiceGroupId;
	}

	public String getStatus() {
		return status;
	}

	public void setStatus(String status) {
		this.status = status;
	}

	public String getDdEffectiveDate() {
		return ddEffectiveDate;
	}

	public void setDdEffectiveDate(String ddEffectiveDate) {
		this.ddEffectiveDate = ddEffectiveDate;
	}

	public Integer getProcessState() {
		return processState;
	}

	public void setProcessState(Integer processState) {
		this.processState = processState;
	}

	public String getBankNo() {
		return bankNo;
	}

	public void setBankNo(String bankNo) {
		this.bankNo = bankNo;
	}

	public Long getFromCheckNum() {
		return fromCheckNum;
	}

	public void setFromCheckNum(Long fromCheckNum) {
		this.fromCheckNum = fromCheckNum;
	}

	public Long getToCheckNum() {
		return toCheckNum;
	}

	public void setToCheckNum(Long toCheckNum) {
		this.toCheckNum = toCheckNum;
	}

	public String getInvoiceRptName() {
		return invoiceRptName;
	}

	public void setInvoiceRptName(String invoiceRptName) {
		this.invoiceRptName = invoiceRptName;
	}

	public String getBatchEntryRptName() {
		return batchEntryRptName;
	}

	public void setBatchEntryRptName(String batchEntryRptName) {
		this.batchEntryRptName = batchEntryRptName;
	}

	public String getClientBatchEntryRptName() {
		return clientBatchEntryRptName;
	}

	public void setClientBatchEntryRptName(String clientBatchEntryRptName) {
		this.clientBatchEntryRptName = clientBatchEntryRptName;
	}

	public String getClientCoordinatorName() {
		return clientCoordinatorName;
	}

	public void setClientCoordinatorName(String clientCoordinatorName) {
		this.clientCoordinatorName = clientCoordinatorName;
	}

	public BigDecimal getInvoiceTotal() {
		return invoiceTotal;
	}

	public void setInvoiceTotal(BigDecimal invoiceTotal) {
		this.invoiceTotal = invoiceTotal;
	}

	public Integer getIsNetCalcError() {
		return isNetCalcError;
	}

	public void setIsNetCalcError(Integer isNetCalcError) {
		this.isNetCalcError = isNetCalcError;
	}

	public Integer getIsInvoiceTotalMismatch() {
		return isInvoiceTotalMismatch;
	}

	public void setIsInvoiceTotalMismatch(Integer isInvoiceTotalMismatch) {
		this.isInvoiceTotalMismatch = isInvoiceTotalMismatch;
	}

	public int getErrors() {
		return errors;
	}

	public void setErrors(int errors) {
		this.errors = errors;
	}

	public Long getBatchId() {
		return batchId;
	}

	public void setBatchId(Long batchId) {
		this.batchId = batchId;
	}
	
	public String getUserId() {
		return userId;
	}

	public void setUserId(String userId) {
		this.userId = userId;
	}

	public String getPayDate() {
		return payDate;
	}

	public void setPayDate(String payDate) {
		this.payDate = payDate;
	}

	public String getCreditTerms() {
		return creditTerms;
	}

	public void setCreditTerms(String creditTerms) {
		this.creditTerms = creditTerms;
	}

	public int getWarnings() {
		return warnings;
	}

	public void setWarnings(int warnings) {
		this.warnings = warnings;
	}

	public Long getIsFinalized() {
		return isFinalized;
	}

	public void setIsFinalized(Long isFinalized) {
		this.isFinalized = isFinalized;
	}

	public Long getIsSentToAccounting() {
		return isSentToAccounting;
	}

	public void setIsSentToAccounting(Long isSentToAccounting) {
		this.isSentToAccounting = isSentToAccounting;
	}

	public Long getIsCheckPrinted() {
		return isCheckPrinted;
	}

	public void setIsCheckPrinted(Long isCheckPrinted) {
		this.isCheckPrinted = isCheckPrinted;
	}

	public Long getIsReadyToPrint() {
		return isReadyToPrint;
	}

	public void setIsReadyToPrint(Long isReadyToPrint) {
		this.isReadyToPrint = isReadyToPrint;
	}

	public Long getApprovalStatus() {
		return approvalStatus;
	}

	public void setApprovalStatus(Long approvalStatus) {
		this.approvalStatus = approvalStatus;
	}

	public String getCheckPrintDate() {
		return checkPrintDate;
	}

	public void setCheckPrintDate(String checkPrintDate) {
		this.checkPrintDate = checkPrintDate;
	}
}
