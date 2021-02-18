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
@Table(name = "Sys_Security_User_History")
public class SecurityUserHistory implements Serializable {

	private static final long serialVersionUID = 2062851605022360283L;

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Security_User_History_Id")
	private Integer securityUserHistoryId;

	@Column(name = "Security_User_Id")
	private Integer securityUserId;

	@Column(name = "Salt")
	private String salt;

	@Column(name = "Password")
	private String password;

	@Column(name = "Created_On")
	private Date createdDateTime;

	public Integer getSecurityUserHistoryId() {
		return securityUserHistoryId;
	}

	public void setSecurityUserHistoryId(Integer securityUserHistoryId) {
		this.securityUserHistoryId = securityUserHistoryId;
	}

	public Integer getSecurityUserId() {
		return securityUserId;
	}

	public void setSecurityUserId(Integer securityUserId) {
		this.securityUserId = securityUserId;
	}

	public String getSalt() {
		return salt;
	}

	public void setSalt(String salt) {
		this.salt = salt;
	}

	public String getPassword() {
		return password;
	}

	public void setPassword(String password) {
		this.password = password;
	}

	public Date getCreatedDateTime() {
		return createdDateTime;
	}

	public void setCreatedDateTime(Date createdDateTime) {
		this.createdDateTime = createdDateTime;
	}
}