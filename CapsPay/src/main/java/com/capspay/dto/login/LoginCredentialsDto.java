package com.capspay.dto.login;

import java.io.Serializable;

import com.fasterxml.jackson.annotation.JsonProperty;

public class LoginCredentialsDto implements Serializable {

	private static final long serialVersionUID = 650186238810607302L;

	private String userId;
	@JsonProperty("password") 
	private String pwrd;
	private String generatedToken;

	public String getUserId() {
		return userId;
	}

	public void setUserId(String userId) {
		this.userId = userId;
	}

	public String getPwrd() {
		return pwrd;
	}

	public void setPwrd(String pwrd) {
		this.pwrd = pwrd;
	}

	public String getGeneratedToken() {
		return generatedToken;
	}

	public void setGeneratedToken(String generatedToken) {
		this.generatedToken = generatedToken;
	}

}
