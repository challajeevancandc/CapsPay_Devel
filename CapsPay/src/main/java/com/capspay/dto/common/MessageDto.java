package com.capspay.dto.common;

import java.io.Serializable;

public class MessageDto implements Serializable {

	private static final long serialVersionUID = -7381255758107037510L;

	private int isError;
	private String message;

	public MessageDto() {
	}
	public MessageDto(Integer isError, String message) {
		this.isError = isError;
		this.message = message;
	}

	public int getIsError() {
		return isError;
	}

	public void setIsError(int isError) {
		this.isError = isError;
	}

	public String getMessage() {
		return message;
	}

	public void setMessage(String message) {
		this.message = message;
	}

}
