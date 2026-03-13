package com.capspay.dto.timecard;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.List;

public class HtgDeductionDto implements Serializable {

    private static final long serialVersionUID = -5294449768117369053L;

    private String deductionType;
    private Integer eorEmployeeId;
    private String ssn;
    private Long timecardHeaderId;
    private Integer contractUnionId = 0;
    private Integer eorEmployeeDeductionId;
    private Integer contractUnionDeductionId;
    private Integer batchDeductionId;
    private Long timecardDeductionId;
    private Integer isOneTimeDeduction;
    private Integer isPreTax;
    private Integer symmetryTaxId;
    private Integer priority;
    private Integer vendorId;
    private String payFrequency;
    private String employeeType;
    private Integer isSymmetryNRA;
    private Long batchId;
    private String startOfWeek;
    private Integer workPeriod;
    private String workMonth;
    private String workQuarter;
    private String payPeriod;
    private String payMonth;
    private String payQuarter;
    private Integer deductionTypeId;
    private String description;
    private String calculateBy;
    private String calcOn;
    private BigDecimal calculateOn;
    private BigDecimal calculateRate;
    private BigDecimal capLifetimeAmount = BigDecimal.ZERO;
    private BigDecimal capYtdAmount = BigDecimal.ZERO;
    private BigDecimal capWorkPeriodAmount = BigDecimal.ZERO;
    private BigDecimal capMonthAmount = BigDecimal.ZERO;
    private BigDecimal capCheckAmount = BigDecimal.ZERO;
    private Integer isZeroNet;
    private Integer isNotTaken;
    private BigDecimal employeeMatchAmount;
    private BigDecimal employeeMatchPercent;
    private Integer isActive;
    private String inActiveReason;
    private BigDecimal topUpLimit;
    private BigDecimal netCheckMinimum;
    private String payCycle;
    private String unionId;
    private Integer unionLocalId;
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
    private Integer isExcludeVacation;
    private Integer isExcludeHoliday;
    private Integer isDateRangeUsed;
    private Integer updateUser;
    private Integer employeeTypeId;

    private Integer workPeriodD;
    private Integer workPeriodW;
    private Integer workPeriodBW;
    private Integer workPeriodSM;
    private Integer workPeriodM;
    private Integer workPeriodQ;
    private Integer workPeriodSA;
    private Integer workPeriodA;
    private String payDate;
    private String workStartDate;
    private String workEndDate;
    private String lastName;
    private String firstName;
    private Integer updateCount = 0;
    private Integer isBillableDeduction;
    private String deductionClass;
    private String strdeductionType;
    private String note;
    private String effectiveDate;
    private String errorMessage;
    private int isLastCanadaDeduction;

    private String wireTemplateId;
    private List<String> dates;
    private String workPeriodKey;

    private Integer isHighlyCompensated;

    private Integer isAllow401KCatchUp;
    private Integer clientId;
    private Integer isNotTakenForEorDeduction = 0;
    private String startPayPeriodDate;
    private String endPayPeriodDate;
    private Integer isRestrictToClientParent;

    public String getDeductionType() {
        return deductionType;
    }

    public void setDeductionType(String deductionType) {
        this.deductionType = deductionType;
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

    public Long getTimecardHeaderId() {
        return timecardHeaderId;
    }

    public void setTimecardHeaderId(Long timecardHeaderId) {
        this.timecardHeaderId = timecardHeaderId;
    }

    public Integer getContractUnionId() {
        return contractUnionId;
    }

    public void setContractUnionId(Integer contractUnionId) {
        this.contractUnionId = contractUnionId;
    }

    public Integer getEorEmployeeDeductionId() {
        return eorEmployeeDeductionId;
    }

    public void setEorEmployeeDeductionId(Integer eorEmployeeDeductionId) {
        this.eorEmployeeDeductionId = eorEmployeeDeductionId;
    }

    public Integer getContractUnionDeductionId() {
        return contractUnionDeductionId;
    }

    public void setContractUnionDeductionId(Integer contractUnionDeductionId) {
        this.contractUnionDeductionId = contractUnionDeductionId;
    }

    public Integer getBatchDeductionId() {
        return batchDeductionId;
    }

    public void setBatchDeductionId(Integer batchDeductionId) {
        this.batchDeductionId = batchDeductionId;
    }

    public Long getTimecardDeductionId() {
        return timecardDeductionId;
    }

    public void setTimecardDeductionId(Long timecardDeductionId) {
        this.timecardDeductionId = timecardDeductionId;
    }

    public Integer getIsOneTimeDeduction() {
        return isOneTimeDeduction;
    }

    public void setIsOneTimeDeduction(Integer isOneTimeDeduction) {
        this.isOneTimeDeduction = isOneTimeDeduction;
    }

    public Integer getIsPreTax() {
        return isPreTax;
    }

    public void setIsPreTax(Integer isPreTax) {
        this.isPreTax = isPreTax;
    }

    public Integer getSymmetryTaxId() {
        return symmetryTaxId;
    }

    public void setSymmetryTaxId(Integer symmetryTaxId) {
        this.symmetryTaxId = symmetryTaxId;
    }

    public Integer getPriority() {
        return priority;
    }

    public void setPriority(Integer priority) {
        this.priority = priority;
    }

    public Integer getVendorId() {
        return vendorId;
    }

    public void setVendorId(Integer vendorId) {
        this.vendorId = vendorId;
    }

    public String getPayFrequency() {
        return payFrequency;
    }

    public void setPayFrequency(String payFrequency) {
        this.payFrequency = payFrequency;
    }

    public String getEmployeeType() {
        return employeeType;
    }

    public void setEmployeeType(String employeeType) {
        this.employeeType = employeeType;
    }

    public Integer getIsSymmetryNRA() {
        return isSymmetryNRA;
    }

    public void setIsSymmetryNRA(Integer isSymmetryNRA) {
        this.isSymmetryNRA = isSymmetryNRA;
    }

    public Long getBatchId() {
        return batchId;
    }

    public void setBatchId(Long batchId) {
        this.batchId = batchId;
    }

    public String getStartOfWeek() {
        return startOfWeek;
    }

    public void setStartOfWeek(String startOfWeek) {
        this.startOfWeek = startOfWeek;
    }

    public Integer getWorkPeriod() {
        return workPeriod;
    }

    public void setWorkPeriod(Integer workPeriod) {
        this.workPeriod = workPeriod;
    }

    public String getWorkMonth() {
        return workMonth;
    }

    public void setWorkMonth(String workMonth) {
        this.workMonth = workMonth;
    }

    public String getWorkQuarter() {
        return workQuarter;
    }

    public void setWorkQuarter(String workQuarter) {
        this.workQuarter = workQuarter;
    }

    public String getPayPeriod() {
        return payPeriod;
    }

    public void setPayPeriod(String payPeriod) {
        this.payPeriod = payPeriod;
    }

    public String getPayMonth() {
        return payMonth;
    }

    public void setPayMonth(String payMonth) {
        this.payMonth = payMonth;
    }

    public String getPayQuarter() {
        return payQuarter;
    }

    public void setPayQuarter(String payQuarter) {
        this.payQuarter = payQuarter;
    }

    public Integer getDeductionTypeId() {
        return deductionTypeId;
    }

    public void setDeductionTypeId(Integer deductionTypeId) {
        this.deductionTypeId = deductionTypeId;
    }

    public String getDescription() {
        return description;
    }

    public void setDescription(String description) {
        this.description = description;
    }

    public String getCalculateBy() {
        return calculateBy;
    }

    public void setCalculateBy(String calculateBy) {
        this.calculateBy = calculateBy;
    }

    public String getCalcOn() {
        return calcOn;
    }

    public void setCalcOn(String calcOn) {
        this.calcOn = calcOn;
    }

    public BigDecimal getCalculateOn() {
        return calculateOn;
    }

    public void setCalculateOn(BigDecimal calculateOn) {
        this.calculateOn = calculateOn;
    }

    public BigDecimal getCalculateRate() {
        return calculateRate;
    }

    public void setCalculateRate(BigDecimal calculateRate) {
        this.calculateRate = calculateRate;
    }

    public BigDecimal getCapLifetimeAmount() {
        return capLifetimeAmount;
    }

    public void setCapLifetimeAmount(BigDecimal capLifetimeAmount) {
        this.capLifetimeAmount = capLifetimeAmount;
    }

    public BigDecimal getCapYtdAmount() {
        return capYtdAmount;
    }

    public void setCapYtdAmount(BigDecimal capYtdAmount) {
        this.capYtdAmount = capYtdAmount;
    }

    public BigDecimal getCapWorkPeriodAmount() {
        return capWorkPeriodAmount;
    }

    public void setCapWorkPeriodAmount(BigDecimal capWorkPeriodAmount) {
        this.capWorkPeriodAmount = capWorkPeriodAmount;
    }

    public BigDecimal getCapMonthAmount() {
        return capMonthAmount;
    }

    public void setCapMonthAmount(BigDecimal capMonthAmount) {
        this.capMonthAmount = capMonthAmount;
    }

    public BigDecimal getCapCheckAmount() {
        return capCheckAmount;
    }

    public void setCapCheckAmount(BigDecimal capCheckAmount) {
        this.capCheckAmount = capCheckAmount;
    }

    public Integer getIsZeroNet() {
        return isZeroNet;
    }

    public void setIsZeroNet(Integer isZeroNet) {
        this.isZeroNet = isZeroNet;
    }

    public Integer getIsNotTaken() {
        return isNotTaken;
    }

    public void setIsNotTaken(Integer isNotTaken) {
        this.isNotTaken = isNotTaken;
    }

    public BigDecimal getEmployeeMatchAmount() {
        return employeeMatchAmount;
    }

    public void setEmployeeMatchAmount(BigDecimal employeeMatchAmount) {
        this.employeeMatchAmount = employeeMatchAmount;
    }

    public BigDecimal getEmployeeMatchPercent() {
        return employeeMatchPercent;
    }

    public void setEmployeeMatchPercent(BigDecimal employeeMatchPercent) {
        this.employeeMatchPercent = employeeMatchPercent;
    }

    public Integer getIsActive() {
        return isActive;
    }

    public void setIsActive(Integer isActive) {
        this.isActive = isActive;
    }

    public String getInActiveReason() {
        return inActiveReason;
    }

    public void setInActiveReason(String inActiveReason) {
        this.inActiveReason = inActiveReason;
    }

    public BigDecimal getTopUpLimit() {
        return topUpLimit;
    }

    public void setTopUpLimit(BigDecimal topUpLimit) {
        this.topUpLimit = topUpLimit;
    }

    public BigDecimal getNetCheckMinimum() {
        return netCheckMinimum;
    }

    public void setNetCheckMinimum(BigDecimal netCheckMinimum) {
        this.netCheckMinimum = netCheckMinimum;
    }

    public String getPayCycle() {
        return payCycle;
    }

    public void setPayCycle(String payCycle) {
        this.payCycle = payCycle;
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

    public Integer getIsExcludeVacation() {
        return isExcludeVacation;
    }

    public void setIsExcludeVacation(Integer isExcludeVacation) {
        this.isExcludeVacation = isExcludeVacation;
    }

    public Integer getIsExcludeHoliday() {
        return isExcludeHoliday;
    }

    public void setIsExcludeHoliday(Integer isExcludeHoliday) {
        this.isExcludeHoliday = isExcludeHoliday;
    }

    public Integer getIsDateRangeUsed() {
        return isDateRangeUsed;
    }

    public void setIsDateRangeUsed(Integer isDateRangeUsed) {
        this.isDateRangeUsed = isDateRangeUsed;
    }

    public Integer getUpdateUser() {
        return updateUser;
    }

    public void setUpdateUser(Integer updateUser) {
        this.updateUser = updateUser;
    }

    public Integer getEmployeeTypeId() {
        return employeeTypeId;
    }

    public void setEmployeeTypeId(Integer employeeTypeId) {
        this.employeeTypeId = employeeTypeId;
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

    public String getPayDate() {
        return payDate;
    }

    public void setPayDate(String payDate) {
        this.payDate = payDate;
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

    public Integer getUpdateCount() {
        return updateCount;
    }

    public void setUpdateCount(Integer updateCount) {
        this.updateCount = updateCount;
    }

    public Integer getIsBillableDeduction() {
        return isBillableDeduction;
    }

    public void setIsBillableDeduction(Integer isBillableDeduction) {
        this.isBillableDeduction = isBillableDeduction;
    }

    public String getDeductionClass() {
        return deductionClass;
    }

    public void setDeductionClass(String deductionClass) {
        this.deductionClass = deductionClass;
    }

    public String getStrdeductionType() {
        return strdeductionType;
    }

    public void setStrdeductionType(String strdeductionType) {
        this.strdeductionType = strdeductionType;
    }

    public String getNote() {
        return note;
    }

    public void setNote(String note) {
        this.note = note;
    }

    public String getEffectiveDate() {
        return effectiveDate;
    }

    public void setEffectiveDate(String effectiveDate) {
        this.effectiveDate = effectiveDate;
    }

    public String getErrorMessage() {
        return errorMessage;
    }

    public void setErrorMessage(String errorMessage) {
        this.errorMessage = errorMessage;
    }

    public int getIsLastCanadaDeduction() {
        return isLastCanadaDeduction;
    }

    public void setIsLastCanadaDeduction(int isLastCanadaDeduction) {
        this.isLastCanadaDeduction = isLastCanadaDeduction;
    }

    public String getWireTemplateId() {return wireTemplateId;}

    public void setWireTemplateId(String wireTemplateId) {this.wireTemplateId = wireTemplateId;}

    public List<String> getDates() {
        return dates;
    }

    public void setDates(List<String> dates) {
        this.dates = dates;
    }

    public String getWorkPeriodKey() {
        return workPeriodKey;
    }

    public void setWorkPeriodKey(String workPeriodKey) {
        this.workPeriodKey = workPeriodKey;
    }
    public Integer getIsHighlyCompensated() {
        return isHighlyCompensated;
    }
    public void setIsHighlyCompensated(Integer isHighlyCompensated) {
        this.isHighlyCompensated = isHighlyCompensated;
    }
    public Integer getIsAllow401KCatchUp() {
        return isAllow401KCatchUp;
    }
    public void setIsAllow401KCatchUp(Integer isAllow401KCatchUp) {
        this.isAllow401KCatchUp = isAllow401KCatchUp;
    }

    public Integer getClientId() {
        return clientId;
    }
    public void setClientId(Integer clientId) {
        this.clientId = clientId;
    }

    public Integer getIsNotTakenForEorDeduction() {
        return isNotTakenForEorDeduction;
    }
    public void setIsNotTakenForEorDeduction(Integer isNotTakenForEorDeduction) {
        this.isNotTakenForEorDeduction = isNotTakenForEorDeduction;
    }

    public String getStartPayPeriodDate() {
        return startPayPeriodDate;
    }

    public void setStartPayPeriodDate(String startPayPeriodDate) {
        this.startPayPeriodDate = startPayPeriodDate;
    }

    public String getEndPayPeriodDate() {
        return endPayPeriodDate;
    }

    public void setEndPayPeriodDate(String endPayPeriodDate) {
        this.endPayPeriodDate = endPayPeriodDate;
    }

    public Integer getIsRestrictToClientParent() {
        return isRestrictToClientParent;
    }

    public void setIsRestrictToClientParent(Integer isRestrictToClientParent) {
        this.isRestrictToClientParent = isRestrictToClientParent;
    }
}
