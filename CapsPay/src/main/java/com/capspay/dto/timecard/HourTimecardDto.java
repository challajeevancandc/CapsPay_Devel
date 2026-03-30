package com.capspay.dto.timecard;

import com.capspay.dto.common.MessageDto;
import com.capspay.dto.common.NoteDto;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.List;


public class HourTimecardDto implements Serializable {

	private static final long serialVersionUID = -1985404879250899532L;

	// Initialized from TimeCard

	private Long timecardHeaderId;
	private Integer eorId;
	private Integer clientId;
	private String clientType;
	private Integer projectId;
	private Long batchId;
	private String batchType;
	private Integer projectEmployeeId;
	private String checkMemo;
	private Integer employeeTypeId;
	private Integer flagged;
	// From ClProject
	private String projectName;
	// From EmProjectEmployee
	private Integer clientEmployeeId;
	private String contractName;
	private Integer contractId;
	private Integer contractUnionId;
	private Integer contractUnionScheduleId;
	private String wcompTypeCode;
	private String agentName;
	private String agentAddress;
	
	// From EmEmployee
	private String lastName;
	private String firstName;
	private String middleName;
	private String ssn;
	private Integer eorEmployeeId;

	private String fullAddress;
	private String employeeTypeName;
	private String corporationName;

	// Coalesce From TimeCardHeader - EmOccupation
	private BigDecimal payRate;
	private String rateUnits = "H";
	private BigDecimal hourlyPayRate;
	private Integer isPayPremiumOT;
	private BigDecimal otPremiumBasedOn = BigDecimal.valueOf(10.0000D);
	private BigDecimal hourlyOTRate;
	// Coalesce From TimeCardHeader - PaBatch
	private Integer locationId;
	// From AxUnionLocal
	private String unionId;
	private Integer unionLocalId;
	// Coalesce From TimeCardHeader - EmScheduleOccupation
	private Integer contractUnionScheduleOccupationId;
	private String occupationCode;
	private String occupationDescription; // aka JobTitle

	// From TcTimecardHeader
	private String timecardType;
	private String prevTimecardType;

	// From PaBatch
	private String workStartWeek; // coalesced from  tc_timecard_header.startOfWeek in  HRCPayCardCompositeSqlMap.selectPcPayCardCompositeById
	private String dueDate;
	private Integer clientProductionJobNumberId;
	private String productionJobNumber;
	private String batchStatus;
	// EOR Employee
	private Integer isCwftExempt;
	private Integer isCfwtExemptForBatch;
	private Integer isSickTimeAccrual;
	private Integer isSickTimeAccrualForProject;
	private Integer isVacationAccrual;
	private Integer updateCount;
	private Integer updateUser;
	private String expenseLocation;
	private Integer projectLocationId;
	private String contractType;
	private String message;
	private String homeDivision;
	private Integer isCorp;
	private Long timecardHeaderAdjustmentId;
	private Integer isNegativeAdjustment;
	private Integer isAdjustBilling;
	private Integer isAdjustEOR;
	private Integer isVoidCheck;
	private Integer isAdjustOrigGeocode;
	private Integer isAdjustPendingEORTax;
	private String residentGeocode;
	private Integer workPeriodDay;
	private Integer workPeriodWeek;
	private Integer workPeriodByWeek;
	private Integer workPeriodSemiMonth;
	private Integer workPeriodMonth;
	private Integer workPeriodQuarter;
	private Integer workPeriodSemiAnnual;
	private Integer workPeriodAnnual;
	private String updateDatetime;
	private Integer workZoneId;
	private String workStatus;
	private Integer deleted;
	private Integer priorPeriodWorkDays;
	private Integer isNoPension;
	private Long timecardHeaderAdjustedFromId;
	private Integer timecardTypeId;
	
	//TCH 
	private Integer paySheetId;
	private Integer calcError;
	private String startOfWeek;
	private Integer createdBy;
	private String rateUnit;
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
	private Integer hireLocationId;
	private Integer isAllowPartialWorkWeek;
	private Integer isDeductionCalculated;
	private Integer isFringesCalculated;
	private String residentGeoCode;
	private Integer workPeriodD;
	private Integer workPeriodW;
	private Integer workPeriodBW;
	private Integer workPeriodSM;
	private Integer workPeriodM;
	private Integer workPeriodQ;
	private Integer workPeriodSA;
	private Integer workPeriodA;
	private Integer isFlagged;
	private Integer isCfwtExempt;
	private Integer isSickTimeAccrualForBatch;
	private Integer prevTypeCardTypeId;
	private Integer occupationId;
	private String userId;
	private String productionJobNumberDescription;
	private Integer isFringeable;
	private String fringeStatus;
	private Long invoiceGroupId;
	
	private int isEnableFringes;
	private Long timecardHeaderOverridenFromId;
	private Integer isOverride;
	private Integer isHomeState = 0;
	private Integer isPensionAdjustment = 0;
	
	private Integer homeStateLocationId;
	private Integer homeStateProjectLocationId;
	private String homeStateWorkLocation;
	private String locationCode;
	private BigDecimal roundedGross = BigDecimal.ZERO;
	private String source;
	// list of HourTimecard Gross List
	private List<HourTimecardGrossDto> hourTimecardGrossList;
	
	private String coiExpireWarningMsg = "";

	private BigDecimal paidGross;
	private List<MessageDto> messageList = new ArrayList<MessageDto>();

	private Integer isPaidGrossFlow;
	private int isMinWageError = 0;

	private BigDecimal excludedPaidGross;

	private Integer IsManageExcludedPaidGross;

	private BigDecimal workedHoursTotal;

	private Integer isBatchDefault;

	private Integer mp1Units;

	private Integer mp2Units;

	private Integer clientEmployeeAlternateID;
	private String notes;
	private List<ImportTimecardMessageDto> headerErrors = new ArrayList<>();
	private List<ImportTimecardMessageDto> headerWarnings = new ArrayList<>();
	private String timeCardTrackingId;
	private String packageTrackingId;
	private String importFileReference;
	private List<NoteDto> notesData;
	private List<ImportTimecardMessageDto> importTimecardMessageList;
	private Integer trackingKeySetId;
	private Integer isPEDraft;
	private Integer isCEDraft;
	private List<String> noteList = new ArrayList<>();

	private String externalReferenceId;

	private String payrollSource;

	private Integer isContractError;
	private Integer hasPayPeriod;
	private String payPeriodSOW;
	private String last4Ssn;
	private List<ImportTimecardDeductionDto> importTimecardDeduction;
	private String taxId;

	private Integer isAutoDeductionDefault;

	private String deductionType;
    private String country;


	public Long getTimecardHeaderId() {
		return timecardHeaderId;
	}

	public void setTimecardHeaderId(Long timecardHeaderId) {
		this.timecardHeaderId = timecardHeaderId;
	}

	public Integer getEorId() {
		return eorId;
	}

	public void setEorId(Integer eorId) {
		this.eorId = eorId;
	}

	public Integer getClientId() {
		return clientId;
	}

	public void setClientId(Integer clientId) {
		this.clientId = clientId;
	}

	public String getClientType() {
		return clientType;
	}

	public void setClientType(String clientType) {
		this.clientType = clientType;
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

	public String getBatchType() {
		return batchType;
	}

	public void setBatchType(String batchType) {
		this.batchType = batchType;
	}

	public Integer getProjectEmployeeId() {
		return projectEmployeeId;
	}

	public void setProjectEmployeeId(Integer projectEmployeeId) {
		this.projectEmployeeId = projectEmployeeId;
	}

	public String getCheckMemo() {
		return checkMemo;
	}

	public void setCheckMemo(String checkMemo) {
		this.checkMemo = checkMemo;
	}

	public Integer getEmployeeTypeId() {
		return employeeTypeId;
	}

	public void setEmployeeTypeId(Integer employeeTypeId) {
		this.employeeTypeId = employeeTypeId;
	}

	public Integer getFlagged() {
		return flagged;
	}

	public void setFlagged(Integer flagged) {
		this.flagged = flagged;
	}

	public String getProjectName() {
		return projectName;
	}

	public void setProjectName(String projectName) {
		this.projectName = projectName;
	}

	public Integer getClientEmployeeId() {
		return clientEmployeeId;
	}

	public void setClientEmployeeId(Integer clientEmployeeId) {
		this.clientEmployeeId = clientEmployeeId;
	}

	public String getContractName() {
		return contractName;
	}

	public void setContractName(String contractName) {
		this.contractName = contractName;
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

	public String getWcompTypeCode() {
		return wcompTypeCode;
	}

	public void setWcompTypeCode(String wcompTypeCode) {
		this.wcompTypeCode = wcompTypeCode;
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

	public String getSsn() {
		return ssn;
	}

	public void setSsn(String ssn) {
		this.ssn = ssn;
	}

	public Integer getEorEmployeeId() {
		return eorEmployeeId;
	}

	public void setEorEmployeeId(Integer eorEmployeeId) {
		this.eorEmployeeId = eorEmployeeId;
	}

	public String getFullAddress() {
		return fullAddress;
	}

	public void setFullAddress(String fullAddress) {
		this.fullAddress = fullAddress;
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

	public BigDecimal getPayRate() {
		return payRate;
	}

	public void setPayRate(BigDecimal payRate) {
		this.payRate = payRate;
	}

	public String getRateUnits() {
		return rateUnits;
	}

	public void setRateUnits(String rateUnits) {
		this.rateUnits = rateUnits;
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

	public Integer getLocationId() {
		return locationId;
	}

	public void setLocationId(Integer locationId) {
		this.locationId = locationId;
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

	public Integer getContractUnionScheduleOccupationId() {
		return contractUnionScheduleOccupationId;
	}

	public void setContractUnionScheduleOccupationId(
			Integer contractUnionScheduleOccupationId) {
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

	public String getTimecardType() {
		return timecardType;
	}

	public void setTimecardType(String timecardType) {
		this.timecardType = timecardType;
	}

	public String getPrevTimecardType() {
		return prevTimecardType;
	}

	public void setPrevTimecardType(String prevTimecardType) {
		this.prevTimecardType = prevTimecardType;
	}

	public String getWorkStartWeek() {
		return workStartWeek;
	}

	public void setWorkStartWeek(String workStartWeek) {
		this.workStartWeek = workStartWeek;
	}

	public String getDueDate() {
		return dueDate;
	}

	public void setDueDate(String dueDate) {
		this.dueDate = dueDate;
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

	public String getBatchStatus() {
		return batchStatus;
	}

	public void setBatchStatus(String batchStatus) {
		this.batchStatus = batchStatus;
	}

	public Integer getIsCwftExempt() {
		return isCwftExempt;
	}

	public void setIsCwftExempt(Integer isCwftExempt) {
		this.isCwftExempt = isCwftExempt;
	}

	public Integer getIsCfwtExemptForBatch() {
		return isCfwtExemptForBatch;
	}

	public void setIsCfwtExemptForBatch(Integer isCfwtExemptForBatch) {
		this.isCfwtExemptForBatch = isCfwtExemptForBatch;
	}

	public Integer getIsSickTimeAccrual() {
		return isSickTimeAccrual;
	}

	public void setIsSickTimeAccrual(Integer isSickTimeAccrual) {
		this.isSickTimeAccrual = isSickTimeAccrual;
	}

	public Integer getIsSickTimeAccrualForProject() {
		return isSickTimeAccrualForProject;
	}

	public void setIsSickTimeAccrualForProject(Integer isSickTimeAccrualForProject) {
		this.isSickTimeAccrualForProject = isSickTimeAccrualForProject;
	}

	public Integer getIsVacationAccrual() {
		return isVacationAccrual;
	}

	public void setIsVacationAccrual(Integer isVacationAccrual) {
		this.isVacationAccrual = isVacationAccrual;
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

	public String getExpenseLocation() {
		return expenseLocation;
	}

	public void setExpenseLocation(String expenseLocation) {
		this.expenseLocation = expenseLocation;
	}

	public Integer getProjectLocationId() {
		return projectLocationId;
	}

	public void setProjectLocationId(Integer projectLocationId) {
		this.projectLocationId = projectLocationId;
	}

	public String getContractType() {
		return contractType;
	}

	public void setContractType(String contractType) {
		this.contractType = contractType;
	}

	public String getMessage() {
		return message;
	}

	public void setMessage(String message) {
		this.message = message;
	}

	public String getHomeDivision() {
		return homeDivision;
	}

	public void setHomeDivision(String homeDivision) {
		this.homeDivision = homeDivision;
	}

	public Integer getIsCorp() {
		return isCorp;
	}

	public void setIsCorp(Integer isCorp) {
		this.isCorp = isCorp;
	}

	public Long getTimecardHeaderAdjustmentId() {
		return timecardHeaderAdjustmentId;
	}

	public void setTimecardHeaderAdjustmentId(Long timecardHeaderAdjustmentId) {
		this.timecardHeaderAdjustmentId = timecardHeaderAdjustmentId;
	}

	public Integer getIsNegativeAdjustment() {
		return isNegativeAdjustment;
	}

	public void setIsNegativeAdjustment(Integer isNegativeAdjustment) {
		this.isNegativeAdjustment = isNegativeAdjustment;
	}

	public Integer getIsAdjustBilling() {
		return isAdjustBilling;
	}

	public void setIsAdjustBilling(Integer isAdjustBilling) {
		this.isAdjustBilling = isAdjustBilling;
	}

	public Integer getIsAdjustEOR() {
		return isAdjustEOR;
	}

	public void setIsAdjustEOR(Integer isAdjustEOR) {
		this.isAdjustEOR = isAdjustEOR;
	}

	public Integer getIsVoidCheck() {
		return isVoidCheck;
	}

	public void setIsVoidCheck(Integer isVoidCheck) {
		this.isVoidCheck = isVoidCheck;
	}

	public Integer getIsAdjustOrigGeocode() {
		return isAdjustOrigGeocode;
	}

	public void setIsAdjustOrigGeocode(Integer isAdjustOrigGeocode) {
		this.isAdjustOrigGeocode = isAdjustOrigGeocode;
	}

	public Integer getIsAdjustPendingEORTax() {
		return isAdjustPendingEORTax;
	}

	public void setIsAdjustPendingEORTax(Integer isAdjustPendingEORTax) {
		this.isAdjustPendingEORTax = isAdjustPendingEORTax;
	}

	public String getResidentGeocode() {
		return residentGeocode;
	}

	public void setResidentGeocode(String residentGeocode) {
		this.residentGeocode = residentGeocode;
	}

	public Integer getWorkPeriodDay() {
		return workPeriodDay;
	}

	public void setWorkPeriodDay(Integer workPeriodDay) {
		this.workPeriodDay = workPeriodDay;
	}

	public Integer getWorkPeriodWeek() {
		return workPeriodWeek;
	}

	public void setWorkPeriodWeek(Integer workPeriodWeek) {
		this.workPeriodWeek = workPeriodWeek;
	}

	public Integer getWorkPeriodByWeek() {
		return workPeriodByWeek;
	}

	public void setWorkPeriodByWeek(Integer workPeriodByWeek) {
		this.workPeriodByWeek = workPeriodByWeek;
	}

	public Integer getWorkPeriodSemiMonth() {
		return workPeriodSemiMonth;
	}

	public void setWorkPeriodSemiMonth(Integer workPeriodSemiMonth) {
		this.workPeriodSemiMonth = workPeriodSemiMonth;
	}

	public Integer getWorkPeriodMonth() {
		return workPeriodMonth;
	}

	public void setWorkPeriodMonth(Integer workPeriodMonth) {
		this.workPeriodMonth = workPeriodMonth;
	}

	public Integer getWorkPeriodQuarter() {
		return workPeriodQuarter;
	}

	public void setWorkPeriodQuarter(Integer workPeriodQuarter) {
		this.workPeriodQuarter = workPeriodQuarter;
	}

	public Integer getWorkPeriodSemiAnnual() {
		return workPeriodSemiAnnual;
	}

	public void setWorkPeriodSemiAnnual(Integer workPeriodSemiAnnual) {
		this.workPeriodSemiAnnual = workPeriodSemiAnnual;
	}

	public Integer getWorkPeriodAnnual() {
		return workPeriodAnnual;
	}

	public void setWorkPeriodAnnual(Integer workPeriodAnnual) {
		this.workPeriodAnnual = workPeriodAnnual;
	}

	public String getUpdateDatetime() {
		return updateDatetime;
	}

	public void setUpdateDatetime(String updateDatetime) {
		this.updateDatetime = updateDatetime;
	}

	public Integer getWorkZoneId() {
		return workZoneId;
	}

	public void setWorkZoneId(Integer workZoneId) {
		this.workZoneId = workZoneId;
	}

	public String getWorkStatus() {
		return workStatus;
	}

	public void setWorkStatus(String workStatus) {
		this.workStatus = workStatus;
	}

	public Integer getDeleted() {
		return deleted;
	}

	public void setDeleted(Integer deleted) {
		this.deleted = deleted;
	}

	public Integer getPriorPeriodWorkDays() {
		return priorPeriodWorkDays;
	}

	public void setPriorPeriodWorkDays(Integer priorPeriodWorkDays) {
		this.priorPeriodWorkDays = priorPeriodWorkDays;
	}

	public Integer getIsNoPension() {
		return isNoPension;
	}

	public void setIsNoPension(Integer isNoPension) {
		this.isNoPension = isNoPension;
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

	public Integer getCreatedBy() {
		return createdBy;
	}

	public void setCreatedBy(Integer createdBy) {
		this.createdBy = createdBy;
	}

	public String getRateUnit() {
		return rateUnit;
	}

	public void setRateUnit(String rateUnit) {
		this.rateUnit = rateUnit;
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

	public Integer getIsSickTimeAccrualForBatch() {
		return isSickTimeAccrualForBatch;
	}

	public void setIsSickTimeAccrualForBatch(Integer isSickTimeAccrualForBatch) {
		this.isSickTimeAccrualForBatch = isSickTimeAccrualForBatch;
	}

	public Integer getPrevTypeCardTypeId() {
		return prevTypeCardTypeId;
	}

	public void setPrevTypeCardTypeId(Integer prevTypeCardTypeId) {
		this.prevTypeCardTypeId = prevTypeCardTypeId;
	}

	public Integer getOccupationId() {
		return occupationId;
	}

	public void setOccupationId(Integer occupationId) {
		this.occupationId = occupationId;
	}

	public String getUserId() {
		return userId;
	}

	public void setUserId(String userId) {
		this.userId = userId;
	}

	public String getProductionJobNumberDescription() {
		return productionJobNumberDescription;
	}

	public void setProductionJobNumberDescription(String productionJobNumberDescription) {
		this.productionJobNumberDescription = productionJobNumberDescription;
	}

	public Integer getIsFringeable() {
		return isFringeable;
	}

	public void setIsFringeable(Integer isFringeable) {
		this.isFringeable = isFringeable;
	}

	public List<HourTimecardGrossDto> getHourTimecardGrossList() {
		return hourTimecardGrossList;
	}

	public void setHourTimecardGrossList(List<HourTimecardGrossDto> hourTimecardGrossList) {
		this.hourTimecardGrossList = hourTimecardGrossList;
	}

	public String getFringeStatus() {
		return fringeStatus;
	}

	public void setFringeStatus(String fringeStatus) {
		this.fringeStatus = fringeStatus;
	}

	public Long getInvoiceGroupId() {
		return invoiceGroupId;
	}

	public void setInvoiceGroupId(Long invoiceGroupId) {
		this.invoiceGroupId = invoiceGroupId;
	}

	public int getIsEnableFringes() {
		return isEnableFringes;
	}

	public void setIsEnableFringes(int isEnableFringes) {
		this.isEnableFringes = isEnableFringes;
	}

	public Long getTimecardHeaderOverridenFromId() {
		return timecardHeaderOverridenFromId;
	}

	public void setTimecardHeaderOverridenFromId(Long timecardHeaderOverridenFromId) {
		this.timecardHeaderOverridenFromId = timecardHeaderOverridenFromId;
	}

	public Integer getIsOverride() {
		return isOverride;
	}

	public void setIsOverride(Integer isOverride) {
		this.isOverride = isOverride;
	}

	public Integer getIsHomeState() {
		return isHomeState;
	}

	public void setIsHomeState(Integer isHomeState) {
		this.isHomeState = isHomeState;
	}

	public Integer getIsPensionAdjustment() {
		return isPensionAdjustment;
	}

	public void setIsPensionAdjustment(Integer isPensionAdjustment) {
		this.isPensionAdjustment = isPensionAdjustment;
	}

	public Integer getHomeStateLocationId() {
		return homeStateLocationId;
	}

	public void setHomeStateLocationId(Integer homeStateLocationId) {
		this.homeStateLocationId = homeStateLocationId;
	}

	public Integer getHomeStateProjectLocationId() {
		return homeStateProjectLocationId;
	}

	public void setHomeStateProjectLocationId(Integer homeStateProjectLocationId) {
		this.homeStateProjectLocationId = homeStateProjectLocationId;
	}

	public String getHomeStateWorkLocation() {
		return homeStateWorkLocation;
	}

	public void setHomeStateWorkLocation(String homeStateWorkLocation) {
		this.homeStateWorkLocation = homeStateWorkLocation;
	}

	public String getLocationCode() {
		return locationCode;
	}

	public void setLocationCode(String locationCode) {
		this.locationCode = locationCode;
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

	public String getCoiExpireWarningMsg() {
		return coiExpireWarningMsg;
	}

	public void setCoiExpireWarningMsg(String coiExpireWarningMsg) {
		this.coiExpireWarningMsg = coiExpireWarningMsg;
	}

	public List<MessageDto> getMessageList() {
		return messageList;
	}

	public void setMessageList(List<MessageDto> messageList) {
		this.messageList = messageList;
	}

	public String getSource() {
		return source;
	}

	public void setSource(String source) {
		this.source = source;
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

	public Integer getIsPaidGrossFlow() {
		return isPaidGrossFlow;
	}

	public void setIsPaidGrossFlow(Integer isPaidGrossFlow) {
		this.isPaidGrossFlow = isPaidGrossFlow;
	}

	public BigDecimal getExcludedPaidGross() {
		return excludedPaidGross;
	}

	public void setExcludedPaidGross(BigDecimal excludedPaidGross) {
		this.excludedPaidGross = excludedPaidGross;
	}

	public Integer getIsManageExcludedPaidGross() {
		return IsManageExcludedPaidGross;
	}

	public void setIsManageExcludedPaidGross(Integer isManageExcludedPaidGross) {
		IsManageExcludedPaidGross = isManageExcludedPaidGross;
	}
	public BigDecimal getWorkedHoursTotal() {
		return workedHoursTotal;
	}
	public void setWorkedHoursTotal(BigDecimal workedHoursTotal) {
		this.workedHoursTotal = workedHoursTotal;
	}

	public Integer getIsBatchDefault() {
		return isBatchDefault;
	}

	public void setIsBatchDefault(Integer isBatchDefault) {
		this.isBatchDefault = isBatchDefault;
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

	public Integer getClientEmployeeAlternateID() {
		return clientEmployeeAlternateID;
	}

	public void setClientEmployeeAlternateID(Integer clientEmployeeAlternateID) {
		this.clientEmployeeAlternateID = clientEmployeeAlternateID;
	}
	public String getNotes() {
		return notes;
	}

	public void setNotes(String notes) {
		this.notes = notes;
	}

	public List<ImportTimecardMessageDto> getHeaderErrors() {
		return headerErrors;
	}

	public void setHeaderErrors(List<ImportTimecardMessageDto> headerErrors) {
		this.headerErrors = headerErrors;
	}

	public List<ImportTimecardMessageDto> getHeaderWarnings() {
		return headerWarnings;
	}

	public void setHeaderWarnings(List<ImportTimecardMessageDto> headerWarnings) {
		this.headerWarnings = headerWarnings;
	}

	public String getTimeCardTrackingId() {
		return timeCardTrackingId;
	}

	public void setTimeCardTrackingId(String timeCardTrackingId) {
		this.timeCardTrackingId = timeCardTrackingId;
	}

	public String getPackageTrackingId() {
		return packageTrackingId;
	}

	public void setPackageTrackingId(String packageTrackingId) {
		this.packageTrackingId = packageTrackingId;
	}

	public String getImportFileReference() {
		return importFileReference;
	}
	public void setImportFileReference(String importFileReference) {
		this.importFileReference = importFileReference;
	}

	public List<NoteDto> getNotesData() {
		return notesData;
	}

	public void setNotesData(List<NoteDto> notesData) {
		this.notesData = notesData;
	}

	public List<ImportTimecardMessageDto> getImportTimecardMessageList() {
		return importTimecardMessageList;
	}

	public void setImportTimecardMessageList(List<ImportTimecardMessageDto> importTimecardMessageList) {
		this.importTimecardMessageList = importTimecardMessageList;
	}

	public Integer getTrackingKeySetId() {
		return trackingKeySetId;
	}

	public void setTrackingKeySetId(Integer trackingKeySetId) {
		this.trackingKeySetId = trackingKeySetId;
	}

	public Integer getIsPEDraft() {
		return isPEDraft;
	}

	public void setIsPEDraft(Integer isPEDraft) {
		this.isPEDraft = isPEDraft;
	}

	public Integer getIsCEDraft() {
		return isCEDraft;
	}

	public void setIsCEDraft(Integer isCEDraft) {
		this.isCEDraft = isCEDraft;
	}

	public List<String> getNoteList() {
		return noteList;
	}

	public void setNoteList(List<String> noteList) {
		this.noteList = noteList;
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

	public Integer getIsContractError() {
		return isContractError;
	}

	public void setIsContractError(Integer isContractError) {
		this.isContractError = isContractError;
	}

	public Integer getHasPayPeriod() {
		return hasPayPeriod;
	}

	public void setHasPayPeriod(Integer hasPayPeriod) {
		this.hasPayPeriod = hasPayPeriod;
	}

	public String getPayPeriodSOW() {
		return payPeriodSOW;
	}

	public void setPayPeriodSOW(String payPeriodSOW) {
		this.payPeriodSOW = payPeriodSOW;
	}

	public String getLast4Ssn() {
		return last4Ssn;
	}

	public void setLast4Ssn(String last4Ssn) {
		this.last4Ssn = last4Ssn;
	}

	public List<ImportTimecardDeductionDto> getImportTimecardDeduction() {
		return importTimecardDeduction;
	}

	public void setImportTimecardDeduction(List<ImportTimecardDeductionDto> importTimecardDeduction) {
		this.importTimecardDeduction = importTimecardDeduction;
	}

	public String getTaxId() {
		return taxId;
	}

	public void setTaxId(String taxId) {
		this.taxId = taxId;
	}
	public Integer getIsAutoDeductionDefault() {
		return isAutoDeductionDefault;
	}
	public void setIsAutoDeductionDefault(Integer isAutoDeductionDefault) {
		this.isAutoDeductionDefault = isAutoDeductionDefault;
	}
	public String getDeductionType() {
		return deductionType;
	}
	public void setDeductionType(String deductionType) {
		this.deductionType = deductionType;
	}

    public String getCountry() {
        return country;
    }
    public void setCountry(String country) {
        this.country = country;
    }

	public String getMiddleName() {
		return middleName;
	}

	public void setMiddleName(String middleName) {
		this.middleName = middleName;
	}
}
