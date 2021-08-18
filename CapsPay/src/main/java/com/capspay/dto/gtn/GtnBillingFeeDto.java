package com.capspay.dto.gtn;

import java.io.Serializable;
import java.math.BigDecimal;

public class GtnBillingFeeDto implements Serializable {

	private static final long serialVersionUID = -8391202024164617261L;

	private Integer feeTypeId;
	private String country;
	private String state;
	private BigDecimal amount;
	private BigDecimal amountBilledOn; // calculatedOn
	private Integer wcCodeId;
	private Integer eorEmployeeId;
	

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

	public Integer getWcCodeId() {
		return wcCodeId;
	}

	public void setWcCodeId(Integer wcCodeId) {
		this.wcCodeId = wcCodeId;
	}

	public Integer getEorEmployeeId() {
		return eorEmployeeId;
	}

	public void setEorEmployeeId(Integer eorEmployeeId) {
		this.eorEmployeeId = eorEmployeeId;
	}

}
