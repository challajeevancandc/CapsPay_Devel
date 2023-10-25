package com.capspay.dto.eor;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.Date;
import java.util.List;

import com.capspay.utils.UploadTypeEnum;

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
	private String payDate;
	private int numberOfInvoices;
	private int numberOfTimecards;
	private int notes;
	private int updateCount;
	private int isAdjustment;
	private int updateUser;
	private int errors;
	private int warnings;
	private int isCheckReIssue;
	private String userId;

	private int showActive;
	private String bankNumber;
	private Integer fromCheckNumber;
	private Integer toCheckNumber;
	private int checksCount;
	private BigDecimal netAmount;
	private Integer reportGroupId;
	private BigDecimal invoiceTotal;
	private int isCheckNumbersAssigned;
	private int isChecksPrinted;
	private int isCheckReissue;
	private int isSentToAccounting;
	private int isOnHold;
	private int isExecutivePay;
	private int isFinalized;
	private String batchType;
	private String status;
	private Integer reportAuditId;
	private String projectIds;
	private String clientIds;
	private Integer hasOutstandingBalance;

	private String errorMessage;
	private String exportDirectory;
	private Integer eorId;
	private String date; // payDateAsString
	
	private int totalCount;	
	
	// ACH
	private int isAchDebit;
	private String achDebitDate;
	private int isAchDebitApproved;
	private Date achDebitApprovedDate;
	private int achDebitApprovedBy;
	private int isCodAchClient;
	private String achDebitApprovedByUser;
	private int achDebitNotes;
	
	private String datePrinted;
	private String timePrinted;
	
	private String creditTerms;
	private String ddEffectiveDate;
	private Integer isInvoiceLockedForACHDebit;
	private String amcustomerNumber;
	private Integer projectOrgId;
	private String fileRefId;
	private Integer clientOrgId;
	private Integer clientParentOrgId;
	private Integer clientParentId;
	private String jobId;
	private boolean isAutomated;
	private List<String> errorList;
	private String invoiceRpName;
	private String clientBatchEntryRpName;
	private String batchEntryRpName;
	private int isSubmitReport = 0;
	private Long invoiceNumber;
	private Integer isFMSFileRefidExist;
	private String checkDate;
	private int processState;
	private boolean isPensionAdjustment;
	private String costCodeRpName;
	private String costCodeRpFormat;
	private UploadTypeEnum type;
	private String approvalStatus;
	private String checkPrintDate;
	private String isAutoMode;
	private Long batchId;
	private String invoiceRptName;
	private String clientBatchEntryRptName;
	private String batchEntryRptName;
	private String invoiceGroups;
	private String invoiceDate;
	private Integer isReadyToPrint;
	private Integer bankId;
	private String clientCoordinatorName;
	private String batchListType;
	private String rpName;
	private Long reportId;
	private String batchEntryFileRefId;
	private String costCodeFileRefId;
	private Integer isNetCalcError=0;
	private Integer isInvoiceTotalMismatch=0;
	private Integer isGtnContinuation;
	private String parentClientName;
	
	public String getParentClientName() {
		return parentClientName;
	}

	public void setParentClientName(String parentClientName) {
		this.parentClientName = parentClientName;
	}

	public String getParentClientId() {
		return parentClientId;
	}

	public void setParentClientId(String parentClientId) {
		this.parentClientId = parentClientId;
	}

	private String parentClientId;
	
	public String getBatchListType() {
		return batchListType;
	}

	public void setBatchListType(String batchListType) {
		this.batchListType = batchListType;
	}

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

	public String getPayDate() {
		return payDate;
	}

	public void setPayDate(String payDate) {
		this.payDate = payDate;
	}

	public int getNumberOfInvoices() {
		return numberOfInvoices;
	}

	public void setNumberOfInvoices(int numberOfInvoices) {
		this.numberOfInvoices = numberOfInvoices;
	}

	public int getNumberOfTimecards() {
		return numberOfTimecards;
	}

	public void setNumberOfTimecards(int numberOfTimecards) {
		this.numberOfTimecards = numberOfTimecards;
	}

	public int getNotes() {
		return notes;
	}

	public void setNotes(int notes) {
		this.notes = notes;
	}

	public int getUpdateCount() {
		return updateCount;
	}

	public void setUpdateCount(int updateCount) {
		this.updateCount = updateCount;
	}

	public int getIsAdjustment() {
		return isAdjustment;
	}

	public void setIsAdjustment(int isAdjustment) {
		this.isAdjustment = isAdjustment;
	}

	public int getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(int updateUser) {
		this.updateUser = updateUser;
	}

	public int getErrors() {
		return errors;
	}

	public void setErrors(int errors) {
		this.errors = errors;
	}

	public int getWarnings() {
		return warnings;
	}

	public void setWarnings(int warnings) {
		this.warnings = warnings;
	}

	public int getIsCheckReIssue() {
		return isCheckReIssue;
	}

	public void setIsCheckReIssue(int isCheckReIssue) {
		this.isCheckReIssue = isCheckReIssue;
	}

	public String getUserId() {
		return userId;
	}

	public void setUserId(String userId) {
		this.userId = userId;
	}

	public int getShowActive() {
		return showActive;
	}

	public void setShowActive(int showActive) {
		this.showActive = showActive;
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

	public int getChecksCount() {
		return checksCount;
	}

	public void setChecksCount(int checksCount) {
		this.checksCount = checksCount;
	}

	public BigDecimal getNetAmount() {
		return netAmount;
	}

	public void setNetAmount(BigDecimal netAmount) {
		this.netAmount = netAmount;
	}

	public Integer getReportGroupId() {
		return reportGroupId;
	}

	public void setReportGroupId(Integer reportGroupId) {
		this.reportGroupId = reportGroupId;
	}

	public BigDecimal getInvoiceTotal() {
		return invoiceTotal;
	}

	public void setInvoiceTotal(BigDecimal invoiceTotal) {
		this.invoiceTotal = invoiceTotal;
	}

	public int getIsCheckNumbersAssigned() {
		return isCheckNumbersAssigned;
	}

	public void setIsCheckNumbersAssigned(int isCheckNumbersAssigned) {
		this.isCheckNumbersAssigned = isCheckNumbersAssigned;
	}

	public int getIsChecksPrinted() {
		return isChecksPrinted;
	}

	public void setIsChecksPrinted(int isChecksPrinted) {
		this.isChecksPrinted = isChecksPrinted;
	}

	public int getIsCheckReissue() {
		return isCheckReissue;
	}

	public void setIsCheckReissue(int isCheckReissue) {
		this.isCheckReissue = isCheckReissue;
	}

	public int getIsSentToAccounting() {
		return isSentToAccounting;
	}

	public void setIsSentToAccounting(int isSentToAccounting) {
		this.isSentToAccounting = isSentToAccounting;
	}

	public int getIsOnHold() {
		return isOnHold;
	}

	public void setIsOnHold(int isOnHold) {
		this.isOnHold = isOnHold;
	}

	public int getIsExecutivePay() {
		return isExecutivePay;
	}

	public void setIsExecutivePay(int isExecutivePay) {
		this.isExecutivePay = isExecutivePay;
	}

	public int getIsFinalized() {
		return isFinalized;
	}

	public void setIsFinalized(int isFinalized) {
		this.isFinalized = isFinalized;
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

	public Integer getHasOutstandingBalance() {
		return hasOutstandingBalance;
	}

	public void setHasOutstandingBalance(Integer hasOutstandingBalance) {
		this.hasOutstandingBalance = hasOutstandingBalance;
	}

	public String getErrorMessage() {
		return errorMessage;
	}

	public void setErrorMessage(String errorMessage) {
		this.errorMessage = errorMessage;
	}

	public String getExportDirectory() {
		return exportDirectory;
	}

	public void setExportDirectory(String exportDirectory) {
		this.exportDirectory = exportDirectory;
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

	public int getTotalCount() {
		return totalCount;
	}

	public void setTotalCount(int totalCount) {
		this.totalCount = totalCount;
	}

	public int getIsAchDebit() {
		return isAchDebit;
	}

	public void setIsAchDebit(int isAchDebit) {
		this.isAchDebit = isAchDebit;
	}

	public int getIsAchDebitApproved() {
		return isAchDebitApproved;
	}

	public void setIsAchDebitApproved(int isAchDebitApproved) {
		this.isAchDebitApproved = isAchDebitApproved;
	}

	public Date getAchDebitApprovedDate() {
		return achDebitApprovedDate;
	}

	public void setAchDebitApprovedDate(Date achDebitApprovedDate) {
		this.achDebitApprovedDate = achDebitApprovedDate;
	}

	public int getAchDebitApprovedBy() {
		return achDebitApprovedBy;
	}

	public void setAchDebitApprovedBy(int achDebitApprovedBy) {
		this.achDebitApprovedBy = achDebitApprovedBy;
	}

	public int getIsCodAchClient() {
		return isCodAchClient;
	}

	public void setIsCodAchClient(int isCodAchClient) {
		this.isCodAchClient = isCodAchClient;
	}

	public String getAchDebitApprovedByUser() {
		return achDebitApprovedByUser;
	}

	public void setAchDebitApprovedByUser(String achDebitApprovedByUser) {
		this.achDebitApprovedByUser = achDebitApprovedByUser;
	}

	public int getAchDebitNotes() {
		return achDebitNotes;
	}

	public void setAchDebitNotes(int achDebitNotes) {
		this.achDebitNotes = achDebitNotes;
	}

	public String getDatePrinted() {
		return datePrinted;
	}

	public void setDatePrinted(String datePrinted) {
		this.datePrinted = datePrinted;
	}

	public String getTimePrinted() {
		return timePrinted;
	}

	public void setTimePrinted(String timePrinted) {
		this.timePrinted = timePrinted;
	}

	public String getCreditTerms() {
		return creditTerms;
	}

	public void setCreditTerms(String creditTerms) {
		this.creditTerms = creditTerms;
	}

	public String getDdEffectiveDate() {
		return ddEffectiveDate;
	}

	public void setDdEffectiveDate(String ddEffectiveDate) {
		this.ddEffectiveDate = ddEffectiveDate;
	}

	public Integer getIsInvoiceLockedForACHDebit() {
		return isInvoiceLockedForACHDebit;
	}

	public void setIsInvoiceLockedForACHDebit(Integer isInvoiceLockedForACHDebit) {
		this.isInvoiceLockedForACHDebit = isInvoiceLockedForACHDebit;
	}

	public String getAchDebitDate() {
		return achDebitDate;
	}

	public void setAchDebitDate(String achDebitDate) {
		this.achDebitDate = achDebitDate;
	}

	public String getAmcustomerNumber() {
		return amcustomerNumber;
	}

	public void setAmcustomerNumber(String amcustomerNumber) {
		this.amcustomerNumber = amcustomerNumber;
	}

	public Integer getProjectOrgId() {
		return projectOrgId;
	}

	public void setProjectOrgId(Integer projectOrgId) {
		this.projectOrgId = projectOrgId;
	}

	public String getFileRefId() {
		return fileRefId;
	}

	public void setFileRefId(String fileRefId) {
		this.fileRefId = fileRefId;
	}

	public Integer getClientOrgId() {
		return clientOrgId;
	}

	public void setClientOrgId(Integer clientOrgId) {
		this.clientOrgId = clientOrgId;
	}

	public Integer getClientParentOrgId() {
		return clientParentOrgId;
	}

	public void setClientParentOrgId(Integer clientParentOrgId) {
		this.clientParentOrgId = clientParentOrgId;
	}

	public Integer getClientParentId() {
		return clientParentId;
	}

	public void setClientParentId(Integer clientParentId) {
		this.clientParentId = clientParentId;
	}

	public String getJobId() {
		return jobId;
	}

	public void setJobId(String jobId) {
		this.jobId = jobId;
	}

	public boolean isAutomated() {
		return isAutomated;
	}

	public void setAutomated(boolean isAutomated) {
		this.isAutomated = isAutomated;
	}

	public List<String> getErrorList() {
		return errorList;
	}

	public void setErrorList(List<String> errorList) {
		this.errorList = errorList;
	}

	public String getInvoiceRpName() {
		return invoiceRpName;
	}

	public void setInvoiceRpName(String invoiceRpName) {
		this.invoiceRpName = invoiceRpName;
	}

	public String getClientBatchEntryRpName() {
		return clientBatchEntryRpName;
	}

	public void setClientBatchEntryRpName(String clientBatchEntryRpName) {
		this.clientBatchEntryRpName = clientBatchEntryRpName;
	}

	public String getBatchEntryRpName() {
		return batchEntryRpName;
	}

	public void setBatchEntryRpName(String batchEntryRpName) {
		this.batchEntryRpName = batchEntryRpName;
	}

	public int getIsSubmitReport() {
		return isSubmitReport;
	}

	public void setIsSubmitReport(int isSubmitReport) {
		this.isSubmitReport = isSubmitReport;
	}

	public Long getInvoiceNumber() {
		return invoiceNumber;
	}

	public void setInvoiceNumber(Long invoiceNumber) {
		this.invoiceNumber = invoiceNumber;
	}

	public Integer getIsFMSFileRefidExist() {
		return isFMSFileRefidExist;
	}

	public void setIsFMSFileRefidExist(Integer isFMSFileRefidExist) {
		this.isFMSFileRefidExist = isFMSFileRefidExist;
	}	
	
	public String getCheckDate() {
		return checkDate;
	}

	public void setCheckDate(String checkDate) {
		this.checkDate = checkDate;
	}
	public int getProcessState() {
		return processState;
	}

	public void setProcessState(int processState) {
		this.processState = processState;
	}

	public boolean isPensionAdjustment() {
		return isPensionAdjustment;
	}

	public void setPensionAdjustment(boolean isPensionAdjustment) {
		this.isPensionAdjustment = isPensionAdjustment;
	}

	public String getCostCodeRpName() {
		return costCodeRpName;
	}

	public void setCostCodeRpName(String costCodeRpName) {
		this.costCodeRpName = costCodeRpName;
	}

	public UploadTypeEnum getType() {
		return type;
	}

	public void setType(UploadTypeEnum type) {
		this.type = type;
	}

	public String getApprovalStatus() {
		return approvalStatus;
	}

	public void setApprovalStatus(String approvalStatus) {
		this.approvalStatus = approvalStatus;
	}

	public String getCheckPrintDate() {
		return checkPrintDate;
	}

	public void setCheckPrintDate(String checkPrintDate) {
		this.checkPrintDate = checkPrintDate;
	}

	public String getIsAutoMode() {
		return isAutoMode;
	}

	public void setIsAutoMode(String isAutoMode) {
		this.isAutoMode = isAutoMode;
	}

	public Long getBatchId() {
		return batchId;
	}

	public void setBatchId(Long batchId) {
		this.batchId = batchId;
	}

	public String getInvoiceRptName() {
		return invoiceRptName;
	}

	public void setInvoiceRptName(String invoiceRptName) {
		this.invoiceRptName = invoiceRptName;
	}

	public String getClientBatchEntryRptName() {
		return clientBatchEntryRptName;
	}

	public void setClientBatchEntryRptName(String clientBatchEntryRptName) {
		this.clientBatchEntryRptName = clientBatchEntryRptName;
	}

	public String getBatchEntryRptName() {
		return batchEntryRptName;
	}

	public void setBatchEntryRptName(String batchEntryRptName) {
		this.batchEntryRptName = batchEntryRptName;
	}

	public String getInvoiceGroups() {
		return invoiceGroups;
	}

	public void setInvoiceGroups(String invoiceGroups) {
		this.invoiceGroups = invoiceGroups;
	}

	public String getInvoiceDate() {
		return invoiceDate;
	}

	public void setInvoiceDate(String invoiceDate) {
		this.invoiceDate = invoiceDate;
	}

	public Integer getIsReadyToPrint() {
		return isReadyToPrint;
	}

	public void setIsReadyToPrint(Integer isReadyToPrint) {
		this.isReadyToPrint = isReadyToPrint;
	}

	public Integer getBankId() {
		return bankId;
	}

	public void setBankId(Integer bankId) {
		this.bankId = bankId;
	}

	public String getClientCoordinatorName() {
		return clientCoordinatorName;
	}

	public void setClientCoordinatorName(String clientCoordinatorName) {
		this.clientCoordinatorName = clientCoordinatorName;
	}

	public String getCostCodeRpFormat() {
		return costCodeRpFormat;
	}

	public void setCostCodeRpFormat(String costCodeRpFormat) {
		this.costCodeRpFormat = costCodeRpFormat;
	}

	public String getRpName() {
		return rpName;
	}

	public void setRpName(String rpName) {
		this.rpName = rpName;
	}

	public Long getReportId() {
		return reportId;
	}

	public void setReportId(Long reportId) {
		this.reportId = reportId;
	}

	public String getBatchEntryFileRefId() {
		return batchEntryFileRefId;
	}

	public void setBatchEntryFileRefId(String batchEntryFileRefId) {
		this.batchEntryFileRefId = batchEntryFileRefId;
	}

	public String getCostCodeFileRefId() {
		return costCodeFileRefId;
	}

	public void setCostCodeFileRefId(String costCodeFileRefId) {
		this.costCodeFileRefId = costCodeFileRefId;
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

	public Integer getIsGtnContinuation() {
		return isGtnContinuation;
	}

	public void setIsGtnContinuation(Integer isGtnContinuation) {
		this.isGtnContinuation = isGtnContinuation;
	}

		
}
