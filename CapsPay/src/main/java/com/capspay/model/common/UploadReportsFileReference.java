package com.capspay.model.common;

import java.io.Serializable;
import java.util.Date;

import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.Table;

@Entity
@Table(name = "Upload_Reports_File_Reference")

public class UploadReportsFileReference implements Serializable{

		private static final long serialVersionUID = 1L;
		
	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Upload_Reports_File_Reference_Id")
	private Long uploadReportsFileReferenceId;
	
	@Column(name = "Invoice_Group_Id")
	private Long invoiceGroupId;
	
	@Column(name = "Report_File_Name")
	private String reportFileName;
	
	@Column(name = "File_Reference_Id")
	private String fileReferenceId;
	
	@Column(name = "Is_Deleted")
	private Integer deleted;
	
	@Column(name = "Created_By")
	private Integer createdBy;
	
	@Column(name = "Created_On")
	private Date createdOn;
	
	@Column(name = "Report_Id")
	private Integer reportId;

	public String getFileReferenceId() {
		return fileReferenceId;
	}

	public void setFileReferenceId(String fileReferenceId) {
		this.fileReferenceId = fileReferenceId;
	}

	public String getReportFileName() {
		return reportFileName;
	}

	public void setReportFileName(String reportFileName) {
		this.reportFileName = reportFileName;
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

	public Long getInvoiceGroupId() {
		return invoiceGroupId;
	}

	public void setInvoiceGroupId(Long invoiceGroupId) {
		this.invoiceGroupId = invoiceGroupId;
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


									


