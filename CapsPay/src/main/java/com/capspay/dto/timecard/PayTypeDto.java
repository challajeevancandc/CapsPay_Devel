package com.capspay.dto.timecard;

import java.io.Serializable;
import java.math.BigDecimal;



public class PayTypeDto implements Serializable {

	private static final long serialVersionUID = 1L;

	private Integer payTypeId;
	
	private String payType;
	
	private String description;
	
	private String sortOrder;
	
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
	
	private String revMask;
	
	private String expMask;
	
	private String revMaskCorp;
	
	private String expMaskCorp;
	
	private String status;
	
	private Integer deleted;
	
	private Integer updateCount;
	
	private String createDatetime;
	
	private String updateDatetime;
	
	private String updateUser;
	
	private String updateUserid; 
	
	private Integer isShowLocation;

	private Integer isSickTimeAccrual;

	private Integer isMealPenalty;

	private Integer isWorkedHours;

	private Integer isDailyPay;

	private Integer isAutoDeductionDefault;
	private Integer isApplyAutoDeduction;
	private String deductionType;

	public Integer getPayTypeId() {
		return payTypeId;
	}

	public void setPayTypeId(Integer payTypeId) {
		this.payTypeId = payTypeId;
	}

	public String getPayType() {
		return payType;
	}

	public void setPayType(String payType) {
		this.payType = payType;
	}

	public String getDescription() {
		return description;
	}

	public void setDescription(String description) {
		this.description = description;
	}

	public String getSortOrder() {
		return sortOrder;
	}

	public void setSortOrder(String sortOrder) {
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

	public String getRevMask() {
		return revMask;
	}

	public void setRevMask(String revMask) {
		this.revMask = revMask;
	}

	public String getExpMask() {
		return expMask;
	}

	public void setExpMask(String expMask) {
		this.expMask = expMask;
	}

	public String getRevMaskCorp() {
		return revMaskCorp;
	}

	public void setRevMaskCorp(String revMaskCorp) {
		this.revMaskCorp = revMaskCorp;
	}

	public String getExpMaskCorp() {
		return expMaskCorp;
	}

	public void setExpMaskCorp(String expMaskCorp) {
		this.expMaskCorp = expMaskCorp;
	}

	public String getStatus() {
		return status;
	}

	public void setStatus(String status) {
		this.status = status;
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

	public String getCreateDatetime() {
		return createDatetime;
	}

	public void setCreateDatetime(String createDatetime) {
		this.createDatetime = createDatetime;
	}

	public String getUpdateDatetime() {
		return updateDatetime;
	}

	public void setUpdateDatetime(String updateDatetime) {
		this.updateDatetime = updateDatetime;
	}

	public String getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(String updateUser) {
		this.updateUser = updateUser;
	}

	public String getUpdateUserid() {
		return updateUserid;
	}

	public void setUpdateUserid(String updateUserid) {
		this.updateUserid = updateUserid;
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

	public Integer getIsMealPenalty() {
		return isMealPenalty;
	}

	public void setIsMealPenalty(Integer isMealPenalty) {
		this.isMealPenalty = isMealPenalty;
	}

	public Integer getIsWorkedHours() {
		return isWorkedHours;
	}

	public void setIsWorkedHours(Integer isWorkedHours) {
		this.isWorkedHours = isWorkedHours;
	}

	public Integer getIsDailyPay() {
		return isDailyPay;
	}
	public void setIsDailyPay(Integer isDailyPay) {
		this.isDailyPay = isDailyPay;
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
	public String getDeductionType() {
		return deductionType;
	}
	public void setDeductionType(String deductionType) {
		this.deductionType = deductionType;
	}
}
