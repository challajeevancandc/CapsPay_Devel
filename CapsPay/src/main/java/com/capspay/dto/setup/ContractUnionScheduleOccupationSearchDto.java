package com.capspay.dto.setup;

import java.io.Serializable;

public class ContractUnionScheduleOccupationSearchDto implements Serializable {

	private static final long serialVersionUID = 1L;

//	private Integer contractUnionScheduleOccupationId;
//	private Integer contractUnionScheduleId;
	private String description;
	private String occupationCode;
	private String contractName;

//	public Integer getContractUnionScheduleOccupationId() {
//		return contractUnionScheduleOccupationId;
//	}
//
//	public void setContractUnionScheduleOccupationId(Integer contractUnionScheduleOccupationId) {
//		this.contractUnionScheduleOccupationId = contractUnionScheduleOccupationId;
//	}
//
//	public Integer getContractUnionScheduleId() {
//		return contractUnionScheduleId;
//	}
//
//	public void setContractUnionScheduleId(Integer contractUnionScheduleId) {
//		this.contractUnionScheduleId = contractUnionScheduleId;
//	}

	public String getDescription() {
		return description;
	}

	public void setDescription(String description) {
		this.description = description;
	}

	public String getOccupationCode() {
		return occupationCode;
	}

	public void setOccupationCode(String occupationCode) {
		this.occupationCode = occupationCode;
	}

	public String getContractName() {
		return contractName;
	}

	public void setContractName(String contractName) {
		this.contractName = contractName;
	}

}
