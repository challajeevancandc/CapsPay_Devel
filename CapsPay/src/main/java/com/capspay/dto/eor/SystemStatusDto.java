package com.capspay.dto.eor;

import java.io.Serializable;
import java.util.Date;

public class SystemStatusDto implements Serializable {

	private static final long serialVersionUID = 1L;

	private Integer systemStatusId;
	private Integer isSystemDown;
	private String systemMessage;
	private Integer deleted;
	private Integer updateCount;
	private Date updateDatetime = new Date();
	private Integer updateUser;
	private String excitmentBannerMessage;
	private String userId;

	public Integer getSystemStatusId() {
		return systemStatusId;
	}

	public void setSystemStatusId(Integer systemStatusId) {
		this.systemStatusId = systemStatusId;
	}

	public Integer getIsSystemDown() {
		return isSystemDown;
	}

	public void setIsSystemDown(Integer isSystemDown) {
		this.isSystemDown = isSystemDown;
	}

	public String getSystemMessage() {
		return systemMessage;
	}

	public void setSystemMessage(String systemMessage) {
		this.systemMessage = systemMessage;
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

	public String getExcitmentBannerMessage() {
		return excitmentBannerMessage;
	}

	public void setExcitmentBannerMessage(String excitmentBannerMessage) {
		this.excitmentBannerMessage = excitmentBannerMessage;
	}

	public String getUserId() {
		return userId;
	}

	public void setUserId(String userId) {
		this.userId = userId;
	}
}
