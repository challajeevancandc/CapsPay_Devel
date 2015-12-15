package com.capspay.model.security;

import java.io.Serializable;
import java.util.Date;

import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.FetchType;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.JoinColumn;
import javax.persistence.ManyToOne;
import javax.persistence.Table;

@Entity
@Table(name = "Sys_Security_User_Role")
public class UserRolesMapping implements Serializable {

	private static final long serialVersionUID = 1254680130856543982L;

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Security_User_Role_Id")
	private Integer securityUserRoleId;

	@Column(name = "Security_User_Id")
	private Integer securityUserId;

	@Column(name = "Security_Role_Id")
	private Integer securityRoleId;

	@Column(name = "Is_Deleted")
	private int roleDeleted;

	@Column(name = "Update_Count")
	private Integer updateCount;

	@Column(name = "Updated_By")
	private Integer updateUser;

	@Column(name = "Updated_On")
	private Date updateDatetime;
	
	@ManyToOne(fetch = FetchType.LAZY)
	@JoinColumn(name = "Security_User_Id", insertable = false, updatable = false)
	User user;

	@ManyToOne(fetch = FetchType.LAZY)
	@JoinColumn(name = "Security_Role_Id", insertable = false, updatable = false)
	Role role;
	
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

	public User getUser() {
		return user;
	}

	public void setUser(User user) {
		this.user = user;
	}

	public Role getRole() {
		return role;
	}

	public void setRole(Role role) {
		this.role = role;
	}
}
