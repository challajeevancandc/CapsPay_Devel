package com.capspay.dto.security;

import java.io.Serializable;
import java.nio.charset.StandardCharsets;

public class CryptoAESDetailsVO implements Serializable {

	/**
	 * 
	 */
	private static final long serialVersionUID = 1L;
	
	
	private String keyValue;
	
	private String keySalt;
	
	private Integer keyLength;
	
	private Integer sysSecurityuserId;

	public String getKeyValue() {
		return keyValue;
	}

	public void setKeyValue(String keyValue) {
		this.keyValue = keyValue;
	}

	public String getKeySalt() {
		return keySalt;
	}

	public void setKeySalt(String keySalt) {
		this.keySalt = keySalt;
	}

	public Integer getKeyLength() {
		return keyLength;
	}

	public void setKeyLength(Integer keyLength) {
		this.keyLength = keyLength;
	}

	public Integer getSysSecurityuserId() {
		return sysSecurityuserId;
	}

	public void setSysSecurityuserId(Integer sysSecurityuserId) {
		this.sysSecurityuserId = sysSecurityuserId;
	}
}
