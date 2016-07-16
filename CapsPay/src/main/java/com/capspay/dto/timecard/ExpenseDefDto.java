package com.capspay.dto.timecard;

import java.io.Serializable;
import java.math.BigDecimal;

public class ExpenseDefDto implements Serializable {

	private static final long serialVersionUID = 3116911978981986177L;

	private String expenseCode;
	private BigDecimal units;
	private BigDecimal value = BigDecimal.ZERO;

	public String getExpenseCode() {
		return expenseCode;
	}

	public void setExpenseCode(String expenseCode) {
		this.expenseCode = expenseCode;
	}

	public BigDecimal getUnits() {
		return units;
	}

	public void setUnits(BigDecimal units) {
		this.units = units;
	}

	public BigDecimal getValue() {
		return value;
	}

	public void setValue(BigDecimal value) {
		this.value = value;
	}

}
