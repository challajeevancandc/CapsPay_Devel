package com.capspay.dto.setup;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.Date;

public class PaymentTypeDto implements Serializable {

	private static final long serialVersionUID = -3322818979678751082L;

	private Integer paymentTypeId;
	private String paymentType;
	private String description;
	private Integer sortOrder;
	private Integer isMultiple;
	private Integer isUsage;
	private Integer isSession;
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
	private String status;
	private Integer isArtist;	
	private Integer isShowHours;
	private Integer isShowLocation;
	private Integer isSickTimeAccrual;
	private Integer deleted = 0;
	private Integer updateCount = 0;
	private Date updateDatetime;
	private Date createDatetime;
	private Integer updateUser;
	private String userId;
	private Integer isWorkedHours;
	private Integer isPtWorkedHours;
	private Integer isPtNonWorkedHours;
	private Integer isFicaAndMedExempt;
	private Integer isSDIExempt;
	private Integer isSickPay;
	private Integer isNondiscretionary;
	private Integer isMealPenalty;
	private Integer isDailyPay;
	private Integer isExcludeFromVacationAccruals;
	private Integer isAutoDeductionDefault;
	private Integer isApplyAutoDeduction;

	private Integer deductionTypeId;
	private Integer isVacationAccrualTaken;
	public Integer getPaymentTypeId() {
		return paymentTypeId;
	}

	public void setPaymentTypeId(Integer paymentTypeId) {
		this.paymentTypeId = paymentTypeId;
	}

	public String getPaymentType() {
		return paymentType;
	}

	public void setPaymentType(String payType) {
		this.paymentType = payType;
	}

	public String getDescription() {
		return description;
	}

	public void setDescription(String description) {
		this.description = description;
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

	public Integer getIsSession() {
		return isSession;
	}

	public void setIsSession(Integer isSession) {
		this.isSession = isSession;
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
	
	public String getStatus() {
		return status;
	}

	public void setStatus(String status) {
		this.status = status;
	}

	public Integer getIsArtist() {
		return isArtist;
	}

	public void setIsArtist(Integer isArtist) {
		this.isArtist = isArtist;
	}

	public Integer getIsShowHours() {
		return isShowHours;
	}

	public void setIsShowHours(Integer isShowHours) {
		this.isShowHours = isShowHours;
	}

	public Integer getIsShowLocation() {
		return isShowLocation;
	}

	public void setIsShowLocation(Integer isShowLocation) {
		this.isShowLocation = isShowLocation;
	}

	public Integer getIsSickTimeAccrual() {
		return isSickTimeAccrual;
	}

	public void setIsSickTimeAccrual(Integer isSickTimeAccrual) {
		this.isSickTimeAccrual = isSickTimeAccrual;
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

	public Date getCreateDatetime() {
		return createDatetime;
	}

	public void setCreateDatetime(Date createDatetime) {
		this.createDatetime = createDatetime;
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

	public Integer getIsWorkedHours() {
		return isWorkedHours;
	}

	public void setIsWorkedHours(Integer isWorkedHours) {
		this.isWorkedHours = isWorkedHours;
	}

	public Integer getIsPtWorkedHours() {
		return isPtWorkedHours;
	}

	public void setIsPtWorkedHours(Integer isPtWorkedHours) {
		this.isPtWorkedHours = isPtWorkedHours;
	}

	public Integer getIsPtNonWorkedHours() {
		return isPtNonWorkedHours;
	}

	public void setIsPtNonWorkedHours(Integer isPtNonWorkedHours) {
		this.isPtNonWorkedHours = isPtNonWorkedHours;
	}

	public Integer getIsFicaAndMedExempt() {
		return isFicaAndMedExempt;
	}

	public void setIsFicaAndMedExempt(Integer isFicaAndMedExempt) {
		this.isFicaAndMedExempt = isFicaAndMedExempt;
	}

	public Integer getIsSDIExempt() {
		return isSDIExempt;
	}

	public void setIsSDIExempt(Integer isSDIExempt) {
		this.isSDIExempt = isSDIExempt;
	}

	public Integer getIsSickPay() {
		return isSickPay;
	}

	public void setIsSickPay(Integer isSickPay) {
		this.isSickPay = isSickPay;
	}

	public Integer getIsNondiscretionary() {
		return isNondiscretionary;
	}

	public void setIsNondiscretionary(Integer isNondiscretionary) {
		this.isNondiscretionary = isNondiscretionary;
	}

	public Integer getIsMealPenalty() {
		return isMealPenalty;
	}

	public void setIsMealPenalty(Integer isMealPenalty) {
		this.isMealPenalty = isMealPenalty;
	}

	public Integer getIsDailyPay() {
		return isDailyPay;
	}

	public void setIsDailyPay(Integer isDailyPay) {
		this.isDailyPay = isDailyPay;
    }

	public Integer getIsExcludeFromVacationAccruals() {
		return isExcludeFromVacationAccruals;
	}

	public void setIsExcludeFromVacationAccruals(Integer isExcludeFromVacationAccruals) {
		this.isExcludeFromVacationAccruals = isExcludeFromVacationAccruals;
	}
	public Integer getIsAutoDeductionDefault() {
		return isAutoDeductionDefault;
	}
	public void setIsAutoDeductionDefault(Integer isAutoDeductionDefault) {
		this.isAutoDeductionDefault = isAutoDeductionDefault;
	}
	public Integer getIsApplyAutoDeduction() {
		return isApplyAutoDeduction;
	}
	public void setIsApplyAutoDeduction(Integer isApplyAutoDeduction) {
		this.isApplyAutoDeduction = isApplyAutoDeduction;
	}
	public Integer getDeductionTypeId() {
		return deductionTypeId;
	}
	public void setDeductionTypeId(Integer deductionTypeId) {
		this.deductionTypeId = deductionTypeId;
	}

	public Integer getIsVacationAccrualTaken() {
		return isVacationAccrualTaken;
	}

	public void setIsVacationAccrualTaken(Integer isVacationAccrualTaken) {
		this.isVacationAccrualTaken = isVacationAccrualTaken;
	}
}
