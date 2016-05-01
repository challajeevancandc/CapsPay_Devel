package com.capspay.dto.gtn;

import java.io.Serializable;
import java.math.BigDecimal;

public class GtnSutaRateDto implements Serializable {

	private static final long serialVersionUID = 6790421607643204792L;

	private BigDecimal rate;
	private String stateCode;
	private String stateNum;

	public BigDecimal getRate() {
		return rate;
	}

	public void setRate(BigDecimal rate) {
		this.rate = rate;
	}

	public String getStateCode() {
		return stateCode;
	}

	public void setStateCode(String stateCode) {
		this.stateCode = stateCode;
	}

	public String getStateNum() {
		return stateNum;
	}

	public void setStateNum(String stateNum) {
		this.stateNum = stateNum;
	}

}
