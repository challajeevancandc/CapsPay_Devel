package com.capspay.model.security;

import java.io.Serializable;
import java.util.Date;

import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.Table;

@Entity
@Table(name = "Sys_Security_Securable_API_URL")
public class SecuritySecurableAPIURL implements Serializable {

	private static final long serialVersionUID = 2062851605022360283L;

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Sys_Security_Securable_API_URL_Id")
	private Integer securitySecurableAPIURLId;

	@Column(name = "API_URL_Id")
	private Integer apiURLId;

	@Column(name = "Sys_Security_Securable_Id")
	private Integer securitySecurableId;

	@Column(name = "Is_Deleted")
	private Integer deleted;

	
	@Column(name = "Created_On")
	private Date createdDateTime;

	@Column(name = "Updated_On")
	private Date updateDatetime;

	@Column(name = "Updated_By")
	private Integer updateUser;
	
	@Column(name = "Created_By")
	private Integer createdUser;

	public Integer getSecuritySecurableAPIURLId() {
		return securitySecurableAPIURLId;
	}

	public void setSecuritySecurableAPIURLId(Integer securitySecurableAPIURLId) {
		this.securitySecurableAPIURLId = securitySecurableAPIURLId;
	}

	public Integer getApiURLId() {
		return apiURLId;
	}

	public void setApiURLId(Integer apiURLId) {
		this.apiURLId = apiURLId;
	}

	public Integer getSecuritySecurableId() {
		return securitySecurableId;
	}

	public void setSecuritySecurableId(Integer securitySecurableId) {
		this.securitySecurableId = securitySecurableId;
	}

	public Integer getDeleted() {
		return deleted;
	}

	public void setDeleted(Integer deleted) {
		this.deleted = deleted;
	}

	public Date getCreatedDateTime() {
		return createdDateTime;
	}

	public void setCreatedDateTime(Date createdDateTime) {
		this.createdDateTime = createdDateTime;
	}

	public Date getUpdateDatetime() {
		return updateDatetime;
	}

	public void setUpdateDatetime(Date updateDatetime) {
		this.updateDatetime = updateDatetime;
	}

	public Integer getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Integer updateUser) {
		this.updateUser = updateUser;
	}

	public Integer getCreatedUser() {
		return createdUser;
	}

	public void setCreatedUser(Integer createdUser) {
		this.createdUser = createdUser;
	}
}