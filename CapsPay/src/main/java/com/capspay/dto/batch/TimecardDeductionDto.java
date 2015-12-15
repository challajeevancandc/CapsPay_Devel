package com.capspay.dto.batch;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.Date;

/**
 * @author apuppala
 */
public class TimecardDeductionDto implements Serializable {

    private static final long serialVersionUID = 421523029137670403L;

    private Integer timecardDeductionId;
    private Integer timecardHeaderId;
    private Integer deductionTypeId;
    private Integer eorEmployeeDeductionId;
    private Integer contractUnionDeductionId;
    private Integer batchDeductionId;
    private Integer eorEmployeeGarnishmentId;
    private Integer eorEmployeeMinorTrustFundId;
    private Integer clientProductionJobNumberId;
    private Date deductionDate;
    private BigDecimal amount;
    private BigDecimal calculatedOn;
    private Integer isNotTaken;
    private Integer isOneTimeDeduction;
    private Integer isZeroNetCheck;
    private String calculateBy;
    private BigDecimal calculateRate;
    private Integer vendorId;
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
    private String note;
    private String bankAccount;
    private String bankRoute;
    private Integer deleted;
    private Integer updateCount;
    private Date createDatetime;
    private Date updateDatetime;
    private Integer updateUser;
    private String userId;
    private Integer batchId;

    public Integer getTimecardDeductionId() {
	return timecardDeductionId;
    }

    public void setTimecardDeductionId(Integer timecardDeductionId) {
	this.timecardDeductionId = timecardDeductionId;
    }

    public Integer getTimecardHeaderId() {
	return timecardHeaderId;
    }

    public void setTimecardHeaderId(Integer timecardHeaderId) {
	this.timecardHeaderId = timecardHeaderId;
    }

    public Integer getDeductionTypeId() {
	return deductionTypeId;
    }

    public void setDeductionTypeId(Integer deductionTypeId) {
	this.deductionTypeId = deductionTypeId;
    }

    public Integer getEorEmployeeDeductionId() {
	return eorEmployeeDeductionId;
    }

    public void setEorEmployeeDeductionId(Integer eorEmployeeDeductionId) {
	this.eorEmployeeDeductionId = eorEmployeeDeductionId;
    }

    public Integer getContractUnionDeductionId() {
	return contractUnionDeductionId;
    }

    public void setContractUnionDeductionId(Integer contractUnionDeductionId) {
	this.contractUnionDeductionId = contractUnionDeductionId;
    }

    public Integer getBatchDeductionId() {
	return batchDeductionId;
    }

    public void setBatchDeductionId(Integer batchDeductionId) {
	this.batchDeductionId = batchDeductionId;
    }

    public Integer getEorEmployeeGarnishmentId() {
	return eorEmployeeGarnishmentId;
    }

    public void setEorEmployeeGarnishmentId(Integer eorEmployeeGarnishmentId) {
	this.eorEmployeeGarnishmentId = eorEmployeeGarnishmentId;
    }

    public Integer getEorEmployeeMinorTrustFundId() {
	return eorEmployeeMinorTrustFundId;
    }

    public void setEorEmployeeMinorTrustFundId(Integer eorEmployeeMinorTrustFundId) {
	this.eorEmployeeMinorTrustFundId = eorEmployeeMinorTrustFundId;
    }

    public Integer getClientProductionJobNumberId() {
	return clientProductionJobNumberId;
    }

    public void setClientProductionJobNumberId(Integer clientProductionJobNumberId) {
	this.clientProductionJobNumberId = clientProductionJobNumberId;
    }

    public Date getDeductionDate() {
	return deductionDate;
    }

    public void setDeductionDate(Date deductionDate) {
	this.deductionDate = deductionDate;
    }

    public BigDecimal getAmount() {
	return amount;
    }

    public void setAmount(BigDecimal amount) {
	this.amount = amount;
    }

    public BigDecimal getCalculatedOn() {
	return calculatedOn;
    }

    public void setCalculatedOn(BigDecimal calculatedOn) {
	this.calculatedOn = calculatedOn;
    }

    public Integer getIsNotTaken() {
	return isNotTaken;
    }

    public void setIsNotTaken(Integer isNotTaken) {
	this.isNotTaken = isNotTaken;
    }

    public Integer getIsOneTimeDeduction() {
	return isOneTimeDeduction;
    }

    public void setIsOneTimeDeduction(Integer isOneTimeDeduction) {
	this.isOneTimeDeduction = isOneTimeDeduction;
    }

    public Integer getIsZeroNetCheck() {
	return isZeroNetCheck;
    }

    public void setIsZeroNetCheck(Integer isZeroNetCheck) {
	this.isZeroNetCheck = isZeroNetCheck;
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

    public String getNote() {
	return note;
    }

    public void setNote(String note) {
	this.note = note;
    }

    public String getBankAccount() {
	return bankAccount;
    }

    public void setBankAccount(String bankAccount) {
	this.bankAccount = bankAccount;
    }

    public String getBankRoute() {
	return bankRoute;
    }

    public void setBankRoute(String bankRoute) {
	this.bankRoute = bankRoute;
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

    public Integer getBatchId() {
	return batchId;
    }

    public void setBatchId(Integer batchId) {
	this.batchId = batchId;
    }

}
