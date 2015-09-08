package com.capspay.dto.setup;

import java.io.Serializable;
import java.util.Date;

public class OverheadTypeDto implements Serializable {

	private static final long serialVersionUID = -2887952816402336690L;

	private Long overheadTypeId;
	private Long eorId;
	private String overheadType;
	private String description;
	private Integer deleted = 0;
	private Integer updateCount = 0;
	private Date updateDatetime;
	private Long updateUser;
	private String overheadTypeDesc;
	private Boolean success = false;

	

	public Long getOverheadTypeId() {
		return overheadTypeId;
	}

	public void setOverheadTypeId(Long overheadTypeId) {
		this.overheadTypeId = overheadTypeId;
	}

	public Long getEorId() {
		return eorId;
	}

	public void setEorId(Long eorId) {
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

	public Long getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Long updateUser) {
		this.updateUser = updateUser;
	}

	public String getOverheadTypeDesc() {
		return overheadTypeDesc;
	}

	public void setOverheadTypeDesc(String overheadTypeDesc) {
		this.overheadTypeDesc = overheadTypeDesc;
	}

	public Boolean getSuccess() {
		return success;
	}

	public void setSuccess(Boolean success) {
		this.success = success;
	}

}
