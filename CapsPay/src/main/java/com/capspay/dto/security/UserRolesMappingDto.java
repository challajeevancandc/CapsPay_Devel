package com.capspay.dto.security;

import java.io.Serializable;
import java.util.Date;

public class UserRolesMappingDto implements Serializable {

	private static final long serialVersionUID = 2058467907799250756L;
	
	private Long securityUserRoleId;
	private Long securityUserId;
	private Long securityRoleId;
	private int deleted = 0;
	private Integer updateCount;
	private Long updateUser;
	private Date updateDatetime;
	
	private UserDto userDtoList;
	private RoleDto roleDtoList;
	
	private String errorMessage = ""; 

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

	public UserDto getUserDtoList() {
		return userDtoList;
	}

	public void setUserDtoList(UserDto userDtoList) {
		this.userDtoList = userDtoList;
	}

	public RoleDto getRoleDtoList() {
		return roleDtoList;
	}

	public void setRoleDtoList(RoleDto roleDtoList) {
		this.roleDtoList = roleDtoList;
	}

	public String getErrorMessage() {
		return errorMessage;
	}

	public void setErrorMessage(String errorMessage) {
		this.errorMessage = errorMessage;
	}

}
