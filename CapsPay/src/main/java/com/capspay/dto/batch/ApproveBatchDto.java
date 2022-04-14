package com.capspay.dto.batch;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.Date;

public class ApproveBatchDto implements Serializable {

	private static final long serialVersionUID = 1117868337758445900L;

	private String error_message;
	private Integer isWarning;
	
	public String getError_message() {
		return error_message;
	}
	public void setError_message(String error_message) {
		this.error_message = error_message;
	}
	public Integer getIsWarning() {
		return isWarning;
	}
	public void setIsWarning(Integer isWarning) {
		this.isWarning = isWarning;
	}
	
}
