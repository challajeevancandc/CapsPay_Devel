package com.capspay.dto.combo;

import java.io.Serializable;

public class UserNameComboDto implements Serializable {

	private static final long serialVersionUID = 4673075307638880467L;

	private Integer securityUserId;
	private String securityUserName;

	public Integer getSecurityUserId() {
		return securityUserId;
	}

	public void setSecurityUserId(Integer securityUserId) {
		this.securityUserId = securityUserId;
	}

	public String getSecurityUserName() {
		return securityUserName;
	}

	public void setSecurityUserName(String securityUserName) {
		this.securityUserName = securityUserName;
	}

}