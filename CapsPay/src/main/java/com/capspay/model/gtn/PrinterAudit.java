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
@Table(name = "Rp_Print_Audit")
public class PrinterAudit implements Serializable {
	
	/**
	 * 
	 */
	private static final long serialVersionUID = -1063039528679279224L;

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Print_Audit_Id")
	private Integer printAuditId;
	
	@Column(name = "Report_Audit_Id")
	private Integer reportAuditId;
	
	@Column(name = "Invoice_Group_Id")
	private Long invoiceGroupId;
	
	@Column(name = "Office_Id")
	private Integer officeId;
	
	@Column(name = "File_Name")
	private String fileName;
	
	@Column(name = "Report_Name_Id")
	private String reportNameId;
	
	@Column(name = "Printer_Name")
	private String printerName;
	
	@Column(name = "Report_Type")
	private String reportType;
	
	@Column(name = "Is_Error")
	private boolean isError;
	
	@Column(name = "Err_Msg")
	private String errorMessage;	
	
	@Column(name = "Created_On")
	private Date createdOn;
	
	@Column(name = "Updated_By")
	private int updatedBy;

	public Integer getPrintAuditId() {
		return printAuditId;
	}

	public void setPrintAuditId(Integer printAuditId) {
		this.printAuditId = printAuditId;
	}

	public Integer getReportAuditId() {
		return reportAuditId;
	}

	public void setReportAuditId(Integer reportAuditId) {
		this.reportAuditId = reportAuditId;
	}

	public Long getInvoiceGroupId() {
		return invoiceGroupId;
	}

	public void setInvoiceGroupId(Long invoiceGroupId) {
		this.invoiceGroupId = invoiceGroupId;
	}

	public Integer getOfficeId() {
		return officeId;
	}

	public void setOfficeId(Integer officeId) {
		this.officeId = officeId;
	}

	public String getFileName() {
		return fileName;
	}

	public void setFileName(String fileName) {
		this.fileName = fileName;
	}

	public String getReportNameId() {
		return reportNameId;
	}

	public void setReportNameId(String reportNameId) {
		this.reportNameId = reportNameId;
	}

	public String getPrinterName() {
		return printerName;
	}

	public void setPrinterName(String printerName) {
		this.printerName = printerName;
	}

	public String getReportType() {
		return reportType;
	}

	public void setReportType(String reportType) {
		this.reportType = reportType;
	}

	public boolean isError() {
		return isError;
	}

	public void setError(boolean isError) {
		this.isError = isError;
	}

	public String getErrorMessage() {
		return errorMessage;
	}

	public void setErrorMessage(String errorMessage) {
		this.errorMessage = errorMessage;
	}

	public Date getCreatedOn() {
		return createdOn;
	}

	public void setCreatedOn(Date createdOn) {
		this.createdOn = createdOn;
	}

	public int getUpdatedBy() {
		return updatedBy;
	}

	public void setUpdatedBy(int updatedBy) {
		this.updatedBy = updatedBy;
	} 
	
}
