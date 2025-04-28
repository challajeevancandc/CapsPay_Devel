package com.capspay.dto.gtn;

import java.io.Serializable;
import java.math.BigDecimal;

public class GtnFcrBCRData implements Serializable {

	private static final long serialVersionUID = -933257052123405428L;

	private BigDecimal rateFcrBCR = BigDecimal.ZERO;
	private String state;

	public BigDecimal getRateFcrBCR() {
		return rateFcrBCR;
	}

	public void setRateFcrBCR(BigDecimal rateFcrBCR) {
		this.rateFcrBCR = rateFcrBCR;
	}

	public String getState() {
		return state;
	}

	public void setState(String state) {
		this.state = state;
	}

}
