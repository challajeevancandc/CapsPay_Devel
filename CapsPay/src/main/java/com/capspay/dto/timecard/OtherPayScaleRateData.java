package com.capspay.dto.timecard;

import java.io.Serializable;
import java.math.BigDecimal;

public class OtherPayScaleRateData implements Serializable {

	private static final long serialVersionUID = -7159721543349802134L;

	private BigDecimal contractScaleRate;
	private int isAffectsOtRate;
	private String amPayCode;
	private int isPayUsingOccScaleRate;
	private Integer otherPayAssignmentId;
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
	private Integer otherPayDefinitionId;
	
	//Paytype Details
	private Integer paymentTypeId;
	private Integer sortOrder;
	private Integer isMultiple;
	private Integer isUsage;
	private Integer isOtherPay;
	private BigDecimal scale;
	private Integer isVacation;
	private Integer isHoliday;
	private Integer isMisc;
	private Integer isExpense;
	private Integer isTaxable;
	private Integer isCompable;
	private Integer isFringeable;
	private Integer isCommissionable;
	private Integer isFeesable;
	private Integer isRegularPay;
	private Integer isOvertimePay;
	private Integer isSupplementalPay;
	private String revenueMask;
	private String expenseMask;
	private String revenueMaskCorp;
	private String expenseMaskCorp;
	private Integer isAffectsNightPremium;
	private Integer isAffectsNightPremiumForContract;

	public BigDecimal getContractScaleRate() {
		return contractScaleRate;
	}

	public void setContractScaleRate(BigDecimal contractScaleRate) {
		this.contractScaleRate = contractScaleRate;
	}

	public int getIsAffectsOtRate() {
		return isAffectsOtRate;
	}

	public void setIsAffectsOtRate(int isAffectsOtRate) {
		this.isAffectsOtRate = isAffectsOtRate;
	}

	public String getAmPayCode() {
		return amPayCode;
	}

	public void setAmPayCode(String amPayCode) {
		this.amPayCode = amPayCode;
	}

	public int getIsPayUsingOccScaleRate() {
		return isPayUsingOccScaleRate;
	}

	public void setIsPayUsingOccScaleRate(int isPayUsingOccScaleRate) {
		this.isPayUsingOccScaleRate = isPayUsingOccScaleRate;
	}

	public Integer getOtherPayAssignmentId() {
		return otherPayAssignmentId;
	}

	public void setOtherPayAssignmentId(Integer otherPayAssignmentId) {
		this.otherPayAssignmentId = otherPayAssignmentId;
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

	public Integer getOtherPayDefinitionId() {
		return otherPayDefinitionId;
	}

	public void setOtherPayDefinitionId(Integer otherPayDefinitionId) {
		this.otherPayDefinitionId = otherPayDefinitionId;
	}

	public Integer getPaymentTypeId() {
		return paymentTypeId;
	}

	public void setPaymentTypeId(Integer paymentTypeId) {
		this.paymentTypeId = paymentTypeId;
	}

	public Integer getSortOrder() {
		return sortOrder;
	}

	public void setSortOrder(Integer sortOrder) {
		this.sortOrder = sortOrder;
	}

	public Integer getIsMultiple() {
		return isMultiple;
	}

	public void setIsMultiple(Integer isMultiple) {
		this.isMultiple = isMultiple;
	}

	public Integer getIsUsage() {
		return isUsage;
	}

	public void setIsUsage(Integer isUsage) {
		this.isUsage = isUsage;
	}

	public Integer getIsOtherPay() {
		return isOtherPay;
	}

	public void setIsOtherPay(Integer isOtherPay) {
		this.isOtherPay = isOtherPay;
	}

	public BigDecimal getScale() {
		return scale;
	}

	public void setScale(BigDecimal scale) {
		this.scale = scale;
	}

	public Integer getIsVacation() {
		return isVacation;
	}

	public void setIsVacation(Integer isVacation) {
		this.isVacation = isVacation;
	}

	public Integer getIsHoliday() {
		return isHoliday;
	}

	public void setIsHoliday(Integer isHoliday) {
		this.isHoliday = isHoliday;
	}

	public Integer getIsMisc() {
		return isMisc;
	}

	public void setIsMisc(Integer isMisc) {
		this.isMisc = isMisc;
	}

	public Integer getIsExpense() {
		return isExpense;
	}

	public void setIsExpense(Integer isExpense) {
		this.isExpense = isExpense;
	}

	public Integer getIsTaxable() {
		return isTaxable;
	}

	public void setIsTaxable(Integer isTaxable) {
		this.isTaxable = isTaxable;
	}

	public Integer getIsCompable() {
		return isCompable;
	}

	public void setIsCompable(Integer isCompable) {
		this.isCompable = isCompable;
	}

	public Integer getIsFringeable() {
		return isFringeable;
	}

	public void setIsFringeable(Integer isFringeable) {
		this.isFringeable = isFringeable;
	}

	public Integer getIsCommissionable() {
		return isCommissionable;
	}

	public void setIsCommissionable(Integer isCommissionable) {
		this.isCommissionable = isCommissionable;
	}

	public Integer getIsFeesable() {
		return isFeesable;
	}

	public void setIsFeesable(Integer isFeesable) {
		this.isFeesable = isFeesable;
	}

	public Integer getIsRegularPay() {
		return isRegularPay;
	}

	public void setIsRegularPay(Integer isRegularPay) {
		this.isRegularPay = isRegularPay;
	}

	public Integer getIsOvertimePay() {
		return isOvertimePay;
	}

	public void setIsOvertimePay(Integer isOvertimePay) {
		this.isOvertimePay = isOvertimePay;
	}

	public Integer getIsSupplementalPay() {
		return isSupplementalPay;
	}

	public void setIsSupplementalPay(Integer isSupplementalPay) {
		this.isSupplementalPay = isSupplementalPay;
	}

	public String getRevenueMask() {
		return revenueMask;
	}

	public void setRevenueMask(String revenueMask) {
		this.revenueMask = revenueMask;
	}

	public String getExpenseMask() {
		return expenseMask;
	}

	public void setExpenseMask(String expenseMask) {
		this.expenseMask = expenseMask;
	}

	public String getRevenueMaskCorp() {
		return revenueMaskCorp;
	}

	public void setRevenueMaskCorp(String revenueMaskCorp) {
		this.revenueMaskCorp = revenueMaskCorp;
	}

	public String getExpenseMaskCorp() {
		return expenseMaskCorp;
	}

	public void setExpenseMaskCorp(String expenseMaskCorp) {
		this.expenseMaskCorp = expenseMaskCorp;
	}

	public Integer getIsAffectsNightPremium() {
		return isAffectsNightPremium;
	}

	public void setIsAffectsNightPremium(Integer isAffectsNightPremium) {
		this.isAffectsNightPremium = isAffectsNightPremium;
	}

	public Integer getIsAffectsNightPremiumForContract() {
		return isAffectsNightPremiumForContract;
	}

	public void setIsAffectsNightPremiumForContract(
			Integer isAffectsNightPremiumForContract) {
		this.isAffectsNightPremiumForContract = isAffectsNightPremiumForContract;
	}

}
