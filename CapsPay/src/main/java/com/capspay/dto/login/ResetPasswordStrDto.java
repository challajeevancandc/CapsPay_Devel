package com.capspay.dto.login;

import java.io.Serializable;

public class ResetPasswordStrDto implements Serializable {

	private static final long serialVersionUID = 5653391116706829425L;

	private String userId;
	private String currentPassword;
	private String newPassword;
	private String confirmNewPassword;

	private String isChangePassword;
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

	public String getCurrentPassword() {
		return currentPassword;
	}

	public void setCurrentPassword(String currentPassword) {
		this.currentPassword = currentPassword;
	}

	public String getNewPassword() {
		return newPassword;
	}

	public void setNewPassword(String newPassword) {
		this.newPassword = newPassword;
	}

	public String getConfirmNewPassword() {
		return confirmNewPassword;
	}

	public void setConfirmNewPassword(String confirmNewPassword) {
		this.confirmNewPassword = confirmNewPassword;
	}

	public String getIsChangePassword() {
		return isChangePassword;
	}

	public void setIsChangePassword(String isChangePassword) {
		this.isChangePassword = isChangePassword;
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
