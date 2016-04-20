package com.capspay.dto.gtn;

import java.io.Serializable;
import java.math.BigDecimal;

public class GtnBillingFeeYtdDto implements Serializable {

	private static final long serialVersionUID = 7546720202027233036L;

	private Integer feeTypeId;
	private String country;
	private String state;
	private BigDecimal amount;
	private BigDecimal amountBilledOn;

	public Integer getFeeTypeId() {
		return feeTypeId;
	}

	public void setFeeTypeId(Integer feeTypeId) {
		this.feeTypeId = feeTypeId;
	}

	public String getCountry() {
		return country;
	}

	public void setCountry(String country) {
		this.country = country;
	}

	public String getState() {
		return state;
	}

	public void setState(String state) {
		this.state = state;
	}

	public BigDecimal getAmount() {
		return amount;
	}

	public void setAmount(BigDecimal amount) {
		this.amount = amount;
	}

	public BigDecimal getAmountBilledOn() {
		return amountBilledOn;
	}

	public void setAmountBilledOn(BigDecimal amountBilledOn) {
		this.amountBilledOn = amountBilledOn;
	}

}
