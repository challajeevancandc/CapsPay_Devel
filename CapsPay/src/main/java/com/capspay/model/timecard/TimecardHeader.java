package com.capspay.model.timecard;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.Date;

import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.Table;

@Entity
@Table(name = "Tc_Timecard_Header")
public class TimecardHeader implements Serializable {

	private static final long serialVersionUID = 6479265305451568154L;

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "Timecard_Header_Id")
	private Long timecardHeaderId;

    @Column(name = "Location_Id")
	private Integer locationId;

    @Column(name = "Project_Location_Id")
	private Integer projectLocationId;

    @Column(name = "Client_Prod_Job_Num_Id")
	private Integer clientProductionJobNumberId;

    @Column(name = "Batch_Id")
	private Long batchId;

    @Column(name = "Project_Employee_Id")
	private Integer projectEmployeeId;

    @Column(name = "Timecard_Header_Adjusted_From_Id")
	private Long timecardHeaderAdjustedFromId;

    @Column(name = "Timecard_Type_Id")
	private Integer timecardTypeId;

    @Column(name = "Union_Local_Id")
	private Integer unionLocalId;

    @Column(name = "Contract_Id")
	private Integer contractId;

    @Column(name = "Pay_Sheet_Id")
	private Integer paySheetId;

    @Column(name = "Is_Calc_Error")
	private Integer calcError;

    @Column(name = "Start_Of_Week")
	private String startOfWeek;
    
    @Column(name = "Created_By", updatable = false)
	private Integer createdBy;

    @Column(name = "Is_No_Pension")
	private Integer isNoPension;

    @Column(name = "Occupation_Id")
	private Integer occupationId;
    
    @Column(name = "Pay_Rate")
	private BigDecimal payRate;
    
    @Column(name = "Rate_Units")
	private String rateUnit;
    
    @Column(name = "Hourly_Pay_Rate")
	private BigDecimal hourlyPayRate;

    @Column(name = "Is_Pay_Premium_Ot")
	private Integer isPayPremiumOT;

    @Column(name = "Ot_Premium_Based_On")
	private BigDecimal otPremiumBasedOn;

    @Column(name = "Hourly_Ot_Rate")
	private BigDecimal hourlyOTRate;

    @Column(name = "Prior_Period_Work_Days")
	private Integer priorPeriodWorkDays;

    @Column(name = "Is_Override_Consec_Days")
	private Integer isOverrideConsecDays;

    @Column(name = "Guarantee_Hours")
	private BigDecimal guaranteeHours;

    @Column(name = "Guarantee_Days")
	private Integer guaranteeDays;

    @Column(name = "Min_Call_Hrs")
	private BigDecimal minCallHours;

    @Column(name = "Is_Payout_Holiday")
	private Integer isPayoutHoliday;

    @Column(name = "Is_Payout_Vacation")
	private Integer isPayoutVacation;

    @Column(name = "Is_Payout_Ot_Only")
	private Integer isPayoutOtOnly;

    @Column(name = "Is_Payout_St_Only")
	private Integer isPayoutStOnly;

    @Column(name = "Total_Gross")
	private BigDecimal totalGross;

    @Column(name = "Total_Expenses")
	private BigDecimal totalExpenses;

    @Column(name = "Total_Otherpay")
	private BigDecimal totalOtherPay;

    @Column(name = "Estimated_Gross")
	private BigDecimal estimatedGross;

    @Column(name = "Pay_Freq")
	private String payFrequency;

    @Column(name = "Voucher_Number")
	private String voucherNumber;

    @Column(name = "Is_New_Commercial")
	private Integer isNewCommercial;

    @Column(name = "Hire_Location_Id")
	private Integer hireLocationId;

    @Column(name = "Is_Allow_Partial_Work_Week")
	private Integer isAllowPartialWorkWeek;

    @Column(name = "Is_Deductions_Calced")
	private Integer isDeductionCalculated;

    @Column(name = "Is_Fringes_Calced")
	private Integer isFringesCalculated;

    @Column(name = "Is_Deleted")
	private Integer deleted;

    @Column(name = "Update_Count")
	private Integer updateCount;

    @Column(name = "Updated_On")
	private Date updateDatetime;
    
    @Column(name = "Created_On" , updatable = false)
	private Date createDatetime;

    @Column(name = "Updated_By")
	private Integer updateUser;

    @Column(name = "Resident_Geocode")
	private String residentGeoCode;

    @Column(name = "Work_Period_D")
	private Integer workPeriodD;

    @Column(name = "Work_Period_W")
	private Integer workPeriodW;

    @Column(name = "Work_Period_Bw")
	private Integer workPeriodBW;

    @Column(name = "Work_Period_Sm")
	private Integer workPeriodSM;

    @Column(name = "Work_Period_M")
	private Integer workPeriodM;

    @Column(name = "Work_Period_Q")
	private Integer workPeriodQ;

    @Column(name = "Work_Period_Sa")
	private Integer workPeriodSA;

    @Column(name = "Work_Period_A")
	private Integer workPeriodA;

    @Column(name = "Check_Memo")
	private String checkMemo;

    @Column(name = "Is_Flagged")
	private Integer isFlagged;

    @Column(name = "Is_Cfwt_Exempt")
	private Integer isCfwtExempt;

    @Column(name = "Is_Sick_Time_Accrual")
	private Integer isSickTimeAccrual;
    
    @Column(name = "Prev_Timecard_Type_Id")
    private Integer prevTypeCardTypeId;
    
    @Column(name = "Eor_Employee_Id")
	private Integer eorEmployeeId;
    
    @Column(name = "Timecard_Header_Overriden_From_Id")
    private Long timecardHeaderOverridenFromId;
    
    @Column(name = "Is_Auto")
    private Integer isAuto = 0;

    @Column(name = "Total_Weekly_Mps")
    private Integer totalWeeklyMps;
    
    @Column(name = "Rounded_Gross")
    private BigDecimal roundedGross;

	@Column(name = "Paid_Gross")
	private BigDecimal paidGross;

	@Column(name = "Status")
	private Integer status;
	@Column(name = "Source")
	private String source;

	@Column(name = "Is_Batch_Default")
	private Integer isBatchDefault;

	@Column(name = "Payroll_Source")
	private String payrollSource;

	@Column(name = "External_Reference_Id")
	private String externalReferenceId;

	@Column(name = "ssn")
	private String ssn;

	@Column(name = "First_Name")
	private String firstName;

	@Column(name = "Last_Name")
	private String lastName;

	@Column(name = "Is_Standard_Time")
	private Integer isStandardTime;

	@Column(name = "is_MpColumn_shown")
	private Integer isMpColumnShown;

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

	public Long getBatchId() {
		return batchId;
	}

	public void setBatchId(Long batchId) {
		this.batchId = batchId;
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

	public Integer getEorEmployeeId() {
		return eorEmployeeId;
	}

	public void setEorEmployeeId(Integer eorEmployeeId) {
		this.eorEmployeeId = eorEmployeeId;
	}

	public Long getTimecardHeaderOverridenFromId() {
		return timecardHeaderOverridenFromId;
	}

	public void setTimecardHeaderOverridenFromId(Long timecardHeaderOverridenFromId) {
		this.timecardHeaderOverridenFromId = timecardHeaderOverridenFromId;
	}

	public Date getCreateDatetime() {
		return createDatetime;
	}

	public void setCreateDatetime(Date createDatetime) {
		this.createDatetime = createDatetime;
	}

	public Integer getIsAuto() {
		return isAuto;
	}

	public void setIsAuto(Integer isAuto) {
		this.isAuto = isAuto;
	}

	public Integer getTotalWeeklyMps() {
		return totalWeeklyMps;
	}

	public void setTotalWeeklyMps(Integer totalWeeklyMps) {
		this.totalWeeklyMps = totalWeeklyMps;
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

	public Integer getIsBatchDefault() {
		return isBatchDefault;
	}

	public void setIsBatchDefault(Integer isBatchDefault) {
		this.isBatchDefault = isBatchDefault;
	}
	public BigDecimal getPaidGross() {
		return paidGross;
	}

	public void setPaidGross(BigDecimal paidGross) {
		this.paidGross = paidGross;
	}
	public Integer getStatus() {
		return status;
	}

	public void setStatus(Integer status) {
		this.status = status;
	}

	public String getPayrollSource() {
		return payrollSource;
	}

	public void setPayrollSource(String payrollSource) {
		this.payrollSource = payrollSource;
	}

	public String getExternalReferenceId() {
		return externalReferenceId;
	}

	public void setExternalReferenceId(String externalReferenceId) {
		this.externalReferenceId = externalReferenceId;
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

	public Integer getIsStandardTime() {
		return isStandardTime;
	}

	public void setIsStandardTime(Integer isStandardTime) {
		this.isStandardTime = isStandardTime;
	}

	public Integer getIsMpColumnShown() {
		return isMpColumnShown;
	}

	public void setIsMpColumnShown(Integer isMpColumnShown) {
		this.isMpColumnShown = isMpColumnShown;
	}
}
