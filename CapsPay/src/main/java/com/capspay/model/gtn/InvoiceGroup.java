package com.capspay.model.gtn;

import java.io.Serializable;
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
	
	@Column(name="Dd_Effective_Date")
	private Date ddEffectiveDate;
	
	@Column(name="Is_Invoice_Locked_For_ACH_Debit")
	private Integer isInvoiceLockedForACHDebit = 0;
	
	@Column(name="is_ach_debit")
	private Integer isAchDebit = 0;
	
	@Column(name="is_Approved")
	private Integer isApproved;
	
	@Column(name="Approved_By")
	private Integer updateUser;
	
	@Column(name = "Approved_On")
	private Date approvedOn;
	
	@Column(name = "Is_Ready_To_Print")
	private Integer isReadyToPrint;

	@Column(name = "Invoice_Rpt_Name")
	private String invoiceRpName = ApplicationConstants.EMPTY_STRING;
	
	@Column(name = "Cl_Batch_Entry_Rpt_Name")
	private String clientBatchEntryRpName = ApplicationConstants.EMPTY_STRING;
	
	@Column(name = "Batch_Entry_Rpt_Name")
	private String batchEntryRpName = ApplicationConstants.EMPTY_STRING;

	@Column(name = "Is_Auto_Mode")
	private Integer isAutoMode;

	@Column(name = "Check_Print_Date")
	private Date checkPrintDate;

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

	public Integer getIsAchDebit() {
		return isAchDebit;
	}

	public void setIsAchDebit(Integer isAchDebit) {
		this.isAchDebit = isAchDebit;
	}
	
	public Integer getIsReadyToPrint() {
		return isReadyToPrint;
	}

	public void setIsReadyToPrint(Integer isReadyToPrint) {
		this.isReadyToPrint = isReadyToPrint;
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

	public Integer getIsAutoMode() {
		return isAutoMode;
	}

	public Date getCheckPrintDate() {
		return checkPrintDate;
	}

	public void setCheckPrintDate(Date checkPrintDate) {
		this.checkPrintDate = checkPrintDate;
	}

	public void setIsAutoMode(Integer isAutoMode) {
		this.isAutoMode = isAutoMode;
	}
}
