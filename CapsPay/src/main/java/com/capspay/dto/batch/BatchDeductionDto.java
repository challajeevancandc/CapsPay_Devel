package com.capspay.dto.batch;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.Date;

public class BatchDeductionDto implements Serializable {

    private static final long serialVersionUID = 3863304501277911250L;

    private Integer batchDeductionId;
    private Integer batchId;
    private Integer deductionTypeId;
    private Date deductionDate;
    private Integer isBillableDeduction;
    private String tk1Value;
    private String tk2Value;
    private String tk3Value;
    private String tk4Value;
    private String tk5Value;
    private String tk6Value;
    private String tk7Value;
    private String tk8Value;
    private String tk9Value;
    private String tk10Value;
    private String calculateBy;
    private BigDecimal calculateRate;
    private Integer vendorId;
    private String note;
    private Integer deleted;
    private Integer updateCount;
    private Date createDatetime;
    private Date updateDatetime;
    private Integer updateUser;
    private String userId;

    private String description;
    private String vendorNumber;
    private String vendorName;
    private String vendorAddress;
    private String vendorCity;
    private String vendorState;
    private String vendorZip;
    private String vendorCountry;
    private String deductionType;
    private String batchStatus;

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

    public String getUserId() {
	return userId;
    }

    public void setUserId(String userId) {
	this.userId = userId;
    }

    public String getDescription() {
	return description;
    }

    public void setDescription(String description) {
	this.description = description;
    }

    public String getVendorNumber() {
	return vendorNumber;
    }

    public void setVendorNumber(String vendorNumber) {
	this.vendorNumber = vendorNumber;
    }

    public String getVendorName() {
	return vendorName;
    }

    public void setVendorName(String vendorName) {
	this.vendorName = vendorName;
    }

    public String getVendorAddress() {
	return vendorAddress;
    }

    public void setVendorAddress(String vendorAddress) {
	this.vendorAddress = vendorAddress;
    }

    public String getVendorCity() {
	return vendorCity;
    }

    public void setVendorCity(String vendorCity) {
	this.vendorCity = vendorCity;
    }

    public String getVendorState() {
	return vendorState;
    }

    public void setVendorState(String vendorState) {
	this.vendorState = vendorState;
    }

    public String getVendorZip() {
	return vendorZip;
    }

    public void setVendorZip(String vendorZip) {
	this.vendorZip = vendorZip;
    }

    public String getVendorCountry() {
	return vendorCountry;
    }

    public void setVendorCountry(String vendorCountry) {
	this.vendorCountry = vendorCountry;
    }

    public String getDeductionType() {
	return deductionType;
    }

    public void setDeductionType(String deductionType) {
	this.deductionType = deductionType;
    }

	public String getBatchStatus() {
		return batchStatus;
	}

	public void setBatchStatus(String batchStatus) {
		this.batchStatus = batchStatus;
	}

}
