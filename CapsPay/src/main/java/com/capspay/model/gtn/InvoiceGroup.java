package com.capspay.model.gtn;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.Date;

import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.Table;

import com.capspay.utils.ApplicationConstants;

@Entity
@Table(name = "Pr_Invoice_Group")
public class InvoiceGroup implements Serializable {

	static final long serialVersionUID = 5140890366245533826L;

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Invoice_Group_Id")
	Long invoiceGroupId;

	@Column(name = "Eor_Id")
	private Integer eorId;

	@Column(name = "Client_Id")
	private Integer clientId;

	@Column(name = "Project_Id")
	private Integer projectId;

	@Column(name = "Office_Id")
	private Integer officeId;

	@Column(name = "Invoice_Office_Id")
	private Integer invoiceOfficeId;

	@Column(name = "Wc_Group_Id")
	private Integer wcGroupId;

	@Column(name = "Due_Date")
	private Date dueDate;

	@Column(name = "Pay_Date")
	private String payDate;

	@Column(name = "Status")
	private String status;

	@Column(name = "Is_Gtn_Ran")
	private Integer isGtnRan = 0;

	@Column(name = "Is_Error")
	private Integer isError = 0;

	@Column(name = "Is_Finalized")
	private Integer isFinalized = 0;

	@Column(name = "Is_Check_Reissue")
	private Integer isCheckReissue = 0;

	@Column(name = "Is_Check_Numbers_Assigned")
	private Integer isCheckNumbersAssigned = 0;

	@Column(name = "Is_Checks_Printed")
	private Integer isChecksPrinted = 0;

	@Column(name = "Is_Dd_Created")
	private Integer isDdCreated = 0;

	@Column(name = "Is_Sent_To_Accounting")
	private Integer isSentToAccounting = 0;

	@Column(name = "Is_On_Hold")
	private Integer isOnHold = 1;

	@Column(name = "Is_Deleted")
	private Integer isDeleted = 0;

	@Column(name = "Update_Count")
	private Integer updateCount = 0;

	@Column(name = "Created_On", updatable = false)
	private Date createdOn;

	@Column(name = "Finalized_Date")
	private Date finalizedDate;

	@Column(name = "Updated_On")
	private Date updatedOn;

	@Column(name = "Updated_By")
	private Integer updatedBy;

	@Column(name = "Bank_Id")
	private Integer bankId;

	@Column(name = "Bank_Dd_Id")
	private Integer bankDdId;

	@Column(name = "Is_Executive_Pay")
	private Integer isExecutivePay = 0;

	@Column(name = "Is_Prior_Year_W2")
	private Integer isPriorYearW2 = 0;

	@Column(name = "Is_Adjusted_Pre_Close_W2")
	private Integer isAdjustedPreCloseW2 = 0;

	@Column(name="is_ach_debit")
	private Integer isAchDebit = 0;
	
	@Column(name="is_ach_debit_approved")
	private Integer isAchDebitApproved = 0;

	@Column(name="ACH_Debit_Approve_Date")
	private Date achDebitApproveDate;

	@Column(name="ACH_Debit_Approve_By")
	private Integer achDebitApproveBy;

	@Column(name="Net_Amount")
	private BigDecimal netAmount = BigDecimal.ZERO;

	@Column(name="Invoice_Amount")
	private BigDecimal invoiceAmount = BigDecimal.ZERO;

	@Column(name="Check_Count")
	private Integer checkCount = 0;

	@Column(name = "Sent_To_GL")
	private Date sentToGL;

	@Column(name = "Hold_Release_On")
	private Date holdReleaseOn;

	@Column(name = "Posted_To_AR")
	private Date postedToAR;

	@Column(name = "Posted_To_AP")
	private Date postedToAP;

	@Column(name = "Posted_To_IPR")
	private Date postedToIPR;

	@Column(name = "ACH_Debit_Date")
	private Date achDebitDate;

	@Column(name = "Checks_Printed_On")
	private Date checksPrintedOn;

	@Column(name="Dd_Effective_Date")
	private Date ddEffectiveDate;
	
	@Column(name="Is_Invoice_Locked_For_ACH_Debit")
	private Integer isInvoiceLockedForACHDebit = 0;
	
	@Column(name="Invoice_Locked_Date")
	private Date invoiceLockedDate;
	
	@Column(name = "File_Reference_Id")
	private String fileReferenceId;
	
	@Column(name = "Fms_File_Uploaded_On")
	private Date fmsFileUploadedOn;
	
	@Column(name="Is_Ready_To_Push_Fms")
	private Integer isReadyToPushFms;
	
	@Column(name = "Batch_Entry_File_Reference_Id")
	private String batchEntryFileReferenceId;
	
	@Column(name = "Invoice_Rpt_Name")
	private String invoiceRpName = ApplicationConstants.EMPTY_STRING;
	
	@Column(name = "Cl_Batch_Entry_Rpt_Name")
	private String clientBatchEntryRpName = ApplicationConstants.EMPTY_STRING;
	
	@Column(name = "Batch_Entry_Rpt_Name")
	private String batchEntryRpName = ApplicationConstants.EMPTY_STRING;
	
	@Column(name="Process_Status")
	private Integer processStatus;
	
	@Column(name="Approval_Status")
	private Integer approvalStatus;
	
	@Column(name = "Check_Print_Date")
	private Date checkPrintDate;
	
	@Column(name = "Is_Auto_Mode")
	private Integer isAutoMode;
	
	@Column(name = "Auto_Fields_Updated_On")
	private Date autoFieldsUpdatedOn;
	
	@Column(name = "Auto_Fields_Updated_By")
	private Integer autoFieldsUpdatedBy;
	
	@Column(name = "Is_Ready_To_Print")
	private Integer isReadyToPrint;
	
	@Column(name = "First_CBEA_Uploaded_On")
	private Date firstCBEAUploadedOn;
	
	@Column(name = "Client_Batch_Entry_File_Reference_Id")
	private String clientBatchEntryFileReferenceId;
	
	@Column(name = "First_Pre_Invoice_Uploaded_On")
	private Date firstPreInvoiceUploadedOn;
	
	@Column(name = "Cost_Code_File_Reference_Id")
	private String costCodeFileReferenceId;
	
	@Column(name = "Pre_Invoice_File_Reference_Id")
	private String preInvoiceFileReferenceId;
	
	@Column(name = "Pre_Invoice_File_Version_Id")
	private String preInvoiceFileVersionId;
	
	@Column(name = "Invoice_File_Version_Id")
	private String invoiceFileVersionId;
	
	@Column(name = "Cl_Batch_Entry_File_Version_Id")
	private String clBatchEntryFileVersionId;
	
	@Column(name = "Cost_Code_File_Version_Id")
	private String costCodeFileVersionId;
	
	@Column(name = "Std_Pls_Inv_Fl_Id")
	private String stdPlsInvFlId;
	
	@Column(name = "Std_Pls_Cbea_Fl_Id")
	private String stdPlsCbeaFlId;
	
	@Column(name = "Is_Auto_Invoice_Report_Sent")
	private Integer isAutoInvoiceReportSent;
	
	@Column(name = "FR_First_Followed_Up_On")
	private Date frFirstFollowedUpOn;
	
	@Column(name="FR_Followed_Up_Count")
	private Integer frFollowedUpCount;
	
	@Column(name="Printed_Checks_File_Reference_Id")
	private String printedChecksFileReferenceId;
	
	@Column(name="Printed_Checks_FMS_Uploaded_On")
	private Date printedChecksFMSUploadedOn;
	
	@Column(name="Auto_Invoice_Report_Sent_On")
	private Date autoInvoiceReportSentOn;
	
	@Column(name="is_net_calc_error")
	private Integer isNetCalcError;
	
	@Column(name="Is_Invoice_Total_Mismatch")
	private Integer IsInvoiceTotalMismatch;
	
	@Column(name="is_Approved")
	private Integer isApproved;

	@Column(name="Approved_By")
	private Integer updateUser;

	@Column(name = "Approved_On")
	private Date approvedOn;

	@Column(name = "Sage_Exported_On")
	private Date sageExportedOn;

	public Long getInvoiceGroupId() {
		return invoiceGroupId;
	}

	public void setInvoiceGroupId(Long invoiceGroupId) {
		this.invoiceGroupId = invoiceGroupId;
	}

	public Integer getEorId() {
		return eorId;
	}

	public void setEorId(Integer eorId) {
		this.eorId = eorId;
	}

	public Integer getClientId() {
		return clientId;
	}

	public void setClientId(Integer clientId) {
		this.clientId = clientId;
	}

	public Integer getProjectId() {
		return projectId;
	}

	public void setProjectId(Integer projectId) {
		this.projectId = projectId;
	}

	public Integer getOfficeId() {
		return officeId;
	}

	public void setOfficeId(Integer officeId) {
		this.officeId = officeId;
	}

	public Integer getInvoiceOfficeId() {
		return invoiceOfficeId;
	}

	public void setInvoiceOfficeId(Integer invoiceOfficeId) {
		this.invoiceOfficeId = invoiceOfficeId;
	}

	public Integer getWcGroupId() {
		return wcGroupId;
	}

	public void setWcGroupId(Integer wcGroupId) {
		this.wcGroupId = wcGroupId;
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

	public String getStatus() {
		return status;
	}

	public void setStatus(String status) {
		this.status = status;
	}

	public Integer getIsGtnRan() {
		return isGtnRan;
	}

	public void setIsGtnRan(Integer isGtnRan) {
		this.isGtnRan = isGtnRan;
	}

	public Integer getIsError() {
		return isError;
	}

	public void setIsError(Integer isError) {
		this.isError = isError;
	}

	public Integer getIsFinalized() {
		return isFinalized;
	}

	public void setIsFinalized(Integer isFinalized) {
		this.isFinalized = isFinalized;
	}

	public Integer getIsCheckReissue() {
		return isCheckReissue;
	}

	public void setIsCheckReissue(Integer isCheckReissue) {
		this.isCheckReissue = isCheckReissue;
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

	public Integer getIsDdCreated() {
		return isDdCreated;
	}

	public void setIsDdCreated(Integer isDdCreated) {
		this.isDdCreated = isDdCreated;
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

	public Integer getIsDeleted() {
		return isDeleted;
	}

	public void setIsDeleted(Integer isDeleted) {
		this.isDeleted = isDeleted;
	}

	public Integer getUpdateCount() {
		return updateCount;
	}

	public void setUpdateCount(Integer updateCount) {
		this.updateCount = updateCount;
	}

	public Date getCreatedOn() {
		return createdOn;
	}

	public void setCreatedOn(Date createdOn) {
		this.createdOn = createdOn;
	}

	public Date getFinalizedDate() {
		return finalizedDate;
	}

	public void setFinalizedDate(Date finalizedDate) {
		this.finalizedDate = finalizedDate;
	}

	public Date getUpdatedOn() {
		return updatedOn;
	}

	public void setUpdatedOn(Date updatedOn) {
		this.updatedOn = updatedOn;
	}

	public Integer getUpdatedBy() {
		return updatedBy;
	}

	public void setUpdatedBy(Integer updatedBy) {
		this.updatedBy = updatedBy;
	}

	public Integer getBankId() {
		return bankId;
	}

	public void setBankId(Integer bankId) {
		this.bankId = bankId;
	}

	public Integer getBankDdId() {
		return bankDdId;
	}

	public void setBankDdId(Integer bankDdId) {
		this.bankDdId = bankDdId;
	}

	public Integer getIsExecutivePay() {
		return isExecutivePay;
	}

	public void setIsExecutivePay(Integer isExecutivePay) {
		this.isExecutivePay = isExecutivePay;
	}

	public Integer getIsPriorYearW2() {
		return isPriorYearW2;
	}

	public void setIsPriorYearW2(Integer isPriorYearW2) {
		this.isPriorYearW2 = isPriorYearW2;
	}

	public Integer getIsAdjustedPreCloseW2() {
		return isAdjustedPreCloseW2;
	}

	public void setIsAdjustedPreCloseW2(Integer isAdjustedPreCloseW2) {
		this.isAdjustedPreCloseW2 = isAdjustedPreCloseW2;
	}

	public Integer getIsAchDebit() {
		return isAchDebit;
	}

	public void setIsAchDebit(Integer isAchDebit) {
		this.isAchDebit = isAchDebit;
	}
	public Integer getIsAchDebitApproved() {
		return isAchDebitApproved;
	}

	public void setIsAchDebitApproved(Integer isAchDebitApproved) {
		this.isAchDebitApproved = isAchDebitApproved;
	}

	public Date getAchDebitApproveDate() {
		return achDebitApproveDate;
	}

	public void setAchDebitApproveDate(Date achDebitApproveDate) {
		this.achDebitApproveDate = achDebitApproveDate;
	}

	public Integer getAchDebitApproveBy() {
		return achDebitApproveBy;
	}

	public void setAchDebitApproveBy(Integer achDebitApproveBy) {
		this.achDebitApproveBy = achDebitApproveBy;
	}

	public BigDecimal getNetAmount() {
		return netAmount;
	}

	public void setNetAmount(BigDecimal netAmount) {
		this.netAmount = netAmount;
	}

	public BigDecimal getInvoiceAmount() {
		return invoiceAmount;
	}

	public void setInvoiceAmount(BigDecimal invoiceAmount) {
		this.invoiceAmount = invoiceAmount;
	}

	public Integer getCheckCount() {
		return checkCount;
	}

	public void setCheckCount(Integer checkCount) {
		this.checkCount = checkCount;
	}

	public Date getSentToGL() {
		return sentToGL;
	}

	public void setSentToGL(Date sentToGL) {
		this.sentToGL = sentToGL;
	}

	public Date getHoldReleaseOn() {
		return holdReleaseOn;
	}

	public void setHoldReleaseOn(Date holdReleaseOn) {
		this.holdReleaseOn = holdReleaseOn;
	}

	public Date getPostedToAR() {
		return postedToAR;
	}

	public void setPostedToAR(Date postedToAR) {
		this.postedToAR = postedToAR;
	}

	public Date getPostedToAP() {
		return postedToAP;
	}

	public void setPostedToAP(Date postedToAP) {
		this.postedToAP = postedToAP;
	}

	public Date getPostedToIPR() {
		return postedToIPR;
	}

	public void setPostedToIPR(Date postedToIPR) {
		this.postedToIPR = postedToIPR;
	}

	public Date getAchDebitDate() {
		return achDebitDate;
	}

	public void setAchDebitDate(Date achDebitDate) {
		this.achDebitDate = achDebitDate;
	}

	public Date getChecksPrintedOn() {
		return checksPrintedOn;
	}

	public void setChecksPrintedOn(Date checksPrintedOn) {
		this.checksPrintedOn = checksPrintedOn;
	}
	
	public Date getDdEffectiveDate() {
		return ddEffectiveDate;
	}

	public void setDdEffectiveDate(Date ddEffectiveDate) {
		this.ddEffectiveDate = ddEffectiveDate;
	}

	public Integer getIsInvoiceLockedForACHDebit() {
		return isInvoiceLockedForACHDebit;
	}

	public void setIsInvoiceLockedForACHDebit(Integer isInvoiceLockedForACHDebit) {
		this.isInvoiceLockedForACHDebit = isInvoiceLockedForACHDebit;
	}

	public Date getInvoiceLockedDate() {
		return invoiceLockedDate;
	}

	public void setInvoiceLockedDate(Date invoiceLockedDate) {
		this.invoiceLockedDate = invoiceLockedDate;
	}

	public String getFileReferenceId() {
		return fileReferenceId;
	}

	public void setFileReferenceId(String fileReferenceId) {
		this.fileReferenceId = fileReferenceId;
	}

	public Date getFmsFileUploadedOn() {
		return fmsFileUploadedOn;
	}

	public void setFmsFileUploadedOn(Date fmsFileUploadedOn) {
		this.fmsFileUploadedOn = fmsFileUploadedOn;
	}

	public Integer getIsReadyToPushFms() {
		return isReadyToPushFms;
	}

	public void setIsReadyToPushFms(Integer isReadyToPushFms) {
		this.isReadyToPushFms = isReadyToPushFms;
	}

	public String getBatchEntryFileReferenceId() {
		return batchEntryFileReferenceId;
	}

	public void setBatchEntryFileReferenceId(String batchEntryFileReferenceId) {
		this.batchEntryFileReferenceId = batchEntryFileReferenceId;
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
	
	public Integer getProcessStatus() {
		return processStatus;
	}

	public void setProcessStatus(Integer processStatus) {
		this.processStatus = processStatus;
	}

	public Integer getApprovalStatus() {
		return approvalStatus;
	}

	public void setApprovalStatus(Integer approvalStatus) {
		this.approvalStatus = approvalStatus;
	}

	public Date getCheckPrintDate() {
		return checkPrintDate;
	}

	public void setCheckPrintDate(Date checkPrintDate) {
		this.checkPrintDate = checkPrintDate;
	}

	public Integer getIsAutoMode() {
		return isAutoMode;
	}

	public void setIsAutoMode(Integer isAutoMode) {
		this.isAutoMode = isAutoMode;
	}

	public Date getAutoFieldsUpdatedOn() {
		return autoFieldsUpdatedOn;
	}

	public void setAutoFieldsUpdatedOn(Date autoFieldsUpdatedOn) {
		this.autoFieldsUpdatedOn = autoFieldsUpdatedOn;
	}

	public Integer getAutoFieldsUpdatedBy() {
		return autoFieldsUpdatedBy;
	}

	public void setAutoFieldsUpdatedBy(Integer autoFieldsUpdatedBy) {
		this.autoFieldsUpdatedBy = autoFieldsUpdatedBy;
	}

	public Integer getIsReadyToPrint() {
		return isReadyToPrint;
	}

	public void setIsReadyToPrint(Integer isReadyToPrint) {
		this.isReadyToPrint = isReadyToPrint;
	}

	public Date getFirstCBEAUploadedOn() {
		return firstCBEAUploadedOn;
	}

	public void setFirstCBEAUploadedOn(Date firstCBEAUploadedOn) {
		this.firstCBEAUploadedOn = firstCBEAUploadedOn;
	}

	public String getClientBatchEntryFileReferenceId() {
		return clientBatchEntryFileReferenceId;
	}

	public void setClientBatchEntryFileReferenceId(String clientBatchEntryFileReferenceId) {
		this.clientBatchEntryFileReferenceId = clientBatchEntryFileReferenceId;
	}

	public Date getFirstPreInvoiceUploadedOn() {
		return firstPreInvoiceUploadedOn;
	}

	public void setFirstPreInvoiceUploadedOn(Date firstPreInvoiceUploadedOn) {
		this.firstPreInvoiceUploadedOn = firstPreInvoiceUploadedOn;
	}

	public String getCostCodeFileReferenceId() {
		return costCodeFileReferenceId;
	}

	public void setCostCodeFileReferenceId(String costCodeFileReferenceId) {
		this.costCodeFileReferenceId = costCodeFileReferenceId;
	}

	public String getPreInvoiceFileReferenceId() {
		return preInvoiceFileReferenceId;
	}

	public void setPreInvoiceFileReferenceId(String preInvoiceFileReferenceId) {
		this.preInvoiceFileReferenceId = preInvoiceFileReferenceId;
	}

	public String getPreInvoiceFileVersionId() {
		return preInvoiceFileVersionId;
	}

	public void setPreInvoiceFileVersionId(String preInvoiceFileVersionId) {
		this.preInvoiceFileVersionId = preInvoiceFileVersionId;
	}

	public String getInvoiceFileVersionId() {
		return invoiceFileVersionId;
	}

	public void setInvoiceFileVersionId(String invoiceFileVersionId) {
		this.invoiceFileVersionId = invoiceFileVersionId;
	}

	public String getClBatchEntryFileVersionId() {
		return clBatchEntryFileVersionId;
	}

	public void setClBatchEntryFileVersionId(String clBatchEntryFileVersionId) {
		this.clBatchEntryFileVersionId = clBatchEntryFileVersionId;
	}

	public String getCostCodeFileVersionId() {
		return costCodeFileVersionId;
	}

	public void setCostCodeFileVersionId(String costCodeFileVersionId) {
		this.costCodeFileVersionId = costCodeFileVersionId;
	}

	public String getStdPlsInvFlId() {
		return stdPlsInvFlId;
	}

	public void setStdPlsInvFlId(String stdPlsInvFlId) {
		this.stdPlsInvFlId = stdPlsInvFlId;
	}

	public String getStdPlsCbeaFlId() {
		return stdPlsCbeaFlId;
	}

	public void setStdPlsCbeaFlId(String stdPlsCbeaFlId) {
		this.stdPlsCbeaFlId = stdPlsCbeaFlId;
	}

	public Integer getIsAutoInvoiceReportSent() {
		return isAutoInvoiceReportSent;
	}

	public void setIsAutoInvoiceReportSent(Integer isAutoInvoiceReportSent) {
		this.isAutoInvoiceReportSent = isAutoInvoiceReportSent;
	}

	public Date getFrFirstFollowedUpOn() {
		return frFirstFollowedUpOn;
	}

	public void setFrFirstFollowedUpOn(Date frFirstFollowedUpOn) {
		this.frFirstFollowedUpOn = frFirstFollowedUpOn;
	}

	public Integer getFrFollowedUpCount() {
		return frFollowedUpCount;
	}

	public void setFrFollowedUpCount(Integer frFollowedUpCount) {
		this.frFollowedUpCount = frFollowedUpCount;
	}

	public String getPrintedChecksFileReferenceId() {
		return printedChecksFileReferenceId;
	}

	public void setPrintedChecksFileReferenceId(String printedChecksFileReferenceId) {
		this.printedChecksFileReferenceId = printedChecksFileReferenceId;
	}

	public Date getPrintedChecksFMSUploadedOn() {
		return printedChecksFMSUploadedOn;
	}

	public void setPrintedChecksFMSUploadedOn(Date printedChecksFMSUploadedOn) {
		this.printedChecksFMSUploadedOn = printedChecksFMSUploadedOn;
	}

	public Date getAutoInvoiceReportSentOn() {
		return autoInvoiceReportSentOn;
	}

	public void setAutoInvoiceReportSentOn(Date autoInvoiceReportSentOn) {
		this.autoInvoiceReportSentOn = autoInvoiceReportSentOn;
	}

	public Integer getIsNetCalcError() {
		return isNetCalcError;
	}

	public void setIsNetCalcError(Integer isNetCalcError) {
		this.isNetCalcError = isNetCalcError;
	}

	public Integer getIsInvoiceTotalMismatch() {
		return IsInvoiceTotalMismatch;
	}

	public void setIsInvoiceTotalMismatch(Integer isInvoiceTotalMismatch) {
		IsInvoiceTotalMismatch = isInvoiceTotalMismatch;
	}
	
	public Integer getIsApproved() {
		return isApproved;
	}

	public void setIsApproved(Integer isApproved) {
		this.isApproved = isApproved;
	}

	public Integer getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Integer updateUser) {
		this.updateUser = updateUser;
	}

	public Date getApprovedOn() {
		return approvedOn;
	}

	public void setApprovedOn(Date approvedOn) {
		this.approvedOn = approvedOn;
	}

	public Date getSageExportedOn() {
		return sageExportedOn;
	}

	public void setSageExportedOn(Date sageExportedOn) {
		this.sageExportedOn = sageExportedOn;
	}
}
