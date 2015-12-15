package com.capspay.dto.combo;

import java.io.Serializable;

public class ClientCoordinatorComboDto implements Serializable {

	private static final long serialVersionUID = -791543165337510397L;
	
	private Integer userId;
	private String userName;
	
	public Integer getUserId() {
		return userId;
	}
	public void setUserId(Integer userId) {
		this.userId = userId;
	}
	public String getUserName() {
		return userName;
	}
	public void setUserName(String userName) {
		this.userName = userName;
	}
	
}
