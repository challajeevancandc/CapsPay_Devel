package com.capspay.dto.inquiry;

import java.io.Serializable;
import java.math.BigDecimal;

public class PayrollHistoryDeductionsDto implements Serializable {

	private static final long serialVersionUID = 1L;

	private String deductionCode;
	private String shortDescription;
	private String type;
	private BigDecimal amount;
	private BigDecimal total;
	private BigDecimal minimumYtdGross;
	private BigDecimal maximumYtdGross;
	private BigDecimal deductionLimit;
	private BigDecimal maximumCheckDeduction;
	private String vendorNumber;

	
	public String getDeductionCode() {
		return deductionCode;
	}

	public void setDeductionCode(String deductionCode) {
		this.deductionCode = deductionCode;
	}

	public String getShortDescription() {
		return shortDescription;
	}

	public void setShortDescription(String shortDescription) {
		this.shortDescription = shortDescription;
	}

	public String getType() {
		return type;
	}

	public void setType(String type) {
		this.type = type;
	}

	public BigDecimal getAmount() {
		return amount;
	}

	public void setAmount(BigDecimal amount) {
		this.amount = amount;
	}

	public BigDecimal getTotal() {
		return total;
	}

	public void setTotal(BigDecimal total) {
		this.total = total;
	}

	public BigDecimal getMinimumYtdGross() {
		return minimumYtdGross;
	}

	public void setMinimumYtdGross(BigDecimal minimumYtdGross) {
		this.minimumYtdGross = minimumYtdGross;
	}

	public BigDecimal getMaximumYtdGross() {
		return maximumYtdGross;
	}

	public void setMaximumYtdGross(BigDecimal maximumYtdGross) {
		this.maximumYtdGross = maximumYtdGross;
	}

	public BigDecimal getDeductionLimit() {
		return deductionLimit;
	}

	public void setDeductionLimit(BigDecimal deductionLimit) {
		this.deductionLimit = deductionLimit;
	}

	public BigDecimal getMaximumCheckDeduction() {
		return maximumCheckDeduction;
	}

	public void setMaximumCheckDeduction(BigDecimal maximumCheckDeduction) {
		this.maximumCheckDeduction = maximumCheckDeduction;
	}

	public String getVendorNumber() {
		return vendorNumber;
	}

	public void setVendorNumber(String vendorNumber) {
		this.vendorNumber = vendorNumber;
	}

}
