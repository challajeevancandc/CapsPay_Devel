package com.capspay.dto.gtn;

import java.io.Serializable;
import java.sql.Date;

public class GtnInvoiceGroupTotalsDto implements Serializable{
	
	private static final long serialVersionUID = 1L;
	
	private Long invoiceGroupId;
	private Integer reportId;
	private String spName;
	private Double invoiceTotal;
	private String CreatedOn;
	private Integer createdBy;
	private Integer subReportId;
	private Integer isDeleted;
	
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
	public String getSpName() {
		return spName;
	}
	public void setSpName(String spName) {
		this.spName = spName;
	}

	public String getCreatedOn() {
		return CreatedOn;
	}
	public void setCreatedOn(String createdOn) {
		CreatedOn = createdOn;
	}
	
	public Integer getCreatedBy() {
		return createdBy;
	}
	public void setCreatedBy(Integer createdBy) {
		this.createdBy = createdBy;
	}
	public Integer getSubReportId() {
		return subReportId;
	}
	public void setSubReportId(Integer subReportId) {
		this.subReportId = subReportId;
	}
	public Double getInvoiceTotal() {
		return invoiceTotal;
	}
	public void setInvoiceTotal(Double invoiceTotal) {
		this.invoiceTotal = invoiceTotal;
	}
	public Integer getIsDeleted() {
		return isDeleted;
	}
	public void setIsDeleted(Integer isDeleted) {
		this.isDeleted = isDeleted;
	}	
}
