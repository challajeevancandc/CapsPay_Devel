package com.capspay.dto.system;

import java.io.Serializable;
import java.util.Date;

public class WcMappingDto implements Serializable {

	private static final long serialVersionUID = -3295124501222541738L;

	private Long workersCompenastionMappingId;
	private Long workersCompensationDefinitionId;
	private String state;
	private String workersCompensationCode;
	private Integer deleted;
	private Integer updateCount;
	private Date updateDatetime;
	private Long updateUser;


	public Long getWorkersCompenastionMappingId() {
		return workersCompenastionMappingId;
	}

	public void setWorkersCompenastionMappingId(Long workersCompenastionMappingId) {
		this.workersCompenastionMappingId = workersCompenastionMappingId;
	}

	public Long getWorkersCompensationDefinitionId() {
		return workersCompensationDefinitionId;
	}

	public void setWorkersCompensationDefinitionId(
			Long workersCompensationDefinitionId) {
		this.workersCompensationDefinitionId = workersCompensationDefinitionId;
	}

	public String getWorkersCompensationCode() {
		return workersCompensationCode;
	}

	public void setWorkersCompensationCode(String workersCompensationCode) {
		this.workersCompensationCode = workersCompensationCode;
	}

	public String getState() {
		return state;
	}

	public void setState(String state) {
		this.state = state;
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
