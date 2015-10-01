package com.capspay.dto.system;

import java.io.Serializable;
import java.util.Date;

public class WorkZoneDto implements Serializable {

	private static final long serialVersionUID = -6757491976259632479L;

	private Long workZoneId;
	private String contractType;
	private Long unionLocalId;
	private String workZone;
	private String workZoneDescription;
	private Integer workZoneOrder;
	private Integer deleted = 0;
	private Integer updateCount = 0;
	private Date updateDatetime;
	private Long updateUser;

	public Long getWorkZoneId() {
		return workZoneId;
	}

	public void setWorkZoneId(Long workZoneId) {
		this.workZoneId = workZoneId;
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

	public String getWorkZone() {
		return workZone;
	}

	public void setWorkZone(String workZone) {
		this.workZone = workZone;
	}

	public String getWorkZoneDescription() {
		return workZoneDescription;
	}

	public void setWorkZoneDescription(String workZoneDescription) {
		this.workZoneDescription = workZoneDescription;
	}

	public Integer getWorkZoneOrder() {
		return workZoneOrder;
	}

	public void setWorkZoneOrder(Integer workZoneOrder) {
		this.workZoneOrder = workZoneOrder;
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
