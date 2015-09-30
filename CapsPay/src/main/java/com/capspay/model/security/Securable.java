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
@Table(name = "sys_security_securable")
public class Securable implements Serializable {

	private static final long serialVersionUID = -5683918885606017429L;

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "idSecurity_securable")
	private Long securableId;

	@Column(name = "secureable_name")
	private String secureableName;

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

	public Long getSecurableId() {
		return securableId;
	}

	public void setSecurableId(Long securableId) {
		this.securableId = securableId;
	}

	public String getSecureableName() {
		return secureableName;
	}

	public void setSecureableName(String secureableName) {
		this.secureableName = secureableName;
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
