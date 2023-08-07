package com.capspay.dto.projects;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.Date;

public class ProjectBatchFeeDto implements Serializable {

	private static final long serialVersionUID = -1752599433093424650L;

	private Integer projectBatchFeeId;
	private Integer projectId;
	private Integer feeTypeId;
	private Integer contractId;
	private Integer unionLocalId;
	private Integer isFlatFeeForBatch;
	private Integer isDefault;
	private BigDecimal rate;
	private BigDecimal amount;
	private BigDecimal minimumInvoiceAmount;
	private BigDecimal minimumPersonInvoiceAmount;
	private BigDecimal capPersonInvoiceAmount;
	private BigDecimal minimumPersonDayInvoiceAmount;
	private BigDecimal capPersonDayInvoiceAmount;
	private BigDecimal minimumPersonPeriodInvoiceAmount;
	private BigDecimal capPersonPeriodInvoiceAmount;
	private BigDecimal capTotalInvoiceAmount;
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
	private Integer deleted;
	private Integer updateCount;
	private Date createDatetime;
	private Date updateDatetime;
	private Integer updateUser;
	private String userId;
	private String unionId;
	private String feeType;
	private String contractName;
	private Integer isTechFee;
	private BigDecimal techFeeRate;
	private String effectiveDate;
	private String expiryDate;

	public Integer getProjectBatchFeeId() {
		return projectBatchFeeId;
	}

	public void setProjectBatchFeeId(Integer projectBatchFeeId) {
		this.projectBatchFeeId = projectBatchFeeId;
	}

	public Integer getProjectId() {
		return projectId;
	}

	public void setProjectId(Integer projectId) {
		this.projectId = projectId;
	}

	public Integer getFeeTypeId() {
		return feeTypeId;
	}

	public void setFeeTypeId(Integer feeTypeId) {
		this.feeTypeId = feeTypeId;
	}

	public Integer getContractId() {
		return contractId;
	}

	public void setContractId(Integer contractId) {
		this.contractId = contractId;
	}

	public Integer getUnionLocalId() {
		return unionLocalId;
	}

	public void setUnionLocalId(Integer unionLocalId) {
		this.unionLocalId = unionLocalId;
	}

	public Integer getIsFlatFeeForBatch() {
		return isFlatFeeForBatch;
	}

	public void setIsFlatFeeForBatch(Integer isFlatFeeForBatch) {
		this.isFlatFeeForBatch = isFlatFeeForBatch;
	}

	public Integer getIsDefault() {
		return isDefault;
	}

	public void setIsDefault(Integer isDefault) {
		this.isDefault = isDefault;
	}

	public BigDecimal getRate() {
		return rate;
	}

	public void setRate(BigDecimal rate) {
		this.rate = rate;
	}

	public BigDecimal getAmount() {
		return amount;
	}

	public void setAmount(BigDecimal amount) {
		this.amount = amount;
	}

	public BigDecimal getMinimumInvoiceAmount() {
		return minimumInvoiceAmount;
	}

	public void setMinimumInvoiceAmount(BigDecimal minimumInvoiceAmount) {
		this.minimumInvoiceAmount = minimumInvoiceAmount;
	}

	public BigDecimal getMinimumPersonInvoiceAmount() {
		return minimumPersonInvoiceAmount;
	}

	public void setMinimumPersonInvoiceAmount(BigDecimal minimumPersonInvoiceAmount) {
		this.minimumPersonInvoiceAmount = minimumPersonInvoiceAmount;
	}

	public BigDecimal getCapPersonInvoiceAmount() {
		return capPersonInvoiceAmount;
	}

	public void setCapPersonInvoiceAmount(BigDecimal capPersonInvoiceAmount) {
		this.capPersonInvoiceAmount = capPersonInvoiceAmount;
	}

	public BigDecimal getMinimumPersonDayInvoiceAmount() {
		return minimumPersonDayInvoiceAmount;
	}

	public void setMinimumPersonDayInvoiceAmount(BigDecimal minimumPersonDayInvoiceAmount) {
		this.minimumPersonDayInvoiceAmount = minimumPersonDayInvoiceAmount;
	}

	public BigDecimal getMinimumPersonPeriodInvoiceAmount() {
		return minimumPersonPeriodInvoiceAmount;
	}

	public void setMinimumPersonPeriodInvoiceAmount(BigDecimal minimumPersonPeriodInvoiceAmount) {
		this.minimumPersonPeriodInvoiceAmount = minimumPersonPeriodInvoiceAmount;
	}

	public BigDecimal getCapPersonPeriodInvoiceAmount() {
		return capPersonPeriodInvoiceAmount;
	}

	public void setCapPersonPeriodInvoiceAmount(BigDecimal capPersonPeriodInvoiceAmount) {
		this.capPersonPeriodInvoiceAmount = capPersonPeriodInvoiceAmount;
	}

	public BigDecimal getCapTotalInvoiceAmount() {
		return capTotalInvoiceAmount;
	}

	public void setCapTotalInvoiceAmount(BigDecimal capTotalInvoiceAmount) {
		this.capTotalInvoiceAmount = capTotalInvoiceAmount;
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

	public BigDecimal getCapPersonDayInvoiceAmount() {
		return capPersonDayInvoiceAmount;
	}

	public void setCapPersonDayInvoiceAmount(
			BigDecimal capPersonDayInvoiceAmount) {
		this.capPersonDayInvoiceAmount = capPersonDayInvoiceAmount;
	}

	public String getUnionId() {
		return unionId;
	}

	public void setUnionId(String unionId) {
		this.unionId = unionId;
	}

	public String getFeeType() {
		return feeType;
	}

	public void setFeeType(String feeType) {
		this.feeType = feeType;
	}

	public String getContractName() {
		return contractName;
	}

	public void setContractName(String contractName) {
		this.contractName = contractName;
	}

	public Integer getIsTechFee() {
		return isTechFee;
	}

	public void setIsTechFee(Integer isTechFee) {
		this.isTechFee = isTechFee;
	}

	public BigDecimal getTechFeeRate() {
		return techFeeRate;
	}

	public void setTechFeeRate(BigDecimal techFeeRate) {
		this.techFeeRate = techFeeRate;
	}

	public String getEffectiveDate() {
		return effectiveDate;
	}

	public void setEffectiveDate(String effectiveDate) {
		this.effectiveDate = effectiveDate;
	}

	public String getExpiryDate() {
		return expiryDate;
	}

	public void setExpiryDate(String expiryDate) {
		this.expiryDate = expiryDate;
	}

}
