package com.capspay.dto.htg;

import java.io.Serializable;
import java.math.BigDecimal;

public class HtgMpRuleDetailIntervals implements Serializable {

	private static final long serialVersionUID = -8621305090481281865L;

	private String intervalCode;
	private BigDecimal intervalAmount;

	public String getIntervalCode() {
		return intervalCode;
	}

	public void setIntervalCode(String intervalCode) {
		this.intervalCode = intervalCode;
	}

	public BigDecimal getIntervalAmount() {
		return intervalAmount;
	}

	public void setIntervalAmount(BigDecimal intervalAmount) {
		this.intervalAmount = intervalAmount;
	}

}
