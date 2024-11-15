package com.capspay.dto.reports;

import java.io.Serializable;
import java.util.Date;


/**
 * @author jgosala
 *
 */
public class ReportAuditDto implements Serializable {
	/**
	 * 
	 */
	private static final long serialVersionUID = 184047030790364376L;

	private Integer reportAuditId;
	
	private String fileName;
	
	private String fileExt;
	
	private Integer reportId;
	
	private String reportNameId;
	
	private Integer securityUserId;
	
	private Integer eorId;
	
	private Long invoiceGroupId;
	
	private String reportParams;
	
	private Date createdOn;
	
	private Date reportCompleteDatetime;
	
	private Date buildElapTime;
	
	private String reportSubmitType;
	
	private boolean isCrystal;
	
	private boolean isPdfOnly;
	
	private boolean isUserViewable;
	
	private Date viewedDatetime;
	
	private Integer viewerId;
	
	private Integer viewedCount;
	
	private Date removeDatetime;
	
	private Integer reportGroupId;
	
	private Integer projectId;
	
	private Long batchId;
	
	private boolean isError;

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
		return "ReportAuditDto{" +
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
