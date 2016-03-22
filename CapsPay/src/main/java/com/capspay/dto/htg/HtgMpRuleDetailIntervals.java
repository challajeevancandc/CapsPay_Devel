package com.capspay.dto.htg;

import java.io.Serializable;
import java.math.BigDecimal;

public class HtgMpRuleDetailIntervals implements Serializable {

	private static final long serialVersionUID = -8621305090481281865L;

	private String intervalCode;
	private BigDecimal intervalAmount;
	private int isPayHour;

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

	public int getIsPayHour() {
		return isPayHour;
	}

	public void setIsPayHour(int isPayHour) {
		this.isPayHour = isPayHour;
	}

}
