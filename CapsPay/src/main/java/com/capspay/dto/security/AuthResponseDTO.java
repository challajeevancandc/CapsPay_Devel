package com.capspay.dto.security;

import java.io.Serializable;

import com.fasterxml.jackson.annotation.JsonInclude;

public class AuthResponseDTO implements Serializable {
	/**
	 * 
	 */
	private static final long serialVersionUID = 1L;
	
	private String status;
	
	private int code;
	
	private String message;
	
	@JsonInclude(JsonInclude.Include.NON_NULL)
	private Object data;

	public String getStatus() {
		return status;
	}

	public void setStatus(String status) {
		this.status = status;
	}

	public int getCode() {
		return code;
	}

	public void setCode(int code) {
		this.code = code;
	}

	public Object getData() {
		return data;
	}

	public void setData(Object data) {
		this.data = data;
	}

	public String getMessage() {
		return message;
	}

	public void setMessage(String message) {
		this.message = message;
	}
	
}
