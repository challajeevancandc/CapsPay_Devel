package com.capspay.dto.eor;

import java.util.List;

public class SaveSecurableaAPIDTO {
	
	private Integer securitySecurableId;
	
	private List<Integer> apiUrlIds;

	public Integer getSecuritySecurableId() {
		return securitySecurableId;
	}

	public void setSecuritySecurableId(Integer securitySecurableId) {
		this.securitySecurableId = securitySecurableId;
	}

	public List<Integer> getApiUrlIds() {
		return apiUrlIds;
	}

	public void setApiUrlIds(List<Integer> apiUrlIds) {
		this.apiUrlIds = apiUrlIds;
	}
}
