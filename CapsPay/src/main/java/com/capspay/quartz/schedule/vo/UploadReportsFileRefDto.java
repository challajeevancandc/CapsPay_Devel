package com.capspay.quartz.schedule.vo;

import java.util.Date;

public class UploadReportsFileRefDto {
	
	private Long invoiceGroupId;
	private String reportFileName;
	private String fileReferenceId;
	private Long uploadReportsFileReferenceId;
	private Integer createdBy;
	private Integer deleted;
	private Date createdOn;
	private Integer reportId;
	
	public Long getInvoiceGroupId() {
		return invoiceGroupId;
	}
	public void setInvoiceGroupId(Long invoiceGroupId) {
		this.invoiceGroupId = invoiceGroupId;
	}
	public String getReportFileName() {
		return reportFileName;
	}
	public void setReportFileName(String reportFileName) {
		this.reportFileName = reportFileName;
	}
	public String getFileReferenceId() {
		return fileReferenceId;
	}
	public void setFileReferenceId(String fileReferenceId) {
		this.fileReferenceId = fileReferenceId;
	}
	public Long getUploadReportsFileReferenceId() {
		return uploadReportsFileReferenceId;
	}
	public void setUploadReportsFileReferenceId(Long uploadReportsFileReferenceId) {
		this.uploadReportsFileReferenceId = uploadReportsFileReferenceId;
	}
	public Integer getCreatedBy() {
		return createdBy;
	}
	public void setCreatedBy(Integer createdBy) {
		this.createdBy = createdBy;
	}
	public Date getCreatedOn() {
		return createdOn;
	}
	public void setCreatedOn(Date createdOn) {
		this.createdOn = createdOn;
	}
	public Integer getReportId() {
		return reportId;
	}
	public void setReportId(Integer reportId) {
		this.reportId = reportId;
	}
	public Integer getDeleted() {
		return deleted;
	}
	public void setDeleted(Integer deleted) {
		this.deleted = deleted;
	}
}
