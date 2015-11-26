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
@Table(name = "sys_security_user_history")
public class SecurityUserHistory implements Serializable {

	private static final long serialVersionUID = 2062851605022360283L;

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "security_user_history_id")
	private Long securityUserHistoryId;

	@Column(name = "security_user_id")
	private Long securityUserId;

	@Column(name = "salt")
	private String salt;

	@Column(name = "password")
	private String password;

	@Column(name = "created_date_time")
	private Date createdDateTime;

	public Long getSecurityUserHistoryId() {
		return securityUserHistoryId;
	}

	public void setSecurityUserHistoryId(Long securityUserHistoryId) {
		this.securityUserHistoryId = securityUserHistoryId;
	}

	public Long getSecurityUserId() {
		return securityUserId;
	}

	public void setSecurityUserId(Long securityUserId) {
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