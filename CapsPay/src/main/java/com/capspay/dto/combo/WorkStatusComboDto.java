package com.capspay.dto.combo;

import java.io.Serializable;

public class WorkStatusComboDto implements Serializable {

	private static final long serialVersionUID = -3831230789659102050L;

	// private Long id;
	private String workStatus;
	private String workStatusDesc;

	public String getWorkStatus() {
		return workStatus;
	}

	public void setWorkStatus(String workStatus) {
		this.workStatus = workStatus;
	}

	public String getWorkStatusDesc() {
		return workStatusDesc;
	}

	public void setWorkStatusDesc(String workStatusDesc) {
		this.workStatusDesc = workStatusDesc;
	}

}
