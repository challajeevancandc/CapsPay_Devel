package com.capspay.dto.combo;

import java.io.Serializable;

public class BatchHeaderComboDto implements Serializable {

	private static final long serialVersionUID = 8969082386938297837L;

	private Long batchId;
	private Long projectId;
	private String batchType;
	private String batchDescription;

	public Long getBatchId() {
		return batchId;
	}

	public void setBatchId(Long batchId) {
		this.batchId = batchId;
	}

	public Long getProjectId() {
		return projectId;
	}

	public void setProjectId(Long projectId) {
		this.projectId = projectId;
	}

	public String getBatchType() {
		return batchType;
	}

	public void setBatchType(String batchType) {
		this.batchType = batchType;
	}

	public String getBatchDescription() {
		return batchDescription;
	}

	public void setBatchDescription(String batchDescription) {
		this.batchDescription = batchDescription;
	}

}
