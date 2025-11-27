package com.capspay.dto.timecard;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.List;

public class HourTimecardGrossDto implements Serializable {
	
	private static final long serialVersionUID = -1985404879250899532L;

	private Long timecardGrossId;
	private Long timecardHeaderId;
	private Long timecardDayId;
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
	private Integer payTypeId;
	private String payType;
	private String payTypeCode;
	private String payTypeCodeDescription;
	private String payTypeDescription;
	private BigDecimal multiplier = BigDecimal.ZERO;
	private BigDecimal guaranteeHours;
	private String workState;
	private String workCountry;
	private Integer isMultiple;
	private Integer isUsage;
	private Integer isOverridePayAmount;
	private Integer isOverrideSickTimeHours;
	private Integer isHideRate;
	private Integer isVacation;
	private Integer isHoliday;
	private Integer isTaxable;
	private Integer isCompable;
	private Integer isBillable;
	private Integer isFringeable;
	private Integer isActualWork;
	private BigDecimal pensionHours;
	private BigDecimal sickTimeHours;
	private BigDecimal actualWorkHours;
	private Integer contractId;
	private String contractType;
	private String contractName;
	private Integer contractUnionId;
	private String unionId;
	private Integer contractUnionScheduleId;
	private Integer contractUnionScheduleOccupationId;
	private String occupationCode;
	private String occupationDescription;
	private String startOfWeek;
	private String workStartDate;
	private String workEndDate;
	private String workLocation;
	private Integer locationId;
	private String geoCode;
	private BigDecimal payRate;
	private BigDecimal hourlyPayRate;
	private BigDecimal hourlyOTRate;
	private Integer workZoneId;
	private String workZone;
//	private Integer workStatusId;
	private String workStatus;
	private Integer isSickTimeAccrual;
	private BigDecimal calculateRate;
	private BigDecimal payUnits;
	private BigDecimal scale;
	private BigDecimal payAmount;
	private Integer clientProductionJobNumberId;

	private String cpjn;
	private String productionJobNumberDescription;
	private Integer isProduction=0; // isOnProd
	private String voucherNumber;
	private Integer day; //dayNumber
	private String expenseLocation;
	private Integer isCwftExempt;
	private Integer updateCount;
	private Integer deleted;
	private String updateUser;
	private Long batchId;
	private String batchType;
	private Integer timecardExpenseId;
	private Integer projectLocationId;
	private Integer unionLocalId;
	private Integer productionJobNumber;
	
	private String expMask;
	private String expMaskCorp;
	private Integer isCommissionable;
	private Integer isExpense;
	private Integer isFeesable;
	private Integer isMisc;
	private Integer isSession; //isOtherPay
	private Integer isSupplementalPay;
	private String revMask;
	private String revMaskCorp;
	private Integer sortOrder;
	private Integer projectEmployeeId;
	private String locationCode;
	private Integer isShowLocation;
	
	private Integer eorEmployeeId;
	private String ssn;
	private String firstName;
	private String lastName;
	private Integer userId;
	private Integer isDeductionCalculated;
	private Integer isContractActive;
	private BigDecimal pensionGross = BigDecimal.ZERO;
	private BigDecimal pensionUnits = BigDecimal.ZERO;
	private Integer isExemptIndicator;
	private Integer isRegularPay;
	private Integer IsRateLessThanExemptWage;
	private Integer isHomeState;
	private Integer isExpenseIndicator = 0;

	private Integer expenseOnly = 0;
	private Integer isWorkedHours;

	private Integer mp1Units;
	private Integer mp2Units;
	private String isMealCon;
	private Integer clientEmployeeAlternateID;
	private List<ImportTimecardMessageDto> grossErrors = new ArrayList<>();
	private List<ImportTimecardMessageDto> grossWarnings = new ArrayList<>();
	private String locationZipCode;
	private String notes;
	private boolean isSkipDayTC = false;

	private Integer clientEmployeeId;
	private String city;
	private Integer isForeignLocation;

	private String zipCode;

	private BigDecimal amountBDefault;

	private BigDecimal unitbDefault;

	private Integer isAutoDeductionDefault;
	public Long getTimecardGrossId() {
		return timecardGrossId;
	}

	public void setTimecardGrossId(Long timecardGrossId) {
		this.timecardGrossId = timecardGrossId;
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

	public String getPayTypeCode() {
		return payTypeCode;
	}

	public void setPayTypeCode(String payTypeCode) {
		this.payTypeCode = payTypeCode;
	}

	public String getPayTypeCodeDescription() {
		return payTypeCodeDescription;
	}

	public void setPayTypeCodeDescription(String payTypeCodeDescription) {
		this.payTypeCodeDescription = payTypeCodeDescription;
	}

	public String getPayTypeDescription() {
		return payTypeDescription;
	}

	public void setPayTypeDescription(String payTypeDescription) {
		this.payTypeDescription = payTypeDescription;
	}

	public BigDecimal getMultiplier() {
		return multiplier;
	}

	public void setMultiplier(BigDecimal multiplier) {
		this.multiplier = multiplier;
	}

	public BigDecimal getGuaranteeHours() {
		return guaranteeHours;
	}

	public void setGuaranteeHours(BigDecimal guaranteeHours) {
		this.guaranteeHours = guaranteeHours;
	}

	public String getWorkState() {
		return workState;
	}

	public void setWorkState(String workState) {
		this.workState = workState;
	}

	public String getWorkCountry() {
		return workCountry;
	}

	public void setWorkCountry(String workCountry) {
		this.workCountry = workCountry;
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

	public Integer getIsOverridePayAmount() {
		return isOverridePayAmount;
	}

	public void setIsOverridePayAmount(Integer isOverridePayAmount) {
		this.isOverridePayAmount = isOverridePayAmount;
	}

	public Integer getIsOverrideSickTimeHours() {
		return isOverrideSickTimeHours;
	}

	public void setIsOverrideSickTimeHours(Integer isOverrideSickTimeHours) {
		this.isOverrideSickTimeHours = isOverrideSickTimeHours;
	}

	public Integer getIsHideRate() {
		return isHideRate;
	}

	public void setIsHideRate(Integer isHideRate) {
		this.isHideRate = isHideRate;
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

	public Integer getIsBillable() {
		return isBillable;
	}

	public void setIsBillable(Integer isBillable) {
		this.isBillable = isBillable;
	}

	public Integer getIsFringeable() {
		return isFringeable;
	}

	public void setIsFringeable(Integer isFringeable) {
		this.isFringeable = isFringeable;
	}

	public Integer getIsActualWork() {
		return isActualWork;
	}

	public void setIsActualWork(Integer isActualWork) {
		this.isActualWork = isActualWork;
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

	public BigDecimal getActualWorkHours() {
		return actualWorkHours;
	}

	public void setActualWorkHours(BigDecimal actualWorkHours) {
		this.actualWorkHours = actualWorkHours;
	}

	public Integer getContractId() {
		return contractId;
	}

	public void setContractId(Integer contractId) {
		this.contractId = contractId;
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

	public Integer getContractUnionId() {
		return contractUnionId;
	}

	public void setContractUnionId(Integer contractUnionId) {
		this.contractUnionId = contractUnionId;
	}

	public String getUnionId() {
		return unionId;
	}

	public void setUnionId(String unionId) {
		this.unionId = unionId;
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

	public void setContractUnionScheduleOccupationId(Integer contractUnionScheduleOccupationId) {
		this.contractUnionScheduleOccupationId = contractUnionScheduleOccupationId;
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

	public String getStartOfWeek() {
		return startOfWeek;
	}

	public void setStartOfWeek(String startOfWeek) {
		this.startOfWeek = startOfWeek;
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
		
	public String getGeoCode() {
		return geoCode;
	}

	public void setGeoCode(String geoCode) {
		this.geoCode = geoCode;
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

	public Integer getWorkZoneId() {
		return workZoneId;
	}

	public void setWorkZoneId(Integer workZoneId) {
		this.workZoneId = workZoneId;
	}

	public String getWorkZone() {
		return workZone;
	}

	public void setWorkZone(String workZone) {
		this.workZone = workZone;
	}

	/*public Integer getWorkStatusId() {
		return workStatusId;
	}

	public void setWorkStatusId(Integer workStatusId) {
		this.workStatusId = workStatusId;
	}*/

	public String getWorkStatus() {
		return workStatus;
	}

	public void setWorkStatus(String workStatus) {
		this.workStatus = workStatus;
	}

	public Integer getIsSickTimeAccrual() {
		return isSickTimeAccrual;
	}

	public void setIsSickTimeAccrual(Integer isSickTimeAccrual) {
		this.isSickTimeAccrual = isSickTimeAccrual;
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

	public Integer getClientProductionJobNumberId() {
		return clientProductionJobNumberId;
	}

	public void setClientProductionJobNumberId(Integer clientProductionJobNumberId) {
		this.clientProductionJobNumberId = clientProductionJobNumberId;
	}

	public String getProductionJobNumberDescription() {
		return productionJobNumberDescription;
	}

	public void setProductionJobNumberDescription(String productionJobNumberDescription) {
		this.productionJobNumberDescription = productionJobNumberDescription;
	}

	public String getCpjn() {
		return cpjn;
	}
	public void setCpjn(String cpjn) {
		this.cpjn = cpjn;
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

	public Integer getDay() {
		return day;
	}

	public void setDay(Integer day) {
		this.day = day;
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

	public Integer getUpdateCount() {
		return updateCount;
	}

	public void setUpdateCount(Integer updateCount) {
		this.updateCount = updateCount;
	}

	public Integer getDeleted() {
		return deleted;
	}

	public void setDeleted(Integer deleted) {
		this.deleted = deleted;
	}

	public String getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(String updateUser) {
		this.updateUser = updateUser;
	}

	public Long getBatchId() {
		return batchId;
	}

	public void setBatchId(Long batchId) {
		this.batchId = batchId;
	}

	public String getBatchType() {
		return batchType;
	}

	public void setBatchType(String batchType) {
		this.batchType = batchType;
	}

	public Integer getTimecardExpenseId() {
		return timecardExpenseId;
	}

	public void setTimecardExpenseId(Integer timecardExpenseId) {
		this.timecardExpenseId = timecardExpenseId;
	}

	public Integer getProjectLocationId() {
		return projectLocationId;
	}

	public void setProjectLocationId(Integer projectLocationId) {
		this.projectLocationId = projectLocationId;
	}

	public Integer getUnionLocalId() {
		return unionLocalId;
	}

	public void setUnionLocalId(Integer unionLocalId) {
		this.unionLocalId = unionLocalId;
	}

	public Integer getProductionJobNumber() {
		return productionJobNumber;
	}

	public void setProductionJobNumber(Integer productionJobNumber) {
		this.productionJobNumber = productionJobNumber;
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

	public Integer getIsSession() {
		return isSession;
	}

	public void setIsSession(Integer isSession) {
		this.isSession = isSession;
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

	public Integer getSortOrder() {
		return sortOrder;
	}

	public void setSortOrder(Integer sortOrder) {
		this.sortOrder = sortOrder;
	}

	public Integer getProjectEmployeeId() {
		return projectEmployeeId;
	}

	public void setProjectEmployeeId(Integer projectEmployeeId) {
		this.projectEmployeeId = projectEmployeeId;
	}

	public String getLocationCode() {
		return locationCode;
	}

	public void setLocationCode(String locationCode) {
		this.locationCode = locationCode;
	}

	public Integer getIsShowLocation() {
		return isShowLocation;
	}

	public void setIsShowLocation(Integer isShowLocation) {
		this.isShowLocation = isShowLocation;
	}

	public Integer getEorEmployeeId() {
		return eorEmployeeId;
	}

	public void setEorEmployeeId(Integer eorEmployeeId) {
		this.eorEmployeeId = eorEmployeeId;
	}

	public String getSsn() {
		return ssn;
	}

	public void setSsn(String ssn) {
		this.ssn = ssn;
	}

	public String getFirstName() {
		return firstName;
	}

	public void setFirstName(String firstName) {
		this.firstName = firstName;
	}

	public String getLastName() {
		return lastName;
	}

	public void setLastName(String lastName) {
		this.lastName = lastName;
	}

	public Integer getUserId() {
		return userId;
	}

	public void setUserId(Integer userId) {
		this.userId = userId;
	}

	public Integer getIsDeductionCalculated() {
		return isDeductionCalculated;
	}

	public void setIsDeductionCalculated(Integer isDeductionCalculated) {
		this.isDeductionCalculated = isDeductionCalculated;
	}

	public Integer getIsContractActive() {
		return isContractActive;
	}

	public void setIsContractActive(Integer isContractActive) {
		this.isContractActive = isContractActive;
	}

	public BigDecimal getPensionGross() {
		return pensionGross;
	}

	public void setPensionGross(BigDecimal pensionGross) {
		this.pensionGross = pensionGross;
	}

	public BigDecimal getPensionUnits() {
		return pensionUnits;
	}

	public void setPensionUnits(BigDecimal pensionUnits) {
		this.pensionUnits = pensionUnits;
	}

	public Integer getIsExemptIndicator() {
		return isExemptIndicator;
	}

	public void setIsExemptIndicator(Integer isExemptIndicator) {
		this.isExemptIndicator = isExemptIndicator;
	}

	public Integer getIsRegularPay() {
		return isRegularPay;
	}

	public void setIsRegularPay(Integer isRegularPay) {
		this.isRegularPay = isRegularPay;
	}

	public Integer getIsHomeState() {
		return isHomeState;
	}

	public void setIsHomeState(Integer isHomeState) {
		this.isHomeState = isHomeState;
	}

	public int getIsExpenseIndicator() {
		return isExpenseIndicator;
	}

	public void setIsExpenseIndicator(int isExpenseIndicator) {
		this.isExpenseIndicator = isExpenseIndicator;
	}

	public Integer getExpenseOnly() {
		return expenseOnly;
	}

	public void setExpenseOnly(Integer expenseOnly) {
		this.expenseOnly = expenseOnly;
	}
	public Integer getIsWorkedHours() {
		return isWorkedHours;
	}

	public void setIsWorkedHours(Integer isWorkedHours) {
		this.isWorkedHours = isWorkedHours;
	}

	public Integer getIsRateLessThanExemptWage() {
		return IsRateLessThanExemptWage;
	}

	public void setIsRateLessThanExemptWage(Integer isRateLessThanExemptWage) {
		IsRateLessThanExemptWage = isRateLessThanExemptWage;
	}

	public void setIsExpenseIndicator(Integer isExpenseIndicator) {
		this.isExpenseIndicator = isExpenseIndicator;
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
	public String getIsMealCon() {
		return isMealCon;
	}
	public void setIsMealCon(String isMealCon) {
		this.isMealCon = isMealCon;
	}

	public Integer getClientEmployeeAlternateID() {
		return clientEmployeeAlternateID;
	}

	public void setClientEmployeeAlternateID(Integer clientEmployeeAlternateID) {
		this.clientEmployeeAlternateID = clientEmployeeAlternateID;
	}

	public List<ImportTimecardMessageDto> getGrossErrors() {
		return grossErrors;
	}

	public void setGrossErrors(List<ImportTimecardMessageDto> grossErrors) {
		this.grossErrors = grossErrors;
	}

	public List<ImportTimecardMessageDto> getGrossWarnings() {
		return grossWarnings;
	}

	public void setGrossWarnings(List<ImportTimecardMessageDto> grossWarnings) {
		this.grossWarnings = grossWarnings;
	}

	public String getLocationZipCode() {
		return locationZipCode;
	}

	public void setLocationZipCode(String locationZipCode) {
		this.locationZipCode = locationZipCode;
	}

	public String getNotes() {
		return notes;
	}

	public void setNotes(String notes) {
		this.notes = notes;
	}

	public boolean isSkipDayTC() {
		return isSkipDayTC;
	}

	public void setSkipDayTC(boolean skipDayTC) {
		isSkipDayTC = skipDayTC;
	}
	public Integer getClientEmployeeId() {
		return clientEmployeeId;
	}

	public void setClientEmployeeId(Integer clientEmployeeId) {
		this.clientEmployeeId = clientEmployeeId;
	}

	public String getCity() {
		return city;
	}

	public void setCity(String city) {
		this.city = city;
	}

	public Integer getIsForeignLocation() {
		return isForeignLocation;
	}

	public void setIsForeignLocation(Integer isForeignLocation) {
		this.isForeignLocation = isForeignLocation;
	}

	public String getZipCode() {
		return zipCode;
	}

	public void setZipCode(String zipCode) {
		this.zipCode = zipCode;
	}

	public BigDecimal getAmountBDefault() {
		return amountBDefault;
	}

	public void setAmountBDefault(BigDecimal amountBDefault) {
		this.amountBDefault = amountBDefault;
	}

	public BigDecimal getUnitbDefault() {
		return unitbDefault;
	}

	public void setUnitbDefault(BigDecimal unitbDefault) {
		this.unitbDefault = unitbDefault;
	}
	public Integer getIsAutoDeductionDefault() {
		return isAutoDeductionDefault;
	}
	public void setIsAutoDeductionDefault(Integer isAutoDeductionDefault) {
		this.isAutoDeductionDefault = isAutoDeductionDefault;
	}
}

