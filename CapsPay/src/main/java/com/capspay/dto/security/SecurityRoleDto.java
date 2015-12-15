package com.capspay.dto.security;

import java.io.Serializable;
import java.util.Date;
import java.util.List;

/**
 * @author apuppala
 *
 */
public class SecurityRoleDto implements Serializable {
	
	private static final long serialVersionUID = -5668021991132477950L;
	
	private Integer securityRoleId;
	private String roleName;
	private String description;
	private int deleted = 0;
	private int updateCount;
	private Integer updateUser;
	private Date updateDatetime;
	private String updateUserId;
	private Integer securityUserId;
	private Integer securityUserRoleId;
	
	List<RoleSecurablesMappingDto> roleSecurablesMappingDtoList;

	public Integer getSecurityRoleId() {
		return securityRoleId;
	}

	public void setSecurityRoleId(Integer securityRoleId) {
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

	public int getUpdateCount() {
		return updateCount;
	}

	public void setUpdateCount(int updateCount) {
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

	public String getUpdateUserId() {
		return updateUserId;
	}

	public void setUpdateUserId(String updateUserId) {
		this.updateUserId = updateUserId;
	}

	public List<RoleSecurablesMappingDto> getRoleSecurablesMappingDtoList() {
		return roleSecurablesMappingDtoList;
	}

	public void setRoleSecurablesMappingDtoList(List<RoleSecurablesMappingDto> roleSecurablesMappingDtoList) {
		this.roleSecurablesMappingDtoList = roleSecurablesMappingDtoList;
	}

	public Integer getSecurityUserId() {
		return securityUserId;
	}

	public void setSecurityUserId(Integer securityUserId) {
		this.securityUserId = securityUserId;
	}

	public Integer getSecurityUserRoleId() {
		return securityUserRoleId;
	}

	public void setSecurityUserRoleId(Integer securityUserRoleId) {
		this.securityUserRoleId = securityUserRoleId;
	}
}
