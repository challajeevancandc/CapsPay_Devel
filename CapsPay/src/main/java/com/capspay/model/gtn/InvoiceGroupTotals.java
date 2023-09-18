package com.capspay.model.gtn;

import java.io.Serializable;
import java.sql.Date;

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
}
