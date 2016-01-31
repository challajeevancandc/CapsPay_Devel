package com.capspay.dto.combo;

import java.io.Serializable;

public class ContractTypeComboDto implements Serializable {

	private static final long serialVersionUID = 9094184876301570813L;

	private Integer contractTypeId;
	private String contractType;

	public Integer getContractTypeId() {
		return contractTypeId;
	}

	public void setContractTypeId(Integer contractTypeId) {
		this.contractTypeId = contractTypeId;
	}

	public String getContractType() {
		return contractType;
	}

	public void setContractType(String contractType) {
		this.contractType = contractType;
	}
	
}
