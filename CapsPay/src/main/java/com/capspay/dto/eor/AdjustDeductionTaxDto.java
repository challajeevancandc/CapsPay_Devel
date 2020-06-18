package com.capspay.dto.eor;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.Date;

public class AdjustDeductionTaxDto implements Serializable {

	private static final long serialVersionUID = 9170486077816416874L;

	private Long timecardDeductionId;
	private Long timecardHeaderId;
	private Integer deductionTypeId;
	private Integer eorEmployeeDeductionId;
	private Integer contractUnionDeductionId;
	private Integer batchDeductionId;
	private Integer eorEmployeeGarnishmentId;
	private Integer eorEmployeeMinorTrustFundId;
	private Integer clientProductionJobNumberId;
	private String deductionDate;
	private BigDecimal amount;
	private BigDecimal amountCalculatedOn;
	private Integer isNotTaken;
	private Integer isOneTimeDeduction;
	private Integer isZeroNet = 0;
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
	private int deleted;
	private int updateCount;
	private Date createDatetime;
	private Date updateDatetime;
	private Integer updateUser;

	private String deductionType;
	private BigDecimal changedAmount;
	private String userId;
	private Long invoiceGroupId;
	private Integer eorEmployeeId;
	private String payDate;
	private String ssn;
	private Integer eorLoanOutCorpId;
	private String lastName;
	private String firstName;
	private String middleInitial;
	private BigDecimal netAmount;
	private String description;
	private String corpName;
	private String federalId;
	private Integer isAdjustmentBatch;
	private Long paySheetId;
	private BigDecimal totalDeductionAmount;

	public Long getTimecardDeductionId() {
		return timecardDeductionId;
	}

	public void setTimecardDeductionId(Long timecardDeductionId) {
		this.timecardDeductionId = timecardDeductionId;
	}

	public Long getTimecardHeaderId() {
		return timecardHeaderId;
	}

	public void setTimecardHeaderId(Long timecardHeaderId) {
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

	public String getDeductionDate() {
		return deductionDate;
	}

	public void setDeductionDate(String deductionDate) {
		this.deductionDate = deductionDate;
	}

	public BigDecimal getAmount() {
		return amount;
	}

	public void setAmount(BigDecimal amount) {
		this.amount = amount;
	}

	public BigDecimal getAmountCalculatedOn() {
		return amountCalculatedOn;
	}

	public void setAmountCalculatedOn(BigDecimal amountCalculatedOn) {
		this.amountCalculatedOn = amountCalculatedOn;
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

	public Integer getIsZeroNet() {
		return isZeroNet;
	}

	public void setIsZeroNet(Integer isZeroNet) {
		this.isZeroNet = isZeroNet;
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

	public int getDeleted() {
		return deleted;
	}

	public void setDeleted(int deleted) {
		this.deleted = deleted;
	}

	public int getUpdateCount() {
		return updateCount;
	}

	public void setUpdateCount(int updateCount) {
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

	public String getDeductionType() {
		return deductionType;
	}

	public void setDeductionType(String deductionType) {
		this.deductionType = deductionType;
	}

	public BigDecimal getChangedAmount() {
		return changedAmount;
	}

	public void setChangedAmount(BigDecimal changedAmount) {
		this.changedAmount = changedAmount;
	}

	public String getUserId() {
		return userId;
	}

	public void setUserId(String userId) {
		this.userId = userId;
	}

	public Long getInvoiceGroupId() {
		return invoiceGroupId;
	}

	public void setInvoiceGroupId(Long invoiceGroupId) {
		this.invoiceGroupId = invoiceGroupId;
	}

	public Integer getEorEmployeeId() {
		return eorEmployeeId;
	}

	public void setEorEmployeeId(Integer eorEmployeeId) {
		this.eorEmployeeId = eorEmployeeId;
	}

	public String getPayDate() {
		return payDate;
	}

	public void setPayDate(String payDate) {
		this.payDate = payDate;
	}

	public String getSsn() {
		return ssn;
	}

	public void setSsn(String ssn) {
		this.ssn = ssn;
	}

	public Integer getEorLoanOutCorpId() {
		return eorLoanOutCorpId;
	}

	public void setEorLoanOutCorpId(Integer eorLoanOutCorpId) {
		this.eorLoanOutCorpId = eorLoanOutCorpId;
	}

	public String getLastName() {
		return lastName;
	}

	public void setLastName(String lastName) {
		this.lastName = lastName;
	}

	public String getFirstName() {
		return firstName;
	}

	public void setFirstName(String firstName) {
		this.firstName = firstName;
	}

	public String getMiddleInitial() {
		return middleInitial;
	}

	public void setMiddleInitial(String middleInitial) {
		this.middleInitial = middleInitial;
	}

	public BigDecimal getNetAmount() {
		return netAmount;
	}

	public void setNetAmount(BigDecimal netAmount) {
		this.netAmount = netAmount;
	}

	public String getDescription() {
		return description;
	}

	public void setDescription(String description) {
		this.description = description;
	}

	public String getCorpName() {
		return corpName;
	}

	public void setCorpName(String corpName) {
		this.corpName = corpName;
	}

	public String getFederalId() {
		return federalId;
	}

	public void setFederalId(String federalId) {
		this.federalId = federalId;
	}

	public Integer getIsAdjustmentBatch() {
		return isAdjustmentBatch;
	}

	public void setIsAdjustmentBatch(Integer isAdjustmentBatch) {
		this.isAdjustmentBatch = isAdjustmentBatch;
	}

	public Long getPaySheetId() {
		return paySheetId;
	}

	public void setPaySheetId(Long paySheetId) {
		this.paySheetId = paySheetId;
	}

	public BigDecimal getTotalDeductionAmount() {
		return totalDeductionAmount;
	}

	public void setTotalDeductionAmount(BigDecimal totalDeductionAmount) {
		this.totalDeductionAmount = totalDeductionAmount;
	}
}