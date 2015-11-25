package com.capspay.dto.common;

import java.io.Serializable;

public class SystemSecurityQuestionDto implements Serializable {

	private static final long serialVersionUID = -7371964295702988507L;

	private Integer securityQuestionId;
	private String securityQuestion;

	public Integer getSecurityQuestionId() {
		return securityQuestionId;
	}

	public void setSecurityQuestionId(Integer securityQuestionId) {
		this.securityQuestionId = securityQuestionId;
	}

	public String getSecurityQuestion() {
		return securityQuestion;
	}

	public void setSecurityQuestion(String securityQuestion) {
		this.securityQuestion = securityQuestion;
	}

}
