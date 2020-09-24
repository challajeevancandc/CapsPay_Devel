package com.capspay.dto.combo;

import java.io.Serializable;

public class UserClientCoordinatorComboDto implements Serializable {

	private static final long serialVersionUID = -1705129769514345077L;

	private Integer securityUserId;
	private String firstName;
	private String lastName;
	private Integer officeId;

	public Integer getSecurityUserId() {
		return securityUserId;
	}

	public void setSecurityUserId(Integer securityUserId) {
		this.securityUserId = securityUserId;
	}

	public String getFirstName() {
		return firstName;
	}

	public void setFirstName(String firstName) {
		this.firstName = firstName;
	}

	public String getLastName() {
		return lastName + " " + firstName;
	}

	public void setLastName(String lastName) {
		this.lastName = lastName;
	}

	public Integer getOfficeId() {
		return officeId;
	}

	public void setOfficeId(Integer officeId) {
		this.officeId = officeId;
	}

}
