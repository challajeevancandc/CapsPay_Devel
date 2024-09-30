package com.capspay.model.gtn;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.Date;

import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.Table;

import com.capspay.utils.ApplicationConstants;

@Entity
@Table(name = "Pr_Invoice")
public class Invoice implements Serializable {

	private static final long serialVersionUID = 1L;

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Invoice_Id")
	private Long invoiceId;

	@Column(name = "Invoice_Group_Id")
	private Long invoiceGroupId;

	@Column(name = "Invoice_Num")
	private String invoiceNumber;

	@Column(name = "Is_Deleted")
	private Integer isDeleted = 0;

	@Column(name = "Update_Count")
	private Integer updateCount = 0;

	@Column(name = "Created_On")
	private Date createdOn;

	@Column(name = "Updated_On")
	private Date updatedOn;

	@Column(name = "Updated_By")
	private Integer updatedBy;
	
	@Column(name = "Payment_Due_On")
	private String paymentDueOn;
	
	@Column(name = "Is_Payment_On_Hold")
	private Integer isPaymentOnHold = 0;
		
	@Column(name = "Invoice_Balance")
	private BigDecimal invoiceBalance = BigDecimal.ZERO;
	
	@Column(name = "Credit_Terms")
	private String CreditTerms = ApplicationConstants.EMPTY_STRING;

	@Column(name = "Sage_Exported_On")
	private Date sageExportedOn;
	
	

	public Long getInvoiceId() {
		return invoiceId;
	}

	public void setInvoiceId(Long invoiceId) {
		this.invoiceId = invoiceId;
	}

	public Long getInvoiceGroupId() {
		return invoiceGroupId;
	}

	public void setInvoiceGroupId(Long invoiceGroupId) {
		this.invoiceGroupId = invoiceGroupId;
	}

	public String getInvoiceNumber() {
		return invoiceNumber;
	}

	public void setInvoiceNumber(String invoiceNumber) {
		this.invoiceNumber = invoiceNumber;
	}

	public Integer getIsDeleted() {
		return isDeleted;
	}

	public void setIsDeleted(Integer isDeleted) {
		this.isDeleted = isDeleted;
	}

	public Integer getUpdateCount() {
		return updateCount;
	}

	public void setUpdateCount(Integer updateCount) {
		this.updateCount = updateCount;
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

	public String getPaymentDueOn() {
		return paymentDueOn;
	}

	public void setPaymentDueOn(String paymentDueOn) {
		this.paymentDueOn = paymentDueOn;
	}

	public Integer getIsPaymentOnHold() {
		return isPaymentOnHold;
	}

	public void setIsPaymentOnHold(Integer isPaymentOnHold) {
		this.isPaymentOnHold = isPaymentOnHold;
	}

	public BigDecimal getInvoiceBalance() {
		return invoiceBalance;
	}

	public void setInvoiceBalance(BigDecimal invoiceBalance) {
		this.invoiceBalance = invoiceBalance;
	}

	public String getCreditTerms() {
		return CreditTerms;
	}

	public void setCreditTerms(String creditTerms) {
		CreditTerms = creditTerms;
	}

	public Date getSageExportedOn() {
		return sageExportedOn;
	}

	public void setSageExportedOn(Date sageExportedOn) {
		this.sageExportedOn = sageExportedOn;
	}
}
