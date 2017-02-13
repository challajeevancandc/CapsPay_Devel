package com.capspay.dto.gtn;

import java.io.Serializable;
import java.math.BigDecimal;

public class GtnGarnishmentDto implements Serializable {

	private static final long serialVersionUID = 1L;

	private Integer eorEmployeeId;

	private String ssn;

	private String payFrequency;

	private String employeeType;

	private int isSymmetryNra;

	private Long paySheetId;

	private Long batchId;

	private String startOfWeek;

	private Long timecardHeaderId;

	private Integer workPeriod;

	private String workMonth;

	private String workQuarter;

	private String payPeriod;

	private String payMonth;

	private String payQuarter;

	private Integer eorEmployeeGarnishmentId;

	private int priority;

	private String garnishmentType;
	
	private int garnishmentTypeId;

	private String garnIdentifier;

	private BigDecimal payPeriodAmount;

	private BigDecimal amountDue;

	private BigDecimal payPeriodExemptAmount;

	private String payCycle;

	private String received668D;

	private BigDecimal finalAmount;

	private String state;

	private BigDecimal ccpaMax;

	private BigDecimal exemptPct;

	private BigDecimal initialAmountt;

	private String multipleOrders;

	private BigDecimal lumpSumAmount;

	private int isExcludeS125;

	private int isExclude401K;

	private BigDecimal maxPeriodPct;

	private BigDecimal maxOrderPct;

	private BigDecimal minWageMultiplier;

	private BigDecimal creditAmount;

	private String creditGarnishmentType;

	private BigDecimal fedMinWage = BigDecimal.ZERO;

	private BigDecimal netAmount;
	
	private BigDecimal ytdGarnishmentAmount;
	
	private BigDecimal disposibleIncome;
	
	private BigDecimal calculatedGarnishmentPeriodAmount;
	
	private BigDecimal garnishmentCreditAmount = BigDecimal.ZERO;
	
	private BigDecimal maximumGarnishmentPercent = BigDecimal.ZERO;
	
	private BigDecimal remainingGarnishmentAmount = BigDecimal.ZERO;
	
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

	public int getIsSymmetryNra() {
		return isSymmetryNra;
	}

	public void setIsSymmetryNra(int isSymmetryNra) {
		this.isSymmetryNra = isSymmetryNra;
	}

	public Long getPaySheetId() {
		return paySheetId;
	}

	public void setPaySheetId(Long paySheetId) {
		this.paySheetId = paySheetId;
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

	public Integer getEorEmployeeGarnishmentId() {
		return eorEmployeeGarnishmentId;
	}

	public void setEorEmployeeGarnishmentId(Integer eorEmployeeGarnishmentId) {
		this.eorEmployeeGarnishmentId = eorEmployeeGarnishmentId;
	}

	public int getPriority() {
		return priority;
	}

	public void setPriority(int priority) {
		this.priority = priority;
	}

	public String getGarnishmentType() {
		return garnishmentType;
	}

	public void setGarnishmentType(String garnishmentType) {
		this.garnishmentType = garnishmentType;
	}

	public String getGarnIdentifier() {
		return garnIdentifier;
	}

	public void setGarnIdentifier(String garnIdentifier) {
		this.garnIdentifier = garnIdentifier;
	}

	public BigDecimal getPayPeriodAmount() {
		return payPeriodAmount;
	}

	public void setPayPeriodAmount(BigDecimal payPeriodAmount) {
		this.payPeriodAmount = payPeriodAmount;
	}

	public BigDecimal getAmountDue() {
		return amountDue;
	}

	public void setAmountDue(BigDecimal amountDue) {
		this.amountDue = amountDue;
	}

	public BigDecimal getPayPeriodExemptAmount() {
		return payPeriodExemptAmount;
	}

	public void setPayPeriodExemptAmount(BigDecimal payPeriodExemptAmount) {
		this.payPeriodExemptAmount = payPeriodExemptAmount;
	}

	public String getPayCycle() {
		return payCycle;
	}

	public void setPayCycle(String payCycle) {
		this.payCycle = payCycle;
	}

	public BigDecimal getFinalAmount() {
		return finalAmount;
	}

	public void setFinalAmount(BigDecimal finalAmount) {
		this.finalAmount = finalAmount;
	}

	public String getState() {
		return state;
	}

	public void setState(String state) {
		this.state = state;
	}

	public BigDecimal getCcpaMax() {
		return ccpaMax;
	}

	public void setCcpaMax(BigDecimal ccpaMax) {
		this.ccpaMax = ccpaMax;
	}

	public BigDecimal getExemptPct() {
		return exemptPct;
	}

	public void setExemptPct(BigDecimal exemptPct) {
		this.exemptPct = exemptPct;
	}

	public BigDecimal getInitialAmountt() {
		return initialAmountt;
	}

	public void setInitialAmountt(BigDecimal initialAmountt) {
		this.initialAmountt = initialAmountt;
	}

	public String getMultipleOrders() {
		return multipleOrders;
	}

	public void setMultipleOrders(String multipleOrders) {
		this.multipleOrders = multipleOrders;
	}

	public BigDecimal getLumpSumAmount() {
		return lumpSumAmount;
	}

	public void setLumpSumAmount(BigDecimal lumpSumAmount) {
		this.lumpSumAmount = lumpSumAmount;
	}

	public int getIsExcludeS125() {
		return isExcludeS125;
	}

	public void setIsExcludeS125(int isExcludeS125) {
		this.isExcludeS125 = isExcludeS125;
	}

	public int getIsExclude401K() {
		return isExclude401K;
	}

	public void setIsExclude401K(int isExclude401K) {
		this.isExclude401K = isExclude401K;
	}

	public BigDecimal getMaxPeriodPct() {
		return maxPeriodPct;
	}

	public void setMaxPeriodPct(BigDecimal maxPeriodPct) {
		this.maxPeriodPct = maxPeriodPct;
	}

	public BigDecimal getMaxOrderPct() {
		return maxOrderPct;
	}

	public void setMaxOrderPct(BigDecimal maxOrderPct) {
		this.maxOrderPct = maxOrderPct;
	}

	public BigDecimal getMinWageMultiplier() {
		return minWageMultiplier;
	}

	public void setMinWageMultiplier(BigDecimal minWageMultiplier) {
		this.minWageMultiplier = minWageMultiplier;
	}

	public BigDecimal getCreditAmount() {
		return creditAmount;
	}

	public void setCreditAmount(BigDecimal creditAmount) {
		this.creditAmount = creditAmount;
	}

	public String getCreditGarnishmentType() {
		return creditGarnishmentType;
	}

	public void setCreditGarnishmentType(String creditGarnishmentType) {
		this.creditGarnishmentType = creditGarnishmentType;
	}

	public BigDecimal getFedMinWage() {
		return fedMinWage;
	}

	public void setFedMinWage(BigDecimal fedMinWage) {
		this.fedMinWage = fedMinWage;
	}

	public BigDecimal getNetAmount() {
		return netAmount;
	}

	public void setNetAmount(BigDecimal netAmount) {
		this.netAmount = netAmount;
	}

	public BigDecimal getYtdGarnishmentAmount() {
		return ytdGarnishmentAmount;
	}

	public void setYtdGarnishmentAmount(BigDecimal ytdGarnishmentAmount) {
		this.ytdGarnishmentAmount = ytdGarnishmentAmount;
	}

	public BigDecimal getDisposibleIncome() {
		return disposibleIncome;
	}

	public void setDisposibleIncome(BigDecimal disposibleIncome) {
		this.disposibleIncome = disposibleIncome;
	}

	public String getReceived668D() {
		return received668D;
	}

	public void setReceived668D(String received668d) {
		received668D = received668d;
	}

	public BigDecimal getGarnishmentCreditAmount() {
		return garnishmentCreditAmount;
	}

	public void setGarnishmentCreditAmount(BigDecimal garnishmentCreditAmount) {
		this.garnishmentCreditAmount = garnishmentCreditAmount;
	}

	public int getGarnishmentTypeId() {
		return garnishmentTypeId;
	}

	public void setGarnishmentTypeId(int garnishmentTypeId) {
		this.garnishmentTypeId = garnishmentTypeId;
	}

	public BigDecimal getMaximumGarnishmentPercent() {
		return maximumGarnishmentPercent;
	}

	public void setMaximumGarnishmentPercent(BigDecimal maximumGarnishmentPercent) {
		this.maximumGarnishmentPercent = maximumGarnishmentPercent;
	}

	public BigDecimal getRemainingGarnishmentAmount() {
		return remainingGarnishmentAmount;
	}

	public void setRemainingGarnishmentAmount(BigDecimal remainingGarnishmentAmount) {
		this.remainingGarnishmentAmount = remainingGarnishmentAmount;
	}

	public BigDecimal getCalculatedGarnishmentPeriodAmount() {
		return calculatedGarnishmentPeriodAmount;
	}

	public void setCalculatedGarnishmentPeriodAmount(BigDecimal calculatedGarnishmentPeriodAmount) {
		this.calculatedGarnishmentPeriodAmount = calculatedGarnishmentPeriodAmount;
	}

}
