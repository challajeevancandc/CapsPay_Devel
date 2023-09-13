package com.capspay.dto.reports;

import java.util.Date;

import javax.persistence.Column;

public class UploadReportDto {

	private Integer uploadReportsId;
	private Integer reportId;
	private String reportName;
	private Integer reportOrder;
	private Integer isUploadToFMS;
	private Integer deleted;
	private Date createdOn;
	private Integer createdBy;
	private Date updateDatetime;
	private Integer updateUser;
	private String userId;
	private Integer updateCount=0;
	private String fileFormat;

	public Integer getUploadReportsId() {
		return uploadReportsId;
	}

	public void setUploadReportsId(Integer uploadReportsId) {
		this.uploadReportsId = uploadReportsId;
	}

	public Integer getReportId() {
		return reportId;
	}

	public void setReportId(Integer reportId) {
		this.reportId = reportId;
	}

	public String getReportName() {
		return reportName;
	}

	public void setReportName(String reportName) {
		this.reportName = reportName;
	}

	public Integer getReportOrder() {
		return reportOrder;
	}

	public void setReportOrder(Integer reportOrder) {
		this.reportOrder = reportOrder;
	}

	public Integer getIsUploadToFMS() {
		return isUploadToFMS;
	}

	public void setIsUploadToFMS(Integer isUploadToFMS) {
		this.isUploadToFMS = isUploadToFMS;
	}

	public Integer getDeleted() {
		return deleted;
	}

	public void setDeleted(Integer deleted) {
		this.deleted = deleted;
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

	public Date getUpdateDatetime() {
		return updateDatetime;
	}

	public void setUpdateDatetime(Date updateDatetime) {
		this.updateDatetime = updateDatetime;
	}

	public Integer getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Integer updateUser) {
		this.updateUser = updateUser;
	}

	public String getUserId() {
		return userId;
	}

	public void setUserId(String userId) {
		this.userId = userId;
	}

	public Integer getUpdateCount() {
		return updateCount;
	}

	public void setUpdateCount(Integer updateCount) {
		this.updateCount = updateCount;
	}

	public String getFileFormat() {
		return fileFormat;
	}

	public void setFileFormat(String fileFormat) {
		this.fileFormat = fileFormat;
	}

}
