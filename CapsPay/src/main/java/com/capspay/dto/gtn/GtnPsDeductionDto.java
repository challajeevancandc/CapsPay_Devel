package com.capspay.dto.gtn;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.Date;

public class GtnPsDeductionDto implements Serializable {

	private static final long serialVersionUID = 1L;

	private Long psDeductionId;

	private Long paySheetId;

	private Integer eorEmployeeGarnishmentId;

	private Integer eorEmployeeMtfId;

	private String deductionDate;

	private BigDecimal deductionAmount;

	private String calcBy;

	private BigDecimal amountCalculatedOn;

	private int isNotTaken = 0;

	private int isDeleted = 0;

	private int updateCount = 0;

	private Date createdOn;

	private Date updatedOn;

	private Integer updatedBy;
	
	private Integer workPeriod;
	
	private BigDecimal remainingAmount = BigDecimal.ZERO;
	
	private int garnishmentTypeId;

	private Integer eorEmployeeId;
	
	public Long getPsDeductionId() {
		return psDeductionId;
	}

	public void setPsDeductionId(Long psDeductionId) {
		this.psDeductionId = psDeductionId;
	}

	public Long getPaySheetId() {
		return paySheetId;
	}

	public void setPaySheetId(Long paySheetId) {
		this.paySheetId = paySheetId;
	}

	public Integer getEorEmployeeGarnishmentId() {
		return eorEmployeeGarnishmentId;
	}

	public void setEorEmployeeGarnishmentId(Integer eorEmployeeGarnishmentId) {
		this.eorEmployeeGarnishmentId = eorEmployeeGarnishmentId;
	}

	public Integer getEorEmployeeMtfId() {
		return eorEmployeeMtfId;
	}

	public void setEorEmployeeMtfId(Integer eorEmployeeMtfId) {
		this.eorEmployeeMtfId = eorEmployeeMtfId;
	}

	public String getDeductionDate() {
		return deductionDate;
	}

	public void setDeductionDate(String deductionDate) {
		this.deductionDate = deductionDate;
	}

	public BigDecimal getDeductionAmount() {
		return deductionAmount;
	}

	public void setDeductionAmount(BigDecimal deductionAmount) {
		this.deductionAmount = deductionAmount;
	}

	public String getCalcBy() {
		return calcBy;
	}

	public void setCalcBy(String calcBy) {
		this.calcBy = calcBy;
	}

	public BigDecimal getAmountCalculatedOn() {
		return amountCalculatedOn;
	}

	public void setAmountCalculatedOn(BigDecimal amountCalculatedOn) {
		this.amountCalculatedOn = amountCalculatedOn;
	}

	public int getIsNotTaken() {
		return isNotTaken;
	}

	public void setIsNotTaken(int isNotTaken) {
		this.isNotTaken = isNotTaken;
	}

	public int getIsDeleted() {
		return isDeleted;
	}

	public void setIsDeleted(int isDeleted) {
		this.isDeleted = isDeleted;
	}

	public int getUpdateCount() {
		return updateCount;
	}

	public void setUpdateCount(int updateCount) {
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

	public Integer getWorkPeriod() {
		return workPeriod;
	}

	public void setWorkPeriod(Integer workPeriod) {
		this.workPeriod = workPeriod;
	}

	public BigDecimal getRemainingAmount() {
		return remainingAmount;
	}

	public void setRemainingAmount(BigDecimal remainingAmount) {
		this.remainingAmount = remainingAmount;
	}

	public int getGarnishmentTypeId() {
		return garnishmentTypeId;
	}

	public void setGarnishmentTypeId(int garnishmentTypeId) {
		this.garnishmentTypeId = garnishmentTypeId;
	}

	public Integer getEorEmployeeId() {
		return eorEmployeeId;
	}

	public void setEorEmployeeId(Integer eorEmployeeId) {
		this.eorEmployeeId = eorEmployeeId;
	}

}
