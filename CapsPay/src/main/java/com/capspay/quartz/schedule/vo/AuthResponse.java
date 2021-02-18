package com.capspay.quartz.schedule.vo;

public class AuthResponse {
	private String accessToken;
	private String encryptedAccessToken;
	private Integer expireInSeconds;
	private Boolean shouldResetPassword;
	private String passwordResetCode;
	private Integer userId;
	private Boolean requiresTwoFactorVerification;
	private String twoFactorAuthProviders;
	private String twoFactorRememberClientToken;
	private String returnUrl;
	
	
	public String getAccessToken() {
		return accessToken;
	}
	public void setAccessToken(String accessToken) {
		this.accessToken = accessToken;
	}
	public String getEncryptedAccessToken() {
		return encryptedAccessToken;
	}
	public void setEncryptedAccessToken(String encryptedAccessToken) {
		this.encryptedAccessToken = encryptedAccessToken;
	}
	public Integer getExpireInSeconds() {
		return expireInSeconds;
	}
	public void setExpireInSeconds(Integer expireInSeconds) {
		this.expireInSeconds = expireInSeconds;
	}
	public Boolean getShouldResetPassword() {
		return shouldResetPassword;
	}
	public void setShouldResetPassword(Boolean shouldResetPassword) {
		this.shouldResetPassword = shouldResetPassword;
	}
	public String getPasswordResetCode() {
		return passwordResetCode;
	}
	public void setPasswordResetCode(String passwordResetCode) {
		this.passwordResetCode = passwordResetCode;
	}
	public Integer getUserId() {
		return userId;
	}
	public void setUserId(Integer userId) {
		this.userId = userId;
	}
	public Boolean getRequiresTwoFactorVerification() {
		return requiresTwoFactorVerification;
	}
	public void setRequiresTwoFactorVerification(Boolean requiresTwoFactorVerification) {
		this.requiresTwoFactorVerification = requiresTwoFactorVerification;
	}
	public String getTwoFactorAuthProviders() {
		return twoFactorAuthProviders;
	}
	public void setTwoFactorAuthProviders(String twoFactorAuthProviders) {
		this.twoFactorAuthProviders = twoFactorAuthProviders;
	}
	public String getTwoFactorRememberClientToken() {
		return twoFactorRememberClientToken;
	}
	public void setTwoFactorRememberClientToken(String twoFactorRememberClientToken) {
		this.twoFactorRememberClientToken = twoFactorRememberClientToken;
	}
	public String getReturnUrl() {
		return returnUrl;
	}
	public void setReturnUrl(String returnUrl) {
		this.returnUrl = returnUrl;
	}


}
