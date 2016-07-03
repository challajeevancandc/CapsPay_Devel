package com.capspay.dto.gtn;

import java.io.Serializable;
import java.math.BigDecimal;

public class MtdLocalTaxLimitData implements Serializable {

	private static final long serialVersionUID = -5487377256724840768L;

	private String optTaxType;
	private String optTaxDescription;
	private String cityTaxType;
	private String cityTaxDescription;
	private BigDecimal taxLimit;
	private BigDecimal cityTaxAmount;

	public String getOptTaxType() {
		return optTaxType;
	}

	public void setOptTaxType(String optTaxType) {
		this.optTaxType = optTaxType;
	}

	public String getOptTaxDescription() {
		return optTaxDescription;
	}

	public void setOptTaxDescription(String optTaxDescription) {
		this.optTaxDescription = optTaxDescription;
	}

	public String getCityTaxType() {
		return cityTaxType;
	}

	public void setCityTaxType(String cityTaxType) {
		this.cityTaxType = cityTaxType;
	}

	public String getCityTaxDescription() {
		return cityTaxDescription;
	}

	public void setCityTaxDescription(String cityTaxDescription) {
		this.cityTaxDescription = cityTaxDescription;
	}

	public BigDecimal getTaxLimit() {
		return taxLimit;
	}

	public void setTaxLimit(BigDecimal taxLimit) {
		this.taxLimit = taxLimit;
	}

	public BigDecimal getCityTaxAmount() {
		return cityTaxAmount;
	}

	public void setCityTaxAmount(BigDecimal cityTaxAmount) {
		this.cityTaxAmount = cityTaxAmount;
	}

}
