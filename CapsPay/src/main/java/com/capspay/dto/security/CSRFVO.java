package com.capspay.dto.security;

import java.io.Serializable;

public class CSRFVO implements Serializable {
	/**
	 * 
	 */
	private static final long serialVersionUID = 1L;

	private String token;
	
	private String headerName;

	public String getToken() {
		return token;
	}

	public void setToken(String token) {
		this.token = token;
	}

	public String getHeaderName() {
		return headerName;
	}

	public void setHeaderName(String headerName) {
		this.headerName = headerName;
	}
	
	
}
