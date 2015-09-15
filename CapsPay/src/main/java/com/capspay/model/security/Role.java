package com.capspay.model.security;

import java.io.Serializable;
import java.util.Date;

import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.NamedQueries;
import javax.persistence.NamedQuery;
import javax.persistence.Table;

@NamedQueries({
	@NamedQuery(name = "Role.getRoleList",
		                         query = "SELECT r FROM Role r WHERE r.deleted=0 ORDER BY r.roleName, r.description") 
		
})

@Entity
@Table(name = "sys_security_role")
public class Role implements Serializable {
	
	private static final long serialVersionUID = 7773855166514536730L;
	
	public static final String GET_ROLE_LIST = "Role.getRoleList";
	
	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "idSecurity_role")
	private Long securityRoleId;
	
	@Column(name = "role_name")
	private String roleName;
	
	@Column(name = "description")
	private String description;
	
	@Column(name = "Deleted")
	private int deleted = 0;
	
	@Column(name = "update_count")
	private Long updateCount;
	
	@Column(name = "update_user")
	private Long updateUser;
	
	@Column(name = "update_datetime")
	private Date updateDatetime;
	
	public Long getSecurityRoleId() {
		return securityRoleId;
	}
	public void setSecurityRoleId(Long securityRoleId) {
		if(securityRoleId == null){
			this.securityRoleId = 0L;
		}else{
			this.securityRoleId = securityRoleId;
		}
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
	

}
