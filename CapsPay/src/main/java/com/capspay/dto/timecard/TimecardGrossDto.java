package com.capspay.dto.timecard;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.Date;

public class TimecardGrossDto implements Serializable {

	private static final long serialVersionUID = 519128516820077602L;

	private Long timecardGrossId;
	private Long timecardDayId;
	private Long timecardHeaderId;
	private String payTypeCode;
	private String payType;
	private Integer mp1Units;
	private Integer mp2Units;
	private Integer isForce;
	private BigDecimal calcPayRate;
	private BigDecimal multiplier = BigDecimal.ZERO;
	private BigDecimal hours = BigDecimal.ZERO;
	private BigDecimal gross = BigDecimal.ZERO;
	private Integer isActualWork;
	private Integer isFringeable;
	private Integer isCompable;
	private Integer isBillable;
	private Integer isHoliday;
	private Integer isVacation;
	private Integer isTaxable;
	private Integer isPensionable;
	private BigDecimal pensionHours = BigDecimal.ZERO;
	private Integer isFromCalculation;
	private Integer contractUnionScheduleOccupationId;
	private Integer tcFringePayoutId;
	private Integer isCfwtExempt;
	
	// HNW = Holiday Not worked
	private Integer timecardDayHnwPayoutId;
	private Integer deleted;
	private Integer updateCount;
	private Date updateDatetime;
	private Integer updateUser;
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
	private BigDecimal hourlyScaleRate = BigDecimal.ZERO;
	private BigDecimal benefitHourlyScaleRate = BigDecimal.ZERO;
	private Integer payTypeId;
	private BigDecimal scale = BigDecimal.ZERO;
	private String jobGl;
	private String projectGl;
	private String workDivision;
	private String workDepartment;
	private Integer isHideRate;
	private Integer isOverrideSickTimeHours;
	private BigDecimal sickTimeHours = BigDecimal.ZERO;
	private Integer isOverridePayAmount;
	private String workState;
	private BigDecimal actualWorkHours = BigDecimal.ZERO;
	private Integer sortOrder;
	private Integer isMultiple;
	private Integer isUsage;
	private String expMask;
	private String expMaskCorp;
	private Integer isCommissionable;
	private Integer isExpense;
	private Integer isFeesable;
	private Integer isMisc;
	private Integer isOtherPay;
	private Integer isSupplementalPay;
	private String revMask;
	private String revMaskCorp;
	private String workStartDate;
	private String workEndDate;
	private String geoCode;
	private Integer projectEmployeeId;
	private Integer contractId;
	private String unionId;
	private Integer unionLocalId;
	private Integer projectLocationId;
	private String expenseLocation;
	private Integer occupationId;
	private Integer locationId;
	//Additional Fields
	
	private Integer clientProductionJobNumberId;
	private String voucherNumber;
	private String workZone;
	private String workStatus;
	private Integer dayNumber; //day
	private Integer isProduction; //isProduction
	private BigDecimal hourlyOtRate = BigDecimal.ZERO;
	private BigDecimal hourlyPayRate = BigDecimal.ZERO;
	private BigDecimal payRate;
	private int standBy = 0;

	private Integer isExemptIndicator;

	private Integer isRegularPay;

	private String notes;

	private Integer isAutoDeductionDefault;
	
	public Integer getIsCfwtExempt() {
		return isCfwtExempt;
	}

	public void setIsCfwtExempt(Integer isCfwtExempt) {
		this.isCfwtExempt = isCfwtExempt;
	}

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

	public String getPayType() {
		return payType;
	}

	public void setPayType(String payType) {
		this.payType = payType;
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

	public Integer getIsFringeable() {
		return isFringeable;
	}

	public void setIsFringeable(Integer isFringeable) {
		this.isFringeable = isFringeable;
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

	public Integer getIsFromCalculation() {
		return isFromCalculation;
	}

	public void setIsFromCalculation(Integer isFromCalculation) {
		this.isFromCalculation = isFromCalculation;
	}

	public Integer getContractUnionScheduleOccupationId() {
		return contractUnionScheduleOccupationId;
	}

	public void setContractUnionScheduleOccupationId(Integer contractUnionScheduleOccupationId) {
		this.contractUnionScheduleOccupationId = contractUnionScheduleOccupationId;
	}

	public Integer getTcFringePayoutId() {
		return tcFringePayoutId;
	}

	public void setTcFringePayoutId(Integer tcFringePayoutId) {
		this.tcFringePayoutId = tcFringePayoutId;
	}

	public Integer getTimecardDayHnwPayoutId() {
		return timecardDayHnwPayoutId;
	}

	public void setTimecardDayHnwPayoutId(Integer timecardDayHnwPayoutId) {
		this.timecardDayHnwPayoutId = timecardDayHnwPayoutId;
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

	public BigDecimal getHourlyScaleRate() {
		return hourlyScaleRate;
	}

	public void setHourlyScaleRate(BigDecimal hourlyScaleRate) {
		this.hourlyScaleRate = hourlyScaleRate;
	}

	public BigDecimal getBenefitHourlyScaleRate() {
		return benefitHourlyScaleRate;
	}

	public void setBenefitHourlyScaleRate(BigDecimal benefitHourlyScaleRate) {
		this.benefitHourlyScaleRate = benefitHourlyScaleRate;
	}

	public Integer getPayTypeId() {
		return payTypeId;
	}

	public void setPayTypeId(Integer payTypeId) {
		this.payTypeId = payTypeId;
	}

	public BigDecimal getScale() {
		return scale;
	}

	public void setScale(BigDecimal scale) {
		this.scale = scale;
	}

	public String getJobGl() {
		return jobGl;
	}

	public void setJobGl(String jobGl) {
		this.jobGl = jobGl;
	}

	public String getProjectGl() {
		return projectGl;
	}

	public void setProjectGl(String projectGl) {
		this.projectGl = projectGl;
	}

	public String getWorkDivision() {
		return workDivision;
	}

	public void setWorkDivision(String workDivision) {
		this.workDivision = workDivision;
	}

	public String getWorkDepartment() {
		return workDepartment;
	}

	public void setWorkDepartment(String workDepartment) {
		this.workDepartment = workDepartment;
	}

	public Integer getIsHideRate() {
		return isHideRate;
	}

	public void setIsHideRate(Integer isHideRate) {
		this.isHideRate = isHideRate;
	}

	public Integer getIsOverrideSickTimeHours() {
		return isOverrideSickTimeHours;
	}

	public void setIsOverrideSickTimeHours(Integer isOverrideSickTimeHours) {
		this.isOverrideSickTimeHours = isOverrideSickTimeHours;
	}

	public BigDecimal getSickTimeHours() {
		return sickTimeHours;
	}

	public void setSickTimeHours(BigDecimal sickTimeHours) {
		this.sickTimeHours = sickTimeHours;
	}

	public Integer getIsOverridePayAmount() {
		return isOverridePayAmount;
	}

	public void setIsOverridePayAmount(Integer isOverridePayAmount) {
		this.isOverridePayAmount = isOverridePayAmount;
	}

	public String getWorkState() {
		return workState;
	}

	public void setWorkState(String workState) {
		this.workState = workState;
	}

	public BigDecimal getActualWorkHours() {
		return actualWorkHours;
	}

	public void setActualWorkHours(BigDecimal actualWorkHours) {
		this.actualWorkHours = actualWorkHours;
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

	public String getExpMask() {
		return expMask;
	}

	public void setExpMask(String expMask) {
		this.expMask = expMask;
	}

	public String getExpMaskCorp() {
		return expMaskCorp;
	}

	public void setExpMaskCorp(String expMaskCorp) {
		this.expMaskCorp = expMaskCorp;
	}

	public Integer getIsCommissionable() {
		return isCommissionable;
	}

	public void setIsCommissionable(Integer isCommissionable) {
		this.isCommissionable = isCommissionable;
	}

	public Integer getIsExpense() {
		return isExpense;
	}

	public void setIsExpense(Integer isExpense) {
		this.isExpense = isExpense;
	}

	public Integer getIsFeesable() {
		return isFeesable;
	}

	public void setIsFeesable(Integer isFeesable) {
		this.isFeesable = isFeesable;
	}

	public Integer getIsMisc() {
		return isMisc;
	}

	public void setIsMisc(Integer isMisc) {
		this.isMisc = isMisc;
	}

	public Integer getIsOtherPay() {
		return isOtherPay;
	}

	public void setIsOtherPay(Integer isOtherPay) {
		this.isOtherPay = isOtherPay;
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

	public String getRevMaskCorp() {
		return revMaskCorp;
	}

	public void setRevMaskCorp(String revMaskCorp) {
		this.revMaskCorp = revMaskCorp;
	}

	public String getWorkStartDate() {
		return workStartDate;
	}

	public void setWorkStartDate(String workStartDate) {
		this.workStartDate = workStartDate;
	}

	public String getWorkEndDate() {
		return workEndDate;
	}

	public void setWorkEndDate(String workEndDate) {
		this.workEndDate = workEndDate;
	}

	public String getGeoCode() {
		return geoCode;
	}
	
	public void setGeoCode(String geoCode) {
		this.geoCode = geoCode;
	}

	public Integer getProjectEmployeeId() {
		return projectEmployeeId;
	}

	public void setProjectEmployeeId(Integer projectEmployeeId) {
		this.projectEmployeeId = projectEmployeeId;
	}

	public Integer getContractId() {
		return contractId;
	}

	public void setContractId(Integer contractId) {
		this.contractId = contractId;
	}

	public String getUnionId() {
		return unionId;
	}

	public void setUnionId(String unionId) {
		this.unionId = unionId;
	}

	public Integer getUnionLocalId() {
		return unionLocalId;
	}

	public void setUnionLocalId(Integer unionLocalId) {
		this.unionLocalId = unionLocalId;
	}

	public Integer getProjectLocationId() {
		return projectLocationId;
	}

	public void setProjectLocationId(Integer projectLocationId) {
		this.projectLocationId = projectLocationId;
	}

	public String getExpenseLocation() {
		return expenseLocation;
	}

	public void setExpenseLocation(String expenseLocation) {
		this.expenseLocation = expenseLocation;
	}

	public Integer getOccupationId() {
		return occupationId;
	}

	public void setOccupationId(Integer occupationId) {
		this.occupationId = occupationId;
	}

	public Integer getClientProductionJobNumberId() {
		return clientProductionJobNumberId;
	}

	public void setClientProductionJobNumberId(Integer clientProductionJobNumberId) {
		this.clientProductionJobNumberId = clientProductionJobNumberId;
	}

	public String getVoucherNumber() {
		return voucherNumber;
	}

	public void setVoucherNumber(String voucherNumber) {
		this.voucherNumber = voucherNumber;
	}

	public String getWorkZone() {
		return workZone;
	}

	public void setWorkZone(String workZone) {
		this.workZone = workZone;
	}

	public String getWorkStatus() {
		return workStatus;
	}

	public void setWorkStatus(String workStatus) {
		this.workStatus = workStatus;
	}

	public Integer getDayNumber() {
		return dayNumber;
	}

	public void setDayNumber(Integer dayNumber) {
		this.dayNumber = dayNumber;
	}

	public Integer getIsProduction() {
		return isProduction;
	}

	public void setIsProduction(Integer isProduction) {
		this.isProduction = isProduction;
	}

	public Integer getIsPensionable() {
		return isPensionable;
	}

	public void setIsPensionable(Integer isPensionable) {
		this.isPensionable = isPensionable;
	}

	public BigDecimal getHourlyOtRate() {
		return hourlyOtRate;
	}

	public void setHourlyOtRate(BigDecimal hourlyOtRate) {
		this.hourlyOtRate = hourlyOtRate;
	}

	public BigDecimal getHourlyPayRate() {
		return hourlyPayRate;
	}

	public void setHourlyPayRate(BigDecimal hourlyPayRate) {
		this.hourlyPayRate = hourlyPayRate;
	}

	public Integer getLocationId() {
		return locationId;
	}

	public void setLocationId(Integer locationId) {
		this.locationId = locationId;
	}

	public BigDecimal getPayRate() {
		return payRate;
	}

	public void setPayRate(BigDecimal payRate) {
		this.payRate = payRate;
	}

	public int getStandBy() {
		return standBy;
	}

	public void setStandBy(int standBy) {
		this.standBy = standBy;
	}


	public Integer getIsRegularPay() {
		return isRegularPay;
	}

	public void setIsRegularPay(Integer isRegularPay) {
		this.isRegularPay = isRegularPay;
	}

	public Integer getIsExemptIndicator() {
		return isExemptIndicator;
	}

	public void setIsExemptIndicator(Integer isExemptIndicator) {
		this.isExemptIndicator = isExemptIndicator;
	}

	public String getNotes() {
		return notes;
	}

	public void setNotes(String notes) {
		this.notes = notes;
	}
	public Integer getIsAutoDeductionDefault() {
		return isAutoDeductionDefault;
	}
	public void setIsAutoDeductionDefault(Integer isAutoDeductionDefault) {
		this.isAutoDeductionDefault = isAutoDeductionDefault;
	}
}
