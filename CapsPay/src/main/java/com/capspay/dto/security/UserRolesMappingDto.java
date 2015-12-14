package com.capspay.dto.security;

import java.io.Serializable;
import java.util.Date;

public class UserRolesMappingDto implements Serializable {

	private static final long serialVersionUID = 2058467907799250756L;
	
	private Long securityUserRoleId;
	private Long securityUserId;
	private Long securityRoleId;
	private int deleted;
	private Integer updateCount;
	private Long updateUser;
	private Date updateDatetime;
	
	public UserRolesMappingDto(Long securityRoleId, Integer updateCount, Long updateUser) {
		this.securityRoleId = securityRoleId;
		this.updateCount = updateCount;
		this.updateUser = updateUser;
	}
	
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
