package com.capspay.dto.login;

import java.io.IOException;
import java.io.Serializable;
import java.security.InvalidKeyException;
import java.security.Key;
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

public class LoginCredentialsDto implements Serializable {

	private static final long serialVersionUID = 650186238810607302L;

	private String userId;
	private SealedObject password;
	private String generatedToken;

	public String getUserId() {
		return userId;
	}

	public void setUserId(String userId) {
		this.userId = userId;
	}

	public SealedObject getPassword() {
		return password;
	}

	public void setPassword(Character[] input) {
		Cipher c;
		List<Character> characterList = Arrays.asList(input);
		try {
			KeyGenerator kgen = KeyGenerator.getInstance(ApplicationConstants.CRYPTO_ALGORITHM_AES);
			kgen.init(128);
			SecretKey key = kgen.generateKey();
			c = Cipher.getInstance(ApplicationConstants.CRYPTO_ALGORITHM_AES);
			c.init(Cipher.ENCRYPT_MODE, key);
			password = new SealedObject((Serializable) characterList, c);
		} catch (NoSuchAlgorithmException | NoSuchPaddingException | InvalidKeyException | IllegalBlockSizeException | IOException e) {
			e.printStackTrace();
		}
		Arrays.fill(input, '\0'); 
	}

	public String getGeneratedToken() {
		return generatedToken;
	}

	public void setGeneratedToken(String generatedToken) {
		this.generatedToken = generatedToken;
	}

}
