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
	
	private int isNotTaken;

	private Integer eorEmployeeDeductionId;
	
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

	public int getIsNotTaken() {
		return isNotTaken;
	}

	public void setIsNotTaken(int isNotTaken) {
		this.isNotTaken = isNotTaken;
	}

	public Integer getEorEmployeeDeductionId() {
		return eorEmployeeDeductionId;
	}

	public void setEorEmployeeDeductionId(Integer eorEmployeeDeductionId) {
		this.eorEmployeeDeductionId = eorEmployeeDeductionId;
	}

}
