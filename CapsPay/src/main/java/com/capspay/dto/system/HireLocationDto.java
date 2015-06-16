package com.capspay.dto.system;

import java.io.Serializable;
import java.util.Date;

public class HireLocationDto implements Serializable {

	/**
	 * 
	 */
	private static final long serialVersionUID = 4981108265663493036L;
	// private static final long serialVersionUID = -4504815065398877188L;

	private Long id;
	private String hireLocationCode;
	private String hireLocationName;
	private Integer deleted;
	private Integer updateCount;
	private Date updateDateTime;
	private Long updateUser;
	private Boolean success = false;

	public Boolean getSuccess() {
		return success;
	}

	public void setSuccess(Boolean success) {
		this.success = success;
	}

	public Long getId() {
		return id;
	}

	public void setId(Long id) {
		this.id = id;
	}

	public String getHireLocationCode() {
		return hireLocationCode;
	}

	public void setHireLocationCode(String hireLocationCode) {
		this.hireLocationCode = hireLocationCode;
	}

	public String getHireLocationName() {
		return hireLocationName;
	}

	public void setHireLocationName(String hireLocationName) {
		this.hireLocationName = hireLocationName;
	}

	public Integer getDeleted() {
		return deleted;
	}

	public void setDeleted(Integer deleted) {
		this.deleted = deleted;
	}

	public Integer getUpdateCount() {
		return updateCount;
	}

	public void setUpdateCount(Integer updateCount) {
		this.updateCount = updateCount;
	}

	public Date getUpdateDateTime() {
		return updateDateTime;
	}

	public void setUpdateDateTime(Date updateDateTime) {
		this.updateDateTime = updateDateTime;
	}

	public Long getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Long updateUser) {
		this.updateUser = updateUser;
	}

}