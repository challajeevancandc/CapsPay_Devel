package com.capspay.dto.eor;

import java.io.Serializable;
import java.util.Date;

/**
 * @author apuppala
 *
 */
public class PreInvoiceAuditDto implements Serializable {

	private static final long serialVersionUID = -4377385217653560545L;

	private Integer officeId;
	private String officeName;
	private String clientName;
	private Integer clientId;
	private String projectName;
	private Integer projectId;
	private Long invoiceGroupId;
	private String invoiceList;
	private String batchList;
	private String invoiceGroupStatus;
	private Date dueDate;
	private Date payDate;
	private Integer numberOfInvoices;
	private Integer numberOfTimecards;
	private Integer notes;
	private Integer updateCount;
	private Integer isAdjustment;
	private Integer updateUser;
	private Integer errors;
	private Integer warnings;
	private Integer isCheckReIssue;
	private String userId;
	
	private Integer showActive;
	private String bankNumber;
	private Integer fromCheckNumber;
	private Integer toCheckNumber;
	private Integer checksCount;
	private String netAmount;
	private Integer reportGroupId;
	private String invoiceTotal;
	private Integer isCheckNumbersAssigned;
	private Integer isChecksPrinted;
	private Integer isCheckReissue;
	private Integer isSentToAccounting;
	private Integer isOnHold;
	private Integer isExecutivePay;
	private String batchType;
	private String status;
	private Integer reportAuditId;
	private String projectIds;
	private String clientIds;
	
	private String errorMessage;
	private String exportDirectory;
	private Integer eorId;
	private String date; //payDateAsString
	
	public Integer getOfficeId() {
		return officeId;
	}

	public void setOfficeId(Integer officeId) {
		this.officeId = officeId;
	}

	public String getOfficeName() {
		return officeName;
	}

	public void setOfficeName(String officeName) {
		this.officeName = officeName;
	}

	public String getClientName() {
		return clientName;
	}

	public void setClientName(String clientName) {
		this.clientName = clientName;
	}

	public Integer getClientId() {
		return clientId;
	}

	public void setClientId(Integer clientId) {
		this.clientId = clientId;
	}

	public String getProjectName() {
		return projectName;
	}

	public void setProjectName(String projectName) {
		this.projectName = projectName;
	}

	public Integer getProjectId() {
		return projectId;
	}

	public void setProjectId(Integer projectId) {
		this.projectId = projectId;
	}

	public Integer getShowActive() {
		return showActive;
	}

	public void setShowActive(Integer showActive) {
		this.showActive = showActive;
	}

	public Long getInvoiceGroupId() {
		return invoiceGroupId;
	}

	public void setInvoiceGroupId(Long invoiceGroupId) {
		this.invoiceGroupId = invoiceGroupId;
	}

	public String getInvoiceList() {
		return invoiceList;
	}

	public void setInvoiceList(String invoiceList) {
		this.invoiceList = invoiceList;
	}

	public String getBatchList() {
		return batchList;
	}

	public void setBatchList(String batchList) {
		this.batchList = batchList;
	}

	public String getInvoiceGroupStatus() {
		return invoiceGroupStatus;
	}

	public void setInvoiceGroupStatus(String invoiceGroupStatus) {
		this.invoiceGroupStatus = invoiceGroupStatus;
	}

	public Date getDueDate() {
		return dueDate;
	}

	public void setDueDate(Date dueDate) {
		this.dueDate = dueDate;
	}

	public Date getPayDate() {
		return payDate;
	}

	public void setPayDate(Date payDate) {
		this.payDate = payDate;
	}

	public Integer getNumberOfInvoices() {
		return numberOfInvoices;
	}

	public void setNumberOfInvoices(Integer numberOfInvoices) {
		this.numberOfInvoices = numberOfInvoices;
	}

	public Integer getNumberOfTimecards() {
		return numberOfTimecards;
	}

	public void setNumberOfTimecards(Integer numberOfTimecards) {
		this.numberOfTimecards = numberOfTimecards;
	}

	public Integer getNotes() {
		return notes;
	}

	public void setNotes(Integer notes) {
		this.notes = notes;
	}

	public Integer getUpdateCount() {
		return updateCount;
	}

	public void setUpdateCount(Integer updateCount) {
		this.updateCount = updateCount;
	}

	public Integer getIsAdjustment() {
		return isAdjustment;
	}

	public void setIsAdjustment(Integer isAdjustment) {
		this.isAdjustment = isAdjustment;
	}

	public Integer getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Integer updateUser) {
		this.updateUser = updateUser;
	}

	public Integer getErrors() {
		return errors;
	}

	public void setErrors(Integer errors) {
		this.errors = errors;
	}

	public Integer getWarnings() {
		return warnings;
	}

	public void setWarnings(Integer warnings) {
		this.warnings = warnings;
	}

	public Integer getIsCheckReIssue() {
		return isCheckReIssue;
	}

	public void setIsCheckReIssue(Integer isCheckReIssue) {
		this.isCheckReIssue = isCheckReIssue;
	}

	public String getUserId() {
		return userId;
	}

	public void setUserId(String userId) {
		this.userId = userId;
	}

	public String getBankNumber() {
		return bankNumber;
	}

	public void setBankNumber(String bankNumber) {
		this.bankNumber = bankNumber;
	}

	public Integer getFromCheckNumber() {
		return fromCheckNumber;
	}

	public void setFromCheckNumber(Integer fromCheckNumber) {
		this.fromCheckNumber = fromCheckNumber;
	}

	public Integer getToCheckNumber() {
		return toCheckNumber;
	}

	public void setToCheckNumber(Integer toCheckNumber) {
		this.toCheckNumber = toCheckNumber;
	}

	public Integer getChecksCount() {
		return checksCount;
	}

	public void setChecksCount(Integer checksCount) {
		this.checksCount = checksCount;
	}

	public String getNetAmount() {
		return netAmount;
	}

	public void setNetAmount(String netAmount) {
		this.netAmount = netAmount;
	}

	public Integer getReportGroupId() {
		return reportGroupId;
	}

	public void setReportGroupId(Integer reportGroupId) {
		this.reportGroupId = reportGroupId;
	}

	public String getInvoiceTotal() {
		return invoiceTotal;
	}

	public void setInvoiceTotal(String invoiceTotal) {
		this.invoiceTotal = invoiceTotal;
	}

	public Integer getIsCheckNumbersAssigned() {
		return isCheckNumbersAssigned;
	}

	public void setIsCheckNumbersAssigned(Integer isCheckNumbersAssigned) {
		this.isCheckNumbersAssigned = isCheckNumbersAssigned;
	}

	public Integer getIsChecksPrinted() {
		return isChecksPrinted;
	}

	public void setIsChecksPrinted(Integer isChecksPrinted) {
		this.isChecksPrinted = isChecksPrinted;
	}

	public Integer getIsCheckReissue() {
		return isCheckReissue;
	}

	public void setIsCheckReissue(Integer isCheckReissue) {
		this.isCheckReissue = isCheckReissue;
	}

	public Integer getIsSentToAccounting() {
		return isSentToAccounting;
	}

	public void setIsSentToAccounting(Integer isSentToAccounting) {
		this.isSentToAccounting = isSentToAccounting;
	}

	public Integer getIsOnHold() {
		return isOnHold;
	}

	public void setIsOnHold(Integer isOnHold) {
		this.isOnHold = isOnHold;
	}

	public Integer getIsExecutivePay() {
		return isExecutivePay;
	}

	public void setIsExecutivePay(Integer isExecutivePay) {
		this.isExecutivePay = isExecutivePay;
	}

	public String getErrorMessage() {
		return errorMessage;
	}

	public void setErrorMessage(String errorMessage) {
		this.errorMessage = errorMessage;
	}

	public String getBatchType() {
		return batchType;
	}

	public void setBatchType(String batchType) {
		this.batchType = batchType;
	}

	public String getStatus() {
		return status;
	}

	public void setStatus(String status) {
		this.status = status;
	}

	public String getExportDirectory() {
		return exportDirectory;
	}

	public void setExportDirectory(String exportDirectory) {
		this.exportDirectory = exportDirectory;
	}

	public Integer getReportAuditId() {
		return reportAuditId;
	}

	public void setReportAuditId(Integer reportAuditId) {
		this.reportAuditId = reportAuditId;
	}

	public String getProjectIds() {
		return projectIds;
	}

	public void setProjectIds(String projectIds) {
		this.projectIds = projectIds;
	}

	public String getClientIds() {
		return clientIds;
	}

	public void setClientIds(String clientIds) {
		this.clientIds = clientIds;
	}

	public Integer getEorId() {
		return eorId;
	}

	public void setEorId(Integer eorId) {
		this.eorId = eorId;
	}

	public String getDate() {
		return date;
	}

	public void setDate(String date) {
		this.date = date;
	}
}
