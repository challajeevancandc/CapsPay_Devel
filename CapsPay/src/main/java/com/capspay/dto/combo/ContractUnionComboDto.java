package com.capspay.dto.combo;

import java.io.Serializable;

public class ContractUnionComboDto implements Serializable {

	private static final long serialVersionUID = 4075174379441511122L;

	private Integer contractUnionId;
	private Integer unionLocalId;
	private String unionId;
	private String description;
	private Integer isAllowOtPremium;

	public Integer getContractUnionId() {
		return contractUnionId;
	}

	public void setContractUnionId(Integer contractUnionId) {
		this.contractUnionId = contractUnionId;
	}

	public Integer getUnionLocalId() {
		return unionLocalId;
	}

	public void setUnionLocalId(Integer unionLocalId) {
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

	public Integer getIsAllowOtPremium() {
		return isAllowOtPremium;
	}

	public void setIsAllowOtPremium(Integer isAllowOtPremium) {
		this.isAllowOtPremium = isAllowOtPremium;
	}

}
