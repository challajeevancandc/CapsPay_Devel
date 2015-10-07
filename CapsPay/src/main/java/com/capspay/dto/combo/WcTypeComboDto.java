package com.capspay.dto.combo;

import java.io.Serializable;

public class WcTypeComboDto implements Serializable {

	private static final long serialVersionUID = -738780589223046999L;

	private Long workersCompensationId;
	private String workersCompensationType;

	public Long getWorkersCompensationId() {
		return workersCompensationId;
	}

	public void setWorkersCompensationId(Long workersCompensationId) {
		this.workersCompensationId = workersCompensationId;
	}

	public String getWorkersCompensationType() {
		return workersCompensationType;
	}

	public void setWorkersCompensationType(String workersCompensationType) {
		this.workersCompensationType = workersCompensationType;
	}

}
