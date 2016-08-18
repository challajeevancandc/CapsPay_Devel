package com.capspay.dto.gtn;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.Date;

public class GtnGarnishmentCreditDto implements Serializable {

	private static final long serialVersionUID = 1L;

	private Integer eorEmployeeGarnishmentCreditId;

	private Integer eorEmployeeGarnishmentId;

	private Long invoiceGroupId;

	private Integer timecardDeductionId;

	private BigDecimal amount;

	private Integer isDeleted;

	private Integer updateCount;

	private Date createdOn;

	private Date updatedOn;

	private Integer updatedBy;
	
	private Long paySheetId;
	
	private Integer eorEmployeeId;
	
	private int garnishmentTypeId;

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
