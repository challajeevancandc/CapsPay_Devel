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
@Table(name = "sys_security_user_role")
public class UserRolesMapping implements Serializable {

	private static final long serialVersionUID = 1254680130856543982L;

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "idSecurity_user_role")
	private Long securityUserRoleId;

	@Column(name = "idSecurity_user")
	private Long securityUserId;

	@Column(name = "idSecurity_role")
	private Long securityRoleId;

	@Column(name = "Deleted")
	private int roleDeleted = 0;

	@Column(name = "update_count")
	private Integer updateCount;

	@Column(name = "update_user")
	private Long updateUser;

	@Column(name = "update_datetime")
	private Date updateDatetime;
	
	@ManyToOne(fetch = FetchType.LAZY)
	@JoinColumn(name = "idSecurity_user", insertable = false, updatable = false)
	User user;

	@ManyToOne(fetch = FetchType.LAZY)
	@JoinColumn(name = "idSecurity_role", insertable = false, updatable = false)
	Role role;
	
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
