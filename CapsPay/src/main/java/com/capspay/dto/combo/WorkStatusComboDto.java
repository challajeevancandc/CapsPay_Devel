package com.capspay.dto.combo;

import java.io.Serializable;

public class WorkStatusComboDto implements Serializable {

	private static final long serialVersionUID = -3831230789659102050L;

	// private Integer id;
	private String workStatus;
	private String workStatusDescription;

	public WorkStatusComboDto(String workStatus, String workStatusDescription) {
		this.workStatus = workStatus;
		this.workStatusDescription = workStatusDescription;
	}

	public String getWorkStatus() {
		return workStatus;
	}

	public void setWorkStatus(String workStatus) {
		this.workStatus = workStatus;
	}

	public String getWorkStatusDescription() {
		return workStatusDescription;
	}

	public void setWorkStatusDescription(String workStatusDescription) {
		this.workStatusDescription = workStatusDescription;
	}
}
