package com.capspay.dto.inquiry;

import java.io.Serializable;
import java.math.BigDecimal;

public class PayrollHistoryLocalDto implements Serializable {

	private static final long serialVersionUID = -6147073443748231598L;

	private String localCode;
	private BigDecimal localGross;
	private BigDecimal localWh;

	public String getLocalCode() {
		return localCode;
	}

	public void setLocalCode(String localCode) {
		this.localCode = localCode;
	}

	public BigDecimal getLocalGross() {
		return localGross;
	}

	public void setLocalGross(BigDecimal localGross) {
		this.localGross = localGross;
	}

	public BigDecimal getLocalWh() {
		return localWh;
	}

	public void setLocalWh(BigDecimal localWh) {
		this.localWh = localWh;
	}

}
