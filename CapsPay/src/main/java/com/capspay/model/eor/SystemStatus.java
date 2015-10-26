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
	
	private static final long serialVersionUID = 1L;

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "idsystem_status")
	private Long systemStatusId;
	
	@Column(name = "is_system_down")
	private Integer isSystemDown;
	
	@Column(name = "system_message")
	private String systemMessage;
	
	@Column(name = "Deleted")
	private Integer deleted;
	
	@Column(name = "update_count")
	private Integer updateCount;
	
	@Column(name = "update_datetime")
	private Date updateDatetime = new Date();
	
	@Column(name = "update_user")
	private Long updateUser;

	public Long getSystemStatusId() {
		return systemStatusId;
	}

	public void setSystemStatusId(Long systemStatusId) {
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

	public Long getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Long updateUser) {
		this.updateUser = updateUser;
	}
	
}
