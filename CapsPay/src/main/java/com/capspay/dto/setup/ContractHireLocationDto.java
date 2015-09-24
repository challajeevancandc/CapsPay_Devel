package com.capspay.dto.setup;

import java.io.Serializable;
import java.util.Date;

public class ContractHireLocationDto implements Serializable {

	private static final long serialVersionUID = -5089227871412995005L;

	private Long contractHireLocationId;
	private String hireLocationCode;
	private String hireLocationName;
	private Long hireLocationId;
	private Long contractId;
	private Integer deleted = 0;
	private Integer updateCount = 0;
	private Date updateDatetime;
	private Long updateUser;

	public Long getContractHireLocationId() {
		return contractHireLocationId;
	}

	public void setContractHireLocationId(Long contractHireLocationId) {
		this.contractHireLocationId = contractHireLocationId;
	}

	public String getHireLocationCode() {
		return hireLocationCode;
	}

	public void setHireLocationCode(String hireLocationCode) {
		this.hireLocationCode = hireLocationCode;
	}

	public String getHireLocationName() {
		return hireLocationName;
	}

	public void setHireLocationName(String hireLocationName) {
		this.hireLocationName = hireLocationName;
	}

	public Long getHireLocationId() {
		return hireLocationId;
	}

	public void setHireLocationId(Long hireLocationId) {
		this.hireLocationId = hireLocationId;
	}

	public Long getContractId() {
		return contractId;
	}

	public void setContractId(Long contractId) {
		this.contractId = contractId;
	}

	public Integer getDeleted() {
		return deleted;
	}

	public void setDeleted(Integer deleted) {
		this.deleted = deleted;
	}

	public Integer getUpdateCount() {
		return updateCount;
	}

	public void setUpdateCount(Integer updateCount) {
		this.updateCount = updateCount;
	}

	public Date getUpdateDatetime() {
		return updateDatetime;
	}

	public void setUpdateDatetime(Date updateDatetime) {
		this.updateDatetime = updateDatetime;
	}

	public Long getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Long updateUser) {
		this.updateUser = updateUser;
	}

}
