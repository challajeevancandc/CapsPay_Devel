package com.capspay.dto.timecard;

import java.io.Serializable;
import java.math.BigDecimal;

public class HourTimecardGrossDto implements Serializable {
	
	private static final long serialVersionUID = -1985404879250899532L;

	private Integer paycardGrossId;
	
	private Integer batchId;
	
	private String batchType;
	
	private Integer paycardId;
	
	private Integer timecardDayId;
	
	private Integer timecardGrossId;
	
	private Integer timecardExpenseId;
	
	private Integer timecardOtherPayId;
	
	private Integer clientId;
	
	private Integer projectId;
	
	private Integer projectEmployeeId;
	
	private Integer eorEmployeeId;
	
	private String workState;
	
	private String geocode;
	
	private Integer projectLocationId;
	
	private Integer isVacationAccrual;
	
	private String unionId;
	
	private Integer multiplier;
	
	private String contractType;
	
	private String contractName;
	
	private String occupationCode;
	
	private String occupationDescription;
	
	private BigDecimal payRate;
	
	private BigDecimal hourlyPayRate;
	
	private BigDecimal hourlyOTRate;
	
	private BigDecimal guaranteeHours;
	
	private String amPayCode;
	
	private String rateUnits;
	
	private BigDecimal actualWorkHours;
	
	private String workZone;
	
	private String workStatus;
	
	private Integer isMultiple;
	
	private Integer isUsage;
	
	private Integer isVacation;
	
	private Integer isHoliday;
	
	private Integer isMisc;
	
	private Integer isExpense;
	
	private Integer isTaxable;
	
	private Integer isCompable;
	
	private Integer isFringeable;
	
	private Integer isCommissionable;
	
	private Integer isFeesable;
	
	private Integer isSupplementalPay;
	
	private Integer isExpSepCheck;
	
	private String revMask;
	
	private String expMask;
	
	private Integer paysheetId;
	
	private String startOfWeek;
	
	private String workStartDate;

	private String workEndDate;

	private String workLocation;

	private Integer locationId;

	private Integer isSickTimeAccrual;

	private Integer timecardHeaderId;

	private Integer contractId;

	private Integer contractUnionId;

	private Integer contractUnionScheduleId;

	private Integer contractUnionScheduleOccupationId;

	private Integer isHideRate;

	private Integer isOverrideSickTimeHours;

	private BigDecimal calculateRate;

	private BigDecimal payUnits;
	
	private Integer payTypeId;
	
	private String payType;

	private String payTypeDescription;

	private BigDecimal scale;

	private BigDecimal payAmount;

	private Integer isOverrideAmount;

	private BigDecimal pensionHours;

	private BigDecimal sickTimeHours;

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

	private Integer clientProductionJobNumberId;

	private String productionJobNumber;

	private Integer workZoneId;

	private Integer isProduction;

	private String voucherNumber;

	private Integer workStatusId;

	private Integer day;

	private Integer updateCount;

	private String updateUser;

	private String expenseLocation;
	
	private Integer isCwftExempt;

	public Integer getPaycardGrossId() {
		return paycardGrossId;
	}

	public void setPaycardGrossId(Integer paycardGrossId) {
		this.paycardGrossId = paycardGrossId;
	}

	public Integer getBatchId() {
		return batchId;
	}

	public void setBatchId(Integer batchId) {
		this.batchId = batchId;
	}

	public String getBatchType() {
		return batchType;
	}

	public void setBatchType(String batchType) {
		this.batchType = batchType;
	}

	public Integer getPaycardId() {
		return paycardId;
	}

	public void setPaycardId(Integer paycardId) {
		this.paycardId = paycardId;
	}

	public Integer getTimecardDayId() {
		return timecardDayId;
	}

	public void setTimecardDayId(Integer timecardDayId) {
		this.timecardDayId = timecardDayId;
	}

	public Integer getTimecardGrossId() {
		return timecardGrossId;
	}

	public void setTimecardGrossId(Integer timecardGrossId) {
		this.timecardGrossId = timecardGrossId;
	}

	public Integer getTimecardExpenseId() {
		return timecardExpenseId;
	}

	public void setTimecardExpenseId(Integer timecardExpenseId) {
		this.timecardExpenseId = timecardExpenseId;
	}

	public Integer getTimecardOtherPayId() {
		return timecardOtherPayId;
	}

	public void setTimecardOtherPayId(Integer timecardOtherPayId) {
		this.timecardOtherPayId = timecardOtherPayId;
	}

	public Integer getClientId() {
		return clientId;
	}

	public void setClientId(Integer clientId) {
		this.clientId = clientId;
	}

	public Integer getProjectId() {
		return projectId;
	}

	public void setProjectId(Integer projectId) {
		this.projectId = projectId;
	}

	public Integer getProjectEmployeeId() {
		return projectEmployeeId;
	}

	public void setProjectEmployeeId(Integer projectEmployeeId) {
		this.projectEmployeeId = projectEmployeeId;
	}

	public Integer getEorEmployeeId() {
		return eorEmployeeId;
	}

	public void setEorEmployeeId(Integer eorEmployeeId) {
		this.eorEmployeeId = eorEmployeeId;
	}

	public String getWorkState() {
		return workState;
	}

	public void setWorkState(String workState) {
		this.workState = workState;
	}

	public String getGeocode() {
		return geocode;
	}

	public void setGeocode(String geocode) {
		this.geocode = geocode;
	}

	public Integer getProjectLocationId() {
		return projectLocationId;
	}

	public void setProjectLocationId(Integer projectLocationId) {
		this.projectLocationId = projectLocationId;
	}

	public Integer getIsVacationAccrual() {
		return isVacationAccrual;
	}

	public void setIsVacationAccrual(Integer isVacationAccrual) {
		this.isVacationAccrual = isVacationAccrual;
	}

	public String getUnionId() {
		return unionId;
	}

	public void setUnionId(String unionId) {
		this.unionId = unionId;
	}

	public Integer getMultiplier() {
		return multiplier;
	}

	public void setMultiplier(Integer multiplier) {
		this.multiplier = multiplier;
	}

	public String getContractType() {
		return contractType;
	}

	public void setContractType(String contractType) {
		this.contractType = contractType;
	}

	public String getContractName() {
		return contractName;
	}

	public void setContractName(String contractName) {
		this.contractName = contractName;
	}

	public String getOccupationCode() {
		return occupationCode;
	}

	public void setOccupationCode(String occupationCode) {
		this.occupationCode = occupationCode;
	}

	public String getOccupationDescription() {
		return occupationDescription;
	}

	public void setOccupationDescription(String occupationDescription) {
		this.occupationDescription = occupationDescription;
	}

	public BigDecimal getPayRate() {
		return payRate;
	}

	public void setPayRate(BigDecimal payRate) {
		this.payRate = payRate;
	}

	public BigDecimal getHourlyPayRate() {
		return hourlyPayRate;
	}

	public void setHourlyPayRate(BigDecimal hourlyPayRate) {
		this.hourlyPayRate = hourlyPayRate;
	}

	public BigDecimal getHourlyOTRate() {
		return hourlyOTRate;
	}

	public void setHourlyOTRate(BigDecimal hourlyOTRate) {
		this.hourlyOTRate = hourlyOTRate;
	}

	public BigDecimal getGuaranteeHours() {
		return guaranteeHours;
	}

	public void setGuaranteeHours(BigDecimal guaranteeHours) {
		this.guaranteeHours = guaranteeHours;
	}

	public String getAmPayCode() {
		return amPayCode;
	}

	public void setAmPayCode(String amPayCode) {
		this.amPayCode = amPayCode;
	}

	public String getRateUnits() {
		return rateUnits;
	}

	public void setRateUnits(String rateUnits) {
		this.rateUnits = rateUnits;
	}

	public BigDecimal getActualWorkHours() {
		return actualWorkHours;
	}

	public void setActualWorkHours(BigDecimal actualWorkHours) {
		this.actualWorkHours = actualWorkHours;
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

	public Integer getIsSupplementalPay() {
		return isSupplementalPay;
	}

	public void setIsSupplementalPay(Integer isSupplementalPay) {
		this.isSupplementalPay = isSupplementalPay;
	}

	public Integer getIsExpSepCheck() {
		return isExpSepCheck;
	}

	public void setIsExpSepCheck(Integer isExpSepCheck) {
		this.isExpSepCheck = isExpSepCheck;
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

	public Integer getPaysheetId() {
		return paysheetId;
	}

	public void setPaysheetId(Integer paysheetId) {
		this.paysheetId = paysheetId;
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

	public String getStartOfWeek() {
		return startOfWeek;
	}

	public void setStartOfWeek(String startOfWeek) {
		this.startOfWeek = startOfWeek;
	}

	public String getWorkLocation() {
		return workLocation;
	}

	public void setWorkLocation(String workLocation) {
		this.workLocation = workLocation;
	}

	public Integer getLocationId() {
		return locationId;
	}

	public void setLocationId(Integer locationId) {
		this.locationId = locationId;
	}

	public Integer getIsSickTimeAccrual() {
		return isSickTimeAccrual;
	}

	public void setIsSickTimeAccrual(Integer isSickTimeAccrual) {
		this.isSickTimeAccrual = isSickTimeAccrual;
	}

	public Integer getTimecardHeaderId() {
		return timecardHeaderId;
	}

	public void setTimecardHeaderId(Integer timecardHeaderId) {
		this.timecardHeaderId = timecardHeaderId;
	}

	public Integer getContractId() {
		return contractId;
	}

	public void setContractId(Integer contractId) {
		this.contractId = contractId;
	}

	public Integer getContractUnionId() {
		return contractUnionId;
	}

	public void setContractUnionId(Integer contractUnionId) {
		this.contractUnionId = contractUnionId;
	}

	public Integer getContractUnionScheduleId() {
		return contractUnionScheduleId;
	}

	public void setContractUnionScheduleId(Integer contractUnionScheduleId) {
		this.contractUnionScheduleId = contractUnionScheduleId;
	}

	public Integer getContractUnionScheduleOccupationId() {
		return contractUnionScheduleOccupationId;
	}

	public void setContractUnionScheduleOccupationId(
			Integer contractUnionScheduleOccupationId) {
		this.contractUnionScheduleOccupationId = contractUnionScheduleOccupationId;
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

	public BigDecimal getCalculateRate() {
		return calculateRate;
	}

	public void setCalculateRate(BigDecimal calculateRate) {
		this.calculateRate = calculateRate;
	}

	public BigDecimal getPayUnits() {
		return payUnits;
	}

	public void setPayUnits(BigDecimal payUnits) {
		this.payUnits = payUnits;
	}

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

	public String getPayTypeDescription() {
		return payTypeDescription;
	}

	public void setPayTypeDescription(String payTypeDescription) {
		this.payTypeDescription = payTypeDescription;
	}

	public BigDecimal getScale() {
		return scale;
	}

	public void setScale(BigDecimal scale) {
		this.scale = scale;
	}

	public BigDecimal getPayAmount() {
		return payAmount;
	}

	public void setPayAmount(BigDecimal payAmount) {
		this.payAmount = payAmount;
	}

	public Integer getIsOverrideAmount() {
		return isOverrideAmount;
	}

	public void setIsOverrideAmount(Integer isOverrideAmount) {
		this.isOverrideAmount = isOverrideAmount;
	}

	public BigDecimal getPensionHours() {
		return pensionHours;
	}

	public void setPensionHours(BigDecimal pensionHours) {
		this.pensionHours = pensionHours;
	}

	public BigDecimal getSickTimeHours() {
		return sickTimeHours;
	}

	public void setSickTimeHours(BigDecimal sickTimeHours) {
		this.sickTimeHours = sickTimeHours;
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

	public Integer getClientProductionJobNumberId() {
		return clientProductionJobNumberId;
	}

	public void setClientProductionJobNumberId(Integer clientProductionJobNumberId) {
		this.clientProductionJobNumberId = clientProductionJobNumberId;
	}

	public String getProductionJobNumber() {
		return productionJobNumber;
	}

	public void setProductionJobNumber(String productionJobNumber) {
		this.productionJobNumber = productionJobNumber;
	}

	public Integer getWorkZoneId() {
		return workZoneId;
	}

	public void setWorkZoneId(Integer workZoneId) {
		this.workZoneId = workZoneId;
	}

	public Integer getIsProduction() {
		return isProduction;
	}

	public void setIsProduction(Integer isProduction) {
		this.isProduction = isProduction;
	}

	public String getVoucherNumber() {
		return voucherNumber;
	}

	public void setVoucherNumber(String voucherNumber) {
		this.voucherNumber = voucherNumber;
	}

	public Integer getWorkStatusId() {
		return workStatusId;
	}

	public void setWorkStatusId(Integer workStatusId) {
		this.workStatusId = workStatusId;
	}

	public Integer getDay() {
		return day;
	}

	public void setDay(Integer day) {
		this.day = day;
	}

	public Integer getUpdateCount() {
		return updateCount;
	}

	public void setUpdateCount(Integer updateCount) {
		this.updateCount = updateCount;
	}

	public String getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(String updateUser) {
		this.updateUser = updateUser;
	}

	public String getExpenseLocation() {
		return expenseLocation;
	}

	public void setExpenseLocation(String expenseLocation) {
		this.expenseLocation = expenseLocation;
	}

	public Integer getIsCwftExempt() {
		return isCwftExempt;
	}

	public void setIsCwftExempt(Integer isCwftExempt) {
		this.isCwftExempt = isCwftExempt;
	}

	
}

