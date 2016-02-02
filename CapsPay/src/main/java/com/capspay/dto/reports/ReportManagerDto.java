package com.capspay.dto.reports;

import java.io.Serializable;
import java.util.Date;

public class ReportManagerDto implements Serializable {
	
	private static final long serialVersionUID = 8066456043876309196L;
    
	private Integer reportAuditId;
	private String fileName;
	private String fileType;
	private Integer reportId;
	private String reportNameId;
	private String program;
	private Integer reportGroupId;
	private Integer invoiceGroupId;
	private Integer projectId;
	private Integer batchId;
	private Integer userId;
	private Integer eorId;
	private String params;
	private Date createDatetime;
	private Date reportCompleteDatetime;
	private String buildElapTime;
	private String reportSubmitType;
	private Integer isCrystal;
	private Integer pdfOnly;
	private Integer userViewable;
	private Date viewedDatetime;
	private Integer viewerId;
	private Integer viewedCount;
	private Date removeDatetime;
	private int isError;
	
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
	public String getFileType() {
		return fileType;
	}
	public void setFileType(String fileType) {
		this.fileType = fileType;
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
	public Integer getReportGroupId() {
		return reportGroupId;
	}
	public void setReportGroupId(Integer reportGroupId) {
		this.reportGroupId = reportGroupId;
	}
	public Integer getInvoiceGroupId() {
		return invoiceGroupId;
	}
	public void setInvoiceGroupId(Integer invoiceGroupId) {
		this.invoiceGroupId = invoiceGroupId;
	}
	public Integer getProjectId() {
		return projectId;
	}
	public void setProjectId(Integer projectId) {
		this.projectId = projectId;
	}
	public Integer getBatchId() {
		return batchId;
	}
	public void setBatchId(Integer batchId) {
		this.batchId = batchId;
	}
	public Integer getUserId() {
		return userId;
	}
	public void setUserId(Integer userId) {
		this.userId = userId;
	}
	public Integer getEorId() {
		return eorId;
	}
	public void setEorId(Integer eorId) {
		this.eorId = eorId;
	}
	public String getParams() {
		return params;
	}
	public void setParams(String params) {
		this.params = params;
	}
	public Date getCreateDatetime() {
		return createDatetime;
	}
	public void setCreateDatetime(Date createDatetime) {
		this.createDatetime = createDatetime;
	}
	public Date getReportCompleteDatetime() {
		return reportCompleteDatetime;
	}
	public void setReportCompleteDatetime(Date reportCompleteDatetime) {
		this.reportCompleteDatetime = reportCompleteDatetime;
	}
	public String getBuildElapTime() {
		return buildElapTime;
	}
	public void setBuildElapTime(String buildElapTime) {
		this.buildElapTime = buildElapTime;
	}
	public String getReportSubmitType() {
		return reportSubmitType;
	}
	public void setReportSubmitType(String reportSubmitType) {
		this.reportSubmitType = reportSubmitType;
	}
	public Integer getIsCrystal() {
		return isCrystal;
	}
	public void setIsCrystal(Integer isCrystal) {
		this.isCrystal = isCrystal;
	}
	public Integer getPdfOnly() {
		return pdfOnly;
	}
	public void setPdfOnly(Integer pdfOnly) {
		this.pdfOnly = pdfOnly;
	}
	public Integer getUserViewable() {
		return userViewable;
	}
	public void setUserViewable(Integer userViewable) {
		this.userViewable = userViewable;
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
	public int getIsError() {
		return isError;
	}
	public void setIsError(int isError) {
		this.isError = isError;
	}
	public String getProgram() {
		return program;
	}
	public void setProgram(String program) {
		this.program = program;
	}

}
