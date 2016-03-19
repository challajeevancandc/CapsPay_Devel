package com.capspay.dto.timecard;

import java.io.Serializable;

public class ProjectEmployeeForTimecardDto implements Serializable {

	private static final long serialVersionUID = 8950703102577075623L;

	private Integer projectEmployeeId;
	private Integer contractId;
	private Integer contractUnionId;

	public Integer getProjectEmployeeId() {
		return projectEmployeeId;
	}

	public void setProjectEmployeeId(Integer projectEmployeeId) {
		this.projectEmployeeId = projectEmployeeId;
	}

	public Integer getContractId() {
		return contractId;
	}

	public void setContractId(Integer contractId) {
		this.contractId = contractId;
	}

	public Integer getContractUnionId() {
		return contractUnionId;
	}

	public void setContractUnionId(Integer contractUnionId) {
		this.contractUnionId = contractUnionId;
	}
}
