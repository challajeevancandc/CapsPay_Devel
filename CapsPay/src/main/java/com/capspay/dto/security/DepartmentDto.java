package com.capspay.dto.security;

import java.io.Serializable;
import java.util.Date;

public class DepartmentDto implements Serializable {

	private static final long serialVersionUID = 655702973055308378L;

	private Integer securityDepartmentId;
	private Integer securityUserId;
	private String securityUserName;
	private String departmentName;
	private Integer supervisorUserId;
	private String supervisorUserName;
	private Integer titleId;
	private String titleName;
	private int deleted = 0;
	private int updateCount;
	private Integer updateUser;
	private Date updateDatetime;
	private String userId;
	private String message;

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

	public String getSecurityUserName() {
		return securityUserName;
	}

	public void setSecurityUserName(String securityUserName) {
		this.securityUserName = securityUserName;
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

	public String getSupervisorUserName() {
		return supervisorUserName;
	}

	public void setSupervisorUserName(String supervisorUserName) {
		this.supervisorUserName = supervisorUserName;
	}

	public Integer getTitleId() {
		return titleId;
	}

	public void setTitleId(Integer titleId) {
		this.titleId = titleId;
	}

	public String getTitleName() {
		return titleName;
	}

	public void setTitleName(String titleName) {
		this.titleName = titleName;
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

	public String getUserId() {
		return userId;
	}

	public void setUserId(String userId) {
		this.userId = userId;
	}

	public String getMessage() {
		return message;
	}

	public void setMessage(String message) {
		this.message = message;
	}

}