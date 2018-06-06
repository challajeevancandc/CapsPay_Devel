package com.capspay.dto.combo;

import java.io.Serializable;

public class SupervisorComboDto implements Serializable {

	private static final long serialVersionUID = 1803880542641976549L;

	private Integer supervisorUserId;
	private String supervisorUserName;

	public Integer getSupervisorUserId() {
		return supervisorUserId;
	}

	public void setSupervisorUserId(Integer supervisorUserId) {
		this.supervisorUserId = supervisorUserId;
	}

	public String getSupervisorUserName() {
		return supervisorUserName;
	}

	public void setSupervisorUserName(String supervisorUserName) {
		this.supervisorUserName = supervisorUserName;
	}

}