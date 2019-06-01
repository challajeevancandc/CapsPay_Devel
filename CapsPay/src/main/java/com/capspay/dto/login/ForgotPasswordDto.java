package com.capspay.dto.login;

import java.io.Serializable;

public class ForgotPasswordDto implements Serializable {

	private static final long serialVersionUID = -5885523277514119160L;

	private Integer securityQuestionId;
	private String securityQuestion;
	private String securityAnswer;
	private String userId;
	private Integer isOktaExternal = 0;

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

	public String getSecurityAnswer() {
		return securityAnswer;
	}

	public void setSecurityAnswer(String securityAnswer) {
		this.securityAnswer = securityAnswer;
	}

	public String getUserId() {
		return userId;
	}

	public void setUserId(String userId) {
		this.userId = userId;
	}

	public Integer getIsOktaExternal() {
		return isOktaExternal;
	}

	public void setIsOktaExternal(Integer isOktaExternal) {
		this.isOktaExternal = isOktaExternal;
	}	

}
