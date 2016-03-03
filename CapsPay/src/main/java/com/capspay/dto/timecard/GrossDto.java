package com.capspay.dto.timecard;

import java.io.Serializable;
import java.math.BigDecimal;

public class GrossDto implements Serializable {
	
	private static final long serialVersionUID = 1L;
	
	private Long timecardGrossId;
	private Long timecardDayId;
	private Long timecardHeaderId;
	private String payTypeCode;
	private Integer mp1Units;
	private Integer mp2Units;
	private Integer isForce;
	private BigDecimal calcPayRate;
	private BigDecimal multiplier;
	private BigDecimal hours;
	private BigDecimal gross;
	private Integer isActualWork;
	private Integer isPensionable;
	private Integer isCompable;
	private Integer isBillable;
	private Integer isHoliday;
	private Integer isVacation;
	private Integer isTaxable;
	private BigDecimal pensionHours;
	private Integer contractUnionScheduleOccupationId;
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
	private String isSplit;
	private Integer deleted;
	private Integer updateCount;
	private Integer updateUser;
	
	public Long getTimecardGrossId() {
		return timecardGrossId;
	}
	public void setTimecardGrossId(Long timecardGrossId) {
		this.timecardGrossId = timecardGrossId;
	}
	public Long getTimecardDayId() {
		return timecardDayId;
	}
	public void setTimecardDayId(Long timecardDayId) {
		this.timecardDayId = timecardDayId;
	}
	public Long getTimecardHeaderId() {
		return timecardHeaderId;
	}
	public void setTimecardHeaderId(Long timecardHeaderId) {
		this.timecardHeaderId = timecardHeaderId;
	}
	public String getPayTypeCode() {
		return payTypeCode;
	}
	public void setPayTypeCode(String payTypeCode) {
		this.payTypeCode = payTypeCode;
	}
	
	public Integer getMp1Units() {
		return mp1Units;
	}
	public void setMp1Units(Integer mp1Units) {
		this.mp1Units = mp1Units;
	}
	public Integer getMp2Units() {
		return mp2Units;
	}
	public void setMp2Units(Integer mp2Units) {
		this.mp2Units = mp2Units;
	}
	public Integer getIsForce() {
		return isForce;
	}
	public void setIsForce(Integer isForce) {
		this.isForce = isForce;
	}
	public BigDecimal getCalcPayRate() {
		return calcPayRate;
	}
	public void setCalcPayRate(BigDecimal calcPayRate) {
		this.calcPayRate = calcPayRate;
	}
	public BigDecimal getMultiplier() {
		return multiplier;
	}
	public void setMultiplier(BigDecimal multiplier) {
		this.multiplier = multiplier;
	}
	public BigDecimal getHours() {
		return hours;
	}
	public void setHours(BigDecimal hours) {
		this.hours = hours;
	}
	public BigDecimal getGross() {
		return gross;
	}
	public void setGross(BigDecimal gross) {
		this.gross = gross;
	}
	public Integer getIsActualWork() {
		return isActualWork;
	}
	public void setIsActualWork(Integer isActualWork) {
		this.isActualWork = isActualWork;
	}
	public Integer getIsPensionable() {
		return isPensionable;
	}
	public void setIsPensionable(Integer isPensionable) {
		this.isPensionable = isPensionable;
	}
	public Integer getIsCompable() {
		return isCompable;
	}
	public void setIsCompable(Integer isCompable) {
		this.isCompable = isCompable;
	}
	public Integer getIsBillable() {
		return isBillable;
	}
	public void setIsBillable(Integer isBillable) {
		this.isBillable = isBillable;
	}
	public Integer getIsHoliday() {
		return isHoliday;
	}
	public void setIsHoliday(Integer isHoliday) {
		this.isHoliday = isHoliday;
	}
	public Integer getIsVacation() {
		return isVacation;
	}
	public void setIsVacation(Integer isVacation) {
		this.isVacation = isVacation;
	}
	public Integer getIsTaxable() {
		return isTaxable;
	}
	public void setIsTaxable(Integer isTaxable) {
		this.isTaxable = isTaxable;
	}
	public BigDecimal getPensionHours() {
		return pensionHours;
	}
	public void setPensionHours(BigDecimal pensionHours) {
		this.pensionHours = pensionHours;
	}
	public Integer getContractUnionScheduleOccupationId() {
		return contractUnionScheduleOccupationId;
	}
	public void setContractUnionScheduleOccupationId(
			Integer contractUnionScheduleOccupationId) {
		this.contractUnionScheduleOccupationId = contractUnionScheduleOccupationId;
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
	public String getIsSplit() {
		return isSplit;
	}
	public void setIsSplit(String isSplit) {
		this.isSplit = isSplit;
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
	public Integer getUpdateUser() {
		return updateUser;
	}
	public void setUpdateUser(Integer updateUser) {
		this.updateUser = updateUser;
	}
	
	

}
