package com.capspay.dto.timecard;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.Date;

public class TimecardOtherPayDto implements Serializable {

	private static final long serialVersionUID = -4645935280424625313L;

	private Integer timecardOtherPayId;
	private Integer otherPayDefinitionId;
	private Long timecardHeaderId;
	private Long timecardDayId;
	private String otherPayDate;
	private BigDecimal otherPayRate = BigDecimal.ZERO;
	private BigDecimal otherPayQuantity = BigDecimal.ZERO;
	private BigDecimal otherPayTotalGross = BigDecimal.ZERO;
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
	private Date updateDatetime;
	private Integer updateUser;
	private Long tempId;
	private Integer sortOrder;
	private Integer isMultiple;
	private Integer isUsage;
	private Integer isSession;
	private BigDecimal scale = BigDecimal.ZERO;
	private Integer isVacation;
	private Integer isHoliday;
	private Integer isMisc;
	private Integer isExpense;
	private Integer isTaxable;
	private Integer isCompable;
	private Integer isFringeable;
	private Integer isCommissionable;
	private Integer isFeesable;
	private String revMask;
	private String expMask;
	private String expMaskcorp;
	private String revMaskCorp;
	private Integer isSupplimentalPay;
	private Integer paytypeId;

	public Integer getTimecardOtherPayId() {
		return timecardOtherPayId;
	}

	public void setTimecardOtherPayId(Integer timecardOtherPayId) {
		this.timecardOtherPayId = timecardOtherPayId;
	}

	public Integer getOtherPayDefinitionId() {
		return otherPayDefinitionId;
	}

	public void setOtherPayDefinitionId(Integer otherPayDefinitionId) {
		this.otherPayDefinitionId = otherPayDefinitionId;
	}

	public Long getTimecardHeaderId() {
		return timecardHeaderId;
	}

	public void setTimecardHeaderId(Long timecardHeaderId) {
		this.timecardHeaderId = timecardHeaderId;
	}

	public Long getTimecardDayId() {
		return timecardDayId;
	}

	public void setTimecardDayId(Long timecardDayId) {
		this.timecardDayId = timecardDayId;
	}

	public String getOtherPayDate() {
		return otherPayDate;
	}

	public void setOtherPayDate(String otherPayDate) {
		this.otherPayDate = otherPayDate;
	}

	public BigDecimal getOtherPayRate() {
		return otherPayRate;
	}

	public void setOtherPayRate(BigDecimal otherPayRate) {
		this.otherPayRate = otherPayRate;
	}

	public BigDecimal getOtherPayQuantity() {
		return otherPayQuantity;
	}

	public void setOtherPayQuantity(BigDecimal otherPayQuantity) {
		this.otherPayQuantity = otherPayQuantity;
	}

	public BigDecimal getOtherPayTotalGross() {
		return otherPayTotalGross;
	}

	public void setOtherPayTotalGross(BigDecimal otherPayTotalGross) {
		this.otherPayTotalGross = otherPayTotalGross;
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

	public Long getTempId() {
		return tempId;
	}

	public void setTempId(Long tempId) {
		this.tempId = tempId;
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

	public String getExpMaskcorp() {
		return expMaskcorp;
	}

	public void setExpMaskcorp(String expMaskcorp) {
		this.expMaskcorp = expMaskcorp;
	}

	public String getRevMaskCorp() {
		return revMaskCorp;
	}

	public void setRevMaskCorp(String revMaskCorp) {
		this.revMaskCorp = revMaskCorp;
	}

	public Integer getIsSupplimentalPay() {
		return isSupplimentalPay;
	}

	public void setIsSupplimentalPay(Integer isSupplimentalPay) {
		this.isSupplimentalPay = isSupplimentalPay;
	}

	public Integer getPaytypeId() {
		return paytypeId;
	}

	public void setPaytypeId(Integer paytypeId) {
		this.paytypeId = paytypeId;
	}

}
