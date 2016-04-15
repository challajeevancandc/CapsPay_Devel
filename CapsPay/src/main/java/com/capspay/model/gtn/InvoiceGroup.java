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

	/**
	 * 
	 */
	private static final long serialVersionUID = 5140890366245533826L;

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Invoice_Group_Id")
	Long invoiceGroupId;

	@Column(name = "Eor_Id")
	Integer eorId;

	@Column(name = "Client_Id")
	Integer clientId;

	@Column(name = "Project_Id")
	Integer projectId;

	@Column(name = "Office_Id")
	Integer officeId;

	@Column(name = "Invoice_Office_Id")
	Integer invoiceOfficeId;

	@Column(name = "Wc_Group_Id")
	Integer wcGroupId;

	@Column(name = "Due_Date")
	Date dueDate;

	@Column(name = "Pay_Date")
	Date payDate;

	@Column(name = "Status")
	String status;

	@Column(name = "Is_Gtn_Ran")
	boolean isGtnRan;

	@Column(name = "Is_Error")
	boolean isError;

	@Column(name = "Is_Finalized")
	boolean isFinalized;

	@Column(name = "Is_Check_Reissue")
	boolean isCheckReissue;

	@Column(name = "Is_Check_Numbers_Assigned")
	boolean isCheckNumbersAssigned;

	@Column(name = "Is_Checks_Printed")
	boolean isChecksPrinted;

	@Column(name = "Is_Dd_Created")
	boolean isDdCreated;

	@Column(name = "Is_Sent_To_Accounting")
	boolean isSentToAccounting;

	@Column(name = "Is_On_Hold")
	boolean isOnHold;

	@Column(name = "Is_Deleted")
	boolean isDeleted;

	@Column(name = "Update_Count")
	Integer updateCount;

	@Column(name = "Created_On")
	Date createdOn;

	@Column(name = "Finalized_Date")
	Date finalizedDate;

	@Column(name = "Updated_On")
	Date updatedOn;

	@Column(name = "Updated_By")
	Integer updatedBy;

	@Column(name = "Bank_Id")
	Integer bankId;

	@Column(name = "Bank_Dd_Id")
	Integer bankDdId;

	@Column(name = "Is_Executive_Pay")
	boolean isExecutivePay;

	@Column(name = "Is_Prior_Year_W2")
	boolean isPriorYearW2;

	@Column(name = "Is_Adjusted_Pre_Close_W2")
	boolean isAdjustedPreCloseW2;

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

	public Date getPayDate() {
		return payDate;
	}

	public void setPayDate(Date payDate) {
		this.payDate = payDate;
	}

	public String getStatus() {
		return status;
	}

	public void setStatus(String status) {
		this.status = status;
	}

	public boolean isGtnRan() {
		return isGtnRan;
	}

	public void setGtnRan(boolean isGtnRan) {
		this.isGtnRan = isGtnRan;
	}

	public boolean isError() {
		return isError;
	}

	public void setError(boolean isError) {
		this.isError = isError;
	}

	public boolean isFinalized() {
		return isFinalized;
	}

	public void setFinalized(boolean isFinalized) {
		this.isFinalized = isFinalized;
	}

	public boolean isCheckReissue() {
		return isCheckReissue;
	}

	public void setCheckReissue(boolean isCheckReissue) {
		this.isCheckReissue = isCheckReissue;
	}

	public boolean isCheckNumbersAssigned() {
		return isCheckNumbersAssigned;
	}

	public void setCheckNumbersAssigned(boolean isCheckNumbersAssigned) {
		this.isCheckNumbersAssigned = isCheckNumbersAssigned;
	}

	public boolean isChecksPrinted() {
		return isChecksPrinted;
	}

	public void setChecksPrinted(boolean isChecksPrinted) {
		this.isChecksPrinted = isChecksPrinted;
	}

	public boolean isDdCreated() {
		return isDdCreated;
	}

	public void setDdCreated(boolean isDdCreated) {
		this.isDdCreated = isDdCreated;
	}

	public boolean isSentToAccounting() {
		return isSentToAccounting;
	}

	public void setSentToAccounting(boolean isSentToAccounting) {
		this.isSentToAccounting = isSentToAccounting;
	}

	public boolean isOnHold() {
		return isOnHold;
	}

	public void setOnHold(boolean isOnHold) {
		this.isOnHold = isOnHold;
	}

	public boolean isDeleted() {
		return isDeleted;
	}

	public void setDeleted(boolean isDeleted) {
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

	public boolean isExecutivePay() {
		return isExecutivePay;
	}

	public void setExecutivePay(boolean isExecutivePay) {
		this.isExecutivePay = isExecutivePay;
	}

	public boolean isPriorYearW2() {
		return isPriorYearW2;
	}

	public void setPriorYearW2(boolean isPriorYearW2) {
		this.isPriorYearW2 = isPriorYearW2;
	}

	public boolean isAdjustedPreCloseW2() {
		return isAdjustedPreCloseW2;
	}

	public void setAdjustedPreCloseW2(boolean isAdjustedPreCloseW2) {
		this.isAdjustedPreCloseW2 = isAdjustedPreCloseW2;
	}

}
