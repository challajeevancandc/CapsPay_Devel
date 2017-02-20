package com.capspay.dto.eor;

import java.io.Serializable;

public class PaymentRecordUpdateDto implements Serializable {

	private static final long serialVersionUID = 8821049156627521355L;

	private Integer checkNumber;
	private int batchNumber = 0;

	public Integer getCheckNumber() {
		return checkNumber;
	}

	public void setCheckNumber(Integer checkNumber) {
		this.checkNumber = checkNumber;
	}

	public int getBatchNumber() {
		return batchNumber;
	}

	public void setBatchNumber(int batchNumber) {
		this.batchNumber = batchNumber;
	}

}
