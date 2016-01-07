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
@Table(name = "Sys_Security_Role_Securable")
public class RoleSecurablesMapping implements Serializable {

	private static final long serialVersionUID = 1330908823487660551L;

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Sys_Security_Role_Securable_Id")
	private Integer securableRoleId;

	@Column(name = "Security_Role_Id")
	private Integer securityRoleId;

	@Column(name = "Security_Securable_Id")
	private Integer securableId;

	@Column(name = "Is_Deleted")
	private int deleted;

	@Column(name = "Update_count")
	private int updateCount;

	@Column(name = "Updated_By")
	private Integer updateUser;

	@Column(name = "Updated_On")
	private Date updateDatetime;

	@ManyToOne(fetch = FetchType.LAZY)
	@JoinColumn(name = "Security_Securable_Id", insertable = false, updatable = false)
	Securable securable;

	@ManyToOne(fetch = FetchType.LAZY)
	@JoinColumn(name = "Security_Role_Id", insertable = false, updatable = false)
	Role role;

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
