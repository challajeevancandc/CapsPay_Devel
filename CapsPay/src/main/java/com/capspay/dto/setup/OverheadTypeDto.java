package com.capspay.dto.setup;

import java.io.Serializable;
import java.util.Date;

public class OverheadTypeDto implements Serializable {

	private static final long serialVersionUID = -2887952816402336690L;

	private Integer overheadTypeId;
	private Integer eorId;
	private String overheadType;
	private String description;
	private Integer deleted = 0;
	private Integer updateCount = 0;
	private Date updateDatetime;
	private Integer updateUser;

	public Integer getOverheadTypeId() {
		return overheadTypeId;
	}

	public void setOverheadTypeId(Integer overheadTypeId) {
		this.overheadTypeId = overheadTypeId;
	}

	public Integer getEorId() {
		return eorId;
	}

	public void setEorId(Integer eorId) {
		this.eorId = eorId;
	}

	public String getOverheadType() {
		return overheadType;
	}

	public void setOverheadType(String overheadType) {
		this.overheadType = overheadType;
	}

	public String getDescription() {
		return description;
	}

	public void setDescription(String description) {
		this.description = description;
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

	public Integer getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Integer updateUser) {
		this.updateUser = updateUser;
	}

}
