package com.capspay.dto.security;

import java.io.Serializable;
import java.util.Date;

/**
 * @author apuppala
 *
 */
public class SecurableDto implements Serializable {

	private static final long serialVersionUID = -2281656976761407974L;
	
	private Long securableId;
	private Integer securableRoleId;
	private Long securityRoleId;
	private String securableName;
	private String description;
	private int deleted = 0;
	private int updateCount;
	private Long updateUser;
	private Date updateDatetime;
	private Integer isChecked;

	public Long getSecurableId() {
		return securableId;
	}

	public void setSecurableId(Long securableId) {
		this.securableId = securableId;
	}

	public String getSecurableName() {
		return securableName;
	}

	public void setSecurableName(String securableName) {
		this.securableName = securableName;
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

	public Integer getSecurableRoleId() {
		return securableRoleId;
	}

	public void setSecurableRoleId(Integer securableRoleId) {
		this.securableRoleId = securableRoleId;
	}

	public Long getSecurityRoleId() {
		return securityRoleId;
	}

	public void setSecurityRoleId(Long securityRoleId) {
		this.securityRoleId = securityRoleId;
	}

	public Integer getIsChecked() {
		return isChecked;
	}

	public void setIsChecked(Integer isChecked) {
		this.isChecked = isChecked;
	}

}
