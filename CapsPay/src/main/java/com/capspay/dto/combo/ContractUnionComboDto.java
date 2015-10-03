package com.capspay.dto.combo;

import java.io.Serializable;

public class ContractUnionComboDto implements Serializable {

	private static final long serialVersionUID = 4075174379441511122L;

	private Long contractUnionId;
	private Long unionLocalId;
	private String unionId;
	private String description;

	public Long getContractUnionId() {
		return contractUnionId;
	}

	public void setContractUnionId(Long contractUnionId) {
		this.contractUnionId = contractUnionId;
	}

	public Long getUnionLocalId() {
		return unionLocalId;
	}

	public void setUnionLocalId(Long unionLocalId) {
		this.unionLocalId = unionLocalId;
	}

	public String getUnionId() {
		return unionId;
	}

	public void setUnionId(String unionId) {
		this.unionId = unionId;
	}

	public String getDescription() {
		return description;
	}

	public void setDescription(String description) {
		this.description = description;
	}

}
