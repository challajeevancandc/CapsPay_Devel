package com.capspay.dto.gtn;

import java.io.Serializable;
import java.math.BigDecimal;

public class GtnTimecardBillingDto implements Serializable {

	private static final long serialVersionUID = -8568417842345995326L;

	private Integer feeTypeId;
	private Integer eorEmployeeId;
	private String ssn;
	private String lastName;
	private String firstName;
	private String employeeType;
	private Integer employeetypeId;
	private String payFrequency;
	private Long batchId;
	private String startOfWeek;
	private Long timecardHeaderId;
	private Integer invoiceSheetId;
	private int workYear;
	private int workPeriod;
	private String workGeoCode;
	private String state;
	private String workStartDate;
	private String payCode;
	private BigDecimal payRate;
	private int multiplier;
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
	private String accountId;
	private Integer taxTypeId;
	private BigDecimal distribution = BigDecimal.ZERO;
	private BigDecimal feeRate = BigDecimal.ZERO;
	private BigDecimal capYtdLimitAmount = BigDecimal.ZERO;
	private BigDecimal feeMinimumAmount = BigDecimal.ZERO;
	private String description;
	private String rateType;
	private int isBasedOnLocation;
	private String feeEmployeeType;
	private int overheadTypeId;
	private int isCalculatedOnGrossTaxable;
	private int isCalculatedOnGrossNontaxable;
	private int isCalculatedOnExpenseTaxable;
	private int isCalculatedOnExpenseNontaxable;
	private int isCalculatedOnFringes;
	private int isCalculatedOnWComp;
	private int isCalculatedOnTaxes;
	private int isCalculatedOnInvoiceTotal;
	private String feeTypeStatus;
	private BigDecimal notBeforeClientTotalGross = BigDecimal.ZERO;
	private int notBeforeClientPayrollWeeks = 0;
	private BigDecimal minimumInvoiceAmount = BigDecimal.ZERO;
	private BigDecimal capTotalInvoiceAmount = BigDecimal.ZERO;
	private BigDecimal minimumPersonInvoiceAmount = BigDecimal.ZERO;
	private BigDecimal capPersonInvoiceAmount = BigDecimal.ZERO;
	private BigDecimal minimumPersonPeriodInvoiceAmount = BigDecimal.ZERO;
	private BigDecimal capPersonPeriodInvoiceAmount = BigDecimal.ZERO;
	private BigDecimal minimumPersonDayInvoiceAmount = BigDecimal.ZERO;
	private BigDecimal capPersonDayInvoiceAmount = BigDecimal.ZERO;
	private BigDecimal sumFeesableHours = BigDecimal.ZERO;
	private BigDecimal sumFeesableAmount = BigDecimal.ZERO;
	private Integer projectId;
	private Integer fringeLineId;

	private String countryFee;
	private BigDecimal amountFee = BigDecimal.ZERO;
	private BigDecimal amountBilledOnFees = BigDecimal.ZERO;
	private String stateFee;
	private BigDecimal feesable = BigDecimal.ZERO;
	private BigDecimal sumOfFeesableAmount;
	private BigDecimal calculatedOn = BigDecimal.ZERO;
	private Integer wcCodeId;
	private BigDecimal feeLimit = BigDecimal.ZERO;

	private Boolean isFeeChange;
	private Boolean isPersonChange;
	private Boolean isPeriodChange;
	private Boolean isDayChange;
	private Boolean isBatchFee;

	private BigDecimal previousDistribution = BigDecimal.ZERO;
	private String previousDescription;
	private Integer previousTaxTypeId;
	private BigDecimal previousOverheadType = BigDecimal.ZERO;
	private BigDecimal previousCapTotalInvoiceAmount = BigDecimal.ZERO;
	private BigDecimal previousMinimumInvoiceAmount = BigDecimal.ZERO;
	private BigDecimal previousPersonMinimumInvoiceAmount = BigDecimal.ZERO;
	private BigDecimal previousRate = BigDecimal.ZERO;
	private BigDecimal previousCapPersonInvoiceAmount = BigDecimal.ZERO;
	private BigDecimal previousMinimumPersonPeriodInvoiceAmount = BigDecimal.ZERO;
	private BigDecimal previousMinimumPersonDayInvoiceAmount = BigDecimal.ZERO;
	private BigDecimal previousCapPersonDayInvoiceAmount = BigDecimal.ZERO;
	private BigDecimal previousCapPersonPeriodInvoiceAmount = BigDecimal.ZERO;
	private Integer previousFeeTypeId;
	

	private BigDecimal feeTypePersonFee = BigDecimal.ZERO;
	private BigDecimal feeTypePersonPeriodFee = BigDecimal.ZERO;
	private BigDecimal feeTypePersonDayFee = BigDecimal.ZERO;

	private int lastYtdFeeForEmployee;
	private int maximumYtdFeeForEmployee;
	private Long billingFeeId;
	private Integer isCheckPerTimecard;

	public Integer getFeeTypeId() {
		return feeTypeId;
	}

	public void setFeeTypeId(Integer feeTypeId) {
		this.feeTypeId = feeTypeId;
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

	public String getEmployeeType() {
		return employeeType;
	}

	public void setEmployeeType(String employeeType) {
		this.employeeType = employeeType;
	}

	public Integer getEmployeetypeId() {
		return employeetypeId;
	}

	public void setEmployeetypeId(Integer employeetypeId) {
		this.employeetypeId = employeetypeId;
	}

	public String getPayFrequency() {
		return payFrequency;
	}

	public void setPayFrequency(String payFrequency) {
		this.payFrequency = payFrequency;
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

	public Long getTimecardHeaderId() {
		return timecardHeaderId;
	}

	public void setTimecardHeaderId(Long timecardHeaderId) {
		this.timecardHeaderId = timecardHeaderId;
	}

	public Integer getInvoiceSheetId() {
		return invoiceSheetId;
	}

	public void setInvoiceSheetId(Integer invoiceSheetId) {
		this.invoiceSheetId = invoiceSheetId;
	}

	public int getWorkYear() {
		return workYear;
	}

	public void setWorkYear(int workYear) {
		this.workYear = workYear;
	}

	public int getWorkPeriod() {
		return workPeriod;
	}

	public void setWorkPeriod(int workPeriod) {
		this.workPeriod = workPeriod;
	}

	public String getWorkGeoCode() {
		return workGeoCode;
	}

	public void setWorkGeoCode(String workGeoCode) {
		this.workGeoCode = workGeoCode;
	}

	public String getState() {
		return state;
	}

	public void setState(String state) {
		this.state = state;
	}

	public String getWorkStartDate() {
		return workStartDate;
	}

	public void setWorkStartDate(String workStartDate) {
		this.workStartDate = workStartDate;
	}

	public String getPayCode() {
		return payCode;
	}

	public void setPayCode(String payCode) {
		this.payCode = payCode;
	}

	public BigDecimal getPayRate() {
		return payRate;
	}

	public void setPayRate(BigDecimal payRate) {
		this.payRate = payRate;
	}

	public int getMultiplier() {
		return multiplier;
	}

	public void setMultiplier(int multiplier) {
		this.multiplier = multiplier;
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

	public String getAccountId() {
		return accountId;
	}

	public void setAccountId(String accountId) {
		this.accountId = accountId;
	}

	public Integer getTaxTypeId() {
		return taxTypeId;
	}

	public void setTaxTypeId(Integer taxTypeId) {
		this.taxTypeId = taxTypeId;
	}

	public BigDecimal getDistribution() {
		return distribution;
	}

	public void setDistribution(BigDecimal distribution) {
		this.distribution = distribution;
	}

	public BigDecimal getFeeRate() {
		return feeRate;
	}

	public void setFeeRate(BigDecimal feeRate) {
		this.feeRate = feeRate;
	}

	public BigDecimal getCapYtdLimitAmount() {
		return capYtdLimitAmount;
	}

	public void setCapYtdLimitAmount(BigDecimal capYtdLimitAmount) {
		this.capYtdLimitAmount = capYtdLimitAmount;
	}

	public BigDecimal getFeeMinimumAmount() {
		return feeMinimumAmount;
	}

	public void setFeeMinimumAmount(BigDecimal feeMinimumAmount) {
		this.feeMinimumAmount = feeMinimumAmount;
	}

	public String getDescription() {
		return description;
	}

	public void setDescription(String description) {
		this.description = description;
	}

	public String getRateType() {
		return rateType;
	}

	public void setRateType(String rateType) {
		this.rateType = rateType;
	}

	public int getIsBasedOnLocation() {
		return isBasedOnLocation;
	}

	public void setIsBasedOnLocation(int isBasedOnLocation) {
		this.isBasedOnLocation = isBasedOnLocation;
	}

	public String getFeeEmployeeType() {
		return feeEmployeeType;
	}

	public void setFeeEmployeeType(String feeEmployeeType) {
		this.feeEmployeeType = feeEmployeeType;
	}

	public int getOverheadTypeId() {
		return overheadTypeId;
	}

	public void setOverheadTypeId(int overheadTypeId) {
		this.overheadTypeId = overheadTypeId;
	}

	public int getIsCalculatedOnGrossTaxable() {
		return isCalculatedOnGrossTaxable;
	}

	public void setIsCalculatedOnGrossTaxable(int isCalculatedOnGrossTaxable) {
		this.isCalculatedOnGrossTaxable = isCalculatedOnGrossTaxable;
	}

	public int getIsCalculatedOnGrossNontaxable() {
		return isCalculatedOnGrossNontaxable;
	}

	public void setIsCalculatedOnGrossNontaxable(
			int isCalculatedOnGrossNontaxable) {
		this.isCalculatedOnGrossNontaxable = isCalculatedOnGrossNontaxable;
	}

	public int getIsCalculatedOnExpenseTaxable() {
		return isCalculatedOnExpenseTaxable;
	}

	public void setIsCalculatedOnExpenseTaxable(int isCalculatedOnExpenseTaxable) {
		this.isCalculatedOnExpenseTaxable = isCalculatedOnExpenseTaxable;
	}

	public int getIsCalculatedOnExpenseNontaxable() {
		return isCalculatedOnExpenseNontaxable;
	}

	public void setIsCalculatedOnExpenseNontaxable(
			int isCalculatedOnExpenseNontaxable) {
		this.isCalculatedOnExpenseNontaxable = isCalculatedOnExpenseNontaxable;
	}

	public int getIsCalculatedOnFringes() {
		return isCalculatedOnFringes;
	}

	public void setIsCalculatedOnFringes(int isCalculatedOnFringes) {
		this.isCalculatedOnFringes = isCalculatedOnFringes;
	}

	public int getIsCalculatedOnWComp() {
		return isCalculatedOnWComp;
	}

	public void setIsCalculatedOnWComp(int isCalculatedOnWComp) {
		this.isCalculatedOnWComp = isCalculatedOnWComp;
	}

	public int getIsCalculatedOnTaxes() {
		return isCalculatedOnTaxes;
	}

	public void setIsCalculatedOnTaxes(int isCalculatedOnTaxes) {
		this.isCalculatedOnTaxes = isCalculatedOnTaxes;
	}

	public int getIsCalculatedOnInvoiceTotal() {
		return isCalculatedOnInvoiceTotal;
	}

	public void setIsCalculatedOnInvoiceTotal(int isCalculatedOnInvoiceTotal) {
		this.isCalculatedOnInvoiceTotal = isCalculatedOnInvoiceTotal;
	}

	public String getFeeTypeStatus() {
		return feeTypeStatus;
	}

	public void setFeeTypeStatus(String feeTypeStatus) {
		this.feeTypeStatus = feeTypeStatus;
	}

	public BigDecimal getNotBeforeClientTotalGross() {
		return notBeforeClientTotalGross;
	}

	public void setNotBeforeClientTotalGross(
			BigDecimal notBeforeClientTotalGross) {
		this.notBeforeClientTotalGross = notBeforeClientTotalGross;
	}

	public int getNotBeforeClientPayrollWeeks() {
		return notBeforeClientPayrollWeeks;
	}

	public void setNotBeforeClientPayrollWeeks(int notBeforeClientPayrollWeeks) {
		this.notBeforeClientPayrollWeeks = notBeforeClientPayrollWeeks;
	}

	public BigDecimal getMinimumInvoiceAmount() {
		return minimumInvoiceAmount;
	}

	public void setMinimumInvoiceAmount(BigDecimal minimumInvoiceAmount) {
		this.minimumInvoiceAmount = minimumInvoiceAmount;
	}

	public BigDecimal getCapTotalInvoiceAmount() {
		return capTotalInvoiceAmount;
	}

	public void setCapTotalInvoiceAmount(BigDecimal capTotalInvoiceAmount) {
		this.capTotalInvoiceAmount = capTotalInvoiceAmount;
	}

	public BigDecimal getMinimumPersonInvoiceAmount() {
		return minimumPersonInvoiceAmount;
	}

	public void setMinimumPersonInvoiceAmount(
			BigDecimal minimumPersonInvoiceAmount) {
		this.minimumPersonInvoiceAmount = minimumPersonInvoiceAmount;
	}

	public BigDecimal getCapPersonInvoiceAmount() {
		return capPersonInvoiceAmount;
	}

	public void setCapPersonInvoiceAmount(BigDecimal capPersonInvoiceAmount) {
		this.capPersonInvoiceAmount = capPersonInvoiceAmount;
	}

	public BigDecimal getMinimumPersonPeriodInvoiceAmount() {
		return minimumPersonPeriodInvoiceAmount;
	}

	public void setMinimumPersonPeriodInvoiceAmount(
			BigDecimal minimumPersonPeriodInvoiceAmount) {
		this.minimumPersonPeriodInvoiceAmount = minimumPersonPeriodInvoiceAmount;
	}

	public BigDecimal getCapPersonPeriodInvoiceAmount() {
		return capPersonPeriodInvoiceAmount;
	}

	public void setCapPersonPeriodInvoiceAmount(
			BigDecimal capPersonPeriodInvoiceAmount) {
		this.capPersonPeriodInvoiceAmount = capPersonPeriodInvoiceAmount;
	}

	public BigDecimal getMinimumPersonDayInvoiceAmount() {
		return minimumPersonDayInvoiceAmount;
	}

	public void setMinimumPersonDayInvoiceAmount(
			BigDecimal minimumPersonDayInvoiceAmount) {
		this.minimumPersonDayInvoiceAmount = minimumPersonDayInvoiceAmount;
	}

	public BigDecimal getCapPersonDayInvoiceAmount() {
		return capPersonDayInvoiceAmount;
	}

	public void setCapPersonDayInvoiceAmount(
			BigDecimal capPersonDayInvoiceAmount) {
		this.capPersonDayInvoiceAmount = capPersonDayInvoiceAmount;
	}

	public BigDecimal getSumFeesableHours() {
		return sumFeesableHours;
	}

	public void setSumFeesableHours(BigDecimal sumFeesableHours) {
		this.sumFeesableHours = sumFeesableHours;
	}

	public BigDecimal getSumFeesableAmount() {
		return sumFeesableAmount;
	}

	public void setSumFeesableAmount(BigDecimal sumFeesableAmount) {
		this.sumFeesableAmount = sumFeesableAmount;
	}

	public Integer getProjectId() {
		return projectId;
	}

	public void setProjectId(Integer projectId) {
		this.projectId = projectId;
	}

	public Integer getFringeLineId() {
		return fringeLineId;
	}

	public void setFringeLineId(Integer fringeLineId) {
		this.fringeLineId = fringeLineId;
	}

	public String getCountryFee() {
		return countryFee;
	}

	public void setCountryFee(String countryFee) {
		this.countryFee = countryFee;
	}

	public BigDecimal getAmountFee() {
		return amountFee;
	}

	public void setAmountFee(BigDecimal amountFee) {
		this.amountFee = amountFee;
	}

	public BigDecimal getAmountBilledOnFees() {
		return amountBilledOnFees;
	}

	public void setAmountBilledOnFees(BigDecimal amountBilledOnFees) {
		this.amountBilledOnFees = amountBilledOnFees;
	}

	public String getStateFee() {
		return stateFee;
	}

	public void setStateFee(String stateFee) {
		this.stateFee = stateFee;
	}

	public BigDecimal getFeesable() {
		return feesable;
	}

	public void setFeesable(BigDecimal feesable) {
		this.feesable = feesable;
	}

	public BigDecimal getSumOfFeesableAmount() {
		return sumOfFeesableAmount;
	}

	public void setSumOfFeesableAmount(BigDecimal sumOfFeesableAmount) {
		this.sumOfFeesableAmount = sumOfFeesableAmount;
	}

	public BigDecimal getCalculatedOn() {
		return calculatedOn;
	}

	public void setCalculatedOn(BigDecimal calculatedOn) {
		this.calculatedOn = calculatedOn;
	}

	public Integer getWcCodeId() {
		return wcCodeId;
	}

	public void setWcCodeId(Integer wcCodeId) {
		this.wcCodeId = wcCodeId;
	}

	public BigDecimal getFeeLimit() {
		return feeLimit;
	}

	public void setFeeLimit(BigDecimal feeLimit) {
		this.feeLimit = feeLimit;
	}

	public Boolean getIsFeeChange() {
		return isFeeChange;
	}

	public void setIsFeeChange(Boolean isFeeChange) {
		this.isFeeChange = isFeeChange;
	}

	public Boolean getIsPersonChange() {
		return isPersonChange;
	}

	public void setIsPersonChange(Boolean isPersonChange) {
		this.isPersonChange = isPersonChange;
	}

	public Boolean getIsPeriodChange() {
		return isPeriodChange;
	}

	public void setIsPeriodChange(Boolean isPeriodChange) {
		this.isPeriodChange = isPeriodChange;
	}

	public Boolean getIsDayChange() {
		return isDayChange;
	}

	public void setIsDayChange(Boolean isDayChange) {
		this.isDayChange = isDayChange;
	}

	public Boolean getIsBatchFee() {
		return isBatchFee;
	}

	public void setIsBatchFee(Boolean isBatchFee) {
		this.isBatchFee = isBatchFee;
	}

	public BigDecimal getPreviousDistribution() {
		return previousDistribution;
	}

	public void setPreviousDistribution(BigDecimal previousDistribution) {
		this.previousDistribution = previousDistribution;
	}

	public String getPreviousDescription() {
		return previousDescription;
	}

	public void setPreviousDescription(String previousDescription) {
		this.previousDescription = previousDescription;
	}

	public Integer getPreviousTaxTypeId() {
		return previousTaxTypeId;
	}

	public void setPreviousTaxTypeId(Integer previousTaxTypeId) {
		this.previousTaxTypeId = previousTaxTypeId;
	}

	public BigDecimal getPreviousOverheadType() {
		return previousOverheadType;
	}

	public void setPreviousOverheadType(BigDecimal previousOverheadType) {
		this.previousOverheadType = previousOverheadType;
	}

	public BigDecimal getPreviousCapTotalInvoiceAmount() {
		return previousCapTotalInvoiceAmount;
	}

	public void setPreviousCapTotalInvoiceAmount(
			BigDecimal previousCapTotalInvoiceAmount) {
		this.previousCapTotalInvoiceAmount = previousCapTotalInvoiceAmount;
	}

	public BigDecimal getPreviousMinimumInvoiceAmount() {
		return previousMinimumInvoiceAmount;
	}

	public void setPreviousMinimumInvoiceAmount(
			BigDecimal previousMinimumInvoiceAmount) {
		this.previousMinimumInvoiceAmount = previousMinimumInvoiceAmount;
	}

	public BigDecimal getPreviousPersonMinimumInvoiceAmount() {
		return previousPersonMinimumInvoiceAmount;
	}

	public void setPreviousPersonMinimumInvoiceAmount(
			BigDecimal previousPersonMinimumInvoiceAmount) {
		this.previousPersonMinimumInvoiceAmount = previousPersonMinimumInvoiceAmount;
	}

	public BigDecimal getPreviousRate() {
		return previousRate;
	}

	public void setPreviousRate(BigDecimal previousRate) {
		this.previousRate = previousRate;
	}

	public BigDecimal getPreviousCapPersonInvoiceAmount() {
		return previousCapPersonInvoiceAmount;
	}

	public void setPreviousCapPersonInvoiceAmount(
			BigDecimal previousCapPersonInvoiceAmount) {
		this.previousCapPersonInvoiceAmount = previousCapPersonInvoiceAmount;
	}

	public BigDecimal getPreviousMinimumPersonPeriodInvoiceAmount() {
		return previousMinimumPersonPeriodInvoiceAmount;
	}

	public void setPreviousMinimumPersonPeriodInvoiceAmount(
			BigDecimal previousMinimumPersonPeriodInvoiceAmount) {
		this.previousMinimumPersonPeriodInvoiceAmount = previousMinimumPersonPeriodInvoiceAmount;
	}

	public BigDecimal getPreviousMinimumPersonDayInvoiceAmount() {
		return previousMinimumPersonDayInvoiceAmount;
	}

	public void setPreviousMinimumPersonDayInvoiceAmount(
			BigDecimal previousMinimumPersonDayInvoiceAmount) {
		this.previousMinimumPersonDayInvoiceAmount = previousMinimumPersonDayInvoiceAmount;
	}

	public BigDecimal getPreviousCapPersonDayInvoiceAmount() {
		return previousCapPersonDayInvoiceAmount;
	}

	public void setPreviousCapPersonDayInvoiceAmount(
			BigDecimal previousCapPersonDayInvoiceAmount) {
		this.previousCapPersonDayInvoiceAmount = previousCapPersonDayInvoiceAmount;
	}

	public BigDecimal getPreviousCapPersonPeriodInvoiceAmount() {
		return previousCapPersonPeriodInvoiceAmount;
	}

	public void setPreviousCapPersonPeriodInvoiceAmount(
			BigDecimal previousCapPersonPeriodInvoiceAmount) {
		this.previousCapPersonPeriodInvoiceAmount = previousCapPersonPeriodInvoiceAmount;
	}

	public BigDecimal getFeeTypePersonFee() {
		return feeTypePersonFee;
	}

	public void setFeeTypePersonFee(BigDecimal feeTypePersonFee) {
		this.feeTypePersonFee = feeTypePersonFee;
	}

	public BigDecimal getFeeTypePersonPeriodFee() {
		return feeTypePersonPeriodFee;
	}

	public void setFeeTypePersonPeriodFee(BigDecimal feeTypePersonPeriodFee) {
		this.feeTypePersonPeriodFee = feeTypePersonPeriodFee;
	}

	public BigDecimal getFeeTypePersonDayFee() {
		return feeTypePersonDayFee;
	}

	public void setFeeTypePersonDayFee(BigDecimal feeTypePersonDayFee) {
		this.feeTypePersonDayFee = feeTypePersonDayFee;
	}

	public int getLastYtdFeeForEmployee() {
		return lastYtdFeeForEmployee;
	}

	public void setLastYtdFeeForEmployee(int lastYtdFeeForEmployee) {
		this.lastYtdFeeForEmployee = lastYtdFeeForEmployee;
	}

	public int getMaximumYtdFeeForEmployee() {
		return maximumYtdFeeForEmployee;
	}

	public void setMaximumYtdFeeForEmployee(int maximumYtdFeeForEmployee) {
		this.maximumYtdFeeForEmployee = maximumYtdFeeForEmployee;
	}

	public Long getBillingFeeId() {
		return billingFeeId;
	}

	public void setBillingFeeId(Long billingFeeId) {
		this.billingFeeId = billingFeeId;
	}

	public Integer getPreviousFeeTypeId() {
		return previousFeeTypeId;
	}

	public void setPreviousFeeTypeId(Integer previousFeeTypeId) {
		this.previousFeeTypeId = previousFeeTypeId;
	}

	
	public Integer getIsCheckPerTimecard() { return isCheckPerTimecard;	}
	public void setIsCheckPerTimecard(Integer isCheckPerTimecard) {	this.isCheckPerTimecard = isCheckPerTimecard; }

}
