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
@Table(name = "Upload_File_Details")
public class UploadFileDetails implements Serializable {

	static final long serialVersionUID = 5140890366245533826L;

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Upload_File_Id")
	private Integer uploadFileId;

	@Column(name = "Invoice_Group_Id")
	private Integer invoiceGroupId;

	@Column(name = "Upload_File_Name")
	private String fileName;

	@Column(name = "File_Reference_Id")
	private String fileReferenceId;

	@Column(name = "File_Scan_Status")
	private String fileScanStatus;

	@Column(name = "Is_Deleted")
	private Integer isDeleted = 0;

	@Column(name = "Created_On", updatable = false)
	private Date createdOn;

	@Column(name = "Updated_On")
	private Date updatedOn;

	@Column(name = "Updated_By")
	private Integer updatedBy;

	@Column(name = "Created_By")
	private Integer createdBy;

	@Column(name = "Blocked_Reason")
	private String blockedReason;

	@Column(name = "Blocked_Code")
	private String blockedCode;

	@Column(name = "Meta_Defender")
	private String metaDefender;

	public Integer getUploadFileId() {
		return uploadFileId;
	}

	public void setUploadFileId(Integer uploadFileId) {
		this.uploadFileId = uploadFileId;
	}

	public Integer getInvoiceGroupId() {
		return invoiceGroupId;
	}

	public void setInvoiceGroupId(Integer invoiceGroupId) {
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

	public Integer getIsDeleted() {
		return isDeleted;
	}

	public void setIsDeleted(Integer isDeleted) {
		this.isDeleted = isDeleted;
	}

	public Date getCreatedOn() {
		return createdOn;
	}

	public void setCreatedOn(Date createdOn) {
		this.createdOn = createdOn;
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

	public Integer getCreatedBy() {
		return createdBy;
	}

	public void setCreatedBy(Integer createdBy) {
		this.createdBy = createdBy;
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
