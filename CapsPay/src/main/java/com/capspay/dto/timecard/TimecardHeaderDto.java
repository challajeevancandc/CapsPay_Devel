package com.capspay.dto.timecard;

import com.capspay.dto.common.NoteDto;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.Date;
import java.util.List;



public class TimecardHeaderDto implements Serializable {

	private static final long serialVersionUID = 1L;

	private Long timecardHeaderId;
	private Integer locationId;
	private Integer projectLocationId;
	private Integer clientProductionJobNumberId;
	private Integer projectId;
	private Long batchId;
	private String batchStatus;
	private Integer projectEmployeeId;
	
	private Long timecardHeaderAdjustedFromId;
	private Integer timecardTypeId;
	private Integer unionLocalId;
	private Integer contractId;
	private Integer paySheetId;
	private Integer calcError;
	private String startOfWeek;
	private String workStartWeek;
	private Integer createdBy;
	private Integer isNoPension;
	private Integer occupationId;
	private BigDecimal payRate;
	private String rateUnit;
	private BigDecimal hourlyPayRate;
	private Integer isPayPremiumOT;
	private BigDecimal otPremiumBasedOn;
	private BigDecimal hourlyOTRate;
	private Integer priorPeriodWorkDays;
	private Integer isOverrideConsecDays;
	private BigDecimal guaranteeHours;
	private Integer guaranteeDays;
	private BigDecimal minCallHours;
	private Integer isPayoutHoliday;
	private Integer isPayoutVacation;
	private Integer isPayoutOtOnly;
	private Integer isPayoutStOnly;
	private BigDecimal totalGross;
	private BigDecimal totalExpenses;
	private BigDecimal totalOtherPay;
	private BigDecimal estimatedGross;
	private String payFrequency;
	private String voucherNumber;
	private Integer isNewCommercial;
	private Integer isNegativeAdjustment;
	private Integer hireLocationId;
	private Integer isAllowPartialWorkWeek;
	private Integer isDeductionCalculated;
	private Integer isFringesCalculated;
	private Integer deleted;
	private Integer updateCount;
	private Date updateDatetime;
	private Integer updateUser;
	private String residentGeoCode;
	private Integer workPeriodD;
	private Integer workPeriodW;
	private Integer workPeriodBW;
	private Integer workPeriodSM;
	private Integer workPeriodM;
	private Integer workPeriodQ;
	private Integer workPeriodSA;
	private Integer workPeriodA;
	private String checkMemo;
	private Integer isFlagged;
	private Integer isCfwtExempt;
	private Integer isCfwtExemptForBatch;
	private Integer isSickTimeAccrualForBatch;
	private Integer isSickTimeAccrual;
	private Integer prevTypeCardTypeId;
	private String fullAddress;
	private String ssn;
	private String lastName;
	private String firstName;
	private String employeeTypeName;
	private String corporationName;
	private String message;
	private Integer contractUnionScheduleOccupationId;
	private String userId;
	private Integer eorEmployeeId;
	private String dueDate;
	private Integer contractUnionId;
	private Integer contractUnionScheduleId;
	private Integer clientEmployeeId;

	List<HourTimecardGrossDto> hourTimecardGrossList;
	
	private Long timecardHeaderOverridenFromId;
	private String createdId;
	private String createdOn;
	private Integer isPensionAdjustment;
	private String agentName;
	private String agentAddress;
	private BigDecimal roundedGross = BigDecimal.ZERO;
	private String source;
	private Integer eorId;
	private int isMinWageError = 0;
	private BigDecimal paidGross = BigDecimal.ZERO;
	private String status;

	private String timecardStatus;

	private Integer batchErrorCount;

	private Integer isBatchDefault = 0;

	private Integer clientEmployeeAlternateID;

	private String importFileReference;
	private String timeCardTrackingId;
	private List<ImportTimecardMessageDto> importTimecardMessageList;
	private List<NoteDto> notesData;
	private String externalReferenceId;
	private String payrollSource;
	private Integer isStandardTime;

	public Long getTimecardHeaderId() {
		return timecardHeaderId;
	}

	public void setTimecardHeaderId(Long timecardHeaderId) {
		this.timecardHeaderId = timecardHeaderId;
	}

	public Integer getLocationId() {
		return locationId;
	}

	public void setLocationId(Integer locationId) {
		this.locationId = locationId;
	}

	public Integer getProjectLocationId() {
		return projectLocationId;
	}

	public void setProjectLocationId(Integer projectLocationId) {
		this.projectLocationId = projectLocationId;
	}

	public Integer getClientProductionJobNumberId() {
		return clientProductionJobNumberId;
	}

	public void setClientProductionJobNumberId(Integer clientProductionJobNumberId) {
		this.clientProductionJobNumberId = clientProductionJobNumberId;
	}

	public Integer getProjectId() {
		return projectId;
	}

	public void setProjectId(Integer projectId) {
		this.projectId = projectId;
	}

	public Long getBatchId() {
		return batchId;
	}

	public void setBatchId(Long batchId) {
		this.batchId = batchId;
	}

	public String getBatchStatus() {
		return batchStatus;
	}

	public void setBatchStatus(String batchStatus) {
		this.batchStatus = batchStatus;
	}

	public Integer getProjectEmployeeId() {
		return projectEmployeeId;
	}

	public void setProjectEmployeeId(Integer projectEmployeeId) {
		this.projectEmployeeId = projectEmployeeId;
	}

	public Long getTimecardHeaderAdjustedFromId() {
		return timecardHeaderAdjustedFromId;
	}

	public void setTimecardHeaderAdjustedFromId(Long timecardHeaderAdjustedFromId) {
		this.timecardHeaderAdjustedFromId = timecardHeaderAdjustedFromId;
	}

	public Integer getTimecardTypeId() {
		return timecardTypeId;
	}

	public void setTimecardTypeId(Integer timecardTypeId) {
		this.timecardTypeId = timecardTypeId;
	}
	
	public Integer getUnionLocalId() {
		return unionLocalId;
	}

	public void setUnionLocalId(Integer unionLocalId) {
		this.unionLocalId = unionLocalId;
	}

	public Integer getContractId() {
		return contractId;
	}

	public void setContractId(Integer contractId) {
		this.contractId = contractId;
	}

	public Integer getPaySheetId() {
		return paySheetId;
	}

	public void setPaySheetId(Integer paySheetId) {
		this.paySheetId = paySheetId;
	}

	public Integer getCalcError() {
		return calcError;
	}

	public void setCalcError(Integer calcError) {
		this.calcError = calcError;
	}

	public String getStartOfWeek() {
		return startOfWeek;
	}

	public void setStartOfWeek(String startOfWeek) {
		this.startOfWeek = startOfWeek;
	}

	public String getWorkStartWeek() {
		return workStartWeek;
	}

	public void setWorkStartWeek(String workStartWeek) {
		this.workStartWeek = workStartWeek;
	}

	public Integer getCreatedBy() {
		return createdBy;
	}

	public void setCreatedBy(Integer createdBy) {
		this.createdBy = createdBy;
	}

	public Integer getIsNoPension() {
		return isNoPension;
	}

	public void setIsNoPension(Integer isNoPension) {
		this.isNoPension = isNoPension;
	}

	public Integer getOccupationId() {
		return occupationId;
	}

	public void setOccupationId(Integer occupationId) {
		this.occupationId = occupationId;
	}

	public BigDecimal getPayRate() {
		return payRate;
	}

	public void setPayRate(BigDecimal payRate) {
		this.payRate = payRate;
	}

	public String getRateUnit() {
		return rateUnit;
	}

	public void setRateUnit(String rateUnit) {
		this.rateUnit = rateUnit;
	}

	public BigDecimal getHourlyPayRate() {
		return hourlyPayRate;
	}

	public void setHourlyPayRate(BigDecimal hourlyPayRate) {
		this.hourlyPayRate = hourlyPayRate;
	}

	public Integer getIsPayPremiumOT() {
		return isPayPremiumOT;
	}

	public void setIsPayPremiumOT(Integer isPayPremiumOT) {
		this.isPayPremiumOT = isPayPremiumOT;
	}

	public BigDecimal getOtPremiumBasedOn() {
		return otPremiumBasedOn;
	}

	public void setOtPremiumBasedOn(BigDecimal otPremiumBasedOn) {
		this.otPremiumBasedOn = otPremiumBasedOn;
	}

	public BigDecimal getHourlyOTRate() {
		return hourlyOTRate;
	}

	public void setHourlyOTRate(BigDecimal hourlyOTRate) {
		this.hourlyOTRate = hourlyOTRate;
	}

	public Integer getPriorPeriodWorkDays() {
		return priorPeriodWorkDays;
	}

	public void setPriorPeriodWorkDays(Integer priorPeriodWorkDays) {
		this.priorPeriodWorkDays = priorPeriodWorkDays;
	}

	public Integer getIsOverrideConsecDays() {
		return isOverrideConsecDays;
	}

	public void setIsOverrideConsecDays(Integer isOverrideConsecDays) {
		this.isOverrideConsecDays = isOverrideConsecDays;
	}

	public BigDecimal getGuaranteeHours() {
		return guaranteeHours;
	}

	public void setGuaranteeHours(BigDecimal guaranteeHours) {
		this.guaranteeHours = guaranteeHours;
	}

	public Integer getGuaranteeDays() {
		return guaranteeDays;
	}

	public void setGuaranteeDays(Integer guaranteeDays) {
		this.guaranteeDays = guaranteeDays;
	}

	public BigDecimal getMinCallHours() {
		return minCallHours;
	}

	public void setMinCallHours(BigDecimal minCallHours) {
		this.minCallHours = minCallHours;
	}

	public Integer getIsPayoutHoliday() {
		return isPayoutHoliday;
	}

	public void setIsPayoutHoliday(Integer isPayoutHoliday) {
		this.isPayoutHoliday = isPayoutHoliday;
	}

	public Integer getIsPayoutVacation() {
		return isPayoutVacation;
	}

	public void setIsPayoutVacation(Integer isPayoutVacation) {
		this.isPayoutVacation = isPayoutVacation;
	}

	public Integer getIsPayoutOtOnly() {
		return isPayoutOtOnly;
	}

	public void setIsPayoutOtOnly(Integer isPayoutOtOnly) {
		this.isPayoutOtOnly = isPayoutOtOnly;
	}

	public Integer getIsPayoutStOnly() {
		return isPayoutStOnly;
	}

	public void setIsPayoutStOnly(Integer isPayoutStOnly) {
		this.isPayoutStOnly = isPayoutStOnly;
	}

	public BigDecimal getTotalGross() {
		return totalGross;
	}

	public void setTotalGross(BigDecimal totalGross) {
		this.totalGross = totalGross;
	}

	public BigDecimal getTotalExpenses() {
		return totalExpenses;
	}

	public void setTotalExpenses(BigDecimal totalExpenses) {
		this.totalExpenses = totalExpenses;
	}

	public BigDecimal getTotalOtherPay() {
		return totalOtherPay;
	}

	public void setTotalOtherPay(BigDecimal totalOtherPay) {
		this.totalOtherPay = totalOtherPay;
	}

	public BigDecimal getEstimatedGross() {
		return estimatedGross;
	}

	public void setEstimatedGross(BigDecimal estimatedGross) {
		this.estimatedGross = estimatedGross;
	}

	public String getPayFrequency() {
		return payFrequency;
	}

	public void setPayFrequency(String payFrequency) {
		this.payFrequency = payFrequency;
	}

	public String getVoucherNumber() {
		return voucherNumber;
	}

	public void setVoucherNumber(String voucherNumber) {
		this.voucherNumber = voucherNumber;
	}

	public Integer getIsNewCommercial() {
		return isNewCommercial;
	}

	public void setIsNewCommercial(Integer isNewCommercial) {
		this.isNewCommercial = isNewCommercial;
	}

	public Integer getIsNegativeAdjustment() {
		return isNegativeAdjustment;
	}

	public void setIsNegativeAdjustment(Integer isNegativeAdjustment) {
		this.isNegativeAdjustment = isNegativeAdjustment;
	}

	public Integer getHireLocationId() {
		return hireLocationId;
	}

	public void setHireLocationId(Integer hireLocationId) {
		this.hireLocationId = hireLocationId;
	}

	public Integer getIsAllowPartialWorkWeek() {
		return isAllowPartialWorkWeek;
	}

	public void setIsAllowPartialWorkWeek(Integer isAllowPartialWorkWeek) {
		this.isAllowPartialWorkWeek = isAllowPartialWorkWeek;
	}

	public Integer getIsDeductionCalculated() {
		return isDeductionCalculated;
	}

	public void setIsDeductionCalculated(Integer isDeductionCalculated) {
		this.isDeductionCalculated = isDeductionCalculated;
	}

	public Integer getIsFringesCalculated() {
		return isFringesCalculated;
	}

	public void setIsFringesCalculated(Integer isFringesCalculated) {
		this.isFringesCalculated = isFringesCalculated;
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

	public String getResidentGeoCode() {
		return residentGeoCode;
	}

	public void setResidentGeoCode(String residentGeoCode) {
		this.residentGeoCode = residentGeoCode;
	}

	public Integer getWorkPeriodD() {
		return workPeriodD;
	}

	public void setWorkPeriodD(Integer workPeriodD) {
		this.workPeriodD = workPeriodD;
	}

	public Integer getWorkPeriodW() {
		return workPeriodW;
	}

	public void setWorkPeriodW(Integer workPeriodW) {
		this.workPeriodW = workPeriodW;
	}

	public Integer getWorkPeriodBW() {
		return workPeriodBW;
	}

	public void setWorkPeriodBW(Integer workPeriodBW) {
		this.workPeriodBW = workPeriodBW;
	}

	public Integer getWorkPeriodSM() {
		return workPeriodSM;
	}

	public void setWorkPeriodSM(Integer workPeriodSM) {
		this.workPeriodSM = workPeriodSM;
	}

	public Integer getWorkPeriodM() {
		return workPeriodM;
	}

	public void setWorkPeriodM(Integer workPeriodM) {
		this.workPeriodM = workPeriodM;
	}

	public Integer getWorkPeriodQ() {
		return workPeriodQ;
	}

	public void setWorkPeriodQ(Integer workPeriodQ) {
		this.workPeriodQ = workPeriodQ;
	}

	public Integer getWorkPeriodSA() {
		return workPeriodSA;
	}

	public void setWorkPeriodSA(Integer workPeriodSA) {
		this.workPeriodSA = workPeriodSA;
	}

	public Integer getWorkPeriodA() {
		return workPeriodA;
	}

	public void setWorkPeriodA(Integer workPeriodA) {
		this.workPeriodA = workPeriodA;
	}

	public String getCheckMemo() {
		return checkMemo;
	}

	public void setCheckMemo(String checkMemo) {
		this.checkMemo = checkMemo;
	}

	public Integer getIsFlagged() {
		return isFlagged;
	}

	public void setIsFlagged(Integer isFlagged) {
		this.isFlagged = isFlagged;
	}

	public Integer getIsCfwtExempt() {
		return isCfwtExempt;
	}

	public void setIsCfwtExempt(Integer isCfwtExempt) {
		this.isCfwtExempt = isCfwtExempt;
	}

	public Integer getIsCfwtExemptForBatch() {
		return isCfwtExemptForBatch;
	}

	public void setIsCfwtExemptForBatch(Integer isCfwtExemptForBatch) {
		this.isCfwtExemptForBatch = isCfwtExemptForBatch;
	}

	public Integer getIsSickTimeAccrualForBatch() {
		return isSickTimeAccrualForBatch;
	}

	public void setIsSickTimeAccrualForBatch(Integer isSickTimeAccrualForBatch) {
		this.isSickTimeAccrualForBatch = isSickTimeAccrualForBatch;
	}

	public Integer getIsSickTimeAccrual() {
		return isSickTimeAccrual;
	}

	public void setIsSickTimeAccrual(Integer isSickTimeAccrual) {
		this.isSickTimeAccrual = isSickTimeAccrual;
	}

	public Integer getPrevTypeCardTypeId() {
		return prevTypeCardTypeId;
	}

	public void setPrevTypeCardTypeId(Integer prevTypeCardTypeId) {
		this.prevTypeCardTypeId = prevTypeCardTypeId;
	}

	public String getFullAddress() {
		return fullAddress;
	}

	public void setFullAddress(String fullAddress) {
		this.fullAddress = fullAddress;
	}

	public String getSsn() {
		return ssn;
	}

	public void setSsn(String ssn) {
		this.ssn = ssn;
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

	public String getEmployeeTypeName() {
		return employeeTypeName;
	}

	public void setEmployeeTypeName(String employeeTypeName) {
		this.employeeTypeName = employeeTypeName;
	}

	public String getCorporationName() {
		return corporationName;
	}

	public void setCorporationName(String corporationName) {
		this.corporationName = corporationName;
	}

	public String getMessage() {
		return message;
	}

	public void setMessage(String message) {
		this.message = message;
	}

	public Integer getContractUnionScheduleOccupationId() {
		return contractUnionScheduleOccupationId;
	}

	public void setContractUnionScheduleOccupationId(Integer contractUnionScheduleOccupationId) {
		this.contractUnionScheduleOccupationId = contractUnionScheduleOccupationId;
	}

	public String getUserId() {
		return userId;
	}

	public void setUserId(String userId) {
		this.userId = userId;
	}

	public Integer getEorEmployeeId() {
		return eorEmployeeId;
	}

	public void setEorEmployeeId(Integer eorEmployeeId) {
		this.eorEmployeeId = eorEmployeeId;
	}

	public String getDueDate() {
		return dueDate;
	}

	public void setDueDate(String dueDate) {
		this.dueDate = dueDate;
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

	public List<HourTimecardGrossDto> getHourTimecardGrossList() {
		return hourTimecardGrossList;
	}

	public void setHourTimecardGrossList(
			List<HourTimecardGrossDto> hourTimecardGrossList) {
		this.hourTimecardGrossList = hourTimecardGrossList;
	}

	public Integer getClientEmployeeId() {
		return clientEmployeeId;
	}

	public void setClientEmployeeId(Integer clientEmployeeId) {
		this.clientEmployeeId = clientEmployeeId;
	}

	public Long getTimecardHeaderOverridenFromId() {
		return timecardHeaderOverridenFromId;
	}

	public void setTimecardHeaderOverridenFromId(Long timecardHeaderOverridenFromId) {
		this.timecardHeaderOverridenFromId = timecardHeaderOverridenFromId;
	}

	public String getCreatedId() {
		return createdId;
	}

	public void setCreatedId(String createdId) {
		this.createdId = createdId;
	}

	public String getCreatedOn() {
		return createdOn;
	}

	public void setCreatedOn(String createdOn) {
		this.createdOn = createdOn;
	}

	public Integer getIsPensionAdjustment() {
		return isPensionAdjustment;
	}

	public void setIsPensionAdjustment(Integer isPensionAdjustment) {
		this.isPensionAdjustment = isPensionAdjustment;
	}

	public String getAgentName() {
		return agentName;
	}

	public void setAgentName(String agentName) {
		this.agentName = agentName;
	}

	public String getAgentAddress() {
		return agentAddress;
	}

	public void setAgentAddress(String agentAddress) {
		this.agentAddress = agentAddress;
	}

	public BigDecimal getRoundedGross() {
		return roundedGross;
	}

	public void setRoundedGross(BigDecimal roundedGross) {
		this.roundedGross = roundedGross;
	}

	public String getSource() {
		return source;
	}

	public void setSource(String source) {
		this.source = source;
	}
	public Integer getEorId() {
		return eorId;
	}

	public void setEorId(Integer eorId) {
		this.eorId = eorId;
	}

	public int getIsMinWageError() {
		return isMinWageError;
	}

	public void setIsMinWageError(int isMinWageError) {
		this.isMinWageError = isMinWageError;
	}
	public BigDecimal getPaidGross() {
		return paidGross;
	}

	public void setPaidGross(BigDecimal paidGross) {
		this.paidGross = paidGross;
	}

	public String getTimecardStatus() {
		return timecardStatus;
	}

	public void setTimecardStatus(String timecardStatus) {
		this.timecardStatus = timecardStatus;
	}

	public Integer getBatchErrorCount() {
		return batchErrorCount;
	}

	public void setBatchErrorCount(Integer batchErrorCount) {
		this.batchErrorCount = batchErrorCount;
	}

	public Integer getIsBatchDefault() {
		return isBatchDefault;
	}

	public void setIsBatchDefault(Integer isBatchDefault) {
		this.isBatchDefault = isBatchDefault;
	}

	public Integer getClientEmployeeAlternateID() {
		return clientEmployeeAlternateID;
	}

	public void setClientEmployeeAlternateID(Integer clientEmployeeAlternateID) {
		this.clientEmployeeAlternateID = clientEmployeeAlternateID;
	}

	public String getImportFileReference() {
		return importFileReference;
	}

	public void setImportFileReference(String importFileReference) {
		this.importFileReference = importFileReference;
	}

	public String getTimeCardTrackingId() {
		return timeCardTrackingId;
	}

	public void setTimeCardTrackingId(String timeCardTrackingId) {
		this.timeCardTrackingId = timeCardTrackingId;
	}

	public List<ImportTimecardMessageDto> getImportTimecardMessageList() {
		return importTimecardMessageList;
	}

	public void setImportTimecardMessageList(List<ImportTimecardMessageDto> importTimecardMessageList) {
		this.importTimecardMessageList = importTimecardMessageList;
	}

	public List<NoteDto> getNotesData() {
		return notesData;
	}

	public void setNotesData(List<NoteDto> notesData) {
		this.notesData = notesData;
	}

	public String getExternalReferenceId() {
		return externalReferenceId;
	}

	public void setExternalReferenceId(String externalReferenceId) {
		this.externalReferenceId = externalReferenceId;
	}

	public String getPayrollSource() {
		return payrollSource;
	}

	public void setPayrollSource(String payrollSource) {
		this.payrollSource = payrollSource;
	}

	public Integer getIsStandardTime() {
		return isStandardTime;
	}

	public void setIsStandardTime(Integer isStandardTime) {
		this.isStandardTime = isStandardTime;
	}
}
