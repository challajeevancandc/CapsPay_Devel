package com.capspay.model.timecard;


import java.io.Serializable;
import java.math.BigDecimal;
import java.util.Date;

import javax.persistence.*;




@Entity
@Table(name = "Tc_Timecard_Gross")
public class TimecardGross implements Serializable {

	private static final long serialVersionUID = -6652882208112877879L;

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Timecard_Gross_Id")
	private Long timecardGrossId;

	@Column(name = "Timecard_Day_Id")
	private Long timecardDayId;

	@Column(name = "Timecard_Header_Id")
	private Long timecardHeaderId;

	@Column(name = "Pay_Type_Code")
	private String payTypeCode;

	@Column(name = "Pay_Type")
	private String payType;

	@Column(name = "G_Mp1Units")
	private Integer mp1Units;

	@Column(name = "G_Mp2Units")
	private Integer mp2Units;

	@Column(name = "G_Is_Force")
	private Integer isForce;

	@Column(name = "G_Calc_Pay_Rate")
	private BigDecimal calcPayRate;

	@Column(name = "G_Mult")
	private BigDecimal multiplier;

	@Column(name = "G_Hours", precision = 9, scale = 2)
	private BigDecimal hours;

	@Column(name = "G_Gross", precision = 18, scale = 2)
	private BigDecimal gross;

	@Column(name = "Is_Actual_Work")
	private Integer isActualWork;

	@Column(name = "Is_Pensionable")
	private Integer isFringeable;

	@Column(name = "Is_Compable")
	private Integer isCompable;

	@Column(name = "Is_Billable")
	private Integer isBillable;

	@Column(name = "Is_Holidayable")
	private Integer isHoliday;

	@Column(name = "is_vacationable")
	private Integer isVacation;

	@Column(name = "Is_Taxable")
	private Integer isTaxable;

	@Column(name = "G_Pension_Hours", precision = 9, scale = 2)
	private BigDecimal pensionHours;

	@Column(name = "Is_From_Calc")
	private Integer isFromCalculation;

	@Column(name = "Schedule_Occupation_Id")
	private Integer contractUnionScheduleOccupationId;

	@Column(name = "Tc_Fringe_Payout_Id")
	private Integer tcFringePayoutId;

	// HNW = Holiday Not worked
	@Column(name = "Tc_Timecard_Day_Hnw_Payout_Id")
	private Integer timecardDayHnwPayoutId;

	@Column(name = "Is_Deleted")
	private Integer deleted;

	@Column(name = "Update_Count")
	private Integer updateCount;

	@Column(name = "Updated_On")
	private Date updateDatetime;

	@Column(name = "Updated_By")
	private Integer updateUser;

	@Column(name = "Tk1_Val")
	private String tk1Value;

	@Column(name = "Tk2_Val")
	private String tk2Value;

	@Column(name = "Tk3_Val")
	private String tk3Value;

	@Column(name = "Tk4_Val")
	private String tk4Value;

	@Column(name = "Tk5_Val")
	private String tk5Value;

	@Column(name = "Tk6_Val")
	private String tk6Value;

	@Column(name = "Tk7_Val")
	private String tk7Value;

	@Column(name = "Tk8_Val")
	private String tk8Value;

	@Column(name = "Tk9_Val")
	private String tk9Value;

	@Column(name = "Tk10_Val")
	private String tk10Value;
	
	@Column(name = "Hourly_Scale_Rate")
	private BigDecimal hourlyScaleRate;
	
	@Column(name = "Benefit_Hourly_Scale_Rate")
	private BigDecimal benefitHourlyScaleRate;

	@Column(name = "Pay_Type_Id")
	private Integer payTypeId;

	@Column(name = "Scale")
	private BigDecimal scale;
	
	@Column(name = "Job_Gl")
	private String jobGl;
	
	@Column(name = "Proj_Gl")
	private String projectGl;
	
	@Column(name = "Work_Div")
	private String workDivision;
	
	@Column(name = "Work_Dept")
	private String workDepartment;
	
	@Column(name = "Is_Hide_Rate")
	private Integer isHideRate;
	
	@Column(name = "Is_Override_Sick_Time_Hours")
	private Integer isOverrideSickTimeHours;
	
	@Column(name = "Sick_Time_Hours")
	private BigDecimal sickTimeHours;
	
	@Column(name = "Is_Override_Pay_Amount")
	private Integer isOverridePayAmount;
	
	@Column(name = "Work_State")
	private String workState;
	
	@Column(name = "Actual_Work_Hours", precision = 9, scale = 2)
	private BigDecimal actualWorkHours;
	
	@Column(name = "Sort_Order")
	private Integer sortOrder;
	
	@Column(name = "Is_Multiple")
	private Integer isMultiple;
	
	@Column(name = "is_usage")
	private Integer isUsage;
	
	@Column(name = "exp_mask")
	private String expMask;
	
	@Column(name = "exp_mask_corp")
	private String expMaskCorp;
	
	@Column(name = "is_commissionable")
	private Integer isCommissionable;
	
	@Column(name = "is_expense")
	private Integer isExpense;
	
	@Column(name = "is_feesable")
	private Integer isFeesable;
	
	@Column(name = "is_misc")
	private Integer isMisc;
	
	@Column(name = "is_other_pay")
	private Integer isOtherPay;
	
	@Column(name = "is_supplemental_pay")
	private Integer isSupplementalPay;
	
	@Column(name = "rev_mask")
	private String revMask;
	
	@Column(name = "rev_mask_corp")
	private String revMaskCorp;
	
	// Additional Fields
	@Column(name = "Client_Prod_Job_Num_Id")
	private Integer clientProductionJobNumberId;
	
	@Column(name = "Voucher_Number")
	private String voucherNumber;
	
	@Column(name = "Work_Zone")
	private String workZone;
	
	@Column(name = "Work_Status")
	private String workStatus;
	
	@Column(name = "Work_Day_Num")
	private Integer dayNumber;
	
	@Column(name = "Is_On_Prod")
	private Integer isProduction;
	
	@Column(name = "Work_Start_Date")
	private String workStartDate;
	
	@Column(name = "Work_End_Date")
	private String workEndDate;
	
	@Column(name = "Pay_Rate")
	private BigDecimal payRate;
	
	@Column(name = "Hourly_Pay_Rate")
	private BigDecimal hourlyPayRate;
	
	@Column(name = "Hourly_Ot_Rate")
	private BigDecimal hourlyOtRate;
	
	@Column(name = "Geocode")
	private String geoCode;
	
	@Column(name = "Project_Employee_Id")
	private Integer projectEmployeeId;
	
	@Column(name = "Contract_Id")
	private Integer contractId;
	
	@Column(name = "Union_Id")
	private String unionId;
	
	@Column(name = "Union_Local_Id")
	private Integer unionLocalId;
	
	@Column(name = "Project_Location_Id")
	private Integer projectLocationId;
	
	@Column(name = "Expense_Location")
	private String expenseLocation;
	
	@Column(name = "Occupation_Id")
	private Integer occupationId;
	
	@Column(name = "Location_Id")
	private Integer locationId;

	@Column(name = "Is_Split")
	private Integer isSplit = 0;

	@Column(name = "Is_Pay_Type_Sick_Time_Accrual")
	private Integer isPayTypeSickTimeAccrual = 0;

	@Column(name = "is_worked_hours")
	private Integer isWorkedHours = 0;
	
	@Column(name = "G_Pension_Gross")
	private BigDecimal pensionGross;
	
	@Column(name = "G_Pension_Units")
	private BigDecimal pensionUnits;
	
	@Column(name = "Is_Cfwt_Exempt")
    private Integer isCfwtExempt;

	@Column(name = "Created_On")
	private Date createdOn;

	@Column(name = "Is_Sick_Pay")
	private Integer isSickPay = 0;

	@Column(name = "Is_Meal_Penalty")
	private Integer isMealPenalty = 0;

	@Column(name = "Is_Nondiscretionary")
	private Integer isNondiscretionary = 0;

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
		this.hourlyScaleRate = hourlyScaleRate == null ? BigDecimal.ZERO : hourlyScaleRate;
	}

	public BigDecimal getBenefitHourlyScaleRate() {
		return benefitHourlyScaleRate;
	}

	public void setBenefitHourlyScaleRate(BigDecimal benefitHourlyScaleRate) {
		this.benefitHourlyScaleRate = benefitHourlyScaleRate == null ? BigDecimal.ZERO : benefitHourlyScaleRate;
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
		this.isHideRate = isHideRate == null ? 0 : isHideRate;
	}

	public Integer getIsOverrideSickTimeHours() {
		return isOverrideSickTimeHours;
	}

	public void setIsOverrideSickTimeHours(Integer isOverrideSickTimeHours) {
		this.isOverrideSickTimeHours = isOverrideSickTimeHours == null ? 0 : isOverrideSickTimeHours;
	}

	public BigDecimal getSickTimeHours() {
		return sickTimeHours;
	}

	public void setSickTimeHours(BigDecimal sickTimeHours) {
		this.sickTimeHours = sickTimeHours == null ? BigDecimal.ZERO : sickTimeHours;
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
		this.sortOrder = sortOrder == null ? 0 : sortOrder;
	}

	public Integer getIsMultiple() {
		return isMultiple;
	}

	public void setIsMultiple(Integer isMultiple) {
		this.isMultiple = isMultiple == null ? 0 : isMultiple;
	}

	public Integer getIsUsage() {
		return isUsage;
	}

	public void setIsUsage(Integer isUsage) {
		this.isUsage = isUsage == null ? 0 : isUsage;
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

	public BigDecimal getHourlyOtRate() {
		return hourlyOtRate;
	}

	public void setHourlyOtRate(BigDecimal hourlyOtRate) {
		this.hourlyOtRate = hourlyOtRate;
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

	public Integer getLocationId() {
		return locationId;
	}

	public void setLocationId(Integer locationId) {
		this.locationId = locationId;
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

	public Integer getIsSplit() {
		return isSplit;
	}

	public void setIsSplit(Integer isSplit) {
		this.isSplit = isSplit;
	}

	public Integer getIsPayTypeSickTimeAccrual() {
		return isPayTypeSickTimeAccrual;
	}

	public void setIsPayTypeSickTimeAccrual(Integer isPayTypeSickTimeAccrual) {
		this.isPayTypeSickTimeAccrual = isPayTypeSickTimeAccrual;
	}

	public Integer getIsWorkedHours() {
		return isWorkedHours;
	}

	public void setIsWorkedHours(Integer isWorkedHours) {
		this.isWorkedHours = isWorkedHours;
	}

	public Date getCreatedOn() {
		return createdOn;
	}

	public void setCreatedOn(Date createdOn) {
		this.createdOn = createdOn;
	}

	public Integer getIsSickPay() {
		return isSickPay;
	}

	public void setIsSickPay(Integer isSickPay) {
		this.isSickPay = isSickPay;
	}

	public Integer getIsMealPenalty() {
		return isMealPenalty;
	}

	public void setIsMealPenalty(Integer isMealPenalty) {
		this.isMealPenalty = isMealPenalty;
	}

	public Integer getIsNondiscretionary() {
		return isNondiscretionary;
	}

	public void setIsNondiscretionary(Integer isNondiscretionary) {
		this.isNondiscretionary = isNondiscretionary;
	}
}