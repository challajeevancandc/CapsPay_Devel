package com.capspay.dto.combo;

import java.io.Serializable;

public class WorkStatusComboDto implements Serializable {

	private static final long serialVersionUID = -3831230789659102050L;

	private Integer workStatusId;
	private String workStatus;
	private String workStatusDescription;
	private Integer WorkStatusOrder;

	public WorkStatusComboDto(String workStatus, String workStatusDescription) {
		this.workStatus = workStatus;
		this.workStatusDescription = workStatusDescription;
	}

	public WorkStatusComboDto(String workStatus, String workStatusDescription, Integer workStatusId) {
		this.workStatus = workStatus;
		this.workStatusDescription = workStatusDescription;
		this.workStatusId = workStatusId;
	}

	public WorkStatusComboDto(String workStatus, String workStatusDescription, Integer workStatusId, Integer WorkStatusOrder) {
		this.workStatus = workStatus;
		this.workStatusDescription = workStatusDescription;
		this.workStatusId = workStatusId;
		this.WorkStatusOrder = WorkStatusOrder;
	}

	public Integer getWorkStatusId() {
		return workStatusId;
	}

	public void setWorkStatusId(Integer workStatusId) {
		this.workStatusId = workStatusId;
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

	public Integer getWorkStatusOrder() {
		return WorkStatusOrder;
	}

	public void setWorkStatusOrder(Integer workStatusOrder) {
		WorkStatusOrder = workStatusOrder;
	}

}
