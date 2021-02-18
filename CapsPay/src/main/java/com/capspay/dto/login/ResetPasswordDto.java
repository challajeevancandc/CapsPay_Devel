package com.capspay.dto.login;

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

public class ResetPasswordDto implements Serializable {

	private static final long serialVersionUID = 5653391116706829425L;

	private String userId;
	private SealedObject currentPassword;
	private SealedObject newPassword;
	private SealedObject confirmNewPassword;

	private boolean isChangePwrd;
	private boolean isChangeSecurityQuestions;

	private Integer securityQuestionId1;
	private Integer securityQuestionId2;
	private Integer securityQuestionId3;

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

	public SealedObject getCurrentPassword() {
		return currentPassword;
	}

	public void setCurrentPassword(Character[] input) {
		Cipher c;
		List<Character> characterList = Arrays.asList(input);
		try {
			KeyGenerator kgen = KeyGenerator.getInstance(ApplicationConstants.CRYPTO_ALGORITHM_AES);
			kgen.init(128);
			SecretKey key = kgen.generateKey();
			c = Cipher.getInstance(ApplicationConstants.CRYPTO_ALGORITHM_AES);
			c.init(Cipher.ENCRYPT_MODE, key);
			currentPassword = new SealedObject((Serializable) characterList, c);
		} catch (NoSuchAlgorithmException | NoSuchPaddingException | InvalidKeyException | IllegalBlockSizeException | IOException e) {
			e.printStackTrace();
		}
		Arrays.fill(input, '\0'); 
	}

	public SealedObject getNewPassword() {
		return newPassword;
	}

	public void setNewPassword(Character[] input) {
		Cipher c;
		List<Character> characterList = Arrays.asList(input);
		try {
			KeyGenerator kgen = KeyGenerator.getInstance(ApplicationConstants.CRYPTO_ALGORITHM_AES);
			kgen.init(128);
			SecretKey key = kgen.generateKey();
			c = Cipher.getInstance(ApplicationConstants.CRYPTO_ALGORITHM_AES);
			c.init(Cipher.ENCRYPT_MODE, key);
			newPassword = new SealedObject((Serializable) characterList, c);
		} catch (NoSuchAlgorithmException | NoSuchPaddingException | InvalidKeyException | IllegalBlockSizeException | IOException e) {
			e.printStackTrace();
		}
		Arrays.fill(input, '\0'); 
	}

	public SealedObject getConfirmNewPassword() {
		return confirmNewPassword;
	}
	
	public void setConfirmNewPassword(Character[] input) {
		Cipher c;
		List<Character> characterList = Arrays.asList(input);
		try {
			KeyGenerator kgen = KeyGenerator.getInstance(ApplicationConstants.CRYPTO_ALGORITHM_AES);
			kgen.init(128);
			SecretKey key = kgen.generateKey();
			c = Cipher.getInstance(ApplicationConstants.CRYPTO_ALGORITHM_AES);
			c.init(Cipher.ENCRYPT_MODE, key);
			confirmNewPassword = new SealedObject((Serializable) characterList, c);
		} catch (NoSuchAlgorithmException | NoSuchPaddingException | InvalidKeyException | IllegalBlockSizeException | IOException e) {
			e.printStackTrace();
		}
		Arrays.fill(input, '\0'); 
	}

	public boolean isChangePwrd() {
		return isChangePwrd;
	}

	public void setChangePwrd(boolean isChangePwrd) {
		this.isChangePwrd = isChangePwrd;
	}

	public boolean isChangeSecurityQuestions() {
		return isChangeSecurityQuestions;
	}

	public void setChangeSecurityQuestions(boolean isChangeSecurityQuestions) {
		this.isChangeSecurityQuestions = isChangeSecurityQuestions;
	}

	public Integer getSecurityQuestionId1() {
		return securityQuestionId1;
	}

	public void setSecurityQuestionId1(Integer securityQuestionId1) {
		this.securityQuestionId1 = securityQuestionId1;
	}

	public Integer getSecurityQuestionId2() {
		return securityQuestionId2;
	}

	public void setSecurityQuestionId2(Integer securityQuestionId2) {
		this.securityQuestionId2 = securityQuestionId2;
	}

	public Integer getSecurityQuestionId3() {
		return securityQuestionId3;
	}

	public void setSecurityQuestionId3(Integer securityQuestionId3) {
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
