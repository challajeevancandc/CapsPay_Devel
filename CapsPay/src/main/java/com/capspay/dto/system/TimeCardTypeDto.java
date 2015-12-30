package com.capspay.dto.system;

import java.io.Serializable;
import java.util.Date;

public class TimeCardTypeDto implements Serializable {

	private static final long serialVersionUID = 7319135570869616024L;

	private Integer timeCardTypeId;
	private String timeCardType;
	private Integer isDeleted;
	private Date createDatetime;
	private Date updateDatetime;
	private Integer updatedUser;
	private Integer createdUser;


	public Integer getTimeCardTypeId() {
		return timeCardTypeId;
	}

	public void setTimeCardTypeId(Integer timeCardTypeId) {
		this.timeCardTypeId = timeCardTypeId;
	}

	public String getTimeCardType() {
		return timeCardType;
	}

	public void setTimeCardType(String timeCardType) {
		this.timeCardType = timeCardType;
	}

	public Integer getIsDeleted() {
		return isDeleted;
	}

	public void setIsDeleted(Integer isDeleted) {
		this.isDeleted = isDeleted;
	}

	public Date getCreateDatetime() {
		return createDatetime;
	}

	public void setCreateDatetime(Date createDatetime) {
		this.createDatetime = createDatetime;
	}

	public Date getUpdateDatetime() {
		return updateDatetime;
	}

	public void setUpdateDatetime(Date updateDatetime) {
		this.updateDatetime = updateDatetime;
	}

	public Integer getUpdatedUser() {
		return updatedUser;
	}

	public void setUpdatedUser(Integer updatedUser) {
		this.updatedUser = updatedUser;
	}

	public Integer getCreatedUser() {
		return createdUser;
	}

	public void setCreatedUser(Integer createdUser) {
		this.createdUser = createdUser;
	}

}
