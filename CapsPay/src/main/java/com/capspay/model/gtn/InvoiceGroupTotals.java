package com.capspay.model.gtn;

import java.io.Serializable;
import java.util.Date;
import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.Table;

import java.math.BigDecimal;

@Entity
@Table(name = "Invoice_Group_Totals")
public class InvoiceGroupTotals implements Serializable {
	
	private static final long serialVersionUID = 1L;
	
	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Invoice_Group_Totals_Id")
	private Long invoiceGroupTotalsId;
	
	@Column(name = "Invoice_Group_Id")
	private Long invoiceGroupId;
	
	@Column(name = "Report_Id")
	private Integer reportId;
	
	@Column(name = "SP_Name")
	private String spName;
	
	@Column(name = "Invoice_Total", precision = 18, scale = 2)
	private BigDecimal invoiceTotal;
	
//	@Column(name = "G_Gross", precision = 18, scale = 2)
//	private BigDbecimal gross;
	
	@Column(name = "Is_Deleted")
	private Integer isDeleted;
	
	@Column(name = "Created_On", updatable=false)
	private Date createdOn;
	
	@Column(name = "Created_By")
	private Integer createdBy;
	
	@Column(name = "Sub_Report_Id")
	private Integer subReportId;
	
	@Column(name = "Updated_On")
	private Date updatedOn;

	public Long getInvoiceGroupTotalsId() {
		return invoiceGroupTotalsId;
	}

	public void setInvoiceGroupTotalsId(Long invoiceGroupTotalsId) {
		this.invoiceGroupTotalsId = invoiceGroupTotalsId;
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

	public String getSpName() {
		return spName;
	}

	public void setSpName(String spName) {
		this.spName = spName;
	}

	public BigDecimal getInvoiceTotal() {
		return invoiceTotal;
	}

	public void setInvoiceTotal(BigDecimal invoiceTotal) {
		this.invoiceTotal = invoiceTotal;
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

	public void setCreatedOn(Date dateTime) {
		this.createdOn = dateTime;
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

	public Date getUpdatedOn() {
		return updatedOn;
	}

	public void setUpdatedOn(Date date) {
		this.updatedOn = date;
	}
	
	
}
