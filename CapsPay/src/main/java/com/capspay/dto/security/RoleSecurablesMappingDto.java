package com.capspay.dto.security;

import java.io.Serializable;
import java.util.Date;

/**
 * @author apuppala
 *
 */
public class RoleSecurablesMappingDto implements Serializable {

	private static final long serialVersionUID = 8981452772526485244L;
	
	private Integer securableRoleId;
	private Integer securityRoleId;
	private Integer securableId;
	private int deleted = 0;
	private int updateCount;
	private Integer updateUser;
	private Date updateDatetime;
	
	public Integer getSecurableRoleId() {
		return securableRoleId;
	}

	public void setSecurableRoleId(Integer securableRoleId) {
		this.securableRoleId = securableRoleId;
	}

	public Integer getSecurityRoleId() {
		return securityRoleId;
	}

	public void setSecurityRoleId(Integer securityRoleId) {
		this.securityRoleId = securityRoleId;
	}

	public Integer getSecurableId() {
		return securableId;
	}

	public void setSecurableId(Integer securableId) {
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

	/*public SecurableDto getSecurableDtoList() {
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
	}*/

}
