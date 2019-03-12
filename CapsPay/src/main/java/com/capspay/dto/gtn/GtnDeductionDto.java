package com.capspay.dto.gtn;

import java.io.Serializable;
import java.math.BigDecimal;

public class GtnDeductionDto implements Serializable {

	private static final long serialVersionUID = 1L;

	private Integer deductionTypeId;
	private String description;
	private com.symmetry.ste.BenefitType deductionType;
	private BigDecimal deductionAmount = BigDecimal.ZERO;
	private BigDecimal calcRate = BigDecimal.ZERO;
	private BigDecimal calculatedDeduction = BigDecimal.ZERO;
	private String calcBy;
	private String calcOn;
	private String payCycle;
	private Integer isNotTaken;
	private Integer eorEmployeeDeductionId;
	
	private String deductionClass;
	private String strdeductionType;
	private Long timecardHeaderId;
	private int isPreTax = 0;
	private String errorMessage;
	
	private String payPeriod;
	private Integer workPeriod;
	private int isLastCanadaDeduction;
	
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

	public com.symmetry.ste.BenefitType getDeductionType() {
		return deductionType;
	}

	public void setDeductionType(com.symmetry.ste.BenefitType deductionType) {
		this.deductionType = deductionType;
	}

	public BigDecimal getDeductionAmount() {
		return deductionAmount;
	}

	public void setDeductionAmount(BigDecimal deductionAmount) {
		this.deductionAmount = deductionAmount;
	}

	public BigDecimal getCalcRate() {
		return calcRate;
	}

	public void setCalcRate(BigDecimal calcRate) {
		this.calcRate = calcRate;
	}

	public BigDecimal getCalculatedDeduction() {
		return calculatedDeduction;
	}

	public void setCalculatedDeduction(BigDecimal calculatedDeduction) {
		this.calculatedDeduction = calculatedDeduction;
	}

	public String getCalcBy() {
		return calcBy;
	}

	public void setCalcBy(String calcBy) {
		this.calcBy = calcBy;
	}

	public String getCalcOn() {
		return calcOn;
	}

	public void setCalcOn(String calcOn) {
		this.calcOn = calcOn;
	}

	public String getPayCycle() {
		return payCycle;
	}

	public void setPayCycle(String payCycle) {
		this.payCycle = payCycle;
	}

	public Integer getIsNotTaken() {
		return isNotTaken;
	}

	public void setIsNotTaken(Integer isNotTaken) {
		this.isNotTaken = isNotTaken;
	}

	public Integer getEorEmployeeDeductionId() {
		return eorEmployeeDeductionId;
	}

	public void setEorEmployeeDeductionId(Integer eorEmployeeDeductionId) {
		this.eorEmployeeDeductionId = eorEmployeeDeductionId;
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

	public Long getTimecardHeaderId() {
		return timecardHeaderId;
	}

	public void setTimecardHeaderId(Long timecardHeaderId) {
		this.timecardHeaderId = timecardHeaderId;
	}

	public int getIsPreTax() {
		return isPreTax;
	}

	public void setIsPreTax(int isPreTax) {
		this.isPreTax = isPreTax;
	}

	public String getPayPeriod() {
		return payPeriod;
	}

	public void setPayPeriod(String payPeriod) {
		this.payPeriod = payPeriod;
	}

	public String getErrorMessage() {
		return errorMessage;
	}

	public void setErrorMessage(String errorMessage) {
		this.errorMessage = errorMessage;
	}

	public Integer getWorkPeriod() {
		return workPeriod;
	}

	public void setWorkPeriod(Integer workPeriod) {
		this.workPeriod = workPeriod;
	}

	public int getIsLastCanadaDeduction() {
		return isLastCanadaDeduction;
	}

	public void setIsLastCanadaDeduction(int isLastCanadaDeduction) {
		this.isLastCanadaDeduction = isLastCanadaDeduction;
	}

}
