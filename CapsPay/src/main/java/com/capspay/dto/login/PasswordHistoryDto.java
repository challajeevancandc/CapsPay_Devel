package com.capspay.dto.login;

import java.io.Serializable;

public class PasswordHistoryDto implements Serializable {

	private static final long serialVersionUID = -4474593848872649287L;

	private String pwrdHash;
	private String salt;

	public String getPwrdHash() {
		return pwrdHash;
	}

	public void setPwrdHash(String pwrdHash) {
		this.pwrdHash = pwrdHash;
	}

	public String getSalt() {
		return salt;
	}

	public void setSalt(String salt) {
		this.salt = salt;
	}

}
