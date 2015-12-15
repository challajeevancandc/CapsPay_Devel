package com.capspay.dto.security;

import java.io.Serializable;
import java.util.Date;

public class UserRolesMappingDto implements Serializable {

	private static final long serialVersionUID = 2058467907799250756L;
	
	private Integer securityUserRoleId;
	private Integer securityUserId;
	private Integer securityRoleId;
	private int deleted;
	private Integer updateCount;
	private Integer updateUser;
	private Date updateDatetime;
		
	public Integer getSecurityUserRoleId() {
		return securityUserRoleId;
	}

	public void setSecurityUserRoleId(Integer securityUserRoleId) {
		this.securityUserRoleId = securityUserRoleId;
	}

	public Integer getSecurityUserId() {
		return securityUserId;
	}

	public void setSecurityUserId(Integer securityUserId) {
		this.securityUserId = securityUserId;
	}

	public Integer getSecurityRoleId() {
		return securityRoleId;
	}

	public void setSecurityRoleId(Integer securityRoleId) {
		this.securityRoleId = securityRoleId;
	}

	public int getDeleted() {
		return deleted;
	}

	public void setDeleted(int deleted) {
		this.deleted = deleted;
	}

	public Integer getUpdateCount() {
		return updateCount;
	}

	public void setUpdateCount(Integer updateCount) {
		this.updateCount = updateCount;
	}

	public Integer getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Integer updateUser) {
		this.updateUser = updateUser;
	}

	public Date getUpdateDatetime() {
		return updateDatetime;
	}

	public void setUpdateDatetime(Date updateDatetime) {
		this.updateDatetime = updateDatetime;
	}

}
