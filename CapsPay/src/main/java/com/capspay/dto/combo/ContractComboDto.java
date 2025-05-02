package com.capspay.dto.combo;

import java.io.Serializable;

public class ContractComboDto implements Serializable {

	private static final long serialVersionUID = 7827531356841099420L;

	private Integer contractId;
	private String contractName;
	private String contractType;
	private Integer isHideDriveTime;
	private Integer contractTypeId;
	private Integer isSickTimeAccrual;
	private Integer isApplyProducersWeek;
	private String description;

	public Integer getContractId() {
		return contractId;
	}

	public void setContractId(Integer contractId) {
		this.contractId = contractId;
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

	public Integer getContractTypeId() {
		return contractTypeId;
	}

	public void setContractTypeId(Integer contractTypeId) {
		this.contractTypeId = contractTypeId;
	}

	public Integer getIsSickTimeAccrual() {
		return isSickTimeAccrual;
	}

	public void setIsSickTimeAccrual(Integer isSickTimeAccrual) {
		this.isSickTimeAccrual = isSickTimeAccrual;
	}

	public Integer getIsApplyProducersWeek() {
		return isApplyProducersWeek;
	}

	public void setIsApplyProducersWeek(Integer isApplyProducersWeek) {
		this.isApplyProducersWeek = isApplyProducersWeek;
	}

	public String getDescription() {
		return description;
	}

	public void setDescription(String description) {
		this.description = description;
	}
}
