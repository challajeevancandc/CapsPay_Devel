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

@Entity
@Table(name = "Eo_Eor_Employee_Garnishment_Credit")
public class GarnishmentCredit implements Serializable {

	private static final long serialVersionUID = 1L;

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Eor_Employee_Garnishment_Credit_Id")
	private Integer eorEmployeeGarnishmentCreditId;

	@Column(name = "Eor_Employee_Garnishment_Id")
	private Integer eorEmployeeGarnishmentId;

	@Column(name = "Invoice_Group_Id")
	private Long invoiceGroupId;

	@Column(name = "Timecard_Deduction_Id")
	private Integer timecardDeductionId;
	
	@Column(name = "Eor_Employee_Id")
	private Integer eorEmployeeId;
	
	@Column(name = "Garnishment_Type_Id")
	private int garnishmentTypeId;

	@Column(name = "Pay_Sheet_Id")
	private Long paySheetId;

	@Column(name = "Amount")
	private BigDecimal amount;

	@Column(name = "Is_Deleted")
	private Integer isDeleted;

	@Column(name = "Update_Count")
	private Integer updateCount;

	@Column(name = "Created_On")
	private Date createdOn;

	@Column(name = "Updated_On")
	private Date updatedOn;

	@Column(name = "Updated_By")
	private Integer updatedBy;

	public Integer getEorEmployeeGarnishmentCreditId() {
		return eorEmployeeGarnishmentCreditId;
	}

	public void setEorEmployeeGarnishmentCreditId(Integer eorEmployeeGarnishmentCreditId) {
		this.eorEmployeeGarnishmentCreditId = eorEmployeeGarnishmentCreditId;
	}

	public Integer getEorEmployeeGarnishmentId() {
		return eorEmployeeGarnishmentId;
	}

	public void setEorEmployeeGarnishmentId(Integer eorEmployeeGarnishmentId) {
		this.eorEmployeeGarnishmentId = eorEmployeeGarnishmentId;
	}

	public Long getInvoiceGroupId() {
		return invoiceGroupId;
	}

	public void setInvoiceGroupId(Long invoiceGroupId) {
		this.invoiceGroupId = invoiceGroupId;
	}

	public Integer getTimecardDeductionId() {
		return timecardDeductionId;
	}

	public void setTimecardDeductionId(Integer timecardDeductionId) {
		this.timecardDeductionId = timecardDeductionId;
	}

	public BigDecimal getAmount() {
		return amount;
	}

	public void setAmount(BigDecimal amount) {
		this.amount = amount;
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

	public Long getPaySheetId() {
		return paySheetId;
	}

	public void setPaySheetId(Long paySheetId) {
		this.paySheetId = paySheetId;
	}

	public Integer getEorEmployeeId() {
		return eorEmployeeId;
	}

	public void setEorEmployeeId(Integer eorEmployeeId) {
		this.eorEmployeeId = eorEmployeeId;
	}

	public int getGarnishmentTypeId() {
		return garnishmentTypeId;
	}

	public void setGarnishmentTypeId(int garnishmentTypeId) {
		this.garnishmentTypeId = garnishmentTypeId;
	}

}
