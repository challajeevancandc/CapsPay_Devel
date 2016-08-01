package com.capspay.dto.gtn;

import java.io.Serializable;
import java.math.BigDecimal;

public class GtnPsPaymentDto implements Serializable {

	private static final long serialVersionUID = 1L;

	private Long paySheetId;

	private Long psPaymentId;

	private BigDecimal amount;

	public Long getPaySheetId() {
		return paySheetId;
	}

	public void setPaySheetId(Long paySheetId) {
		this.paySheetId = paySheetId;
	}

	public Long getPsPaymentId() {
		return psPaymentId;
	}

	public void setPsPaymentId(Long psPaymentId) {
		this.psPaymentId = psPaymentId;
	}

	public BigDecimal getAmount() {
		return amount;
	}

	public void setAmount(BigDecimal amount) {
		this.amount = amount;
	}

}
