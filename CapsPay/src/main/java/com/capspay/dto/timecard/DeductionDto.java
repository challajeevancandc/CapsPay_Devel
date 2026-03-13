package com.capspay.dto.timecard;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.List;
import java.util.TreeMap;

public class DeductionDto implements Serializable {

    private static final long serialVersionUID = 1L;

    private Long timecardDeductionId;
    private Long timecardHeaderId;
    private Integer deductionTypeId;
    private Integer eorEmployeeDeductionId;
    private Integer contractUnionDeductionId;
    private Integer batchDeductionId;
    private Integer vendorId;
    private String vendorNumber;
    private String vendorName;
    private String deductionDate;
    private com.symmetry.ste.BenefitType deductionType;
    private String description;
    private String calculatedOn;
    private BigDecimal amountCalculatedOn;
    private BigDecimal amount;
    private BigDecimal calculatedDeductionAmount;
    private String note;
    private Integer isOneTimeDeduction;
    private Integer isBillableDeduction;
    private Integer isNotTaken;
    private Integer isZeroNet;
    // private Integer preTax;
    private Integer priority;
    private String bankAccount;
    private String bankRoute;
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
    private Integer clientProdJobNumberId;
    private String batchType;
    private Integer updateCount;
    private Integer deleted;
    private Integer isActive;
    private Integer isExcludeVacation;
    private Integer isExcludeHoliday;
    private Integer isCalculatedOnPresumedSalary;
    private Integer isDateRangeUsed;
    private BigDecimal calculatedDeduction;
    private Integer unionLocalId;


    private BigDecimal periodGross;
    private BigDecimal period1XGross;
    private BigDecimal periodHours;
    private BigDecimal period1xHours;
    private BigDecimal periodTaxableGross;
    private BigDecimal periodPensionableGross;
    private BigDecimal periodScaleGross;
    private BigDecimal periodDays;
    private BigDecimal periodVac;
    private BigDecimal periodHol;

    private Long invoiceGroupId;

    private Integer eorEmployeeId;
    private String ssn;
    private Integer contractUnionId;
    private Integer isPreTax;
    private Integer symmetryTaxId;
    private String payFrequency;
    private String employeeType;
    private Integer symmetryNRA;
    private Long batchId;
    private String startOfWeek;
    private Integer workPeriod;
    private String workMonth;
    private String workQuarter;
    private String payPeriod;
    private String payMonth;
    private String payQuarter;
    private String calculateBy;
    private String calcOn;
    private BigDecimal calculateRate;
    private BigDecimal capLifetimeAmount = BigDecimal.ZERO;
    private BigDecimal capYtdAmount = BigDecimal.ZERO;
    private BigDecimal capWorkPeriodAmount = BigDecimal.ZERO;
    private BigDecimal capMonthAmount = BigDecimal.ZERO;
    private BigDecimal capCheckAmount = BigDecimal.ZERO;
    private BigDecimal employeeMatchAmount = BigDecimal.ZERO;
    private String inActiveReason;
    private BigDecimal topUpLimit;
    private BigDecimal netCheckMinimum;
    private String payCycle;
    private String unionId;
    private Integer updateUser;
    private String payDate;
    private Integer sequence;
    private Integer employeeTypeId;
    private String workStartDate;
    private String workEndDate;
    private String employeeNumber;
    private String lastName;
    private String firstName;
    private Boolean isGTN;
    private String deductionClass;
    private String strdeductionType;
    private String deductionTypes;
    private String effectiveDate;
    private int isLastCanadaDeduction;
    private String wireTemplateId;
    List<EmployeeTotalsForPeriodDto> employeeTotalsForPeriodList;

    public TreeMap<String, DeductionDto> preTaxDeductions;
    public TreeMap<String, DeductionDto> postTaxDeductions;

    private Integer isHighlyCompensated;

    private Integer isAllow401KCatchUp;
    private Integer clientId;
    private Integer isNotTakenForEorDeduction = 0;
    private String startPayPeriodDate;
    private String endPayPeriodDate;
    private Integer isRestrictToClientParent;

    public Long getTimecardDeductionId() {
        return timecardDeductionId;
    }

    public void setTimecardDeductionId(Long timecardDeductionId) {
        this.timecardDeductionId = timecardDeductionId;
    }

    public Long getTimecardHeaderId() {
        return timecardHeaderId;
    }

    public void setTimecardHeaderId(Long timecardHeaderId) {
        this.timecardHeaderId = timecardHeaderId;
    }

    public Integer getDeductionTypeId() {
        return deductionTypeId;
    }

    public void setDeductionTypeId(Integer deductionTypeId) {
        this.deductionTypeId = deductionTypeId;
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

    public Integer getVendorId() {
        return vendorId;
    }

    public void setVendorId(Integer vendorId) {
        this.vendorId = vendorId;
    }

    public String getVendorNumber() {
        return vendorNumber;
    }

    public void setVendorNumber(String vendorNumber) {
        this.vendorNumber = vendorNumber;
    }

    public String getVendorName() {
        return vendorName;
    }

    public void setVendorName(String vendorName) {
        this.vendorName = vendorName;
    }

    public String getDeductionDate() {
        return deductionDate;
    }

    public void setDeductionDate(String deductionDate) {
        this.deductionDate = deductionDate;
    }

    public com.symmetry.ste.BenefitType getDeductionType() {
        return deductionType;
    }

    public void setDeductionType(com.symmetry.ste.BenefitType deductionType) {
        this.deductionType = deductionType;
    }

    public String getDescription() {
        return description;
    }

    public void setDescription(String description) {
        this.description = description;
    }

    public String getCalculatedOn() {
        return calculatedOn;
    }

    public void setCalculatedOn(String calculatedOn) {
        this.calculatedOn = calculatedOn;
    }

    public BigDecimal getAmountCalculatedOn() {
        return amountCalculatedOn;
    }

    public void setAmountCalculatedOn(BigDecimal amountCalculatedOn) {
        this.amountCalculatedOn = amountCalculatedOn;
    }

    public BigDecimal getAmount() {
        return amount;
    }

    public void setAmount(BigDecimal amount) {
        this.amount = amount;
    }

    public BigDecimal getCalculatedDeductionAmount() {
        return calculatedDeductionAmount;
    }

    public void setCalculatedDeductionAmount(BigDecimal calculatedDeductionAmount) {
        this.calculatedDeductionAmount = calculatedDeductionAmount;
    }

    public String getNote() {
        return note;
    }

    public void setNote(String note) {
        this.note = note;
    }

    public Integer getIsOneTimeDeduction() {
        return isOneTimeDeduction;
    }

    public void setIsOneTimeDeduction(Integer isOneTimeDeduction) {
        this.isOneTimeDeduction = isOneTimeDeduction;
    }

    public Integer getIsBillableDeduction() {
        return isBillableDeduction;
    }

    public void setIsBillableDeduction(Integer isBillableDeduction) {
        this.isBillableDeduction = isBillableDeduction;
    }

    public Integer getIsNotTaken() {
        return isNotTaken;
    }

    public void setIsNotTaken(Integer isNotTaken) {
        this.isNotTaken = isNotTaken;
    }

    public Integer getIsZeroNet() {
        return isZeroNet;
    }

    public void setIsZeroNet(Integer isZeroNet) {
        this.isZeroNet = isZeroNet;
    }

    public Integer getPriority() {
        return priority;
    }

    public void setPriority(Integer priority) {
        this.priority = priority;
    }

    public String getBankAccount() {
        return bankAccount;
    }

    public void setBankAccount(String bankAccount) {
        this.bankAccount = bankAccount;
    }

    public String getBankRoute() {
        return bankRoute;
    }

    public void setBankRoute(String bankRoute) {
        this.bankRoute = bankRoute;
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

    public Integer getClientProdJobNumberId() {
        return clientProdJobNumberId;
    }

    public void setClientProdJobNumberId(Integer clientProdJobNumberId) {
        this.clientProdJobNumberId = clientProdJobNumberId;
    }

    public String getBatchType() {
        return batchType;
    }

    public void setBatchType(String batchType) {
        this.batchType = batchType;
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

    public Integer getIsActive() {
        return isActive;
    }

    public void setIsActive(Integer isActive) {
        this.isActive = isActive;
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

    public BigDecimal getCalculatedDeduction() {
        return calculatedDeduction;
    }

    public void setCalculatedDeduction(BigDecimal calculatedDeduction) {
        this.calculatedDeduction = calculatedDeduction;
    }

    public Integer getUnionLocalId() {
        return unionLocalId;
    }

    public void setUnionLocalId(Integer unionLocalId) {
        this.unionLocalId = unionLocalId;
    }

    public BigDecimal getPeriodGross() {
        return periodGross;
    }

    public void setPeriodGross(BigDecimal periodGross) {
        this.periodGross = periodGross;
    }

    public BigDecimal getPeriod1XGross() {
        return period1XGross;
    }

    public void setPeriod1XGross(BigDecimal period1xGross) {
        period1XGross = period1xGross;
    }

    public BigDecimal getPeriodHours() {
        return periodHours;
    }

    public void setPeriodHours(BigDecimal periodHours) {
        this.periodHours = periodHours;
    }

    public BigDecimal getPeriod1xHours() {
        return period1xHours;
    }

    public void setPeriod1xHours(BigDecimal period1xHours) {
        this.period1xHours = period1xHours;
    }

    public BigDecimal getPeriodTaxableGross() {
        return periodTaxableGross;
    }

    public void setPeriodTaxableGross(BigDecimal periodTaxableGross) {
        this.periodTaxableGross = periodTaxableGross;
    }

    public BigDecimal getPeriodPensionableGross() {
        return periodPensionableGross;
    }

    public void setPeriodPensionableGross(BigDecimal periodPensionableGross) {
        this.periodPensionableGross = periodPensionableGross;
    }

    public BigDecimal getPeriodScaleGross() {
        return periodScaleGross;
    }

    public void setPeriodScaleGross(BigDecimal periodScaleGross) {
        this.periodScaleGross = periodScaleGross;
    }

    public BigDecimal getPeriodDays() {
        return periodDays;
    }

    public void setPeriodDays(BigDecimal periodDays) {
        this.periodDays = periodDays;
    }

    public BigDecimal getPeriodVac() {
        return periodVac;
    }

    public void setPeriodVac(BigDecimal periodVac) {
        this.periodVac = periodVac;
    }

    public BigDecimal getPeriodHol() {
        return periodHol;
    }

    public void setPeriodHol(BigDecimal periodHol) {
        this.periodHol = periodHol;
    }

    public Long getInvoiceGroupId() {
        return invoiceGroupId;
    }

    public void setInvoiceGroupId(Long invoiceGroupId) {
        this.invoiceGroupId = invoiceGroupId;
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

    public Integer getContractUnionId() {
        return contractUnionId;
    }

    public void setContractUnionId(Integer contractUnionId) {
        this.contractUnionId = contractUnionId;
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

    public Integer getSymmetryNRA() {
        return symmetryNRA;
    }

    public void setSymmetryNRA(Integer symmetryNRA) {
        this.symmetryNRA = symmetryNRA;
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

    public BigDecimal getEmployeeMatchAmount() {
        return employeeMatchAmount;
    }

    public void setEmployeeMatchAmount(BigDecimal employeeMatchAmount) {
        this.employeeMatchAmount = employeeMatchAmount;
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

    public Integer getUpdateUser() {
        return updateUser;
    }

    public void setUpdateUser(Integer updateUser) {
        this.updateUser = updateUser;
    }

    public String getPayDate() {
        return payDate;
    }

    public void setPayDate(String payDate) {
        this.payDate = payDate;
    }

    public Integer getSequence() {
        return sequence;
    }

    public void setSequence(Integer sequence) {
        this.sequence = sequence;
    }

    public Integer getEmployeeTypeId() {
        return employeeTypeId;
    }

    public void setEmployeeTypeId(Integer employeeTypeId) {
        this.employeeTypeId = employeeTypeId;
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

    public String getEmployeeNumber() {
        return employeeNumber;
    }

    public void setEmployeeNumber(String employeeNumber) {
        this.employeeNumber = employeeNumber;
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

    public Boolean getIsGTN() {
        return isGTN;
    }

    public void setIsGTN(Boolean isGTN) {
        this.isGTN = isGTN;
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

    public String getDeductionTypes() {
        return deductionTypes;
    }

    public void setDeductionTypes(String deductionTypes) {
        this.deductionTypes = deductionTypes;
    }

    public List<EmployeeTotalsForPeriodDto> getEmployeeTotalsForPeriodList() {
        return employeeTotalsForPeriodList;
    }

    public void setEmployeeTotalsForPeriodList(
            List<EmployeeTotalsForPeriodDto> employeeTotalsForPeriodList) {
        this.employeeTotalsForPeriodList = employeeTotalsForPeriodList;
    }

    public TreeMap<String, DeductionDto> getPreTaxDeductions() {
        return preTaxDeductions;
    }

    public void setPreTaxDeductions(TreeMap<String, DeductionDto> preTaxDeductions) {
        this.preTaxDeductions = preTaxDeductions;
    }

    public TreeMap<String, DeductionDto> getPostTaxDeductions() {
        return postTaxDeductions;
    }

    public void setPostTaxDeductions(TreeMap<String, DeductionDto> postTaxDeductions) {
        this.postTaxDeductions = postTaxDeductions;
    }

    public String getEffectiveDate() {
        return effectiveDate;
    }

    public void setEffectiveDate(String effectiveDate) {
        this.effectiveDate = effectiveDate;
    }

    public int getIsLastCanadaDeduction() {
        return isLastCanadaDeduction;
    }

    public void setIsLastCanadaDeduction(int isLastCanadaDeduction) {
        this.isLastCanadaDeduction = isLastCanadaDeduction;
    }

    public Integer getIsCalculatedOnPresumedSalary() {
        return isCalculatedOnPresumedSalary;
    }

    public void setIsCalculatedOnPresumedSalary(Integer isCalculatedOnPresumedSalary) {
        this.isCalculatedOnPresumedSalary = isCalculatedOnPresumedSalary;
    }

    public String getWireTemplateId() {return wireTemplateId;}

    public void setWireTemplateId(String wireTemplateId) {this.wireTemplateId = wireTemplateId;}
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