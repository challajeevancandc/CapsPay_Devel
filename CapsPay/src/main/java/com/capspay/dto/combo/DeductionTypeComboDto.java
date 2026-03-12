package com.capspay.dto.combo;

import java.io.Serializable;
import java.math.BigDecimal;

public class DeductionTypeComboDto implements Serializable {

	private static final long serialVersionUID = 7047424525215603891L;

	private Integer deductionTypeId;
	private String deductionType;
	private String description;
	private String deductionTypeDescription;
	private Integer isBillableDeduction;
	private String calculateBy;
	private String calculateOn;
	private BigDecimal calculateRate;
	private String payableAccount;
	private BigDecimal capLifeTimeAmount = BigDecimal.ZERO;
	private BigDecimal capYtdAmount = BigDecimal.ZERO;
	private BigDecimal capWorkPeriodAmount = BigDecimal.ZERO;
	private BigDecimal capMonthAmount = BigDecimal.ZERO;
	private BigDecimal capCheckAmount = BigDecimal.ZERO;
	private Integer isUnionDeduction;
	private Integer isAllowForBatch;
	private Integer isAllowForTc;
	private Integer isDgaEmployeePension;
	private Integer isRestrictToClient;
	private Integer is401K;
	private Integer isRecoup;
	private String w2Code;
	private Integer isPreTax;
	private Integer symmetryTaxId;

	public Integer getDeductionTypeId() {
		return deductionTypeId;
	}

	public void setDeductionTypeId(Integer deductionTypeId) {
		this.deductionTypeId = deductionTypeId;
	}

	public String getDeductionType() {
		return deductionType;
	}

	public void setDeductionType(String deductionType) {
		this.deductionType = deductionType;
	}

	public String getDescription() {
		return description;
	}

	public void setDescription(String description) {
		this.description = description;
	}

	public Integer getIsBillableDeduction() {
		return isBillableDeduction;
	}

	public void setIsBillableDeduction(Integer isBillableDeduction) {
		this.isBillableDeduction = isBillableDeduction;
	}

	public String getDeductionTypeDescription() {
		return deductionTypeDescription;
	}

	public void setDeductionTypeDescription(String deductionTypeDescription) {
		this.deductionTypeDescription = deductionTypeDescription;
	}

	public String getCalculateBy() {
		return calculateBy;
	}

	public void setCalculateBy(String calculateBy) {
		this.calculateBy = calculateBy;
	}

	public String getCalculateOn() {
		return calculateOn;
	}

	public void setCalculateOn(String calculateOn) {
		this.calculateOn = calculateOn;
	}

	public BigDecimal getCalculateRate() {
		return calculateRate;
	}

	public void setCalculateRate(BigDecimal calculateRate) {
		this.calculateRate = calculateRate;
	}

	public String getPayableAccount() {
		return payableAccount;
	}

	public void setPayableAccount(String payableAccount) {
		this.payableAccount = payableAccount;
	}

	public BigDecimal getCapLifeTimeAmount() {
		return capLifeTimeAmount;
	}

	public void setCapLifeTimeAmount(BigDecimal capLifeTimeAmount) {
		this.capLifeTimeAmount = capLifeTimeAmount;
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

	public Integer getIsUnionDeduction() {
		return isUnionDeduction;
	}

	public void setIsUnionDeduction(Integer isUnionDeduction) {
		this.isUnionDeduction = isUnionDeduction;
	}

	public Integer getIsAllowForBatch() {
		return isAllowForBatch;
	}

	public void setIsAllowForBatch(Integer isAllowForBatch) {
		this.isAllowForBatch = isAllowForBatch;
	}

	public Integer getIsAllowForTc() {
		return isAllowForTc;
	}

	public void setIsAllowForTc(Integer isAllowForTc) {
		this.isAllowForTc = isAllowForTc;
	}

	public Integer getIsDgaEmployeePension() {
		return isDgaEmployeePension;
	}

	public void setIsDgaEmployeePension(Integer isDgaEmployeePension) {
		this.isDgaEmployeePension = isDgaEmployeePension;
	}

	public Integer getIsRestrictToClient() {
		return isRestrictToClient;
	}

	public void setIsRestrictToClient(Integer isRestrictToClient) {
		this.isRestrictToClient = isRestrictToClient;
	}

	public Integer getIs401K() {
		return is401K;
	}

	public void setIs401K(Integer is401k) {
		is401K = is401k;
	}

	public Integer getIsRecoup() {
		return isRecoup;
	}

	public void setIsRecoup(Integer isRecoup) {
		this.isRecoup = isRecoup;
	}

	public String getW2Code() {
		return w2Code;
	}

	public void setW2Code(String w2Code) {
		this.w2Code = w2Code;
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

}
