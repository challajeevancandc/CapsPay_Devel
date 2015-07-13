package com.capspay.dto.combo;

import java.io.Serializable;

public class ContractComboDto implements Serializable {

	private static final long serialVersionUID = 7827531356841099420L;

	private Long id;
	private String contractName;
	private String contractType;
	private Integer isHideDriveTime = 0;

	public Long getId() {
		return id;
	}

	public void setId(Long id) {
		this.id = id;
	}

	public String getContractName() {
		return contractName;
	}

	public void setContractName(String contractName) {
		this.contractName = contractName;
	}

	public String getContractType() {
		return contractType;
	}

	public void setContractType(String contractType) {
		this.contractType = contractType;
	}

	public Integer getIsHideDriveTime() {
		return isHideDriveTime;
	}

	public void setIsHideDriveTime(Integer isHideDriveTime) {
		this.isHideDriveTime = isHideDriveTime;
	}

}
