package com.capspay.dto.setup;

import java.io.Serializable;

public class ContractUnionScheduleOccupationSearchDto implements Serializable {

	private static final long serialVersionUID = 1L;

//	private Long contractUnionScheduleOccupationId;
//	private Long contractUnionScheduleId;
	private String description;
	private String occupationCode;
	private String contractName;

//	public Long getContractUnionScheduleOccupationId() {
//		return contractUnionScheduleOccupationId;
//	}
//
//	public void setContractUnionScheduleOccupationId(Long contractUnionScheduleOccupationId) {
//		this.contractUnionScheduleOccupationId = contractUnionScheduleOccupationId;
//	}
//
//	public Long getContractUnionScheduleId() {
//		return contractUnionScheduleId;
//	}
//
//	public void setContractUnionScheduleId(Long contractUnionScheduleId) {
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
