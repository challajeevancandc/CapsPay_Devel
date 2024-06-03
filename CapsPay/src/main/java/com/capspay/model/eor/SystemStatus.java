package com.capspay.model.eor;

import java.io.Serializable;
import java.util.Date;

import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.Table;

@Entity
@Table(name = "sys_system_status")
public class SystemStatus implements Serializable {

	private static final long serialVersionUID = -8871794287895807928L;

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "System_Status_Id")
	private Integer systemStatusId;

	@Column(name = "Is_System_Down")
	private Integer isSystemDown;

	@Column(name = "System_Message")
	private String systemMessage;

	@Column(name = "Is_Deleted")
	private Integer deleted;

	@Column(name = "Update_Count")
	private Integer updateCount;

	@Column(name = "Updated_On")
	private Date updateDatetime;

	@Column(name = "Updated_By")
	private Integer updateUser;

	@Column(name = "Excitement_Banner_Message")
	private String excitementBannerMessage;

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

	public String getExcitementBannerMessage() {
		return excitementBannerMessage;
	}

	public void setExcitementBannerMessage(String excitementBannerMessage) {
		this.excitementBannerMessage = excitementBannerMessage;
	}
}
