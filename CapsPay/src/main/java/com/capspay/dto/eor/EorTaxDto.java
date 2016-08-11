package com.capspay.dto.eor;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.Date;

public class EorTaxDto implements Serializable {

	private static final long serialVersionUID = 2307602167786645912L;

	private Long eorTaxId;
	private Long timecardHeaderId;
	private Integer taxTypeId;
	private Long timecardHeaderVoidId;
	private Integer isEmployeeTax;
	private String country;
	private String state;
	private BigDecimal amount;
	private BigDecimal amountCalculatedOn;
	private BigDecimal taxableAmount;
	private BigDecimal changedAmount;
	private BigDecimal taxRate;
	private String geoCode;
	private Integer payYearMonth;
	private Integer originalPayYearMonth;
	private Integer deleted;
	private Integer updateCount;
	private Date createDatetime;
	private Date updateDatetime;
	private Integer updateUser;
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
	private BigDecimal recoupAmount;
	private Integer eorEmployeeDeductionId;
	private Long timecardDeductionId;
	private String taxType;
	private String description;
	private Long symmetryId;
	private String overheadType;
	private Integer isEmployer;
	private Integer isFederal;
	private Integer isState;
	private Integer isLocal;
	private String corpName;
	private String federalId;
	private Integer isOkToUpdate;
	private Integer isAdjustmentBatch;
	private Long paySheetId;
	private Date stateW4EffectiveDate;
	private Integer isSupplementalPay;
	private Integer isPending;

	public Long getEorTaxId() {
		return eorTaxId;
	}

	public void setEorTaxId(Long eorTaxId) {
		this.eorTaxId = eorTaxId;
	}

	public Long getTimecardHeaderId() {
		return timecardHeaderId;
	}

	public void setTimecardHeaderId(Long timecardHeaderId) {
		this.timecardHeaderId = timecardHeaderId;
	}

	public Integer getTaxTypeId() {
		return taxTypeId;
	}

	public void setTaxTypeId(Integer taxTypeId) {
		this.taxTypeId = taxTypeId;
	}

	public Long getTimecardHeaderVoidId() {
		return timecardHeaderVoidId;
	}

	public void setTimecardHeaderVoidId(Long timecardHeaderVoidId) {
		this.timecardHeaderVoidId = timecardHeaderVoidId;
	}

	public Integer getIsEmployeeTax() {
		return isEmployeeTax;
	}

	public void setIsEmployeeTax(Integer isEmployeeTax) {
		this.isEmployeeTax = isEmployeeTax;
	}

	public String getCountry() {
		return country;
	}

	public void setCountry(String country) {
		this.country = country;
	}

	public String getState() {
		return state;
	}

	public void setState(String state) {
		this.state = state;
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

	public BigDecimal getTaxableAmount() {
		return taxableAmount;
	}

	public void setTaxableAmount(BigDecimal taxableAmount) {
		this.taxableAmount = taxableAmount;
	}

	public String getGeoCode() {
		return geoCode;
	}

	public void setGeoCode(String geoCode) {
		this.geoCode = geoCode;
	}

	public Integer getPayYearMonth() {
		return payYearMonth;
	}

	public void setPayYearMonth(Integer payYearMonth) {
		this.payYearMonth = payYearMonth;
	}

	public Integer getOriginalPayYearMonth() {
		return originalPayYearMonth;
	}

	public void setOriginalPayYearMonth(Integer originalPayYearMonth) {
		this.originalPayYearMonth = originalPayYearMonth;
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

	public BigDecimal getRecoupAmount() {
		return recoupAmount;
	}

	public void setRecoupAmount(BigDecimal recoupAmount) {
		this.recoupAmount = recoupAmount;
	}

	public Integer getEorEmployeeDeductionId() {
		return eorEmployeeDeductionId;
	}

	public void setEorEmployeeDeductionId(Integer eorEmployeeDeductionId) {
		this.eorEmployeeDeductionId = eorEmployeeDeductionId;
	}

	public Long getTimecardDeductionId() {
		return timecardDeductionId;
	}

	public void setTimecardDeductionId(Long timecardDeductionId) {
		this.timecardDeductionId = timecardDeductionId;
	}

	public String getTaxType() {
		return taxType;
	}

	public void setTaxType(String taxType) {
		this.taxType = taxType;
	}

	public String getDescription() {
		return description;
	}

	public void setDescription(String description) {
		this.description = description;
	}

	public Long getSymmetryId() {
		return symmetryId;
	}

	public void setSymmetryId(Long symmetryId) {
		this.symmetryId = symmetryId;
	}

	public String getOverheadType() {
		return overheadType;
	}

	public void setOverheadType(String overheadType) {
		this.overheadType = overheadType;
	}

	public Integer getIsEmployer() {
		return isEmployer;
	}

	public void setIsEmployer(Integer isEmployer) {
		this.isEmployer = isEmployer;
	}

	public Integer getIsFederal() {
		return isFederal;
	}

	public void setIsFederal(Integer isFederal) {
		this.isFederal = isFederal;
	}

	public Integer getIsState() {
		return isState;
	}

	public void setIsState(Integer isState) {
		this.isState = isState;
	}

	public Integer getIsLocal() {
		return isLocal;
	}

	public void setIsLocal(Integer isLocal) {
		this.isLocal = isLocal;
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

	public Integer getIsOkToUpdate() {
		return isOkToUpdate;
	}

	public void setIsOkToUpdate(Integer isOkToUpdate) {
		this.isOkToUpdate = isOkToUpdate;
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

	public BigDecimal getChangedAmount() {
		return changedAmount;
	}

	public void setChangedAmount(BigDecimal changedAmount) {
		this.changedAmount = changedAmount;
	}

	public BigDecimal getTaxRate() {
		return taxRate;
	}

	public void setTaxRate(BigDecimal taxRate) {
		this.taxRate = taxRate;
	}

	public Date getStateW4EffectiveDate() {
		return stateW4EffectiveDate;
	}

	public void setStateW4EffectiveDate(Date stateW4EffectiveDate) {
		this.stateW4EffectiveDate = stateW4EffectiveDate;
	}

	public Integer getIsSupplementalPay() {
		return isSupplementalPay;
	}

	public void setIsSupplementalPay(Integer isSupplementalPay) {
		this.isSupplementalPay = isSupplementalPay;
	}

	public Integer getIsPending() {
		return isPending;
	}

	public void setIsPending(Integer isPending) {
		this.isPending = isPending;
	}
	

}