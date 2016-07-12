package com.capspay.dto.htg;

import java.io.Serializable;
import java.math.BigDecimal;

public class HtgOtPremiumMultiplierDto implements Serializable {

	private static final long serialVersionUID = 1L;

	private Integer clientId;
	private BigDecimal multiplier;
	private BigDecimal otPremiumMultiplier;
	private BigDecimal otPremiumMultiplierDec;

	public Integer getClientId() {
		return clientId;
	}

	public void setClientId(Integer clientId) {
		this.clientId = clientId;
	}

	public BigDecimal getMultiplier() {
		return multiplier;
	}

	public void setMultiplier(BigDecimal multiplier) {
		this.multiplier = multiplier;
	}

	public BigDecimal getOtPremiumMultiplier() {
		return otPremiumMultiplier;
	}

	public void setOtPremiumMultiplier(BigDecimal otPremiumMultiplier) {
		this.otPremiumMultiplier = otPremiumMultiplier;
	}

	public BigDecimal getOtPremiumMultiplierDec() {
		return otPremiumMultiplierDec;
	}

	public void setOtPremiumMultiplierDec(BigDecimal otPremiumMultiplierDec) {
		this.otPremiumMultiplierDec = otPremiumMultiplierDec;
	}

}
