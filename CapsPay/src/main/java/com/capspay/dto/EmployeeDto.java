package com.capspay.dto;

import java.io.Serializable;

public class EmployeeDto implements Serializable {
	private static final long serialVersionUID = -3548897168599232469L;

	private String	userId;
	private String	firstName;
	private String	lastName;
	
	public String getUserId() {
		return userId;
	}
	public void setUserId(String userId) {
		this.userId = userId;
	}
	public String getFirstName() {
		return firstName;
	}
	public void setFirstName(String firstName) {
		this.firstName = firstName;
	}
	public String getLastName() {
		return lastName;
	}
	public void setLastName(String lastName) {
		this.lastName = lastName;
	}
}
