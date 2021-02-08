package com.capspay.dto.login;

import java.io.Serializable;

public class ResetPasswordStrDto implements Serializable {

	private static final long serialVersionUID = 5653391116706829425L;

	private String userId;
	private String currentPwrd;
	private String newPwrd;
	private String confirmNewPwrd;

	private String isChangePwrd;
	private String isChangeSecurityQuestions;

	private String securityQuestionId1;
	private String securityQuestionId2;
	private String securityQuestionId3;

	private String securityAnswer1;
	private String securityAnswer2;
	private String securityAnswer3;

	private String errorMessage;

	public String getUserId() {
		return userId;
	}

	public void setUserId(String userId) {
		this.userId = userId;
	}
	public String getCurrentPwrd() {
		return currentPwrd;
	}

	public void setCurrentPwrd(String currentPwrd) {
		this.currentPwrd = currentPwrd;
	}

	public String getNewPwrd() {
		return newPwrd;
	}

	public void setNewPwrd(String newPwrd) {
		this.newPwrd = newPwrd;
	}

	public String getConfirmNewPwrd() {
		return confirmNewPwrd;
	}

	public void setConfirmNewPwrd(String confirmNewPwrd) {
		this.confirmNewPwrd = confirmNewPwrd;
	}

	public String getIsChangePwrd() {
		return isChangePwrd;
	}

	public void setIsChangePwrd(String isChangePwrd) {
		this.isChangePwrd = isChangePwrd;
	}

	public String getIsChangeSecurityQuestions() {
		return isChangeSecurityQuestions;
	}

	public void setIsChangeSecurityQuestions(String isChangeSecurityQuestions) {
		this.isChangeSecurityQuestions = isChangeSecurityQuestions;
	}

	public String getSecurityQuestionId1() {
		return securityQuestionId1;
	}

	public void setSecurityQuestionId1(String securityQuestionId1) {
		this.securityQuestionId1 = securityQuestionId1;
	}

	public String getSecurityQuestionId2() {
		return securityQuestionId2;
	}

	public void setSecurityQuestionId2(String securityQuestionId2) {
		this.securityQuestionId2 = securityQuestionId2;
	}

	public String getSecurityQuestionId3() {
		return securityQuestionId3;
	}

	public void setSecurityQuestionId3(String securityQuestionId3) {
		this.securityQuestionId3 = securityQuestionId3;
	}

	public String getSecurityAnswer1() {
		return securityAnswer1;
	}

	public void setSecurityAnswer1(String securityAnswer1) {
		this.securityAnswer1 = securityAnswer1;
	}

	public String getSecurityAnswer2() {
		return securityAnswer2;
	}

	public void setSecurityAnswer2(String securityAnswer2) {
		this.securityAnswer2 = securityAnswer2;
	}

	public String getSecurityAnswer3() {
		return securityAnswer3;
	}

	public void setSecurityAnswer3(String securityAnswer3) {
		this.securityAnswer3 = securityAnswer3;
	}

	public String getErrorMessage() {
		return errorMessage;
	}

	public void setErrorMessage(String errorMessage) {
		this.errorMessage = errorMessage;
	}



}
