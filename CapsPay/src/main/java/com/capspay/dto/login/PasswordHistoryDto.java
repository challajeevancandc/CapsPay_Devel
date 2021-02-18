package com.capspay.dto.login;

import java.io.Serializable;

public class PasswordHistoryDto implements Serializable {

	private static final long serialVersionUID = -4474593848872649287L;

	private String passwordHash;
	private String salt;

	public String getPasswordHash() {
		return passwordHash;
	}

	public void setPasswordHash(String passwordHash) {
		this.passwordHash = passwordHash;
	}

	public String getSalt() {
		return salt;
	}

	public void setSalt(String salt) {
		this.salt = salt;
	}

}
