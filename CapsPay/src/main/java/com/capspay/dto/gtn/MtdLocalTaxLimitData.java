package com.capspay.dto.gtn;

import java.io.Serializable;
import java.math.BigDecimal;

public class MtdLocalTaxLimitData implements Serializable {

	private static final long serialVersionUID = -5487377256724840768L;

	private String localTaxCode;
	private String localTaxDescription;
	private BigDecimal taxLimit;
	private String cityTaxCode;
	private String cityTaxDescription;
	private BigDecimal cityTaxAmount;
	private BigDecimal mtdWages;

	public String getLocalTaxCode() {
		return localTaxCode;
	}

	public void setLocalTaxCode(String localTaxCode) {
		this.localTaxCode = localTaxCode;
	}

	public String getLocalTaxDescription() {
		return localTaxDescription;
	}

	public void setLocalTaxDescription(String localTaxDescription) {
		this.localTaxDescription = localTaxDescription;
	}

	public BigDecimal getTaxLimit() {
		return taxLimit;
	}

	public void setTaxLimit(BigDecimal taxLimit) {
		this.taxLimit = taxLimit;
	}

	public String getCityTaxCode() {
		return cityTaxCode;
	}

	public void setCityTaxCode(String cityTaxCode) {
		this.cityTaxCode = cityTaxCode;
	}

	public String getCityTaxDescription() {
		return cityTaxDescription;
	}

	public void setCityTaxDescription(String cityTaxDescription) {
		this.cityTaxDescription = cityTaxDescription;
	}

	public BigDecimal getCityTaxAmount() {
		return cityTaxAmount;
	}

	public void setCityTaxAmount(BigDecimal cityTaxAmount) {
		this.cityTaxAmount = cityTaxAmount;
	}

	public BigDecimal getMtdWages() {
		return mtdWages;
	}

	public void setMtdWages(BigDecimal mtdWages) {
		this.mtdWages = mtdWages;
	}

}
