package com.capspay.quartz.schedule.vo;

import java.io.IOException;
import java.io.Serializable;
import java.security.InvalidKeyException;
import java.security.NoSuchAlgorithmException;
import java.util.Arrays;
import java.util.List;

import javax.crypto.Cipher;
import javax.crypto.IllegalBlockSizeException;
import javax.crypto.KeyGenerator;
import javax.crypto.NoSuchPaddingException;
import javax.crypto.SealedObject;
import javax.crypto.SecretKey;

import com.capspay.utils.ApplicationConstants;

public class AuthResponse {
	private String accessToken;
	private String encryptedAccessToken;
	private Integer expireInSeconds;
	private Boolean shouldResetPassword;
	private SealedObject passwordResetCode;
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
	public SealedObject getPasswordResetCode() {
		return passwordResetCode;
	}
	public void setPasswordResetCode(Character[] input) {
		Cipher c;
		List<Character> characterList = Arrays.asList(input);
		try {
			KeyGenerator kgen = KeyGenerator.getInstance(ApplicationConstants.CRYPTO_ALGORITHM_AES);
			kgen.init(128);
			SecretKey key = kgen.generateKey();
			c = Cipher.getInstance(ApplicationConstants.CRYPTO_ALGORITHM_AES);
			c.init(Cipher.ENCRYPT_MODE, key);
			passwordResetCode = new SealedObject((Serializable) characterList, c);
		} catch (NoSuchAlgorithmException | NoSuchPaddingException | InvalidKeyException | IllegalBlockSizeException | IOException e) {
			e.printStackTrace();
		}
		Arrays.fill(input, '\0'); 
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
