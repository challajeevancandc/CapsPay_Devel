package com.capspay.dto.common;

import java.io.Serializable;

public class ErrorMessageDto implements Serializable {

	private static final long serialVersionUID = -7381255758107037510L;

	private Integer isSuccess;
	private String errorMessage;
	
	public ErrorMessageDto(Integer isSuccess, String errorMessage) {
		this.isSuccess = isSuccess;
		this.errorMessage = errorMessage;
	}

	public Integer getIsSuccess() {
		return isSuccess;
	}

	public void setIsSuccess(Integer isSuccess) {
		this.isSuccess = isSuccess;
	}

	public String getErrorMessage() {
		return errorMessage;
	}

	public void setErrorMessage(String errorMessage) {
		this.errorMessage = errorMessage;
	}

}
