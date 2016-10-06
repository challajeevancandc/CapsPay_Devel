package com.capspay.model.gtn;

import java.io.Serializable;
import java.util.Date;

import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.Table;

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

	@Column(name = "Created_On")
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
	
	@Column(name = "Is_ACH_Debit")
	private int isAchDebit = 0;
	
	@Column(name = "Is_ACH_Debit_Approved")
	private int isAchDebitapproved = 0;
	
	@Column(name = "ACH_Debit_Approve_Date")
	private Date achDebitApprovedDate;
	
	@Column(name = "ACH_Debit_Approve_By")
	private int achDebitApprovedBy;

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

	public int getIsAchDebit() {
		return isAchDebit;
	}

	public void setIsAchDebit(int isAchDebit) {
		this.isAchDebit = isAchDebit;
	}

	public int getIsAchDebitapproved() {
		return isAchDebitapproved;
	}

	public void setIsAchDebitapproved(int isAchDebitapproved) {
		this.isAchDebitapproved = isAchDebitapproved;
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

}
