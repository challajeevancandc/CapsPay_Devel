package com.capspay.dto.eor;

import java.io.Serializable;
import java.util.Date;

public class InvoiceGroupDto implements Serializable {

	/**
	 * 
	 */
	private static final long serialVersionUID = 4218069077723519220L;

	Long invoiceGroupId;
	Integer eorId;
	Integer clientId;
	Integer projectId;
	Integer officeId;
	Integer invoiceOfficeId;
	Integer wcGroupId;
	Date dueDate;
	String payDate;
	String status;
	int isGtnRan;
	int isError;
	int isFinalized;
	int isCheckReissue;
	int isCheckNumbersAssigned;
	int isChecksPrinted;
	int isDdCreated;
	int isSentToAccounting;
	int isOnHold;
	int isDeleted;
	int updateCount;
	Date createdOn;
	Date finalizedDate;
	Date updatedOn;
	int updatedBy;
	Integer bankId;
	Integer bankDdId;
	int isExecutivePay;
	int isPriorYearW2;
	int isAdjustedPreCloseW2;
	int isAchDebit;
	int isAchDebitapproved;
	Date achDebitApprovedDate;
	int achDebitApprovedBy;
	int isCodAchClient;
	String achDebitApprovedByUser;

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

	public int getIsGtnRan() {
		return isGtnRan;
	}

	public void setIsGtnRan(int isGtnRan) {
		this.isGtnRan = isGtnRan;
	}

	public int getIsError() {
		return isError;
	}

	public void setIsError(int isError) {
		this.isError = isError;
	}

	public int getIsFinalized() {
		return isFinalized;
	}

	public void setIsFinalized(int isFinalized) {
		this.isFinalized = isFinalized;
	}

	public int getIsCheckReissue() {
		return isCheckReissue;
	}

	public void setIsCheckReissue(int isCheckReissue) {
		this.isCheckReissue = isCheckReissue;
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

	public int getIsDdCreated() {
		return isDdCreated;
	}

	public void setIsDdCreated(int isDdCreated) {
		this.isDdCreated = isDdCreated;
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

	public int getIsDeleted() {
		return isDeleted;
	}

	public void setIsDeleted(int isDeleted) {
		this.isDeleted = isDeleted;
	}

	public int getUpdateCount() {
		return updateCount;
	}

	public void setUpdateCount(int updateCount) {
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

	public int getUpdatedBy() {
		return updatedBy;
	}

	public void setUpdatedBy(int updatedBy) {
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

	public int getIsExecutivePay() {
		return isExecutivePay;
	}

	public void setIsExecutivePay(int isExecutivePay) {
		this.isExecutivePay = isExecutivePay;
	}

	public int getIsPriorYearW2() {
		return isPriorYearW2;
	}

	public void setIsPriorYearW2(int isPriorYearW2) {
		this.isPriorYearW2 = isPriorYearW2;
	}

	public int getIsAdjustedPreCloseW2() {
		return isAdjustedPreCloseW2;
	}

	public void setIsAdjustedPreCloseW2(int isAdjustedPreCloseW2) {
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
	
}
