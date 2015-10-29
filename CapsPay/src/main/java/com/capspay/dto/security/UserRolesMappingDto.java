package com.capspay.dto.security;

import java.io.Serializable;
import java.util.Date;

public class UserRolesMappingDto implements Serializable {

	private static final long serialVersionUID = 2058467907799250756L;
	
	private Long securityUserRoleId;
	private Long securityUserId;
	private Long securityRoleId;
	private int roleDeleted = 0;
	private Integer updateCount;
	private Long updateUser;
	private Date updateDatetime;

	public Long getSecurityUserRoleId() {
		return securityUserRoleId;
	}

	public void setSecurityUserRoleId(Long securityUserRoleId) {
		this.securityUserRoleId = securityUserRoleId;
	}

	public Long getSecurityUserId() {
		return securityUserId;
	}

	public void setSecurityUserId(Long securityUserId) {
		this.securityUserId = securityUserId;
	}

	public Long getSecurityRoleId() {
		return securityRoleId;
	}

	public void setSecurityRoleId(Long securityRoleId) {
		this.securityRoleId = securityRoleId;
	}

	public int getRoleDeleted() {
		return roleDeleted;
	}

	public void setRoleDeleted(int roleDeleted) {
		this.roleDeleted = roleDeleted;
	}

	public Integer getUpdateCount() {
		return updateCount;
	}

	public void setUpdateCount(Integer updateCount) {
		this.updateCount = updateCount;
	}

	public Long getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Long updateUser) {
		this.updateUser = updateUser;
	}

	public Date getUpdateDatetime() {
		return updateDatetime;
	}

	public void setUpdateDatetime(Date updateDatetime) {
		this.updateDatetime = updateDatetime;
	}

}
