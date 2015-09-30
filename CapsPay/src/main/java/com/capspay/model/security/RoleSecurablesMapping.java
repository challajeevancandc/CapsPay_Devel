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
@Table(name = "sys_security_role_securable")
public class RoleSecurablesMapping implements Serializable {

	private static final long serialVersionUID = 1330908823487660551L;

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "idSys_security_role_securable")
	private Long securableRoleId;

	@Column(name = "idSecurity_role")
	private Long securityRoleId;

	@Column(name = "idSecurity_securable")
	private Long securableId;

	@Column(name = "Deleted")
	private int deleted = 0;

	@Column(name = "update_count")
	private Long updateCount;

	@Column(name = "update_user")
	private Long updateUser;

	@Column(name = "update_datetime")
	private Date updateDatetime;

	@ManyToOne(fetch = FetchType.LAZY)
	@JoinColumn(name = "idSecurity_securable", insertable = false, updatable = false)
	Securable securable;

	@ManyToOne(fetch = FetchType.LAZY)
	@JoinColumn(name = "idSecurity_role", insertable = false, updatable = false)
	Role role;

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

	public Securable getSecurable() {
		return securable;
	}

	public void setSecurable(Securable securable) {
		this.securable = securable;
	}

	public Role getRole() {
		return role;
	}

	public void setRole(Role role) {
		this.role = role;
	}

}
