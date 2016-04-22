package com.capspay.dto.gtn;

import java.io.Serializable;
import java.math.BigDecimal;

public class GtnFcrData implements Serializable {

	private static final long serialVersionUID = -933257052123405428L;

	private BigDecimal rateFCR = BigDecimal.ZERO;
	private String state;

	public BigDecimal getRateFCR() {
		return rateFCR;
	}

	public void setRateFCR(BigDecimal rateFCR) {
		this.rateFCR = rateFCR;
	}

	public String getState() {
		return state;
	}

	public void setState(String state) {
		this.state = state;
	}

}
