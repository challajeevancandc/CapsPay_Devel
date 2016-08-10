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
@Table(name = "Ps_Deduction")
public class PsDeduction implements Serializable {

	private static final long serialVersionUID = 1L;

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Ps_Deduction_Id")
	private Long psDeductionId;

	@Column(name = "Pay_Sheet_Id")
	private Long paySheetId;

	@Column(name = "Eor_Employee_Garnishment_Id")
	private Integer eorEmployeeGarnishmentId;

	@Column(name = "Eor_Employee_Minor_Trust_Fund_Id")
	private Integer eorEmployeeMtfId;

	@Column(name = "Deduction_Date")
	private String deductionDate;

	@Column(name = "Amount")
	private BigDecimal deductionAmount;

	@Column(name = "Calc_By")
	private String calcBy;

	@Column(name = "Amount_Calculated_On")
	private BigDecimal amountCalculatedOn;

	@Column(name = "Is_Not_Taken")
	private int isNotTaken = 0;

	@Column(name = "Is_Deleted")
	private int isDeleted = 0;

	@Column(name = "Update_Count")
	private int updateCount = 0;

	@Column(name = "Created_On")
	private Date createdOn;
	
	@Column(name = "Updated_On")
	private Date updatedOn;

	@Column(name = "Updated_By")
	private Integer updatedBy;
	
	@Column(name = "Work_Period")
	private Integer workPeriod;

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

}
