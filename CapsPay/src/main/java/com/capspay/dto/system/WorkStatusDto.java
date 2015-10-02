package com.capspay.dto.system;

import java.io.Serializable;
import java.util.Date;

public class WorkStatusDto implements Serializable {

	private static final long serialVersionUID = 3878594319220171726L;

	private Long workStatusId;
	private String contractType;
	private Long unionLocalId;
	private String workStatus;
	private String workStatusDescription;
	private String workStatusOrder;
	private Integer deleted = 0;
	private Integer updateCount = 0;
	private Date updateDatetime;
	private Long updateUser;

	public Long getWorkStatusId() {
		return workStatusId;
	}

	public void setWorkStatusId(Long workStatusId) {
		this.workStatusId = workStatusId;
	}

	public String getContractType() {
		return contractType;
	}

	public void setContractType(String contractType) {
		this.contractType = contractType;
	}

	public Long getUnionLocalId() {
		return unionLocalId;
	}

	public void setUnionLocalId(Long unionLocalId) {
		this.unionLocalId = unionLocalId;
	}

	public String getWorkStatus() {
		return workStatus;
	}

	public void setWorkStatus(String workStatus) {
		this.workStatus = workStatus;
	}

	public String getWorkStatusDescription() {
		return workStatusDescription;
	}

	public void setWorkStatusDescription(String workStatusDescription) {
		this.workStatusDescription = workStatusDescription;
	}

	public String getWorkStatusOrder() {
		return workStatusOrder;
	}

	public void setWorkStatusOrder(String workStatusOrder) {
		this.workStatusOrder = workStatusOrder;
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
