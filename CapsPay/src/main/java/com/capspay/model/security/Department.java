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
@Table(name = "Sys_Security_Department")
public class Department implements Serializable {

	private static final long serialVersionUID = -7064898274763158355L;

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Security_Department_Id")
	private Integer securityDepartmentId;

	@Column(name = "Security_User_Id")
	private Integer securityUserId;

	@Column(name = "Department_Name")
	private String departmentName;

	@Column(name = "Supervisor_User_Id")
	private Integer supervisorUserId;

	@Column(name = "Title_Id")
	private Integer titleId;

	@Column(name = "Is_Deleted")
	private int deleted;

	@Column(name = "Update_Count")
	private int updateCount;

	@Column(name = "Updated_By")
	private Integer updateUser;

	@Column(name = "Updated_On")
	private Date updateDatetime;

	public Integer getSecurityDepartmentId() {
		return securityDepartmentId;
	}

	public void setSecurityDepartmentId(Integer securityDepartmentId) {
		this.securityDepartmentId = securityDepartmentId;
	}

	public Integer getSecurityUserId() {
		return securityUserId;
	}

	public void setSecurityUserId(Integer securityUserId) {
		this.securityUserId = securityUserId;
	}

	public String getDepartmentName() {
		return departmentName;
	}

	public void setDepartmentName(String departmentName) {
		this.departmentName = departmentName;
	}

	public Integer getSupervisorUserId() {
		return supervisorUserId;
	}

	public void setSupervisorUserId(Integer supervisorUserId) {
		this.supervisorUserId = supervisorUserId;
	}

	public Integer getTitleId() {
		return titleId;
	}

	public void setTitleId(Integer titleId) {
		this.titleId = titleId;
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