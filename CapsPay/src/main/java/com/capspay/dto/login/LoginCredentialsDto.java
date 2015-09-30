package com.capspay.dto.login;

import java.io.Serializable;

public class LoginCredentialsDto implements Serializable {

	private static final long serialVersionUID = 650186238810607302L;

	private String userId;

	private String password;

	public String getUserId() {
		return userId;
	}

	public void setUserId(String userId) {
		this.userId = userId;
	}

	public String getPassword() {
		return password;
	}

	public void setPassword(String password) {
		this.password = password;
	}

}
