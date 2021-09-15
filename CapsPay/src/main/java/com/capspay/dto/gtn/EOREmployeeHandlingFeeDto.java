package com.capspay.dto.gtn;

import java.io.Serializable;
import java.math.BigDecimal;

public class EOREmployeeHandlingFeeDto implements Serializable {

	private static final long serialVersionUID = 1L;
	
	private long eorEmployeeId;
	private BigDecimal amount = BigDecimal.ZERO;
	
	public long getEorEmployeeId() {
		return eorEmployeeId;
	}
	public void setEorEmployeeId(long eorEmployeeId) {
		this.eorEmployeeId = eorEmployeeId;
	}
	public BigDecimal getAmount() {
		return amount;
	}
	public void setAmount(BigDecimal amount) {
		this.amount = amount;
	}
	
}