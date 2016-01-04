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
	private Integer updatedBy;
	private Integer errors;
	private Integer warnings;
	private Integer isCheckReIssue;
	private String userId;
	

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

	public Integer getUpdatedBy() {
		return updatedBy;
	}

	public void setUpdatedBy(Integer updatedBy) {
		this.updatedBy = updatedBy;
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

}
