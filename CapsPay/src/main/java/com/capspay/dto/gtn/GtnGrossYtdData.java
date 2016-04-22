package com.capspay.dto.gtn;

import java.io.Serializable;
import java.math.BigDecimal;

public class GtnGrossYtdData implements Serializable {

	private static final long serialVersionUID = 1L;
	
	private String taxCode;
	
	private BigDecimal taxes = BigDecimal.ZERO;
	
	private BigDecimal taxable = BigDecimal.ZERO;
	
	private BigDecimal taxableSupplemental = BigDecimal.ZERO;
	
	private BigDecimal calculatedOn = BigDecimal.ZERO;

	public String getTaxCode() {
		return taxCode;
	}

	public void setTaxCode(String taxCode) {
		this.taxCode = taxCode;
	}

	public BigDecimal getTaxes() {
		return taxes;
	}

	public void setTaxes(BigDecimal taxes) {
		this.taxes = taxes;
	}

	public BigDecimal getTaxable() {
		return taxable;
	}

	public void setTaxable(BigDecimal taxable) {
		this.taxable = taxable;
	}

	public BigDecimal getTaxableSupplemental() {
		return taxableSupplemental;
	}

	public void setTaxableSupplemental(BigDecimal taxableSupplemental) {
		this.taxableSupplemental = taxableSupplemental;
	}

	public BigDecimal getCalculatedOn() {
		return calculatedOn;
	}

	public void setCalculatedOn(BigDecimal calculatedOn) {
		this.calculatedOn = calculatedOn;
	}

}
