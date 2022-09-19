package com.capspay.quartz.schedule;

import java.io.Serializable;
import java.util.Date;

public class UploadFileDetailsDto implements Serializable {

	private static final long serialVersionUID = 4218069077723519220L;

	Long invoiceGroupId;
	String fileName;
	String fileReferenceId;
	String fileScanStatus;
	Integer isDeleted;
	Date createdOn;
	Integer createdBy;
	Date updatedOn;
	Integer updatedBy;
	String blockedReason;
	String blockedCode;
	String metaDefender;

	public Long getInvoiceGroupId() {
		return invoiceGroupId;
	}
	public void setInvoiceGroupId(Long invoiceGroupId) {
		this.invoiceGroupId = invoiceGroupId;
	}
	
	public String getFileName() {
		return fileName;
	}
	public void setFileName(String fileName) {
		this.fileName = fileName;
	}
	public String getFileReferenceId() {
		return fileReferenceId;
	}
	public void setFileReferenceId(String fileReferenceId) {
		this.fileReferenceId = fileReferenceId;
	}
	public String getFileScanStatus() {
		return fileScanStatus;
	}
	public void setFileScanStatus(String fileScanStatus) {
		this.fileScanStatus = fileScanStatus;
	}
	public int getIsDeleted() {
		return isDeleted;
	}
	public void setIsDeleted(int isDeleted) {
		this.isDeleted = isDeleted;
	}
	public Date getCreatedOn() {
		return createdOn;
	}
	public void setCreatedOn(Date createdOn) {
		this.createdOn = createdOn;
	}
	public Integer getCreatedBy() {
		return createdBy;
	}
	public void setCreatedBy(Integer createdBy) {
		this.createdBy = createdBy;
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
	public String getBlockedReason() {
		return blockedReason;
	}
	public void setBlockedReason(String blockedReason) {
		this.blockedReason = blockedReason;
	}
	
	public String getBlockedCode() {
		return blockedCode;
	}
	public void setBlockedCode(String blockedCode) {
		this.blockedCode = blockedCode;
	}
	public String getMetaDefender() {
		return metaDefender;
	}
	public void setMetaDefender(String metaDefender) {
		this.metaDefender = metaDefender;
	}
}
