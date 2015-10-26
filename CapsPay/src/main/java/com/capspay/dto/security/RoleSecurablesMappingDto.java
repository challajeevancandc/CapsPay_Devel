package com.capspay.dto.security;

import java.io.Serializable;
import java.util.Date;

/**
 * @author apuppala
 *
 */
public class RoleSecurablesMappingDto implements Serializable {

	private static final long serialVersionUID = 8981452772526485244L;
	
	private Long securableRoleId;
	private Long securityRoleId;
	private Long securableId;
	private int deleted = 0;
	private int updateCount;
	private Long updateUser;
	private Date updateDatetime;
	
	SecurableDto securableDtoList;
	
	RoleDto roleDtoList;
	
	public Long getSecurableRoleId() {
		return securableRoleId;
	}

	public void setSecurableRoleId(Long securableRoleId) {
		this.securableRoleId = securableRoleId;
	}

	public Long getSecurityRoleId() {
		return securityRoleId;
	}

	public void setSecurityRoleId(Long securityRoleId) {
		this.securityRoleId = securityRoleId;
	}

	public Long getSecurableId() {
		return securableId;
	}

	public void setSecurableId(Long securableId) {
		this.securableId = securableId;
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

	public SecurableDto getSecurableDtoList() {
		return securableDtoList;
	}

	public void setSecurableDtoList(SecurableDto securableDtoList) {
		this.securableDtoList = securableDtoList;
	}

	public RoleDto getRoleDtoList() {
		return roleDtoList;
	}

	public void setRoleDtoList(RoleDto roleDtoList) {
		this.roleDtoList = roleDtoList;
	}

}
