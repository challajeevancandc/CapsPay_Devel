package com.capspay.dto.gtn;

import java.io.Serializable;
import java.math.BigDecimal;

public class WorkCompensationDto implements Serializable {

	private static final long serialVersionUID = 4663704170502321191L;

	private Integer wcCodeId;
	private String country;
	private String state;
	private BigDecimal amount;
	private BigDecimal calculatedOn;

	public Integer getWcCodeId() {
		return wcCodeId;
	}

	public void setWcCodeId(Integer wcCodeId) {
		this.wcCodeId = wcCodeId;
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

	public BigDecimal getCalculatedOn() {
		return calculatedOn;
	}

	public void setCalculatedOn(BigDecimal calculatedOn) {
		this.calculatedOn = calculatedOn;
	}
 
}
