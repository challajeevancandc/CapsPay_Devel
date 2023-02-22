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
@Table(name = "Upload_Reports")
public class UploadReport implements Serializable {

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Upload_Reports_Id")
	private Integer uploadReportsId;

	@Column(name = "Report_Id")
	private Integer reportId;

	@Column(name = "Is_Upload_To_FMS")
	private Integer isUploadToFMS;

	@Column(name = "Is_Deleted")
	private Integer deleted;

	@Column(name = "Created_On")
	private Date createdOn;

	@Column(name = "Created_By")
	private Integer createdBy;

	@Column(name = "Updated_On")
	private Date updateDatetime;

	@Column(name = "Updated_By")
	private Integer updateUser;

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

}
