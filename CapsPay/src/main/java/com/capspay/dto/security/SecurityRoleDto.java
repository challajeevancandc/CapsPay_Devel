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
	
	private Long securityRoleId;
	private String roleName;
	private String description;
	private int deleted = 0;
	private int updateCount;
	private Long updateUser;
	private Date updateDatetime;
	private String updateUserId;
	private Long securityUserId;
	private Long securityUserRoleId;
	
	List<RoleSecurablesMappingDto> roleSecurablesMappingDtoList;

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

	public int getUpdateCount() {
		return updateCount;
	}

	public void setUpdateCount(int updateCount) {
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

	public Long getSecurityUserId() {
		return securityUserId;
	}

	public void setSecurityUserId(Long securityUserId) {
		this.securityUserId = securityUserId;
	}

	public Long getSecurityUserRoleId() {
		return securityUserRoleId;
	}

	public void setSecurityUserRoleId(Long securityUserRoleId) {
		this.securityUserRoleId = securityUserRoleId;
	}
}
