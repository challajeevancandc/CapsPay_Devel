package com.capspay.dto.setup;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.Date;
import java.util.List;

public class FeeTypeDto implements Serializable {

	private static final long serialVersionUID = 9002790755128393248L;

	private Integer feeTypeId;
	private String feeType;
	private String description;
	private Integer accountId;
	private String glAccount;
	private Integer isGlBreakdown;
	private BigDecimal rate;
	private String rateType;
	private String employeeType;
	private Integer overheadTypeId;
	private Integer costCodeOverheadTypeId;
	private Integer uploadFilesOverheadTypeId;
	private Integer contractId;
	private Integer unionLocalId;
	private Integer isBasedOnWorkersCompensationType;
	private Integer isExcludeWorkersCompensationType;
	private Integer isReplaceBillingTaxes;
	private Integer isBasedOnLocation;
	private Integer isCalculateOnTaxableGross;
	private Integer isCalculateOnNonTaxableGross;
	private Integer isCalculateOnTaxableExpenses;
	private Integer isCalculateOnNonTaxableExpenses;
	private Integer isCalculateOnFringes;
	private Integer isCalculateOnWorkersCompensation;
	private Integer isCalculateOnTaxes;
	private Integer isCalculateOnInvoiceTotal;
	private Integer isAllowForBatch;
	private String status;
	private BigDecimal notBeforeClientTotalGross;
	private Integer notBeforeClientPayrollWeeks;
	private String notBeforePayDate;
	private BigDecimal minInvoiceAmount;
	private BigDecimal minPersonInvoiceAmount;
	private BigDecimal capPersonInvoiceAmount;
	private BigDecimal minPersonDayInvoiceAmount;
	private BigDecimal capPersonDayInvoiceAmount;
	private BigDecimal minPersonPeriodInvoiceAmount;
	private BigDecimal capPersonPeriodInvoiceAmount;
	private BigDecimal capTotalInvoiceAmount;
	private BigDecimal capPersonYTDAmount;
	private Date createDatetime;
	private Integer deleted = 0;
	private Integer updateCount = 0;
	private Date updateDatetime;
	private Integer updateUser;
	private String userId;
	private List<FeeWorkersCompensationDto> feeWorkersCompensationDtoList;

	private String overheadType;
	private String costCodeOverheadType;
	private String uploadFilesOverheadType;
	private Integer debitGLAccountId;
	private Integer creditGLAccountId;
	private BigDecimal capsSWRate;
	private BigDecimal paiSWRate;
	private Integer rebateDebitGLAccountId;
	private Integer rebateCreditGLAccountId;
	private Integer isTechFee;
	private BigDecimal techFeeRate;
	private Integer isSendToAP;
	private Integer isSendToAR;

	public Integer getFeeTypeId() {
		return feeTypeId;
	}

	public void setFeeTypeId(Integer feeTypeId) {
		this.feeTypeId = feeTypeId;
	}

	public String getFeeType() {
		return feeType;
	}

	public void setFeeType(String feeType) {
		this.feeType = feeType;
	}

	public String getDescription() {
		return description;
	}

	public void setDescription(String description) {
		this.description = description;
	}

	public Integer getAccountId() {
		return accountId;
	}

	public void setAccountId(Integer accountId) {
		this.accountId = accountId;
	}

	public String getGlAccount() {
		return glAccount;
	}

	public void setGlAccount(String glAccount) {
		this.glAccount = glAccount;
	}

	public Integer getIsGlBreakdown() {
		return isGlBreakdown;
	}

	public void setIsGlBreakdown(Integer isGlBreakdown) {
		this.isGlBreakdown = isGlBreakdown;
	}

	public BigDecimal getRate() {
		return rate;
	}

	public void setRate(BigDecimal rate) {
		this.rate = rate;
	}

	public String getRateType() {
		return rateType;
	}

	public void setRateType(String rateType) {
		this.rateType = rateType;
	}

	public String getEmployeeType() {
		return employeeType;
	}

	public void setEmployeeType(String employeeType) {
		this.employeeType = employeeType;
	}

	public Integer getOverheadTypeId() {
		return overheadTypeId;
	}

	public void setOverheadTypeId(Integer overheadTypeId) {
		this.overheadTypeId = overheadTypeId;
	}

	public Integer getCostCodeOverheadTypeId() {
		return costCodeOverheadTypeId;
	}

	public void setCostCodeOverheadTypeId(Integer costCodeOverheadTypeId) {
		this.costCodeOverheadTypeId = costCodeOverheadTypeId;
	}

	public Integer getUploadFilesOverheadTypeId() {
		return uploadFilesOverheadTypeId;
	}

	public void setUploadFilesOverheadTypeId(Integer uploadFilesOverheadTypeId) {
		this.uploadFilesOverheadTypeId = uploadFilesOverheadTypeId;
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

	public Integer getIsBasedOnWorkersCompensationType() {
		return isBasedOnWorkersCompensationType;
	}

	public void setIsBasedOnWorkersCompensationType(Integer isBasedOnWorkersCompensationType) {
		this.isBasedOnWorkersCompensationType = isBasedOnWorkersCompensationType;
	}

	public Integer getIsExcludeWorkersCompensationType() {
		return isExcludeWorkersCompensationType;
	}

	public void setIsExcludeWorkersCompensationType(Integer isExcludeWorkersCompensationType) {
		this.isExcludeWorkersCompensationType = isExcludeWorkersCompensationType;
	}

	public Integer getIsReplaceBillingTaxes() {
		return isReplaceBillingTaxes;
	}

	public void setIsReplaceBillingTaxes(Integer isReplaceBillingTaxes) {
		this.isReplaceBillingTaxes = isReplaceBillingTaxes;
	}

	public Integer getIsBasedOnLocation() {
		return isBasedOnLocation;
	}

	public void setIsBasedOnLocation(Integer isBasedOnLocation) {
		this.isBasedOnLocation = isBasedOnLocation;
	}

	public Integer getIsCalculateOnTaxableGross() {
		return isCalculateOnTaxableGross;
	}

	public void setIsCalculateOnTaxableGross(Integer isCalculateOnTaxableGross) {
		this.isCalculateOnTaxableGross = isCalculateOnTaxableGross;
	}

	public Integer getIsCalculateOnNonTaxableGross() {
		return isCalculateOnNonTaxableGross;
	}

	public void setIsCalculateOnNonTaxableGross(
			Integer isCalculateOnNonTaxableGross) {
		this.isCalculateOnNonTaxableGross = isCalculateOnNonTaxableGross;
	}

	public Integer getIsCalculateOnTaxableExpenses() {
		return isCalculateOnTaxableExpenses;
	}

	public void setIsCalculateOnTaxableExpenses(
			Integer isCalculateOnTaxableExpenses) {
		this.isCalculateOnTaxableExpenses = isCalculateOnTaxableExpenses;
	}

	public Integer getIsCalculateOnNonTaxableExpenses() {
		return isCalculateOnNonTaxableExpenses;
	}

	public void setIsCalculateOnNonTaxableExpenses(
			Integer isCalculateOnNonTaxableExpenses) {
		this.isCalculateOnNonTaxableExpenses = isCalculateOnNonTaxableExpenses;
	}

	public Integer getIsCalculateOnFringes() {
		return isCalculateOnFringes;
	}

	public void setIsCalculateOnFringes(Integer isCalculateOnFringes) {
		this.isCalculateOnFringes = isCalculateOnFringes;
	}

	public Integer getIsCalculateOnWorkersCompensation() {
		return isCalculateOnWorkersCompensation;
	}

	public void setIsCalculateOnWorkersCompensation(
			Integer isCalculateOnWorkersCompensation) {
		this.isCalculateOnWorkersCompensation = isCalculateOnWorkersCompensation;
	}

	public Integer getIsCalculateOnTaxes() {
		return isCalculateOnTaxes;
	}

	public void setIsCalculateOnTaxes(Integer isCalculateOnTaxes) {
		this.isCalculateOnTaxes = isCalculateOnTaxes;
	}

	public Integer getIsCalculateOnInvoiceTotal() {
		return isCalculateOnInvoiceTotal;
	}

	public void setIsCalculateOnInvoiceTotal(Integer isCalculateOnInvoiceTotal) {
		this.isCalculateOnInvoiceTotal = isCalculateOnInvoiceTotal;
	}

	public Integer getIsAllowForBatch() {
		return isAllowForBatch;
	}

	public void setIsAllowForBatch(Integer isAllowForBatch) {
		this.isAllowForBatch = isAllowForBatch;
	}

	public String getStatus() {
		return status;
	}

	public void setStatus(String status) {
		this.status = status;
	}

	public BigDecimal getNotBeforeClientTotalGross() {
		return notBeforeClientTotalGross;
	}

	public void setNotBeforeClientTotalGross(
			BigDecimal notBeforeClientTotalGross) {
		this.notBeforeClientTotalGross = notBeforeClientTotalGross;
	}

	public Integer getNotBeforeClientPayrollWeeks() {
		return notBeforeClientPayrollWeeks;
	}

	public void setNotBeforeClientPayrollWeeks(
			Integer notBeforeClientPayrollWeeks) {
		this.notBeforeClientPayrollWeeks = notBeforeClientPayrollWeeks;
	}

	public String getNotBeforePayDate() {
		return notBeforePayDate;
	}

	public void setNotBeforePayDate(String notBeforePayDate) {
		this.notBeforePayDate = notBeforePayDate;
	}

	public BigDecimal getMinInvoiceAmount() {
		return minInvoiceAmount;
	}

	public void setMinInvoiceAmount(BigDecimal minInvoiceAmount) {
		this.minInvoiceAmount = minInvoiceAmount;
	}

	public BigDecimal getMinPersonInvoiceAmount() {
		return minPersonInvoiceAmount;
	}

	public void setMinPersonInvoiceAmount(BigDecimal minPersonInvoiceAmount) {
		this.minPersonInvoiceAmount = minPersonInvoiceAmount;
	}

	public BigDecimal getCapPersonInvoiceAmount() {
		return capPersonInvoiceAmount;
	}

	public void setCapPersonInvoiceAmount(BigDecimal capPersonInvoiceAmount) {
		this.capPersonInvoiceAmount = capPersonInvoiceAmount;
	}

	public BigDecimal getMinPersonDayInvoiceAmount() {
		return minPersonDayInvoiceAmount;
	}

	public void setMinPersonDayInvoiceAmount(
			BigDecimal minPersonDayInvoiceAmount) {
		this.minPersonDayInvoiceAmount = minPersonDayInvoiceAmount;
	}

	public BigDecimal getCapPersonDayInvoiceAmount() {
		return capPersonDayInvoiceAmount;
	}

	public void setCapPersonDayInvoiceAmount(
			BigDecimal capPersonDayInvoiceAmount) {
		this.capPersonDayInvoiceAmount = capPersonDayInvoiceAmount;
	}

	public BigDecimal getMinPersonPeriodInvoiceAmount() {
		return minPersonPeriodInvoiceAmount;
	}

	public void setMinPersonPeriodInvoiceAmount(
			BigDecimal minPersonPeriodInvoiceAmount) {
		this.minPersonPeriodInvoiceAmount = minPersonPeriodInvoiceAmount;
	}

	public BigDecimal getCapPersonPeriodInvoiceAmount() {
		return capPersonPeriodInvoiceAmount;
	}

	public void setCapPersonPeriodInvoiceAmount(
			BigDecimal capPersonPeriodInvoiceAmount) {
		this.capPersonPeriodInvoiceAmount = capPersonPeriodInvoiceAmount;
	}

	public BigDecimal getCapTotalInvoiceAmount() {
		return capTotalInvoiceAmount;
	}

	public void setCapTotalInvoiceAmount(BigDecimal capTotalInvoiceAmount) {
		this.capTotalInvoiceAmount = capTotalInvoiceAmount;
	}

	public BigDecimal getCapPersonYTDAmount() {
		return capPersonYTDAmount;
	}

	public void setCapPersonYTDAmount(BigDecimal capPersonYTDAmount) {
		this.capPersonYTDAmount = capPersonYTDAmount;
	}

	public Date getCreateDatetime() {
		return createDatetime;
	}

	public void setCreateDatetime(Date createDatetime) {
		this.createDatetime = createDatetime;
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

	public String getOverheadType() {
		return overheadType;
	}

	public void setOverheadType(String overheadType) {
		this.overheadType = overheadType;
	}

	public String getCostCodeOverheadType() {
		return costCodeOverheadType;
	}

	public void setCostCodeOverheadType(String costCodeOverheadType) {
		this.costCodeOverheadType = costCodeOverheadType;
	}

	public String getUploadFilesOverheadType() {
		return uploadFilesOverheadType;
	}

	public void setUploadFilesOverheadType(String uploadFilesOverheadType) {
		this.uploadFilesOverheadType = uploadFilesOverheadType;
	}

	public List<FeeWorkersCompensationDto> getFeeWorkersCompensationDtoList() {
		return feeWorkersCompensationDtoList;
	}

	public void setFeeWorkersCompensationDtoList(List<FeeWorkersCompensationDto> feeWorkersCompensationDtoList) {
		this.feeWorkersCompensationDtoList = feeWorkersCompensationDtoList;
	}

	public String getUserId() {
		return userId;
	}

	public void setUserId(String userId) {
		this.userId = userId;
	}

	public Integer getDebitGLAccountId() {
		return debitGLAccountId;
	}

	public void setDebitGLAccountId(Integer debitGLAccountId) {
		this.debitGLAccountId = debitGLAccountId;
	}

	public Integer getCreditGLAccountId() {
		return creditGLAccountId;
	}

	public void setCreditGLAccountId(Integer creditGLAccountId) {
		this.creditGLAccountId = creditGLAccountId;
	}

	public BigDecimal getCapsSWRate() {
		return capsSWRate;
	}

	public void setCapsSWRate(BigDecimal capsSWRate) {
		this.capsSWRate = capsSWRate;
	}

	public BigDecimal getPaiSWRate() {
		return paiSWRate;
	}

	public void setPaiSWRate(BigDecimal paiSWRate) {
		this.paiSWRate = paiSWRate;
	}

	public Integer getRebateDebitGLAccountId() {
		return rebateDebitGLAccountId;
	}

	public void setRebateDebitGLAccountId(Integer rebateDebitGLAccountId) {
		this.rebateDebitGLAccountId = rebateDebitGLAccountId;
	}

	public Integer getRebateCreditGLAccountId() {
		return rebateCreditGLAccountId;
	}

	public void setRebateCreditGLAccountId(Integer rebateCreditGLAccountId) {
		this.rebateCreditGLAccountId = rebateCreditGLAccountId;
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

	public Integer getIsSendToAP() {
		return isSendToAP;
	}

	public void setIsSendToAP(Integer isSendToAP) {
		this.isSendToAP = isSendToAP;
	}

	public Integer getIsSendToAR() {
		return isSendToAR;
	}

	public void setIsSendToAR(Integer isSendToAR) {
		this.isSendToAR = isSendToAR;
	}
}