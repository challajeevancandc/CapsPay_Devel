package com.capspay.dto.login;

import java.io.Serializable;

public class SystemMessageDto implements Serializable {

	private static final long serialVersionUID = -3803953464672303290L;

	private boolean isSystemDown;
	private String systemMessage;

	public boolean isSystemDown() {
		return isSystemDown;
	}

	public void setSystemDown(boolean isSystemDown) {
		this.isSystemDown = isSystemDown;
	}

	public String getSystemMessage() {
		return systemMessage;
	}

	public void setSystemMessage(String systemMessage) {
		this.systemMessage = systemMessage;
	}

}
