package com.capspay.dto.security;

import java.io.Serializable;
import java.util.Date;

public class RoleDto implements Serializable {
	
	private static final long serialVersionUID = 5709866370142109635L;
	private Long securityRoleId;
	private String roleName;
	private String description;
	private int deleted = 0;
	private Long updateCount;
	private Long updateUser;
	private Date updateDatetime;
	public Long getSecurityRoleId() {
		return securityRoleId;
	}
	public void setSecurityRoleId(Long securityRoleId) {
		this.securityRoleId = securityRoleId;
	}
	public String getRoleName() {
		return roleName;
	}
	public void setRoleName(String roleName) {
		this.roleName = roleName;
	}
	public String getDescription() {
		return description;
	}
	public void setDescription(String description) {
		this.description = description;
	}
	public int getDeleted() {
		return deleted;
	}
	public void setDeleted(int deleted) {
		this.deleted = deleted;
	}
	public Long getUpdateCount() {
		return updateCount;
	}
	public void setUpdateCount(Long updateCount) {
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
