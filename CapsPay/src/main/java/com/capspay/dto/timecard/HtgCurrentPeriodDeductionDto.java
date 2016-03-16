package com.capspay.dto.timecard;

import java.io.Serializable;
import java.math.BigDecimal;

public class HtgCurrentPeriodDeductionDto implements Serializable {

	private static final long serialVersionUID = 7529151994952937294L;

	private BigDecimal deductionAmount;
	private BigDecimal amountCalculatedOn;

	public BigDecimal getDeductionAmount() {
		return deductionAmount;
	}

	public void setDeductionAmount(BigDecimal deductionAmount) {
		this.deductionAmount = deductionAmount;
	}

	public BigDecimal getAmountCalculatedOn() {
		return amountCalculatedOn;
	}

	public void setAmountCalculatedOn(BigDecimal amountCalculatedOn) {
		this.amountCalculatedOn = amountCalculatedOn;
	}

}
