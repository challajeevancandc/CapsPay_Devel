package com.capspay.dto.setup;

import java.io.Serializable;
import java.util.Date;

public class WcCodeDto implements Serializable {

	private static final long serialVersionUID = -3755974183564982769L;

	private Integer wcCodeId;
	private String wcCode;
	private String description;
	private Integer deleted = 0;
	private Integer updateCount = 0;
	private Date updateDatetime;
	private Integer updateUser;
	private Boolean success = false;

	

	public Integer getWcCodeId() {
		return wcCodeId;
	}

	public void setWcCodeId(Integer wcCodeId) {
		this.wcCodeId = wcCodeId;
	}

	public String getWcCode() {
		return wcCode;
	}

	public void setWcCode(String wcCode) {
		this.wcCode = wcCode;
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

	public Boolean getSuccess() {
		return success;
	}

	public void setSuccess(Boolean success) {
		this.success = success;
	}

}
