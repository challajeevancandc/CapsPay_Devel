package com.capspay.model.batch;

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
@Table(name = "Pa_Batch_Deduction")
public class BatchDeduction implements Serializable {

    private static final long serialVersionUID = 4121740290761513580L;

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "Batch_Deduction_Id")
    private Integer batchDeductionId;

    @Column(name = "Batch_Id")
    private Integer batchId;

    @Column(name = "Deduction_Type_Id")
    private Integer deductionTypeId;

    @Column(name = "Deduction_Date")
    private Date deductionDate;

    @Column(name = "Is_Billable_Deduction")
    private Integer isBillableDeduction;

    @Column(name = "Tk1_Val")
    private String tk1Value;

    @Column(name = "Tk2_Val")
    private String tk2Value;

    @Column(name = "Tk3_Val")
    private String tk3Value;

    @Column(name = "Tk4_Val")
    private String tk4Value;

    @Column(name = "Tk5_Val")
    private String tk5Value;

    @Column(name = "Tk6_Val")
    private String tk6Value;

    @Column(name = "Tk7_Val")
    private String tk7Value;

    @Column(name = "Tk8_Val")
    private String tk8Value;

    @Column(name = "Tk9_Val")
    private String tk9Value;

    @Column(name = "Tk10_Val")
    private String tk10Value;

    @Column(name = "Calc_By")
    private String calculateBy;

    @Column(name = "Calc_Rate", precision = 16, scale = 4)
    private BigDecimal calculateRate;

    @Column(name = "Pr_Vendor_Id")
    private Integer vendorId;

    @Column(name = "Note")
    private String note;

    @Column(name = "Is_Deleted")
    private Integer deleted;

    @Column(name = "Update_Count")
    private Integer updateCount;

    @Column(name = "Created_On")
    private Date createDatetime;

    @Column(name = "Updated_On")
    private Date updateDatetime;

    @Column(name = "Updated_By")
    private Integer updateUser;

    public Integer getBatchDeductionId() {
	return batchDeductionId;
    }

    public void setBatchDeductionId(Integer batchDeductionId) {
	this.batchDeductionId = batchDeductionId;
    }

    public Integer getBatchId() {
	return batchId;
    }

    public void setBatchId(Integer batchId) {
	this.batchId = batchId;
    }

    public Integer getDeductionTypeId() {
	return deductionTypeId;
    }

    public void setDeductionTypeId(Integer deductionTypeId) {
	this.deductionTypeId = deductionTypeId;
    }

    public Date getDeductionDate() {
	return deductionDate;
    }

    public void setDeductionDate(Date deductionDate) {
	this.deductionDate = deductionDate;
    }

    public Integer getIsBillableDeduction() {
	return isBillableDeduction;
    }

    public void setIsBillableDeduction(Integer isBillableDeduction) {
	this.isBillableDeduction = isBillableDeduction;
    }

    public String getTk1Value() {
	return tk1Value;
    }

    public void setTk1Value(String tk1Value) {
	this.tk1Value = tk1Value;
    }

    public String getTk2Value() {
	return tk2Value;
    }

    public void setTk2Value(String tk2Value) {
	this.tk2Value = tk2Value;
    }

    public String getTk3Value() {
	return tk3Value;
    }

    public void setTk3Value(String tk3Value) {
	this.tk3Value = tk3Value;
    }

    public String getTk4Value() {
	return tk4Value;
    }

    public void setTk4Value(String tk4Value) {
	this.tk4Value = tk4Value;
    }

    public String getTk5Value() {
	return tk5Value;
    }

    public void setTk5Value(String tk5Value) {
	this.tk5Value = tk5Value;
    }

    public String getTk6Value() {
	return tk6Value;
    }

    public void setTk6Value(String tk6Value) {
	this.tk6Value = tk6Value;
    }

    public String getTk7Value() {
	return tk7Value;
    }

    public void setTk7Value(String tk7Value) {
	this.tk7Value = tk7Value;
    }

    public String getTk8Value() {
	return tk8Value;
    }

    public void setTk8Value(String tk8Value) {
	this.tk8Value = tk8Value;
    }

    public String getTk9Value() {
	return tk9Value;
    }

    public void setTk9Value(String tk9Value) {
	this.tk9Value = tk9Value;
    }

    public String getTk10Value() {
	return tk10Value;
    }

    public void setTk10Value(String tk10Value) {
	this.tk10Value = tk10Value;
    }

    public String getCalculateBy() {
	return calculateBy;
    }

    public void setCalculateBy(String calculateBy) {
	this.calculateBy = calculateBy;
    }

    public BigDecimal getCalculateRate() {
	return calculateRate;
    }

    public void setCalculateRate(BigDecimal calculateRate) {
	this.calculateRate = calculateRate;
    }

    public Integer getVendorId() {
	return vendorId;
    }

    public void setVendorId(Integer vendorId) {
	this.vendorId = vendorId;
    }

    public String getNote() {
	return note;
    }

    public void setNote(String note) {
	this.note = note;
    }

    public Integer getDeleted() {
	return deleted;
    }

    public void setDeleted(Integer deleted) {
	this.deleted = deleted;
    }

    public Integer getUpdateCount() {
	return updateCount;
    }

    public void setUpdateCount(Integer updateCount) {
	this.updateCount = updateCount;
    }

    public Date getCreateDatetime() {
	return createDatetime;
    }

    public void setCreateDatetime(Date createDatetime) {
	this.createDatetime = createDatetime;
    }

    public Date getUpdateDatetime() {
	return updateDatetime;
    }

    public void setUpdateDatetime(Date updateDatetime) {
	this.updateDatetime = updateDatetime;
    }

    public Integer getUpdateUser() {
	return updateUser;
    }

    public void setUpdateUser(Integer updateUser) {
	this.updateUser = updateUser;
    }

}
