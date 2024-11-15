package com.capspay.model.reports;

import java.io.Serializable;
import java.util.Date;

import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.Table;

@Entity
@Table(name = "Rp_submit_Report_audit")
public class SubmitReportAudit implements Serializable {

	private static final long serialVersionUID = 4392290255282466138L;
	
	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Report_Audit_Id")
	private Integer reportAuditId;
	
	@Column(name = "File_Name")
	private String fileName;
	
	@Column(name = "File_Ext")
	private String fileExt;
	
	@Column(name = "Report_Id")
	private Integer reportId;
	
	@Column(name = "Report_Name_Id")
	private String reportNameId;
	
	@Column(name = "Security_User_Id")
	private Integer securityUserId;
	
	@Column(name = "Eor_Id")
	private Integer eorId;
	
	@Column(name = "Invoice_Group_Id")
	private Long invoiceGroupId;
	
	@Column(name = "Report_Params")
	private String reportParams;
	
	@Column(name = "Created_On")
	private Date createdOn;
	
	@Column(name = "Report_Complete_Datetime")
	private Date reportCompleteDatetime;
	
	@Column(name = "Build_Elap_Time")
	private Date buildElapTime;
	
	@Column(name = "Report_Submit_Type")
	private String reportSubmitType;
	
	@Column(name = "Is_Crystal")
	private boolean isCrystal;
	
	@Column(name = "Is_Pdf_Only")
	private boolean isPdfOnly;
	
	@Column(name = "Is_User_Viewable")
	private boolean isUserViewable;
	
	@Column(name = "Viewed_Datetime")
	private Date viewedDatetime;
	
	@Column(name = "Viewer_Id")
	private Integer viewerId;
	
	@Column(name = "Viewed_Count")
	private Integer viewedCount;
	
	@Column(name = "Remove_Datetime")
	private Date removeDatetime;
	
	@Column(name = "Report_Group_Id")
	private Integer reportGroupId;
	
	@Column(name = "Project_Id")
	private Integer projectId;
	
	@Column(name = "Batch_Id")
	private Long batchId;
	
	@Column(name = "Is_Error")
	private boolean isError;

	@Column(name = "Exception")
	private String exception;

	public Integer getReportAuditId() {
		return reportAuditId;
	}

	public void setReportAuditId(Integer reportAuditId) {
		this.reportAuditId = reportAuditId;
	}

	public String getFileName() {
		return fileName;
	}

	public void setFileName(String fileName) {
		this.fileName = fileName;
	}

	public String getFileExt() {
		return fileExt;
	}

	public void setFileExt(String fileExt) {
		this.fileExt = fileExt;
	}

	public Integer getReportId() {
		return reportId;
	}

	public void setReportId(Integer reportId) {
		this.reportId = reportId;
	}

	public String getReportNameId() {
		return reportNameId;
	}

	public void setReportNameId(String reportNameId) {
		this.reportNameId = reportNameId;
	}

	public Integer getSecurityUserId() {
		return securityUserId;
	}

	public void setSecurityUserId(Integer securityUserId) {
		this.securityUserId = securityUserId;
	}

	public Integer getEorId() {
		return eorId;
	}

	public void setEorId(Integer eorId) {
		this.eorId = eorId;
	}

	public Long getInvoiceGroupId() {
		return invoiceGroupId;
	}

	public void setInvoiceGroupId(Long invoiceGroupId) {
		this.invoiceGroupId = invoiceGroupId;
	}

	public String getReportParams() {
		return reportParams;
	}

	public void setReportParams(String reportParams) {
		this.reportParams = reportParams;
	}

	public Date getCreatedOn() {
		return createdOn;
	}

	public void setCreatedOn(Date createdOn) {
		this.createdOn = createdOn;
	}

	public Date getReportCompleteDatetime() {
		return reportCompleteDatetime;
	}

	public void setReportCompleteDatetime(Date reportCompleteDatetime) {
		this.reportCompleteDatetime = reportCompleteDatetime;
	}

	public Date getBuildElapTime() {
		return buildElapTime;
	}

	public void setBuildElapTime(Date buildElapTime) {
		this.buildElapTime = buildElapTime;
	}

	public String getReportSubmitType() {
		return reportSubmitType;
	}

	public void setReportSubmitType(String reportSubmitType) {
		this.reportSubmitType = reportSubmitType;
	}

	public boolean isCrystal() {
		return isCrystal;
	}

	public void setCrystal(boolean isCrystal) {
		this.isCrystal = isCrystal;
	}

	public boolean isPdfOnly() {
		return isPdfOnly;
	}

	public void setPdfOnly(boolean isPdfOnly) {
		this.isPdfOnly = isPdfOnly;
	}

	public boolean isUserViewable() {
		return isUserViewable;
	}

	public void setUserViewable(boolean isUserViewable) {
		this.isUserViewable = isUserViewable;
	}

	public Date getViewedDatetime() {
		return viewedDatetime;
	}

	public void setViewedDatetime(Date viewedDatetime) {
		this.viewedDatetime = viewedDatetime;
	}

	public Integer getViewerId() {
		return viewerId;
	}

	public void setViewerId(Integer viewerId) {
		this.viewerId = viewerId;
	}

	public Integer getViewedCount() {
		return viewedCount;
	}

	public void setViewedCount(Integer viewedCount) {
		this.viewedCount = viewedCount;
	}

	public Date getRemoveDatetime() {
		return removeDatetime;
	}

	public void setRemoveDatetime(Date removeDatetime) {
		this.removeDatetime = removeDatetime;
	}

	public Integer getReportGroupId() {
		return reportGroupId;
	}

	public void setReportGroupId(Integer reportGroupId) {
		this.reportGroupId = reportGroupId;
	}

	public Integer getProjectId() {
		return projectId;
	}

	public void setProjectId(Integer projectId) {
		this.projectId = projectId;
	}

	public Long getBatchId() {
		return batchId;
	}

	public void setBatchId(Long batchId) {
		this.batchId = batchId;
	}

	public boolean isError() {
		return isError;
	}

	public void setError(boolean isError) {
		this.isError = isError;
	}

	@Override
	public String toString() {
		return "SubmitReportAudit{" +
				"reportAuditId=" + reportAuditId +
				", fileName='" + fileName + '\'' +
				", fileExt='" + fileExt + '\'' +
				", reportId=" + reportId +
				", reportNameId='" + reportNameId + '\'' +
				", securityUserId=" + securityUserId +
				", eorId=" + eorId +
				", invoiceGroupId=" + invoiceGroupId +
				", reportParams='" + reportParams + '\'' +
				", createdOn=" + createdOn +
				", reportCompleteDatetime=" + reportCompleteDatetime +
				", buildElapTime=" + buildElapTime +
				", reportSubmitType='" + reportSubmitType + '\'' +
				", isCrystal=" + isCrystal +
				", isPdfOnly=" + isPdfOnly +
				", isUserViewable=" + isUserViewable +
				", viewedDatetime=" + viewedDatetime +
				", viewerId=" + viewerId +
				", viewedCount=" + viewedCount +
				", removeDatetime=" + removeDatetime +
				", reportGroupId=" + reportGroupId +
				", projectId=" + projectId +
				", batchId=" + batchId +
				", isError=" + isError +
				'}';
	}
	public String getException() {
		return exception;
	}
	public void setException(String exception) {
		this.exception = exception;
	}
}
