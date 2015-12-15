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
@Table(name = "Sys_Security_Securable")
public class Securable implements Serializable {

	private static final long serialVersionUID = -5683918885606017429L;

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Security_Securable_Id")
	private Integer securableId;

	@Column(name = "Securable_Name")
	private String securableName;

	@Column(name = "Description")
	private String description;

	@Column(name = "Is_Deleted")
	private int deleted;

	@Column(name = "Update_count")
	private int updateCount;

	@Column(name = "Updated_By")
	private Integer updateUser;

	@Column(name = "Updated_On")
	private Date updateDatetime;

	public Integer getSecurableId() {
		return securableId;
	}

	public void setSecurableId(Integer securableId) {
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

}
